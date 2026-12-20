#!/bin/bash
set -e

mkdir -p /root/.ssh && chmod 700 /root/.ssh
if [ -n "${AUTHORIZED_KEY:-}" ]; then
  printf '%s\n' "$AUTHORIZED_KEY" > /root/.ssh/authorized_keys
  chmod 600 /root/.ssh/authorized_keys
fi

ssh-keygen -A
exec /usr/sbin/sshd -D -e