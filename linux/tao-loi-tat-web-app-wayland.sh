#!/bin/bash
declare -a bNames bCmds bProfs bDefs bIcons
find_browser() {
    local name="$1" prof="$2" defName="$3" iconName="$4"
    shift 4
    for cmd in "$@"; do
        if [[ "$cmd" != flatpak* ]] && command -v "$cmd" >/dev/null 2>&1; then
            bNames+=("$name")
            bCmds+=("$(command -v "$cmd")")
            bProfs+=("$prof")
            bDefs+=("$defName")
            bIcons+=("$iconName")
            return
        elif [[ "$cmd" == flatpak* ]]; then
            local app_id=$(echo "$cmd" | awk '{print $3}')
            if command -v flatpak >/dev/null 2>&1 && flatpak info "$app_id" >/dev/null 2>&1; then
                bNames+=("$name (Flatpak)")
                bCmds+=("$cmd")
                bProfs+=("$prof")
                bDefs+=("$defName")
                bIcons+=("$app_id")
                return
            fi
        fi
    done
}
find_browser "Brave Browser" "Brave_WebApps" "Brave App" "brave-browser" "brave-browser" "brave" "flatpak run com.brave.Browser"
find_browser "Google Chrome" "Chrome_WebApps" "Chrome Web App" "google-chrome" "google-chrome" "google-chrome-stable" "flatpak run com.google.Chrome"
find_browser "Microsoft Edge" "Edge_WebApps" "Edge Web App" "microsoft-edge" "microsoft-edge" "microsoft-edge-stable" "flatpak run com.microsoft.Edge"
bCount=${#bNames[@]}
if [ "$bCount" -eq 0 ]; then
    echo "Loi: Khong tim thay Brave, Chrome hoac Edge tren he thong."
    exit 1
fi
if [ "$bCount" -eq 1 ]; then
    bIdx=0
    echo "Tu dong chon trinh duyet: ${bNames[0]}"
else
    echo "Chon trinh duyet:"
    for ((i=0; i<bCount; i++)); do
        echo "$((i+1)). ${bNames[$i]}"
    done
    read -p "Nhap lua chon (1-$bCount, mac dinh: 1): " inputIdx
    if [[ "$inputIdx" =~ ^[0-9]+$ ]] && [ "$inputIdx" -ge 1 ] && [ "$inputIdx" -le "$bCount" ]; then
        bIdx=$((inputIdx-1))
    else
        bIdx=0
    fi
fi
browserName="${bNames[$bIdx]}"
browserCmd="${bCmds[$bIdx]}"
profileRoot="${bProfs[$bIdx]}"
defaultShortcutName="${bDefs[$bIdx]}"
baseProfileDir="$HOME/.local/share/$profileRoot"
declare -a pNames
if [ -d "$baseProfileDir" ]; then
    while IFS= read -r dir; do
        pNames+=("$(basename "$dir")")
    done < <(find "$baseProfileDir" -mindepth 1 -maxdepth 1 -type d | sort)
fi
pCount=${#pNames[@]}
echo "-------------------------------------------"
echo "Chon che do Profile:"
echo "1. Tao Profile moi (mac dinh)"
echo "2. Dung Profile san co"
echo "3. Khong co lap"
read -p "Nhap lua chon (1-3, mac dinh: 1): " profMode
profMode=${profMode:-1}
if [ "$profMode" == "2" ] && [ "$pCount" -gt 0 ]; then
    echo "Danh sach Profile san co:"
    for ((i=0; i<pCount; i++)); do
        echo "$((i+1)). ${pNames[$i]}"
    done
    read -p "Chon Profile (1-$pCount, mac dinh: 1): " pIdx
    if [[ "$pIdx" =~ ^[0-9]+$ ]] && [ "$pIdx" -ge 1 ] && [ "$pIdx" -le "$pCount" ]; then
        selectedProfile="${pNames[$((pIdx-1))]}"
    else
        selectedProfile="${pNames[0]}"
    fi
    profileDir="$baseProfileDir/$selectedProfile"
elif [ "$profMode" == "3" ]; then
    profileDir=""
else
    nextIdx=$((pCount+1))
    read -p "Nhap ten Profile moi (mac dinh: Profile_$nextIdx): " newProfileName
    newProfileName=${newProfileName:-"Profile_$nextIdx"}
    newProfileName=$(echo "$newProfileName" | tr -cd '[:alnum:]_-')
    profileDir="$baseProfileDir/$newProfileName"
    mkdir -p "$profileDir"
fi
echo "-------------------------------------------"
read -p "Nhap URL website (vi du: https://gemini.google.com): " url
if [ -z "$url" ]; then exit 1; fi
[[ ! "$url" =~ ^https?:// ]] && url="https://$url"
read -p "Nhap ten Shortcut (mac dinh: $defaultShortcutName): " shortcutName
shortcutName=${shortcutName:-"$defaultShortcutName"}
safeFileName=$(echo "$shortcutName" | tr ' ' '_' | tr -cd '[:alnum:]_-')
appDir="$HOME/.local/share/applications"
mkdir -p "$appDir"
shortcutPath="$appDir/${safeFileName}.desktop"
read -p "Nhap duong dan file icon (.png/.svg/.ico, bo trong de dung mac dinh): " iconPath
iconPath="${iconPath%\"}"
iconPath="${iconPath#\"}"
iconPath="${iconPath%\'}"
iconPath="${iconPath#\'}"
if [ -n "$iconPath" ] && [ -f "$iconPath" ]; then
    if [[ "${iconPath,,}" == *.ico ]]; then
        convertedPng="$appDir/${safeFileName}_icon.png"
        if command -v convert >/dev/null 2>&1; then
            convert "$iconPath" -thumbnail 256x256 -alpha on -background none -flatten "$convertedPng" 2>/dev/null
            finalIcon="$convertedPng"
        elif command -v ffmpeg >/dev/null 2>&1; then
            ffmpeg -y -i "$iconPath" "$convertedPng" >/dev/null 2>&1
            finalIcon="$convertedPng"
        else
            finalIcon=$(realpath "$iconPath")
        fi
    else
        finalIcon=$(realpath "$iconPath")
    fi
else
    finalIcon="$defaultIcon"
fi
if [ -n "$profileDir" ]; then
    execCmd="$browserCmd --app=\"$url\" --user-data-dir=\"$profileDir\""
else
    execCmd="$browserCmd --app=\"$url\""
fi
echo "Dang mo thu Web App de bat chuan StartupWMClass (cho 3 giay)..."
origIntrospect=$(gsettings get org.gnome.shell introspect 2>/dev/null)
gsettings set org.gnome.shell introspect true 2>/dev/null
beforeClasses=$(gdbus call --session --dest org.gnome.Shell.Introspect --object-path /org/gnome/Shell/Introspect --method org.gnome.Shell.Introspect.GetWindows 2>/dev/null | grep -oE "'wm-class': <'[^']+'>" | cut -d"'" -f4 | sort -u)
if [ -n "$profileDir" ]; then
    $browserCmd --app="$url" --user-data-dir="$profileDir" >/dev/null 2>&1 &
else
    $browserCmd --app="$url" >/dev/null 2>&1 &
fi
appPid=$!
sleep 3
afterClasses=$(gdbus call --session --dest org.gnome.Shell.Introspect --object-path /org/gnome/Shell/Introspect --method org.gnome.Shell.Introspect.GetWindows 2>/dev/null | grep -oE "'wm-class': <'[^']+'>" | cut -d"'" -f4 | sort -u)
detectedWmClass=$(comm -13 <(echo "$beforeClasses") <(echo "$afterClasses") | head -n 1)
kill $appPid 2>/dev/null
[ -n "$origIntrospect" ] && gsettings set org.gnome.shell introspect "$origIntrospect" 2>/dev/null
if [ -n "$detectedWmClass" ]; then
    wmClass="$detectedWmClass"
    echo "Da bat chuan 100% StartupWMClass: $wmClass"
else
    clean_url=$(echo "$url" | sed -E 's|^https?://||; s|\?.*$||')
    [[ "$clean_url" != */* ]] && clean_url="${clean_url}/"
    formatted_path=$(echo "$clean_url" | sed 's|/|__|g')
    prefix="chrome"
    [[ "$browserName" == *Brave* ]] && prefix="brave"
    [[ "$browserName" == *Edge* ]] && prefix="msedge"
    wmClass="${prefix}-${formatted_path}-Default"
    echo "Su dung cong thuc du phong: $wmClass"
fi
cat <<EOF > "$shortcutPath"
[Desktop Entry]
Version=1.0
Type=Application
Name=$shortcutName
Comment=Web App for $url
Exec=$execCmd
Icon=$finalIcon
Terminal=false
Categories=Network;WebBrowser;
StartupWMClass=$wmClass
EOF
chmod +x "$shortcutPath"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$appDir" 2>/dev/null
echo "-------------------------------------------"
echo "THANH CONG! Da tao xong Web App chuan Wayland."
echo "File: $shortcutPath"
echo "StartupWMClass: $wmClass"