# -*- mode: sh -*-
###############################################################################
# DOMAIN: macos  —  loaded when $TYNET_OS == osx.
#
# Merges osx/{exports,aliases,functions,rc}.zsh.
###############################################################################

# ============================================================================
# exports
# ============================================================================
# solarized ls colours (BSD ls)
export LSCOLORS=exfxfeaeBxxehehbadacea

# Homebrew environment, fork-free replacement for `eval "$(brew shellenv)"`
# in ~/.zprofile (that forks brew on every login). Fixed Apple-silicon paths;
# no-op if the environment is already set (e.g. a login shell that still runs
# shellenv) or Homebrew isn't at /opt/homebrew. Interactive shells only —
# init.zsh returns early otherwise. fpath is handled in lib/plugins.zsh.
if [[ -z $HOMEBREW_PREFIX && -d /opt/homebrew ]]; then
  export HOMEBREW_PREFIX=/opt/homebrew
  export HOMEBREW_CELLAR=/opt/homebrew/Cellar
  export HOMEBREW_REPOSITORY=/opt/homebrew
  path=( /opt/homebrew/bin /opt/homebrew/sbin $path )
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
fi

# ============================================================================
# aliases — BSD ls
# ============================================================================
alias ls='ls -hG'
alias ll='ls -lhG'
alias la='ls -alhG'
alias lt='ls -ltG'
alias lll='ls -alhG | less'
alias llm='ls -alhG | more'

# aliases — applications
[[ -d /Applications/SourceTree.app ]] && alias st='open -a SourceTree'
[[ -d "/Applications/Google Chrome.app" ]] && alias chrome='open -a "Google Chrome"'

# ============================================================================
# command-not-found  (Homebrew tap; path hardcoded, no `brew` shell-out)
# ============================================================================
() {
  local h=/opt/homebrew/Library/Homebrew/command-not-found/handler.sh
  if [[ -r $h ]]; then
    export HOMEBREW_COMMAND_NOT_FOUND_HANDLER="$h"
    source "$h"
  fi
}

# ============================================================================
# Ghostty config editor -> MacVim
#   Ghostty's cmd+, hands its config file to the macOS default plain-text
#   handler, not $EDITOR. Point public.plain-text at MacVim.
#   Gated by a once-daily sentinel so re-launched shells pay nothing.
###############################################################################
() {
  local stamp="${XDG_CACHE_HOME:-$HOME/.cache}/tynet/duti-checked"
  [[ -n ${stamp}(Nmh-24) ]] && return          # checked < 24h ago
  command -v duti &>/dev/null || return
  [[ -d /Applications/MacVim.app ]] || return

  if [[ "$(duti -d public.plain-text 2>/dev/null)" != org.vim.MacVim ]]; then
    duti -s org.vim.MacVim public.plain-text all
  fi
  mkdir -p "${stamp:h}" && touch "$stamp"
}
