# Script Repository

Bộ sưu tập script tiện ích cho Windows và Linux.

## Cấu trúc thư mục

```text
script/
├── AGENTS.md
├── README.md
├── sync.bat
├── sync.sh
├── linux/
└── windows/
    └── reg/
```

## Đồng bộ repo (thư mục gốc)

| File | Mô tả |
| :--- | :--- |
| `sync.bat` | Đồng bộ kho Git trên Windows (tự commit thay đổi, `pull --rebase` và `push` lên `origin`). |
| `sync.sh` | Đồng bộ kho Git trên Linux/macOS (tự commit thay đổi, `pull --rebase` và `push` lên `origin`). |

## Windows (`windows/`)

| File | Mô tả |
| :--- | :--- |
| `bat-ultimate-performance.bat` | Kích hoạt gói nguồn Ultimate Performance (yêu cầu quyền Administrator). |
| `dua-tat-ca-file-tu-thu-muc-con-ra-ngoai.bat` | Sao chép toàn bộ file từ các thư mục con ra thư mục hiện tại. |
| `khoi-dong-lai-file-explorer.bat` | Khởi động lại tiến trình `explorer.exe`. |
| `lower-case.bat` | Đổi tên các file và thư mục cấp ngoài cùng sang chữ thường. |
| `sao-luu-va-phuc-hoi-driver.bat` | Sao lưu và khôi phục driver Windows vào thư mục `backups` (yêu cầu Administrator). |
| `setup-git.bat` | Cài đặt Git qua `winget`, cấu hình `user.name`/`user.email` và tạo SSH key. |
| `setup-ventoy.bat` | Khởi tạo cấu trúc thư mục `os-iso` và file cấu hình `ventoy/ventoy.json` trên USB Ventoy. |
| `tao-key-ssh-va-lay-public-key.bat` | Tạo SSH key `id_ed25519` (nếu chưa có) và in public key ra màn hình. |
| `tao-loi-tat-web-app.bat` | Tạo shortcut Web App (`--app`) cho Brave, Chrome hoặc Edge; hỗ trợ chọn Start Menu hệ thống (UAC), profile độc lập và file `.ico`. |
| `xoa-sach-cau-hinh-va-key-ssh.bat` | Dừng `ssh-agent` và xóa toàn bộ thư mục `~/.ssh` sau khi xác nhận. |

## Windows Registry (`windows/reg/`)

| File | Mô tả |
| :--- | :--- |
| `tam-dung-cap-nhat-windows.reg` | Tạm dừng Windows Update đến năm 2099. |
| `them-menu-sao-chep-duong-dan.reg` | Thêm mục chuột phải `Copy Clean Path` để copy đường dẫn không dấu ngoặc kép. |
| `them-menu-tao-file-trong.reg` | Thêm mục chuột phải `New Blank File` để tạo nhanh file trống `new-file`. |
| `them-menu-tao-loi-tat.reg` | Thêm mục chuột phải tạo nhanh shortcut ngoài Desktop hoặc Start Menu. |
| `them-menu-wipe-thu-muc.reg` | Thêm mục chuột phải `Wipe Folder Contents` để xóa sạch nội dung trong thư mục (có bước xác nhận). |
| `xoa-menu-chuot-phai-git.reg` | Xóa các mục `Git GUI Here` và `Git Bash Here` khỏi menu chuột phải. |

## Linux (`linux/`)

| File | Mô tả |
| :--- | :--- |
| `dong-bo-man-hinh.sh` | Sao chép `~/.config/monitors.xml` sang `/var/lib/gdm3/.config/monitors.xml` để đồng bộ cấu hình màn hình khóa. |
| `remove-nopasswd.sh` | Gỡ cấu hình `sudo` không cần mật khẩu trong `/etc/sudoers.d/`. |
| `setup-git.sh` | Cài Git, cấu hình Git global, tạo SSH key `id_ed25519` và thêm vào `ssh-agent`. |
| `setup-nopasswd.sh` | Thiết lập quyền `NOPASSWD` cho user hiện tại trong `/etc/sudoers.d/` (có kiểm tra `visudo`). |
| `setup-swap.sh` | Tạo và kích hoạt `/swapfile`, ghi `/etc/fstab` và đặt `vm.swappiness=10`. |
| `tao-bieu-tuong-chay-desktop-cho-linux.sh` | Tạo file `.desktop` cho ứng dụng (cá nhân hoặc toàn hệ thống). |
| `tao-key-ssh-va-lay-public-key.sh` | Tạo SSH key `id_ed25519` và hiển thị public key. |
| `workspace-manager.sh` | Quản lý phân vùng ổ đĩa, mount `/etc/fstab` và symlink workspace trong thư mục cá nhân. |
