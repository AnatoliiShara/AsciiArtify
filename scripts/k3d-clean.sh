#!/usr/bin/env bash
set -euo pipefail
CLUSTER=asciiartify
HOSTNAME=hello.local

echo "=> Deleting k3d cluster (if exists)..."
k3d cluster delete "$CLUSTER" || true

echo "=> Removing $HOSTNAME from /etc/hosts..."
sudo sed -i.bak "/[[:space:]]$HOSTNAME$/d" /etc/hosts || true
echo "Done."
