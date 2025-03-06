#!/bin/bash

# Check for WSL or macOS
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # WSL (Ubuntu-based)
    echo "Installing tools for WSL..."

    # Update apt repositories
    sudo apt update

    # Install dependencies
    sudo apt install -y \
        nodejs \
        npm \
        php \
        tree \
        curl \
        git \
        zsh \
        unzip \
        jq \
        composer

    # Install Laravel globally via Composer
    composer global require laravel/installer

    # Install NVM (Node Version Manager)
    if [ ! -d "$HOME/.nvm" ]; then
        echo "Installing NVM..."
        curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.5/install.sh | bash
        # Load NVM in current session
        export NVM_DIR="$HOME/.nvm"
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    else
        echo "NVM is already installed"
    fi

    # Install latest LTS version of Node.js using NVM
    if ! command -v node &> /dev/null; then
        echo "Installing Node.js and npm using NVM..."
        nvm install --lts
    else
        echo "Node.js is already installed"
    fi

    # Install DDEV (for WSL)
    if ! command -v ddev &> /dev/null; then
        echo "DDEV not found, installing..."
        curl -fsSL https://github.com/drud/ddev/releases/download/v1.19.0/ddev_linux.v1.19.0.tar.gz | sudo tar -xzv -C /usr/local/bin
    else
        echo "DDEV is already installed"
    fi

    # Install Oh-My-Zsh
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        echo "Installing Oh-My-Zsh..."
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    else
        echo "Oh-My-Zsh is already installed"
    fi

elif [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    echo "Installing tools for macOS..."

    # Check if Homebrew is installed, if not, install it
    if ! command -v brew &> /dev/null; then
        echo "Homebrew not found, installing..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi

    # Update brew
    brew update

    # Install dependencies
    brew install \
        node \
        php \
        tree \
        composer \
        ddev \
        git \
        zsh

    # Install Laravel globally via Composer
    composer global require laravel/installer

# Install NVM (Node Version Manager)
    if [ ! -d "$HOME/.nvm" ]; then
        echo "Installing NVM..."
        curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.5/install.sh | bash
        # Load NVM in current session
        export NVM_DIR="$HOME/.nvm"
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    else
        echo "NVM is already installed"
    fi

    # Install latest LTS version of Node.js using NVM
    if ! command -v node &> /dev/null; then
        echo "Installing Node.js and npm using NVM..."
        nvm install --lts
    else
        echo "Node.js is already installed"
    fi

    # Install Oh-My-Zsh if not already installed
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        echo "Installing Oh-My-Zsh..."
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    else
        echo "Oh-My-Zsh is already installed"
    fi
else
    echo "Unsupported OS: $OSTYPE"
    exit 1
fi

echo "Installation complete!"
