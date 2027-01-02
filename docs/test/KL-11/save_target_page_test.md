# save_target_page_test (KL-11)
Hàm được test: `src/lib/features/editor/save_target_page.dart:SaveTargetPage` — tạo mục mới hoặc thêm vào mục đã lưu.

Widget test với `NoteRepository` giả. Quyền theo người dùng do RLS lo, đã test ở KL-02.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | tạo mới | bấm **Tạo mới** | `addNote` với `type: quote`, `content` là chữ; màn đóng, trả `true` |
| 2 | thêm vào mục cũ | chạm một mục, bấm **Thêm** | `updateNote` đúng mục: nội dung cũ, đường kẻ, chữ mới |
| 3 | huỷ hộp hỏi | chạm một mục, bấm **Huỷ** | không ghi gì, ở lại màn |
| 4 | danh sách cũ | mục đã đổi nội dung sau khi tải danh sách | nối vào nội dung mới nhất |
| 5 | biên: chưa có mục nào | danh sách rỗng | "Chưa có mục nào"; **Tạo mới** vẫn dùng được |
| 6 | lỗi lưu | `addNote` ném lỗi | SnackBar "Không lưu được", ở lại, bấm lại được |
| 7 | mục đã bị xoá | `getNote` trả `null` | SnackBar "Không lưu được", không ghi gì |
| 8 | bấm hai lần | `addNote` chưa trả, bấm **Tạo mới** lần nữa | chỉ một lần ghi; có thanh đang lưu |
