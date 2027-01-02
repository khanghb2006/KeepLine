# edit_content_page_test (KL-11)
Hàm được test: `src/lib/features/editor/edit_content_page.dart:EditContentPage` — sửa chữ trước khi lưu.

Widget test với `onNext` giả.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | bình thường | mở với chữ có sẵn, sửa, bấm **Tiếp** | `onNext` nhận chữ đã sửa, bỏ khoảng trắng đầu cuối |
| 2 | biên: rỗng | xoá hết hoặc chỉ gõ khoảng trắng | **Tiếp** tắt |
| 3 | lưu xong | `onNext` trả `true` | màn sửa đóng |
| 4 | chưa lưu | `onNext` trả `false` | ở lại, chữ còn nguyên |
| 5 | xem ảnh | có `imagePath`, chạm ảnh nhỏ | mở ảnh lớn; đóng lại được, chữ còn nguyên |
| 6 | không có ảnh | `imagePath` null | không có ảnh nhỏ |
