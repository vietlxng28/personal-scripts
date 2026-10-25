@echo off
setlocal EnableDelayedExpansion
set "ROOT=%CD%"
echo Dang quet file trong: %ROOT%
echo.
for /r "%ROOT%" %%F in (*) do (
    set "FULL=%%F"
    set "NAME=%%~nxF"
    set "DIR=%%~dpF"
    if /I not "!DIR!"=="%ROOT%\" (
        if not exist "%ROOT%\!NAME!" (
            copy "%%F" "%ROOT%\!NAME!" >nul
            echo Copied: !NAME!
        ) else (
            set "REL=%%F"
            set "REL=!REL:%ROOT%\=!"
            set "REL=!REL:\=_!"
            copy "%%F" "%ROOT%\!REL!" >nul
            echo Renamed & Copied: !REL!
        )
    )
)
echo.
echo Hoan tat.
pause
