# Ngày 7 — Lưu câu và khám phá kho

> Lô câu đầu tiên phải có trước KL-14; cả nhóm chuẩn bị từ sớm.

## KL-13 (A) Nhập / dán, nguồn, lưu trọn luồng

- **Cần có:** KL-11, KL-10, KL-12.
- **Tài liệu:** https://supabase.com/docs/guides/database/functions
- **Spec:**
  - Nút **+** trên Home: **Chụp ảnh**, **Chọn từ thư viện**, **Nhập tay**, **Dán** (clipboard).
  - Form: tiêu đề, sách (gợi ý từ sách đã lưu), tác giả, trang, cảm nghĩ, `TagPicker`; không bắt buộc.
  - Trước khi lưu, đối chiếu kho bằng bản chuẩn hoá (giữ dấu). Trùng thì cho xem hai bản và chọn **Lưu theo kho** hoặc **Giữ bản riêng**.
  - Mặc định lưu riêng. **Không lưu ảnh** (`image_path` để trống).
  - KL-11 đã làm màn **Lưu vào đâu** (tạo mới / thêm vào mục cũ). Ở đây chỉ bổ sung: mục lưu từ kho thì thêm vào `personal_comment`.
  - "Lưu" gọi một hàm SQL `save_note` (sách + ghi chú + tag trong một transaction). Lỗi thì giữ nguyên form.
- **Pipeline:** chữ → `find_matching_quote` → (chọn) → `save_note` hoặc `save_quote` → SnackBar "Đã lưu".
- **Test:** pgTAP: lỗi giữa chừng không để lại dữ liệu; 2 ghi chú cùng sách → 1 dòng `books`; "ma" và "má" không bị coi là trùng. Widget: trùng thì hiện hai lựa chọn; thêm vào mục lưu từ kho giữ nguyên câu gốc. Integration: cả luồng với ảnh mẫu.
- **Code tại:** `src/lib/features/editor/save_form_page.dart`, `src/lib/features/capture/`, `src/lib/db/notes_repo.dart`, `supabase/migrations/`, `src/integration_test/full_flow_test.dart`.
- **Branch & PR:** làm trên branch `KL-13` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-13.md`

## KL-14 (B) Nhập kho mẫu + màn Khám phá

- **Cần có:** KL-12; lô câu đã có nguồn và quyền sử dụng.
- **Tài liệu:** https://supabase.com/docs/guides/database/functions
- **Spec:**
  - Script nhập lô từ CSV (chạy bằng quyền quản trị, ngoài app): mã lô, báo số dòng hợp lệ / trùng / thiếu nguồn; chạy lại cùng lô không tạo trùng.
  - Dòng thiếu nguồn hoặc quyền thì không phát hành.
  - Màn **Khám phá**: danh sách câu đã phát hành, phân trang 30, lọc theo chủ đề; nút **Lưu**; câu đã lưu có dấu.
- **Pipeline:** CSV → script → `quotes`; app → truy vấn kho → `save_quote`.
- **Test:** script: nhập lại cùng lô không đổi số dòng; dòng thiếu nguồn bị báo. Widget: lưu xong hiện "Đã lưu"; kho rỗng và lỗi mạng có thông báo.
- **Code tại:** `supabase/seed/`, `src/lib/features/catalog/`, `tests/catalog/`.
- **Branch & PR:** làm trên branch `KL-14` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-14.md`
