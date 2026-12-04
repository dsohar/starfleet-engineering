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

echo "Installing Argo CD..."
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update argo
helm upgrade --install argocd argo/argo-cd \
    --namespace argocd \
    --create-namespace \
    --wait \
    --timeout 10m

echo "Configuring Argo CD from the GitOps repository..."

k3s kubectl apply -f \
  https://raw.githubusercontent.com/dsohar/GitOps/main/configuration/project.yaml

k3s kubectl apply -f \
  https://raw.githubusercontent.com/dsohar/GitOps/main/configuration/aws-systems-applicationset.yaml

echo "Argo CD project and ApplicationSet created."

echo "K3s, Helm, and Argo CD installation complete."