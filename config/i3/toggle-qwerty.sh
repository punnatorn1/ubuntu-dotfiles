#!/bin/zsh

if systemctl is-active --quiet kanata; then
  sudo systemctl stop kanata.service
  notify-send "Kanata" "Disabled 🔴 (QWERTY)"
else
  sudo systemctl start kanata.service
  notify-send "Kanata" "Enabled 🟢 (COLEMAX)"
fi
