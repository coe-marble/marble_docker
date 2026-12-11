#!/usr/bin/env bash

set -euo pipefail

SSH_PORT="${DOCKER_SSH_SERVER_PORT:-2222}"
if ! sudo grep -Fqx "Port ${SSH_PORT}" /etc/ssh/sshd_config; then
    echo "Port ${SSH_PORT}" | sudo tee -a /etc/ssh/sshd_config >/dev/null
fi

if ! sudo grep -Fqx "PermitRootLogin yes" /etc/ssh/sshd_config; then
    echo "PermitRootLogin yes" | sudo tee -a /etc/ssh/sshd_config >/dev/null
fi

sudo install -d -m 0755 /run/sshd
sudo /usr/sbin/sshd -t
sudo service ssh restart
echo "SSH server listening on port ${SSH_PORT}"
