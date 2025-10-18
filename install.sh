#!/bin/bash

# This script automates the installation of various development tools,
# programming languages, and cloud SDKs on Kali Linux.

# Exit immediately if a command exits with a non-zero status.
set -e

echo "Starting Kali Linux Development Environment Setup..."
echo "----------------------------------------------------"

# --- 1. System Update and Essential Tools ---
echo "Updating system packages and installing essential tools..."
sudo apt update -y
sudo apt upgrade -y
sudo apt install -y curl wget gnupg software-properties-common apt-transport-https ca-certificates lsb-release unzip build-essential

echo "System updated and essential tools installed."
echo "----------------------------------------------------"

# --- 2. IDEs and Terminal ---

# Cursor IDE
# Cursor provides a .deb package for Debian-based systems.
echo "Installing Cursor IDE..."
CURSOR_DEB="Cursor.deb"
wget -O "$CURSOR_DEB" "https://download.cursor.sh/linux/Cursor.deb" || { echo "Failed to download Cursor IDE. Skipping."; }
if [ -f "$CURSOR_DEB" ]; then
    sudo dpkg -i "$CURSOR_DEB" || sudo apt --fix-broken install -y
    rm "$CURSOR_DEB"
    echo "Cursor IDE installation attempted. Check for successful installation."
else
    echo "Cursor IDE .deb file not found, skipping installation."
fi
echo "----------------------------------------------------"

# Zed Editor (Experimental on Linux, using AppImage)
# Zed is primarily for macOS, Linux support is experimental and often uses AppImage.
echo "Installing Zed Editor (Experimental - using AppImage)..."
ZED_APPIMAGE_URL="https://zed.dev/releases/latest/Zed-linux-x86_64.AppImage"
ZED_APPIMAGE_PATH="/opt/Zed-linux-x86_64.AppImage"
wget -O "$ZED_APPIMAGE_PATH" "$ZED_APPIMAGE_URL" || { echo "Failed to download Zed AppImage. Skipping."; }
if [ -f "$ZED_APPIMAGE_PATH" ]; then
    sudo chmod +x "$ZED_APPIMAGE_PATH"
    # Create a symlink for easier execution
    sudo ln -sf "$ZED_APPIMAGE_PATH" /usr/local/bin/zed
    echo "Zed Editor AppImage downloaded to /opt and symlinked to /usr/local/bin/zed."
    echo "You can run it by typing 'zed' in your terminal."
    echo "Note: Zed Editor on Linux is experimental and may have limited features or stability."
else
    echo "Zed Editor AppImage not found, skipping installation."
fi
echo "----------------------------------------------------"

# Warp Terminal (Beta on Linux)
# Warp provides a .deb package for Debian-based systems.
echo "Installing Warp Terminal (Beta)..."
WARP_DEB="warp-terminal.deb"
wget -O "$WARP_DEB" "https://releases.warp.dev/linux/deb/x86_64/warp-terminal-x86_64.deb" || { echo "Failed to download Warp Terminal. Skipping."; }
if [ -f "$WARP_DEB" ]; then
    sudo dpkg -i "$WARP_DEB" || sudo apt --fix-broken install -y
    rm "$WARP_DEB"
    echo "Warp Terminal installation attempted. Check for successful installation."
else
    echo "Warp Terminal .deb file not found, skipping installation."
fi
echo "----------------------------------------------------"

# Chromium Browser
echo "Installing Chromium Browser..."
sudo apt install -y chromium
echo "Chromium Browser installed."
echo "----------------------------------------------------"

# --- 3. Containerization (Docker & Kubernetes) ---

# Docker
echo "Installing Docker..."
# Add Docker's official GPG key
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Add the Docker repository to Apt sources
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update -y
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add current user to the docker group (requires re-login)
if ! getent group docker | grep -q "\b$USER\b"; then
    echo "Adding current user ($USER) to the 'docker' group. You may need to log out and log back in for this to take effect."
    sudo usermod -aG docker "$USER"
fi
echo "Docker installed. Remember to re-login for Docker group changes to apply."
echo "----------------------------------------------------"

# Kubernetes Tools (kubectl and minikube)
echo "Installing Kubernetes tools (kubectl and minikube)..."

# kubectl
echo "Installing kubectl..."
# Add Kubernetes GPG key
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.29/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
# Add Kubernetes repository
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.29/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list > /dev/null
sudo apt update -y
sudo apt install -y kubectl
echo "kubectl installed."

# minikube
echo "Installing minikube..."
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
rm minikube-linux-amd64
echo "minikube installed."
echo "----------------------------------------------------"

# --- 4. Cloud SDKs ---

# Google Cloud SDK (gcloud CLI)
echo "Installing Google Cloud SDK..."
# Add the Cloud SDK distribution URI as a package source
echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee -a /etc/apt/sources.list.d/google-cloud-sdk.list
# Import the Google Cloud public key
curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg
sudo apt update -y
sudo apt install -y google-cloud-cli
echo "Google Cloud SDK installed."
echo "----------------------------------------------------"

