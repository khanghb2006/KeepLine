# Sổ Câu Hay (QuoteSnap) — Draft

## Mô tả

App mobile giúp biến những gì chụp được (trang sách, bảng trên lớp, đề bài, biển hiệu…) thành nội dung dùng lại được. Chụp ảnh ngay trong app hoặc chọn ảnh có sẵn, rồi: lấy chữ, lấy công thức toán/hoá, hoặc nhờ trợ lý AI giải đề. Có thể hỏi tiếp trợ lý về nội dung đó, lưu lại kèm nguồn và tag, sau này tìm lại để viết bài hoặc ôn tập.

**Vấn đề:** Chụp ảnh xong, lúc cần dùng lại phải nhìn ảnh gõ lại từng chữ; công thức càng khó gõ. Ảnh lẫn trong thư viện nên khó tìm. Muốn hỏi AI thì phải chuyển qua app khác, câu trả lời hay lại trôi mất trong lịch sử chat.

**Người dùng:** Nhà văn, người viết lách và làm nội dung; học sinh, sinh viên; người làm nghiên cứu; người hay đọc sách.

## Tính năng

### MVP

1. **Chụp ngay hoặc chọn ảnh:** Chụp bằng camera rồi làm tác vụ luôn trên ảnh đó, không cần lưu vào thư viện trước. Sau khi có ảnh, chọn một trong ba việc:
   - **Lấy chữ** (OCR trên máy, không cần mạng).
   - **Đọc công thức** (AI).
   - **Giải đề** (AI).
2. **Chọn phần cần lấy:** Mặc định lấy toàn bộ trang. Quẹt hoặc chạm vào các dòng trên ảnh để bỏ chọn / chọn lại.
3. **Sửa nội dung:** Chỉnh lại nếu đọc sai, có xem trước công thức.
   - Chữ đã lấy được đưa vào một **ghi chú mới**, hoặc **thêm vào ghi chú cũ** (mở ghi chú rồi chụp/chọn thêm ảnh cũng được).
   - **Không lưu ảnh:** ảnh chỉ dùng tạm để lấy nội dung, app chỉ lưu chữ.
4. **Công thức toán và hoá:** Ảnh chụp bảng, vở, sách được chuyển thành văn bản kèm công thức LaTeX (hiển thị đúng dạng công thức), lưu và copy lại được.
5. **Trợ lý AI (mini agent):** Hỏi đáp về nội dung đã lấy từ ảnh: giải thích, tóm tắt, dịch, gợi ý ý viết…
6. **Giải đề và lưu thành bài:** Chụp đề → trợ lý giải → xem lại, sửa → lưu thành một bài gồm **đề + đáp án**.
7. **Lưu từ cuộc trò chuyện:** Lưu câu trả lời của trợ lý thành ghi chú mới, hoặc làm đáp án của bài.
8. **Lưu kèm nguồn:** Tên sách/tài liệu, tác giả, số trang. Có thể quét mã vạch ISBN để tự điền.
9. **Gắn tag và phân loại:** Theo loại (câu hay, ghi chú, công thức, bài tập), tag hoặc sách.
10. **Tìm kiếm:** Theo từ khoá, kể cả gõ không dấu. Lọc theo loại, tag, sách, tác giả.
11. **Sao chép, chia sẻ, xuất:** Copy 1 chạm; xuất Markdown/CSV.

### Tài khoản và gói dịch vụ

Người dùng đăng nhập bằng Google. Không cần nhập khoá API: máy chủ gọi AI thay người dùng.

| | Miễn phí | Pro: 125.000đ (~5 USD)/tháng |
|---|---|---|
| Lượt hỏi AI mỗi ngày | 5 | 10 (đề xuất) |
| Dung lượng lưu trữ (câu hay, tài liệu học tập; chỉ tính chữ) | 0.5 GB | 5 GB (đề xuất) |
| Lấy chữ từ ảnh (OCR) | Không giới hạn | Không giới hạn |

- Một lượt = một lần đọc công thức, một lần giải đề, hoặc một câu hỏi trợ lý. Reset lúc 0 giờ (giờ Việt Nam). Gọi lỗi không mất lượt.
- Hết dung lượng: vẫn xem, xoá, xuất được; chỉ không thêm mới.
- Hết hạn Pro: về gói miễn phí, không xoá dữ liệu.
- Người dùng xoá được tài khoản và toàn bộ dữ liệu.

### Mở rộng (chưa làm)

- Web, iOS.
- Tạo ảnh trích dẫn để đăng mạng xã hội.
- Gợi ý tag tự động bằng AI.
- Dùng offline.
- Widget "Câu hay mỗi ngày".
- Xuất Notion, xuất PDF có công thức.
- Gộp nhiều trang thành một ghi chú.
- Chat bằng giọng nói; trợ lý tự tìm trong toàn bộ thư viện.

## Công nghệ

| Phần | Công cụ |
|---|---|
| App mobile | Flutter (Android trước) |
| Chụp / chọn ảnh | `image_picker`; ML Kit Document Scanner |
| OCR chữ thường | Google ML Kit Text Recognition (trên máy, miễn phí) |
| Đăng nhập, database, máy chủ | Supabase (Auth, Postgres, Edge Functions) |
| Đọc công thức, giải đề, chat | Gemini (`gemini-3.8-flash`), gọi từ Edge Function |
| Hiển thị Markdown + LaTeX | `gpt_markdown` (hoặc `flutter_math_fork`) |
| Thanh toán | Google Play Billing |
| Quét ISBN | ML Kit Barcode Scanning + Open Library / Google Books API |

## Luồng chính

1. **Lấy chữ:** Chụp → OCR → chọn dòng → sửa → ghi chú mới (nguồn và tag) hoặc thêm vào ghi chú cũ → lưu.
2. **Công thức:** Chụp → AI đọc → xem trước, sửa → nguồn và tag → lưu.
3. **Giải đề:** Chụp → AI chép đề và giải → xem, sửa → lưu thành bài (đề + đáp án).
4. **Hỏi đáp:** Mở một ghi chú → hỏi trợ lý → lưu câu trả lời nếu cần.

## Rủi ro cần lưu ý

- OCR có thể đọc sai dấu tiếng Việt. ML Kit **không đọc được công thức**, phần đó phải dùng AI.
- AI có thể đọc sai công thức hoặc **giải sai**: luôn cho xem và sửa trước khi lưu, ghi rõ "đáp án do AI tạo".
- Lưu, tìm và các tính năng AI cần mạng; ảnh và nội dung được gửi tới Google. Phải báo người dùng.
- Chi phí: 0.5 GB mỗi người vượt gói miễn phí của Supabase nếu nhiều người dùng hết hạn mức; mỗi lượt AI đều tốn tiền, kể cả của người dùng miễn phí.
- Giới hạn lượt và dung lượng phải kiểm ở máy chủ.
- Tách câu khi đoạn văn bị ngắt dòng hoặc ngắt giữa hai trang.
