# -*- mode: sh -*-
###############################################################################
# FILE: lib/plugins.zsh
#
# fpath wiring + third-party plugin helpers.
# Sourced BEFORE compinit so completion dirs are on fpath in time.
# Sets the Homebrew environment (one `brew shellenv` fork, ~20ms) — needed this
# early because fpath and plugin paths below depend on $HOMEBREW_PREFIX.
###############################################################################

# No-op if already set (e.g. by ~/.zprofile) or Homebrew isn't installed.
[[ -z $HOMEBREW_PREFIX && -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

# completion function directories (must precede compinit)
fpath=(
  $HOMEBREW_PREFIX/share/zsh-completions(N)
  $HOMEBREW_PREFIX/share/zsh/site-functions(N)
  "$TYNET_HOME/functions"(N)
  $fpath
)

# autoload extensionless function files dropped in functions/
if [[ -d "$TYNET_HOME/functions" ]]; then
  autoload -Uz "$TYNET_HOME"/functions/*(N.:t)
fi

###############################################################################
# fast-syntax-highlighting — invoked LAST by init.zsh via this helper.
# (Homebrew: `brew install zsh-fast-syntax-highlighting`.)
###############################################################################
tynet_load_fsh() {
  local f="$HOMEBREW_PREFIX/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
  [[ -r $f ]] && source "$f"
}

# Optional: zsh-autosuggestions, if ever installed via brew.
if [[ -r "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
