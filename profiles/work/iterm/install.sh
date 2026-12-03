#!/bin/sh
#
# Copy the work iTerm profiles (connections to work hosts) from the private
# overlay into iTerm's Dynamic Profiles folder. iTerm loads them at once.
# They are copied, not linked: iTerm may not see a change behind a symlink.

private="${DOTFILES_PRIVATE:-$HOME/.dotfiles-private}"
dir="$HOME/Library/Application Support/iTerm2/DynamicProfiles"

for src in "$private"/iterm/*.json; do
  [ -f "$src" ] || continue
  dst="$dir/dotfiles-$(basename "$src")"
  cmp -s "$src" "$dst" && continue
  mkdir -p "$dir"
  cp "$src" "$dst"
  echo "› iTerm profiles: $dst"
done
