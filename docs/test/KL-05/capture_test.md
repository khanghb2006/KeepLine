# capture_test (KL-05)
Hàm được test: `src/lib/features/capture/capture_sheet.dart:startCapture` — hỏi nguồn ảnh, lấy ảnh, mở màn tác vụ, báo lỗi; `photo_action_page.dart:PhotoActionPage` — hiện ảnh và ba tác vụ.

Widget test dùng `HomePage` với repository giả và `pick` giả; không mở camera hay thư viện thật.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | bình thường: mở sheet | bấm FAB | thấy "Chụp ảnh", "Chọn từ thư viện" |
| 2 | chụp ảnh | chọn "Chụp ảnh", `pick` trả path | `pick` nhận `ImageSource.camera`; mở `PhotoActionPage` đúng path, có đủ ba nút |
| 3 | chọn thư viện | chọn "Chọn từ thư viện", `pick` trả path | `pick` nhận `ImageSource.gallery`; mở `PhotoActionPage` |
| 4 | biên: đóng sheet | bấm ra ngoài sheet | không gọi `pick`, ở lại Home |
| 5 | biên: huỷ camera / thư viện | `pick` trả `null` | ở lại Home, không có SnackBar |
| 6 | lỗi camera | `pick` ném `PlatformException` | SnackBar "Không mở được camera", không crash |
| 7 | lỗi thư viện | như trên, nguồn thư viện | SnackBar "Không mở được thư viện ảnh" |
| 8 | nút chưa nối | ở `PhotoActionPage`, bấm "Đọc công thức" | SnackBar "Chức năng đang làm" |

Không test tự động (thử trên máy thật): chụp và chọn ảnh thật, từ chối quyền, hiện ảnh. Dòng "Không mở được ảnh" cũng để thử tay vì đọc file trong widget test không ổn định.
