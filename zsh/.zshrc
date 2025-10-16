# Locale fix
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Set the Zsh configuration directory for Oh My Zsh
export ZSH=$HOME/.oh-my-zsh
export PATH="$HOME/.local/bin:$PATH"

# Set the theme for Oh My Zsh. You can change this to any theme you like.
ZSH_THEME="robbyrussell"

# Enable plugins for Oh My Zsh.
plugins=(git)

# Source the Oh My Zsh script to apply the configurations
source $ZSH/oh-my-zsh.sh

# Aliases for Oh My Zsh
alias pa="php artisan"
alias odoocker-start='docker compose up -d --build && sudo docker compose logs odoo'
alias odoocker-stop='docker compose down'
alias odoocker-restart='odoocker-stop && odoocker-start'
alias odoocker-logs='docker compose logs -f --tail odoo'
alias odoocker-restart-logs='odoocker-restart && odoocker-logs'
alias odoocker-remove-all='docker compose down -v'

# Set the NVM configuration directory
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Set the Composer configuration directory
export PATH="$HOME/.config/composer/vendor/bin:$PATH"

# --------------------------------------------------
# JetBrains IDE launchers
# --------------------------------------------------

# If you installed via JetBrains Toolbox
if [ -d "$HOME/.local/share/JetBrains/Toolbox/scripts" ]; then
  export PATH="$HOME/.local/share/JetBrains/Toolbox/scripts:$PATH"
fi

# If you installed manually (tar.gz under /opt for example)
if [ -d "/opt/pycharm/bin" ]; then
  alias pycharm="sh /opt/pycharm/bin/pycharm.sh"
fi

if [ -d "/opt/webstorm/bin" ]; then
  alias webstorm="sh /opt/webstorm/bin/webstorm.sh"
fi

# Created by `pipx` on 2025-10-13 09:21:37
export PATH="$PATH:/home/cc-3/.local/bin"
