# Set the Zsh configuration directory for Oh My Zsh
export ZSH=$HOME/.oh-my-zsh

# Set the theme for Oh My Zsh. You can change this to any theme you like.
ZSH_THEME="robbyrussell"

# Enable plugins for Oh My Zsh.
plugins=(git)

# Source the Oh My Zsh script to apply the configurations
source $ZSH/oh-my-zsh.sh

# Aliases for Oh My Zsh
alias pa="php artisan"

# Set the NVM configuration directory
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Set the Composer configuration directory
export PATH="$HOME/.config/composer/vendor/bin:$PATH"
