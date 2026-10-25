#!/usr/bin/env bash
REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null)
if [ -z "$REPO_ROOT" ]; then
    echo "[LOI] Thu muc hien tai khong phai la mot kho Git."
    exit 1
fi
cd "$REPO_ROOT"
if ! git remote get-url origin >/dev/null 2>&1; then
    echo "[LOI] Chua cau hinh remote 'origin' cho kho Git nay."
    exit 1
fi
GIT_DIR=$(git rev-parse --git-dir 2>/dev/null)
if [ -d "$GIT_DIR/rebase-merge" ] || [ -d "$GIT_DIR/rebase-apply" ]; then
    echo "[LOI] Dang co mot tien trinh rebase do dang. Vui long xu ly xong (git rebase --continue) hoac huy bo (git rebase --abort) truoc."
    exit 1
fi
if [ -f "$GIT_DIR/MERGE_HEAD" ]; then
    echo "[LOI] Dang co mot tien trinh merge do dang. Vui long hoan tat hoac huy bo (git merge --abort) truoc."
    exit 1
fi
if [ -z "$(git config user.name)" ]; then
    echo "==> Chua co user.name, thiet lap mac dinh: AnDanh"
    git config user.name "AnDanh"
fi
if [ -z "$(git config user.email)" ]; then
    echo "==> Chua co user.email, thiet lap mac dinh: an-danh@example.com"
    git config user.email "an-danh@example.com"
fi
COMMIT_MSG="${1:-chore: sync by script}"
if [ -n "$(git status --porcelain)" ]; then
    echo "==> Phat hien thay doi cuc bo, dang tao commit: '$COMMIT_MSG'..."
    git add -A
    git commit -m "$COMMIT_MSG"
fi
CURRENT_BRANCH=$(git branch --show-current)
if [ -z "$CURRENT_BRANCH" ]; then
    echo "[LOI] Khong the xac dinh nhanh hien tai (co the dang o trang thai detached HEAD)."
    exit 1
fi
echo "==> Dang kiem tra ket noi toi remote 'origin'..."
if ! git fetch origin --prune; then
    echo "[LOI] Khong the ket noi toi remote 'origin'. Vui long kiem tra lai mang hoac quyen SSH/Token."
    exit 1
fi
if git show-ref --verify --quiet "refs/remotes/origin/$CURRENT_BRANCH"; then
    echo "==> Dang keo du lieu tu remote (nhanh $CURRENT_BRANCH)..."
    if ! git pull --rebase origin "$CURRENT_BRANCH"; then
        echo ""
        echo "============================================================"
        echo " [LOI] PHAT HIEN XUNG DOT (CONFLICT) KHI DONG BO!"
        echo " Vui long kiem tra va xu ly xung dot thu cong:"
        echo "============================================================"
        git status --short
        echo ""
        echo " Huong dan xu ly:"
        echo " 1. Mo cac tep xung dot (duoc danh dau UU) de sua."
        echo " 2. Chay 'git add <tep>' sau khi sua xong."
        echo " 3. Chay 'git rebase --continue' va 'git push -u origin $CURRENT_BRANCH'."
        echo "    (Hoac 'git rebase --abort' neu muon huy bo lan keo nay)"
        echo "============================================================"
        exit 1
    fi
else
    echo "==> Nhanh '$CURRENT_BRANCH' chua co tren remote. Bo qua buoc keo du lieu."
fi
echo "==> Dang day du lieu len remote (nhanh $CURRENT_BRANCH)..."
if ! git push -u origin "$CURRENT_BRANCH"; then
    echo "[LOI] Day du lieu that bai. Vui long kiem tra lai ket noi mang hoac quyen truy cap."
    exit 1
fi
echo "==> Dong bo hoan tat thanh cong!"
echo ""
echo "==> Lich su 5 commit gan nhat:"
git --no-pager log -n 5 --oneline
