#!/bin/bash
set -e

# renovate: datasource=github-releases depName=openssl/openssl extractVersion=^openssl-(?<version>.+)$
OPENSSL_VERSION="3.5.2"
INSTALL_DIR="$HOME/openssl-$OPENSSL_VERSION-local"

# Download OpenSSL and verify it against the published checksum for this version
wget https://github.com/openssl/openssl/releases/download/openssl-$OPENSSL_VERSION/openssl-$OPENSSL_VERSION.tar.gz
OPENSSL_SHA256=$(wget -qO- https://github.com/openssl/openssl/releases/download/openssl-$OPENSSL_VERSION/openssl-$OPENSSL_VERSION.tar.gz.sha256)
echo "${OPENSSL_SHA256%% *}  openssl-$OPENSSL_VERSION.tar.gz" | sha256sum -c -

# Extract
tar xzf openssl-$OPENSSL_VERSION.tar.gz
cd openssl-$OPENSSL_VERSION

# Configure for local install
./Configure --prefix="$INSTALL_DIR" --openssldir="$INSTALL_DIR" '-Wl,-rpath,$(LIBRPATH)'

# Build and install
make -j$(nproc)
make install

echo "OpenSSL $OPENSSL_VERSION installed in $INSTALL_DIR"
echo "To use it, add $INSTALL_DIR/bin to your PATH."
