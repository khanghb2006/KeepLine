# Sổ Câu Hay (QuoteShelf)

App Android: chụp ảnh → lấy chữ, đọc công thức hoặc giải đề bằng AI → lưu, tìm và dùng lại.
Flutter + Supabase + Gemini. **Người mới (hoặc agent) đọc file này trước.**

## 1. Đọc theo thứ tự
1. [docs/spec/draft.md](docs/spec/draft.md) — app làm gì
2. [docs/plan/PLAN.md](docs/plan/PLAN.md) — công cụ, quyết định, danh sách ticket
3. [AGENTS.md](AGENTS.md) — quy tắc làm việc, code, test
4. [docs/report/](docs/report/) — những ticket đã xong

## 2. Ai làm gì
Mỗi ngày có 2 ticket trong `docs/plan/day-XX.md`:

| Ticket | Người làm | Nhãn trong plan |
|---|---|---|
| Ticket đầu (số lẻ: KL-01, 03, 05…) | **Khang** | A |
| Ticket thứ hai (số chẵn: KL-02, 04, 06…) | **Cương** | B |

Muốn đổi hoặc làm hộ ticket của người kia thì nhắn nhau trước.

## 3. Cài đặt lần đầu
- Flutter 3.50.1 trở lên, Android Studio, JDK 17, điện thoại Android hoặc máy ảo.
- Docker Desktop và [Supabase CLI](https://supabase.com/docs/guides/local-development) (từ KL-02).

```powershell
git clone https://github.com/khanghb2006/QuoteShelf.git
cd QuoteShelf
copy .env.example .env      # điền giá trị, hỏi Khang
cd src
flutter pub get
flutter run --dart-define-from-file=../.env
```

Không gửi khoá qua Git. API key Gemini để trong `supabase/functions/.env` (từ KL-15).

## 4. Làm một ticket
1. `git switch main; git pull`, rồi `git switch -c KL-xx`.
2. Kiểm tra mục **Cần có** của ticket: ticket phụ thuộc đã vào `main` chưa.
3. Dùng Claude Code: gõ `/ticket KL-xx`. Làm tay thì theo đúng các bước dưới.
   - Viết `docs/spec/KL-xx.md` → người làm ticket duyệt → code.
   - Viết test case vào `docs/test/KL-xx/` → duyệt → viết test.
   - Viết `docs/report/KL-xx.md`.
4. Commit `KL-xx : <tên>`, push, mở pull request. CI xanh và người còn lại duyệt rồi mới merge.

CI ([ci.yml](.github/workflows/ci.yml)) chạy trên mọi PR vào `main`: job `flutter` (analyze, test, build APK debug — tải được ở trang lượt chạy) và job `database` (migrations, test RLS).

Agent khác Claude Code: đọc `AGENTS.md` và `.claude/skills/ticket/SKILL.md`.

## 5. Thư mục
```
src/       project Flutter        tests/     test unit/widget
docs/      spec, plan, report     supabase/  database và Edge Functions (tạo ở KL-02)
.claude/   quyền, rules, agents, skills
```
`.claude/settings.local.json` là của riêng từng người, không commit.
