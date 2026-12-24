#!/usr/bin/env bash
set -e
CURRENT_USER=$(whoami)
CONFIG_FILE="/etc/sudoers.d/${CURRENT_USER}_nopasswd"
TEMP_FILE="/tmp/${CURRENT_USER}_nopasswd_temp"
show_menu() {
    echo ""
    echo "=========================================="
    echo "  Cau hinh quyen thuc thi khong mat khau"
    echo "  Tai khoan: ${CURRENT_USER}"
    if [ -f "${CONFIG_FILE}" ]; then
        echo "  Trang thai: NOPASSWD dang BAT"
    else
        echo "  Trang thai: NOPASSWD dang TAT"
    fi
    echo "=========================================="
    echo "1) BAT NOPASSWD (khong can mat khau khi sudo)"
    echo "2) TAT NOPASSWD (yeu cau mat khau khi sudo)"
    echo "3) Thoat"
    echo "=========================================="
}
enable_nopasswd() {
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
}
disable_nopasswd() {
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
}
show_menu
read -rp "Vui long chon tuy chon [1-3]: " choice
case "${choice}" in
    1)
        enable_nopasswd
        ;;
    2)
        disable_nopasswd
        ;;
    3)
        echo "Thoat. Khong co thay doi nao."
        exit 0
        ;;
    *)
        echo "Lua chon khong hop le. Vui long chay lai script."
        exit 1
        ;;
esac
