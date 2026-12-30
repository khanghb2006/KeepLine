# Ngày 8 — AI và giới hạn lượt

> Cần có API key Gemini trước khi bắt đầu.

## KL-15 (A) Edge Function `ai` gọi Gemini + LlmClient

- **Cần có:** KL-03; API key Gemini từ Google AI Studio.
- **Tài liệu:** https://ai.google.dev/gemini-api/docs/text-generation · https://ai.google.dev/gemini-api/docs/image-understanding · https://supabase.com/docs/guides/functions
- **Spec:**
  - Khoá nằm trong `supabase secrets set GEMINI_API_KEY=…`; app không bao giờ thấy khoá.
  - Edge Function `ai` nhận `{task: 'transcribe'|'solve'|'chat', image?, noteId?, question?}`. **System prompt nằm ở máy chủ**; app không gửi được prompt tuỳ ý thay system.
  - Bắt buộc đăng nhập; giới hạn ảnh 2 MB, câu hỏi 2000 ký tự.
  - Gọi `POST https://generativelanguage.googleapis.com/v1beta/interactions`, header `x-goog-api-key`, `Api-Revision: 2026-05-20`; body `model: "gemini-3.8-flash"`, `system_instruction`, `input: [{type:"text",…}, {type:"image", data, mime_type}]`, `store: false`. Không gửi `temperature`, `top_p`, `top_k`.
  - Trả lời: ghép text trong `steps[]` loại `model_output`. **Trước khi code**, mở API reference xác nhận cấu trúc `steps`, tên trường đếm token và cách gửi lịch sử chat; ghi vào report.
  - Tên model đặt trong biến môi trường để đổi không cần sửa code.
  - Lỗi trả mã rõ ràng: `quota` (KL-16), `busy` (429/503), `blocked`, `failed`. Không log ảnh, nội dung, khoá.
  - App: `LlmClient` gọi `functions.invoke('ai')`, timeout 120 giây. Trước lần dùng đầu, báo người dùng: ảnh và nội dung được gửi tới Google.
- **Pipeline:** app → `functions.invoke` → kiểm đăng nhập + quota → Gemini → `{text, remaining}`.
- **Test:** (Deno test, giả `fetch`) body đúng; chưa đăng nhập → 401; ảnh quá lớn → từ chối, không gọi Gemini; lỗi Gemini ra đúng mã. Thủ công: một lượt thật.
- **Code tại:** `supabase/functions/ai/`, `src/lib/features/ai/llm_client.dart`.
- **Branch & PR:** làm trên branch `KL-15` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-15.md`

## KL-16 (B) Giới hạn lượt AI mỗi ngày

- **Cần có:** KL-02. Ghép vào function của KL-15 cuối ngày.
- **Tài liệu:** https://supabase.com/docs/guides/database/functions
- **Spec:**
  - Bảng `ai_usage(user_id, day, used)`; người dùng chỉ đọc dòng của mình.
  - Hàm SQL `consume_ai(uid)`: trong **một câu lệnh** kiểm giới hạn theo gói và cộng 1 (bấm liên tiếp không vượt được); hết lượt trả lỗi. `refund_ai(uid)` khi Gemini lỗi. Chỉ `service_role` gọi được.
  - Ngày tính theo giờ Việt Nam (`Asia/Ho_Chi_Minh`), reset lúc 0 giờ.
  - `pro` đã quá `plan_expires_at` → tính như `free`.
  - Một "lượt" = một lần gọi AI (đọc công thức, giải đề, hoặc một câu chat). OCR trên máy không tính.
  - App hiện "Còn n/5 lượt hôm nay"; hết lượt → hộp thoại mời nâng cấp (màn nâng cấp làm ở KL-28).
- **Pipeline:** `ai` function → `consume_ai` → Gemini → (lỗi thì `refund_ai`).
- **Test:** (pgTAP) free được 5, lần 6 bị chặn; pro được 10; hết hạn pro về 5; qua ngày mới reset; người dùng thường không gọi được `consume_ai`/`refund_ai` và không sửa được `ai_usage`.
- **Code tại:** `supabase/migrations/`, `supabase/tests/quota_test.sql`, `supabase/functions/ai/`, `src/lib/features/ai/quota_badge.dart`.
- **Branch & PR:** làm trên branch `KL-16` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-16.md`
