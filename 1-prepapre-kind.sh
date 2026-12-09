#!/bin/bash

set -euo pipefail

KIND_VERSION="v0.29.0"
# sha256 from the release's kind-linux-amd64.sha256sum
KIND_SHA256="c72eda46430f065fb45c5f70e7c957cc9209402ef309294821978677c8fb3284"
KUBECTL_VERSION="v1.37.4"
# sha256 from https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl.sha256
KUBECTL_SHA256="dbb78632a3ce9f64c5dbe98bf4200d3063ef67f806745cdf95caf0e1497f4ca8"

echo "🔍 Checking and installing Kubernetes tools..."

# Install kind if not already present
if ! command -v kind &>/dev/null; then
  echo "📦 Installing kind (${KIND_VERSION})..."
  if [ "$(uname -m)" = "x86_64" ]; then
    curl -Lo /tmp/kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-amd64"
    echo "${KIND_SHA256}  /tmp/kind" | sha256sum -c -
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
  echo "${KUBECTL_SHA256}  /tmp/kubectl" | sha256sum -c -
  chmod +x /tmp/kubectl
  sudo mv /tmp/kubectl /usr/local/bin/kubectl
  echo "✅ kubectl installed successfully."
else
  echo "✅ kubectl already installed at $(which kubectl)"
fi
