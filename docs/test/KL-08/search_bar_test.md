# search_bar_test (KL-08)

Hàm được test: `src/lib/features/search/search_bar.dart:NoteSearchBar` và `src/lib/features/library/home_page.dart:HomePage` — nhập từ khóa và đổi danh sách theo [spec](../../spec/KL-08.md).

File `tests/search/search_bar_test.dart`. Đã duyệt triển khai. Dùng repository giả có ba ghi chú “Nghị luận xã hội”, “Đường đi”, “Toán”. Điều khiển thời gian bằng pump và trả kết quả chủ động để xác minh UI.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | Mở Home | Chưa nhập gì | Thấy ô tìm và 3 ghi chú, chỉ gọi watchNotes |
| 2 | Biên 250 ms | Gõ “nghi luan”, chờ 249 ms rồi thêm 1 ms | Trước hạn chưa gọi, tới hạn gọi đúng 1 lần, còn “Nghị luận xã hội” |
| 3 | Gõ liên tiếp | “n”, “nghi”, “nghi luan” cách nhau 100 ms | Sau 250 ms từ lần cuối chỉ tìm “nghi luan” |
| 4 | Không có kết quả | “zzz”, chờ rồi trả rỗng | Khi chờ hiện tải, sau đó “Không tìm thấy” |
| 5 | Xóa | Xóa bằng nút hoặc bàn phím sau tìm có và không có kết quả | Quay về 3 dòng ngay khi stream mặc định trả về |
| 6 | Chuỗi trắng | Chỉ khoảng trắng hoặc xóa trước khi hết 250 ms | Giữ thư viện, timer cũ không phát yêu cầu |
| 7 | Cắt khoảng trắng | Nhập “  nghi luan  ” rồi chỉ sửa khoảng trắng ngoài | Tìm “nghi luan” một lần |
| 8 | Phản hồi muộn | Tìm “nghi”, đổi “zzz”, kết quả cũ hoặc lỗi cũ về sau | Chỉ hiện trạng thái của “zzz” |
| 9 | Xóa khi chờ | RPC chưa trả, xóa ô rồi RPC trả về | Vẫn thấy 3 dòng của thư viện |
| 10 | Mất mạng | Tìm “nghi luan” bị lỗi, bấm Thử lại | Gọi lại đúng từ khóa, hiện 1 kết quả |
| 11 | Đổi từ ở trang 2 | Chuẩn bị 31 kết quả, cuộn tải thêm, đổi từ khi trang 2 đang chờ | Gọi lại với offset 0 và từ mới, bỏ trang 2 cũ |
| 12 | Xem chi tiết | Chạm kết quả rồi quay lại | Đúng ID, giữ ô tìm và danh sách đã lọc |
| 13 | Rời màn hình | Gỡ Home trước khi hết timer, tiến thêm 250 ms | Không gọi tìm kiếm, không lỗi sau dispose |
| 14 | Đổi tài khoản | Phiên A tìm kiếm, chuyển sang B trước khi A trả kết quả | B bắt đầu với ô trống và thư viện riêng, kết quả A bị bỏ qua |
