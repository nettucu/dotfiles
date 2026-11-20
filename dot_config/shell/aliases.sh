# vim: ft=zsh sw=2 ts=2 sts=2 et
if command -v lsd >/dev/null 2>&1; then
  alias ls='lsd --group-directories-first -F'
elif ls --group-directories-first / >/dev/null 2>&1; then
  alias ls='ls --group-directories-first --color=auto -F'
else
  alias ls='ls -GF'
fi

alias l='ls -l'
alias la='ls -a'
alias lla='ls -la'
alias lt='ls --tree'
alias targetcli='sudo podman run --rm -it \
  --privileged \
  --net=host \
  -v /dev:/dev \
  -v /sys/kernel/config:/sys/kernel/config \
  -v /lib/modules:/lib/modules:ro \
  -v /run:/run \
  -v /opt/iscsi-manager/config:/etc/rtslib-fb-target \
  -v /opt/iscsi-manager/prefs:/root/.targetcli \
  local/targetcli:stable'

# replace cat with bat if installed
command -v bat >/dev/null 2>&1 && alias cat='bat'

# some features are missing so not replacing
#command -v fd >/dev/null 2>&1 && alias find="fd -H"
[[ $SHELL == *zsh ]] && command -v fd >/dev/null 2>&1 && alias find="noglob fd -H"

# if we use kitty as terminal then we want to use the kitty specific aliases
if [[ "$TERM" = "xterm-kitty" ]]; then
  alias d="kitten diff"
  # plain ssh stays OpenSSH-multiplexed (see ~/.ssh/config); use kssh for terminfo/shell-integration copy
  alias kssh="kitty +kitten ssh"
  alias icat="kitty +kitten icat"
fi

alias skills='npx skills'

alias claude-course='CLAUDE_CONFIG_DIR=$HOME/.claude-course claude'
