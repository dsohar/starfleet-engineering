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
  https://raw.githubusercontent.com/dsohar/GitOps/main/configuration/systems-applicationset.yaml

echo "Argo CD project and ApplicationSet created."

echo "Creating Grafana admin credentials..."

k3s kubectl create namespace monitoring \
    --dry-run=client -o yaml | k3s kubectl apply -f -

if ! k3s kubectl -n monitoring get secret grafana-admin >/dev/null 2>&1; then
    password_file=$(mktemp)
    trap 'rm -f "$password_file"' EXIT

    openssl rand -hex 24 | tr -d '\n' > "$password_file"

    k3s kubectl -n monitoring create secret generic grafana-admin \
        --from-literal=admin-user=admin \
        --from-file=admin-password="$password_file"

    rm -f "$password_file"
    trap - EXIT
fi

echo "Applying the monitoring ApplicationSet..."

k3s kubectl apply -f \
    https://raw.githubusercontent.com/dsohar/GitOps/main/configuration/monitoring-applicationset.yaml

echo "K3s, Helm, and Argo CD installation complete."