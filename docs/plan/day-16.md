# Ngày 16 — Thử thật và phát hành

## KL-31 (A) Thử ảnh thật, đo chất lượng và chi phí

- **Cần có:** KL-07, KL-17, KL-19, KL-23. Ảnh mẫu trong `src/test_assets/real/`: 20 ảnh chữ, 10 ảnh công thức (in, viết tay; toán, hoá), 10 đề có đáp án chuẩn.
- **Tài liệu:** https://ai.google.dev/gemini-api/docs/pricing
- **Spec:**
  - OCR: script in tỉ lệ ký tự sai so với `expected.txt`.
  - Công thức và giải đề: chấm đúng/sai, ghi thời gian chờ và token mỗi lượt. Chạy thêm với `gemini-3.5-flash-lite` để so.
  - Tính chi phí một người pro dùng hết lượt cả tháng; so với tiền thu (125.000đ trừ phí Play). Lỗ thì đề xuất hạ lượt hoặc đổi model.
  - Vá những gì rẻ: thứ tự dòng 2 cột, dòng nhiễu, system prompt.
- **Pipeline:** ảnh → chạy → so chuẩn → bảng → vá → chạy lại.
- **Test:** bảng kết quả và chi phí dán vào report.
- **Code tại:** `src/integration_test/ocr_accuracy_test.dart`, `src/test_assets/real/`.
- **Branch & PR:** làm trên branch `KL-31` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-31.md`

## KL-32 (B) Build release + README + chính sách riêng tư

- **Cần có:** KL-01 … KL-30.
- **Tài liệu:** https://docs.flutter.dev/deployment/android · https://supabase.com/docs/guides/deployment
- **Spec:**
  - Tên "Sổ Câu Hay", icon; build `--release` với `.env` thật; thử OCR trên bản release.
  - Đẩy migration và function lên project Supabase thật; đặt secrets; đặt cảnh báo ngân sách cho Gemini.
  - Trang chính sách riêng tư: thu gì, gửi gì cho Google, cách xoá tài khoản.
  - `README.md`: cách chạy, test, cấu trúc, triển khai.
  - Checklist: đăng nhập → chụp → lấy chữ → lưu → tìm không dấu → đọc công thức → giải đề → chat → hết lượt → nâng cấp → xuất → xoá tài khoản.
- **Pipeline:** build → deploy → cài → checklist.
- **Test:** mọi test pass, `flutter analyze` sạch, APK không chứa khoá Gemini hay `service_role`.
- **Code tại:** `README.md`, `docs/privacy.md`, `.gitignore`.
- **Branch & PR:** làm trên branch `KL-32` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-32.md`
