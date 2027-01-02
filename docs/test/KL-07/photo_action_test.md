# photo_action_test (KL-07)
Hàm được test: `src/lib/features/capture/photo_action_page.dart:PhotoActionPage` — nút **Lấy chữ**.

Widget test với `readText` giả.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | bình thường | `readText` trả 2 dòng | nhận đúng path; mở màn **Chọn dòng** với 2 dòng đúng thứ tự |
| 2 | đang đọc | `readText` chưa trả | nút bị khoá, có vòng xoay |
| 3 | biên: không có chữ | trả danh sách rỗng | SnackBar "Không thấy chữ trong ảnh"; không mở màn chọn dòng |
| 4 | lỗi đọc | ném `PlatformException` | SnackBar "Không đọc được chữ"; bấm lại được |
| 5 | rời màn hình khi đang đọc | đóng màn rồi mới trả kết quả | không lỗi, không hiện gì, không mở màn chọn dòng |
| 6 | (KL-11) chọn xong | màn chọn dòng trả 2 dòng | mở màn **Sửa nội dung** với chữ đã nối và đúng ảnh |
| 7 | (KL-09) quay lại, không chọn | bấm nút quay lại ở màn chọn dòng | về màn ảnh, không có SnackBar |
| 8 | (KL-11) cả luồng | từ thư viện: chọn ảnh, lấy chữ, chọn dòng, sửa, **Tạo mới** | về thư viện, SnackBar "Đã lưu", danh sách có mục mới |
