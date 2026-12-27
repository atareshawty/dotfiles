#!/usr/bin/env bash

mkdir -p ~/.claude

ln -sfn ~/src/atareshawty/dotfiles/.claude.userspace/CLAUDE.md ~/.claude/CLAUDE.md
ln -sfn ~/src/atareshawty/dotfiles/.claude.userspace/statusline.sh ~/.claude/statusline.sh

# Merge the status line setting into settings.json and keep all other settings.
settings=~/.claude/settings.json
[ -f "$settings" ] || echo '{}' > "$settings"
tmp=$(mktemp)
jq '.statusLine = {"type": "command", "command": "~/.claude/statusline.sh"}' "$settings" > "$tmp" && mv "$tmp" "$settings"
