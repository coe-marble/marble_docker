#!/usr/bin/env bash
set -euo pipefail

passwords_file="${PASSWORDS_FILE:-files/passwords.yaml}"
test -r "${passwords_file}"

DOCKER_BUILDKIT=1 docker build ${1:-} -t ghcr.io/labust/labust-docker-ros-bridge-base \
    --secret "id=passwords,src=${passwords_file}" \
    --build-arg ROS_DISTRO=galactic \
    --build-arg IMAGE_TAG=ros1-bridge \
    --build-arg UBUNTU_VERSION=focal \
    --build-arg WORKSPACE=labust_ws \
    --build-arg ROS_VERSION=1 \
    .