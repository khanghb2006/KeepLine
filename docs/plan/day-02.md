# Ngày 2 — Đăng nhập và dữ liệu

## KL-03 (A) Đăng nhập Google — ✅ XONG

- **Cần có:** KL-02; một project Google Cloud (OAuth client).
- **Tài liệu:** https://supabase.com/docs/guides/auth/social-login/auth-google · https://pub.dev/packages/supabase_flutter · https://pub.dev/packages/google_sign_in
- **Spec:**
  - `flutter pub add supabase_flutter google_sign_in`.
  - Chưa đăng nhập → màn đăng nhập có nút "Đăng nhập bằng Google"; đăng nhập rồi → Home. Có nút đăng xuất.
  - Đăng nhập bằng `signInWithIdToken`; phiên được giữ khi mở lại app.
  - URL và anon key truyền bằng `--dart-define-from-file=../.env` (không commit `.env`, mẫu là `.env.example`). **Không** đưa `service_role` key vào app.
- **Pipeline:** Google Sign-In → ID token → Supabase Auth → Home.
- **Test:** thủ công: đăng nhập, tắt mở app vẫn còn phiên, đăng xuất, huỷ giữa chừng không lỗi. Widget test với auth giả: đúng màn theo trạng thái.
- **Code tại:** `src/lib/features/auth/`, `src/lib/main.dart`, `.env.example`.
- **Branch & PR:** làm trên branch `KL-03` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-03.md`

## KL-04 (B) Danh sách và chi tiết — ✅ XONG

- **Cần có:** KL-02. (Chưa có đăng nhập thì dùng user thử trên Supabase local.)
- **Tài liệu:** https://supabase.com/docs/reference/dart/select · https://supabase.com/docs/reference/dart/stream
- **Spec:**
  - `NoteRepository` gói mọi lệnh Supabase: `watchNotes`, `getNote`, `addNote`, `updateNote`, `deleteNote`, `addTag`, `setNoteTags`, `upsertBook`. Widget test dùng bản giả `implements NoteRepository`.
  - Home: icon theo `type`, `title` hoặc `content` (tối đa 3 dòng), sách/tác giả. Trống → "Chưa có gì. Bấm + để chụp".
  - Chi tiết: tiêu đề nếu có, nội dung, sách/tác giả, trang và ngày lưu. Ghi chú cũ vẫn đọc được. App đã bỏ phần đáp án.
  - Tải 30 ghi chú một lần, cuộn tới cuối tải thêm.
  - Mất mạng → thông báo + nút Thử lại.
- **Pipeline:** `NoteRepository` → `StreamBuilder` → `ListView.builder` → `NoteDetailPage(noteId)`.
- **Test:** widget: rỗng; tiêu đề trống dùng nội dung; icon câu hay/ghi chú; chạm đúng ID thấy chi tiết và nguồn; lỗi mạng hiện Thử lại.
- **Code tại:** `src/lib/db/notes_repo.dart`, `src/lib/features/library/`, `tests/library/`.
- **Branch & PR:** làm trên branch `KL-04` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-04.md`
