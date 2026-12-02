@echo off
setlocal enabledelayedexpansion
set "bCount=0"
call :findBrowser "Brave Browser" "Brave_WebApps" "Brave App" "%ProgramFiles%\BraveSoftware\Brave-Browser\Application\brave.exe" "%ProgramFiles(x86)%\BraveSoftware\Brave-Browser\Application\brave.exe" "%LocalAppData%\BraveSoftware\Brave-Browser\Application\brave.exe"
call :findBrowser "Google Chrome" "Chrome_WebApps" "Chrome Web App" "%ProgramFiles%\Google\Chrome\Application\chrome.exe" "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" "%LocalAppData%\Google\Chrome\Application\chrome.exe"
call :findBrowser "Microsoft Edge" "Edge_WebApps" "Edge Web App" "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" "%LocalAppData%\Microsoft\Edge\Application\msedge.exe"
if !bCount! equ 0 (
    echo Loi: Khong tim thay Brave, Chrome hoac Edge tren he thong.
    pause
    exit /b 1
)
if !bCount! equ 1 (
    set "bIdx=1"
    echo Tu dong chon trinh duyet: !bName_1!
) else (
    echo Chon trinh duyet:
    for /l %%i in (1,1,!bCount!) do (
        echo   %%i. !bName_%%i!
    )
    set "bIdx=1"
    set /p "bIdx=Nhap lua chon (1-!bCount!, mac dinh: 1): "
    if defined bIdx set "bIdx=!bIdx:"=!"
    set "validIdx="
    for /l %%i in (1,1,!bCount!) do (
        if "!bIdx!"=="%%i" set "validIdx=%%i"
    )
    if not defined validIdx (
        echo Canh bao: Lua chon khong hop le. Su dung mac dinh: !bName_1!
        set "bIdx=1"
    ) else (
        set "bIdx=!validIdx!"
    )
)
for %%k in (!bIdx!) do (
    set "browserName=!bName_%%k!"
    set "browserPath=!bPath_%%k!"
    set "profileRoot=!bProf_%%k!"
    set "defaultShortcutName=!bDef_%%k!"
)

set "baseProfileDir=%LocalAppData%\!profileRoot!"
set "pCount=0"
if exist "!baseProfileDir!\" (
    for /d %%D in ("!baseProfileDir!\*") do (
        set /a "pCount+=1"
        set "pName_!pCount!=%%~nxD"
    )
)

echo -------------------------------------------
echo Chon che do Profile (co lap Session ^& Cookie):
echo   1. Tao Profile moi (mac dinh)
echo   2. Dung Profile san co
echo   3. Khong co lap (dung Profile mac dinh cua trinh duyet)
set "profMode=1"
set /p "profMode=Nhap lua chon (1-3, mac dinh: 1): "
if defined profMode set "profMode=!profMode:"=!"
if not "!profMode!"=="1" if not "!profMode!"=="2" if not "!profMode!"=="3" (
    echo Canh bao: Lua chon khong hop le. Su dung mac dinh: 1
    set "profMode=1"
)

if "!profMode!"=="2" (
    if !pCount! equ 0 (
        echo Canh bao: Chua co Profile san co nao. Chuyen sang tao Profile moi...
        set "profMode=1"
    ) else (
        echo Danh sach Profile san co:
        for /l %%i in (1,1,!pCount!) do (
            echo   %%i. !pName_%%i!
        )
        set "pIdx=1"
        set /p "pIdx=Chon Profile (1-!pCount!, mac dinh: 1): "
        if defined pIdx set "pIdx=!pIdx:"=!"
        set "validPIdx="
        for /l %%i in (1,1,!pCount!) do (
            if "!pIdx!"=="%%i" set "validPIdx=%%i"
        )
        if not defined validPIdx (
            echo Canh bao: Lua chon khong hop le. Su dung mac dinh: !pName_1!
            set "pIdx=1"
        ) else (
            set "pIdx=!validPIdx!"
        )
        for %%k in (!pIdx!) do set "selectedProfile=!pName_%%k!"
        set "profileDir=!baseProfileDir!\!selectedProfile!"
    )
)

if "!profMode!"=="1" (
    set /a "nextIdx=pCount+1"
    set "newProfileName="
    set /p "newProfileName=Nhap ten Profile moi (mac dinh: Profile_!nextIdx!): "
    if defined newProfileName set "newProfileName=!newProfileName:"=!"
    if "!newProfileName!"=="" set "newProfileName=Profile_!nextIdx!"
    set "profileDir=!baseProfileDir!\!newProfileName!"
    if not exist "!profileDir!" mkdir "!profileDir!"
)

