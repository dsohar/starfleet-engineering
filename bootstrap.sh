#!/bin/bash
set -euo pipefail

echo "Installing K3s..."
curl -sfL https://get.k3s.io -o /tmp/install-k3s.sh
sh /tmp/install-k3s.sh

echo "Waiting for the Kubernetes to be ready..."
timeout 300 bash -c 'until k3s kubectl get nodes --no-headers 2>/dev/null | grep -q " Ready "; do sleep 5; done'

echo "Installing Helm..."
curl -fsSL \
  https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 \
  -o /tmp/install-helm.sh
chmod 700 /tmp/install-helm.sh
/tmp/install-helm.sh

echo "K3s and Helm installation complete."