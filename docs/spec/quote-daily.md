# KeepLine — Đoán câu mỗi ngày, dịch song ngữ và tạo bài đăng

**Đề xuất sản phẩm để nhóm duyệt · Android trước · Cập nhật 02/01/2027**

Mỗi ngày, KeepLine mời người dùng đoán một hoặc hai từ còn thiếu trong một câu trích dẫn. Sau khi chơi hoặc chọn đọc ngay, họ có thể xem nguồn, dịch câu sang tiếng Việt hoặc từ tiếng Việt sang ngôn ngữ khác, lưu lại và làm bài đăng song ngữ. Với câu tự viết, dán hoặc lấy từ ảnh, người dùng vẫn quyết định giữ riêng hay đóng góp cho kho chung.

Tài liệu này đề xuất thay đổi [yêu cầu sản phẩm](draft.md) và [kế hoạch 16 ngày](../plan/PLAN.md). Các bảng, màn hình, lịch chạy và chỉ tiêu dưới đây là phương án để thảo luận. Mốc đối chiếu là mã đã ghép vào nhánh `main` đến KL-07.

## Mục lục

1. [Người dùng và lợi ích](#1-người-dùng-sẽ-dùng-app-để-làm-gì)
2. [Thay đổi so với bản cũ](#2-những-gì-thay-đổi-so-với-dự-án-hiện-tại)
3. [Luồng sử dụng](#3-trải-nghiệm-từ-lúc-mở-app-đến-khi-chia-sẻ)
4. [Kiến trúc và cơ sở dữ liệu](#4-kiến-trúc-đề-xuất)
5. [Nhập kho và duyệt định kỳ](#5-xây-kho-lớn-và-duyệt-định-kỳ)
6. [Minigame điền từ mỗi ngày](#6-đoán-câu-mỗi-ngày)
   - [Cách chơi và ví dụ](#61-một-lượt-chơi) · [Chọn từ và chấm điểm](#62-chọn-từ-và-chấm-điểm)
   - [Dịch hai chiều bằng AI](#64-dịch-hai-chiều-bằng-ai) · [Chơi song ngữ](#65-chơi-song-ngữ)
7. [Thiết kế và xuất tệp](#7-thiết-kế-và-xuất-nội-dung-đăng-mạng-xã-hội)
8. [Sửa repo và chuyển dữ liệu](#8-các-phần-cần-sửa-trong-repo)
9. [Lộ trình và phân công](#9-thứ-tự-triển-khai-và-phạm-vi-phát-hành)
10. [Đo tác dụng](#10-tác-dụng-dự-kiến-và-cách-đánh-giá)
11. [Quyết định cần chốt](#11-những-quyết-định-cần-chốt-trước-khi-chia-ticket)

## 1. Người dùng sẽ dùng app để làm gì?

| Người dùng | Tình huống | Giá trị dự kiến |
|---|---|---|
| Người hay đọc sách | Chụp một trang, chọn đúng câu muốn giữ và ghi số trang | Tìm lại được nguyên văn và nguồn sau nhiều tháng, kể cả khi chỉ nhớ vài từ |
| Người viết, học sinh, sinh viên | Tìm “nghi luc” trong thư viện, lọc theo sách hoặc tag, mở lại ngữ cảnh | Có bộ sưu tập dẫn chứng riêng, dễ kiểm tra tác giả trước khi trích |
| Người làm nội dung | Chọn một câu, thử vài bố cục, xuất ảnh vuông và video dọc | Dùng cùng một nội dung cho nhiều dạng bài đăng mà không gõ lại hoặc căn chữ từ đầu |
| Người muốn đọc đều đặn | Đoán từ còn thiếu trên thẻ Hôm nay, xem đáp án rồi lưu câu mình thích | Có một hoạt động ngắn để nhớ lại câu chữ và khám phá nội dung mới |
| Người học ngoại ngữ | Thử điền từ trong câu tiếng Anh, sau đó đối chiếu tiếng Việt. Với câu tiếng Việt, xem cách diễn đạt bằng tiếng Anh | Học từ trong ngữ cảnh và nhận ra khi một câu có nhiều cách dịch hợp lý |
| Người phụ trách kho | Xem những câu được tự nguyện gửi, đối chiếu nguồn và gộp bản trùng | Xây dựng kho có thể tra cứu, sửa sai và giải trình nguồn gốc |

**Ví dụ xuyên suốt.** Mai chọn một câu từ mục *Hôm nay*, lưu vào tag cá nhân “Mở bài”, rồi xuất PNG. Cương lưu cùng câu nhưng ghi “trang 52, bản in 2024”. Kho chung có một câu, thư viện có hai lượt lưu độc lập. Mai không thấy trang sách của Cương. Nếu Cương đổi một từ theo cách viết của mình, bản sửa trở thành câu riêng. Bản Mai đã lưu và nội dung dùng cho gợi ý vẫn giữ nguyên.

### Năm quyết định định hình sản phẩm

1. **Lưu nhanh bằng ID.** Với câu có sẵn, mỗi tài khoản chỉ lưu liên kết và thông tin cá nhân. Một câu chưa có trong kho vẫn dùng được ngay trong thư viện riêng.
2. **Duyệt định kỳ theo sự đồng ý.** Mặc định “Chỉ mình tôi”. Chỉ câu được người dùng chọn “Đóng góp cho kho chung” mới vào hàng chờ. Quyết định duyệt ảnh hưởng đến việc xuất hiện trong kho, không quyết định người dùng có được giữ câu đó hay không.
3. **Chơi ngay trên trang chủ.** Thẻ Hôm nay che một hoặc hai từ. Người dùng có thể đoán hoặc đọc ngay, luôn có thể mở thư viện mà không phải chơi.
4. **Giữ bản gốc và bản dịch cạnh nhau.** AI hỗ trợ dịch theo yêu cầu. Người dùng biết đâu là nguyên văn, đâu là bản dịch và bản nào đã được biên tập.
5. **Xuất ngay trên điện thoại.** Người dùng chọn kiểu chữ, nền, bố cục và định dạng. Tệp được lưu vào nơi họ chọn hoặc chuyển sang ứng dụng khác qua bảng chia sẻ của Android. Việc đăng bài do người dùng xác nhận ở ứng dụng đích.

## 2. Những gì thay đổi so với dự án hiện tại

| Hạng mục | Hiện tại | Đề xuất |
|---|---|---|
| Trang chủ | Mở thẳng thư viện và nút thêm ảnh | Đặt thẻ **Đoán câu hôm nay** trên Home, có nút **Chơi**, **Đọc ngay** và lối vào thư viện. Khi mở app, thẻ nằm trong trang, không bật hộp thoại che nội dung |
| Nguồn nội dung | Phụ thuộc người dùng tự chụp hoặc nhập | Có kho chung được biên tập từ trước, bổ sung bằng đóng góp tự nguyện |
| Dữ liệu | `notes.content` bắt buộc có chữ. Sách, tag và ghi chú đều theo chủ tài khoản | Thêm kho chung, cho ghi chú loại `quote` tham chiếu kho qua UUID. Giữ thông tin riêng trên ghi chú |
| OCR | Đã chụp/chọn ảnh và xem tạm các dòng nhận dạng | Chọn dòng, sửa lỗi, xác nhận câu và nguồn, đối chiếu kho trước khi lưu. Thêm nhập tay và dán từ clipboard |
| Tìm kiếm | KL-06 và KL-08 đã có nhánh riêng. Cần ghép với Home mới | Hai phạm vi **Kho chung** và **Đã lưu**. Tìm không dấu cả văn bản tham chiếu và văn bản riêng |
| Chia sẻ | Kế hoạch cũ ưu tiên copy chữ, Markdown và CSV | Đưa JPG/PNG, MP4, GIF và màn thiết kế vào luồng chính. Giữ copy chữ và nguồn |
| AI và học tập | Dự kiến đọc công thức, giải đề và chat | Ưu tiên dịch hai chiều Việt ↔ Anh, xem song ngữ và luyện điền từ. Hoãn công thức, giải đề và chat |
| Giới hạn dịch vụ | Gói dịch vụ dựa vào lượt AI và dung lượng chữ | Áp dụng hạn mức máy chủ cho yêu cầu dịch mới. Đọc lại bản dịch đã lưu, chơi và chấm đáp án không tốn lượt AI |

**Phần tái sử dụng được:** đăng nhập Google, phiên Supabase, phân quyền theo người dùng, phân trang và chi tiết ghi chú, chọn ảnh, OCR trên thiết bị, bộ test phân quyền và CI. Điểm nối cần sửa đầu tiên là [NoteRepository](../../src/lib/db/notes_repo.dart), [mô hình Note](../../src/lib/db/note.dart) và [HomePage](../../src/lib/features/library/home_page.dart).

## 3. Trải nghiệm từ lúc mở app đến khi chia sẻ

### 3.1. Điều hướng

- **Hôm nay** hiển thị thẻ đoán câu, chủ đề và ngày. Sau khi trả lời hoặc bấm **Đọc ngay**, hiện nguyên văn, tác giả và nguồn, kèm **Dịch**, **Lưu**, **Tạo bài đăng** và **Báo sai**.
- **Khám phá** tìm trong kho đã duyệt. Lọc theo chủ đề, ngôn ngữ, tác giả, tác phẩm. Hiển thị dấu đã lưu để tránh thêm lại.
- **Thư viện** gồm tất cả câu đã lưu, yêu thích, tag riêng và trạng thái đóng góp. Mỗi câu mở được trang chi tiết. Nút **+** cho nhập, dán, chụp hoặc chọn ảnh.
- **Chi tiết** có mục **Dịch** và nút đổi giữa nguyên văn, bản dịch, song ngữ. Câu riêng có bước xác nhận trước khi gửi chữ đến dịch vụ AI.
- **Thiết kế** mở từ một câu bất kỳ được phép xuất. Người dùng xem trước, thay mẫu, chọn tỉ lệ và định dạng. Có thể quay lại thay bố cục sau khi xuất.
- **Tài khoản** quản lý chủ đề, giờ nhắc, danh sách đã ẩn, đóng góp, dung lượng và yêu cầu xóa tài khoản. Màn duyệt dành cho biên tập viên có quyền riêng.

### 3.2. Lưu một câu

| Tình huống | App xử lý | Người dùng nhìn thấy |
|---|---|---|
| Bấm lưu từ kho | Xác minh câu còn được phát hành, tạo liên kết theo ID | “Đã lưu”, có thể thêm tag riêng |
| Dán hoặc OCR trùng chính xác | Cho đối chiếu bản chung và nguồn. Chỉ liên kết khi nội dung, ngôn ngữ và nguồn tương thích | “Đã có trong kho” kèm bản xem trước. Có thể giữ nguyên bản riêng |
| Cùng chữ nhưng khác tác giả, bản dịch hoặc chưa rõ nguồn | Đưa ra ứng viên gần giống, giữ nguyên văn bản người dùng nhập | Hai phiên bản cạnh nhau, có lựa chọn lưu riêng |
| Câu hoàn toàn mới | Lưu riêng ngay, sau đó cho chọn gửi duyệt | “Đã lưu riêng” và nút “Đóng góp cho kho chung” |
| Đã lưu ID này trước đó | Trả lại đúng lượt lưu hiện có, giữ tag và ghi chú cũ | “Đã có trong thư viện” và nút mở chi tiết |
| Mất mạng khi đang nhập | Giữ nội dung đang sửa trên màn hình, cho thử lại. Chưa gắn nhãn đã lưu khi máy chủ chưa xác nhận | Người dùng có thể sao chép văn bản hoặc bấm thử lại |

Ở luồng chụp, giữ quyết định hiện tại là chỉ dùng ảnh OCR tạm thời. Ở luồng soạn bài đăng, ảnh nền cá nhân đi từ thư viện máy tới trình dựng tệp. Hai loại ảnh này có mục đích riêng và đều không tự động tải lên server.

### 3.3. Ví dụ một câu mới được duyệt

1. Mai gõ câu minh họa “Tôi giữ một dòng chữ để nhớ cả một mùa hè.” rồi lưu. Thư viện tạo mục `N7` với nội dung riêng. Mai đã có thể tra lại, thêm tag và thiết kế ảnh.
2. Mai chọn **Đóng góp**. App cho xem chính xác phần sẽ gửi gồm câu chữ, ngôn ngữ, tác giả hiển thị và nguồn công khai. Mai xác nhận.
3. Trong đợt duyệt, biên tập viên kiểm tra nguồn. Nếu hợp lệ và chưa trùng, hệ thống tạo câu `Q42`. Nếu đã có câu tương đương, biên tập viên liên kết với ID có sẵn.
4. Khi nguyên văn vẫn khớp và đề nghị còn hiệu lực, hệ thống cập nhật **chính mục `N7`** thành tham chiếu `Q42`. Tag, đánh dấu yêu thích, ngày lưu và chú thích của Mai giữ nguyên.
5. Nếu biên tập viên sửa câu, Mai đã sửa bản riêng, hoặc Mai đã lưu `Q42` từ trước, app cho Mai chọn giữ cả hai hoặc hợp nhất. Nếu đề nghị bị từ chối, Mai vẫn dùng được `N7` như trước.

## 4. Kiến trúc đề xuất

```text
Flutter Android
├── Hôm nay ─────────────────> Nhận đề khuyết → gửi đáp án → xem câu đầy đủ
├── Khám phá ────────────────> Kho câu đã duyệt và bản dịch đã phát hành
├── Dịch ────────────────────> Edge Function translate → bản có sẵn hoặc Gemini
├── Thư viện / Nhập / OCR ───> API lưu và tìm ghi chú của chủ tài khoản
├── Đóng góp ────────────────> Bản gửi duyệt đã được xác nhận
└── Thiết kế ────────────────> Dựng ảnh hoặc khung hình trên máy → Lưu / Chia sẻ

Supabase
├── Auth ────────────────────> Phiên người dùng và vai trò biên tập
├── Postgres + RLS ──────────> Kho chung, ghi chú riêng, lịch, hàng chờ, lịch sử duyệt
├── Tác vụ định kỳ ──────────> Chuẩn bị lịch ngày mới, nhóm câu trùng, nhắc duyệt
└── API quản trị ────────────> Quyết định duyệt, gộp, tạm ẩn, ghi nhận lý do
```

Giữ Flutter và Supabase. Dùng hàm SQL cho các thao tác cần ghi nhiều bảng trong một giao dịch. Máy chủ chuẩn bị đề và chấm dựa trên câu đã duyệt. Chỉ gọi Gemini khi cần tạo bản dịch mới. Đọc câu, chơi và xuất bài từ nội dung đã có vẫn hoạt động khi dịch vụ dịch tạm lỗi.

### 4.1. Mô hình dữ liệu

**Đề xuất dùng chính `notes` làm danh sách lưu của từng tài khoản.** Một dòng `notes` có ID riêng để quản lý lượt lưu. Cột mới `quote_id` trỏ đến câu chuẩn dùng chung. Cách này giữ được `note_tags`, sách riêng, trang, màn chi tiết và các liên kết hiện có. Nếu sau này tách ứng dụng hoàn toàn khỏi ghi chú, có thể cân nhắc bảng `user_quotes` riêng.

| Bảng đề xuất | Dữ liệu chính | Nhiệm vụ |
|---|---|---|
| `quotes` | `id`, `text`, `language`, `author_display`, `source_display`, `status`, `published_at`, `revision` | Một phiên bản trích dẫn chuẩn đã biên tập. Giữ nguyên văn bản, dấu và cách ghi nguồn |
| `topics`, `quote_topics` | ID chủ đề, nhãn hiển thị, liên kết nhiều–nhiều | Phân loại công khai để khám phá và chọn câu hằng ngày. Tag riêng của người dùng nằm ở `tags` |
| `notes` hiện có | Thêm `quote_id?`, `personal_comment?`, `is_favorite`, cho phép `content` rỗng theo quy tắc bên dưới | Lượt lưu của từng người hoặc câu riêng chưa có trong kho |
| `quote_submissions` | `id`, `user_id`, `note_id`, bản nội dung đã đồng ý gửi, thông tin nguồn công khai, phiên bản, trạng thái, lý do, `resolved_quote_id?` | Giữ đúng bản đã gửi để duyệt. Chỉ tạo khi chủ sở hữu đồng ý |
| `quote_reviews` | ID đề nghị, người duyệt, quyết định, thời điểm, lý do và ID đích | Truy vết quyết định, xử lý khiếu nại và lỗi gộp |
| `quote_rights` | ID câu, nguồn kiểm chứng, phạm vi cho phép hiển thị, gợi ý và xuất, yêu cầu ghi công, thời hạn | Tách hồ sơ kiểm chứng nội bộ khỏi các trường người dùng được đọc |
| `quote_translations` | `id`, `quote_id`, `source_revision`, `target_language`, `text`, trạng thái, nguồn bản dịch, phiên bản | Bản dịch của kho chung, có thể dùng lại sau khi duyệt. Một bản mặc định đang phát hành cho mỗi câu, phiên bản gốc và ngôn ngữ đích |
| `private_translations` | `user_id`, `note_id`, phiên bản nội dung, ngôn ngữ đích, bản dịch, nhãn AI hoặc tự sửa | Chỉ lưu khi chủ tài khoản bấm giữ bản dịch. Dùng khóa ghép với `notes(id, user_id)` và xóa theo ghi chú |
| `daily_pool` | Ngày, ngôn ngữ, chủ đề, thứ tự, `quote_id` | Danh sách ứng viên đã chọn trước cho từng ngày, dùng chung cho nhiều người |
| `user_daily_quotes` | `id`, `user_id`, `local_date`, `quote_id`, phiên bản, `translation_id?`, vị trí khuyết, lựa chọn, số lần thử, gợi ý, trạng thái, điểm | Cố định đề và tiến độ giữa các thiết bị. Máy chủ giữ dữ liệu chấm và chỉ trả phần cần hiển thị theo trạng thái |
| `user_topics`, `hidden_quotes` | ID tài khoản và ID chủ đề hoặc câu bị ẩn | Điều khiển sở thích và loại trừ. Tách khỏi dữ liệu công khai |

MVP có thể đóng gói mẫu, font và nền đi kèm app. Chỉ thêm bảng `design_templates` khi cần phát hành mẫu từ máy chủ. Nếu lưu bản thiết kế, dùng `design_drafts` gắn với `(note_id, user_id)`, gồm mã mẫu, phiên bản mẫu, màu, vị trí và cấu hình chuyển động. Ảnh nền cá nhân chỉ tham chiếu được trên thiết bị đã chọn ảnh.

**Ví dụ dữ liệu sau khi hai người lưu cùng một câu.** Các mã dưới đây được rút ngắn để minh họa. Trong database dùng UUID.

| Nơi lưu | ID | Chủ sở hữu | ID câu chung | Văn bản lưu trực tiếp | Dữ liệu đi kèm |
|---|---|---|---|---|---|
| `quotes` | Q42 | Kho chung | — | Tôi giữ một dòng chữ để nhớ cả một mùa hè. | Tiếng Việt, nguồn đã xác minh |
| `notes` | N7 | Mai | Q42 | NULL | Tag “Mở bài” qua `note_tags` |
| `notes` | N8 | Cương | Q42 | NULL | Trang 52, bản in 2024 trong sách riêng |
| `notes` | N9 | Cương | NULL | Một câu khác tôi vừa viết. | Chỉ mình tôi, chưa gửi duyệt |

Khi Mai mở N7, máy chủ trả câu chữ của Q42 cùng tag của N7. Nếu Mai gỡ N7, Cương vẫn đọc được N8 và N9. Khi chọn câu ngày mai, hệ thống chỉ xét Q42 nếu quyền và lịch sử hiển thị cho phép. N9 nằm ngoài tập ứng viên.

### 4.2. Quy tắc lưu và đọc dữ liệu

| Trạng thái | `notes.quote_id` | `notes.content` | Nội dung hiển thị |
|---|---|---|---|
| Đã lưu từ kho | Có | NULL | Lấy từ `quotes.text` theo quyền đọc |
| Câu riêng, đang chờ hoặc bị từ chối | NULL | Có chữ | Văn bản riêng của chủ tài khoản |
| Ghi chú, công thức, bài tập cũ | NULL | Có chữ | Giữ cách đọc cũ |

- Với `type = 'quote'`, đúng một trong hai trường `quote_id` và `content` có giá trị. Với loại khác, bắt buộc có nội dung riêng. Thay đồng thời `NOT NULL` và điều kiện kiểm tra hiện tại bằng ràng buộc tương ứng trong migration mới.
- Đặt khóa ngoại tới `quotes.id`, chặn xóa cứng câu còn người tham chiếu. Một người chỉ có một lượt lưu cho cùng `quote_id` bằng chỉ mục duy nhất có điều kiện. Loại bỏ liên kết chỉ tác động đến thư viện của người thao tác.
- Lưu tiêu đề riêng, cảm nghĩ, số trang, sách và tag theo chủ sở hữu. Không dùng `books.id` của cá nhân làm nguồn công khai. Chỉ đưa thông tin nguồn đã xác nhận lên kho chung.
- Khi sửa phần chữ của câu chung, cho chọn **Tạo bản riêng** hoặc **Báo sai**. Tạo bản riêng giữ dữ liệu cá nhân và tách khỏi câu chuẩn. Chỉnh ngắt dòng để làm ảnh chỉ thay đổi bố cục.
- Khi đọc, API trả `note_id`, `quote_id`, `display_content`, nguồn, loại bản lưu và trạng thái khả dụng. Dùng cùng cách ghép cho danh sách, chi tiết, tìm kiếm và xuất. Màn danh sách lấy một trang trong một yêu cầu, tránh gọi lại từng câu.
- Khi một câu bị gỡ, giữ mục thư viện cùng tag, hiển thị “Câu này đang tạm ẩn” và chặn xuất từ kho. Không âm thầm xóa liên kết hoặc phục hồi chữ đã bị gỡ từ cache. Tệp người dùng đã lưu ra thiết bị nằm ngoài khả năng thu hồi của app.

**Lợi ích về dung lượng.** Ví dụ 10.000 tài khoản lưu cùng một câu có 300 byte văn bản. Sao chép nội dung cần khoảng 3.000.000 byte cho phần chữ. Dùng một bản chung và 10.000 UUID 16 byte cần khoảng 160.300 byte cho hai thành phần này. Đây chỉ là phép so sánh phần chữ với khóa tham chiếu. Dung lượng thực tế còn có dòng dữ liệu, chỉ mục, tag, lịch sử và bản gửi duyệt. Lợi ích lớn nhất xuất hiện khi nhiều người lưu cùng câu.

## 5. Xây kho lớn và duyệt định kỳ

### 5.1. Tạo kho ban đầu

Kho cần có nội dung ngay khi người đầu tiên mở app. Đề xuất thử với **300 câu tiếng Việt được kiểm chứng, chia theo 6–10 chủ đề**. Đây là quy mô khởi đầu để đánh giá trải nghiệm. Thiết kế nhập liệu và truy vấn cần được đo thêm trên tập dữ liệu lớn.

1. Chọn nguồn có căn cứ sử dụng rõ ràng. Lưu nguyên văn, ngôn ngữ, tác giả, tên tác phẩm, bản dịch nếu có, vị trí tra cứu, nguồn kiểm chứng và phạm vi sử dụng.
2. Nhập theo lô vào vùng chờ. Mỗi lô có mã, nguồn và báo cáo số dòng hợp lệ, trùng, thiếu nguồn, bị chặn. Chạy lại cùng lô phải nhận ra các dòng đã xử lý.
3. Biên tập viên kiểm tra trước khi phát hành. Có thể cho phép đọc trong kho nhưng tắt xuất, hoặc tạm ngừng đưa một câu vào gợi ý.
4. Theo dõi số câu đủ điều kiện theo từng chủ đề, tỉ lệ lặp và số báo sai để ưu tiên bổ sung nội dung còn thiếu.

### 5.2. Nhận diện trùng và tìm kiếm

- Lưu nguyên văn để hiển thị. Tạo bản chuẩn hóa phục vụ đối chiếu bằng cách chuẩn hóa Unicode, khoảng trắng và xuống dòng. Giữ dấu tiếng Việt, dấu câu có nghĩa và thông tin bản dịch.
- Dùng chỉ mục cho khóa đối chiếu dựa trên văn bản chuẩn hóa, ngôn ngữ và nguồn đã xác minh. Khi có ứng viên thì đối chiếu lại nguyên văn và nguồn trước lúc liên kết. Hai người gửi cùng một bản đồng thời phải nhận cùng ID sau duyệt.
- Dùng bản bỏ dấu để gợi ý gần đúng khi người dùng gõ hoặc OCR sai. Ví dụ “ma”, “má” và “mà” có thể cùng hiện khi tìm nhưng phải được phân biệt khi lưu. Cùng nội dung nhưng xung đột tác giả phải đưa cho người duyệt.
- Tìm trong kho chung chỉ xét câu đã phát hành. Tìm trong thư viện kết hợp chữ riêng, chữ tham chiếu, sách, tác giả và tag theo đúng phiên. Từ khóa trống trở về danh sách hiện tại.
- Giữ phân trang 30 mục, thứ tự ổn định. Lập chỉ mục theo chủ sở hữu và `quote_id`, theo ngày và chủ đề cho gợi ý. Đo tìm kiếm bỏ dấu trên 10.000, 100.000 rồi 1 triệu câu giả, xem kế hoạch truy vấn trước khi chọn chỉ mục văn bản. Tránh sắp ngẫu nhiên toàn bộ kho mỗi lần mở app.

### 5.3. Quy trình kiểm duyệt

| Trạng thái | Ai tác động | Kết quả với người gửi |
|---|---|---|
| Riêng tư | Chủ sở hữu | Lưu được ngay. Chưa có bản gửi cho biên tập viên |
| Chờ duyệt | Người dùng bấm gửi và xác nhận bản xem trước | Vẫn dùng được trong thư viện. Có thể rút đề nghị |
| Cần bổ sung | Biên tập viên nêu lý do | Bổ sung nguồn hoặc sửa nội dung rồi xác nhận gửi lại phiên bản mới |
| Duyệt mới | Biên tập viên xác minh và phát hành | Nhận ID mới, tự liên kết khi đúng phiên bản và nguyên văn |
| Trùng câu đã duyệt | Biên tập viên chọn bản đích | Liên kết ID có sẵn, xử lý trường hợp đã lưu trước đó |
| Từ chối / đã rút | Biên tập viên hoặc người gửi | Bản lưu vẫn riêng tư, hiện lý do hoặc xác nhận rút |

**Lịch đề xuất:** mỗi đêm lúc 02:00 giờ Việt Nam, tác vụ máy chủ gom các đề nghị đang chờ, đánh dấu khả năng trùng và sắp theo tuổi yêu cầu. Biên tập viên duyệt hai buổi mỗi tuần, ưu tiên khiếu nại và các câu đang được đề xuất mỗi ngày. Tác vụ chạy lại sau lỗi phải bỏ qua quyết định đã có. Nếu số đơn mới vượt khả năng duyệt, giới hạn số lượt gửi và hiển thị thời gian chờ ước tính dựa trên hàng đợi thực tế.

**Màn duyệt** hiển thị bản đã gửi, nguồn, các câu gần giống, lý do cảnh báo và lịch sử quyết định. Người duyệt kiểm tra câu chữ, tác giả, tác phẩm, bản dịch, quyền dùng và chủ đề. Cho phép duyệt mới, gộp vào câu có sẵn, yêu cầu bổ sung hoặc từ chối. Nếu chưa đủ căn cứ cho phép phổ biến, giữ ở trạng thái cần bổ sung. Báo sai tác giả và yêu cầu gỡ có hàng chờ riêng.

**Tính nhất quán:** khi duyệt, khóa đề nghị, kiểm tra trạng thái và phiên bản, tìm lại bản trùng, tạo hoặc lấy ID đích, ghi quyết định và cập nhật liên kết trong một giao dịch. So lại phiên bản nội dung của chủ tài khoản trước khi thay bản riêng. Nếu người dùng đã rút hoặc xóa mục trước khi duyệt, dừng phát hành từ đề nghị đó. Nếu người dùng sửa chữ, giữ bản sửa và hỏi lại trước khi liên kết. Khi gộp hai ID chung, chuyển các tham chiếu, hợp nhất tag và xử lý xung đột ghi chú riêng trước khi ẩn ID cũ.

### 5.4. Quyền riêng tư và quản trị

| Dữ liệu | Quyền đề xuất |
|---|---|
| Câu đã phát hành, nguồn công khai, chủ đề | Người đăng nhập đọc bản được phép. Máy chủ kiểm tra vai trò khi nhập, sửa, duyệt hoặc gỡ |
| Ghi chú, sách, tag, bình luận riêng, bản thiết kế, lịch sử xem | Chỉ chủ sở hữu theo RLS. Kiểm tra đồng sở hữu bằng khóa ngoại ghép cho liên kết riêng của từng người |
| Đề nghị đóng góp | Chủ tài khoản xem và rút đơn của mình. Biên tập viên chỉ được xem phần đã gửi cùng các trường cần cho quyết định |
| Bản dịch và lượt chơi | Bản dịch riêng chỉ thuộc tài khoản tạo. Kho chỉ công bố bản đã duyệt. Người chơi đọc tiến độ của mình qua API, máy chủ giữ đáp án và quyền cập nhật điểm |
| Quyết định, quyền sử dụng, lịch chạy | Máy chủ ghi. Chỉ cấp quyền đọc theo nhiệm vụ. Người dùng nhận kết quả và lý do phù hợp |

Màn xác nhận gửi cần ghi rõ **“Bạn đang gửi câu trích dẫn và thông tin nguồn để nhóm xem xét đưa vào kho chung.”** Mặc định ẩn danh. Không kèm ảnh OCR, ảnh nền, tag, ghi chú cá nhân, email hoặc lịch sử chat. Bấm **Xuất tệp** hay **Chia sẻ** cũng không tạo đề nghị.

Dữ liệu công khai phải có nguồn gốc độc lập với vòng đời tài khoản. Khi xóa tài khoản, xóa liên kết, câu riêng, bản dịch riêng, lịch sử chơi, bản nháp và đơn còn chờ của người đó. Trước khi nhận đóng góp, chốt rõ chính sách rút nội dung đã phát hành, thời hạn lưu bản duyệt và cách xử lý yêu cầu gỡ. Câu bị khiếu nại có thể tạm ẩn khỏi kho, lịch gợi ý và công cụ xuất trong lúc kiểm tra. Khi xóa khỏi thư viện, giao diện phải nói rõ hiệu lực của thao tác đối với bản chung.

## 6. Đoán câu mỗi ngày

Thẻ đầu trang **Hôm nay** mời người dùng thử nhớ hoặc suy luận từ ngữ cảnh. Chỉ cần một chạm để chơi và cũng chỉ một chạm để xem trọn câu. Sau khi đã xem đáp án, thẻ trở thành câu đọc trong ngày, kèm tùy chọn dịch và thiết kế.

### 6.1. Một lượt chơi

Ví dụ do nhóm tự đặt để minh họa, không gán cho tác giả thật.

```text
HÔM NAY                               Tiếng Việt · 2 ô

“Đôi khi, chỉ một trang [ 1 ] cũng đủ
 gợi lại cả một mùa [ 2 ].”

       [ hè ]   [ trời ]   [ sách ]   [ mưa ]

     [ Gợi ý ]      [ Kiểm tra ]      [ Đọc ngay ]
```

1. Mai chạm **sách** để điền ô 1, rồi chạm **mưa** cho ô 2. Có thể chạm lại từng ô để đổi. Nút **Kiểm tra** sáng khi đã điền đủ.
2. App phản hồi “Đúng 1/2. Bạn đã tìm ra từ *sách*.” Ô 1 được giữ. Mai có thể thử lại ô 2, xin gợi ý hoặc xem đáp án. Nhập sai không làm mất câu hôm nay.
3. Mai chọn **Gợi ý**. App cho biết “Ô 2 bắt đầu bằng h”. Mai chọn **hè** và xem nguyên văn “Đôi khi, chỉ một trang sách cũng đủ gợi lại cả một mùa hè.”
4. Bên dưới câu hoàn chỉnh, Mai bấm **Dịch sang tiếng Anh**. Hai bản hiện cạnh nhau. Mai có thể lưu câu một lần, chọn hiển thị song ngữ rồi xuất ảnh dọc.
5. Nếu Mai chỉ muốn đọc, nút **Đọc ngay** mở thẳng câu đầy đủ, tác giả và nguồn. Trong cài đặt, Mai có thể chọn **Luôn hiện nguyên câu** hoặc **Ẩn thẻ Hôm nay**.

**Cách đặt câu hỏi:** “Theo bản trích này, từ nào còn thiếu?” Một từ khác có thể tạo thành câu đúng ngữ pháp hoặc có ý nghĩa. Khi từ người chơi chọn khác bản đã lưu, phản hồi “Bản trích dùng từ *hè*” để phân biệt nhớ nguyên văn với hiểu nghĩa. Nếu nhiều đáp án đều hợp lý, cho báo “Câu đố mơ hồ” để nhóm đổi vị trí khuyết.

### 6.2. Chọn từ và chấm điểm

| Quy tắc | Đề xuất cho bản đầu |
|---|---|
| Số ô | 1 ô cho câu từ 5 đến 11 đơn vị cách nhau bằng khoảng trắng, 2 ô từ 12 trở lên khi tìm được hai vị trí phù hợp. Câu quá ngắn chuyển sang chế độ đọc hoặc đổi ứng viên |
| Từ nên che | Ưu tiên từ mang ý nghĩa, có ngữ cảnh để suy luận. Tránh che hai ô liền nhau, tên tác giả, số liệu, dấu câu hoặc từ lặp còn nhìn thấy ở chỗ khác |
| Tiếng Việt | Có thể che cả cụm như “bình yên” trong một ô nếu biên tập viên đánh dấu. Giữ dấu, ngắt dòng và dấu câu xung quanh. Không cắt giữa chữ cái và dấu tổ hợp |
| Đáp án | Bản đầu chọn từ có sẵn. Với 1 ô cho 3 lựa chọn, với 2 ô cho 4 lựa chọn gồm 2 từ đúng và 2 từ gây nhiễu. Trộn một lần, giữ thứ tự khi mở lại |
| Mức khó | Mặc định cho chọn từ. Giai đoạn sau có thể cho tự gõ, bỏ khoảng trắng thừa và so không phân biệt hoa thường. Tìm kiếm bỏ dấu dùng quy tắc riêng, vì “ma” và “má” có thể khác nghĩa |
| Lượt và gợi ý | Tối đa 3 lần kiểm tra cho cả câu. Gợi ý mở chữ cái đầu của một ô chưa đúng, mỗi lượt chơi dùng tối đa một lần. Sau lần sai cuối, hiện câu đầy đủ và đánh dấu các từ đã che |
| Điểm | Đúng lần đầu 10 điểm, lần hai 7, lần ba 5. Dùng gợi ý trừ 2 điểm một lần khi giải được. Đọc ngay hoặc hết lượt được 0 điểm. Ví dụ của Mai được 7 − 2 = 5 điểm |
| Sau khi kết thúc | Hiển thị kết quả, câu đầy đủ, tác giả, nguồn, **Xem song ngữ**, **Lưu** và **Tạo bài đăng**. Mở lại cùng ngày hiện kết quả cũ. Có thể luyện lại cho vui, chỉ lượt chính ghi điểm |

Với kho ban đầu, nhóm biên tập chọn trước vị trí khuyết và phương án nhiễu cho một số câu. Khi kho lớn hơn, máy chủ có thể đề xuất vị trí theo quy tắc rồi để biên tập viên xem thử. Nếu một câu thiếu phương án hợp lý, dùng câu khác hoặc hiển thị để đọc. Không cần gọi AI để mỗi người chơi nhận một đề hoặc để quyết định đúng sai.

### 6.3. Lịch, trạng thái và đồng bộ

1. **Xác định ngày tại máy chủ.** Bản đầu dùng `Asia/Ho_Chi_Minh`. Cùng một người và cùng ngày dùng chung một bản ghi, ràng buộc duy nhất `(user_id, local_date)`. Mở đồng thời từ hai máy vẫn ra một kết quả.
2. **Chuẩn bị trước.** Tạo danh sách ứng viên cho các ngày tới theo ngôn ngữ và chủ đề. Chỉ chọn câu đã phát hành, có nguồn phù hợp và đang được phép gợi ý. Không tạo trước một dòng cho mọi tài khoản ít hoạt động.
3. **Chọn khi mở app.** Ưu tiên chủ đề người dùng tự chọn. Loại câu đã ẩn, đã báo lỗi và câu đã thấy gần đây, ưu tiên câu chưa lưu. Với người mới, luân phiên chủ đề trong nhóm câu do biên tập chọn.
4. **Xử lý kho nhỏ.** Nếu hết câu trong chủ đề, mở rộng sang các chủ đề cùng ngôn ngữ, sau đó giảm dần thời gian chống lặp từ 30 ngày. Luôn giữ điều kiện về quyền sử dụng và câu bị ẩn. Nếu vẫn hết, hiện “Hôm nay chưa có câu phù hợp” và lối vào thư viện.
5. **Kiểm tra lại khi đọc.** Nếu câu của ngày bị gỡ, cấp câu thay thế hợp lệ ngay cho ngày đó. Nếu tác vụ đêm lỗi, dùng danh sách đã chuẩn bị còn hiệu lực hoặc chọn từ kho đã duyệt. Khi mất mạng, hiển thị trạng thái thử lại và ghi ngày rõ ràng nếu cho xem bản đã tải.
6. **Nhắc hằng ngày là tùy chọn.** Nếu bật, chỉ gửi lời mời như “Bạn có đoán được hai từ hôm nay?”. Chạm thông báo mở đúng thẻ trên Home. Tránh để lộ đáp án hoặc bật hộp thoại mỗi lần mở ứng dụng.

**Trạng thái lượt chơi:** chưa bắt đầu → đang đoán → đã giải / đã xem đáp án / hết lượt. Sau một lần thử, mở lại tiếp tục đúng các ô đã điền đúng. Nếu người dùng đổi sở thích hoặc ngôn ngữ giữa lượt, áp dụng cho ngày sau. Khi câu bị gỡ giữa lượt, dừng lượt cũ, cấp đề thay thế nếu còn và bảo đảm mỗi tài khoản chỉ được tính điểm một lần trong ngày.

- `get_daily_challenge()` trả mã lượt chơi, ngày, phiên bản, ngôn ngữ, các đoạn chữ xen ô trống, lựa chọn và số lượt còn lại. Khi đang chơi, ẩn nguyên văn, bản dịch đầy đủ và thông tin có thể tiết lộ đáp án.
- `submit_daily_guess(challenge_id, attempt_id, answers)` nhận mã lựa chọn theo thứ tự ô. Máy chủ kiểm tra chủ tài khoản, ngày, phiên bản, số lượt và chấm theo bản đề đã chốt. Khóa dòng trong lúc ghi, dùng mã lần gửi để thử lại khi mất mạng mà không trừ lượt hoặc cộng điểm hai lần. Gửi thiếu ô, lựa chọn ngoài đề hoặc đề hết ngày thì trả trạng thái phù hợp và giữ kết quả đã ghi.
- `reveal_daily_quote(challenge_id)` kết thúc lượt khi chọn **Đọc ngay** hoặc **Xem đáp án**. Nếu đã giải, trả kết quả cũ. Khi mất kết nối, giữ lựa chọn để thử lại, chờ máy chủ xác nhận trước khi hiển thị điểm.
- Bản đầu mang tính tự luyện. Người chơi vẫn có thể tìm nguyên câu trong kho chung. Chưa dùng điểm để quy đổi quà hoặc xếp hạng cạnh tranh. Cho phép tắt điểm và lời nhắc nếu người dùng chỉ muốn đọc.

### 6.4. Dịch hai chiều bằng AI

**Đích đến:** đọc câu tiếng nước ngoài bằng tiếng Việt và chuyển câu tiếng Việt sang ngôn ngữ đích do người dùng chọn. Đề xuất thử trước cặp **Việt ↔ Anh**. Khi mở thêm tiếng Nhật, Hàn hoặc Pháp, mỗi ngôn ngữ cần có mẫu kiểm tra chất lượng và font phù hợp.

| Tình huống | Tác vụ | Kết quả mong đợi |
|---|---|---|
| Mở câu tiếng Anh trong kho | Bấm **Dịch sang tiếng Việt** | Xem nguyên văn ở trên và tiếng Việt bên dưới. Ưu tiên bản đã duyệt nếu có |
| Mở câu tiếng Việt | Chọn **Dịch sang… → Tiếng Anh** | Xem cách diễn đạt tiếng Anh, chọn copy từng bản hoặc cả hai |
| Đang đọc bản dịch tiếng Việt của một câu tiếng Anh | Bấm **Xem nguyên văn** | Trả đúng bản tiếng Anh đã lưu, kể cả dấu câu. Không tốn lượt dịch |
| Dán câu ngắn, lẫn hai ngôn ngữ hoặc OCR sai dấu | Xác nhận ngôn ngữ nguồn và sửa chữ trước khi dịch | Người dùng dịch đúng phần đã chọn. Nếu nguồn và đích giống nhau thì hiện bản hiện có |
| Dịch một câu trong thư viện riêng | Xem phần chữ sắp gửi rồi bấm **Đồng ý dịch** | Nếu từ chối, giữ câu tại thư viện. Nếu đồng ý, chỉ gửi phần văn bản đã chọn và cặp ngôn ngữ |
| AI trả bản chưa sát nghĩa | Chọn **Báo bản dịch** hoặc **Sửa bản của tôi** | Bản tự sửa thuộc người dùng. Đề nghị dùng chung đi qua quy trình duyệt riêng |

**Ví dụ song ngữ** dùng câu minh họa ở trên. Bản tiếng Anh sau đây là ví dụ biên soạn cho tài liệu.

> **Tiếng Việt · Gốc**
>
> Đôi khi, chỉ một trang sách cũng đủ gợi lại cả một mùa hè.
>
> **English · Bản dịch tham khảo**
>
> Sometimes a single page is enough to bring back an entire summer.

**Luồng dịch từ app đến máy chủ**

1. Người dùng bấm **Dịch**. App hiển thị ngôn ngữ nguồn, cho sửa nếu nhận diện sai và chọn ngôn ngữ đích. Với câu mới từ OCR, cho sửa trước vì một từ sai có thể đổi nghĩa toàn câu.
2. Gọi Edge Function `translate` bằng phiên Supabase. Với câu chung, gửi ID và phiên bản nguồn. Với câu riêng, kiểm tra quyền sở hữu và xác nhận phần chữ trước khi gửi ra dịch vụ. Loại ảnh, tag, ghi chú riêng, lịch sử chơi và thông tin tài khoản khỏi yêu cầu gửi AI.
3. Máy chủ ưu tiên bản đã duyệt theo ID câu, phiên bản gốc và ngôn ngữ đích. Nếu người dùng đã lưu bản riêng phù hợp, cho mở lại trực tiếp. Chỉ tạo yêu cầu mới khi chưa có bản phù hợp và người dùng muốn dịch.
4. Khi cần dịch mới, kiểm tra phiên, giới hạn độ dài, hạn mức theo tài khoản và ngân sách chung. Máy chủ gọi Gemini với chỉ dẫn giữ ý, giọng văn, ẩn dụ, tên riêng và xuống dòng khi có thể. Xử lý câu trích như văn bản cần dịch. Giữ nguyên thông tin tác giả và nguồn đã có, không tự suy diễn người nói.
5. Trả kết quả kèm nhãn **Bản dịch AI**, **Đã duyệt** hoặc **Bản bạn chỉnh**. Đặt nguyên văn cạnh bản dịch để người đọc đối chiếu. Nếu hết lượt, mất mạng hoặc dịch lỗi, vẫn đọc được câu gốc, cho thử lại và hoàn lượt khi yêu cầu thất bại.
6. Người dùng chọn **Lưu bản dịch**, **Sao chép** hoặc **Tạo bài đăng song ngữ**. Lưu một câu từ kho vẫn dựa trên `quote_id`. ID bản dịch đã duyệt có thể được lưu làm tùy chọn hiển thị riêng trên lượt lưu đó.

**Chất lượng và chi phí.** Với kho chung, chuẩn bị trước bản dịch cho các câu sắp dùng trong Hôm nay. Bản do AI tạo được xem như bản nháp cho đến khi biên tập viên đối chiếu ý nghĩa, sắc thái, tác giả và quyền sử dụng. Chỉ bản đã duyệt mới được phát cho mọi người hoặc dùng làm đề. Với câu riêng, không chia sẻ kết quả giữa tài khoản. Khi đổi văn bản gốc, đánh dấu bản dịch cũ cần xem lại. Gom yêu cầu trùng đang chạy cho cùng phiên bản và ngôn ngữ trong đúng phạm vi quyền để tránh tính phí nhiều lần.

Đề xuất sử dụng lại phần gọi AI phía máy chủ của [kế hoạch KL-15 và KL-16](../plan/day-08.md) cho dịch và hạn mức. Khóa dịch vụ chỉ ở máy chủ. Hiển thị rõ việc nội dung sẽ được gửi cho Google trước khi người dùng dùng AI lần đầu. Người từ chối vẫn đọc được bản dịch đã duyệt. Việc đồng ý dịch riêng tách biệt với việc đồng ý đóng góp. Xóa tài khoản phải dọn cả bản dịch riêng và dữ liệu tạm liên quan.

### 6.5. Chơi song ngữ

- **Mặc định:** chơi bằng tiếng Việt. Người dùng có thể chọn luyện tiếng Anh cho những ngày sau. Chọn một phiên bản duy nhất làm đề trong ngày, dùng nguyên bản hoặc bản dịch đã duyệt đúng ngôn ngữ.
- **Ví dụ:** người chơi thấy “Sometimes a single page is enough to bring back an entire ____.” và chọn giữa *summer*, *street*, *letter*. Sau khi trả lời, app hiện *summer*, câu đầy đủ và bản tiếng Việt. Từ *summer* tương ứng với cụm *mùa hè*, nên vị trí khuyết cần chọn riêng theo từng ngôn ngữ.
- **Nguyên tắc chấm:** đối chiếu với đúng phiên bản câu đang chơi. AI không chấm từ đồng nghĩa. Khi bản dịch thiếu hoặc chưa được duyệt, ưu tiên câu khác có đủ dữ liệu. Nếu chỉ có nguyên văn, cho đọc và dịch theo yêu cầu sau khi mở đáp án.
- **Chia sẻ:** sau lượt chơi, cho chọn **Chia sẻ thử thách** để xuất hình còn ô trống, hoặc **Chia sẻ câu đầy đủ** để tạo bài đăng có nguyên văn, bản dịch hay cả hai. Bản thử thách ẩn đáp án ở cả hai ngôn ngữ, chú thích và nội dung copy kèm theo. Không đưa số điểm hoặc tên tài khoản lên ảnh nếu người dùng chưa bật.

## 7. Thiết kế và xuất nội dung đăng mạng xã hội

**Chọn nội dung trước khi chọn mẫu.** Người dùng có thể xuất nguyên văn, bản dịch hoặc song ngữ. Nếu chọn song ngữ, cho đổi thứ tự hai bản và chọn font riêng cho mỗi ngôn ngữ. App đo lại cả hai khối chữ khi đổi tỉ lệ. Nếu tràn, đề nghị tách thành hai thẻ. Giữ nhãn “Bản dịch AI” trên tệp có bản dịch máy chưa duyệt và ghi tên người dịch khi nguồn yêu cầu. Kiểm tra quyền xuất của cả nguyên văn lẫn bản dịch. Với ảnh đố bạn bè, dùng bản câu khuyết và chỉ hiện đáp án khi người tạo chủ động chọn kiểu chia sẻ có lời giải.

### 7.1. Trình thiết kế trên điện thoại

**Luồng:** mở câu → **Tạo bài đăng** → chọn kích thước và mẫu → chỉnh chữ, nền, nguồn → xem trước → chọn định dạng → lưu hoặc chia sẻ.

| Công cụ | Người dùng điều chỉnh được gì | Hành vi cần giữ |
|---|---|---|
| Khung hình | Vuông 1:1, dọc 4:5 hoặc toàn màn hình 9:16 | Gợi ý lần lượt 1080 × 1080, 1080 × 1350 và 1080 × 1920 px. Khi đổi tỉ lệ, căn lại bố cục và báo nếu tràn |
| Phông chữ | Font, cỡ, độ đậm, nghiêng, giãn dòng, khoảng cách chữ, căn trái/giữa/phải | Xem trước tiếng Việt có dấu. Có font thay thế khi thiếu ký tự, giữ nguyên dấu câu |
| Nền | Màu đơn, chuyển màu, ảnh mẫu, ảnh cá nhân | Cắt theo khung, chọn điểm lấy nét, phủ lớp tối hoặc làm mờ để dễ đọc |
| Bố cục | Lề, vị trí đoạn chữ, khoảng cách với nguồn, dấu ngoặc kép, đường phân cách | Hiện vùng an toàn và cảnh báo khi chữ quá sát mép hoặc thiếu tương phản |
| Nguồn | Tác giả, tên tác phẩm, trang, chữ ký cá nhân tùy chọn | Hiện đúng nguồn đã chọn. Khóa phần bắt buộc ghi công. Tag riêng và cảm nghĩ mặc định ẩn |
| Chuyển động | Hiện dần, từng dòng, nền dịch chuyển nhẹ, thời lượng và lặp | Cho phát thử, dừng và chuyển về ảnh tĩnh. Cho đủ thời gian đọc trọn câu |

Mẫu khởi đầu có thể gồm **Trang sách** (font có chân, nền giấy, ghi nguồn cuối trang), **Tối giản** (chữ lớn trên nền trơn) và **Ảnh dọc** (ảnh nền có lớp tối, chữ nằm trong vùng an toàn). Cho dùng lại kiểu vừa chọn với câu kế tiếp. Chỉ đóng gói font, mẫu và nền có quyền sử dụng phù hợp cho tệp xuất.

**Câu dài:** đo kích thước chữ theo font và kích thước đầu ra. Tự xuống dòng và giảm cỡ đến ngưỡng đọc được. Nếu vẫn tràn, đề nghị đổi khung, chọn trích đoạn hoặc chia nhiều ảnh. Chờ người dùng xác nhận đoạn rút gọn. Không cắt chữ âm thầm, thay lời tác giả hoặc ghi đè câu trong thư viện khi chỉnh bản thiết kế.

### 7.2. Bốn định dạng đầu ra

| Định dạng | Dùng khi | Cách thực hiện đề xuất |
|---|---|---|
| JPG | Muốn ảnh nền nhiều màu, dung lượng dễ chia sẻ | Ghép nền kín, cho chọn chất lượng và xem kích thước tệp |
| PNG | Ưu tiên nét chữ hoặc cần nền trong suốt | Xuất theo kích thước khung, hỗ trợ alpha khi mẫu cho phép |
| MP4 | Muốn video dọc có hiệu ứng chữ và nền | Bản đầu thử video im lặng 6–12 giây, 24 hoặc 30 fps, có tùy chọn giảm xuống 720p khi máy yếu |
| GIF | Muốn ảnh động ngắn lặp lại | Thử 3–5 giây, 8–12 fps, ưu tiên nền đơn giản và cạnh ngắn 480–720 px. Báo dung lượng dự kiến và gợi ý MP4 khi quá lớn |

Đây là thông số thử nghiệm của sản phẩm. Người dùng được xem trước tệp và chọn ứng dụng nhận qua Android. Việc mở bảng chia sẻ chỉ xác nhận app đã bàn giao tệp. Cần thử từng định dạng trên các ứng dụng đích mà nhóm chọn trước khi công bố khả năng tương thích.

### 7.3. Cách dựng tệp và xử lý lỗi

- **Một bản thiết kế dùng cho xem trước và xuất.** Lưu `QuoteDesign` gồm văn bản hiển thị đã xác nhận, nguồn được phép, tỉ lệ, font, màu, nền, vị trí tương đối, phiên bản mẫu và thông số chuyển động. Đóng băng bản này khi bắt đầu xuất để màn xem trước và tệp cùng bố cục.
- **Ảnh tĩnh:** vẽ riêng vùng thiết kế ở kích thước đích, loại bỏ thanh công cụ và khung hướng dẫn. Kết xuất ra PNG hoặc chuyển sang JPG sau khi ghép nền.
- **Ảnh động và video:** sinh từng khung theo thời điểm rồi đưa dần vào bộ mã hóa. Ví dụ MP4 10 giây ở 30 fps có 300 khung. Giữ đồng thời 300 khung 1080 × 1920 với 4 byte/pixel sẽ cần gần 2,49 GB chỉ cho ảnh thô. Cần giới hạn bộ đệm, hiển thị tiến độ và cho hủy.
- **Tài nguyên cá nhân:** đọc ảnh nền tại máy, xử lý xoay ảnh, bỏ siêu dữ liệu vị trí ở tệp xuất. Nếu mất quyền truy cập nền, giữ các chỉnh sửa và cho chọn lại ảnh. Không tải ảnh lên Supabase chỉ để xuất.
- **Lỗi thiết bị:** kiểm tra bộ nhớ trống, khả năng mã hóa và quyền ghi trước khi chạy. Khi hết dung lượng, hủy hoặc app bị ngắt, tránh đưa tệp dở dang vào thư viện. Đề nghị giảm độ phân giải hoặc xuất ảnh tĩnh và giữ thiết kế để thử lại.
- **Chi phí:** ưu tiên dựng trên Android để tránh truyền ảnh và lưu từng bản xuất trên máy chủ. Thử nghiệm encoder trên máy thật trước khi chốt thư viện, giấy phép, dung lượng APK và thời gian xuất.

## 8. Các phần cần sửa trong repo

| Khu vực | Thay đổi dự kiến | Tại sao |
|---|---|---|
| [Mô hình dữ liệu](../../src/lib/db/note.dart) | Bổ sung ID câu chung, nội dung hiển thị, nguồn công khai và trạng thái. Phân biệt câu bị gỡ với ghi chú rỗng | Tránh lỗi ép `content` sang String khi dòng chỉ lưu ID |
| `src/lib/features/daily/` và `src/lib/features/translation/` | Thẻ đoán câu, chọn từ, gợi ý, mở đáp án, xem hai ngôn ngữ và báo bản dịch sai | Tách trạng thái trò chơi khỏi màn đọc và dùng lại màn dịch cho thư viện lẫn kho chung |
| [Repository](../../src/lib/db/notes_repo.dart) | Giữ truy cập thư viện tại đây. Bổ sung luồng lưu theo ID, lưu riêng và tách bản cá nhân. Tách truy vấn kho chung, lịch và gửi duyệt theo tính năng | App hiện lấy trực tiếp từ `notes` và `books`. Cần hợp nhất kết quả đọc và xử lý ghi nhất quán |
| [Home](../../src/lib/features/library/home_page.dart) và [chi tiết](../../src/lib/features/library/note_detail_page.dart) | Giữ danh sách, phân trang và điều hướng. Thêm Hôm nay, Khám phá, trạng thái nguồn và nút tạo bài đăng | Người mới có thể dùng app ngay khi thư viện còn trống |
| [Chụp ảnh](../../src/lib/features/capture/photo_action_page.dart) và [OCR](../../src/lib/features/ocr/ocr_service.dart) | Ưu tiên lấy chữ, chọn dòng, sửa lỗi rồi đối chiếu kho. Thay nút đọc công thức và giải đề bằng lối vào dịch sau khi người dùng đã sửa chữ | OCR hiện hiển thị kết quả tạm. Cần nối tới màn lưu và trình thiết kế |
| `src/lib/features/catalog/`, `editor/`, `studio/` | Thêm các màn tương ứng. Tách dựng khung hình, mã hóa tệp, chia sẻ và xử lý dữ liệu khỏi widget | Cho phép đổi encoder mà vẫn dùng chung phần bố cục |
| [Supabase](../../supabase/migrations) và `supabase/functions/` | Migration mới, RLS, RPC lưu/duyệt/tìm, tác vụ theo lịch, kiểm tra vai trò, log quyết định | Bảo vệ nội dung riêng và chặn thao tác tự duyệt từ client |
| [Tài liệu gốc](draft.md), [PLAN](../plan/PLAN.md), README và report | Sau khi chốt, thống nhất tên app, mục tiêu MVP, mã ticket và điều kiện nghiệm thu | Các tài liệu hiện tại còn mô tả luồng OCR, giải đề và chat là trọng tâm |

### 8.1. Chuyển dữ liệu cũ an toàn

1. **Kiểm kê trên bản sao local.** Đếm ghi chú theo loại, chủ sở hữu, nguồn, nội dung trùng và liên kết tag. Kiểm tra phiên bản app nào đang đọc `content` bắt buộc.
2. **Mở rộng schema.** Thêm migration mới sau KL-02, giữ nguyên migration lịch sử. Thêm kho, liên kết, policy và API đọc tương thích. Dữ liệu cũ tiếp tục dùng nội dung riêng.
3. **Nâng cấp nơi đọc trước nơi ghi.** Cập nhật cả danh sách, chi tiết, widget thử, RPC tìm và các luồng xuất. Chỉ mở ghi theo ID sau khi client cũ đã được nâng cấp hoặc chuyển sang API tương thích. Có thể tách cờ bật lưu tham chiếu khỏi cờ hiển thị kho.
4. **Đối chiếu tự nguyện.** Gợi ý liên kết các ghi chú `type = 'quote'` với bản đã duyệt. Cho người dùng xác nhận trước khi bỏ bản chữ riêng. Giữ UUID lượt lưu, ngày, trang, sách, tag và liên kết hội thoại. Ghi chú trùng nhiều lần cần lựa chọn hợp nhất để giữ ngữ cảnh từng lần đọc.
5. **Kiểm chứng và quay lui.** So sánh số lượng, nội dung hiển thị, quyền A/B và liên kết trước/sau. Nếu gặp lỗi, ngừng tạo liên kết mới, giữ đường đọc được cả hai dạng và phục hồi dữ liệu từ bản sao thử nghiệm. Chỉ triển khai lên Supabase thật sau bước duyệt riêng.

**Điểm cần phối hợp ngay:** lấy `main` mới làm gốc khi ghép KL-06 và KL-08. Nếu hai ticket vẫn ở nhánh riêng, đối chiếu truy vấn với cấu trúc mới và giữ nút chụp, đăng xuất trên Home. Khi đổi cơ chế lưu, tìm kiếm phải đọc được cả `notes.content` riêng lẫn `quotes.text` qua ID. Quên một phía sẽ khiến người dùng thấy câu ở thư viện nhưng tìm lại không ra.

## 9. Thứ tự triển khai và phạm vi phát hành

| Giai đoạn | Mục tiêu có thể trình diễn | Việc chính | Điều kiện chuyển bước |
|---|---|---|---|
| 1. Kho và thư viện | Hai người lưu cùng một câu, mỗi người tự gắn tag | Nhập kho mẫu, RLS, lưu theo ID, thêm câu riêng, tìm có dấu/không dấu, tương thích dữ liệu cũ | Không lộ dữ liệu giữa hai tài khoản, không mất ghi chú đã có |
| 2. Thử thách và đóng góp | Đoán 1–2 từ, xem đáp án, lưu hoặc gửi câu riêng và nhận kết quả duyệt | Lịch, chọn ô, gợi ý, chấm điểm, duyệt, gộp trùng, rút đơn | Lượt chơi đồng bộ, mỗi ngày chỉ ghi điểm một lần. Từ chối vẫn giữ câu riêng |
| 3. Dịch và thiết kế ảnh | Chơi xong, xem hai ngôn ngữ rồi xuất ảnh dọc | Dịch Việt ↔ Anh, duyệt bản chung, font, nền, xuất PNG/JPG và chia sẻ | Dịch được cả hai chiều, giữ nguyên bản gốc, ghi nhãn đúng và không cắt chữ |
| 4. Chuyển động | Từ cùng thiết kế xuất được MP4 và GIF | Đo encoder, tiến độ, hủy, giảm độ phân giải và dọn file tạm | Tệp mở và phát được trên thiết bị đích. Kiểm tra thời lượng và mức dùng bộ nhớ |
| 5. Mở rộng | Tăng lượng câu, tối ưu gợi ý và công cụ vận hành | Đo hiệu năng, bổ sung nguồn, cải thiện tìm kiếm, thử gói nâng cao | Có số liệu sử dụng, chi phí và khả năng duyệt đáp ứng nhu cầu |

**Mốc demo đầu tiên** nên gồm giai đoạn 1–3. Nếu đồ án bắt buộc đủ bốn định dạng, đưa giai đoạn 4 vào tiêu chí bàn giao và thử encoder từ đầu, trước khi chốt lịch. Kế hoạch 16 ngày cũ cần được ước lượng lại theo kết quả thử. **Kịch bản demo:** đoán câu tiếng Anh → xem câu đầy đủ và bản Việt → lưu theo ID → xuất ảnh song ngữ. Sau đó nhập một câu riêng tiếng Việt, xác nhận dịch sang tiếng Anh để trình diễn chiều ngược lại. Trong test tự động dùng dịch vụ giả.

### 9.1. Đối chiếu các ticket cũ

| Nhóm | Điều chỉnh đề xuất |
|---|---|
| KL-01–KL-05, KL-07 | Tái sử dụng hạ tầng app, Auth, database, thư viện, chụp và OCR. Bổ sung migration và điều chỉnh điểm vào |
| KL-06, KL-08, KL-10, KL-12 | Phân biệt tìm trong thư viện với tìm kho chung. Tag cá nhân dùng UUID, chủ đề công khai do nhóm biên tập quản lý |
| KL-09, KL-11, KL-13 | Giữ chọn dòng và sửa nội dung. Thay thao tác nối thêm chữ trực tiếp vào câu chuẩn bằng tạo bản riêng hoặc thêm cảm nghĩ |
| KL-14 đến KL-20 | Tận dụng thiết kế Edge Function và kiểm soát lượt ở KL-15/16 cho dịch. Chuyển thời gian dự kiến làm công thức, giải đề và chat sang thiết kế trò chơi, duyệt bản dịch và xuất tệp |
| KL-21 đến KL-26 | Ưu tiên nguồn, sửa/xóa, copy và chia sẻ tệp. ISBN, nắn ảnh và xuất dữ liệu hàng loạt xếp sau luồng chính |
| KL-27 đến KL-32 | Tính lại hạn mức theo dữ liệu cá nhân, giữ xóa tài khoản, đo OCR và chất lượng xuất. Chốt gói trả phí sau khi đo nhu cầu |

### 9.2. Phân công gợi ý để nhóm thảo luận

- **Khang:** chụp, OCR, sửa câu, giao diện điền từ, so sánh song ngữ, xem trước và dựng ảnh/video trên Android.
- **Cương:** kho dữ liệu, phân quyền, thư viện, tìm kiếm, lịch và chấm điểm, API duyệt, dịch qua Edge Function và kiểm soát lượt.
- **Cả nhóm:** chọn nguồn ban đầu, quy định duyệt, thống nhất dữ liệu trả về, thử thiết bị thật và đánh giá hiệu quả. Chốt người chịu trách nhiệm duyệt định kỳ trước khi mở nhận đóng góp.

## 10. Tác dụng dự kiến và cách đánh giá

| Tác dụng kỳ vọng | Cách đo | Cách diễn giải |
|---|---|---|
| Giảm thời gian từ lúc đọc đến khi có bài đăng | Đo thời gian từ mở một câu đến khi lưu tệp đầu tiên, so với quy trình gõ chữ và căn ảnh thủ công trên cùng đề bài | Nếu thời gian chủ yếu nằm ở sửa OCR, ưu tiên chọn dòng và sửa chữ trước khi thêm mẫu |
| Giúp tìm lại câu và kiểm tra nguồn dễ hơn | Giao người thử tìm lại một câu bằng từ khóa không dấu, ghi tỉ lệ tìm đúng câu và mở đúng nguồn | Phân biệt lỗi tìm kiếm với trường hợp bản thân câu thiếu nguồn |
| Tạo thói quen đọc qua trò chơi | Đếm số người thấy thẻ, bắt đầu, giải được, chọn đọc ngay, lưu sau khi chơi và quay lại sau 7 ngày | So với nhóm dùng thẻ đọc nguyên câu. Nếu nhiều người bỏ sau lần đoán đầu, xem độ khó và mức mơ hồ |
| Hỗ trợ đọc ngoại ngữ | Đo số lần mở song ngữ, lưu sau khi dịch và báo sai theo chiều dịch. Nhờ người biết hai thứ tiếng đối chiếu nghĩa của mẫu câu ẩn dụ | Đánh giá riêng khả năng hiểu câu và mức thích chơi. Đo chi phí mỗi bản dịch mới, tỉ lệ dùng lại bản đã duyệt |
| Hạn chế sao chép dữ liệu | Đo số lượt lưu bằng ID, số câu chung duy nhất được lưu, dung lượng bảng và chỉ mục thực tế | Theo dõi thêm chi phí truy vấn, bản gửi duyệt và lịch sử để tính lợi ích ròng |
| Nâng chất lượng kho | Thời gian chờ duyệt, số đơn tồn, tỉ lệ trùng, tỉ lệ có nguồn đã xác minh và số lượt báo sai | Nếu hàng chờ tăng liên tục, giảm tốc độ nhận hoặc bổ sung người duyệt |
| Giúp tạo nội dung dùng được ngay | Tỉ lệ xuất thành công theo JPG, PNG, GIF, MP4. Đo thời gian, lỗi tràn chữ, hủy và kích thước tệp trên máy yếu | Ghi riêng việc xuất thành công, mở bảng chia sẻ và người dùng xác nhận đăng |

**Mục tiêu đề xuất cho đợt thử nhỏ:** mời 10–15 người chơi thử một câu, xem bản dịch rồi lưu, nhập một câu riêng để dịch chiều ngược lại và tạo ảnh dọc song ngữ. Phấn đấu ít nhất 8/10 người đầu tiên tự hoàn thành cả ba việc. Đo riêng thời gian chơi và thời gian tạo ảnh, mục tiêu trung vị dưới 60 giây từ lúc mở trình thiết kế đến khi có ảnh. Đây là mục tiêu thử, chưa có số đo thực tế. Chỉ ghi sự kiện tối thiểu và thời gian, tránh ghi câu riêng, câu trả lời, ảnh và từ khóa vào log.

### Tình huống cần chứng minh trước khi mở rộng

- Câu tiếng Việt có một ô, câu dài có hai ô, sai một ô thì giữ ô đúng. Thử gợi ý, hết lượt, đọc ngay, đổi máy và gửi lại cùng lần đoán. Đối chiếu số điểm với mục 6.2.
- Chơi tiếng Anh rồi mở bản Việt sau khi giải. Trước khi mở đáp án, bản dịch và ảnh chia sẻ thử thách đều giữ kín lời giải. Một phiên bản mới được duyệt giữa lượt không làm thay đổi đề đang chấm.
- Dịch từ tiếng Việt sang tiếng Anh và chiều ngược lại. Mở lại bản có sẵn không gọi AI. Khi từ chối gửi câu riêng, hệ thống dừng trước bước gọi dịch vụ. Người khác không đọc được bản dịch riêng.
- Dịch vụ AI hết lượt hoặc tạm lỗi vẫn cho chơi, xem nguyên văn và lưu câu. Tệp song ngữ giữ đủ hai phần chữ, đúng nguồn và nhãn dịch.

- Hai người lưu cùng một câu. Mỗi người có tag và nguồn riêng. Xóa lượt lưu của A vẫn giữ lượt lưu của B và câu trong kho.
- Một câu chưa có trong kho được lưu, tìm lại và xuất cho cá nhân. Người duyệt chỉ thấy câu khi chủ sở hữu đồng ý gửi. Rút đơn, từ chối, duyệt đồng thời hoặc sửa trong lúc chờ đều giữ đúng bản người dùng muốn lưu.
- Một người mở ứng dụng lúc 23:59 và 00:01 giờ Việt Nam. Hai thiết bị cùng tài khoản nhận cùng một câu trong mỗi ngày. Một câu vừa bị gỡ phải biến mất khỏi danh sách đề xuất.
- Mẫu có đủ dấu tiếng Việt, tên tác giả dài và câu nhiều dòng vẫn khớp giữa xem trước và tệp xuất. Kiểm tra cả bốn định dạng, thiếu dung lượng, hủy giữa chừng và ảnh nền mất quyền đọc.
- Ghi chú cũ mở được sau nâng cấp. Tìm không dấu trả đúng cả câu riêng và câu tham chiếu, kể cả khi thiếu sách hoặc có nhiều bản dịch.

### 10.1. Mặt trái cần theo dõi

| Rủi ro | Dấu hiệu | Cách xử lý |
|---|---|---|
| Nội dung bị quy sai tác giả rồi lan theo tệp xuất | Nhiều báo sai trên cùng một ID | Tạm dừng gợi ý và xuất, kiểm tra nguồn, thông báo cho người đã lưu |
| Người dùng ngại lưu vì tưởng ai cũng đọc được | Bỏ dở bước lưu hoặc nhầm nút gửi duyệt | Đặt “Lưu riêng” làm mặc định, tách nút đóng góp và cho xem lại dữ liệu sẽ gửi |
| Dịch sai sắc thái hoặc khiến người đọc tưởng tác giả đã viết bản dịch | Nhiều báo lỗi ở một ngôn ngữ hoặc cùng một nguồn | Đặt bản gốc cạnh bản dịch, ghi nhãn khi xuất và rút phiên bản sai khỏi đề |
| Người chơi thấy bị ép chơi hoặc gặp câu mơ hồ | Tỉ lệ ẩn thẻ, bỏ sau lần đầu và báo mơ hồ tăng | Giữ nút Đọc ngay, cho phép chọn chế độ chỉ đọc và xem lại các từ gây nhiễu |
| Kho tăng nhanh hơn khả năng biên tập | Đơn tồn lâu, nhiều bản trùng | Nhóm đề nghị tương tự, theo dõi tuổi đơn và giới hạn gửi theo tài khoản |
| Video hao pin hoặc treo trên máy cấu hình thấp | Tỉ lệ hủy và lỗi bộ nhớ tăng theo độ phân giải | Đề xuất cấu hình nhẹ, rút ngắn thời lượng và luôn giữ bản thiết kế khi xuất lỗi |

## 11. Những quyết định cần chốt trước khi chia ticket

| Quyết định | Phương án đề xuất |
|---|---|
| Câu nào được đưa đi duyệt? | Chỉ câu được người dùng xác nhận gửi. Duyệt hai buổi mỗi tuần, xử lý yêu cầu gỡ sớm hơn |
| Có cần đúng nguyên văn sau khi lưu? | Giữ ổn định nội dung câu đã phát hành. Sửa khác nghĩa tạo phiên bản mới. Nếu thay tác giả hoặc nguồn, ghi lịch sử và thông báo cho người lưu |
| Một câu có thể lưu theo nhiều nguồn? | Một lượt lưu cho mỗi ID. Nếu cần nhiều lần trích cùng câu từ các ấn bản khác nhau, bổ sung danh sách nguồn cá nhân trước khi gộp dữ liệu cũ |
| Quote Daily có bắt buộc chơi? | Mặc định thẻ đoán 1–2 từ, luôn có Đọc ngay. Một lượt chính mỗi ngày theo giờ Việt Nam và không có hộp thoại bắt buộc |
| Chơi bằng ngôn ngữ nào? | Chọn tiếng Việt hoặc tiếng Anh. Bản dịch để đối chiếu mở sau khi xem đáp án |
| Dịch những ngôn ngữ nào trước? | Việt ↔ Anh cho bản thử, sau đó mở các cặp khác theo nhu cầu. Bản dịch kho đã duyệt được dùng lại miễn phí |
| Kho ban đầu lấy ở đâu? | Nhóm chuẩn bị lô đầu có nguồn, căn cứ sử dụng và điều kiện ghi công rõ ràng. Chỉ nhập khi đã xác minh |
| Mốc bàn giao cần định dạng nào? | Demo đầu có JPG/PNG. Bản đủ tính năng có thêm MP4/GIF. Chốt thiết bị Android yếu nhất cần hỗ trợ để đo thời gian xuất |
| Có lưu thiết kế và ảnh lên đám mây? | Lưu cài đặt mẫu tại máy trước, cho người dùng chủ động lưu tệp. Đồng bộ ảnh nền và video để giai đoạn sau |
| Thu phí theo gì? | Thử miễn phí luồng đọc, lưu, OCR và xuất cơ bản. Đánh giá nhu cầu mua thêm mẫu, hiệu ứng và tùy chọn xuất sau khi có số liệu |

**Kết quả đích:** người dùng có thể thử đoán một câu, hiểu nghĩa qua hai ngôn ngữ, lưu lại đúng nguồn và tạo bài đăng hoặc gửi thử thách cho bạn bè. Người thích đọc vẫn có đường vào thẳng nguyên văn và thư viện riêng.
