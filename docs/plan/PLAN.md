# PLAN TỔNG — KeepLine, 16 ngày

**Đoán câu mỗi ngày, lưu câu hay, dịch song ngữ và tạo bài đăng.** Android trước.

Nhóm: 2 người — **A = Khang** (ticket đầu mỗi ngày, số lẻ: chụp/OCR, giao diện, dựng ảnh và video), **B = Cương** (ticket thứ hai, số chẵn: kho dữ liệu, phân quyền, máy chủ, dịch). 16 ngày × 2 ticket = **32 ticket**.

Yêu cầu gốc: [../spec/draft.md](../spec/draft.md).

**Đã vào `main`: KL-01 đến KL-09 và KL-11.** PR #13 ghép tìm kiếm, PR #15 ghép chọn dòng và PR #16 ghép màn sửa nội dung. Xem [báo cáo](../report/) để biết phần còn chờ nghiệm thu trên thiết bị và Supabase local.

Mốc: **hết ngày 7** lưu được câu (tự nhập hoặc từ kho); **hết ngày 11** demo được (đoán câu → song ngữ → xuất ảnh); ngày 12–14 đóng góp, video và tài khoản; ngày 15–16 thử thật và phát hành.

## Phạm vi

**Làm:** kho câu chung đã duyệt; thư viện riêng; lấy chữ (OCR), nhập, dán; tìm và lọc; thử thách điền từ mỗi ngày; dịch Việt ↔ Anh; trình thiết kế bài đăng, xuất PNG/JPG/MP4/GIF; đóng góp và duyệt.

**Đã bỏ:** đọc công thức, giải đề, LaTeX. **Hoãn:** chat với trợ lý.

**Sau đợt này:** chơi trên bản dịch, thanh toán Google Play và gói trả phí (thử miễn phí trước, đo nhu cầu rồi mới bán), quét ISBN và tra sách, cắt/nắn ảnh, xuất Markdown/CSV, đồng bộ bản thiết kế lên máy chủ, web, iOS, offline, widget, ngôn ngữ ngoài Việt–Anh.

## Công cụ
| Phần | Công cụ |
|---|---|
| App | Flutter (Android trước) |
| Đăng nhập, database, máy chủ | Supabase (Auth, Postgres, Edge Functions) |
| Dịch | Gemini `gemini-3.8-flash`, gọi **chỉ từ Edge Function `translate`** |
| OCR chữ | ML Kit trên máy |
| Dựng ảnh / video | Dựng trên máy. Thư viện encoder MP4/GIF chọn sau khi thử ở KL-15 |

```
App Flutter ──> Supabase Auth / Postgres (RLS, RPC, tác vụ định kỳ)
      ├──────> Edge Function "translate" ──> Gemini
      └──────> dựng PNG/JPG/MP4/GIF trên máy ──> Lưu / Chia sẻ
```

## Luồng chính
- **Hôm nay:** thẻ đoán 1–2 từ, luôn có **Đọc ngay**; xong thì xem nguyên văn, nguồn, **Dịch**, **Lưu**, **Tạo bài đăng**.
- **Khám phá:** tìm và lọc trong kho đã duyệt; câu đã lưu có đánh dấu.
- **Thư viện:** câu đã lưu, tag riêng, trạng thái đóng góp; nút **+** để nhập, dán, chụp hoặc chọn ảnh.
- **Thiết kế:** mở từ một câu được phép xuất; chọn mẫu, tỉ lệ, định dạng.

## Dữ liệu

`notes` là danh sách lưu của từng người. Thêm cột `quote_id` trỏ tới câu chung, nên giữ được tag, sách, trang và màn chi tiết đang có.

| Trạng thái | `quote_id` | `content` | Chữ hiển thị |
|---|---|---|---|
| Lưu từ kho | có | NULL | lấy từ `quotes.text` |
| Câu riêng (kể cả đang chờ duyệt, bị từ chối) | NULL | có | chữ của người dùng |

