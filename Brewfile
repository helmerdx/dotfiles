tap "adoptopenjdk/openjdk"
tap "ngrok/ngrok"

# Fonts first
cask "font-caskaydia-cove-nerd-font"
cask "font-fantasque-sans-mono-nerd-font"
cask "font-fira-code-nerd-font"
cask "font-im-writing-nerd-font"
cask "font-intel-one-mono"
cask "font-jetbrains-mono-nerd-font"
cask "font-recursive-mono-nerd-font"
cask "font-victor-mono-nerd-font"

brew "awscli"
brew "bat"
brew "cmatrix"
brew "curl"
brew "ctags"
brew "cmake" # Required for tmux plugins
brew "diff-so-fancy"
brew "git"
brew "git-delta"
brew "direnv"
brew "eza"
brew "fd"
brew "fzf"
brew "gh"
brew "gnupg"
brew "go"
brew "gotop"
brew "htop"
brew "hermes-agent"
brew "httpie"
brew "imagemagick"
brew "jq"
brew "lazygit"
brew "mise"
brew "lazydocker"
brew "tree-sitter"
brew "neovim"
brew "pre-commit"
brew "pi-coding-agent"
brew "ripgrep"
brew "skillshare"
brew "starship"
brew "the_silver_searcher"
brew "tlrc"
brew "tmux"
brew "tree"
brew "vim"
brew "wget"
brew "yq"
brew "zsh"
brew "rust"
brew "rustup"
brew "zoxide"

cask "alacritty"
cask "neovide"
# Homebrew packages the desktop app; install its separate core if missing.
cask "herdr-app", postinstall: <<~'SH'
  /bin/bash -o pipefail -c '
    command -v herdr-core >/dev/null 2>&1 ||
      [ -x "$HOME/.local/bin/herdr-core" ] ||
      curl -fsSL https://releases.herdr.dev/core/install.sh | /bin/sh
  '
SH
cask "kitty"
