#!/bin/bash
sshDir="$HOME/.ssh"
keyFile="id_ed25519"
keyPath="$sshDir/$keyFile"
pubKeyPath="$keyPath.pub"
defaultEmail="user@example.com"
if [ -f "$keyPath" ]; then
    echo "THONG BAO: SSH key da ton tai tai: $keyPath"
    echo "Khong the tao SSH key moi khi da co SSH key."
    echo "Neu ban muon tao lai, vui long sao luu va xoa file cu di."
    echo ""
else
    if ! command -v ssh-keygen &> /dev/null; then
        echo "Khong tim thay 'ssh-keygen'. Vui long cai dat openssh-client."
        echo "Vi du tren Ubuntu/Debian: sudo apt update && sudo apt install openssh-client"
        read -p "Nhan [Enter] de thoat..."
        exit 1
    fi
    if [ ! -d "$sshDir" ]; then
        echo "Dang tao thu muc SSH: $sshDir"
        mkdir -p "$sshDir"
        if [ $? -ne 0 ]; then
            echo "Loi khi tao thu muc $sshDir"
            read -p "Nhan [Enter] de thoat..."
            exit 1
        fi
        chmod 700 "$sshDir"
    fi
    echo "Dang tao SSH key (ed25519)..."
    ssh-keygen -t ed25519 -C "$defaultEmail" -f "$keyPath" -N "" &> /dev/null
    if [ $? -ne 0 ]; then
        echo "Khong the tao SSH key. Thu chay 'ssh-keygen' thu cong."
        read -p "Nhan [Enter] de thoat..."
        exit 2
    fi
    chmod 600 "$keyPath"
    chmod 644 "$pubKeyPath"
    echo "Da tao SSH key tai: $keyPath"
fi
if [ -f "$pubKeyPath" ]; then
    echo ""
    echo "========================================"
    echo "SSH PUBLIC KEY:"
    echo "========================================"
    cat "$pubKeyPath"
    echo "========================================"
    echo ""
else
    echo "Khong tim thay public key: $pubKeyPath"
    read -p "Nhan [Enter] de thoat..."
    exit 3
fi
read -p "Nhan [Enter] de thoat..."