| Bảng | Nhiệm vụ | Tạo ở |
|---|---|---|
| `quotes` | Một phiên bản câu đã biên tập: chữ, ngôn ngữ, tác giả, nguồn, trạng thái, `revision` | KL-12 |
| `topics`, `quote_topics` | Chủ đề công khai do nhóm quản lý (khác `tags` là tag riêng) | KL-12 |
| `quote_rights` | Nguồn kiểm chứng, được hiển thị / gợi ý / xuất, yêu cầu ghi công | KL-12 |
| `notes` (sửa) | Thêm `quote_id`, `personal_comment`, `is_favorite` | KL-12 |
| `daily_pool`, `user_daily_quotes`, `user_topics`, `hidden_quotes` | Lịch câu mỗi ngày, tiến độ chơi, sở thích | KL-18 |
| `quote_translations`, `private_translations`, `ai_usage` | Bản dịch kho, bản dịch riêng, hạn mức | KL-20 |
| `quote_submissions`, `quote_reviews` | Bản gửi duyệt và lịch sử quyết định | KL-22 |

Quy tắc:
- `type = 'quote'`: đúng một trong `quote_id` và `content` có giá trị. Loại khác bắt buộc có `content`.
- Mỗi người chỉ có một lượt lưu cho một `quote_id`. Không xoá cứng câu còn người tham chiếu.
- Sửa chữ của câu chung → **tạo bản riêng** hoặc **báo sai**; không ghi đè kho. Chỉnh ngắt dòng khi thiết kế không đổi câu đã lưu.
- Câu bị gỡ: giữ mục thư viện và tag, hiện "Câu này đang tạm ẩn", chặn xuất.
- Không dùng `books` cá nhân làm nguồn công khai.
- Migration mới, không sửa migration cũ. Dữ liệu cũ vẫn đọc được; nâng cấp nơi đọc trước nơi ghi.

## Quy tắc sản phẩm

### Đóng góp và duyệt
- Mặc định **Chỉ mình tôi**. Chỉ câu được người dùng xem trước và xác nhận gửi mới vào hàng chờ. Xuất hay chia sẻ không tạo đề nghị.
- Chỉ gửi chữ, ngôn ngữ, tác giả, nguồn công khai; ẩn danh. Không gửi ảnh, tag, ghi chú riêng, email.
- Trạng thái: riêng tư → chờ duyệt → cần bổ sung / duyệt mới / gộp vào câu có sẵn / từ chối / đã rút. Bị từ chối vẫn giữ câu riêng.
- Duyệt xong, đúng phiên bản và nguyên văn thì chính mục đó chuyển thành tham chiếu, giữ tag và ngày lưu. Nếu người dùng đã sửa hoặc đã lưu câu đích thì hỏi.
- Tác vụ 02:00 giờ Việt Nam gom đơn và đánh dấu trùng; biên tập viên duyệt hai buổi mỗi tuần.

### Nhận diện trùng và tìm kiếm
- Đối chiếu bằng bản chuẩn hoá (Unicode, khoảng trắng, xuống dòng), **giữ dấu**. Cùng chữ nhưng khác tác giả thì cho người chọn hoặc đưa người duyệt.
- Bản bỏ dấu chỉ để tìm và gợi ý. Tìm trong thư viện phải khớp cả `notes.content` lẫn `quotes.text`.

