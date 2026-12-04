#!/bin/sh
#
# gh extensions (gh/extensions) and the gh-dash config from the private overlay.
# Extensions need a GitHub login. Before gh auth login, this step only says so.

src="$(cd "$(dirname "$0")" && pwd -P)"
private="${DOTFILES_PRIVATE:-$HOME/.dotfiles-private}"

link() {
  [ "$(readlink "$2")" = "$1" ] && return
  mkdir -p "$(dirname "$2")"
  [ -e "$2" ] && mv "$2" "$2.bak"
  ln -s "$1" "$2"
  echo "› linked $2"
}

# gh-dash config and its scripts (every file in the private gh-dash/ folder)
for f in "$private"/gh-dash/*; do
  [ -f "$f" ] && link "$f" "$HOME/.config/gh-dash/$(basename "$f")"
done

command -v gh >/dev/null || exit 0
if ! gh auth status -h github.com >/dev/null 2>&1; then
  echo "  gh extensions: log in first (gh auth login), then run dot"
  exit 0
fi

installed=$(gh extension list 2>/dev/null | cut -f2)
sed -e 's/#.*//' -e 's/[[:space:]]//g' "$src/extensions" | grep -v '^$' | while read -r ext; do
  echo "$installed" | grep -qxF "$ext" && continue
  gh extension install "$ext" && echo "› gh extension: installed $ext"
done
gh extension upgrade --all >/dev/null 2>&1 || echo "  gh extensions: upgrade failed (run gh extension upgrade --all)"
