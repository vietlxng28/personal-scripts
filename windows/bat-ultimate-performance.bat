@echo off
chcp 65001 >nul
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [LOI] Vui long chay script nay voi quyen Administrator!
    pause
    exit /b 1
)
echo ==^> Dang khoi tao va kich hoat Ultimate Performance Power Plan...
for /f "tokens=4" %%g in ('powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61') do set "NEW_GUID=%%g"
if defined NEW_GUID (
    powercfg /setactive %NEW_GUID%
    echo ==^> Da kich hoat Ultimate Performance (%NEW_GUID%) thanh cong!
) else (
    echo [LOI] Khong the tao Ultimate Performance Power Plan.
)
pause
