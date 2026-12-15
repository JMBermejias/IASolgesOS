# IASolgesOS zsh minimal
autoload -Uz compinit && compinit
setopt hist_ignore_dups share_history
HISTFILE=~/.zsh_history
HISTSIZE=10000
PROMPT='%F{158}%n@%m%f:%~ %# '
alias ls='ls --color=auto'
alias ll='ls -lah'
alias ..='cd ..'
alias snap='sudo iasol-snap'
alias update='sudo iasol-update'
alias recover='sudo iasol-recover'
alias ai='iasol-ai'
alias oc='opencode'
alias pi='pi'
alias vim='nvim'
