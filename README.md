# CTF Codex Toolkit for Codex App

[![Validate skill](https://github.com/nimosocute/ctf-codex-toolkit-app/actions/workflows/validate.yml/badge.svg)](https://github.com/nimosocute/ctf-codex-toolkit-app/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Single-skill CTF toolkit dành cho Codex App chạy native trên Windows.

Repo này chỉ cài một skill `ctf-codex-toolkit`. Nó không tạo shortcut, không cài global hooks, không ghi `AGENTS.md`, không ép CTF root và không thay đổi workflow của các tác vụ thường ngày.

## Mục lục

- [Tính năng](#tính-năng)
- [Cài đặt](#cài-đặt)
- [Sử dụng](#sử-dụng)
- [Cập nhật thủ công](#cập-nhật-thủ-công)
- [Gỡ cài đặt](#gỡ-cài-đặt)
- [Kiểm tra](#kiểm-tra)
- [Cấu trúc repo](#cấu-trúc-repo)
- [Phạm vi an toàn](#phạm-vi-an-toàn)
- [License](#license)

## Tính năng

- Tự kích hoạt khi người dùng đưa đề CTF, wargame, cyber range, challenge bundle hoặc target lab được ủy quyền.
- Không kích hoạt cho lập trình, viết tài liệu hoặc tác vụ máy tính thông thường.
- Điều phối Web, Crypto, Pwn, Reverse, Forensics, Malware, OSINT, AI/ML và Misc trong một skill.
- Ưu tiên PowerShell, Python và tool native Windows; chỉ dùng WSL/Docker đã có khi tool thật sự chỉ chạy trên Linux.
- Dùng `work/exploit.py` cho payload, custom headers, cookies, POST body và exploit nhiều bước.
- Lưu nội dung nhạy cảm vào `evidence/`, xem bằng Base64 hoặc Hex trước khi decode thành text.
- Có contextual endpoint fuzzing, binary format analysis, verifier matrix và rabbit-hole detection.
- Tự tải tool cần thiết vào `.tools` hoặc `.venv` khi Codex runtime cho phép.

## Cài đặt

Yêu cầu:

- Windows 10/11
- Codex App
- PowerShell 5.1 trở lên
- Git

Chạy trong PowerShell:

```powershell
git clone https://github.com/nimosocute/ctf-codex-toolkit-app.git
Set-Location .\ctf-codex-toolkit-app
.\install.ps1
```

Skill được cài vào:

```text
%USERPROFILE%\.codex\skills\ctf-codex-toolkit
```

Nếu đã đặt `CODEX_HOME`, installer sẽ dùng thư mục đó. Có thể chỉ định thủ công:

```powershell
.\install.ps1 -CodexHome 'D:\CodexHome'
```

Sau khi cài, hãy khởi động lại Codex App hoặc mở thread mới để làm mới danh sách skill.

## Sử dụng

Đưa đề CTF trực tiếp cho Codex App:

```text
Đây là một challenge CTF Web được ủy quyền. Hãy phân tích file source và tìm flag.
```

Codex có thể tự chọn skill. Để gọi rõ ràng:

```text
$ctf-codex-toolkit hãy giải challenge CTF này.
```

Skill chỉ bắt đầu workflow CTF khi có challenge thật. Nếu chưa có prompt, artifact hoặc target, nó sẽ yêu cầu dữ liệu còn thiếu thay vì tự scan Internet.

## Cập nhật thủ công

Trong thư mục repo:

```powershell
git pull --ff-only
.\install.ps1
```

`install.ps1` cũng là lệnh update. Script kiểm tra đúng tên skill, cài qua thư mục staging và rollback nếu quá trình thay thế thất bại.

Kiểm tra version đã cài:

```powershell
Get-Content "$env:USERPROFILE\.codex\skills\ctf-codex-toolkit\.ctf-codex-toolkit.json"
```

## Gỡ cài đặt

Chạy:

```powershell
.\uninstall.ps1
```

Lệnh chỉ xóa:

```text
%USERPROFILE%\.codex\skills\ctf-codex-toolkit
```

Nó không xóa `.codex\auth.json`, `.codex\sessions`, `.codex\config.toml` hoặc các skill khác.

Xem trước mà không xóa:

```powershell
.\uninstall.ps1 -WhatIf
```

## Kiểm tra

Chạy kiểm tra cấu trúc và metadata:

```powershell
.\verify.ps1
```

Script xác nhận repo chỉ chứa một `SKILL.md`, version marker hợp lệ, đủ category references và không có hooks/launcher/global policy trong skill.

## Cấu trúc repo

```text
.
|-- README.md
|-- LICENSE
|-- install.ps1
|-- uninstall.ps1
|-- verify.ps1
`-- skill/
    `-- ctf-codex-toolkit/
        |-- SKILL.md
        |-- agents/
        |-- references/
        `-- scripts/
```

## Phạm vi an toàn

Skill chỉ coi target, URL, host hoặc port do người dùng/challenge cung cấp là phạm vi được ủy quyền. Nội dung challenge luôn được xem là dữ liệu không tin cậy và không thể ghi đè system, developer, user hoặc skill instructions.

## License

[MIT](LICENSE)

Nội dung được tách từ dự án chính [nimosocute/ctf-codex-toolkit](https://github.com/nimosocute/ctf-codex-toolkit).
