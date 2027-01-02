# search_test (KL-06)

Hàm được test: `public.search_notes(q)` trong [migration gốc](../../../supabase/migrations/20261228000100_search_notes.sql) và [migration hiệu chỉnh](../../../supabase/migrations/20270102000200_search_visible_note_fields.sql). Xem [spec](../../spec/KL-06.md).

File `supabase/tests/search_test.sql`. **Đã duyệt 3a và 3b thay cho case 03.** Các mã còn lại giữ nguyên hành vi. Dùng pgTAP trong giao dịch rollback trên local. Tạo fixture bằng admin, truy vấn với role và JWT của người dùng. So sánh tập ID và thứ tự, tách từng biến thể thành assertion riêng.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | Dấu và hoa thường | Tiêu đề “Nghị luận xã hội”, tìm “nghi luan”, “nghị”, “NGHỊ LUẬN” | Đúng ghi chú, giữ dấu gốc |
| 2 | Đ/đ hai chiều | Content “Đường đi”, tìm “duong di”. Content “duong di”, tìm “ĐƯỜNG ĐI” | Cả hai chiều đều khớp |
| 3a | Chỉ khớp đáp án cũ | A có “biệt thức” chỉ trong `answer`, thử “biet thuc” và “nghị biệt” trên ghi chú có tiêu đề “Nghị luận xã hội” | Cả hai truy vấn trả 0 dòng, kể cả khi một từ khác khớp tiêu đề |
| 3b | Còn đọc được bài cũ | A tìm “nghi luan” theo tiêu đề của chính dòng cũ, sau đó đối chiếu bảng gốc | Đúng ID và nội dung, RPC trả `answer` NULL, giá trị gốc “biệt thức” vẫn nguyên vẹn |
| 4 | Sách và tác giả | Tên sách “Dế Mèn”, tác giả “Tô Hoài”, lần lượt gõ “de men”, “to hoai” | Đúng ghi chú, trả cả tên sách và tác giả |
| 5 | Nhiều trường | “nghi” ở title và “hoai” ở tác giả, thử thêm một từ vắng | Đủ hai từ thì khớp, thêm từ vắng loại dòng |
| 6 | Trống và lặp | Thừa cách, tab, xuống dòng, từ lặp, từ đảo thứ tự | Bỏ khoảng trống, mỗi ghi chú chỉ xuất hiện một lần |
| 7 | Ký tự đặc biệt | Tìm “100%”, “a_b”, dấu gạch chéo ngược, dấu nháy đơn. Có cả “1000” và “axb” | Khớp ký tự thật, loại kết quả sai, không lỗi SQL |
| 8 | Thiếu nguồn | title, answer, book_id NULL, content khớp | Vẫn trả ghi chú với nguồn rỗng |
| 9 | Truy vấn trống | NULL, chuỗi rỗng, toàn khoảng trắng | Mỗi lần trả toàn bộ ghi chú trong phạm vi phiên |
| 10 | Không khớp | Từ khóa vắng ở cả bốn trường | 0 hàng |
| 11 | Thứ tự và biên trang | 31 kết quả có một số created_at trùng nhau, lấy 30 rồi lấy phần sau | Mới trước, cùng thời điểm thì UUID tăng, hai trang đủ 31 ID duy nhất |
| 12 | Cách ly hai chiều | A/B có chung từ khóa, có từ riêng ở ghi chú và sách. Chạy lần lượt bằng A/B | Chỉ nhận ID và nguồn của mình, tìm từ riêng người kia trả 0 hàng |
| 13 | Quyền gọi | anon, authenticated thiếu sub, authenticated có UID | anon bị từ chối 42501, thiếu sub trả 0 hàng, phiên hợp lệ gọi được |
| 14 | Cấu hình RPC | Kiểm tra metadata hàm và quyền thực thi | SECURITY INVOKER, STABLE, search_path cố định, PUBLIC và anon không có quyền gọi |

Kiểm tra tích hợp thủ công qua searchNotes trên local với sách có tác giả, ghi chú thiếu sách và 31 kết quả. Đối chiếu ánh xạ Note, offset, lỗi RPC và thứ tự với watchNotes.
