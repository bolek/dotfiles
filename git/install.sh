#!/bin/sh
#
# This repo is public, so keep private information out of it:
# - Turn on its own git hooks (.githooks): a gitleaks scan for secrets and
#   private information before each commit and push.
# - Commit as the GitHub noreply address, not the work email that
#   ~/.gitconfig.local sets, and let git verify those signatures locally.

cd "$(dirname "$0")/.." || exit 1
noreply="2031342+bolek@users.noreply.github.com"

if [ "$(git config core.hooksPath)" != .githooks ]; then
  git config core.hooksPath .githooks
  echo "› git hooks: .githooks (gitleaks before commit and push)"
fi

if [ "$(git config --local user.email)" != "$noreply" ]; then
  git config --local user.email "$noreply"
  echo "› dotfiles commit email: $noreply"
fi

# Same key as script/setup-signing adds for the main email.
signers=$(git config gpg.ssh.allowedSignersFile)
key=$(git config user.signingkey)
if [ -n "$signers" ] && [ -n "$key" ] && [ -f "$signers" ]; then
  line="$noreply namespaces=\"git\" $key"
  grep -qxF "$line" "$signers" || {
    echo "$line" >>"$signers"
    echo "› $noreply is in $signers"
  }
fi
