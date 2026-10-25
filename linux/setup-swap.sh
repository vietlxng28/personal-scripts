#!/bin/bash
set -e
SWAP_PATH="/swapfile"
DESIRED_SWAPPINESS=10
echo "===================================================="
echo "Cau hinh Swap cho he thong..."
echo "===================================================="
read -p "Nhap dung luong Swap ban muon tao (tinh bang GB, mac dinh la 8): " USER_SWAP_GB
if [ -z "$USER_SWAP_GB" ]; then
    SWAP_SIZE_GB=8
else
    if ! [[ "$USER_SWAP_GB" =~ ^[0-9]+$ ]] || [ "$USER_SWAP_GB" -le 0 ]; then
        echo "Loi: Dung luong nhap vao phai la mot so nguyen duong."
        exit 1
    fi
    SWAP_SIZE_GB=$USER_SWAP_GB
fi
SWAP_SIZE_MB=$((SWAP_SIZE_GB * 1024))
if [ "$(swapon -s | wc -l)" -gt 1 ]; then
    echo "Canh bao: He thong cua ban DA CO Swap dang hoat dong."
    swapon -s
    echo "Script dung lai."
    exit 1
fi
AVAILABLE_SPACE_KB=$(df / | awk 'NR==2 {print $4}')
REQUIRED_SPACE_KB=$((SWAP_SIZE_MB * 1024 + 102400))
if [ "$AVAILABLE_SPACE_KB" -lt "$REQUIRED_SPACE_KB" ]; then
    echo "Loi: O cung cua ban khong du dung luong trong."
    df -h /
    exit 1
fi
echo "O cung du dieu kien. Tien hanh cap phat ${SWAP_SIZE_GB}GB..."
sudo dd if=/dev/zero of=$SWAP_PATH bs=1M count=$SWAP_SIZE_MB
echo "Dang phan quyen bao mat 600 cho file swap..."
sudo chmod 600 $SWAP_PATH
echo "Dinh dang file swap..."
sudo mkswap $SWAP_PATH
echo "Kich hoa tswap vao he thong..."
sudo swapon $SWAP_PATH
if ! grep -q "$SWAP_PATH" /etc/fstab; then
    echo "Ghi cau hinh vinh vien vao /etc/fstab..."
    echo "$SWAP_PATH none swap sw 0 0" | sudo tee -a /etc/fstab
else
    echo "Cau hinh fstab da ton tai, bo qua."
fi
echo "Toi uu hoa chi so Swappiness = $DESIRED_SWAPPINESS..."
sudo sysctl vm.swappiness=$DESIRED_SWAPPINESS
if ! grep -q "vm.swappiness" /etc/sysctl.conf; then
    echo "vm.swappiness=$DESIRED_SWAPPINESS" | sudo tee -a /etc/sysctl.conf
else
    sudo sed -i "s/vm.swappiness=.*/vm.swappiness=$DESIRED_SWAPPINESS/g" /etc/sysctl.conf
fi
echo "===================================================="
echo "HOAN THANH! ${SWAP_SIZE_GB}GB SWAP DA DUOC KICH HOAT!"
echo "===================================================="
free -h
