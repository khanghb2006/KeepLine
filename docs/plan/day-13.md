# Ngày 13 — Sửa, xoá, xuất

## KL-25 (A) Sửa / xoá, quản lý sách

- **Cần có:** KL-13, KL-10, KL-17, KL-19.
- **Tài liệu:** https://api.flutter.dev/flutter/material/Dismissible-class.html
- **Spec:**
  - "Sửa": dùng lại màn sửa nội dung và form ở chế độ sửa; giữ lịch sử chat.
  - "Xoá" có xác nhận; vuốt xoá kèm Hoàn tác 5 giây, hết giờ mới xoá thật (dòng DB **và file trong Storage**, để trả lại dung lượng).
  - Màn "Sách": số ghi chú; đổi tên/tác giả; chỉ xoá sách không còn ghi chú.
- **Pipeline:** chi tiết → Sửa → `updateNote`. Xoá → confirm → `deleteNote` + xoá file.
- **Test:** pgTAP: xoá ghi chú mất chat, còn tag; xoá sách còn ghi chú bị từ chối. Widget: Hoàn tác giữ nguyên; xoá thật gọi xoá file.
- **Code tại:** `src/lib/features/library/`, `src/lib/features/editor/`, `src/lib/db/notes_repo.dart`.
- **Branch & PR:** làm trên branch `KL-25` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-25.md`

## KL-26 (B) Xuất Markdown / CSV

- **Cần có:** KL-12.
- **Tài liệu:** https://pub.dev/packages/share_plus · https://www.rfc-editor.org/rfc/rfc4180
- **Spec:**
  - Menu "Xuất" → Markdown hoặc CSV, xuất **các ghi chú đang hiện**.
  - Markdown: tiêu đề (nếu có), nội dung (LaTeX giữ nguyên), `**Đáp án:**` cho bài tập, dòng nguồn, `Tags: #a #b`, ngăn bằng `---`. Câu hay dùng `>`.
  - CSV: `type,title,content,answer,book,author,page,tags,created_at`, escape đúng RFC 4180, UTF-8 có BOM. Ô bắt đầu bằng `= + - @` thêm `'` phía trước (chống chạy công thức trong Excel).
  - `toMarkdown`, `toCsv` là hàm thuần; ghi file tạm rồi chia sẻ.
- **Pipeline:** danh sách hiện tại → hàm xuất → file tạm → share.
- **Test (`tests/export/export_test.dart`):** phẩy, ngoặc kép, xuống dòng parse lại đúng (gói `csv`, dev dependency); ô `=1+1` được vô hiệu; `problem` có đáp án; danh sách rỗng → "Không có gì để xuất".
- **Code tại:** `src/lib/features/export/export.dart`, `tests/export/export_test.dart`.
- **Branch & PR:** làm trên branch `KL-26` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-26.md`
