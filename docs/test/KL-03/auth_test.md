# auth_test (KL-03)
Hàm được test (theo spec, chưa có code):
- `src/lib/main.dart:MyApp` — chọn màn theo trạng thái đăng nhập.
- `src/lib/features/auth/login_page.dart:LoginPage` — nút đăng nhập và báo lỗi.
- `src/lib/features/library/home_page.dart:HomePage` — nút đăng xuất.

Dùng `AuthService` giả và `NoteRepository` giả (của KL-04). Không gọi Google hay Supabase thật.

## Widget test

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | Chưa đăng nhập | `currentUserId = null` | Màn đăng nhập có nút "Đăng nhập bằng Google", không có Home |
| 2 | Đã có phiên | `currentUserId = 'a'` | Vào thẳng Home, có nút đăng xuất |
| 3 | Đăng nhập thành công | Bấm nút, auth giả phát `'a'` | Chuyển sang Home |
| 4 | Huỷ giữa chừng | `signInWithGoogle` trả về bình thường, không phát gì | Vẫn ở màn đăng nhập, không có SnackBar, nút bấm lại được |
| 5 | Đăng nhập lỗi | `signInWithGoogle` ném lỗi | SnackBar "Đăng nhập thất bại, thử lại", nút bấm lại được |
| 6 | Bấm liên tiếp | `signInWithGoogle` chưa xong, bấm 2 lần | Chỉ gọi 1 lần, nút bị khoá |
| 7 | Đăng xuất | Ở Home, bấm đăng xuất, auth giả phát `null` | Về màn đăng nhập |
| 8 | Mất phiên khi đang xem chi tiết | Mở chi tiết ghi chú, auth giả phát `null` | Về màn đăng nhập, không còn nội dung ghi chú |
| 9 | Đổi tài khoản (phân quyền) | A đăng xuất, B đăng nhập; repo giả trả dữ liệu theo user | Chỉ thấy ghi chú của B, không còn của A |
| 10 | Thiếu cấu hình | `MyApp()` không có `auth`, bấm nút | Màn đăng nhập, SnackBar "Thiếu cấu hình", không crash |

## Thử tay trên điện thoại (không viết code test)

| # | Việc làm | Kết quả mong đợi |
|---|---|---|
| M1 | Đăng nhập bằng tài khoản trong test users | Vào Home; Supabase → Authentication → Users có tài khoản đó |
| M2 | Tắt hẳn app, mở lại | Vẫn ở Home |
| M3 | Đăng xuất, bấm đăng nhập lại | Google cho chọn tài khoản |
| M4 | Đóng hộp chọn tài khoản | Không báo lỗi |
| M5 | Tắt mạng rồi đăng nhập | Báo đăng nhập thất bại, không crash |
| M6 | Bỏ `GOOGLE_WEB_CLIENT_ID`, chạy lại, bấm nút | Báo "Thiếu cấu hình" |
