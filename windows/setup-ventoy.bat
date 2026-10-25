@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
echo ==================================================
echo   KHOI TAO CAU TRUC THU MUC ^& CAU HINH VENTOY
echo ==================================================
echo.
if /i "%~d0"=="C:" (
    echo [LOI] Khong duoc chay file nay truc tiep tren o he thong C:\!
    echo Hay chep file vao thu muc goc cua o cung di dong/USB Ventoy roi chay lai.
    echo.
    set /p "DEL_CHOICE=Ban co muon xoa script nay khong? (y/n): "
if /i "%DEL_CHOICE%"=="y" (goto) 2>nul & del "%~f0"
    exit /b 1
)
echo [1/3] Dang tao cay thu muc os-iso va ventoy...
mkdir "os-iso\1-windows" 2>nul
mkdir "os-iso\2-linux" 2>nul
mkdir "os-iso\3-rescue" 2>nul
mkdir "ventoy" 2>nul
echo [2/3] Dang ghi file cau hinh chuan ventoy\ventoy.json...
(
echo {
echo     "control": [
echo         { "VTOY_DEFAULT_MENU_MODE": "1" },
echo         { "VTOY_DEFAULT_SEARCH_ROOT": "/os-iso" },
echo         { "VTOY_TREE_VIEW_MENU_STYLE": "0" },
echo         { "VTOY_FILT_DOT_UNDERSCORE_FILE": "1" },
echo         { "VTOY_WIN11_BYPASS_CHECK": "1" },
echo         { "VTOY_WIN11_BYPASS_NRO": "1" },
echo         { "VTOY_SECONDARY_BOOT_MENU": "0" }
echo     ],
echo     "menu_alias": [
echo         { "dir": "/os-iso/1-windows", "alias": "Windows Installers" },
echo         { "dir": "/os-iso/2-linux", "alias": "Linux Distributions" },
echo         { "dir": "/os-iso/3-rescue", "alias": "System Rescue & Backup" }
echo     ]
echo }
) > "ventoy\ventoy.json"
echo [3/3] Kiem tra ket qua...
if exist "ventoy\ventoy.json" (
    echo [THANH CONG] Da khoi tao xong khung ISO va file ventoy.json tai o %~d0\
) else (
    echo [THAT BAI] Khong the tao file cau hinh. Vui long kiem tra quyen ghi tren o dia.
)
echo.
set /p "DEL_CHOICE=Ban co muon xoa script nay khong? (y/n): "
if /i "%DEL_CHOICE%"=="y" (goto) 2>nul & del "%~f0"
