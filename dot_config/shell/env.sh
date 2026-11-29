# XDG compliant directories
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-${HOME}/.config}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:-${HOME}/.cache}
export XDG_DATA_HOME=${XDG_DATA_HOME:-${HOME}/.local/share}

# totally dislike nano :)
command -v nvim >/dev/null 2>&1 && export EDITOR="nvim" || export EDITOR="vim"
export VISUAL="${EDITOR}"

# SSH agent: keys come from KeePassXC. macOS launchd provides the agent; on Linux
# fall back to the systemd user unit (systemctl --user enable --now ssh-agent.socket).
if [[ -z "${SSH_AUTH_SOCK:-}" && -S "${XDG_RUNTIME_DIR:-}/ssh-agent.socket" ]]; then
  export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR}/ssh-agent.socket"
fi

# Prefer GNU utilities from Homebrew on macOS.
if [[ "$(uname)" == "Darwin" ]]; then
  if [[ -d "/opt/homebrew" ]]; then
    export BREW_PREFIX="/opt/homebrew"
  elif [[ -d "/usr/local" && -x "/usr/local/bin/brew" ]]; then
    export BREW_PREFIX="/usr/local"
  fi

  if [[ -n "${BREW_PREFIX}" ]]; then
    # GNU utilities - only prepend if they exist.
    # We only target known GNU utility packages to avoid slow loops.
    for pkg in coreutils findutils gnu-sed gnu-tar grep; do
      gnubin="${BREW_PREFIX}/opt/${pkg}/libexec/gnubin"
      [[ -d "${gnubin}" ]] && path_prepend "${gnubin}"
      gnuman="${BREW_PREFIX}/opt/${pkg}/libexec/gnuman"
      [[ -d "${gnuman}" ]] && export MANPATH="${gnuman}${MANPATH:+:${MANPATH}}"
    done
  fi
fi

# dircolors (Linux) / gdircolors (macOS via coreutils)
if command -v dircolors >/dev/null 2>&1; then
  eval $(dircolors ${XDG_CONFIG_HOME:-$HOME/.config}/dircolors/LS_COLORS)
elif command -v gdircolors >/dev/null 2>&1; then
  eval $(gdircolors ${XDG_CONFIG_HOME:-$HOME/.config}/dircolors/LS_COLORS)
fi

# fd find replacement options
export FD_OPTIONS="--follow --exclude .git"

# fuzzy search options
export FZF_DEFAULT_OPTS="--no-mouse --height 50% -1 --reverse --multi --inline-info \
    --preview='[[ \$( file --mime {} ) =~ binary ]] && echo {} is a binary file || ( bat --style=numbers --colors=always {} || cat {} ) 2>/dev/null | head -300' \
    --preview-window='right:hidden:wrap' --bind='f3:execute(bat --style=numbers {} || less -f {}),f2:toggle-preview,ctrl-d:half-page-down,ctrl-u:half-page-up,ctrl-a:select-all+accept,ctrl-y:execute-silent(echo {+} | pbcopy )'"
export FZF_DEFAULT_COMMAND="git ls-files --cached --others --exclude-standard | fd --type f --type l $FD_OPTIONS"
export FZF_CTRL_T_COMMAND="fd $FD_OPTIONS"
export FZF_ALT_C_COMMAND="fd --type d $FD_OPTIONS"

# bat = cat replacement
export BAT_PAGER="less -R"

# CHROOT for AUR
if [[ "$(uname)" != "Darwin" ]]; then
  export CHROOT="${HOME}/work/arch/chroot"
fi

# FIX for missing VAAPI driver
# export LIBVA_DRIVER_NAME=vdpau

# harness-mee default language
export HARNESS_MEM_LANG=en
export HARNESS_MEM_EMBEDDING_EAGER=1

[[ -f ~/.harness-mem/harness-mem.env ]] && source ~/.harness-mem/harness-mem.env

# set sp that the sharp npm pachage ignores the system libvips
export SHARP_IGNORE_GLOBAL_LIBVIPS=1