# Azure CLI
echo "Installing Azure CLI..."
# Add Microsoft GPG key
curl -sL https://packages.microsoft.com/keys/microsoft.asc | sudo gpg --dearmor -o /etc/apt/keyrings/microsoft.gpg
# Add Azure CLI repository
AZ_REPO=$(lsb_release -cs) # Kali Rolling might return 'kali-rolling', which may not be recognized by Azure repo. Using 'bookworm' as a fallback.
if [ "$AZ_REPO" == "kali-rolling" ]; then
    AZ_REPO="bookworm"
fi
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ $AZ_REPO main" | sudo tee /etc/apt/sources.list.d/azure-cli.list > /dev/null
sudo apt update -y
sudo apt install -y azure-cli
echo "Azure CLI installed."
echo "----------------------------------------------------"

# AWS CLI v2
echo "Installing AWS CLI v2..."
AWS_INSTALLER_ZIP="awscliv2.zip"
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "$AWS_INSTALLER_ZIP" || { echo "Failed to download AWS CLI. Skipping."; }
if [ -f "$AWS_INSTALLER_ZIP" ]; then
    unzip "$AWS_INSTALLER_ZIP"
    sudo ./aws/install
    rm -rf "$AWS_INSTALLER_ZIP" aws
    echo "AWS CLI v2 installed."
else
    echo "AWS CLI zip file not found, skipping installation."
fi
echo "----------------------------------------------------"

# --- 5. Database ---

# MongoDB Community Edition
echo "Installing MongoDB Community Edition..."
# Add MongoDB GPG key
curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | sudo gpg --dearmor -o /etc/apt/keyrings/mongodb-org-7.0.gpg
# Add MongoDB repository (using bookworm as Kali is Debian-based)
echo "deb [ arch=amd64,arm64 signed-by=/etc/apt/keyrings/mongodb-org-7.0.gpg ] https://repo.mongodb.org/apt/debian bookworm/mongodb-org/7.0 main" | sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list > /dev/null
sudo apt update -y
sudo apt install -y mongodb-org

# Start and enable MongoDB service
echo "Starting and enabling MongoDB service..."
sudo systemctl enable mongod
sudo systemctl start mongod
echo "MongoDB installed and service started."
echo "----------------------------------------------------"

# --- 6. Programming Languages and Compilers ---

# Python 3 and pip
echo "Installing Python 3 and pip..."
sudo apt install -y python3 python3-pip
echo "Python 3 and pip installed."
echo "----------------------------------------------------"

# Node.js and npm (using NodeSource recommended method for latest LTS)
echo "Installing Node.js and npm (LTS version)..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
echo "Node.js and npm installed."
echo "----------------------------------------------------"

# Java (OpenJDK) and Build Tools (Maven, Gradle)
echo "Installing OpenJDK, Maven, and Gradle..."
sudo apt install -y openjdk-17-jdk maven gradle
echo "OpenJDK 17, Maven, and Gradle installed."
echo "----------------------------------------------------"

# PHP and Composer
echo "Installing PHP and Composer..."
sudo apt install -y php php-cli php-fpm php-mysql php-mbstring php-xml php-zip php-gd php-curl
# Install Composer globally
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
php composer-setup.php --install-dir=/usr/local/bin --filename=composer
php -r "unlink('composer-setup.php');"
echo "PHP and Composer installed."
echo "----------------------------------------------------"

# Ruby and Bundler
echo "Installing Ruby and Bundler..."
sudo apt install -y ruby ruby-dev
sudo gem install bundler
echo "Ruby and Bundler installed."
echo "----------------------------------------------------"

# Go
echo "Installing Go..."
sudo apt install -y golang
echo "Go installed."
echo "----------------------------------------------------"

# Rust and Cargo (using rustup)
echo "Installing Rust and Cargo via rustup..."
# Install rustup without prompting
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
# Source cargo environment for current session (user needs to do this in new sessions)
# This line is for the current script execution. For persistent use, add to .bashrc or .zshrc.
source "$HOME/.cargo/env" || { echo "Failed to source Rust environment. Please run 'source \$HOME/.cargo/env' manually or add it to your shell profile."; }
echo "Rust and Cargo installed via rustup. Remember to add 'source \$HOME/.cargo/env' to your shell profile (e.g., ~/.bashrc or ~/.zshrc) for persistent environment setup."
echo "----------------------------------------------------"

# C/C++ Compilers (GCC/G++)
echo "Installing C/C++ compilers (build-essential)..."
sudo apt install -y build-essential
echo "C/C++ compilers installed."
echo "----------------------------------------------------"

echo "----------------------------------------------------"
echo "All requested installations attempted."
echo "Please review the output for any errors or skipped installations."
echo "Remember to re-login or reboot your system for all changes (e.g., Docker group, Rust environment) to take full effect."
echo "----------------------------------------------------"

