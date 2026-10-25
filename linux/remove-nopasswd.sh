#!/usr/bin/env bash
set -e
CURRENT_USER=$(whoami)
CONFIG_FILE="/etc/sudoers.d/${CURRENT_USER}_nopasswd"
echo "Bat dau khoi phuc yeu cau mat khau sudo cho tai khoan: ${CURRENT_USER}"
if [ -f "${CONFIG_FILE}" ]; then
    echo "Dang xoa tep cau hinh: ${CONFIG_FILE}..."
    sudo rm -f "${CONFIG_FILE}"
    echo "Da xoa thanh cong!"
else
    echo "Khong tim thay tep cau hinh ${CONFIG_FILE}. Tai khoan co the da duoc yeu cau mat khau tu truoc."
fi
echo "Xoa bo nho dem xac thuc sudo..."
sudo -k
echo "Hoan tat! Tu lan chay sudo tiep theo, he thong se yeu cau nhap mat khau."
