# Ngày 4 — OCR

## KL-07 (A) OCR ra danh sách dòng + bbox — ✅ XONG

- **Cần có:** KL-05.
- **Tài liệu:** https://pub.dev/packages/google_mlkit_text_recognition · https://developers.google.com/ml-kit/vision/text-recognition/v2
- **Spec:**
  - `Future<List<OcrLine>> recognize(String path)`; `OcrLine{ String text; Rect box; }`.
  - `TextRecognizer(script: TextRecognitionScript.latin)` (đọc được dấu tiếng Việt). Duyệt `blocks → lines`, sắp trên xuống, trái sang phải. `box` theo pixel ảnh gốc.
  - Gọi `recognizer.close()` sau khi xong.
  - Không có chữ → danh sách rỗng; màn hình hiện "Không thấy chữ trong ảnh".
  - Nối vào nút **Lấy chữ** của KL-05.
- **Pipeline:** path → `InputImage.fromFilePath` → `processImage` → map → sort.
- **Test:** unit test sort/map bằng dữ liệu giả; integration test trên máy thật với `test_assets/sample_vi_1.jpg`: ≥ 1 dòng và chứa một từ có dấu biết trước.
- **Code tại:** `src/lib/features/ocr/ocr_service.dart`, `src/test_assets/`, `src/integration_test/ocr_test.dart`.
- **Branch & PR:** làm trên branch `KL-07` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-07.md`

## KL-08 (B) Màn tìm kiếm — ✅ ĐÃ MERGE

- **Cần có:** KL-06, KL-04.
- **Tài liệu:** https://api.flutter.dev/flutter/material/SearchBar-class.html
- **Spec:**
  - Ô tìm ở đầu Home, debounce 250 ms. Xoá ô → danh sách đầy đủ.
  - Không có kết quả → "Không tìm thấy".
- **Pipeline:** `TextField` → `Timer` → đổi stream (`q.isEmpty ? watchNotes() : searchNotes(q)`).
- **Test:** widget test 3 ghi chú: `"nghi luan"` còn 1; `"zzz"` hiện "Không tìm thấy"; xoá ô còn 3.
- **Code tại:** `src/lib/features/search/search_bar.dart`, `tests/search/search_bar_test.dart`.
- **Branch & PR:** làm trên branch `KL-08` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-08.md`

---

**PR #13 đã ghép KL-08 vào main.** Thử bàn phím tiếng Việt trên máy thật còn mở. KL-16 bổ sung hai phạm vi tìm và các bộ lọc.
