# KL-02 — Nghiệm thu database local

Chạy từ thư mục gốc bằng Supabase CLI và Docker. Dùng một bản local mới có thể dựng lại. Lệnh reset xóa dữ liệu database local.

```sh
docker version
supabase --version
supabase start
supabase db reset --local
supabase test db
```

Để xác nhận tính tái lập, lặp hai lệnh cuối. Đối chiếu seed, trigger, policy và output với [bộ case KL-02](docs/test/KL-02/rls_test.md). Lưu số assertion, lỗi, skip và exit code trong [báo cáo KL-02](docs/report/KL-02.md). Chỉ lưu log test đã loại thông tin xác thực.

Sau khi ghép KL-06, cùng lệnh chạy thêm bộ test tìm kiếm. Đối chiếu kết quả theo từng file vì tổng số assertion tăng theo số ticket đã ghép.
