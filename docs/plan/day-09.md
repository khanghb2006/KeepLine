# Ngày 9 — Công thức và trợ lý

## KL-17 (A) Đọc công thức từ ảnh

- **Cần có:** KL-15, KL-14, KL-13.
- **Tài liệu:** https://ai.google.dev/gemini-api/docs/image-understanding
- **Spec:**
  - Nút **Đọc công thức**: gửi ảnh với system prompt (trong Edge Function, `task: 'transcribe'`) yêu cầu: chép lại đúng nội dung trong ảnh thành Markdown; công thức dùng `$…$` / `$$…$$`; hoá học viết bằng LaTeX thường (không `\ce{}`); không giải, không thêm lời dẫn; chỗ không đọc được ghi `[?]`.
  - Đang chạy: spinner + nút Huỷ (bỏ qua kết quả về muộn).
  - Kết quả mở ở `EditContentPage` có tab **Xem trước** (`RichContent`) và **Sửa**, ảnh gốc để đối chiếu.
  - Lưu `type = formula` qua form KL-13.
  - Lỗi → thông báo theo loại lỗi của `LlmClient` + nút Thử lại; hết lượt → hộp thoại nâng cấp.
- **Pipeline:** ảnh → `LlmClient` → Markdown → xem trước/sửa → `NoteDraft` → lưu.
- **Test:** widget test với `LlmClient` giả: kết quả hiện ở xem trước; lỗi `quota`, `busy` hiện đúng thông báo; Huỷ không chuyển màn. Thủ công: 3 ảnh (toán in, hoá, chữ viết tay trên bảng), dán kết quả vào report.
- **Code tại:** `src/lib/features/ai/transcribe.dart`, `src/lib/features/editor/edit_content_page.dart`.
- **Branch & PR:** làm trên branch `KL-17` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-17.md`

## KL-18 (B) Chat với trợ lý

- **Cần có:** KL-15, KL-14, KL-16.
- **Tài liệu:** https://ai.google.dev/gemini-api/docs/text-generation
- **Spec:**
  - Nút **Hỏi trợ lý** ở màn chi tiết → chat gắn với ghi chú. Ở luồng lấy chữ: lưu trước rồi hỏi.
  - App chỉ gửi `{task:'chat', noteId, question}`. Function tự đọc ghi chú và lịch sử **bằng quyền của người dùng** (RLS), đặt ghi chú trong thẻ `<note>` (là dữ liệu, không phải lệnh), trả lời bằng tiếng Việt, công thức dùng `$…$`.
  - Gửi tối đa 20 tin gần nhất. `// ponytail: cắt cứng 20 tin, tóm tắt lịch sử khi cần`.
  - Function chỉ lưu câu hỏi và trả lời khi Gemini trả lời thành công.
  - Trả lời dựng bằng `RichContent`; đang chờ thì khoá nút gửi; có "Xoá cuộc trò chuyện".
- **Pipeline:** câu hỏi → function → ghi chú + lịch sử → Gemini → lưu 2 message → app cập nhật.
- **Test:** (Deno) request có ghi chú và lịch sử đúng thứ tự; `noteId` của người khác bị từ chối và không tốn lượt; Gemini lỗi → không lưu, hoàn lượt. Widget: lỗi thì câu hỏi còn trong ô nhập.
- **Code tại:** `src/lib/features/ai/chat_page.dart`, `supabase/functions/ai/`.
- **Branch & PR:** làm trên branch `KL-18` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-18.md`
