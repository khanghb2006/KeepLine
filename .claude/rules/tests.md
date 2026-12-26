---
paths:
  - "tests/**"
  - "src/integration_test/**"
---
# Quy ước test
- Trước khi viết test: làm theo mục "Trước khi viết test" trong `AGENTS.md` (viết case vào `docs/test/`, chờ duyệt).
- `tests/<module>/<tên_file>_test.dart`, ứng với `src/lib/.../<tên_file>.dart`.
- Chạy: `cd tests && flutter test .`.
- Dùng bản giả cho Supabase, Gemini, Play; không gọi mạng thật.
- Test cần máy Android đặt ở `src/integration_test/`.
