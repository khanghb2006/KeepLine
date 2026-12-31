# Ngày 6 — Sửa nội dung và lọc

## KL-11 (A) Màn sửa nội dung

- **Cần có:** KL-09.
- **Tài liệu:** https://api.flutter.dev/flutter/material/TextField-class.html
- **Spec:**
  - `joinLines(List<String>)`: nối bằng khoảng trắng; dòng kết thúc `-` thì bỏ `-` và nối liền; kết thúc `.!?:` thì xuống dòng.
  - `TextField` nhiều dòng, sửa tự do; nút "Gộp đoạn / Giữ ngắt dòng" (mặc định gộp).
  - Ảnh vừa chụp/chọn (file tạm, không lưu) thu nhỏ phía trên, chạm để xem lớn.
  - Chọn loại lưu: **Câu hay** (mặc định) hoặc **Ghi chú**.
  - "Tiếp" → chọn **Ghi chú mới** hoặc **Thêm vào ghi chú cũ** (KL-13); tắt khi text rỗng.
  - Màn này nhận `String` ban đầu (không phụ thuộc OCR) để KL-17, KL-19, KL-25 dùng lại.
- **Pipeline:** `OcrLine[]` → `joinLines` → `EditContentPage(initialText)` → text cuối.
- **Test (`tests/editor/join_lines_test.dart`):**
  1. `["Học", "tập suốt đời"]` → `"Học tập suốt đời"`.
  2. `["bất-", "tận"]` → `"bấttận"`.
  3. `["Xong rồi.", "Câu mới"]` → xuống dòng.
  4. Rỗng → `""`.
- **Code tại:** `src/lib/features/editor/edit_content_page.dart`, `join_lines.dart`.
- **Branch & PR:** làm trên branch `KL-11` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-11.md`

## KL-12 (B) Lọc theo loại / tag / sách / tác giả

- **Cần có:** KL-08, KL-10.
- **Tài liệu:** https://api.flutter.dev/flutter/material/ChoiceChip-class.html
- **Spec:**
  - Nút "Lọc (n)" mở bottom sheet: loại, nhiều tag (AND), 1 sách, 1 tác giả, "Xoá lọc".
  - Mở rộng `search_notes` với tham số lọc (mặc định rỗng), kết hợp được với từ khoá.
- **Pipeline:** filter state ở Home → `searchNotes(q, type, tagIds, bookId, author)` → `rpc`.
- **Test:** (pgTAP) lọc loại; tag A; tag A+B; sách; tác giả; tag + từ khoá; không có kết quả.
- **Code tại:** `src/lib/features/search/filter_sheet.dart`, `supabase/migrations/`, `supabase/tests/filter_test.sql`.
- **Branch & PR:** làm trên branch `KL-12` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-12.md`
