# Quy tắc chung cho agent — KeepLine

App Flutter + Supabase + Gemini. Yêu cầu: `docs/spec/draft.md`. Kế hoạch: `docs/plan/PLAN.md`.

## Bắt đầu
- Đọc `README.md` trước.
- Ticket đầu mỗi ngày (số lẻ, nhãn A) là của **Khang**; ticket thứ hai (số chẵn, nhãn B) là của **Cương**.
- Xem `git config user.name` để biết đang làm cho ai; không chắc thì hỏi. Không tự làm ticket của người kia.

## Thư mục
- `src/` — project Flutter. Chạy lệnh `flutter` từ đây.
- `tests/` — test unit/widget, chia theo module giống `src/lib/`.
- `supabase/` — migrations, test SQL, Edge Functions.
- `docs/` — `spec/` (`draft.md` và spec từng ticket), `plan/`, `report/`, `test/` (test case chờ duyệt).

## Lệnh
```
cd src
flutter pub get
flutter analyze
flutter run --dart-define-from-file=../.env

cd ../tests
flutter pub get
flutter analyze
flutter test .
```

## Quy trình
- Làm theo ticket trong `docs/plan/day-XX.md`; xong thì viết `docs/report/KL-xx.md`.
- Mỗi ticket một branch trùng mã ticket. Trước khi viết spec: `git switch main; git pull; git switch -c KL-xx`.
- Một ticket một commit: `KL-xx : <name in English>`.
- Ngôn ngữ: commit message và tiêu đề PR viết tiếng Anh; mô tả PR viết tiếng Việt.
- Code xong: commit, push branch, mở PR vào `main`; CI xanh thì merge được, không bắt buộc người còn lại duyệt. Không commit thẳng lên `main`.
- Không thêm dòng `Co-Authored-By` hay "Generated with …" vào commit message và mô tả PR.
- Không nói "xong" khi chưa chạy analyze và test.
- Viết ít code nhất đủ dùng; không thêm gói khi vài dòng làm được.

## Quy định code
- Abstract và clean: mỗi hàm/class một việc; tách UI, logic và truy cập dữ liệu; logic dùng từ hai chỗ trở lên thì tách ra dùng chung.
- Không tạo lớp trừu tượng chưa có chỗ dùng.
- Tên biến, hàm, class bằng tiếng Anh, đọc là hiểu.
- Comment bằng tiếng Anh, ngắn gọn, dễ hiểu: nói code làm gì ở class/hàm công khai và vì sao ở chỗ khó; không chép lại code.

## Trước khi viết code cho ticket
1. Đọc ticket trong `docs/plan/day-XX.md`, `docs/spec/draft.md` và code liên quan.
2. Viết `docs/spec/KL-xx.md`, ngắn (khoảng một trang), không chép lại ticket.
3. **Dừng lại, chờ người dùng duyệt** rồi mới viết code.
4. Khi code cần làm khác spec: sửa spec, hỏi lại, rồi mới làm tiếp.

Mẫu file:
```
# Spec KL-xx — <tên ticket>
- Branch: `KL-xx` (tạo từ `main`); xong thì mở PR để duyệt
- Mục tiêu: người dùng làm được gì
- File sẽ thêm / sửa
- Hàm, class chính: chữ ký và nhiệm vụ
- Dữ liệu và luồng xử lý
- Trường hợp lỗi
- Ngoài phạm vi
- Câu hỏi cần người dùng chốt
```

## Trước khi viết test
1. Đọc các hàm sẽ test, và nơi gọi chúng. Hàm chưa có thì đọc spec của ticket.
2. Viết `docs/test/<spec>/<tên test>.md`: `<spec>` là mã ticket (vd `KL-06`), `<tên test>` trùng tên file test (vd `search_test`).
3. **Dừng lại, chờ người dùng review và đồng ý** rồi mới viết code test.
4. Test viết đúng theo các case đã duyệt; cần thêm hay đổi case thì sửa file `.md` và báo lại.

Mẫu file:
```
# <tên test> (KL-xx)
Hàm được test: `file:hàm` — làm gì

| # | Trường hợp | Đầu vào / chuẩn bị | Kết quả mong đợi |
|---|---|---|---|
| 1 | bình thường | … | … |
```
Gồm trường hợp bình thường, biên, lỗi; thêm phân quyền nếu đụng đến dữ liệu người dùng.

## Sau mỗi task, báo cáo ngắn trong chat
- Đã làm gì, file nào đổi và vì sao
- Lệnh test đã chạy và output
- Chỗ tự quyết định hoặc làm khác spec
- Chỗ chưa làm hoặc chưa kiểm tra được
- File nên đọc kỹ nhất

## Được làm
Đọc và sửa file trong repo, chạy analyze, test, format.

## Phải hỏi trước
Commit, push, thêm gói, đổi schema trên Supabase thật, deploy, xoá file.

## Cấm
- Đọc, in hoặc commit `.env`, keystore, `key.properties`.
- Đưa `GEMINI_API_KEY` hoặc `service_role` key vào app.
- `git push --force`.
- Gọi Gemini hoặc Google Play thật trong test tự động.
