#!/bin/zsh

if systemctl is-active --quiet kanata; then
    sudo systemctl stop kanata.service && \
    setxkbmap th  # Swaps layout directly to Thai
    notify-send "Kanata" "Disabled 🔴 (Ready for Thai Ladyboy)"
else
    sudo systemctl start kanata.service && \
    setxkbmap us  # Swaps layout directly to English
    notify-send "Kanata" "Enabled 🟢 (English Mode)"
fi
