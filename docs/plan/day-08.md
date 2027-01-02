# Ngày 8 — Thiết kế bài đăng và tìm kiếm

## KL-15 (A) Trình thiết kế bài đăng

- **Cần có:** KL-04, KL-12.
- **Tài liệu:** https://api.flutter.dev/flutter/widgets/RepaintBoundary-class.html · https://api.flutter.dev/flutter/painting/TextPainter-class.html · https://developer.android.com/reference/android/media/MediaCodec
- **Spec:**
  - **Làm đầu tiên (giới hạn 2 giờ):** thử xuất một MP4 ngắn trên máy thật, ghi thư viện, giấy phép, dung lượng APK, thời gian vào report. Không được thì báo để cắt KL-25/27.
  - Nút **Tạo bài đăng** ở màn chi tiết; chỉ với câu được phép xuất.
  - Model `QuoteDesign`: chữ, nguồn, tỉ lệ (1:1, 4:5, 9:16), font, cỡ, căn lề, nền, mẫu.
  - 3 mẫu: **Trang sách**, **Tối giản**, **Ảnh dọc**. Nền: màu, chuyển màu, ảnh mẫu, ảnh cá nhân (có lớp tối).
  - Đo chữ, tự giảm cỡ tới ngưỡng đọc được; còn tràn thì báo, không cắt.
  - Chỉnh thiết kế không ghi đè câu trong thư viện. Font và ảnh đóng gói phải có quyền dùng.
- **Pipeline:** câu → `QuoteDesign` → widget xem trước.
- **Test:** unit: chọn cỡ chữ theo khung, câu quá dài trả trạng thái tràn. Widget: đổi tỉ lệ / mẫu cập nhật xem trước; tiếng Việt đủ dấu. Thủ công trên máy thật.
- **Code tại:** `src/lib/features/studio/`, `tests/studio/`.
- **Branch & PR:** làm trên branch `KL-15` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-15.md`

## KL-16 (B) Tìm và lọc

- **Cần có:** KL-08, KL-10, KL-14.
- **Tài liệu:** https://api.flutter.dev/flutter/material/ChoiceChip-class.html
- **Spec:**
  - Hai phạm vi tìm: **Đã lưu** và **Kho chung**; bỏ dấu, từ khoá trống trở về danh sách.
  - Lọc thư viện: nhiều tag (AND), sách, tác giả, yêu thích. Lọc kho: chủ đề, ngôn ngữ, tác giả, tác phẩm.
  - Nút bật/tắt yêu thích ở chi tiết.
- **Pipeline:** filter state → `searchNotes(q, filters)` / `searchQuotes(q, filters)` → `rpc`.
- **Test:** pgTAP: từng bộ lọc, lọc + từ khoá, không có kết quả, câu chưa phát hành không ra.
- **Code tại:** `src/lib/features/search/`, `supabase/migrations/`, `supabase/tests/filter_test.sql`.
- **Branch & PR:** làm trên branch `KL-16` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-16.md`
