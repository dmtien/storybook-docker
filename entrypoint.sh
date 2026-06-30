#!/bin/sh
set -e

STORYBOOK_TYPE="${STORYBOOK_TYPE:-react}"
STORYBOOK_BUILDER="${STORYBOOK_BUILDER:-vite}"
STORYBOOK_PORT="${STORYBOOK_PORT:-6006}"

cd /app

if [ ! -f package.json ]; then
  echo "==> No project found in /app — creating one"
  npm init -y
fi

if [ ! -d .storybook ]; then
  echo "==> Scaffolding a brand-new Storybook project (type=$STORYBOOK_TYPE, builder=$STORYBOOK_BUILDER)"
  echo "    This runs once and writes the project files into the mounted ./storybook-app folder."
  npx --yes storybook@latest init \
    --yes \
    --type "$STORYBOOK_TYPE" \
    --builder "$STORYBOOK_BUILDER" \
    --no-dev \
    --disable-telemetry
else
  echo "==> Existing Storybook project found — making sure dependencies are installed"
  npm install
fi

echo "==> Starting Storybook headlessly on 0.0.0.0:${STORYBOOK_PORT}"
# --ci: skip interactive prompts and don't try to open a browser
exec npx storybook dev --ci --host 0.0.0.0 --port "$STORYBOOK_PORT"
