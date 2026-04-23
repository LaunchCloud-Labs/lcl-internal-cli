#!/bin/bash
# LCL-Internal-CLI: Sovereign Installation Script
# Usage: curl -sSL https://... | bash

set -e
echo "🚀 LaunchCore Internal CLI: Initiating Installation..."

# 1. Detect OS and install dependencies
if [ -f /etc/debian_version ]; then
    sudo apt-get update && sudo apt-get install -y ruby-full sqlite3 libsqlite3-dev build-essential ruby-prawn ruby-prawn-table ruby-mail
else
    echo "Unsupported OS. Please install Ruby, SQLite3, and Prawn manually."
    exit 1
fi

# 2. Setup directory structure
INSTALL_DIR="/usr/local/lib/lcl-internal-cli"
sudo mkdir -p $INSTALL_DIR/{bin,lib,data/tenants}

# 3. Download/Copy source (Simulated here by copying from current path)
sudo cp -r . $INSTALL_DIR/

# 4. Symlink to global path
sudo ln -sf $INSTALL_DIR/bin/lcl-internal /usr/local/bin/lcl-internal
sudo chmod +x /usr/local/bin/lcl-internal

echo "✅ Installation Complete. Type 'lcl-internal /help' to begin."
