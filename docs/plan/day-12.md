# Ngày 12 — Ảnh đẹp hơn, dùng lại

## QS-23 (A) Cắt / nắn thẳng ảnh

- **Cần có:** QS-05, QS-07, QS-17.
- **Tài liệu:** https://pub.dev/packages/google_mlkit_document_scanner · https://developers.google.com/ml-kit/vision/doc-scanner
- **Spec:**
  - Android: nút "Chụp ảnh" dùng Document Scanner (dò cạnh, nắn thẳng, cắt — hợp cả giấy và bảng). iOS và chọn thư viện: giữ `image_picker`.
  - Ảnh sau scanner vẫn thu nhỏ tối đa 2048 px trước khi gửi AI.
  - Huỷ/lỗi → về Home, không crash.
- **Pipeline:** nút Chụp → scanner → path → `PhotoActionPage`.
- **Test:** thủ công: 3 tờ giấy nghiêng + 1 bảng, so số dòng OCR đúng trước/sau, ghi vào report. Unit: chọn nguồn theo nền tảng.
- **Code tại:** `src/lib/features/capture/scanner.dart`, `capture_sheet.dart`.
- **Branch & PR:** làm trên branch `QS-23` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/QS-23.md`

## QS-24 (B) Copy nhanh + chia sẻ

- **Cần có:** QS-04, QS-14.
- **Tài liệu:** https://api.flutter.dev/flutter/services/Clipboard-class.html · https://pub.dev/packages/share_plus
- **Spec:**
  - Danh sách: nút copy 1 chạm, chép **chỉ nội dung**, SnackBar "Đã chép".
  - `formatNote(Note n, Book? b)`: câu hay → `“text”` + `— Tác giả, Sách, tr. N` (thiếu phần nào bỏ phần đó); bài tập → `Đề:` + `Đáp án:`; loại khác → nội dung + nguồn. Công thức giữ nguyên mã LaTeX.
  - Chi tiết: "Chép kèm nguồn", "Chia sẻ".
- **Pipeline:** tap → `Clipboard.setData` / `formatNote` → `share_plus`.
- **Test (`tests/share/format_note_test.dart`):** đủ nguồn; thiếu trang/tác giả/sách không để dấu phẩy hay `—` treo; `problem`; `formula`. Widget: nút copy đưa đúng text vào clipboard.
- **Code tại:** `src/lib/features/share/format_note.dart`, `src/lib/features/library/`.
- **Branch & PR:** làm trên branch `QS-24` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/QS-24.md`
