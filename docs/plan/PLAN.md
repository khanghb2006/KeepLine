# PLAN TỔNG — Sổ Câu Hay (QuoteSnap), 16 ngày

Nguồn yêu cầu: [../spec/draft.md](../spec/draft.md). Nhóm: 2 người — **A = Khang** (ticket đầu mỗi ngày: chụp/OCR/AI), **B = Cương** (ticket thứ hai: dữ liệu/thư viện/máy chủ). 16 ngày làm việc × 2 ticket = **32 ticket**.

Trạng thái: **KL-01 đã xong** ([report](../report/KL-01.md), còn nợ chạy trên máy Android thật).

Mốc: **hết ngày 7** dùng được luồng lấy chữ; **hết ngày 10** đủ tính năng AI (demo đồ án được); ngày 11–13 hoàn thiện; ngày 14–16 gói trả phí và phát hành.

## Công cụ (đã chốt)
| Phần | Công cụ |
|---|---|
| App | Flutter (Android trước) |
| Đăng nhập, database, máy chủ | Supabase (Auth, Postgres, Edge Functions) |
| AI | Gemini `gemini-3.8-flash`, gọi **chỉ từ Edge Function** |
| OCR chữ | ML Kit trên máy |
| Thanh toán | Google Play Billing |

```
App Flutter ──> Supabase Auth / Postgres (RLS)
      └──────> Edge Function "ai" ──> Gemini
```

## Gói dịch vụ
| | Miễn phí | Pro (125.000đ/tháng) |
|---|---|---|
| Lượt AI mỗi ngày | 5 | 10 |
| Dung lượng | 0.5 GB | 5 GB |

Hai con số của Pro là **đề xuất**, chỉnh trong bảng `plan_limits`, không cần sửa code.

## Chi phí cần biết
- Supabase gói miễn phí chỉ có khoảng 500 MB database **cho cả dự án**, tức chưa đủ 0.5 GB cho một người dùng hết hạn mức. Khi có người dùng thật phải lên gói Pro ($25/tháng, kiểm tra hạn mức hiện tại).
- Gemini từ 1/1/2027: $1.50 / $7.50 mỗi 1M token vào/ra. Ước tính thô ~$0.01 mỗi lượt có ảnh: một người free dùng hết lượt ~$1.5/tháng; một người pro ~$3/tháng. KL-31 đo lại.
- Gói miễn phí của Gemini cho phép Google dùng nội dung để cải thiện sản phẩm → người dùng thật thì bật trả phí.

## Quyết định thiết kế (lười có chủ đích)
| Chủ đề | Quyết định | Khi nào nâng cấp |
|---|---|---|
| State, điều hướng | `setState`/`StreamBuilder`, `Navigator.push` | Riverpod khi state chia sẻ nhiều |
| Offline | Không. Chỉ OCR chạy được khi mất mạng | Thêm cache khi người dùng cần |
| Dữ liệu | Một bảng `notes` có cột `type` | |
| Ảnh | Không lưu; chỉ dùng tạm để lấy chữ. Cột `notes.image_path` để trống | Khi người dùng cần xem lại ảnh gốc |
| Tìm kiếm | `unaccent` trong Postgres | Index `pg_trgm` khi chậm |
| Trợ lý | Chat theo một ghi chú, không tool | Tìm trong thư viện khi cần |
| Streaming | Không | Khi người dùng thấy chờ lâu |
| Công thức | Markdown + LaTeX, hoá không dùng `\ce{}` | |
| Giới hạn | Kiểm ở máy chủ, không tin app | |

## Cấu trúc thư mục
```
src/            project Flutter: lib/{core,db,features/…}, integration_test/, test_assets/
tests/          test unit/widget, chia theo module giống src/lib
supabase/       migrations, tests (SQL), functions  (tạo ở KL-02)
docs/spec/      yêu cầu            docs/plan/   kế hoạch        docs/report/  report ticket
.claude/        quyền, rules, agents, skills
AGENTS.md       quy tắc chung cho agent
```