### Thử thách mỗi ngày
- Ngày theo `Asia/Ho_Chi_Minh`, tính ở máy chủ; một bản ghi mỗi `(user_id, ngày)`.
- Câu 5–11 từ: 1 ô, 3 lựa chọn. Từ 12 từ: 2 ô, 4 lựa chọn. Ngắn hơn: chỉ đọc. Không che tên tác giả, số, dấu câu, hai từ liền nhau.
- Tối đa 3 lần kiểm tra, 1 gợi ý (chữ cái đầu). Điểm 10 / 7 / 5 theo lần đúng, dùng gợi ý trừ 2; đọc ngay hoặc hết lượt 0 điểm.
- Đáp án và chấm điểm ở máy chủ; đang chơi thì app không nhận nguyên văn hay bản dịch.
- Không lặp câu trong 30 ngày (nới dần khi kho nhỏ). Không bao giờ chọn câu riêng, câu bị ẩn hoặc chưa được phép gợi ý.
- Không dùng AI để ra đề hay chấm.
- Bản đầu chơi bằng **nguyên văn** (tiếng Việt, hoặc câu tiếng Anh trong kho). Che từ trên bản dịch để sau.
- Có **Báo câu đố mơ hồ**.

### Dịch
- Đặt nguyên văn cạnh bản dịch, ghi nhãn **Bản dịch AI** / **Đã duyệt** / **Bản bạn chỉnh**.
- Ưu tiên bản đã duyệt; mở lại bản đã có không gọi AI. Chỉ bản đã duyệt mới dùng chung cho mọi người.
- Câu riêng: xem phần chữ sẽ gửi rồi đồng ý. Đồng ý dịch tách với đồng ý đóng góp.
- Hạn mức mỗi ngày theo `plan_limits.daily_ai`, reset 0 giờ Việt Nam; lỗi thì hoàn lượt. Đọc, chơi, xuất không tốn lượt.

### Thiết kế và xuất
- Tỉ lệ 1:1 (1080×1080), 4:5 (1080×1350), 9:16 (1080×1920). Font, cỡ, căn lề, nền màu / chuyển màu / ảnh mẫu / ảnh cá nhân, nguồn.
- Một `QuoteDesign` dùng chung cho xem trước và xuất. Không cắt chữ âm thầm; tràn thì đề nghị đổi khung hoặc chia thẻ.
- MP4: im lặng, 6–12 giây, 24/30 fps. GIF: 3–5 giây, 8–12 fps. Sinh khung tới đâu mã hoá tới đó, có tiến độ và nút huỷ.
- Ảnh nền cá nhân không tải lên máy chủ; tệp xuất bỏ siêu dữ liệu vị trí. Ảnh OCR vẫn chỉ là tạm.

## Kho ban đầu
300 câu tiếng Việt có nguồn và quyền sử dụng rõ, chia 6–10 chủ đề; thêm một lô tiếng Anh nhỏ để demo chiều Anh → Việt. **Cả nhóm chuẩn bị từ bây giờ**, cần xong trước KL-14.

## Quyết định đã chọn (lười có chủ đích)
| Chủ đề | Quyết định | Khi nào nâng cấp |
|---|---|---|
| State, điều hướng | `setState`/`StreamBuilder`, `Navigator.push` | Riverpod khi state chia sẻ nhiều |
| Offline | Không. Chỉ OCR chạy được khi mất mạng | Thêm cache khi người dùng cần |
| Tìm kiếm | `unaccent` trong Postgres | Index `pg_trgm` khi chậm |
| Mẫu thiết kế | Đóng gói trong app | Bảng `design_templates` khi phát hành mẫu từ máy chủ |
| Cài đặt thiết kế | Lưu tại máy | Đồng bộ khi người dùng cần |
| Giới hạn | Kiểm ở máy chủ, không tin app | |
| Streaming | Không | Khi người dùng thấy chờ lâu |

## Chi phí và rủi ro
- Supabase gói miễn phí chỉ khoảng 500 MB database cho cả dự án. Lưu bằng ID giảm trùng chữ, nhưng có người dùng thật thì phải lên gói trả phí.
- Bật Gemini trả phí khi có người dùng thật (gói miễn phí cho phép Google dùng nội dung). Giá từ 1/1/2027: $1.50 / $7.50 mỗi 1M token vào/ra; dịch không gửi ảnh nên rẻ hơn nhiều so với ước tính cũ.
- Encoder MP4/GIF là rủi ro lịch lớn nhất → thử sớm ở KL-15.
- Gán sai tác giả lan theo tệp xuất → có báo sai, tạm ẩn, chặn xuất.
- Người phụ trách duyệt phải được chốt trước khi mở đóng góp.

