# ocr_test (KL-07)
Hàm được test: `src/lib/features/ocr/ocr_service.dart:recognize` — đọc chữ trong ảnh bằng ML Kit.

Integration test (`src/integration_test/ocr_test.dart`), chạy tay trên máy Android thật, không chạy trong CI.

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | bình thường | `test_assets/sample_vi_1.jpg` chép ra file tạm | ≥ 1 dòng, có từ tiếng Việt có dấu đã biết |
