#!/bin/bash
set -e

OPENSSL_VERSION="3.5.2"
# sha256 from the release's openssl-3.5.2.tar.gz.sha256
OPENSSL_SHA256="c53a47e5e441c930c3928cf7bf6fb00e5d129b630e0aa873b08258656e7345ec"
INSTALL_DIR="$HOME/openssl-$OPENSSL_VERSION-local"

# Download OpenSSL
wget https://github.com/openssl/openssl/releases/download/openssl-$OPENSSL_VERSION/openssl-$OPENSSL_VERSION.tar.gz
echo "$OPENSSL_SHA256  openssl-$OPENSSL_VERSION.tar.gz" | sha256sum -c -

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
