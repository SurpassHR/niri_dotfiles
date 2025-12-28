#!/bin/bash

FUNCTION=$1
RESULT=$(pactl list short sinks | awk '{print $2}' | sed 's/^alsa_output\\.//')
# RESULT=alsa_output.usb-DSEA_A_S_EPOS_IMPACT_X5_A001720245002882-00.iec958-stereo
# alsa_output.usb-MV-SILICON_Redmi______________20190808-00.iec958-stereo
# alsa_output.pci-0000_01_00.1.hdmi-stereo

if [ $FUNCTION == "get" ]; then
    RESULT=$(echo "$RESULT" | while read -r line; do
        # 判断如果含有"Redmi"则输出为Redmi，否则输出原始行内容
        parsed_line=$(echo "$line" | sed 's/^alsa_output\.//')
        if echo "$parsed_line" | grep -q "Redmi"; then
            echo "Redmi Sound"
            continue
        elif echo "$parsed_line" | grep -q "EPOS_IMPACT_X5"; then
            echo "EPOS Impact X5 Ear Phone"
            continue
        else
            # echo "$parsed_line"
            exit 0
        fi
    done)
    echo "$RESULT"
elif [ $FUNCTION == "switch" ]; then
    device=$(cat)
    if [ "$device" == "Redmi Sound" ]; then
        RESULT="alsa_output.usb-MV-SILICON_Redmi______________20190808-00.iec958-stereo"
    elif [ "$device" == "EPOS Impact X5 Ear Phone" ]; then
        RESULT="alsa_output.usb-DSEA_A_S_EPOS_IMPACT_X5_A001720245002882-00.iec958-stereo"
    else
        exit 0
    fi
    pactl set-default-sink "$RESULT"
    notify-send "音频输出设备切换" "已切换到 $device" -i audio-headphones -t 3000
fi