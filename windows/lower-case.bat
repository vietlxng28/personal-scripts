@echo off
setlocal DisableDelayedExpansion
set "RAW_DIR=%~1"
if "%RAW_DIR%"=="" set "RAW_DIR=."
pushd "%RAW_DIR%" 2>nul
if errorlevel 1 (
    echo [LOI] Thu muc khong ton tai: "%RAW_DIR%"
    pause
    exit /b 1
)
set "TARGET_DIR=%CD%"
popd
echo Dang quet lop ngoai cung tai: "%TARGET_DIR%"
echo ---------------------------------------------------
set /a COUNT_FILE=0
set /a COUNT_DIR=0
for /f "delims=" %%F in ('dir /a-d /b "%TARGET_DIR%" 2^>nul') do (
    if /i not "%%F"=="%~nx0" (
        call :LowercaseItem "%TARGET_DIR%\%%F" "%%F" "FILE"
    )
)
for /f "delims=" %%D in ('dir /ad /b "%TARGET_DIR%" 2^>nul') do (
    call :LowercaseItem "%TARGET_DIR%\%%D" "%%D" "DIR"
)
echo ---------------------------------------------------
echo Hoan tat. Da chuyen doi %COUNT_FILE% file va %COUNT_DIR% thu muc sang chu thuong.
pause
exit /b 0
:LowercaseItem
set "FULL_PATH=%~1"
set "OLD_NAME=%~2"
set "ITEM_TYPE=%~3"
setlocal EnableDelayedExpansion
set "NEW_NAME=!OLD_NAME!"
for %%L in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do (
    set "NEW_NAME=!NEW_NAME:%%L=%%L!"
)
if "!OLD_NAME!"=="!NEW_NAME!" (
    endlocal
    goto :eof
)
set "TMP_NAME=__tmp_%RANDOM%_%RANDOM%_!NEW_NAME!"
ren "!FULL_PATH!" "!TMP_NAME!" 2>nul
if errorlevel 1 (
    echo [LOI] Khong the doi ten [!ITEM_TYPE!]: "!OLD_NAME!"
    endlocal
    goto :eof
)
for %%I in ("!FULL_PATH!") do set "PARENT_DIR=%%~dpI"
ren "!PARENT_DIR!!TMP_NAME!" "!NEW_NAME!" 2>nul
if errorlevel 1 (
    echo [LOI] Xung dot ten khi luu [!ITEM_TYPE!]: "!NEW_NAME!" - Dang khoi phuc...
    ren "!PARENT_DIR!!TMP_NAME!" "!OLD_NAME!" 2>nul
    endlocal
) else (
    echo [OK - !ITEM_TYPE!] !OLD_NAME! -^> !NEW_NAME!
    endlocal
    if "%ITEM_TYPE%"=="FILE" (
        set /a COUNT_FILE+=1
    ) else (
        set /a COUNT_DIR+=1
    )
)
goto :eof
