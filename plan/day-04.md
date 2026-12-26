# Ngày 4 — OCR

## QS-07 (A) OCR ra danh sách dòng + bbox

- **Cần có:** QS-05.
- **Tài liệu:** https://pub.dev/packages/google_mlkit_text_recognition · https://developers.google.com/ml-kit/vision/text-recognition/v2
- **Spec:**
  - `Future<List<OcrLine>> recognize(String path)`; `OcrLine{ String text; Rect box; }`.
  - `TextRecognizer(script: TextRecognitionScript.latin)` (đọc được dấu tiếng Việt). Duyệt `blocks → lines`, sắp trên xuống, trái sang phải. `box` theo pixel ảnh gốc.
  - Gọi `recognizer.close()` sau khi xong.
  - Không có chữ → danh sách rỗng; màn hình hiện "Không thấy chữ trong ảnh".
  - Nối vào nút **Lấy chữ** của QS-05.
- **Pipeline:** path → `InputImage.fromFilePath` → `processImage` → map → sort.
- **Test:** unit test sort/map bằng dữ liệu giả; integration test trên máy thật với `test_assets/sample_vi_1.jpg`: ≥ 1 dòng và chứa một từ có dấu biết trước.
- **Code tại:** `app/lib/features/ocr/ocr_service.dart`, `app/test_assets/`, `app/integration_test/ocr_test.dart`.
- **Report:** `report/QS-07.md`

## QS-08 (B) Màn tìm kiếm

- **Cần có:** QS-06, QS-04.
- **Tài liệu:** https://api.flutter.dev/flutter/material/SearchBar-class.html
- **Spec:**
  - Ô tìm ở đầu Home, debounce 250 ms. Xoá ô → danh sách đầy đủ.
  - Không có kết quả → "Không tìm thấy".
- **Pipeline:** `TextField` → `Timer` → đổi stream (`q.isEmpty ? watchNotes() : searchNotes(q)`).
- **Test:** widget test 3 ghi chú: `"nghi luan"` còn 1; `"zzz"` hiện "Không tìm thấy"; xoá ô còn 3.
- **Code tại:** `app/lib/features/search/search_bar.dart`, `app/test/search/search_bar_test.dart`.
- **Report:** `report/QS-08.md`
