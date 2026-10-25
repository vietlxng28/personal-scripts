@echo off
setlocal enabledelayedexpansion
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit
)
set BASE_DIR=%~dp0backups
if not exist "%BASE_DIR%" mkdir "%BASE_DIR%"
:menu
cls
echo =============================
echo   DRIVER MANAGER (Admin)
echo =============================
echo 1. Backup Drivers
echo 2. Restore Drivers
echo 3. Exit
set /p choice=Choose option:
if "%choice%"=="1" goto backup
if "%choice%"=="2" goto restore
if "%choice%"=="3" exit
goto menu
:backup
cls
echo === BACKUP DRIVERS ===
set /p folderName=Enter backup folder name:
if "%folderName%"=="" (
    echo Folder name cannot be empty!
    pause
    goto menu
)
set TARGET=%BASE_DIR%\%folderName%
if exist "%TARGET%" (
    echo Folder already exists!
    pause
    goto menu
)
mkdir "%TARGET%"
echo Backing up drivers to %TARGET% ...
dism /online /export-driver /destination:"%TARGET%"
if %errorlevel% neq 0 (
    echo Backup FAILED!
    pause
    goto menu
)
echo Backup completed successfully!
pause
goto menu
:restore
cls
echo === RESTORE DRIVERS ===
echo Available backups:
set i=0
for /d %%d in ("%BASE_DIR%\*") do (
    set /a i+=1
    echo !i!. %%~nxd
    set folder!i!=%%d
)
if %i%==0 (
    echo No backup folders found!
    pause
    goto menu
)
set /p pick=Select folder number:
set chosen=!folder%pick%!
if "%chosen%"=="" (
    echo Invalid selection!
    pause
    goto menu
)
echo Restoring drivers from %chosen% ...
pnputil /add-driver "%chosen%\*.inf" /subdirs /install
if %errorlevel% neq 0 (
    echo Restore FAILED!
    pause
    goto menu
)
echo Restore completed successfully!
pause
goto menu
