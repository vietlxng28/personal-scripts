#!/usr/bin/env bash
set -e
CURRENT_USER=$(whoami)
CONFIG_FILE="/etc/sudoers.d/${CURRENT_USER}_nopasswd"
TEMP_FILE="/tmp/${CURRENT_USER}_nopasswd_temp"
echo "Bat dau cau hinh quyen thuc thi khong mat khau cho tai khoan: ${CURRENT_USER}"
echo "${CURRENT_USER} ALL=(ALL) NOPASSWD: ALL" > "${TEMP_FILE}"
chmod 0440 "${TEMP_FILE}"
if sudo visudo -cf "${TEMP_FILE}"; then
    echo "Cu phap hop le. Dang chuyen tep cau hinh vao ${CONFIG_FILE}..."
    sudo cp "${TEMP_FILE}" "${CONFIG_FILE}"
    sudo chmod 0440 "${CONFIG_FILE}"
    sudo chown root:root "${CONFIG_FILE}"
    rm -f "${TEMP_FILE}"
    echo "Thiet lap thanh cong!"
else
    echo "Loi cu phap cau hinh, da huy thao tac de dam bao an toan."
    rm -f "${TEMP_FILE}"
    exit 1
fi
echo "Kiem tra quyen thuc thi moi:"
sudo -k
sudo whoami
