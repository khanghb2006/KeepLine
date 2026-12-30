---
name: ticket
description: Làm một ticket KL-xx theo kế hoạch trong docs/plan.
---
1. Tìm ticket được yêu cầu trong `docs/plan/day-XX.md`; kiểm tra mục "Cần có"; tạo branch `KL-xx` theo mục "Quy trình" trong `AGENTS.md`.
2. Viết `docs/spec/KL-xx.md` theo mục "Trước khi viết code cho ticket" trong `AGENTS.md`; chờ duyệt rồi mới code.
3. Viết test theo mục "Trước khi viết test" trong `AGENTS.md` (chờ duyệt case), rồi chạy mục Test; `flutter analyze` sạch ở cả `src/` và `tests/`.
4. Viết `docs/report/KL-xx.md` theo `docs/report/TEMPLATE.md`.
5. Hỏi trước khi commit `KL-xx : <tên>`, push branch và mở PR để người còn lại duyệt.
