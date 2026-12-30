# library_test (KL-04)

Hàm được test: `src/lib/features/library/home_page.dart:HomePage.build` và `note_detail_page.dart:NoteDetailPage.build` — đọc danh sách, phân trang và mở chi tiết theo [spec](../../spec/KL-04.md).

File `tests/library/library_test.dart`. Dùng bản giả implements NoteRepository, ghi nhận ID và offset từng lần gọi, điều khiển thời điểm trả kết quả. Đã duyệt triển khai.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | Chờ rồi rỗng | Giữ yêu cầu đầu, sau đó trả 0 dòng | Hiện tải rồi “Chưa có gì. Bấm + để chụp” |
| 2 | Một ghi chú | Có tiêu đề dài, sách, tác giả | Đúng icon, tiêu đề tối đa 3 dòng, thấy tên sách và tác giả |
| 3 | Thiếu dữ liệu tùy chọn | Title null hoặc toàn khoảng trắng, thiếu sách | Dùng nội dung, ẩn phần nguồn trống |
| 4 | Các loại | Lần lượt quote, note, formula, problem | Mỗi loại có icon tương ứng |
| 5 | Mở chi tiết | Chạm ghi chú thứ hai có nội dung dài, nguồn, trang “iv”, ngày cố định | getNote nhận đúng UUID, hiện nội dung đầy đủ, nguồn, trang và ngày lưu |
| 6 | Bài tập | problem có đáp án, sau đó thử với đáp án null | Hiện đáp án khi có, ẩn mục trống |
| 7 | Lỗi đầu trang | Lần đầu lỗi mạng, lần sau trả một dòng | Có “Thử lại”, nhấn một lần tải lại offset 0 thành công |
| 8 | Phân trang | Cung cấp 31 dòng, cuộn tới cuối liên tiếp khi trang hai còn chờ | Một lần tải offset 0 và một lần offset 30, đủ 31 ID theo thứ tự, dừng tải |
| 9 | Đúng 30 dòng | Trang tiếp theo trống | Giữ 30 dòng, dừng gọi thêm, ẩn trạng thái rỗng |
| 10 | Lỗi tải thêm | Offset 30 lỗi rồi trả một dòng | Giữ trang đầu, thử lại đúng offset, thêm đúng một dòng |
| 11 | Mất quyền hoặc bị xóa | getNote trả null | Hiện “Không tìm thấy ghi chú”, ẩn nội dung cũ |
| 12 | Chi tiết mất mạng | getNote lỗi rồi thành công | Thử lại cùng ID, hiển thị chi tiết |
| 13 | Đổi phiên | Thay Home của A bằng phiên B khi trang A đang tải, A trả muộn | Chỉ hiện dữ liệu B, bỏ qua cả lỗi muộn của A |

Kiểm tra thủ công sau khi có Supabase local và phiên thử. Dùng hai tài khoản A/B, tạo ghi chú có và thiếu sách, đọc lại, sửa, liên kết tag, đổi bộ tag rồi xóa bằng repository. Kiểm tra A chỉ thấy dữ liệu của A, truy cập ID của B trả rỗng hoặc lỗi quyền và dữ liệu B nguyên vẹn. Đối chiếu hai trang khi nhiều ghi chú trùng thời điểm tạo. Ghi kết quả riêng với widget test.
