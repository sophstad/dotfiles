#!/bin/sh
set -eu

if command -v pnpm >/dev/null 2>&1; then
  exit 0
fi

# curl -fsSL https://get.pnpm.io/install.sh | env PNPM_NO_MODIFY_PATH=1 sh -
wget -qO- https://get.pnpm.io | sh -
