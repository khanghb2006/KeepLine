# Ngày 10 — Đề và đáp án

## KL-19 (A) Giải đề → bài "đề + đáp án"

- **Cần có:** KL-17, KL-14, KL-13; KL-18 (nút hỏi thêm).
- **Tài liệu:** https://ai.google.dev/gemini-api/docs/image-understanding
- **Spec:**
  - Nút **Giải đề**: gửi ảnh, system prompt (trong Edge Function, `task: 'solve'`) yêu cầu trả đúng 2 phần `<de>…</de>` (chép đề) và `<dap_an>…</dap_an>` (lời giải từng bước), Markdown + LaTeX; thiếu dữ kiện hoặc ảnh không đọc được thì nói rõ, không tự bịa.
  - `parseSolution(String) → ({String problem, String answer})`; thiếu thẻ → đề để trống, toàn bộ text vào đáp án (không mất kết quả đã trả tiền).
  - Màn kết quả: đề và đáp án, mỗi phần xem trước/sửa được; dòng cảnh báo "Đáp án do AI tạo, hãy kiểm tra lại".
  - Lưu `type = problem` qua form KL-13 → mở màn chi tiết, có nút **Hỏi trợ lý** (KL-18).
  - Spinner, Huỷ, lỗi: dùng lại cách của KL-17.
- **Pipeline:** ảnh → `LlmClient` → `parseSolution` → xem/sửa → `NoteDraft{content: đề, answer: đáp án}` → lưu.
- **Test (`tests/ai/parse_solution_test.dart`):** đủ 2 thẻ; thiếu thẻ; thẻ không đóng; có LaTeX chứa `<`, `>`. Widget: lưu xong chi tiết hiện đủ đề + đáp án.
- **Code tại:** `src/lib/features/ai/solve.dart`, `solve_page.dart`.
- **Branch & PR:** làm trên branch `KL-19` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-19.md`

## KL-20 (B) Lưu câu trả lời từ chat

- **Cần có:** KL-18.
- **Tài liệu:** https://api.flutter.dev/flutter/material/PopupMenuButton-class.html
- **Spec:**
  - Mỗi câu trả lời có menu: **Lưu thành ghi chú mới**, **Lưu làm đáp án**, **Sao chép**.
  - Ghi chú mới: `NoteDraft{type: note, content: câu trả lời}`, form điền sẵn tiêu đề = câu hỏi, cùng sách với ghi chú gốc.
  - Làm đáp án: ghi chú gốc thành `problem`, `answer` = câu trả lời; đã có đáp án thì hỏi "Thay / Nối thêm / Huỷ".
- **Pipeline:** message → menu → form KL-13 hoặc `updateNote`.
- **Test:** unit: nối thêm giữ đáp án cũ; tìm kiếm thấy đáp án mới. Widget: lưu thành ghi chú mới → Home tăng 1; thay đáp án có xác nhận.
- **Code tại:** `src/lib/features/ai/chat_page.dart`, `src/lib/db/notes_repo.dart`, `tests/ai/save_reply_test.dart`.
- **Branch & PR:** làm trên branch `KL-20` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-20.md`
