# Ngày 14 — Dung lượng và tài khoản

## KL-27 (A) Giới hạn dung lượng mỗi người

- **Cần có:** KL-13, KL-16.
- **Tài liệu:** https://supabase.com/docs/guides/storage/schema/design
- **Spec:**
  - Hàm SQL `storage_used(uid)` = dung lượng file trong Storage + số byte chữ trong `notes` và `messages`. Tính trực tiếp, không giữ bộ đếm riêng.
  - Vượt `plan_limits.storage_bytes`: chặn tạo/sửa ghi chú làm tăng dung lượng (trigger) và chặn tải ảnh (policy). Vẫn cho **đọc, xoá, xuất**.
  - Một file có thể vượt nhẹ (tối đa 2 MB) vì chỉ biết kích thước sau khi tải; chấp nhận.
  - Hết hạn pro mà đang dùng hơn 0.5 GB: không xoá dữ liệu, chỉ chặn thêm mới.
- **Pipeline:** lưu → kiểm `storage_used` → cho phép hoặc lỗi `storage_full`.
- **Test:** (pgTAP, hạ giới hạn xuống vài KB) đầy thì không thêm được; vẫn đọc/xoá được; xoá xong thêm lại được.
- **Code tại:** `supabase/migrations/`, `supabase/tests/storage_quota_test.sql`.
- **Branch & PR:** làm trên branch `KL-27` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-27.md`

## KL-28 (B) Màn tài khoản, nâng cấp, xoá tài khoản

- **Cần có:** KL-16, KL-27.
- **Tài liệu:** https://support.google.com/googleplay/android-developer/answer/13327111
- **Spec:**
  - Màn "Tài khoản": gói hiện tại, ngày hết hạn, lượt còn lại, dung lượng đã dùng (thanh tiến trình).
  - Màn "Nâng cấp": so sánh Miễn phí và Pro (125.000đ/tháng); nút mua để KL-29 nối.
  - Để demo trước khi có Play Billing: admin đổi `plan` bằng SQL trên Supabase.
  - "Xoá tài khoản" (Google Play bắt buộc): xác nhận 2 bước → function xoá file, dữ liệu, user. Nhắc người dùng huỷ gói trên Play.
- **Pipeline:** `profiles` + `ai_usage` + `storage_used` → màn hình.
- **Test:** widget: hiển thị đúng cho free/pro/đầy bộ nhớ. Xoá tài khoản trên Supabase local: không còn dòng hay file nào của người đó, người khác không bị ảnh hưởng.
- **Code tại:** `src/lib/features/account/`, `supabase/functions/delete-account/`.
- **Branch & PR:** làm trên branch `KL-28` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-28.md`
