#!/bin/bash
set -euo pipefail

instance_ip="${1:?Instance IP is required}"
: "${CERT_MANAGER_CLOUDFLARE_TOKEN:?Cert-manager token is not set}"

ssh_options=(
    -i "$HOME/.ssh/starfleet-builder"
    -o BatchMode=yes
    -o StrictHostKeyChecking=accept-new
    -o ConnectionAttempts=30
    -o ConnectTimeout=5
)

echo "Waiting for the instance startup script..."
ssh "${ssh_options[@]}" "ubuntu@$instance_ip" \
    'sudo cloud-init status --wait'

echo "Waiting for the cert-manager namespace..."
for attempt in $(seq 1 120); do
    if ssh "${ssh_options[@]}" "ubuntu@$instance_ip" \
        'sudo k3s kubectl get namespace cert-manager >/dev/null 2>&1'; then
        break
    fi

    if [ "$attempt" -eq 120 ]; then
        echo "Timed out waiting for the cert-manager namespace."
        exit 1
    fi

    sleep 5
done

echo "Creating the cert-manager Cloudflare Secret..."

python3 -c '
import json
import os
import sys

json.dump({
    "apiVersion": "v1",
    "kind": "Secret",
    "metadata": {
        "name": "cloudflare-dns-token",
        "namespace": "cert-manager"
    },
    "type": "Opaque",
    "stringData": {
        "api-token": os.environ["CERT_MANAGER_CLOUDFLARE_TOKEN"]
    }
}, sys.stdout)
' | ssh "${ssh_options[@]}" "ubuntu@$instance_ip" \
    'sudo k3s kubectl apply -f -'

echo "Cert-manager Cloudflare Secret created."