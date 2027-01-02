# Ngày 5 — Chọn dòng và tag

## KL-09 (A) Màn chọn dòng trên ảnh

- **Cần có:** KL-07.
- **Tài liệu:** https://api.flutter.dev/flutter/widgets/CustomPaint-class.html · https://api.flutter.dev/flutter/widgets/GestureDetector-class.html
- **Spec:**
  - Ảnh `BoxFit.contain`, phủ mỗi dòng một hình chữ nhật bằng `CustomPaint`.
  - **Mặc định chọn tất cả.** Chạm → bật/tắt. Quẹt qua nhiều dòng → bật/tắt hàng loạt theo trạng thái dòng đầu tiên chạm.
  - Nút "Chọn tất cả / Bỏ hết". "Tiếp" tắt khi không có dòng nào.
  - Hàm quy đổi toạ độ ảnh → màn hình tách riêng, có test.
  - Thay bottom sheet tạm của KL-07. **Gỡ hai nút "Đọc công thức", "Giải đề"** và sửa test của KL-05.
  - Kết quả: `List<OcrLine>` đã chọn, giữ thứ tự → KL-11.
- **Pipeline:** `OcrLine[]` → `selected: Set<int>` → tap/drag → hit-test → "Tiếp".
- **Test:** unit `imageRectToScreen` (ảnh 1000×2000 trong khung 500×500); unit hit-test trong/ngoài; widget: 3 dòng được chọn sẵn → chạm dòng 2 → "Tiếp" trả dòng 1 và 3.
- **Code tại:** `src/lib/features/select/select_page.dart`, `geometry.dart`, `tests/select/geometry_test.dart`.
- **Branch & PR:** làm trên branch `KL-09` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-09.md`

## KL-10 (B) Tag

- **Cần có:** KL-02, KL-04; KL-06 và KL-08 đã merge.
- **Tài liệu:** https://api.flutter.dev/flutter/material/FilterChip-class.html
- **Spec:**
  - `TagPicker`: tag có sẵn là `FilterChip` (chọn nhiều); ô "Thêm tag mới", Enter để tạo và tự chọn.
  - Cắt khoảng trắng; trùng tên không phân biệt hoa/thường trong cùng một người (unique index `(user_id, lower(name))`); rỗng bỏ qua.
  - Migration mới sửa trigger tạo tài khoản: tag mặc định chỉ còn "động lực", "tình yêu", "nghị luận" (bỏ "toán", "hoá"). Không xoá tag của tài khoản đã có. Sửa test KL-02 theo.
- **Pipeline:** `watchTags()` → chips → `onChanged(Set<String>)` → `setNoteTags`.
- **Test:** pgTAP: "Động lực" và "động lực" không tạo hai tag; tài khoản mới có đúng 3 tag. Widget: tag mới được chọn; chọn 2 chip trả 2 id.
- **Code tại:** `src/lib/features/library/tag_picker.dart`, `src/lib/db/notes_repo.dart`, `supabase/migrations/`.
- **Branch & PR:** làm trên branch `KL-10` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-10.md`