if "!profMode!"=="3" (
    set "profileDir="
)
echo -------------------------------------------

set "url="
set /p "url=Nhap URL website (vi du: https://google.com): "
if defined url set "url=!url:"=!"
if "!url!"=="" (
    echo Canh bao: URL khong hop le. Dang thoat...
    pause
    exit /b 1
)
if /i not "!url:~0,8!"=="https://" (
    if /i not "!url:~0,7!"=="http://" (
        set "url=https://!url!"
    )
)
set "shortcutName="
set /p "shortcutName=Nhap ten Shortcut (mac dinh: !defaultShortcutName!): "
if defined shortcutName set "shortcutName=!shortcutName:"=!"
if "!shortcutName!"=="" (
    set "shortcutName=!defaultShortcutName!"
    echo Canh bao: Khong nhap ten. Su dung ten mac dinh: '!shortcutName!'
)
echo Chon vi tri luu loi tat:
echo   1. Thu muc hien tai (mac dinh)
echo   2. Start Menu he thong (C:\ProgramData\Microsoft\Windows\Start Menu\Programs - can UAC)
set "saveLocation=1"
set /p "saveLocation=Nhap lua chon (1/2, mac dinh: 1): "
if "!saveLocation!"=="2" (
    set "shortcutPath=%ProgramData%\Microsoft\Windows\Start Menu\Programs\!shortcutName!.lnk"
    set "needElevate=1"
) else (
    set "shortcutPath=%~dp0!shortcutName!.lnk"
    set "needElevate=0"
)

if defined profileDir (
    set "arguments=--app=!url! --user-data-dir="!profileDir!""
) else (
    set "arguments=--app=!url!"
)

set "iconLocation=!browserPath!,0"
set "iconPath="
set /p "iconPath=Nhap duong dan file .ico (bo trong de dung icon mac dinh): "
if defined iconPath set "iconPath=!iconPath:"=!"
if defined iconPath (
    if exist "!iconPath!" (
        for %%I in ("!iconPath!") do set "iconLocation=%%~fI,0"
    ) else (
        echo Canh bao: Khong tim thay file icon. Su dung icon mac dinh.
    )
)
set "SC_PATH=!shortcutPath!"
set "SC_TARGET=!browserPath!"
set "SC_ARGS=!arguments!"
set "SC_ICON=!iconLocation!"
set "SC_ELEVATE=!needElevate!"
powershell -NoProfile -Command "$p=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($env:SC_PATH));$t=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($env:SC_TARGET));$a=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($env:SC_ARGS));$i=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($env:SC_ICON));$s='$d={[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($args[0]))};$ws=New-Object -ComObject WScript.Shell;$sc=$ws.CreateShortcut((& $d ''__P__''));$sc.TargetPath=(& $d ''__T__'');$sc.Arguments=(& $d ''__A__'');$sc.WindowStyle=1;$sc.IconLocation=(& $d ''__I__'');$sc.Save()'.Replace('__P__',$p).Replace('__T__',$t).Replace('__A__',$a).Replace('__I__',$i);$isAdm=([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator);if($env:SC_ELEVATE -eq '1' -and -not $isAdm){try{$enc=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($s));$pr=Start-Process powershell -Verb RunAs -Wait -PassThru -WindowStyle Hidden -ArgumentList '-NoProfile','-EncodedCommand',$enc;exit $pr.ExitCode}catch{exit 1}}else{&([scriptblock]::Create($s))}"
if %errorlevel% equ 0 (
    echo -------------------------------------------
    if defined profileDir (
        echo THANH CONG: Da tao loi tat va gan Profile doc lap.
        echo Trinh duyet: !browserName!
        echo Vi tri Shortcut: !shortcutPath!
        echo Vi tri Data Profile: !profileDir!
    ) else (
        echo THANH CONG: Da tao loi tat - su dung Profile mac dinh.
        echo Trinh duyet: !browserName!
        echo Vi tri Shortcut: !shortcutPath!
    )
) else (
    echo Loi: Khong the tao loi tat
)
pause
exit /b 0
:findBrowser
set "fPath="
if exist "%~4" (
    set "fPath=%~4"
) else if exist "%~5" (
    set "fPath=%~5"
) else if exist "%~6" (
    set "fPath=%~6"
)
if defined fPath (
    set /a "bCount+=1"
    set "bName_!bCount!=%~1"
    set "bProf_!bCount!=%~2"
    set "bDef_!bCount!=%~3"
    set "bPath_!bCount!=!fPath!"
)
exit /b