#!/bin/sh
#
# Antigravity CLI (agy). Updates itself; installs to ~/.local/bin/agy.

set -e

if ! command -v agy >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/agy" ]; then
  echo "› installing Antigravity CLI"
  # The installer appends PATH lines to ~/.zshrc and ~/.zprofile, which link
  # into this public repo. A throwaway HOME keeps them out.
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL https://antigravity.google/cli/install.sh -o "$tmp/install.sh"
  # shellcheck disable=SC2097,SC2098  # --dir is meant to use the real HOME
  HOME="$tmp" bash "$tmp/install.sh" --dir "$HOME/.local/bin"
fi
