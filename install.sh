#!/bin/bash
# AgDR Remote Installer
# Install AgDR integrations without cloning the repo manually.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/me2resh/agent-decision-record/main/install.sh | bash -s -- --all
#   curl -fsSL https://raw.githubusercontent.com/me2resh/agent-decision-record/main/install.sh | bash -s -- --cursor --copilot
#   curl -fsSL https://raw.githubusercontent.com/me2resh/agent-decision-record/main/install.sh | bash -s -- --target /path/to/project --all

set -e

REPO="https://github.com/me2resh/agent-decision-record.git"
TMPDIR="$(mktemp -d)"

cleanup() { rm -rf "$TMPDIR"; }
trap cleanup EXIT

git clone --quiet --depth 1 "$REPO" "$TMPDIR/agdr"

# Default --target to current directory if not specified
HAS_TARGET=false
for arg in "$@"; do
    if [ "$arg" = "--target" ]; then
        HAS_TARGET=true
        break
    fi
done

if [ "$HAS_TARGET" = false ]; then
    "$TMPDIR/agdr/setup.sh" --target "$(pwd)" "$@"
else
    "$TMPDIR/agdr/setup.sh" "$@"
fi
