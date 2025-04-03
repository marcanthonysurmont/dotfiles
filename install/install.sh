#!/bin/bash

echo "Starting installation..."

# Update package lists
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    sudo apt update && sudo apt upgrade -y
elif [[ "$OSTYPE" == "darwin"* ]]; then
    brew update && brew upgrade
fi

# Install dependencies (Linux/macOS)
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    sudo apt install -y php composer curl tree zsh stow
elif [[ "$OSTYPE" == "darwin"* ]]; then
    brew install php composer curl tree zsh stow
fi

# Install NVM (only if it's not already installed)
if [[ ! -d "$HOME/.nvm" ]]; then
    echo "Installing NVM..."
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.5/install.sh | bash
else
    echo "NVM is already installed."
fi

# Ensure NVM is available in the script by sourcing .zshrc
if [ -f "$HOME/.zshrc" ]; then
    source "$HOME/.zshrc"
fi

# Install Node.js and npm
nvm install --lts
nvm use --lts

# Set LTS as the default version
nvm alias default lts/*

# Install global npm packages
npm install -g aicommits

# Install Laravel globally
composer global require laravel/installer

# Install DDEV
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    curl -fsSL https://raw.githubusercontent.com/ddev/ddev/master/scripts/install_ddev.sh | bash
elif [[ "$OSTYPE" == "darwin"* ]]; then
    brew install drud/ddev/ddev
fi

# Install Oh My Zsh if it's not already installed
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    echo "Installing Oh My Zsh..."
    git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
else
    echo "Oh My Zsh is already installed."
fi

# Change the default shell to Zsh
if [[ "$SHELL" != "$(which zsh)" ]]; then
    echo "Changing default shell to Zsh..."
    chsh -s $(which zsh)
    echo "Please log out and log back in to apply changes."
else
    echo "Zsh is already the default shell."
fi

# Set up symlinks for dotfiles using stow
echo "Setting up dotfiles with stow..."

# Change to the directory where your dotfiles are stored
cd ~/dotfiles

# Run stow for zsh and git directories
stow -t ~ zsh
stow -t ~ git

echo "Installation complete! 🎉"
