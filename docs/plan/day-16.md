# Ngày 16 — Hoàn thiện và phát hành

## KL-31 (A) Sửa lỗi sau thử, đổi tên app

- **Cần có:** KL-29.
- **Spec:**
  - Sửa các lỗi chặn người thử ở KL-29.
  - Tên **KeepLine** ở tiêu đề app, màn đăng nhập, Home, `android:label`, icon; sửa test liên quan.
  - Màn trống và lỗi mạng đều có lối đi tiếp.
- **Pipeline:** danh sách lỗi → sửa → chạy lại checklist.
- **Test:** toàn bộ test, `flutter analyze` sạch.
- **Code tại:** `src/lib/`, `src/android/`, `tests/`.
- **Branch & PR:** làm trên branch `KL-31` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-31.md`

## KL-32 (B) Build release, README, quyền riêng tư

- **Cần có:** KL-01 đến KL-31.
- **Tài liệu:** https://docs.flutter.dev/deployment/android · https://supabase.com/docs/guides/deployment
- **Spec:**
  - `applicationId` cuối, keystore (không commit), build `--release`; thử OCR và xuất trên bản release.
  - Đẩy migration, function, cron lên Supabase thật (hỏi trước); đặt secrets và cảnh báo ngân sách Gemini.
  - Trang quyền riêng tư: thu gì, gửi gì cho Google, đóng góp dùng ra sao, cách xoá tài khoản.
  - `README.md`: cách chạy, test, cấu trúc, triển khai.
  - Checklist: đăng nhập → đoán câu → dịch → lưu → tìm không dấu → nhập/chụp câu riêng → đóng góp → duyệt → xuất 4 định dạng → xoá tài khoản.
- **Pipeline:** build → deploy → cài → checklist.
- **Test:** mọi test pass, APK không chứa khoá Gemini hay `service_role`.
- **Code tại:** `README.md`, `docs/privacy.md`, `.gitignore`.
- **Branch & PR:** làm trên branch `KL-32` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-32.md`
