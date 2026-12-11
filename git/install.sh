#!/bin/sh
#
# Turn on this repo's own git hooks (.githooks): a gitleaks scan for secrets
# and private information before each commit and push.

cd "$(dirname "$0")/.." || exit 1
if [ "$(git config core.hooksPath)" != .githooks ]; then
  git config core.hooksPath .githooks
  echo "› git hooks: .githooks (gitleaks before commit and push)"
fi
