#!/usr/bin/env bash
set -o pipefail
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
CURRENT_USER="${SUDO_USER:-$USER}"
USER_HOME=$(getent passwd "$CURRENT_USER" | cut -d: -f6)
USER_UID=$(id -u "$CURRENT_USER")
USER_GID=$(id -g "$CURRENT_USER")
require_root() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "${RED}[LOI] Script can quyen quan tri (sudo) de thao tac mount va sua /etc/fstab.${NC}"
        echo -e "Vui long chay lai bang: ${CYAN}sudo $0${NC}"
        exit 1
    fi
}
backup_fstab() {
    local backup_file="/etc/fstab.bak.$(date +%Y%m%d_%H%M%S)"
    cp /etc/fstab "$backup_file"
    echo "$backup_file"
}
print_header() {
    echo -e "\n${BLUE}============================================================${NC}"
    echo -e "  ${CYAN}$1${NC}"
    echo -e "${BLUE}============================================================${NC}"
}
view_partitions() {
    print_header "DANH SACH O DIA & PHAN VUNG HIEN TAI"
    lsblk -o NAME,LABEL,FSTYPE,SIZE,UUID,MOUNTPOINTS
    echo -e "\n${YELLOW}=== LIEN KET SYMLINK TRONG THU MUC HOME ($USER_HOME) ===${NC}"
    local links=""
    if [ -d "$USER_HOME" ]; then
        while IFS= read -r link; do
            [ -z "$link" ] && continue
            local target
            target=$(readlink "$link")
            links+="$(basename "$link") -> $target"$'\n'
        done < <(find "$USER_HOME" -maxdepth 1 -type l 2>/dev/null)
    fi
    if [ -n "$links" ]; then
        echo -n "$links"
    else
        echo "(Chua co symlink nao trong thu muc ca nhan)"
    fi
    echo ""
    read -rp "Nhan Enter de quay lai menu chinh..." _
}
setup_workspace() {
    print_header "THIET LAP PHAN VUNG MOI LAM WORKSPACE"
    local map_devs=()
    local map_labels=()
    local map_fstypes=()
    local map_sizes=()
    local map_uuids=()
    local map_mounts=()
    local idx=1
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        local NAME="" LABEL="" FSTYPE="" SIZE="" UUID="" MOUNTPOINTS=""
        eval "$line"
        if [ "$NAME" = "zram0" ] || [ "$FSTYPE" = "swap" ] || [ "$MOUNTPOINTS" = "/" ] || [ "$MOUNTPOINTS" = "/boot/efi" ]; then
            continue
        fi
        if [ -z "$FSTYPE" ] && [ -z "$UUID" ]; then
            continue
        fi
        map_devs[idx]="/dev/$NAME"
        map_labels[idx]="${LABEL:-(Khong co)}"
        map_fstypes[idx]="$FSTYPE"
        map_sizes[idx]="$SIZE"
        map_uuids[idx]="$UUID"
        map_mounts[idx]="${MOUNTPOINTS:-(Chua mount)}"
        ((idx++))
    done < <(lsblk -n -P -o NAME,LABEL,FSTYPE,SIZE,UUID,MOUNTPOINTS)
    local total_count=$((idx - 1))
    if [ "$total_count" -eq 0 ]; then
        echo -e "${YELLOW}Khong tim thay phan vung kha dung de thiet lap.${NC}"
        read -rp "Nhan Enter de tiep tuc..." _
        return
    fi
    echo -e "${CYAN}Danh sach phan vung kha dung:${NC}"
    for ((i=1; i<=total_count; i++)); do
        printf "  [%d] %-15s | Nhan (Label): %-10s | Dung luong: %-6s | Dinh dang: %-7s | Diem gan: %s\n" \
            "$i" "${map_devs[i]}" "${map_labels[i]}" "${map_sizes[i]}" "${map_fstypes[i]}" "${map_mounts[i]}"
    done
    echo "  [0] Quay lai Menu"
    local choice_idx
    while true; do
        read -rp "Chon so thu tu phan vung muon thiet lap [0-$total_count]: " choice_idx
        if [ "$choice_idx" = "0" ]; then
            return
        elif [[ "$choice_idx" =~ ^[0-9]+$ ]] && [ "$choice_idx" -ge 1 ] && [ "$choice_idx" -le "$total_count" ]; then
            break
        else
            echo -e "${RED}Lua chon khong hop le, vui long nhap lai.${NC}"
        fi
    done
    local selected_part="${map_devs[choice_idx]}"
    local part_label="${map_labels[choice_idx]}"
    local part_fstype="${map_fstypes[choice_idx]}"
    local part_uuid="${map_uuids[choice_idx]}"
    if [ -z "$part_uuid" ]; then
        echo -e "${RED}[LOI] Phan vung $selected_part khong co UUID hop le!${NC}"
        read -rp "Nhan Enter de tiep tuc..." _
        return
    fi
    if grep -q "$part_uuid" /etc/fstab; then
        echo -e "${YELLOW}[CANH BAO] Phan vung nay ($part_uuid) DA DUOC CAU HINH trong /etc/fstab!${NC}"
        read -rp "Nhan Enter de quay lai..." _
        return
    fi
    local default_ws_name="Workspace"
    if [ "$part_label" != "(Khong co)" ] && [ -n "$part_label" ]; then
        default_ws_name=$(echo "$part_label" | tr -dc '[:alnum:]_-')
    fi
    echo ""
    local ws_name
    while true; do
        read -rp "Nhap ten Workspace (mac dinh: $default_ws_name): " ws_name
        ws_name="${ws_name:-$default_ws_name}"
        ws_name=$(echo "$ws_name" | tr -dc '[:alnum:]_-')
        if [ -n "$ws_name" ]; then
            break
        fi
        echo -e "${RED}Ten khong duoc de trong hoac chua ky tu dac biet.${NC}"
    done
    local mount_dir="/mnt/$ws_name"
    local symlink_path="$USER_HOME/$ws_name"
    echo -e "\n${YELLOW}=== THONG TIN THIET LAP ===${NC}"
    echo "  - Phan vung      : $selected_part ($part_fstype)"
    echo "  - Nhan (Label)   : $part_label"
    echo "  - Ma UUID        : $part_uuid"
    echo "  - Diem gan ket   : $mount_dir"
    echo "  - Symlink Home   : $symlink_path"
    echo "  - Nguoi so huu   : $CURRENT_USER (UID: $USER_UID, GID: $USER_GID)"
    local confirm
    read -rp "Xac nhan thuc hien? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[yY]$ ]]; then
        echo "Da huy thao tac."
        read -rp "Nhan Enter de tiep tuc..." _
        return
    fi
    local bak
    bak=$(backup_fstab)
    echo -e "${GREEN}[OK] Da sao luu fstab tai: $bak${NC}"
    mkdir -p "$mount_dir"
    local fstab_line=""
    case "$part_fstype" in
        ext4|btrfs|xfs)
            fstab_line="UUID=$part_uuid $mount_dir $part_fstype defaults 0 0"
            ;;
        ntfs|ntfs-3g)
            fstab_line="UUID=$part_uuid $mount_dir ntfs-3g defaults,uid=$USER_UID,gid=$USER_GID,umask=022,nofail,windows_names 0 0"
            ;;
        exfat|vfat)
            fstab_line="UUID=$part_uuid $mount_dir $part_fstype defaults,uid=$USER_UID,gid=$USER_GID,umask=007,nofail 0 0"
            ;;
        *)
            fstab_line="UUID=$part_uuid $mount_dir $part_fstype defaults,nofail 0 0"
            ;;
    esac
    echo "$fstab_line" >> /etc/fstab
    echo -e "${GREEN}[OK] Da ghi cau hinh vao /etc/fstab${NC}"
    systemctl daemon-reload
    if ! mount -a; then
        echo -e "${RED}[LOI] Lenh mount -a that bai! Dang phuc hoi /etc/fstab cu...${NC}"
        cp "$bak" /etc/fstab
        systemctl daemon-reload
        read -rp "Nhan Enter de tiep tuc..." _
        return
    fi
    echo -e "${GREEN}[OK] Gan phan vung thanh cong${NC}"
    if [[ "$part_fstype" =~ ^(ext4|btrfs|xfs)$ ]]; then
        chown -R "$CURRENT_USER:$CURRENT_USER" "$mount_dir"
        echo -e "${GREEN}[OK] Da cap quyen so huu thu muc cho $CURRENT_USER${NC}"
    fi
    if [ -n "$USER_HOME" ] && [ -d "$USER_HOME" ]; then
        rm -rf "$symlink_path" 2>/dev/null || true
        ln -s "$mount_dir" "$symlink_path"
        chown -h "$CURRENT_USER:$CURRENT_USER" "$symlink_path"
        echo -e "${GREEN}[OK] Da tao lien ket nhanh tai: $symlink_path${NC}"
    fi
    local test_file="$mount_dir/.test_write_access"
    if su - "$CURRENT_USER" -c "touch '$test_file' && rm -f '$test_file'" 2>/dev/null; then
        echo -e "${GREEN}[XAC NHAN] Nguoi dung $CURRENT_USER co day du quyen GHI/XOA tren Workspace.${NC}"
    else
        echo -e "${YELLOW}[CANH BAO] Kiem tra quyen ghi that bai, ban co the can chinh lai quyen.${NC}"
    fi
    echo -e "\n${GREEN}=== HOAN TAT THIET LAP WORKSPACE ===${NC}"
    read -rp "Nhan Enter de quay lai menu..." _
}
remove_workspace() {
    print_header "GO BO CAU HINH PHAN VUNG WORKSPACE"
    local map_mounts=()
    local map_ids=()
    local map_fstypes=()
    local idx=1
    while IFS= read -r line; do
        [[ "$line" =~ ^#.*$ ]] && continue
        [ -z "$line" ] && continue
        local id_val mpoint fstype
        id_val=$(echo "$line" | awk '{print $1}')
        mpoint=$(echo "$line" | awk '{print $2}')
        fstype=$(echo "$line" | awk '{print $3}')
        if [ "$mpoint" = "/" ] || [ "$mpoint" = "/boot/efi" ] || [ "$fstype" = "swap" ]; then
            continue
        fi
        map_mounts[idx]="$mpoint"
        map_ids[idx]="$id_val"
        map_fstypes[idx]="$fstype"
        ((idx++))
    done < /etc/fstab
    local total_count=$((idx - 1))
    if [ "$total_count" -eq 0 ]; then
        echo -e "${YELLOW}Khong tim thay phan vung workspace bo sung nao trong /etc/fstab.${NC}"
        read -rp "Nhan Enter de tiep tuc..." _
        return
    fi
    echo -e "${CYAN}Danh sach Workspace dang co trong /etc/fstab:${NC}"
    for ((i=1; i<=total_count; i++)); do
        printf "  [%d] Diem gan: %-20s | Dinh dang: %-7s | Nguon: %s\n" \
            "$i" "${map_mounts[i]}" "${map_fstypes[i]}" "${map_ids[i]}"
    done
    echo "  [0] Quay lai Menu"
    local choice_idx
    while true; do
        read -rp "Chon so thu tu Workspace muon go bo [0-$total_count]: " choice_idx
        if [ "$choice_idx" = "0" ]; then
            return
        elif [[ "$choice_idx" =~ ^[0-9]+$ ]] && [ "$choice_idx" -ge 1 ] && [ "$choice_idx" -le "$total_count" ]; then
            break
        else
            echo -e "${RED}Lua chon khong hop le, vui long nhap lai.${NC}"
        fi
    done
    local target_mpoint="${map_mounts[choice_idx]}"
    echo -e "\n${RED}=== CANH BAO GO BO ===${NC}"
    echo "Thao tac nay se:"
    echo "  1. Unmount thu muc: $target_mpoint"
    echo "  2. Xoa dong cau hinh tuong ung trong /etc/fstab"
    echo "  3. Xoa Symlink tuong ung trong $USER_HOME (neu co)"
    echo "  4. Xoa thu muc $target_mpoint neu rong"
    echo "  * Du lieu vat ly tren o dia KHONG bi mat."
    local confirm
    read -rp "Ban co chac chan muon go? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[yY]$ ]]; then
        echo "Da huy thao tac."
        read -rp "Nhan Enter de tiep tuc..." _
        return
    fi
    local bak
    bak=$(backup_fstab)
    echo -e "${GREEN}[OK] Da sao luu fstab tai: $bak${NC}"
    if mountpoint -q "$target_mpoint"; then
        if ! umount "$target_mpoint"; then
            echo -e "${YELLOW}Thu muc dang ban, thu ngat ket noi an toan (lazy unmount)...${NC}"
            if ! umount -l "$target_mpoint"; then
                echo -e "${RED}[LOI] Khong the unmount $target_mpoint. Vui long dong cac ung dung dang mo thu muc nay.${NC}"
                read -rp "Nhan Enter de tiep tuc..." _
                return
            fi
        fi
    fi
    echo -e "${GREEN}[OK] Da unmount $target_mpoint${NC}"
    local tmp_fstab
    tmp_fstab=$(mktemp)
    awk -v mp="$target_mpoint" '$2 != mp {print $0}' /etc/fstab > "$tmp_fstab"
    cat "$tmp_fstab" > /etc/fstab
    rm -f "$tmp_fstab"
    systemctl daemon-reload
    echo -e "${GREEN}[OK] Da don cau hinh trong /etc/fstab${NC}"
    if [ -n "$USER_HOME" ] && [ -d "$USER_HOME" ]; then
        find "$USER_HOME" -maxdepth 1 -type l | while read -r link; do
            local target
            target=$(readlink -f "$link")
            if [ "$target" = "$target_mpoint" ]; then
                rm -f "$link"
                echo -e "${GREEN}[OK] Da xoa symlink: $link${NC}"
            fi
        done
    fi
    if [ -d "$target_mpoint" ] && [ -z "$(ls -A "$target_mpoint" 2>/dev/null)" ]; then
        rmdir "$target_mpoint" 2>/dev/null || true
        echo -e "${GREEN}[OK] Da don dep thu muc mount rong $target_mpoint${NC}"
    fi
    echo -e "\n${GREEN}=== DA GO BO WORKSPACE THANH CONG ===${NC}"
    read -rp "Nhan Enter de quay lai menu..." _
}
main_menu() {
    require_root
    while true; do
        clear
        echo -e "${CYAN}============================================================${NC}"
        echo -e "       ${GREEN}WORKSPACE DISK MANAGER (Zorin OS / Linux)${NC}"
        echo -e "       User thuc thi: ${YELLOW}$CURRENT_USER${NC}"
        echo -e "${CYAN}============================================================${NC}"
        echo -e "  ${YELLOW}1.${NC} Xem danh sach o dia & phan vung hien tai"
        echo -e "  ${YELLOW}2.${NC} Thiet lap phan vung moi lam Workspace (Mount + fstab + Symlink)"
        echo -e "  ${YELLOW}3.${NC} Go bo phan vung Workspace da cau hinh (Clean Unmount)"
        echo -e "  ${YELLOW}4.${NC} Thoat"
        echo -e "${CYAN}------------------------------------------------------------${NC}"
        local choice
        read -rp "Nhap lua chon cua ban [1-4]: " choice
        case "$choice" in
            1) view_partitions ;;
            2) setup_workspace ;;
            3) remove_workspace ;;
            4)
                echo -e "${GREEN}Tam biet!${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}Lua chon khong hop le, vui long nhan phim 1 den 4.${NC}"
                sleep 1
                ;;
        esac
    done
}
main_menu
