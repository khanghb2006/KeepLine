# Ngày 9 — Xuất ảnh và đề mỗi ngày

## KL-17 (A) Xuất PNG/JPG và chia sẻ

- **Cần có:** KL-15.
- **Tài liệu:** https://pub.dev/packages/share_plus
- **Spec:**
  - Dựng đúng kích thước đích từ cùng `QuoteDesign`, không kèm thanh công cụ.
  - PNG và JPG; xem dung lượng; **Lưu vào máy** hoặc **Chia sẻ**.
  - Bỏ siêu dữ liệu vị trí của ảnh nền. Lỗi hoặc thiếu dung lượng thì không để tệp dở, giữ thiết kế.
- **Pipeline:** `QuoteDesign` → dựng ảnh → file tạm → lưu / share.
- **Test:** unit: kích thước tệp đúng 3 tỉ lệ. Widget: lỗi ghi file hiện thông báo và cho thử lại. Thủ công: mở tệp trên máy thật và 2 app đích.
- **Code tại:** `src/lib/features/studio/export.dart`, `tests/studio/`.
- **Branch & PR:** làm trên branch `KL-17` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-17.md`

## KL-18 (B) Thử thách mỗi ngày (máy chủ)

- **Cần có:** KL-12, KL-14.
- **Tài liệu:** https://supabase.com/docs/guides/database/functions · https://supabase.com/docs/guides/cron
- **Spec:**
  - Bảng `daily_pool`, `user_daily_quotes`, `user_topics`, `hidden_quotes`; vị trí khuyết và từ nhiễu do biên tập chọn sẵn (thêm vào lô nhập).
  - RPC `get_daily_challenge()`, `submit_daily_guess(challenge_id, attempt_id, answers)`, `reveal_daily_quote(challenge_id)`.
  - Luật chơi, chấm điểm, chọn câu theo PLAN. Khoá dòng khi ghi; `attempt_id` gửi lại không trừ lượt hai lần.
  - Đang chơi không trả nguyên văn. Câu bị gỡ thì cấp đề thay thế, mỗi ngày chỉ tính điểm một lần.
  - Kho hết câu phù hợp → nới chủ đề rồi nới chống lặp; vẫn hết thì trả trạng thái "chưa có câu".
- **Pipeline:** cron chuẩn bị `daily_pool` → app gọi RPC → máy chủ chấm.
- **Test:** pgTAP: mỗi ngày một đề; đúng lần 1/2/3 và có gợi ý ra đúng điểm; hết lượt 0 điểm; gửi lại cùng `attempt_id`; ranh giới 23:59/00:01 giờ Việt Nam; A không đọc được lượt của B; câu riêng và câu ẩn không được chọn.
- **Code tại:** `supabase/migrations/`, `supabase/tests/daily_test.sql`.
- **Branch & PR:** làm trên branch `KL-18` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-18.md`
