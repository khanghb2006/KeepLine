# Ngày 3 — Ảnh và tìm kiếm

## KL-05 (A) Chụp / chọn ảnh + chọn tác vụ — ✅ XONG

- **Cần có:** KL-01; máy hoặc emulator Android.
- **Tài liệu:** https://pub.dev/packages/image_picker
- **Spec:**
  - FAB trên Home mở bottom sheet: "Chụp ảnh", "Chọn từ thư viện".
  - `ImagePicker.pickImage(source, maxWidth: 2048, maxHeight: 2048, imageQuality: 90)`; trả path hoặc `null` nếu huỷ. Giới hạn 2048 px đủ cho OCR và giữ ảnh nhẹ khi gửi AI.
  - Sau khi có ảnh: màn xem ảnh với 3 nút **Lấy chữ**, **Đọc công thức**, **Giải đề**. Ticket này để placeholder, lần lượt được nối ở KL-07, KL-17, KL-19.
  - iOS: thêm `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`. Android: không tự khai báo quyền `CAMERA` (image_picker không cần).
  - Từ chối quyền / lỗi camera → SnackBar, không crash.
- **Pipeline:** Home → bottom sheet → `pickImage` → `PhotoActionPage(path)`.
- **Test:** thủ công: chụp OK, chọn thư viện OK, huỷ không lỗi. Widget test: bấm FAB thấy 2 lựa chọn; `PhotoActionPage` có đủ 3 nút.
- **Code tại:** `src/lib/features/capture/capture_sheet.dart`, `photo_action_page.dart`, `src/ios/Runner/Info.plist`.
- **Branch & PR:** làm trên branch `KL-05` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-05.md`

## KL-06 (B) Tìm kiếm không dấu trên Postgres

- **Cần có:** KL-02.
- **Tài liệu:** https://www.postgresql.org/docs/current/unaccent.html · https://supabase.com/docs/guides/database/functions
- **Spec:**
  - Bật extension `unaccent`. Hàm SQL `search_notes(q)` trả về ghi chú khớp `title`, `content`, `answer`, tên sách, tác giả; bỏ dấu và không phân biệt hoa/thường ở cả hai phía; mỗi từ trong `q` đều phải khớp.
  - Hàm chạy theo quyền người gọi (`security invoker`) để RLS vẫn áp dụng.
  - Escape `%`, `_`. Thêm `searchNotes(q)` vào `NoteRepository`.
  - `-- ponytail: quét toàn bộ ghi chú của một người; thêm cột đã bỏ dấu + index pg_trgm khi chậm`.
- **Pipeline:** query → `rpc('search_notes')` → danh sách.
- **Test:** (pgTAP) "nghi luan" và "nghị" ra "Nghị luận xã hội"; "duong di" ra "Đường đi"; chữ chỉ có trong `answer` vẫn ra; "100%" không lỗi; không thấy ghi chú của người khác.
- **Code tại:** `supabase/migrations/`, `supabase/tests/search_test.sql`, `src/lib/db/notes_repo.dart`.
- **Branch & PR:** làm trên branch `KL-06` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-06.md`

---

**Cập nhật 02/01/2027:** KL-05 đã xong; hai nút "Đọc công thức" và "Giải đề" được gỡ ở KL-09. KL-06 chờ merge; KL-12 sẽ mở rộng `search_notes` để tìm cả câu chung.
