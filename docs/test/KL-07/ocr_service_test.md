# ocr_service_test (KL-07)
Hàm được test: `src/lib/features/ocr/ocr_service.dart:sortLines` — sắp các dòng theo thứ tự đọc.

Unit test bằng `OcrLine` giả; không gọi ML Kit.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | bình thường: trên xuống | 3 dòng khác hàng, đưa vào lộn xộn | đúng thứ tự trên → dưới |
| 2 | cùng hàng | 2 dòng cùng độ cao, dòng phải đưa vào trước | trái trước, phải sau |
| 3 | ảnh nghiêng | cùng hàng, dòng phải cao hơn dòng trái vài pixel | vẫn trái trước |
| 4 | biên: hai hàng sát nhau | hàng dưới chạm mép hàng trên và lệch sang trái | hàng trên vẫn đứng trước |
| 5 | biên: rỗng | danh sách rỗng | danh sách rỗng |
| 6 | không sửa đầu vào | danh sách lộn xộn | danh sách truyền vào giữ nguyên |

Bổ sung (KL-09, chữ bị xoay, đã duyệt):

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 7 | chữ nằm ngang 90° | 3 dòng `angle` 90, dòng đầu nằm bên phải ảnh | thứ tự phải → trái |
| 8 | chữ lộn ngược | 3 dòng `angle` 180, dòng đầu nằm dưới cùng | thứ tự dưới → trên |
| 9 | chữ nghiêng nhiều | 2 dòng cùng hàng, `angle` 20, dòng phải thấp hơn | vẫn trái trước |
| 10 | một dòng lệch góc | 3 dòng `angle` 0 và 90 lẫn nhau (2 dòng 0, 1 dòng 90) | thứ tự theo góc 0 |
