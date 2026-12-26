---
paths:
  - "supabase/**"
---
# Quy ước Supabase
- Đổi schema chỉ qua file migration; không sửa migration đã đẩy lên máy chủ.
- Bảng mới phải bật RLS và có test pgTAP trong `supabase/tests/`.
- Giới hạn lượt và dung lượng kiểm ở máy chủ, không tin app.
- Khoá lấy từ biến môi trường; system prompt nằm trong Edge Function.
