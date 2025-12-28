#!/bin/bash
# 文件位置: $HOME/.config/niri/scripts/session_recorder.sh

# 1. 防止重复运行 (文件锁)
exec 200>"/tmp/niri-session-recorder.lock"
flock -n -x 200 || exit 1

OUTPUT_FILE="$HOME/.cache/niri-last-session"
BLACKLIST_FILE="$HOME/.config/niri/restore-blacklist.txt"

prepare_blacklist() {
    local clean_list=$(mktemp)
    if [ -f "$BLACKLIST_FILE" ]; then
        sed '/^\s*#/d;/^\s*$/d' "$BLACKLIST_FILE" > "$clean_list"
    else
        touch "$clean_list"
    fi
    echo "$clean_list"
}

sleep 10  # 初始延时，确保 Niri 启动完成

while true; do
    # --- 关键修改开始 ---

    # 尝试获取窗口信息，同时捕获标准输出和错误代码
    # 如果 Niri 已经关闭，这个命令会失败 (返回非0状态码)
    WINDOW_OUTPUT=$(niri msg windows 2>/dev/null)
    EXIT_CODE=$?

    # 如果 niri msg 命令执行失败，说明 Niri 会话已结束
    if [ $EXIT_CODE -ne 0 ]; then
        # 此时千万不要更新文件，直接退出脚本，保留上次的记录
        exit 0
    fi

    # --- 关键修改结束 ---

    RAW_LIST=$(mktemp)

    # 从 WINDOW_OUTPUT 变量中提取 PID (不再重复执行命令)
    PIDS=$(echo "$WINDOW_OUTPUT" | awk '/PID:/ {print $2}')

    if [ -n "$PIDS" ]; then
        for pid in $PIDS; do
            if [ -f "/proc/$pid/cmdline" ]; then
                cmd=$(tr '\0' ' ' < /proc/$pid/cmdline | sed 's/ *$//')
                if [ -n "$cmd" ]; then
                    echo "$cmd" >> "$RAW_LIST"
                fi
            fi
        done
    fi

    if [ -s "$RAW_LIST" ]; then
        CLEAN_BLACKLIST=$(prepare_blacklist)
        if [ -s "$CLEAN_BLACKLIST" ]; then
            grep -v -f "$CLEAN_BLACKLIST" "$RAW_LIST" | sort -u > "$OUTPUT_FILE"
        else
            sort -u "$RAW_LIST" > "$OUTPUT_FILE"
        fi
        rm "$CLEAN_BLACKLIST"
    else
        # 只有在 Niri 活着，且确实没有窗口时，才清空文件
        # 如果你希望“即使关掉所有窗口，重启也恢复上次有窗口的状态”，可以注释掉下面这行
        > "$OUTPUT_FILE"
    fi

    rm "$RAW_LIST"

    sleep 5
done