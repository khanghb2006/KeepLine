# Ngày 3 — Ảnh và tìm kiếm

## KL-05 (A) Chụp / chọn ảnh + chọn tác vụ — ✅ XONG

- **Cần có:** KL-01; máy hoặc emulator Android.
- **Tài liệu:** https://pub.dev/packages/image_picker
- **Spec:**
  - FAB trên Home mở bottom sheet: "Chụp ảnh", "Chọn từ thư viện".
  - `ImagePicker.pickImage(source, maxWidth: 2048, maxHeight: 2048, imageQuality: 90)`; trả path hoặc `null` nếu huỷ. Giới hạn 2048 px đủ cho OCR.
  - Sau khi có ảnh: màn xem ảnh với nút **Lấy chữ**, được nối ở KL-07.
  - iOS: thêm `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`. Android: không tự khai báo quyền `CAMERA` (image_picker không cần).
  - Từ chối quyền / lỗi camera → SnackBar, không crash.
- **Pipeline:** Home → bottom sheet → `pickImage` → `PhotoActionPage(path)`.
- **Test:** thủ công: chụp OK, chọn thư viện OK, huỷ không lỗi. Widget test: bấm FAB thấy 2 lựa chọn; `PhotoActionPage` có nút Lấy chữ.
- **Code tại:** `src/lib/features/capture/capture_sheet.dart`, `photo_action_page.dart`, `src/ios/Runner/Info.plist`.
- **Branch & PR:** làm trên branch `KL-05` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-05.md`

## KL-06 (B) Tìm kiếm không dấu trên Postgres — ✅ ĐÃ MERGE

- **Cần có:** KL-02.
- **Tài liệu:** https://www.postgresql.org/docs/current/unaccent.html · https://supabase.com/docs/guides/database/functions
- **Spec:**
  - Dùng `unaccent` trong `search_notes(q)`. Tìm theo tiêu đề, nội dung, tên sách và tác giả. Mỗi từ phải khớp ít nhất một trường, bỏ dấu và không phân biệt hoa/thường.
  - Hàm chạy theo quyền người gọi (`security invoker`) để RLS vẫn áp dụng.
  - So khớp chuỗi con bằng `strpos` để `%` và `_` là ký tự thường. Gọi qua `NoteRepository.searchNotes(q)`.
  - `-- ponytail: quét toàn bộ ghi chú của một người; thêm cột đã bỏ dấu + index pg_trgm khi chậm`.
- **Pipeline:** query → `rpc('search_notes')` → danh sách.
- **Test:** pgTAP: tìm không dấu, ký tự đặc biệt, không thấy dữ liệu người khác. Từ chỉ có trong đáp án cũ không tạo kết quả. Xem [case 3a và 3b](../test/KL-06/search_test.md).
- **Code tại:** `supabase/migrations/`, `supabase/tests/search_test.sql`, `src/lib/db/notes_repo.dart`.
- **Branch & PR:** làm trên branch `KL-06` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-06.md`

---

**PR #13 đã ghép KL-06 vào main.** [Hiệu chỉnh KL-06](../spec/KL-06.md) loại trường đáp án cũ bằng migration bổ sung. KL-12 mở rộng tìm chữ và tác giả của câu chung đã lưu. KL-16 bổ sung phạm vi và bộ lọc.
