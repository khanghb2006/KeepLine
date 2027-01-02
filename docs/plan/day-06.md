# Ngày 6 — Sửa nội dung và kho câu chung

## KL-11 (A) Sửa nội dung và lưu

- **Cần có:** KL-09.
- **Tài liệu:** https://api.flutter.dev/flutter/material/TextField-class.html
- **Spec:** chi tiết ở [../spec/KL-11.md](../spec/KL-11.md).
  - `joinLines`: dòng cuối `-` thì nối liền; `,` `;` thì gộp; `.!?:` thì xuống dòng; không có dấu thì gộp khi dòng sau bắt đầu bằng chữ thường.
  - `TextField` nhiều dòng, sửa tự do; hashtag gõ thẳng trong chữ, không bắt buộc.
  - Ảnh vừa chụp/chọn (file tạm, không lưu) thu nhỏ phía trên, chạm để xem lớn.
  - **Tiếp** mở màn **Lưu vào đâu**: **Tạo mới**, hoặc thêm vào cuối một mục đã lưu (ngăn bằng đường kẻ).
  - Màn sửa nhận `String` ban đầu (không phụ thuộc OCR) để KL-13, KL-24 dùng lại.
- **Pipeline:** `OcrLine[]` → `joinLines` → `EditContentPage` → `SaveTargetPage` → `addNote` / `updateNote`.
- **Test:** unit `joinLines` theo từng dòng của bảng luật; widget: tạo mới, thêm vào mục cũ giữ nội dung cũ, lưu lỗi thì còn nguyên chữ.
- **Code tại:** `src/lib/features/editor/`, `src/lib/features/library/note_list.dart`.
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
