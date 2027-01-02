# join_lines_test (KL-11)
Hàm được test: `src/lib/features/editor/join_lines.dart:joinLines` — nối dòng trên trang thành câu.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | câu đang dở, dòng sau chữ thường | `["Học", "tập suốt đời"]` | `"Học tập suốt đời"` |
| 2 | từ bị ngắt đôi | `["bất-", "tận"]` | `"bấttận"` |
| 3 | dấu phẩy, dấu chấm phẩy | `["Học,", "Hỏi;", "Hiểu"]` | `"Học, Hỏi; Hiểu"` |
| 4 | hết câu | `["Xong rồi.", "Câu mới"]` | `"Xong rồi.\nCâu mới"` |
| 5 | hết câu, dòng sau chữ thường | `["Thật ư?", "thật"]` | `"Thật ư?\nthật"` |
| 6 | không dấu, dòng sau chữ hoa hoặc số | `["Chương một", "Mở đầu", "2026"]` | 3 dòng giữ nguyên |
| 7 | chữ thường có dấu tiếng Việt | `["Đi một ngày", "đàng"]` | `"Đi một ngày đàng"` |
| 8 | biên: khoảng trắng và dòng rỗng | `["  Một ", "   ", "hai"]` | `"Một hai"` |
| 9 | biên: một dòng, và rỗng | `["Một"]`; `[]` | `"Một"`; `""` |