## Cấu trúc thư mục
```
src/            project Flutter: lib/{core,db,features/…}, integration_test/, test_assets/
tests/          test unit/widget, chia theo module giống src/lib
supabase/       migrations, tests (SQL), functions
docs/spec/      yêu cầu            docs/plan/   kế hoạch        docs/report/  report ticket
GLOSSARY.md     thuật ngữ
AGENTS.md       quy tắc chung cho agent
```

## Bảng ticket
| Ngày | A (Khang) | B (Cương) |
|---|---|---|
| [1](day-01.md) | KL-01 Khởi tạo project ✅ | KL-02 Bảng và phân quyền ✅ |
| [2](day-02.md) | KL-03 Đăng nhập Google ✅ | KL-04 Danh sách và chi tiết ✅ |
| [3](day-03.md) | KL-05 Chụp / chọn ảnh ✅ | KL-06 Tìm không dấu ✅ |
| [4](day-04.md) | KL-07 OCR ra dòng + bbox ✅ | KL-08 Màn tìm kiếm ✅ |
| [5](day-05.md) | KL-09 Chọn dòng trên ảnh ✅ | KL-10 Tag |
| [6](day-06.md) | KL-11 Sửa nội dung ✅ | KL-12 Kho câu chung, lưu theo ID |
| [7](day-07.md) | KL-13 Nhập / dán, nguồn, lưu trọn luồng | KL-14 Nhập kho mẫu + Khám phá |
| [8](day-08.md) | KL-15 Trình thiết kế bài đăng | KL-16 Tìm và lọc |
| [9](day-09.md) | KL-17 Xuất PNG/JPG, chia sẻ | KL-18 Thử thách mỗi ngày (máy chủ) |
| [10](day-10.md) | KL-19 Thẻ Hôm nay | KL-20 Function `translate` + hạn mức |
| [11](day-11.md) | KL-21 Song ngữ và bài đăng song ngữ | KL-22 Đóng góp và duyệt (máy chủ) |
| [12](day-12.md) | KL-23 Màn gửi đóng góp và màn duyệt | KL-24 Sửa, xoá, bản riêng, copy, báo sai |
| [13](day-13.md) | KL-25 Xuất MP4 | KL-26 Giới hạn dung lượng |
| [14](day-14.md) | KL-27 Xuất GIF | KL-28 Màn tài khoản, xoá tài khoản |
| [15](day-15.md) | KL-29 Thử thật, đo chất lượng | KL-30 Sở thích, câu đã ẩn, nhắc hằng ngày |
| [16](day-16.md) | KL-31 Sửa lỗi sau thử, icon app | KL-32 Build release, README, quyền riêng tư |

## Phụ thuộc chính
- KL-02, KL-04, KL-06 và KL-08 đã vào `main`. KL-10 và KL-12 đã đủ phụ thuộc.
- KL-09 → 11 → 13. KL-12 → 13, 14, 16, 18, 20, 22.
- KL-15 → 17 → 21, 25 → 27. KL-18 → 19. KL-20 → 21. KL-22 → 23.

Nếu thiếu thời gian, cắt theo thứ tự: KL-30, KL-27 (GIF), KL-25 (MP4). Demo ngày 11 vẫn đủ.

## Việc làm sớm ngoài code
API key Gemini (trước KL-20), nguồn câu cho kho ban đầu, chọn người duyệt, máy Android yếu nhất cần hỗ trợ, tài khoản Google Play Developer nếu định phát hành công khai.

## Quy trình mỗi ticket
Theo [AGENTS.md](../../AGENTS.md). Test tự động không gọi Gemini thật.

Lưu ý từ KL-01: import `package:material_ui/material_ui.dart`; thêm gói bằng `flutter pub add`.
