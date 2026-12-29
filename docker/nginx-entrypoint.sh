#!/bin/sh
set -eu

certificate_path="/etc/letsencrypt/live/${TESS_BASE_HOST}/fullchain.pem"
tls_template_path="/etc/nginx/templates/app.conf.template"
tls_config_path=/tmp/nginx-vhosts/app.conf
mkdir -p /tmp/nginx-vhosts

# Build the HTTPS server block for this deployment's hostname.
render_tls_config() {
  envsubst '${TESS_BASE_HOST} ${NGINX_APP_UPSTREAM}' < "$tls_template_path" > "$tls_config_path"
}

# Nginx cannot load TLS directives until Certbot has issued the certificate.
if [ -s "$certificate_path" ]; then
  render_tls_config
else
  rm -f "$tls_config_path"
fi

# Watch for first issuance and renewals; Nginx reads certificate files on reload.
(
  # Record the current version so startup does not trigger an unnecessary reload.
  last_modified=
  if [ -s "$certificate_path" ]; then
    last_modified=$(stat -L -c %Y "$certificate_path")
  fi

  while :; do
    sleep 10
    if [ -s "$certificate_path" ]; then
      current_modified=$(stat -L -c %Y "$certificate_path")
      if [ "$current_modified" != "$last_modified" ]; then
        # The first certificate appears after startup, so its TLS config is not present yet.
        if [ ! -s "$tls_config_path" ]; then
          render_tls_config
        fi
        if nginx -t && nginx -s reload; then
          # Keep the old value on failure so the next polling interval retries.
          last_modified=$current_modified
        fi
      fi
    fi
  done
) &

exec nginx -g 'daemon off;'