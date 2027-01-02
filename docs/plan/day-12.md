# Ngày 12 — Màn duyệt, sửa và xoá

## KL-23 (A) Màn gửi đóng góp và màn duyệt

- **Cần có:** KL-22, KL-13.
- **Spec:**
  - Nút **Đóng góp cho kho chung**: xem đúng phần sẽ gửi rồi xác nhận; hiện trạng thái, lý do, **Rút đề nghị**.
  - Màn duyệt (chỉ biên tập viên thấy): bản gửi, câu gần giống, cảnh báo, các quyết định; duyệt cả bản dịch nháp của kho.
- **Pipeline:** `SubmissionRepository` → màn hình → RPC.
- **Test:** widget: chưa xác nhận thì không gửi; bị từ chối hiện lý do; người thường không thấy lối vào màn duyệt.
- **Code tại:** `src/lib/features/contribute/`, `tests/contribute/`.
- **Branch & PR:** làm trên branch `KL-23` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-23.md`

## KL-24 (B) Sửa, xoá, bản riêng, copy, báo sai

- **Cần có:** KL-13, KL-22.
- **Tài liệu:** https://api.flutter.dev/flutter/services/Clipboard-class.html
- **Spec:**
  - Sửa: dùng lại màn của KL-11 và form KL-13. Câu chung thì hỏi **Tạo bản riêng** hoặc **Báo sai**.
  - Xoá có xác nhận; chỉ gỡ bản lưu của mình, không đụng câu chung.
  - `formatNote`: `“câu”` + `— Tác giả, Sách, tr. N` (thiếu phần nào bỏ phần đó). Nút copy ở danh sách và chi tiết.
  - **Báo sai** (câu chung, bản dịch, câu đố mơ hồ) vào hàng chờ riêng của biên tập viên.
- **Pipeline:** chi tiết → sửa / xoá / copy / báo.
- **Test:** unit: `formatNote` thiếu nguồn không để dấu treo. pgTAP: xoá bản lưu giữ câu chung và bản lưu của người khác; tạo bản riêng giữ tag. Widget: copy đúng text.
- **Code tại:** `src/lib/features/library/`, `src/lib/features/share/format_note.dart`, `supabase/migrations/`.
- **Branch & PR:** làm trên branch `KL-24` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-24.md`
