# Ngày 14 — GIF và tài khoản

## KL-27 (A) Xuất GIF

- **Cần có:** KL-25.
- **Spec:**
  - 3–5 giây, 8–12 fps, cạnh ngắn 480–720 px, lặp.
  - Báo dung lượng dự kiến; quá lớn thì gợi ý MP4. Tiến độ, huỷ như KL-25.
- **Pipeline:** `QuoteDesign` → khung → GIF.
- **Test:** unit: kích thước, số khung. Thủ công: gửi qua 2 app đích.
- **Code tại:** `src/lib/features/studio/`.
- **Branch & PR:** làm trên branch `KL-27` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-27.md`

## KL-28 (B) Màn tài khoản và xoá tài khoản

- **Cần có:** KL-20, KL-26.
- **Tài liệu:** https://support.google.com/googleplay/android-developer/answer/13327111
- **Spec:**
  - Màn "Tài khoản": lượt dịch còn lại, dung lượng đã dùng, đóng góp của tôi, đăng xuất.
  - **Xoá tài khoản** xác nhận 2 bước → function xoá ghi chú, bản dịch riêng, lịch sử chơi, đơn đang chờ, user. Câu đã phát hành vẫn ở kho.
- **Pipeline:** `profiles` + `ai_usage` + `storage_used` → màn hình; xoá → Edge Function.
- **Test:** widget: hiển thị đúng. Supabase local: xoá xong không còn dữ liệu riêng, người khác và kho chung không đổi.
- **Code tại:** `src/lib/features/account/`, `supabase/functions/delete-account/`.
- **Branch & PR:** làm trên branch `KL-28` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-28.md`
