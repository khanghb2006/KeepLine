# Ngày 6 — Sửa nội dung và kho câu chung

## KL-11 (A) Màn sửa nội dung

- **Cần có:** KL-09.
- **Tài liệu:** https://api.flutter.dev/flutter/material/TextField-class.html
- **Spec:**
  - `joinLines(List<String>)`: nối bằng khoảng trắng; dòng kết thúc `-` thì bỏ `-` và nối liền; kết thúc `.!?:` thì xuống dòng.
  - `TextField` nhiều dòng, sửa tự do; nút "Gộp đoạn / Giữ ngắt dòng" (mặc định gộp).
  - Ảnh vừa chụp/chọn (file tạm, không lưu) thu nhỏ phía trên, chạm để xem lớn.
  - Chọn loại lưu: **Câu hay** (mặc định) hoặc **Ghi chú**. "Tiếp" tắt khi text rỗng.
  - Màn này nhận `String` ban đầu (không phụ thuộc OCR) để KL-13, KL-24 dùng lại.
- **Pipeline:** `OcrLine[]` → `joinLines` → `EditContentPage(initialText)` → text cuối.
- **Test:** `tests/editor/join_lines_test.dart`: `["Học", "tập suốt đời"]` → một dòng; `["bất-", "tận"]` → `"bấttận"`; `["Xong rồi.", "Câu mới"]` → xuống dòng; rỗng → `""`.
- **Code tại:** `src/lib/features/editor/edit_content_page.dart`, `join_lines.dart`.
- **Branch & PR:** làm trên branch `KL-11` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-11.md`

## KL-12 (B) Kho câu chung, lưu theo ID

- **Cần có:** KL-02, KL-04, KL-06, KL-08 đã merge.
- **Tài liệu:** https://supabase.com/docs/guides/database/postgres/row-level-security · https://supabase.com/docs/guides/database/functions
- **Spec:**
  - Migration mới: `quotes`, `topics`, `quote_topics`, `quote_rights`; `notes` thêm `quote_id`, `personal_comment`, `is_favorite`; `content` cho phép NULL theo quy tắc trong PLAN.
  - RLS: người đăng nhập chỉ đọc câu đã phát hành; không ai ghi `quotes` từ client. `quote_rights` không đọc được từ client.
  - Hàm `save_quote(quote_id)`: lưu một lần, đã lưu thì trả bản lưu cũ; câu bị gỡ thì từ chối.
  - **Đọc trước, ghi sau:** `Note` có chữ hiển thị (từ `content` hoặc `quotes.text`), nguồn công khai và cờ tạm ẩn; danh sách, chi tiết lấy một trang trong một truy vấn.
  - Mở rộng `search_notes` để tìm cả chữ, tác giả của câu chung.
- **Pipeline:** migration → `supabase db reset` → `supabase test db` → sửa `Note`, `NoteRepository` → màn hình.
- **Test:** pgTAP: ghi chú cũ đọc được; không được có cả hai hoặc thiếu cả `quote_id` và `content`; lưu hai lần ra một dòng; A không thấy bản lưu của B; client không sửa được `quotes`; tìm không dấu ra cả câu riêng và câu tham chiếu. Dart: `Note.fromJson` với `content` null; câu bị gỡ hiện "tạm ẩn".
- **Code tại:** `supabase/migrations/`, `supabase/tests/quote_test.sql`, `src/lib/db/`, `src/lib/features/library/`.
- **Branch & PR:** làm trên branch `KL-12` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-12.md`
