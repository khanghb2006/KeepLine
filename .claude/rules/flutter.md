---
paths:
  - "src/**/*.dart"
---
# Quy ước Flutter
- Import `package:material_ui/material_ui.dart`, không dùng `package:flutter/material.dart`.
- Mỗi tính năng một thư mục trong `lib/features/`; tên file `snake_case.dart`.
- State: `setState`/`StreamBuilder`. Điều hướng: `Navigator.push`.
- Mọi lệnh Supabase đi qua `lib/db/`; widget không gọi Supabase trực tiếp.
- Lỗi mạng phải hiện thông báo, không để app crash.
- Không log khoá, ảnh, nội dung người dùng.
