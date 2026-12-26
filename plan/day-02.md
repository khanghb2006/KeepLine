# Ngày 2 — Đăng nhập và dữ liệu

## QS-03 (A) Đăng nhập Google

- **Cần có:** QS-02; một project Google Cloud (OAuth client).
- **Tài liệu:** https://supabase.com/docs/guides/auth/social-login/auth-google · https://pub.dev/packages/supabase_flutter · https://pub.dev/packages/google_sign_in
- **Spec:**
  - `flutter pub add supabase_flutter google_sign_in`.
  - Chưa đăng nhập → màn đăng nhập có nút "Đăng nhập bằng Google"; đăng nhập rồi → Home. Có nút đăng xuất.
  - Đăng nhập bằng `signInWithIdToken`; phiên được giữ khi mở lại app.
  - URL và anon key truyền bằng `--dart-define-from-file=env.json` (không commit `env.json`, có `env.example.json`). **Không** đưa `service_role` key vào app.
- **Pipeline:** Google Sign-In → ID token → Supabase Auth → Home.
- **Test:** thủ công: đăng nhập, tắt mở app vẫn còn phiên, đăng xuất, huỷ giữa chừng không lỗi. Widget test với auth giả: đúng màn theo trạng thái.
- **Code tại:** `app/lib/features/auth/`, `app/lib/main.dart`, `app/env.example.json`.
- **Report:** `report/QS-03.md`

## QS-04 (B) Danh sách và chi tiết

- **Cần có:** QS-02. (Chưa có đăng nhập thì dùng user thử trên Supabase local.)
- **Tài liệu:** https://supabase.com/docs/reference/dart/select · https://supabase.com/docs/reference/dart/stream
- **Spec:**
  - `NoteRepository` gói mọi lệnh Supabase: `watchNotes`, `getNote`, `addNote`, `updateNote`, `deleteNote`, `addTag`, `setNoteTags`, `upsertBook`. Widget test dùng bản giả `implements NoteRepository`.
  - Home: icon theo `type`, `title` hoặc `content` (tối đa 3 dòng), sách/tác giả. Trống → "Chưa có gì. Bấm + để chụp".
  - Chi tiết: nội dung, đáp án (nếu `problem`), nguồn, trang, ngày lưu.
  - Tải 30 ghi chú một lần, cuộn tới cuối tải thêm.
  - Mất mạng → thông báo + nút Thử lại.
- **Pipeline:** `NoteRepository` → `StreamBuilder` → `ListView.builder` → `NoteDetailPage(noteId)`.
- **Test:** widget: rỗng; 1 ghi chú; chạm thấy chi tiết; `problem` hiện đáp án; lỗi mạng hiện Thử lại.
- **Code tại:** `app/lib/db/notes_repo.dart`, `app/lib/features/library/`, `app/test/library/`.
- **Report:** `report/QS-04.md`
