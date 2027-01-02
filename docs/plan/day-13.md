# Ngày 13 — Video và dung lượng

## KL-25 (A) Xuất MP4

- **Cần có:** KL-17; kết quả thử encoder của KL-15.
- **Tài liệu:** https://developer.android.com/reference/android/media/MediaCodec
- **Spec:**
  - Chuyển động: hiện dần, từng dòng, nền dịch nhẹ; xem thử trước khi xuất.
  - Video im lặng 6–12 giây, 24/30 fps, có tuỳ chọn 720p.
  - Sinh khung tới đâu mã hoá tới đó (không giữ hết khung trong RAM); tiến độ, huỷ, dọn file tạm.
- **Pipeline:** `QuoteDesign` + thời điểm → khung → encoder → file.
- **Test:** unit: số khung = thời lượng × fps; huỷ xoá file tạm. Thủ công: phát được trên máy yếu nhất và 2 app đích, ghi thời gian.
- **Code tại:** `src/lib/features/studio/`, `tests/studio/`.
- **Branch & PR:** làm trên branch `KL-25` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-25.md`

## KL-26 (B) Giới hạn dung lượng

- **Cần có:** KL-13, KL-22.
- **Tài liệu:** https://supabase.com/docs/guides/database/functions
- **Spec:**
  - `storage_used(uid)` = số byte chữ riêng trong `notes`, `private_translations`. Lưu theo ID gần như không tốn.
  - Vượt `plan_limits.storage_bytes`: chặn thao tác làm tăng dung lượng (trigger); vẫn đọc, xoá, xuất được.
- **Pipeline:** lưu → kiểm `storage_used` → cho phép hoặc lỗi `storage_full`.
- **Test:** pgTAP (hạ giới hạn còn vài KB): đầy thì không thêm được; vẫn đọc/xoá; xoá xong thêm lại được.
- **Code tại:** `supabase/migrations/`, `supabase/tests/storage_quota_test.sql`.
- **Branch & PR:** làm trên branch `KL-26` (tạo từ `main`); xong thì mở PR vào `main`.
- **Report:** `docs/report/KL-26.md`
