#!/bin/bash

TRASH_DIR="$HOME/.local/share/Trash/files"

# 获取垃圾桶大小
trash_size=$(du -sh "$TRASH_DIR" 2>/dev/null | awk '{print $1}')
[ -z "$trash_size" ] && trash_size="0"

# 用 jq 构造 JSON
jq -n -c \
  --arg text "🗑️" \
  --arg tooltip "Trash size: $trash_size" \
  --arg class "trash" \
  '{text: $text, tooltip: $tooltip, class: $class}'
