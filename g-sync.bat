@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
for /f "delims=" %%i in ('git rev-parse --show-toplevel 2^>nul') do set "REPO_ROOT=%%i"
if not defined REPO_ROOT (
    echo [LOI] Thu muc hien tai khong phai la mot kho Git.
    exit /b 1
)
cd /d "%REPO_ROOT%"
git remote get-url origin >nul 2>&1
if errorlevel 1 (
    echo [LOI] Chua cau hinh remote 'origin' cho kho Git nay.
    exit /b 1
)
for /f "delims=" %%i in ('git rev-parse --git-dir 2^>nul') do set "GIT_DIR=%%i"
if exist "%GIT_DIR%\rebase-merge" (
    echo [LOI] Dang co mot tien trinh rebase do dang. Vui long xu ly xong ^(git rebase --continue^) hoac huy bo ^(git rebase --abort^) truoc.
    exit /b 1
)
if exist "%GIT_DIR%\rebase-apply" (
    echo [LOI] Dang co mot tien trinh rebase do dang. Vui long xu ly xong ^(git rebase --continue^) hoac huy bo ^(git rebase --abort^) truoc.
    exit /b 1
)
if exist "%GIT_DIR%\MERGE_HEAD" (
    echo [LOI] Dang co mot tien trinh merge do dang. Vui long hoan tat hoac huy bo ^(git merge --abort^) truoc.
    exit /b 1
)
set "USER_NAME="
for /f "delims=" %%i in ('git config user.name 2^>nul') do set "USER_NAME=%%i"
if not defined USER_NAME (
    echo ==^> Chua co user.name, thiet lap mac dinh: AnDanh
    git config user.name "AnDanh"
)
set "USER_EMAIL="
for /f "delims=" %%i in ('git config user.email 2^>nul') do set "USER_EMAIL=%%i"
if not defined USER_EMAIL (
    echo ==^> Chua co user.email, thiet lap mac dinh: an-danh@example.com
    git config user.email "an-danh@example.com"
)
set "COMMIT_MSG=%~1"
if not defined COMMIT_MSG set "COMMIT_MSG=chore: sync by script"
set "HAS_CHANGES="
for /f "delims=" %%i in ('git status --porcelain 2^>nul') do (
    set "HAS_CHANGES=1"
    goto :has_changes_found
)
:has_changes_found
if defined HAS_CHANGES (
    echo ==^> Phat hien thay doi cuc bo, dang tao commit: '%COMMIT_MSG%'...
    git add -A
    git commit -m "%COMMIT_MSG%"
)
set "CURRENT_BRANCH="
for /f "delims=" %%i in ('git branch --show-current 2^>nul') do set "CURRENT_BRANCH=%%i"
if not defined CURRENT_BRANCH (
    echo [LOI] Khong the xac dinh nhanh hien tai ^(co the dang o trang thai detached HEAD^).
    exit /b 1
)
echo ==^> Dang kiem tra ket noi toi remote 'origin'...
git fetch origin --prune
if errorlevel 1 (
    echo [LOI] Khong the ket noi toi remote 'origin'. Vui long kiem tra lai mang hoac quyen SSH/Token.
    exit /b 1
)
git show-ref --verify --quiet "refs/remotes/origin/%CURRENT_BRANCH%"
if not errorlevel 1 (
    echo ==^> Dang keo du lieu tu remote ^(nhanh %CURRENT_BRANCH%^)...
    git pull --rebase origin "%CURRENT_BRANCH%"
    if errorlevel 1 (
        echo.
        echo ============================================================
        echo  [LOI] PHAT HIEN XUNG DOT ^(CONFLICT^) KHI DONG BO!
        echo  Vui long kiem tra va xu ly xung dot thu cong:
        echo ============================================================
        git status --short
        echo.
        echo  Huong dan xu ly:
        echo  1. Mo cac tep xung dot ^(duoc danh dau UU^) de sua.
        echo  2. Chay 'git add ^<tep^>' sau khi sua xong.
        echo  3. Chay 'git rebase --continue' va 'git push -u origin %CURRENT_BRANCH%'.
        echo     ^(Hoac 'git rebase --abort' neu muon huy bo lan keo nay^)
        echo ============================================================
        exit /b 1
    )
) else (
    echo ==^> Nhanh '%CURRENT_BRANCH%' chua co tren remote. Bo qua buoc keo du lieu.
)
echo ==^> Dang day du lieu len remote ^(nhanh %CURRENT_BRANCH%^)...
git push -u origin "%CURRENT_BRANCH%"
if errorlevel 1 (
    echo [LOI] Day du lieu that bai. Vui long kiem tra lai ket noi mang hoac quyen truy cap.
    exit /b 1
)
echo ==^> Dong bo hoan tat thanh cong!
echo.
echo ==^> Lich su 5 commit gan nhat:
git --no-pager log -n 5 --oneline
