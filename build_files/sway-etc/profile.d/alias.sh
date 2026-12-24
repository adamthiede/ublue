alias push='git push origin `git branch --show-current`'
alias pull='git pull origin `git branch --show-current` --prune'
alias master='git checkout master||git checkout main && git pull --prune'
alias tb='nc termbin.com 9999'
alias myip='curl -s ipconfig.io'
[ -f /usr/bin/nvim ] && alias vim='nvim' && export EDITOR=nvim
