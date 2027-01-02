# Ngày 1 — Nền móng

## KL-01 (A) Khởi tạo project Flutter — ✅ XONG

Xem [report/KL-01.md](../report/KL-01.md). Còn nợ: chạy `flutter run` trên emulator/máy Android (làm trước KL-03).

## KL-02 (B) Supabase: bảng và phân quyền — ✅ XONG

- **Cần có:** tài khoản Supabase; Supabase CLI + Docker Desktop (để chạy và test trên máy).
- **Tài liệu:** https://supabase.com/docs/guides/local-development · https://supabase.com/docs/guides/database/postgres/row-level-security · https://supabase.com/docs/guides/local-development/testing/overview
- **Spec:**
  - `supabase init`; mọi thay đổi DB nằm trong `supabase/migrations/` (không bấm tay trên web).
  - Bảng (mọi bảng dữ liệu có `user_id` mặc định `auth.uid()`):
    - `profiles(id = auth.users.id, plan 'free'|'pro', plan_expires_at?)` — tự tạo khi có user mới (trigger).
    - `plan_limits(plan, daily_ai, storage_bytes)`: `free` = 5 lượt, 0.5 GB; `pro` = 10 lượt, 5 GB.
    - `books(id, user_id, title, author, isbn?, cover_url?)`
    - `notes(id, user_id, type, title?, content, answer?, book_id?, page?, image_path?, created_at, updated_at)`; `type`: `quote` | `note` (`formula`, `problem` còn trong schema nhưng không dùng).
    - `tags(id, user_id, name)`, `note_tags(note_id, tag_id)`, `messages(id, note_id, user_id, role, content, created_at)`; xoá note thì cascade.
  - **RLS bật trên mọi bảng:** mỗi người chỉ đọc/ghi dòng của mình; `profiles` chỉ được **đọc** (người dùng không tự đổi `plan`); `plan_limits` chỉ đọc.
  - `note_tags`, `messages`, `notes.book_id` phải trỏ tới dữ liệu của chính người đó.
- **Pipeline:** viết migration → `supabase db reset` → `supabase test db`.
- **Test:** (`supabase/tests/rls_test.sql`, pgTAP) user A không đọc/sửa/xoá được dữ liệu của B; A không gắn tag/tin nhắn vào note của B; A không đổi được `plan`; chưa đăng nhập không đọc được gì; xoá note kéo theo `note_tags`, `messages`.
- **Code tại:** `supabase/migrations/`, `supabase/tests/`.
- **Branch & PR:** làm trên branch `KL-02` (tạo từ `main`); xong thì mở PR vào `main` để duyệt.
- **Report:** `docs/report/KL-02.md`
