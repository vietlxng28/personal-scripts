# Quy tắc viết Script trong Repo

- **Không comment**: Không thêm bất kỳ comment nào (`#`, `REM`, `::`, v.v.) trong các file script, ngoại trừ dòng shebang (`#!/usr/bin/env bash`, `#!/bin/bash`) ở dòng đầu tiên của file `.sh`.
- **Không dòng trống**: Không để dòng trống thừa trong toàn bộ script.
- **Thông báo tiếng Việt không dấu**: Mọi thông báo in ra màn hình (`echo`, `set /p`, `read -p`, v.v.) phải viết bằng tiếng Việt không dấu để tránh lỗi font/encoding trên mọi terminal.
