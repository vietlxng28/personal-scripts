#!/bin/bash
TEP_NGUON="$HOME/.config/monitors.xml"
TEP_DICH="/var/lib/gdm3/.config/monitors.xml"
if [ ! -f "$TEP_NGUON" ]; then
    notify-send "Dong bo man hinh khoa" \
        "Loi: Khong tim thay tep cau hinh ~/.config/monitors.xml" \
        -u critical \
        -i dialog-error
    exit 1
fi
sudo cp "$TEP_NGUON" "$TEP_DICH"
sudo chown gdm:gdm "$TEP_DICH"
notify-send "Dong bo man hinh khoa" \
    "Da cap nhat cau hinh cho man hinh khoa thanh cong!" \
    -i preferences-desktop-display
