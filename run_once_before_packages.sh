#!/bin/sh
set -e
if [ "$(uname)" = Darwin ]; then
  brew install zsh-completions zsh-autosuggestions zsh-syntax-highlighting
else
  sudo apt-get update
  sudo apt-get install -y zsh tmux fzf zoxide eza bat ripgrep curl rsync zsh-autosuggestions zsh-syntax-highlighting
  sudo apt-get install -y starship || curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
fi
