#!/usr/bin/env bash
set -euo pipefail

passwords_file="${PASSWORDS_FILE:-files/passwords.yaml}"
test -r "${passwords_file}"

extra_args=("$@")

DOCKER_BUILDKIT=1 docker build "${extra_args[@]}" -t ghcr.io/coe-marble/marble-docker-base-lyrical \
    --secret "id=passwords,src=${passwords_file}" \
    --build-arg ROS_DISTRO=lyrical \
    --build-arg WORKSPACE=marble_ws \
    --build-arg ROS_VERSION=2 \
    .
