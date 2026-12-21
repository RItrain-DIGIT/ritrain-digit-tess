#!/bin/sh

for command in curl notify-send; do
    if ! command -v "$command" >/dev/null 2>&1; then
        printf 'Missing required command: %s\n' "$command" >&2
        exit 1
    fi
done

while :; do
    if ! error=$(curl --fail --silent --show-error --location \
        --connect-timeout 10 --max-time 30 --output /dev/null \
        https://learn.ritrain-digit.eu/up 2>&1); then
        notify-send --urgency=critical 'TeSS health check failed' "$error"
    fi

    sleep 300
done