#!/usr/bin/env bash
# Claude Code Orchestrate Skills installer
# Copies commands/*.md into ~/.claude/commands/

set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/commands"
DEST_DIR="${HOME}/.claude/commands"

if [[ ! -d "${SRC_DIR}" ]]; then
  echo "❌ commands/ directory not found at ${SRC_DIR}"
  exit 1
fi

mkdir -p "${DEST_DIR}"

echo "📁 Installing orchestrate commands to ${DEST_DIR}"
for f in "${SRC_DIR}"/orchestrate_*.md; do
  name="$(basename "${f}")"
  if [[ -e "${DEST_DIR}/${name}" ]]; then
    echo "  ⚠️  ${name} already exists. Overwrite? [y/N]"
    read -r ans
    if [[ "${ans}" != "y" && "${ans}" != "Y" ]]; then
      echo "  ↪ Skipped ${name}"
      continue
    fi
  fi
  cp "${f}" "${DEST_DIR}/${name}"
  echo "  ✅ Installed ${name}"
done

echo ""
echo "✨ Done. Restart Claude Code to load the new slash commands:"
echo "   /orchestrate_plan, /orchestrate_fix, /orchestrate_qa"
