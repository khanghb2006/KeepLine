# Ngày 10 — Thẻ Hôm nay và dịch

## KL-19 (A) Thẻ Hôm nay

- **Cần có:** KL-18.
- **Spec:**
  - Thẻ đầu Home: đề, ô trống, lựa chọn, **Gợi ý**, **Kiểm tra**, **Đọc ngay**. Không bật hộp thoại che nội dung; thư viện luôn mở được.
  - Kết thúc lượt: nguyên văn, tác giả, nguồn, điểm, **Lưu**, **Tạo bài đăng**; mở lại cùng ngày hiện kết quả cũ.
  - Mất mạng giữ lựa chọn để thử lại; chỉ hiện điểm khi máy chủ xác nhận.
  - Cài đặt: **Luôn hiện nguyên câu**, **Ẩn thẻ Hôm nay** (lưu tại máy).
- **Pipeline:** `DailyRepository` → `DailyCard` → RPC.
- **Test:** widget với repo giả: điền đủ mới bấm được Kiểm tra; đúng 1/2 giữ ô đúng; Đọc ngay; lỗi mạng hiện Thử lại; không có đề.
- **Code tại:** `src/lib/features/daily/`, `tests/daily/`.
- **Branch & PR:** làm trên branch `KL-19` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-19.md`

## KL-20 (B) Function `translate` và hạn mức

- **Cần có:** KL-12; API key Gemini.
- **Tài liệu:** https://ai.google.dev/gemini-api/docs/text-generation · https://supabase.com/docs/guides/functions
- **Spec:**
  - Bảng `quote_translations`, `private_translations`, `ai_usage`; hàm `consume_ai(uid)` (một câu lệnh, theo giờ Việt Nam) và `refund_ai(uid)`, chỉ `service_role` gọi.
  - Edge Function `translate` nhận `{quoteId | noteId, targetLanguage}`. Bắt buộc đăng nhập, giới hạn 2000 ký tự, system prompt ở máy chủ, coi câu là dữ liệu chứ không phải lệnh.
  - Có bản đã duyệt hoặc bản riêng đã lưu thì trả luôn, không tốn lượt. Chỉ gửi đúng phần chữ cần dịch.
  - Gọi `https://generativelanguage.googleapis.com/v1beta/interactions`, `store: false`; tên model trong biến môi trường. **Trước khi code** xác nhận cấu trúc request/response trong API reference, ghi vào report.
  - Lỗi trả mã rõ: `quota`, `busy`, `blocked`, `failed`; không log nội dung, khoá.
  - Bản dịch kho do AI tạo là bản nháp tới khi người có quyền duyệt.
- **Pipeline:** app → `functions.invoke('translate')` → kiểm đăng nhập + bản có sẵn + hạn mức → Gemini → trả kết quả.
- **Test:** Deno (giả `fetch`): body đúng; 401; quá dài không gọi Gemini; có bản duyệt không gọi; lỗi thì hoàn lượt; câu của người khác bị từ chối. pgTAP: free 5 lượt, lần 6 bị chặn, qua ngày reset.
- **Code tại:** `supabase/functions/translate/`, `supabase/migrations/`, `supabase/tests/quota_test.sql`.
- **Branch & PR:** làm trên branch `KL-20` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-20.md`
