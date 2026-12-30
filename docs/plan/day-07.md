# Ngày 7 — Lưu trọn luồng

## QS-13 (A) Form nguồn + lưu trọn luồng (kèm ảnh)

- **Cần có:** QS-11, QS-10, QS-04.
- **Tài liệu:** https://supabase.com/docs/guides/storage · https://supabase.com/docs/guides/storage/security/access-control
- **Spec:**
  - Bucket riêng tư `notes`, đường dẫn `<user_id>/<uuid>.jpg`; policy: mỗi người chỉ đọc/ghi thư mục của mình; giới hạn 2 MB mỗi file.
  - Ảnh đã thu nhỏ ở QS-05 (2048 px) được tải lên khi lưu.
  - Form: tiêu đề, sách (gợi ý từ sách đã lưu), tác giả, trang, `TagPicker`; không bắt buộc. Nút "Quét ISBN" để tắt (QS-21).
  - Nhận `NoteDraft{type, content, answer?, imagePath?}`, dùng chung cho chữ, công thức, giải đề.
  - "Lưu" gọi một hàm SQL `save_note` (sách + ghi chú + tag trong một transaction). Lỗi thì xoá ảnh vừa tải lên và giữ nguyên form.
- **Pipeline:** ảnh → Storage → `rpc('save_note')` → Home, SnackBar "Đã lưu".
- **Test:** pgTAP: lỗi giữa chừng không để lại dữ liệu; 2 ghi chú cùng sách → 1 dòng `books`; B không đọc được ảnh của A. Integration: cả luồng với ảnh mẫu.
- **Code tại:** `src/lib/features/editor/save_form_page.dart`, `src/lib/db/notes_repo.dart`, `supabase/migrations/`, `src/integration_test/full_flow_test.dart`.
- **Branch & PR:** làm trên branch `QS-13` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/QS-13.md`

## QS-14 (B) Hiển thị Markdown + LaTeX

- **Cần có:** QS-04.
- **Tài liệu:** https://pub.dev/packages/gpt_markdown · https://pub.dev/packages/flutter_math_fork
- **Spec:**
  - **Làm đầu tiên:** `flutter pub add gpt_markdown`, build APK debug trên Flutter 3.50 và dựng thử 1 công thức. Không được thì thử `flutter_math_fork` + tự tách `$…$`; ghi kết quả vào report.
  - Widget `RichContent(String markdown)`: chữ thường, `$…$`, `$$…$$`.
  - LaTeX lỗi → hiện mã nguồn thô, không crash, không màn đỏ.
  - Công thức dài cuộn ngang được.
  - Dùng ở màn chi tiết (nội dung và đáp án). Danh sách vẫn để text thường.
- **Pipeline:** `content` → `RichContent` → màn hình.
- **Test (`tests/render/rich_content_test.dart`):** dựng được phân số, căn, tích phân, chỉ số hoá học (`H_2SO_4`), mũi tên phản ứng có điều kiện (`\xrightarrow{t^\circ}`); LaTeX thiếu ngoặc không ném lỗi; text có ký hiệu `$` đơn lẻ vẫn hiện.
- **Code tại:** `src/lib/features/render/rich_content.dart`, `src/lib/features/library/note_detail_page.dart`.
- **Branch & PR:** làm trên branch `QS-14` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/QS-14.md`
