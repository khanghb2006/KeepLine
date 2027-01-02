# photo_action_test (KL-07)
Hàm được test: `src/lib/features/capture/photo_action_page.dart:PhotoActionPage` — nút **Lấy chữ**.

Widget test với `readText` giả.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | bình thường | `readText` trả 2 dòng | nhận đúng path; bottom sheet hiện 2 dòng theo thứ tự |
| 2 | đang đọc | `readText` chưa trả | nút bị khoá, có vòng xoay |
| 3 | biên: không có chữ | trả danh sách rỗng | SnackBar "Không thấy chữ trong ảnh" |
| 4 | lỗi đọc | ném `PlatformException` | SnackBar "Không đọc được chữ"; bấm lại được |
| 5 | rời màn hình khi đang đọc | đóng màn rồi mới trả kết quả | không lỗi, không hiện gì |
