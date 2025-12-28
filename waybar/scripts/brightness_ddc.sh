#!/bin/bash

# --- 配置区 ---
BUS=15               # 你的总线号是 15
STEP=5
CACHE_FILE="/tmp/waybar_brightness"
# --------------

# 函数：从硬件读取当前亮度
fetch_hardware_brightness() {
    val=$(ddcutil -b $BUS getvcp 10 --brief | awk '{print $4}')
    # 如果读取失败，给一个默认值 50
    if [[ -z "$val" ]]; then echo "50"; else echo "$val"; fi
}

# 确保缓存文件存在且不为空
if [ ! -s "$CACHE_FILE" ]; then
    fetch_hardware_brightness > "$CACHE_FILE"
fi

current=$(cat "$CACHE_FILE")

case $1 in
    get)
        # 返回 JSON 格式给 Waybar
        echo "{\"percentage\": $current}"
        ;;
    up)
        new=$((current + STEP))
        [ $new -gt 100 ] && new=100
        echo $new > "$CACHE_FILE"
        echo "{\"percentage\": $new}" # 立即反馈
        (ddcutil -b $BUS setvcp 10 $new --sleep-multiplier 0.1 &)
        pkill -RTMIN+1 waybar
        ;;
    down)
        new=$((current - STEP))
        [ $new -lt 0 ] && new=0
        echo $new > "$CACHE_FILE"
        echo "{\"percentage\": $new}" # 立即反馈
        (ddcutil -b $BUS setvcp 10 $new --sleep-multiplier 0.1 &)
        pkill -RTMIN+1 waybar
        ;;
esac