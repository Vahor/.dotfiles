export CONFIG_HOME="$HOME/.dotfiles/config"
export ZSH_HOME="$HOME/.dotfiles/zsh"

source "$CONFIG_HOME/alias"
source "$CONFIG_HOME/env"
source "$CONFIG_HOME/paths"

source_if_exists "$CONFIG_HOME/alias.personal"
source_if_exists "$ZSH_HOME/.zshrc_current"


export DOTFILES="$HOME/.dotfiles"

export PATH="$HOME/.bun/bin:$PATH"
export HOMEBREW_NO_AUTO_UPDATE="${HOMEBREW_NO_AUTO_UPDATE:-1}"

update_starship_worktree() {
  unset STARSHIP_WORKTREE
  local root=${PWD:A} worktree
  while [[ $root != / && ! -e $root/.git ]]; do
    root=${root:h}
  done

  # Linked worktrees and submodules both use a .git file.
  [[ -f $root/.git ]] || return 0
  worktree=$(git-worktree-name) || return 0
  [[ -z $worktree ]] || export STARSHIP_WORKTREE="$worktree"
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd update_starship_worktree
update_starship_worktree

eval "$(starship init zsh)"

zsh_functions="$HOME/.dotfiles/zsh/functions"
source_if_exists "$zsh_functions/lazy-conda-init.zsh"
source_if_exists "$zsh_functions/oh-my-zsh.zsh"
unset zsh_functions

# https://mise.jdx.dev/getting-started.html
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

if [[ -t 0 ]] && command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

# https://direnv.net/
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

bindkey "^[[1;5C" forward-word
bindkey "^[[1;5D" backward-word
export PATH="$HOME/.spin/bin:$PATH"

if [[ -z "$TMUX" && -z "$ZSH_EXECUTION_STRING" ]] && command -v tmux >/dev/null 2>&1; then
  tmux new-session -A -s default
fi
