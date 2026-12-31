#!/bin/env bash
set -e

revision=${VERSION:-$(git rev-parse HEAD)}
local_image_name="ritrain-app"
private_repo_image_name="docker.onedata.org/ritrain-app"
private_repo_image_full="$private_repo_image_name:$revision"
private_repo_image_latest="$private_repo_image_name:latest"

docker pull "$private_repo_image_full"
docker pull "$private_repo_image_latest"
docker tag "$private_repo_image_full" "$local_image_name"
