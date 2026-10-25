echo "Tao tep .desktop cho ung dung"
function prompt_required() {
  local var
  while true; do
    read -p "$1: " var
    if [[ -n "$var" ]]; then
      echo "$var"
      return
    else
      echo "Truong nay la bat buoc. Vui long nhap gia tri."
    fi
  done
}
echo ""
echo "Chon pham vi cai dat:"
echo "  1) Chi cho user hien tai (khong can sudo)"
echo "  2) Cho toan bo user tren he thong (can sudo)"
while true; do
  read -p "Nhap lua chon (1 hoac 2, mac dinh: 1): " INSTALL_SCOPE
  INSTALL_SCOPE=${INSTALL_SCOPE:-1}
  if [[ "$INSTALL_SCOPE" == "1" || "$INSTALL_SCOPE" == "2" ]]; then
    break
  else
    echo "Vui long chi nhap 1 hoac 2."
  fi
done
if [[ "$INSTALL_SCOPE" == "2" ]]; then
  if ! sudo -v; then
    echo "Loi: Khong the xac thuc sudo. Can quyen sudo de cai dat cho toan bo user."
    exit 1
  fi
  echo "Da xac thuc sudo thanh cong."
fi
echo ""
FILE_NAME=$(prompt_required "Nhap ten tep (.desktop)")
FILE_NAME="${FILE_NAME%.desktop}.desktop"
ENTRY_NAME=$(prompt_required "Nhap ten hien thi ung dung")
while true; do
  EXEC_PATH=$(prompt_required "Nhap duong dan day du den tep thuc thi")
  if [ ! -f "$EXEC_PATH" ]; then
    echo "Loi: Tep khong ton tai. Vui long nhap lai."
  else
    break
  fi
done
read -p "Nhap mo ta (Comment) cho ung dung (tuy chon): " ENTRY_COMMENT
while true; do
  read -p "Nhap duong dan icon hoac ten icon he thong (tuy chon, mac dinh: utilities-terminal): " ICON_PATH
  ICON_PATH=${ICON_PATH:-utilities-terminal}
  ICON_PATH="${ICON_PATH%\"}"
  ICON_PATH="${ICON_PATH#\"}"
  ICON_PATH="${ICON_PATH%\'}"
  ICON_PATH="${ICON_PATH#\'}"
  ICON_PATH="${ICON_PATH/#\~/$HOME}"
  if [[ "$ICON_PATH" == *"/"* || "$ICON_PATH" == *"."* ]]; then
    if [ -f "$ICON_PATH" ]; then
      ICON_PATH=$(readlink -f "$ICON_PATH")
      break
    else
      echo "Canh bao: Khong tim thay tep icon tai '$ICON_PATH'."
      read -p "Ban co muon giu gia tri nay khong? (y/n, mac dinh: n): " CONFIRM
      CONFIRM=${CONFIRM:-n}
      if [[ "${CONFIRM,,}" == "y" ]]; then
        break
      fi
    fi
  else
    break
  fi
done
while true; do
  read -p "Chay trong terminal? (yes/no, mac dinh: yes): " USE_TERMINAL
  USE_TERMINAL=${USE_TERMINAL,,}
  [[ -z "$USE_TERMINAL" ]] && USE_TERMINAL="yes"
  if [[ "$USE_TERMINAL" == "yes" || "$USE_TERMINAL" == "no" ]]; then
    break
  else
    echo "Vui long chi nhap yes hoac no."
  fi
done
while true; do
  read -p "Hien thi thong bao khoi dong (StartupNotify)? (yes/no, mac dinh: no): " USE_STARTUP
  USE_STARTUP=${USE_STARTUP,,}
  [[ -z "$USE_STARTUP" ]] && USE_STARTUP="no"
  if [[ "$USE_STARTUP" == "yes" || "$USE_STARTUP" == "no" ]]; then
    break
  else
    echo "Vui long chi nhap yes hoac no."
  fi
done
TERMINAL_VALUE="false"
[[ "$USE_TERMINAL" == "yes" ]] && TERMINAL_VALUE="true"
STARTUP_VALUE="false"
[[ "$USE_STARTUP" == "yes" ]] && STARTUP_VALUE="true"
if [[ "$INSTALL_SCOPE" == "1" ]]; then
  DESKTOP_FILE="$HOME/.local/share/applications/$FILE_NAME"
  mkdir -p "$(dirname "$DESKTOP_FILE")"
  {
    echo "[Desktop Entry]"
    echo "Type=Application"
    echo "Name=$ENTRY_NAME"
    echo "Exec=$EXEC_PATH"
    [[ -n "$ENTRY_COMMENT" ]] && echo "Comment=$ENTRY_COMMENT"
    echo "Icon=$ICON_PATH"
    echo "Terminal=$TERMINAL_VALUE"
    echo "StartupNotify=$STARTUP_VALUE"
    echo "Categories=Utility;"
  } > "$DESKTOP_FILE"
  chmod +x "$DESKTOP_FILE"
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database ~/.local/share/applications/ >/dev/null 2>&1
  fi
else
  DESKTOP_FILE="/usr/share/applications/$FILE_NAME"
  sudo tee "$DESKTOP_FILE" >/dev/null <<EOF
[Desktop Entry]
Type=Application
Name=$ENTRY_NAME
Exec=$EXEC_PATH
$([ -n "$ENTRY_COMMENT" ] && echo "Comment=$ENTRY_COMMENT")
Icon=$ICON_PATH
Terminal=$TERMINAL_VALUE
StartupNotify=$STARTUP_VALUE
Categories=Utility;
EOF
  sudo chmod 644 "$DESKTOP_FILE"
  if command -v update-desktop-database >/dev/null 2>&1; then
    sudo update-desktop-database /usr/share/applications/ >/dev/null 2>&1
  fi
fi
if [ ! -x "$EXEC_PATH" ]; then
  echo ""
  echo "Canh bao: Tep thuc thi khong co quyen thuc thi."
  echo "Ban nen chay lenh sau neu can:"
  if [[ "$INSTALL_SCOPE" == "2" ]]; then
    echo "sudo chmod +x \"$EXEC_PATH\""
  else
    echo "chmod +x \"$EXEC_PATH\""
  fi
fi
echo ""
echo "════════════════════════════════════════════════════════════════"
echo "✓ Da tao thanh cong desktop entry!"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "Ten ung dung: $ENTRY_NAME"
echo "Tep .desktop: $FILE_NAME"
echo ""
echo "Vi tri da luu:"
echo "  $DESKTOP_FILE"
echo ""
if [[ "$INSTALL_SCOPE" == "1" ]]; then
  echo "Pham vi: Chi cho user hien tai ($USER)"
  echo "De chinh sua: nano $DESKTOP_FILE"
else
  echo "Pham vi: Toan bo user tren he thong"
  echo "De chinh sua: sudo nano $DESKTOP_FILE"
fi
echo ""
echo "Ban co the tim thay '$ENTRY_NAME' trong menu ung dung sau vai giay."
echo "════════════════════════════════════════════════════════════════"
