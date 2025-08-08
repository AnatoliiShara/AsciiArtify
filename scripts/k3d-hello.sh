#!/usr/bin/env bash
set -euo pipefail

CLUSTER=asciiartify
HOSTNAME=hello.local
LBMAP="8080:80@loadbalancer"

echo "=> Creating/using k3d cluster '$CLUSTER'..."
if ! k3d cluster list | awk 'NR>1{print $1}' | grep -qx "$CLUSTER"; then
  k3d cluster create "$CLUSTER" --agents 1 --port "$LBMAP"
else
  echo "Cluster already exists."
fi

echo "=> Add $HOSTNAME to /etc/hosts (127.0.0.1)..."
if ! grep -q "$HOSTNAME" /etc/hosts; then
  echo "127.0.0.1 $HOSTNAME" | sudo tee -a /etc/hosts >/dev/null
fi

echo "=> Apply demo manifest..."
kubectl apply -f demo/hello/hello.yaml

echo "=> Wait for rollout..."
kubectl rollout status deployment/hello

echo "=> Resources:"
kubectl get deploy,svc,ing

echo "=> Test request:"
curl -I "http://$HOSTNAME:8080" || true
echo
echo "Open http://$HOSTNAME:8080 in your browser."
