#!/bin/zsh

# Full data and website build. Run this after editing anything under data/.
#
# Steps:
#   1. fetch_og_data.sh       — fetch OG metadata for any URLs not yet cached
#   2. capture_screenshots.sh — capture screenshots for any URLs not yet cached
#   3. build.py               — validate data/, write assets/catalog.json and site/,
#                               build the Pagefind search index, write the fingerprint
#
# First run creates scripts/.venv (Python) and scripts/node_modules (Pagefind).
#
# One-time setup per clone, so pushes with a stale build are refused:
#   git config core.hooksPath scripts/hooks
#
# Preview the site locally:   .venv/bin/python build.py --serve
# Reassign paths/categories:  ANTHROPIC_API_KEY=... .venv/bin/python suggest/suggest_assignments.py

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

if [[ ! -x .venv/bin/python ]]; then
  echo "=== Setup: Python venv ==="
  python3 -m venv .venv
  .venv/bin/pip install -q -r requirements.txt
fi
if [[ ! -d node_modules ]]; then
  echo "=== Setup: npm ci ==="
  npm ci --silent
fi

echo "=== Step 1: Fetch OG metadata ==="
./fetch_og_data.sh

echo ""
echo "=== Step 2: Capture screenshots ==="
./capture_screenshots.sh

echo ""
echo "=== Step 3: Build catalog.json and site/ ==="
.venv/bin/python build.py

echo ""
echo "All done. Commit data/, assets/catalog.json, assets/screenshots/ and site/."
