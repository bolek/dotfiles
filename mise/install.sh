#!/bin/sh
#
# Link the global mise config, and retire ~/.tool-versions: mise reads it as
# the config of $HOME, so it would override the global versions everywhere.

set -e
src="$(cd "$(dirname "$0")" && pwd -P)/config.toml"
dst="$HOME/.config/mise/config.toml"

mkdir -p "$(dirname "$dst")"
if [ "$(readlink "$dst")" != "$src" ]; then
  [ -e "$dst" ] && mv "$dst" "$dst.bak"
  ln -s "$src" "$dst"
  echo "› linked $dst"
fi

if [ -f "$HOME/.tool-versions" ]; then
  mv "$HOME/.tool-versions" "$HOME/.tool-versions.bak"
  echo "› moved ~/.tool-versions to ~/.tool-versions.bak (global versions are in $dst)"
fi
