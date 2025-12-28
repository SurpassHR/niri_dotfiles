#!/bin/bash

# 1. 获取数据并彻底清理掉任何可能存在的空白/特殊字符
info=$(nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv,noheader,nounits | tr -d '[:space:]')
load=$(echo "$info" | cut -d ',' -f 1)
mem_mb=$(echo "$info" | cut -d ',' -f 2)

# 2. 将 MB 转换为 GB (保留两位小数)
mem_gb=$(awk "BEGIN {printf \"%.2f\", $mem_mb / 1024}")

# 3. 获取完整输出
full_smi=$(nvidia-smi)

# 4. 使用 jq -c 强制输出为单行紧凑格式
# 加入了 📟 Emoji 图标，并将单位改为 GB
jq -c -n \
  --arg text "📟 ${load}% ⚡ ${mem_gb}GB" \
  --arg tooltip "<tt>${full_smi}</tt>" \
  '{"text": $text, "tooltip": $tooltip}'