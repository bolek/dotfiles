#!/bin/sh
#
# iTerm key bindings: write iterm/keys.plist into iTerm's settings.
#   iterm/install.sh          apply (does nothing when they already match)
#   iterm/install.sh --save   copy the current iTerm bindings into keys.plist
#
# macOS python3 comes with the Xcode Command Line Tools, which bootstrap needs.

cd "$(dirname "$0")" || exit 1
case "$1" in
  --save) exec /usr/bin/python3 -I keys.py save ;;
  *) exec /usr/bin/python3 -I keys.py apply ;;
esac
