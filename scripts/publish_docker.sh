#!/bin/env bash
set -e

revision=${VERSION:-$(git rev-parse HEAD)}
local_image_name="ritrain-app"
private_repo_image_name="docker.onedata.org/ritrain-app"
private_repo_image_full="$private_repo_image_name:$revision"
private_repo_image_latest="$private_repo_image_name:latest"

docker tag $local_image_name "$private_repo_image_full"
docker tag $local_image_name "$private_repo_image_latest"
docker push "$private_repo_image_full"
docker push "$private_repo_image_latest"
