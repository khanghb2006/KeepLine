# Ngày 11 — Song ngữ và đóng góp

## KL-21 (A) Xem song ngữ và bài đăng song ngữ

- **Cần có:** KL-17, KL-19, KL-20.
- **Spec:**
  - **Dịch** ở chi tiết và sau thử thách: đổi giữa nguyên văn / bản dịch / song ngữ, có nhãn nguồn bản dịch.
  - Lần đầu báo nội dung được gửi tới Google; câu riêng phải xem phần chữ rồi đồng ý. **Lưu bản dịch**, **Sửa bản của tôi**.
  - `QuoteDesign` nhận hai khối chữ, đổi thứ tự được; giữ nhãn "Bản dịch AI" trên tệp.
  - **Chia sẻ thử thách:** ảnh còn ô trống, không lộ đáp án ở cả hai ngôn ngữ.
- **Pipeline:** `TranslationRepository` → màn dịch → studio.
- **Test:** widget: từ chối đồng ý thì không gọi function; hết lượt vẫn đọc được nguyên văn; thiết kế song ngữ tràn thì báo; ảnh thử thách không chứa đáp án.
- **Code tại:** `src/lib/features/translation/`, `src/lib/features/studio/`, `tests/translation/`.
- **Branch & PR:** làm trên branch `KL-21` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-21.md`

## KL-22 (B) Đóng góp và duyệt (máy chủ)

- **Cần có:** KL-12, KL-14.
- **Tài liệu:** https://supabase.com/docs/guides/database/postgres/row-level-security · https://supabase.com/docs/guides/database/functions
- **Spec:**
  - Bảng `quote_submissions`, `quote_reviews`; vai trò biên tập viên kiểm ở máy chủ.
  - RPC gửi, rút, duyệt mới, gộp, yêu cầu bổ sung, từ chối, tạm ẩn; duyệt trong một transaction theo PLAN.
  - Người dùng đã rút, xoá hoặc sửa chữ trong lúc chờ thì không ghi đè bản của họ.
  - Tác vụ 02:00 giờ Việt Nam đánh dấu khả năng trùng; chạy lại không đổi quyết định đã có.
  - Giới hạn số đơn đang chờ mỗi tài khoản.
- **Pipeline:** gửi → hàng chờ → duyệt → cập nhật `notes.quote_id`.
- **Test:** pgTAP: người thường không tự duyệt được; biên tập chỉ thấy phần đã gửi; duyệt giữ tag và ngày lưu; đã lưu câu đích từ trước; rút rồi duyệt bị chặn; duyệt đồng thời ra một ID.
- **Code tại:** `supabase/migrations/`, `supabase/tests/submission_test.sql`.
- **Branch & PR:** làm trên branch `KL-22` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-22.md`
