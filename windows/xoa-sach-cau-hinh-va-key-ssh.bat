@echo off
echo CANH BAO: Ban sap xoa hoan toan cau hinh SSH Client hien co!
echo Hanh dong nay se xoa tat ca SSH keys va cau hinh cua ban.
echo.
set /p "confirm=Nhap 'yes' de xac nhan xoa: "
if /i not "%confirm%"=="yes" (
    echo Da huy thao tac.
    pause
    exit /b 0
)
echo.
echo Bat dau qua trinh xoa hoan toan cau hinh SSH Client hien co...
echo.
echo Dang thu dung dich vu OpenSSH Authentication Agent...
net stop ssh-agent >nul 2>&1
if %errorlevel% equ 0 (
    echo Da dung OpenSSH Authentication Agent.
) else (
    echo Khong the dung SSH Agent hoac dich vu khong chay.
)
set "userSshDir=%USERPROFILE%\.ssh"
echo.
echo Dang xoa thu muc cau hinh SSH cua nguoi dung: %userSshDir%
if exist "%userSshDir%" (
    rd /s /q "%userSshDir%" 2>nul
    if %errorlevel% equ 0 (
        echo Da xoa thanh cong thu muc %userSshDir%
    ) else (
        echo Loi khi xoa thu muc. Vui long dam bao khong co chuong trinh nao dang su dung tep trong thu muc nay va thu lai.
        pause
        exit /b 1
    )
) else (
    echo Thu muc khong ton tai. Khong co gi de xoa.
)
echo.
echo Dang thu xoa tat ca SSH keys khoi ssh-agent...
"%SystemRoot%\System32\OpenSSH\ssh-add.exe" -D >nul 2>&1
if %errorlevel% equ 0 (
    echo Da xoa tat ca SSH keys khoi ssh-agent.
) else (
    echo Khong the xoa keys khoi ssh-agent (co the khong dang chay hoac khong co keys nao duoc tai).
)
echo.
echo Da xoa tat ca cau hinh SSH Client hien co.
echo Ban co the can khoi dong lai cac ung dung su dung SSH de cac thay doi co hieu luc.
pause
