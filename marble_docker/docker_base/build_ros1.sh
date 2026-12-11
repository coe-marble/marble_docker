#!/usr/bin/env bash
set -euo pipefail

passwords_file="${PASSWORDS_FILE:-files/passwords.yaml}"
test -r "${passwords_file}"

DOCKER_BUILDKIT=1 docker build -t ghcr.io/labust/labust-docker-base-noetic \
    --secret "id=passwords,src=${passwords_file}" \
    --build-arg ROS_DISTRO=noetic \
    --build-arg WORKSPACE=marble_ws \
    --build-arg ROS_VERSION=1 \
    .