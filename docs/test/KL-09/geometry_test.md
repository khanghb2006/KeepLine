# geometry_test (KL-09)
Hàm được test: `src/lib/features/select/geometry.dart` — `imageRectToScreen`, `lineAt`, `linesAlong`.

Ba khung mẫu xếp dọc, cùng rộng 0–100: dòng 0 (y 10–30), dòng 1 (y 50–70), dòng 2 (y 90–110).

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | ảnh dọc trong khung vuông | ảnh 1000×2000, khung 500×500, box cả ảnh | `(125, 0)–(375, 500)` |
| 2 | một dòng trong ảnh dọc | như trên, box `(100, 200)–(500, 300)` | `(150, 50)–(250, 75)` |
| 3 | ảnh ngang trong khung vuông | ảnh 2000×1000, khung 500×500, box cả ảnh | `(0, 125)–(500, 375)` |
| 4 | chạm trong khung | `lineAt((50, 60))` | 1 |
| 5 | chạm ngoài khung | `lineAt` ở khe giữa hai dòng và bên phải khung | `null` |
| 6 | biên: hai khung chồng nhau | điểm nằm trong cả hai | khung đứng trước |
| 7 | quẹt nhanh | `linesAlong((50, 0), (50, 120))`, chỉ có hai đầu mút | `{0, 1, 2}` theo thứ tự đó |
| 8 | quẹt ngược lên | `linesAlong((50, 120), (50, 0))` | `{2, 1, 0}` theo thứ tự đó |
| 9 | biên: không di chuyển | `from == to` nằm trong dòng 0 | `{0}` |
| 10 | quẹt ngoài mọi khung | đoạn thẳng bên phải các khung | rỗng |

Bổ sung cho chữ bị xoay (đã duyệt):

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 11 | chạm khung nghiêng | tứ giác nghiêng; điểm trong tứ giác | tìm thấy dòng đó |
| 12 | biên: góc thừa của hình bao | tứ giác nghiêng; điểm trong hình chữ nhật bao nhưng ngoài tứ giác | `null` |
