#!/bin/bash
# 文件位置: $HOME/.config/niri/scripts/session_restore.sh

INPUT_FILE="$HOME/.cache/niri-last-session"

sleep 5

if [ -f "$INPUT_FILE" ]; then
    notify-send "正在恢复上次会话..."

    while IFS= read -r cmd; do
        if [ -n "$cmd" ]; then
            notify-send "恢复: $cmd"

            # 使用 setsid 和 nohup 在后台启动，确保它不依赖于此脚本的生命周期
            # > /dev/null 2>&1 屏蔽输出，防止日志塞满
            setsid nohup $cmd > /dev/null 2>&1 &

            # 稍微等待，防止瞬间 CPU 爆炸
            sleep 1
        fi
    done < "$INPUT_FILE"
else
    notify-send "没有找到上次的会话记录。"
fi