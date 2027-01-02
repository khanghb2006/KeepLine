# Ngày 15 — Thử thật và cài đặt

## KL-29 (A) Thử thật, đo chất lượng

- **Cần có:** KL-09 đến KL-25; 20 ảnh chữ trong `src/test_assets/real/` (không chứa thông tin cá nhân).
- **Spec:**
  - OCR: script in tỉ lệ ký tự sai so với `expected.txt`.
  - Xuất: thời gian, lỗi tràn chữ, dung lượng tệp trên máy yếu nhất.
  - Dịch: người biết hai thứ tiếng chấm một bộ câu mẫu cả hai chiều; tính chi phí mỗi bản dịch.
  - 10–15 người thử: đoán câu, xem dịch, lưu, xuất ảnh. Mục tiêu 8/10 người tự làm được; trung vị dưới 60 giây để ra ảnh.
- **Pipeline:** thử → bảng số liệu → vá lỗi rẻ → thử lại.
- **Test:** bảng kết quả dán vào report.
- **Code tại:** `src/integration_test/ocr_accuracy_test.dart`, `src/test_assets/real/`.
- **Branch & PR:** làm trên branch `KL-29` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-29.md`

## KL-30 (B) Sở thích, câu đã ẩn, nhắc hằng ngày

- **Cần có:** KL-18, KL-19.
- **Tài liệu:** https://pub.dev/packages/flutter_local_notifications
- **Spec:**
  - Chọn chủ đề và ngôn ngữ chơi (áp dụng từ ngày sau); ẩn một câu; xem lại danh sách đã ẩn.
  - Nhắc hằng ngày tuỳ chọn, mặc định tắt; chạm mở Home; không lộ đáp án.
- **Pipeline:** cài đặt → `user_topics` / `hidden_quotes`; nhắc lên lịch tại máy.
- **Test:** pgTAP: câu ẩn không được chọn; đổi chủ đề giữa lượt không đổi đề. Widget: tắt nhắc thì huỷ lịch.
- **Code tại:** `src/lib/features/daily/`, `src/lib/features/account/`.
- **Branch & PR:** làm trên branch `KL-30` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-30.md`
