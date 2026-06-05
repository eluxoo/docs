#!/bin/bash
#
# SessionStart hook for Claude Code on the web.
#
# Sets up the environment so that linting (`npm run lint`) and tests
# (`npm test`) can run in remote web sessions:
#   1. Installs nvm + the Node.js version pinned in `.node-version` (16.2.0).
#   2. Installs npm dependencies (with --legacy-peer-deps, required by this
#      repo's older peer-dependency graph).
#   3. Produces a Next.js production build (`.next`) so jest's globalSetup
#      doesn't have to dev-compile the whole site on every test run.
#
# It persists the Node.js path into the session via $CLAUDE_ENV_FILE so all
# subsequent commands in the session use the pinned Node version.
#
# The hook is idempotent: re-running it skips work that's already done.
set -euo pipefail

# Only run in the remote (Claude Code on the web) environment.
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "$CLAUDE_PROJECT_DIR"

NODE_VERSION="$(cat .node-version)"
export NVM_DIR="$HOME/.nvm"

# 1. Install nvm if it isn't already present.
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  echo "Installing nvm..."
  curl -fsSL -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash
fi

# Load nvm into this shell.
# shellcheck disable=SC1091
\. "$NVM_DIR/nvm.sh"

# 2. Install and activate the pinned Node.js version (idempotent).
echo "Installing Node.js v${NODE_VERSION} (from .node-version)..."
nvm install "$NODE_VERSION"
nvm use "$NODE_VERSION"

# 3. Persist the Node.js path for the rest of the session.
NODE_BIN_DIR="$NVM_DIR/versions/node/v${NODE_VERSION}/bin"
{
  echo "export NVM_DIR=\"$NVM_DIR\""
  echo "export PATH=\"${NODE_BIN_DIR}:\$PATH\""
} >> "$CLAUDE_ENV_FILE"

echo "Using node $(node -v) / npm $(npm -v)"

# 4. Install dependencies. --legacy-peer-deps is required because several of
#    this repo's dev dependencies declare conflicting eslint peer ranges.
echo "Installing npm dependencies..."
npm install --legacy-peer-deps

# 5. Produce a production Next.js build so jest doesn't dev-compile the whole
#    site on every run. Skip if a build already exists (e.g. on session resume).
if [ ! -f .next/BUILD_ID ]; then
  echo "Building the site (next build)..."
  NODE_OPTIONS='--max_old_space_size=4096' npm run build
else
  echo "Existing Next.js build found; skipping build."
fi

echo "Setup complete."
