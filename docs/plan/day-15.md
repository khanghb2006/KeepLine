# Ngày 15 — Thanh toán

## QS-29 (A) Thanh toán trong app (Google Play Billing)

- **Cần có:** QS-28; tài khoản Google Play Developer (phí một lần $25) và hồ sơ nhận tiền. Đăng ký **từ tuần 1** vì xét duyệt mất thời gian.
- **Tài liệu:** https://pub.dev/packages/in_app_purchase · https://developer.android.com/google/play/billing
- **Spec:**
  - Đặt `applicationId` cuối cùng, tạo keystore (`key.properties`, `*.jks` không commit), tải bản ký lên kênh Internal testing (chưa lên đó thì không thử mua được).
  - Tạo gói đăng ký `pro_monthly` 125.000đ trên Play Console.
  - Nút mua → luồng Play; gửi `purchaseToken` cho QS-30. **App không tự đổi gói.**
  - Có "Khôi phục giao dịch"; xử lý huỷ, đang chờ, lỗi.
- **Pipeline:** mua → `purchaseStream` → gửi token → máy chủ xác nhận → `completePurchase` → tải lại `profiles`.
- **Test:** thủ công bằng tài khoản license tester: mua, huỷ giữa chừng, khôi phục. Widget: các trạng thái hiện đúng.
- **Code tại:** `src/lib/features/account/billing.dart`, `src/android/src/build.gradle.kts`.
- **Branch & PR:** làm trên branch `QS-29` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/QS-29.md`

## QS-30 (B) Máy chủ xác minh giao dịch

- **Cần có:** QS-29 (làm song song, dùng token thử); service account của Play Developer API.
- **Tài liệu:** https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2 · https://developer.android.com/google/play/billing/rtdn-reference
- **Spec:**
  - Function `verify-purchase`: hỏi Play Developer API về token; hợp lệ thì ghi `subscriptions` và đặt `plan = 'pro'`, `plan_expires_at`.
  - Một token chỉ gắn với một tài khoản.
  - Gia hạn/huỷ/hoàn tiền: nhận thông báo Real-time Developer Notifications (xác thực nguồn gửi) rồi hỏi lại API. Nếu không kịp, ít nhất hỏi lại khi mở app.
- **Pipeline:** token → Play API → cập nhật `profiles`.
- **Test:** (Deno, giả Play API) token hợp lệ → pro; hết hạn/giả → giữ free; token đã dùng ở tài khoản khác bị từ chối; thông báo không xác thực bị bỏ.
- **Code tại:** `supabase/functions/verify-purchase/`, `supabase/functions/play-notify/`, `supabase/migrations/`.
- **Branch & PR:** làm trên branch `QS-30` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/QS-30.md`
