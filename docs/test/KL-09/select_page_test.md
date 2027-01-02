# select_page_test (KL-09)
Hàm được test: `src/lib/features/select/select_page.dart:SelectPage` — chọn dòng trên ảnh.

Widget test với 3 dòng giả và `readSize` giả. Không đụng dữ liệu người dùng nên không có case phân quyền.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | mặc định | mở màn, bấm **Tiếp** | trả cả 3 dòng; nút trái ghi **Bỏ hết** |
| 2 | bỏ một dòng | chạm dòng 2, bấm **Tiếp** | trả dòng 1 và 3, đúng thứ tự |
| 3 | bật lại | chạm dòng 2 hai lần, bấm **Tiếp** | trả 3 dòng |
| 4 | biên: chạm ngoài khung | chạm chỗ trống, bấm **Tiếp** | trả 3 dòng |
| 5 | quẹt để bỏ | quẹt từ dòng 1 (đang chọn) đến dòng 3 | không còn dòng chọn; **Tiếp** tắt; nút trái ghi **Chọn tất cả** |
| 6 | quẹt để chọn | bấm **Bỏ hết**, quẹt từ dòng 1 đến dòng 2, bấm **Tiếp** | trả dòng 1 và 2 |
| 7 | quẹt đi rồi quay lại | trong một lần quẹt: dòng 1 → 3 → 1 | cả 3 vẫn bỏ chọn |
| 8 | biên: trạng thái lẫn lộn | bỏ dòng 1, quẹt từ dòng 1 đến dòng 3 | cả 3 được chọn (theo dòng đầu tiên) |
| 9 | nút chọn tất cả | bấm **Bỏ hết** rồi **Chọn tất cả** | **Tiếp** tắt rồi bật lại |
| 10 | đang đọc kích thước | `readSize` chưa trả | có vòng xoay; **Tiếp** tắt |
| 11 | lỗi đọc ảnh | `readSize` ném lỗi | "Không mở được ảnh"; **Tiếp** tắt |
| 12 | quay lại | bấm nút quay lại | không trả dòng nào |

Bổ sung cho chữ bị xoay (đã duyệt):

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 13 | chạm dòng nghiêng | một dòng có `corners` nghiêng; chạm giữa dòng, bấm **Bỏ hết** trước đó | chỉ dòng đó được chọn |
