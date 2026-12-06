# Shared shortcuts inspired by Omarchy. Source after its shell defaults.
unalias ff eff n 2>/dev/null || true

ff() {
  command fzf --preview 'bat --style=numbers --color=always --line-range :500 -- {}' "$@"
}

eff() {
  local selected_file
  selected_file=$(ff +m) || return
  [[ -n $selected_file ]] || return 1
  command nvim "$@" -- "$selected_file"
}

n() {
  if (( $# == 0 )); then
    command nvim .
  else
    command nvim "$@"
  fi
}

if [[ $OSTYPE == darwin* ]]; then
  alias nv='neovide --reuse-instance'
else
  alias nv='neovide'
fi
alias h='herdr'

if command -v eza >/dev/null 2>&1; then
  alias lta='eza --tree --level=2 --long --icons=auto --git --all'
fi
