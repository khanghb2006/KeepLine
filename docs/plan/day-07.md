# Ngày 7 — Lưu trọn luồng

## KL-13 (A) Form nguồn + lưu trọn luồng

- **Cần có:** KL-11, KL-10, KL-04.
- **Tài liệu:** https://supabase.com/docs/guides/database/functions
- **Spec:**
  - **Không lưu ảnh:** không dùng Storage, `image_path` để trống.
  - **Ghi chú mới:** mở form nguồn rồi lưu.
  - **Thêm vào ghi chú cũ:** chọn ghi chú từ danh sách; chữ mới nối vào cuối `content`, cách một dòng trống; giữ nguyên nguồn và tag; không mở form.
  - Màn chi tiết có nút **Thêm từ ảnh**: đi cùng luồng chụp → chọn dòng → sửa, rồi nối thẳng vào ghi chú đang mở.
  - Form: tiêu đề, sách (gợi ý từ sách đã lưu), tác giả, trang, `TagPicker`; không bắt buộc. Nút "Quét ISBN" để tắt (KL-21).
  - Nhận `NoteDraft{type, content, answer?}`, dùng chung cho chữ, công thức, giải đề.
  - "Lưu" gọi một hàm SQL `save_note` (sách + ghi chú + tag trong một transaction). Lỗi thì giữ nguyên form.
- **Pipeline:** text → ghi chú mới: form → `rpc('save_note')`; ghi chú cũ: nối `content` → `updateNote` → SnackBar "Đã lưu".
- **Test:** pgTAP: lỗi giữa chừng không để lại dữ liệu; 2 ghi chú cùng sách → 1 dòng `books`. Widget: thêm vào ghi chú cũ giữ nội dung cũ và nối chữ mới ở cuối. Integration: cả luồng với ảnh mẫu.
- **Code tại:** `src/lib/features/editor/save_form_page.dart`, `src/lib/db/notes_repo.dart`, `supabase/migrations/`, `src/integration_test/full_flow_test.dart`.
- **Branch & PR:** làm trên branch `KL-13` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-13.md`

## KL-14 (B) Hiển thị Markdown + LaTeX

- **Cần có:** KL-04.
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
- **Branch & PR:** làm trên branch `KL-14` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-14.md`
