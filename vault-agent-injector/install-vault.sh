#!/bin/bash

echo "🔍 Installing HashiCorp Vault..."

# Add HashiCorp Helm repository
helm repo add hashicorp https://helm.releases.hashicorp.com
helm repo update

# Create vault namespace
kubectl create namespace vault --dry-run=client -o yaml | kubectl apply -f -

# Install Vault with development mode and agent injector enabled.
# The chart and every image are pinned (chart version + image digests) because of
# HashiCorp security bulletin HCSEC-2026-64 (CI compromise, 2026-12-05): keep these
# exact versions, all published before 2026-12-04, until HashiCorp confirms its
# credential rotation is complete.
helm install vault hashicorp/vault \
  --version 0.35.0 \
  --namespace vault \
  --set "server.dev.enabled=true" \
  --set "server.dev.devRootToken=root-token" \
  --set "server.image.tag=2.2.2@sha256:dfa48c2fa2b0099ccb47681ec5c4804bf5aec9d6879ecfee07ad4b92a5427ad6" \
  --set "injector.enabled=true" \
  --set "injector.image.tag=1.8.0@sha256:9a8b5abfc04052a754c37c138bfda9ae6d8de0117c07e902be1ac083fc58f9b6" \
  --set "injector.agentImage.repository=hashicorp/vault" \
  --set "injector.agentImage.tag=1.20.1@sha256:50e1ecbe385742293c4a7e18c90f55d4dcc39724a05c6ab35933305fe7622cf3" \
  --set "csi.enabled=false"

echo "✅ Vault installation initiated"
echo "📝 Root token: root-token"
echo ""
echo "Waiting for Vault to be ready..."

# Wait for pods to be created first
echo "🔄 Waiting for pods to be created..."
while ! kubectl get pods -n vault 2>/dev/null | grep -q vault; do
  echo "   Pods not yet created, waiting 5 seconds..."
  sleep 5
done

# Now wait for them to be ready
echo "🔄 Waiting for Vault pods to be ready..."
if kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=vault -n vault --timeout=300s 2>/dev/null; then
  echo "✅ Vault pods are ready!"
else
  echo "⚠️  Timeout or pods not found, checking status..."
  kubectl get pods -n vault
  echo "💡 Note: Pods may still be starting. Check the status above."
fi

echo ""
echo "🎯 Vault is ready! Check status with:"
echo "   kubectl get pods -n vault"
echo "   kubectl logs -f vault-0 -n vault"
