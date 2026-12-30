# Ngày 11 — ISBN

## KL-21 (A) Quét mã vạch ISBN

- **Cần có:** KL-13.
- **Tài liệu:** https://pub.dev/packages/google_mlkit_barcode_scanning
- **Spec:**
  - Nút "Quét ISBN": **chụp một ảnh** mã vạch bằng `image_picker` → `BarcodeScanner(formats: [ean13])`. Không làm màn quét trực tiếp, không thêm gói `camera`.
  - `bool isValidIsbn13(String)`: bắt đầu `978`/`979`, đúng checksum.
  - Không đọc được → "Chụp lại" hoặc nhập tay.
- **Pipeline:** ảnh → `processImage` → lọc `isValidIsbn13` → trả ISBN về form.
- **Test (`tests/books/isbn_test.dart`):** `9780306406157` hợp lệ; đổi 1 số, 12 số, có chữ → không. Thủ công: quét bìa sau một cuốn sách.
- **Code tại:** `src/lib/features/books/isbn.dart`, `src/lib/features/editor/save_form_page.dart`.
- **Branch & PR:** làm trên branch `KL-21` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-21.md`

## KL-22 (B) Tra sách theo ISBN

- **Cần có:** KL-02, mạng.
- **Tài liệu:** https://openlibrary.org/dev/docs/api/books · https://developers.google.com/books/docs/v1/using
- **Spec:**
  - `Future<BookInfo?> lookupIsbn(String isbn)`: người dùng đã có sách mang ISBN đó thì dùng; không thì Open Library, rỗng thì Google Books.
  - Timeout 8 giây; lỗi → `null`, form hiện "Không tìm thấy, bạn nhập tay nhé".
  - Chỉ gửi ISBN. Điền tên + tác giả, người dùng sửa được.
- **Pipeline:** ISBN → cache → Open Library → Google Books → form.
- **Test (`tests/books/lookup_test.dart`, `MockClient`):** nguồn 1 ra; nguồn 1 rỗng → nguồn 2; cả hai rỗng, timeout, 500 → `null`; có trong DB → 0 request.
- **Code tại:** `src/lib/features/books/lookup.dart`, `tests/books/lookup_test.dart`.
- **Branch & PR:** làm trên branch `KL-22` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-22.md`
