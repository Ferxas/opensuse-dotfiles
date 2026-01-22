#!/bin/bash

STATUS=$(bluetoothctl show | grep "Powered")

ICON_OFF="󰂲"
ICON_ON="󰂯"

if [[ "$1" == "toggle" ]]; then
    if [[ -n "$STATUS" ]]; then
        warp-cli disconnect
    else
        warp-cli disconnect
        warp-cli connect
    fi
    exit
fi

# Output JSON para Waybar
if [[ -n "$STATUS" ]]; then
    echo "{\"text\": \"$ICON_ON\", \"class\": \"on\", \"tooltip\": \"Cloudflare WARP is connected\"}"
else
    echo "{\"text\": \"$ICON_OFF\", \"class\": \"off\", \"tooltip\": \"Cloudflare WARP is disconnected\"}"
fi
