#!/bin/sh
#
# Link ~/.ssh/config to this repo, the 1Password SSH agent config and the public
# keys in ssh/keys/ to the private overlay when it is cloned (existing files are
# backed up to *.bak).

set -e
src="$(cd "$(dirname "$0")" && pwd -P)"
private="${DOTFILES_PRIVATE:-$HOME/.dotfiles-private}"

link() {
  [ "$(readlink "$2")" = "$1" ] && return
  mkdir -p "$(dirname "$2")"
  [ -e "$2" ] && mv "$2" "$2.bak"
  ln -s "$1" "$2"
  echo "› linked $2"
}

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
link "$src/config" "$HOME/.ssh/config"

if [ -f "$private/1Password/agent.toml" ]; then
  link "$private/1Password/agent.toml" "$HOME/.config/1Password/ssh/agent.toml"
fi

# Public keys for hosts whose private key is in 1Password (private ssh/keys/).
# "ssh -i <public key>" makes ssh ask the 1Password agent to sign. Tools that
# need a fixed key path (ansible inventories, scripts) keep working.
for key in "$private"/ssh/keys/*; do
  [ -f "$key" ] && link "$key" "$HOME/.ssh/$(basename "$key")"
done