## Bảng ticket
| Ngày | A (Khang) | B (Cương) |
|---|---|---|
| [1](day-01.md) | KL-01 Khởi tạo project Flutter ✅ | KL-02 Supabase: bảng và phân quyền |
| [2](day-02.md) | KL-03 Đăng nhập Google | KL-04 Danh sách và chi tiết |
| [3](day-03.md) | KL-05 Chụp / chọn ảnh + chọn tác vụ | KL-06 Tìm kiếm không dấu trên Postgres |
| [4](day-04.md) | KL-07 OCR ra danh sách dòng + bbox | KL-08 Màn tìm kiếm |
| [5](day-05.md) | KL-09 Màn chọn dòng trên ảnh | KL-10 Tag |
| [6](day-06.md) | KL-11 Màn sửa nội dung | KL-12 Lọc theo loại / tag / sách / tác giả |
| [7](day-07.md) | KL-13 Form nguồn + lưu trọn luồng | KL-14 Hiển thị Markdown + LaTeX |
| [8](day-08.md) | KL-15 Edge Function `ai` gọi Gemini + LlmClient | KL-16 Giới hạn lượt AI mỗi ngày |
| [9](day-09.md) | KL-17 Đọc công thức từ ảnh | KL-18 Chat với trợ lý |
| [10](day-10.md) | KL-19 Giải đề → bài "đề + đáp án" | KL-20 Lưu câu trả lời từ chat |
| [11](day-11.md) | KL-21 Quét mã vạch ISBN | KL-22 Tra sách theo ISBN |
| [12](day-12.md) | KL-23 Cắt / nắn thẳng ảnh | KL-24 Copy nhanh + chia sẻ |
| [13](day-13.md) | KL-25 Sửa / xoá, quản lý sách | KL-26 Xuất Markdown / CSV |
| [14](day-14.md) | KL-27 Giới hạn dung lượng mỗi người | KL-28 Màn tài khoản, nâng cấp, xoá tài khoản |
| [15](day-15.md) | KL-29 Thanh toán trong app (Google Play Billing) | KL-30 Máy chủ xác minh giao dịch |
| [16](day-16.md) | KL-31 Thử ảnh thật, đo chất lượng và chi phí | KL-32 Build release + README + chính sách riêng tư |

## Phụ thuộc chính
- KL-02 → 03, 04, 06, 16. KL-05 → 07 → 09 → 11 → 13.
- KL-15 → 17, 18; KL-16 ghép vào function của KL-15. KL-17 → 19. KL-18 → 20.
- KL-27 → 28 → 29 → 30.

## Việc làm sớm ngoài code
Tài khoản Supabase, API key Gemini, OAuth client Google, **tài khoản Google Play Developer** (xét duyệt lâu; tài khoản cá nhân mới còn phải thử nghiệm kín một thời gian trước khi phát hành công khai).

## Cắt khỏi đợt này
Web, iOS, ảnh trích dẫn, gợi ý tag bằng AI, offline, widget, xuất Notion/PDF, gộp nhiều trang, chat giọng nói.

Nếu hết thời gian đồ án: bỏ KL-29, KL-30 (đổi gói bằng tay) là vẫn demo đủ.

## Quy trình mỗi ticket
1. Tạo branch `KL-xx` từ `main`, rồi làm theo Spec/Pipeline trong file ngày.
2. Chạy phần **Test**; `flutter analyze` sạch. Test tự động không gọi Gemini hay Play thật.
3. Viết `docs/report/KL-xx.md` theo [mẫu](../report/TEMPLATE.md).
4. Commit riêng: `KL-xx : <tên>`, push branch, mở PR vào `main` để người còn lại duyệt.

Lưu ý từ KL-01: import `package:material_ui/material_ui.dart`; thêm gói bằng `flutter pub add`. `drift`, `drift_flutter`, `drift_dev`, `build_runner` không còn dùng → gỡ ở KL-04.
