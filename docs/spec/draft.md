# KeepLine — Draft

## Mô tả

App Android giúp giữ lại câu hay và biến chúng thành bài đăng. Mỗi ngày người dùng đoán một hoặc hai từ còn thiếu trong một câu trích dẫn; xem nguyên văn và nguồn; dịch Việt ↔ Anh; lưu vào thư viện riêng; thiết kế và xuất thành ảnh hoặc video để chia sẻ. Câu của riêng mình thì nhập, dán hoặc chụp từ sách, giữ riêng hoặc đóng góp cho kho chung.

**Vấn đề:** Câu hay đọc được thì trôi mất trong ảnh chụp; muốn dùng lại phải gõ lại, khó nhớ nguồn; làm bài đăng phải mở app khác và căn chữ từ đầu.

**Người dùng:** Người hay đọc sách; người viết và làm nội dung; học sinh, sinh viên; người học ngoại ngữ.

## Tính năng

### MVP

1. **Thử thách mỗi ngày:** đoán 1–2 từ bị che, có gợi ý và điểm; luôn có **Đọc ngay**.
2. **Kho chung:** câu đã được biên tập, có nguồn và quyền sử dụng; tìm và lọc theo chủ đề, tác giả, tác phẩm.
3. **Thư viện riêng:** lưu câu từ kho bằng một chạm, hoặc thêm câu riêng; gắn tag, ghi sách, trang, cảm nghĩ; tìm kể cả gõ không dấu.
4. **Thêm câu riêng:** nhập tay, dán, hoặc chụp / chọn ảnh → lấy chữ (OCR trên máy) → chọn dòng → sửa. **Không lưu ảnh.**
5. **Dịch song ngữ Việt ↔ Anh:** đặt nguyên văn cạnh bản dịch, ghi rõ bản nào do AI.
6. **Tạo bài đăng:** chọn mẫu, tỉ lệ, font, nền; xuất PNG, JPG, MP4, GIF; lưu vào máy hoặc chia sẻ.
7. **Đóng góp và duyệt:** mặc định chỉ mình tôi; câu được người dùng xác nhận gửi mới được xét đưa vào kho.
8. **Sao chép, sửa, xoá, báo sai.**

### Tài khoản và giới hạn

Đăng nhập bằng Google. Không cần nhập khoá API: máy chủ gọi AI thay người dùng. Bản đầu miễn phí.

| | Giới hạn |
|---|---|
| Lượt dịch mới bằng AI mỗi ngày | 5 (reset 0 giờ Việt Nam, gọi lỗi không mất lượt) |
| Dung lượng chữ riêng | 0.5 GB |
| Đọc, chơi, lấy chữ, xuất bài | Không giới hạn |

- Hết dung lượng: vẫn xem, xoá, xuất được; chỉ không thêm mới.
- Người dùng xoá được tài khoản và toàn bộ dữ liệu riêng.

### Để sau

Gói trả phí và Google Play Billing, quét ISBN, cắt/nắn ảnh, xuất Markdown/CSV, chơi trên bản dịch, ngôn ngữ ngoài Việt–Anh, web, iOS, offline, widget, chat với trợ lý.

**Không làm:** đọc công thức, giải đề, LaTeX.

## Công nghệ

| Phần | Công cụ |
|---|---|
| App mobile | Flutter (Android trước) |
| Chụp / chọn ảnh | `image_picker` |
| OCR chữ | Google ML Kit Text Recognition (trên máy, miễn phí) |
| Đăng nhập, database, máy chủ | Supabase (Auth, Postgres, Edge Functions) |
| Dịch | Gemini (`gemini-3.8-flash`), gọi từ Edge Function |
| Dựng ảnh / video | Trên máy; encoder MP4/GIF chọn sau khi thử |

## Luồng chính

1. **Hôm nay:** đoán → xem câu → dịch → lưu → tạo bài đăng.
2. **Câu riêng:** nhập / dán / chụp → sửa → nguồn và tag → lưu → (tuỳ chọn) đóng góp.
3. **Tìm lại:** tìm trong thư viện hoặc kho → mở câu → copy, dịch, thiết kế.

## Rủi ro cần lưu ý

- OCR có thể đọc sai dấu tiếng Việt: luôn cho sửa trước khi lưu.
- Gán sai tác giả lan theo bài đăng: cần nguồn kiểm chứng, báo sai và tạm ẩn.
- Bản dịch AI có thể sai sắc thái: ghi nhãn và đặt cạnh nguyên văn.
- Dựng MP4/GIF có thể chậm hoặc treo trên máy yếu.
- Lưu, tìm và dịch cần mạng; chữ gửi đi dịch được chuyển tới Google, phải báo người dùng.
- Giới hạn lượt và dung lượng phải kiểm ở máy chủ.
