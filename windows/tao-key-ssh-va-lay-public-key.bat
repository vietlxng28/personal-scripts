@echo off
setlocal enabledelayedexpansion
set "sshDir=%USERPROFILE%\.ssh"
set "keyFile=id_ed25519"
set "keyPath=%sshDir%\%keyFile%"
set "pubKeyPath=%keyPath%.pub"
set "defaultEmail=user@example.com"
if exist "%keyPath%" (
    echo THONG BAO: SSH key da ton tai tai: %keyPath%
    echo Khong the tao SSH key moi khi da co SSH key.
    echo Neu ban muon tao lai, vui long chay script 'clear_ssh_config.bat' truoc.
    echo.
    goto :export_only
)
where ssh-keygen >nul 2>&1
if %errorlevel% neq 0 (
    echo Khong tim thay 'ssh-keygen'. Vui long cai dat OpenSSH Client:
    echo Vao Settings ^> Apps ^> Optional Features ^> Add a feature
    echo Tim kiem 'OpenSSH Client' va cai dat
    pause
    exit /b 1
)
if not exist "%sshDir%" (
    echo Dang tao thu muc SSH: %sshDir%
    mkdir "%sshDir%" 2>nul
    if %errorlevel% neq 0 (
        echo Loi khi tao thu muc %sshDir%
        pause
        exit /b 1
    )
)
echo Dang tao SSH key (ed25519)...
ssh-keygen -t ed25519 -C "%defaultEmail%" -f "%keyPath%" -N "" >nul 2>&1
if %errorlevel% neq 0 (
    echo Khong the tao SSH key. Thu chay 'ssh-keygen' thu cong.
    pause
    exit /b 2
)
echo Da tao SSH key tai: %keyPath%
:export_only
if exist "%pubKeyPath%" (
    echo.
    echo ========================================
    echo SSH PUBLIC KEY:
    echo ========================================
    type "%pubKeyPath%"
    echo ========================================
    echo.
) else (
    echo Khong tim thay public key: %pubKeyPath%
    pause
    exit /b 3
)
pause
