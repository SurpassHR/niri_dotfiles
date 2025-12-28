#!/bin/bash
FUNCTION=$1
CURRENT=$(gsettings get org.gnome.desktop.interface color-scheme)
CACHE_FILE="/tmp/dark_mode"
ICON=""

if [ $FUNCTION == "exec" ]; then
    if [ "$CURRENT" == "'prefer-dark'" ]; then
        gsettings set org.gnome.desktop.interface color-scheme 'default'
        gsettings set org.gnome.desktop.interface gtk-theme 'Pop'
        notify-send "模式切换" "已开启日间模式" -i sun -t 3000
        ICON="☀️"
    else
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
        gsettings set org.gnome.desktop.interface gtk-theme 'Pop-dark'
        notify-send "模式切换" "已开启深色模式" -i moon -t 3000
        ICON="🌙"
    fi
    echo "$ICON" > "$CACHE_FILE"
elif [ $FUNCTION == "check" ]; then
    if [ "$CURRENT" == "'prefer-dark'" ]; then
        ICON="🌙"
    else
        ICON="☀️"
    fi
    jq -n -c --arg text "$ICON" '{text: $text}'
fi
