# -*- mode: sh -*-
###############################################################################
# DOMAIN: fivetran  —  OPT-IN. Not loaded unless activated.
#
# Activate on a machine:
#     mkdir -p ~/.config/tynet
#     echo fivetran >> ~/.config/tynet/domains
#     exec zsh
#
# Deactivate: remove the `fivetran` line from that file.
#
# Fivetran laptop toolchain: Java, gcloud, Rancher Desktop, openssl, node (nvm)
# and pyenv. Everything is guarded by a directory test and nothing forks at
# shell start — heavy inits are lazy (same shape as goenv in 30-tools.zsh).
# Secrets / tokens belong in ~/.config/tynet/work.local.zsh, not here.
###############################################################################

# ---------------------------------------------------------------------------
# exports
# ---------------------------------------------------------------------------
# JAVA_HOME without `/usr/libexec/java_home` (a fork). Bump the jdk name here
# when upgrading Zulu.
_tynet_fivetran_jdk=/Library/Java/JavaVirtualMachines/zulu-25.jdk/Contents/Home
[[ -d $_tynet_fivetran_jdk ]] && export JAVA_HOME=$_tynet_fivetran_jdk
unset _tynet_fivetran_jdk

# ---------------------------------------------------------------------------
# PATH
# ---------------------------------------------------------------------------
# Rancher Desktop CLI shims (docker, kubectl, nerdctl). Rancher also tries to
# append its own managed block to ~/.zshrc — safe to delete that block.
[[ -d $HOME/.rd/bin ]] && path=( $HOME/.rd/bin $path )

# Homebrew openssl ahead of the system one.
[[ -d $HOMEBREW_PREFIX/opt/openssl/bin ]] && path=( $HOMEBREW_PREFIX/opt/openssl/bin $path )

# Google Cloud SDK: path + completion (compinit has already run by now).
if [[ -d $HOME/google-cloud-sdk ]]; then
  source "$HOME/google-cloud-sdk/path.zsh.inc"
  source "$HOME/google-cloud-sdk/completion.zsh.inc"
fi

# pyenv (plain install in ~/.pyenv). Shims on PATH immediately; the slow
# `pyenv init` runs on first `pyenv` call. If the dbt domain is also active and
# found an anyenv pyenv, it wins and this block is skipped.
if [[ -z $PYENV_ROOT && -d $HOME/.pyenv ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  path=( $PYENV_ROOT/bin $path $PYENV_ROOT/shims )
  pyenv() {
    unfunction pyenv
    eval "$(command pyenv init - zsh)"
    pyenv "$@"
  }
fi

# nvm (lazy). The default node's bin dir goes on PATH directly (read from
# ~/.nvm/alias/default, no fork) so node/npm and global npm tools work at
# once; sourcing nvm.sh (~hundreds of ms) only happens on the first `nvm` call.
if [[ -s $HOME/.nvm/nvm.sh ]]; then
  export NVM_DIR="$HOME/.nvm"
  () {
    local ver
    [[ -r $NVM_DIR/alias/default ]] && ver="$(<$NVM_DIR/alias/default)"
    local -a dirs
    dirs=( $NVM_DIR/versions/node/v${ver#v}(N/) )
    (( $#dirs )) || dirs=( $NVM_DIR/versions/node/v*(N/On[1]) )
    (( $#dirs )) && path=( $dirs[1]/bin $path )
  }
  nvm() {
    unfunction nvm
    source "$NVM_DIR/nvm.sh"
    [[ -s $NVM_DIR/bash_completion ]] && source "$NVM_DIR/bash_completion"
    nvm "$@"
  }
fi
