@echo off
chcp 65001 >nul
echo ===^> AUTOMATED GIT ^& SSH KEY SETUP FOR WINDOWS ^<===
set "GIT_NAME="
set "GIT_EMAIL="
set /p "GIT_NAME=Enter your Name (Press Enter for default 'Dev User'): "
set /p "GIT_EMAIL=Enter your Email (Press Enter for default 'dev@example.local'): "
if "%GIT_NAME%"=="" set "GIT_NAME=Dev User"
if "%GIT_EMAIL%"=="" set "GIT_EMAIL=dev@example.local"
echo [Info] Using Name: "%GIT_NAME%" ^| Email: "%GIT_EMAIL%"
echo [1/5] Checking and installing Git...
where git >nul 2>&1
if %errorlevel% neq 0 (
    winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
    if %errorlevel% neq 0 (
        echo [Error] Failed to install Git. Please install Git manually and re-run.
        pause
        exit /b 1
    )
) else (
    echo Git is already installed.
)
echo [2/5] Configuring Git global settings...
git config --global user.name "%GIT_NAME%"
git config --global user.email "%GIT_EMAIL%"
git config --global init.defaultBranch main
git config --global core.editor "notepad"
echo [3/5] Generating SSH key (Ed25519)...
if not exist "%USERPROFILE%\.ssh" mkdir "%USERPROFILE%\.ssh"
set "SSH_KEY_PATH=%USERPROFILE%\.ssh\id_ed25519"
if exist "%SSH_KEY_PATH%" (
    echo Existing SSH key detected at %SSH_KEY_PATH%. Skipping generation.
) else (
    ssh-keygen -t ed25519 -C "%GIT_EMAIL%" -f "%SSH_KEY_PATH%" -N ""
)
echo [4/5] Adding SSH key to ssh-agent...
sc config ssh-agent start= auto >nul 2>&1
net start ssh-agent >nul 2>&1
ssh-add "%SSH_KEY_PATH%" >nul 2>&1
echo [5/5] Setup completed!
echo ====================================================================
echo   GIT AND SSH KEY SETUP SUCCESSFUL!
echo ====================================================================
echo Here is your PUBLIC KEY (Copy the text below):
echo --------------------------------------------------------------------
type "%SSH_KEY_PATH%.pub"
echo --------------------------------------------------------------------
echo Add this key to your account:
echo    - GitHub: https://github.com/settings/ssh/new
echo    - GitLab: https://gitlab.com/-/profile/keys
pause