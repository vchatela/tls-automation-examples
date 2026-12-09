#!/bin/bash

set -euo pipefail

# Pinned versions. Each download is verified against the checksum file the
# project publishes for that version.
# renovate: datasource=github-releases depName=kubernetes-sigs/kind
KIND_VERSION="v0.29.0"
# renovate: datasource=github-releases depName=kubernetes/kubernetes
KUBECTL_VERSION="v1.37.4"

echo "🔍 Checking and installing Kubernetes tools..."

# Install kind if not already present
if ! command -v kind &>/dev/null; then
  echo "📦 Installing kind (${KIND_VERSION})..."
  if [ "$(uname -m)" = "x86_64" ]; then
    curl -Lo /tmp/kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-amd64"
    kind_sha256=$(curl -fsSL "https://github.com/kubernetes-sigs/kind/releases/download/${KIND_VERSION}/kind-linux-amd64.sha256sum")
    echo "${kind_sha256%% *}  /tmp/kind" | sha256sum -c -
    chmod +x /tmp/kind
    sudo mv /tmp/kind /usr/local/bin/kind
    echo "✅ kind installed successfully."
  else
    echo "❌ Unsupported architecture for kind: $(uname -m)"
    exit 1
  fi
else
  echo "✅ kind already installed at $(which kind)"
fi

# Install kubectl if not already present
if ! command -v kubectl &>/dev/null; then
  echo "📦 Installing kubectl (${KUBECTL_VERSION})..."
  curl -Lo /tmp/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"
  kubectl_sha256=$(curl -fsSL "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl.sha256")
  echo "${kubectl_sha256%% *}  /tmp/kubectl" | sha256sum -c -
  chmod +x /tmp/kubectl
  sudo mv /tmp/kubectl /usr/local/bin/kubectl
  echo "✅ kubectl installed successfully."
else
  echo "✅ kubectl already installed at $(which kubectl)"
fi
