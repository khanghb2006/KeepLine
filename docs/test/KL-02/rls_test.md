# Đặc tả kiểm thử KL-02 — Database, RLS và tính toàn vẹn dữ liệu

- Phụ trách: B — Cương
- Trạng thái: Đã duyệt và viết pgTAP. [Báo cáo nghiệm thu](../../report/KL-02.md).
- Đầu vào: `docs/spec/KL-02.md`, `docs/plan/day-01.md`, `AGENTS.md`, migration nền tảng KL-02.
- Đầu ra: `supabase/tests/rls_test.sql` (pgTAP) và kết quả trong `docs/report/KL-02.md`.

## 1. Mục tiêu và môi trường

Xác minh đồng thời ba lớp: **quyền SQL (GRANT/REVOKE), Row Level Security và constraint**. Chỉ báo KL-02 đạt khi migration dựng được từ đầu trên Supabase local và tất cả test bắt buộc thực thi thành công.

- Công cụ: Supabase CLI, Docker đang chạy, PostgreSQL/pgTAP của Supabase local.
- Thư mục gốc: QuoteShelf; chỉ thử trên database local dùng cho phát triển. Không sử dụng project liên kết hoặc cơ sở dữ liệu thật.
- Các lệnh nghiệm thu: `supabase start`, `supabase db reset`, `supabase test db` (mặc định local; xác minh bằng CLI phiên bản cài đặt, có thể thêm `--local` nếu hỗ trợ). Không dùng `--linked` hoặc `--db-url` trỏ tới môi trường khác. Reset chỉ database local có thể tái tạo, không chạy khi còn dữ liệu local cần giữ. Nếu chưa có cấu hình thì thực hiện `supabase init` trước theo quy trình.
- Không thay đổi migration nhằm làm test pass một cách giả tạo; không nới quyền ứng dụng để giúp test chạy.
- Mỗi test có mã duy nhất (ví dụ I02-A-B-notes); nhãn pgTAP phải nêu mã, role, bảng và trường hợp. Các biến thể được parameter hóa trong bảng ở dưới; khi viết test phải đếm đúng số assertion thực tế và kiểm tra số lượng thông qua pgTAP.
- Dùng transaction và rollback để dọn fixture. Câu lệnh cố ý gây lỗi chạy trong cơ chế bắt lỗi của pgTAP/subtransaction; sau mỗi lỗi vẫn xác minh được trạng thái DB. Với case có xóa hoặc update thành công, dùng fixture riêng hoặc hoàn nguyên trạng thái trước case kế tiếp.
- Khi test nhiều giá trị, mỗi giá trị có assertion riêng; không gộp nhiều đối tượng khác nhau thành một phép kiểm nhìn qua kết quả.

### Quy ước kết quả kỳ vọng

| Kết quả | Ý nghĩa |
|---|---|
| thành công, 1 hàng | Thao tác hợp lệ tác động chính xác một hàng trong fixture, dữ liệu sau thao tác đúng kỳ vọng. |
| 0 hàng | SELECT không thấy dữ liệu ngoài quyền; UPDATE/DELETE nhắm vào hàng người khác không tác động hàng đó. Kiểm tra hậu điều kiện bằng admin sau đó, không chỉ kiểm tra app báo thành công. |
| SQLSTATE `42501` | Bị từ chối quyền bảng hoặc WITH CHECK của RLS; truy vấn phải hợp lệ về cú pháp/kiểu và có fixture đúng, để lỗi thực sự thuộc cơ chế mong đợi. |
| SQLSTATE `23502` | Cột bắt buộc nhận NULL. Dùng owner hợp lệ để không bị RLS chặn sớm; ca NULL user_id có thể bị RLS chặn trước, nên test NOT NULL độc lập bằng role admin. |
| SQLSTATE `23503` | Vi phạm FK, gồm ID không tồn tại, liên kết chéo owner, book đang được tham chiếu. Dùng user_id đúng role thử nghiệm; không trộn với giả owner. |
| SQLSTATE `23505` | Vi phạm PK/UNIQUE (ID trùng hoặc cặp note-tag trùng). |
| SQLSTATE `23514` | Vi phạm CHECK (type/role/plan ngoài tập, số âm, chuỗi bắt buộc rỗng/chỉ có khoảng trắng). |

So khớp SQLSTATE thay vì toàn bộ chuỗi thông báo lỗi phụ thuộc phiên bản/ngôn ngữ PostgreSQL. Case từ chối theo RLS và case FK cùng owner phải độc lập.

## 2. Fixture và ngữ cảnh xác thực

| Định danh tượng trưng | Thành phần |
|---|---|
| A | UUID cố định cho user thử nghiệm thứ nhất. |
| B | UUID khác cho user thử nghiệm thứ hai. |
| C, D | Hai UUID cố định khác A/B: C dùng kiểm tra đăng ký thành công, D dành cho fixture đăng ký lỗi có kiểm soát, không dùng credentials thật. |
| VOID | UUID khác tất cả ID fixture, cố ý không tồn tại trong bảng đích. |
| book_A, book_B | Mỗi owner một sách riêng, dùng tiêu đề phân biệt được. |
| note_A1, note_A2, note_B1, note_B2 | A1/B1 gắn sách tương ứng; A2/B2 không book. Content và title phân biệt; note_A2/B2 không có dependent để thử đổi owner hợp lệ về FK nhưng sai về RLS. |
| tag_A1, tag_A2, tag_B1, tag_B2 | Mỗi owner hai tag custom khác tên mặc định; A2/B2 chưa có liên kết ở thời điểm bắt đầu. |
| link_A, link_B | Cặp (note_A1, tag_A1) và (note_B1, tag_B1), đúng owner. |
| msg_A, msg_B | Một message cho note_A1 và một cho note_B1; role user/assistant hợp lệ, content sentinel khác nhau. |
| plan limits | Free/Pro do migration seed, không ghi đè để làm fixture. |

Setup A và B bằng thêm hàng `auth.users` hợp lệ ở local, để chạy **trigger thật**, không tự chèn profiles/tag mặc định. Các bảng nghiệp vụ khác do fixture tạo với ID cố định và owner đúng. Fixture không copy dữ liệu người thật; nếu phải điền email thì sử dụng miền thử nghiệm, không gửi email OAuth. Tạo C trong case trigger để xác minh một lần tạo user mới ở thời điểm riêng.

| Ngữ cảnh | Cách mô phỏng và kiểm chứng |
|---|---|
| Admin/setup | Role quản trị ở local, chỉ dùng để dựng fixture, introspection, kiểm tra hậu điều kiện, test constraint/trigger độc lập RLS. Không dùng role này để kết luận policy hoạt động. |
| A authenticated | Đặt role SQL `authenticated` và JWT claims thật của fixture với sub = UUID A, role = authenticated; xác nhận current_user đúng, `auth.uid()` đúng A trước test. |
| B authenticated | Tương tự với sub = UUID B, xác nhận B. |
| authenticated thiếu sub | Role vẫn authenticated nhưng JWT không có sub; xóa giá trị sub cũ trong cả GUC claim đơn và claim JSON nếu có; xác nhận `auth.uid()` NULL. |
| anon | Đặt role SQL `anon`, xóa context sub và claims người dùng trước; xác nhận current_user đúng và `auth.uid()` NULL. |
| service_role | Role server dùng local để kiểm tra CRUD quản trị được phép và FK không thể bị bypass. Không cấp role hoặc service key cho ứng dụng. |

Chuyển role bằng cơ chế role/session local; không chỉ thay JWT sub trong khi current_user vẫn postgres. Sau mỗi block đưa role và claims về trạng thái ban đầu. Dùng cả JWT claim sub/claims phù hợp phiên bản Supabase local, tránh bỏ sót GUC cũ; kiểm chứng `auth.uid()` trước từng block phải là đúng ID hoặc NULL. Nếu thiết lập harness/extension schema không phù hợp, dừng sửa harness, **không** bỏ qua case hoặc dùng hàm SECURITY DEFINER để chạy câu lệnh kiểm tra app qua quyền admin.

## 3. Danh sách case bắt buộc

**64 mã kịch bản kiểm thử pgTAP**, nhiều mã có biến thể theo role, bảng, hành động hoặc giá trị; khi viết SQL, mỗi biến thể có assertion độc lập (tổng số assertion xác định theo implementation, không phải 64). Các case pipeline P01–P03 bên dưới là bước nghiệm thu ngoài pgTAP.

### M — Migration, schema và metadata (8 mã)

| Mã | Đầu vào / thao tác | Kỳ vọng |
|---|---|---|
| M01 | Introspection bảy bảng `public.profiles`, `plan_limits`, `books`, `notes`, `tags`, `note_tags`, `messages`. | Mỗi bảng tồn tại, đúng cột, kiểu, PK, nullable/default/FK theo bảng schema trong spec KL-02; kiểm tra từng bảng độc lập. |
| M02 | Cột storage_bytes; timestamp; page; isbn; danh sách type/role/plan. | bigint; timestamptz; page text?; isbn text?; tập hợp type/role/plan theo spec. |
| M03 | Kiểm tra PK, FK tới auth.users, UNIQUE (id,user_id), 4 FK ghép notes→books, note_tags→notes/tags, messages→notes; FK profiles→plan_limits. | FK/UNIQUE đúng cột và thứ tự; NOT NULL owner; composite FK cùng owner, FK book nullable; note_tags PK cặp (note_id,tag_id). |
| M04 | Kiểm tra delete action của các FK. | Note-tags và messages cascade khi xóa note; xóa tag cascade link; book còn note bị chặn xóa ngay; bảng owner/profiles gắn vòng đời user theo spec. |
| M05 | Kiểm tra `relrowsecurity` của cả bảy bảng. | RLS được bật từng bảng. |
| M06 | Introspection policy theo bảng và role. | profiles: SELECT owner; plan_limits: SELECT có UID xác thực; năm bảng user_id: CRUD owner. Không policy mở cho anon/PUBLIC, UPDATE có USING và WITH CHECK (hoặc cơ chế tương đương được duyệt). |
| M07 | Kiểm tra trigger và đặc tính function. | Trigger AFTER INSERT auth.users gọi handle_new_user; BEFORE UPDATE notes gọi set_notes_updated_at; handle_new_user SECURITY DEFINER và search_path được ghim rỗng; schema tường minh; trigger update không SECURITY DEFINER. |
| M08 | Kiểm tra index ban đầu và cột dẫn đầu. | Owner-index trên bảng user_id; (user_id, created_at DESC, id) notes; (book_id,user_id) notes; (tag_id,user_id) note_tags; lịch sử messages có (note_id,user_id,created_at,id); index phục vụ FK phù hợp và không bắt buộc index chuẩn hóa của KL-10/KL-06. |

### T — Seed và trigger (6 mã)

| Mã | Đầu vào / thao tác | Kỳ vọng |
|---|---|---|
| T01 | Admin SELECT tất cả plan_limits. | Đúng hai hàng: free = (5, 500000000 byte), pro = (10, 5000000000 byte), không hàng thứ ba. |
| T02 | Admin kiểm tra profile A và B sau khi fixture thêm auth.users. | Mỗi user đúng một profile, id = auth.users.id, plan free và plan_expires_at NULL. |
| T03 | Admin kiểm tra tag mặc định A và B (trước các tag custom hoặc chỉ lọc tag mặc định). | Mỗi user đúng tập năm tên: động lực, tình yêu, nghị luận, toán, hoá; mỗi tên một lần; owner đúng, không trộn A/B. |
| T04 | Admin thêm auth.users C; kiểm tra cùng transaction và hậu điều kiện. | Tạo C thành công, C có đúng một profile Free và 5 tag mặc định. A/B không đổi. Không tự chèn profile/tag thay trigger. |
| T05 | Trên local, trong transaction rollback, admin chuẩn bị một CHECK constraint chỉ dành cho fixture, chặn tags có owner D. Thử tạo auth.users D bằng trigger thật; bỏ constraint fixture sau case. Không sửa trigger hoặc migration. | 23514 khi trigger tạo tag đầu tiên; toàn bộ INSERT auth.users D thất bại, profile D cũng phải rollback (dù trigger đã chèn profile trước khi lỗi), 0 tag của D; A/B/C giữ nguyên. Chỉ test trên local, không chạy DDL fixture trong cloud. |
| T06 | A tạo note với fixture updated_at cũ; cập nhật content và cố gửi updated_at cũ. | Content đổi, created_at không đổi khi không yêu cầu sửa, NEW.updated_at do trigger đặt theo thời gian DB và lớn hơn fixture cũ; owner vẫn A. Không đòi hai NOW() khác nhau trong cùng transaction. |

### G — GRANT/REVOKE và bảng chỉ đọc (8 mã)

| Mã | Role / thao tác | Kỳ vọng |
|---|---|---|
| G01 | Introspection effective privilege của `authenticated` trên profiles, plan_limits (SELECT, INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER). | Chỉ SELECT; mọi privilege còn lại FALSE. |
| G02 | Introspection cùng bộ privilege trên năm bảng user_id. | SELECT/INSERT/UPDATE/DELETE TRUE; TRUNCATE/REFERENCES/TRIGGER FALSE. |
| G03 | Introspection cùng bộ privilege trên cả bảy bảng với anon và ACL PUBLIC. | Không privilege bảng ứng dụng; không quyền gián tiếp rò rỉ qua role membership. Kiểm tra PUBLIC bằng ACL grantee = 0, vì PUBLIC không phải tên role thông thường. |
| G04 | Introspection quyền EXECUTE handle_new_user() và set_notes_updated_at() dành cho anon/authenticated/PUBLIC, và khả năng thao tác DDL của role client trên bảng/schema ứng dụng. | Không EXECUTE các hàm trigger qua client; không quyền sở hữu/DDL trên bảng ứng dụng. Nếu local kế thừa quyền CREATE trên schema public từ cấu hình có sẵn, đó là cấu hình môi trường cần báo lại và đánh giá riêng, không tự đổi global grants ngoài phạm vi KL-02. |
| G05 | A và B SELECT profile đúng ID và profile người kia. | Mỗi role thấy đúng profile của mình, 0 hàng đối với ID người kia; không lộ thông tin account khác. |
| G06 | A và B INSERT/UPDATE/DELETE profile (dữ liệu đúng, nhắm chính mình; thử tự nâng Pro). | Từng hành động lỗi 42501, profile của A/B không đổi; không thể ghi expiry. |
| G07 | A và B SELECT rồi thử INSERT/UPDATE/DELETE plan_limits bằng câu lệnh hợp lệ. | Mỗi role đọc được Free/Pro, ba hành động ghi lỗi 42501; seed vẫn đúng. |
| G08 | Introspection effective privilege của service_role trên cả bảy bảng; thực hiện thao tác server hợp lệ như đọc dữ liệu hai owner, cập nhật plan profile test, chèn/xóa fixture đúng owner; rồi thử tạo liên kết chéo owner (xem F09). | Bốn quyền SELECT/INSERT/UPDATE/DELETE hoạt động cho trusted server, không grant TRUNCATE/REFERENCES/TRIGGER. Ghi/đọc quản trị hợp lệ thành công, không phải điều kiện cho client; hoàn nguyên plan fixture. Layer FK vẫn được duy trì khi bypass RLS. |

### U — CRUD hợp lệ có owner (5 mã)

Chạy từng hàng bên dưới **cho cả A và B**, dùng dữ liệu mới, độc lập với fixture chính. Với mỗi bảng thực hiện INSERT không truyền user_id (trừ trường hợp test spoof), SELECT theo ID/cặp, UPDATE, DELETE rồi SELECT xác nhận biến mất. Xác minh UUID tự sinh khi không truyền id và timestamp mặc định ở nơi có. Sắp thứ tự tạo parent trước child và xóa child trước parent, trừ các case cascade riêng.

| Mã | Bảng | Đầu vào / thao tác, kỳ vọng |
|---|---|---|
| U01 | books | Tạo sách title hợp lệ, optional fields NULL; đọc đúng owner và id UUID; sửa title/author/ISBN, giữ owner; sách chưa có note xóa thành công. |
| U02 | notes | Tạo note content hợp lệ, type quote, optional NULL (book_id NULL được); đọc đúng owner/id/timestamp; cập nhật nội dung/book/page sang giá trị hợp lệ; xóa note không dependent thành công. |
| U03 | tags | Tạo tag tên hợp lệ không truyền owner; đọc, sửa name, xóa tag không dependent. |
| U04 | note_tags | Gắn hai parent cùng owner không truyền owner; đọc đúng cặp/owner; UPDATE tag_id sang một tag khác *cùng owner* chưa liên kết, kiểm tra cặp cũ không còn/cặp mới đúng; xóa cặp mới. |
| U05 | messages | Tạo message owner mặc định với note của mình; đọc đúng owner, note_id, role, timestamp; sửa content và role hợp lệ; DELETE message thành công, note còn nguyên. |

### I — Cách ly hai chiều A/B (7 mã)

Định nghĩa năm bảng owner: books, notes, tags, note_tags, messages. Mỗi biến thể bên dưới chạy ở hai chiều A→B và B→A, **trên từng bảng**; khóa đích/cặp ID fixture đã tồn tại và biết trước, không chỉ dò bảng rỗng. Đối với test UPDATE owner, dùng hàng không có con tham chiếu, hoặc chuẩn bị đầy đủ FK cho owner mới, để 42501 thực sự đến từ RLS.

| Mã | Thao tác | Kỳ vọng |
|---|---|---|
| I01 | SELECT toàn bộ bảng user_id và kiểm tra tất cả owner nhìn thấy đúng người hiện tại. | Không có user_id khác; các fixture của chính mình tồn tại. |
| I02 | SELECT theo PK/cặp cụ thể của owner còn lại. | 0 hàng cho từng bảng; không lộ content/tên sách/tag/message. |
| I03 | UPDATE theo khóa của owner còn lại, dữ liệu sửa hợp lệ. | 0 hàng bị sửa; dùng admin kiểm tra từng giá trị của người kia giữ nguyên. |
| I04 | DELETE theo khóa của owner còn lại. | 0 hàng bị xóa; admin kiểm tra hàng mục tiêu và phụ thuộc vẫn tồn tại. |
| I05 | INSERT hàng mới, user_id cố ý là owner còn lại, mọi cột khác và parent FK phù hợp owner đó. | 42501 do RLS WITH CHECK; admin xác nhận ID/cặp mới không tồn tại. |
| I06 | UPDATE hàng của mình để user_id thành người kia; với note_tags/messages, thay cùng parent IDs hợp lệ của owner mới nếu cần. | 42501 do WITH CHECK; không đổi ownership. |
| I07 | Multi-row mutation, ví dụ UPDATE hoặc DELETE không chỉ định owner trên fixture được kiểm soát, gồm ít nhất một hàng của A và B, mỗi lần trên một bảng. | Chỉ hàng của role hiện tại bị tác động; tất cả hàng người kia giữ nguyên; dùng fixture riêng không có FK book/note cản thao tác. |

### F — FK và liên kết trái owner (9 mã)

Giữ `user_id` bằng active user để các ca này không thất bại sớm vì WITH CHECK. Bảng đích B có FK fixture hiện hữu, vì vậy thất bại chứng minh composite FK chứ không chỉ do ID bịa. F01–F04 phải chạy hai chiều; mỗi hàng có biến thể **INSERT và UPDATE**.

| Mã | Thao tác | Kỳ vọng |
|---|---|---|
| F01 | Note của A (owner A) tham chiếu book_B. | 23503 khi INSERT và UPDATE, không thay đổi note vốn hợp lệ. |
| F02 | Note_tag owner A gắn note_A1 với tag_B2. | 23503 khi INSERT và UPDATE, không tạo link chéo. |
| F03 | Note_tag owner A gắn note_B2 với tag_A1. | 23503 khi INSERT và UPDATE, không tạo link chéo. |
| F04 | Message owner A tham chiếu note_B1. | 23503 khi INSERT và UPDATE, lịch sử chat cũ không đổi. |
| F05 | Cùng owner hợp lệ nhưng book_id/note_id/tag_id trỏ VOID: lần lượt notes.book_id, note_tags.note_id, note_tags.tag_id, messages.note_id. | 23503 cho từng biến thể INSERT/UPDATE, không làm thay đổi dữ liệu gốc. |
| F06 | Admin chèn vào từng bảng owner với user_id = VOID và dữ liệu còn lại hợp lệ; bảng profiles id VOID. | 23503 do FK trực tiếp hoặc gián tiếp; dùng admin để test constraint độc lập RLS. |
| F07 | A đổi note từ book của A sang NULL và từ NULL sang book của A. | Thành công, xác minh không bị composite FK hiểu sai khi chỉ book_id NULL. |
| F08 | A chèn/sửa liên kết đúng owner nhưng vi phạm cặp PK note_tags đã tồn tại. | 23505; link gốc không bị sửa hoặc mất. |
| F09 | service_role cố tạo/sửa notes, note_tags (cả hai FK), messages thuộc A nhưng tham chiếu B như F01–F04. | 23503 với từng biến thể INSERT/UPDATE; xác minh FK chống liên kết chéo kể cả bypass RLS. |

### V — Hợp đồng dữ liệu và edge case (12 mã)

| Mã | Role / đầu vào | Kỳ vọng |
|---|---|---|
| V01 | A/B tạo từng type note hợp lệ: quote, note, formula, problem. | Mỗi type lưu/đọc được. |
| V02 | A/B INSERT hoặc UPDATE notes.type thành chuỗi ngoài tập, rỗng; NULL riêng. | 23514 cho ngoài tập/rỗng; 23502 cho NULL; không sửa dữ liệu cũ. |
| V03 | A/B tạo message hợp lệ với role user và assistant. | Cả hai lưu/đọc được. |
| V04 | A/B INSERT/UPDATE messages.role thành system hoặc giá trị ngoài tập/rỗng; NULL riêng. | 23514 hoặc 23502 tương ứng; hàng cũ nguyên vẹn. |
| V05 | A/B INSERT/UPDATE title book, content note, name tag, content message với chuỗi rỗng, chỉ dấu cách, chỉ tab/CR/LF (từng giá trị). | 23514 trên mọi field; không cắt mất dữ liệu hợp lệ có ký tự chữ kèm whitespace. |
| V06 | A/B CRUD với giá trị chữ tiếng Việt có dấu, công thức LaTeX, nội dung nhiều dòng và page text như "12–13"/"iv". | Không làm mất ký tự, giữ nguyên nội dung và số trang dạng text; title/author/isbn hợp lệ lưu được Unicode. |
| V07 | A/B ghi ISBN có số 0 đầu, optional author/cover_url; note title/answer/book_id/page/image_path NULL. | ISBN giữ nguyên dạng text; các trường optional đều có thể NULL. |
| V08 | Admin kiểm tra NULL ở mọi field NOT NULL (từng bảng/cột, dữ liệu còn lại phải hợp lệ; không bỏ qua defaults bằng NULL ngầm). | 23502 hoặc PK NOT NULL; thử owner NULL dưới admin để tách NOT NULL khỏi RLS. |
| V09 | Admin thử thêm bản ghi trùng PK của profiles, plan_limits, books, notes, tags, messages. | 23505; không thay đổi bản gốc. note_tags trùng cặp đã ở F08. |
| V10 | Admin INSERT/UPDATE plan_limits.plan hoặc profiles.plan thành giá trị ngoài free/pro; thử NULL riêng. | 23514 với plan ngoài tập (FK có thể cùng chặn; lấy constraint CHECK theo migration); 23502 với NULL; không tác động seed. |
| V11 | Admin cập nhật daily_ai âm hoặc storage_bytes âm; mỗi field thử 0 cũng hợp lệ. | Âm: 23514; 0: thành công, hoàn nguyên seed sau test. storage_bytes lưu được 5.000.000.000 mà không overflow. |
| V12 | Admin thử xóa plan free đang được profiles tham chiếu. | 23503, bảo toàn profile và plan gốc. Sau mọi admin test, seed phải đúng T01. |

### C — Cascade và hành vi xóa (6 mã)

Dùng fixture riêng cho từng case. Các test xóa được chạy bằng active owner (có quyền hợp lệ) thay vì admin khi kiểm tra vòng đời ở app.

| Mã | Thao tác | Kỳ vọng |
|---|---|---|
| C01 | A xóa note_A có book_A, ít nhất một link và message. | Note mất; mọi note_tags/messages của note mất; tag/book còn nguyên. |
| C02 | A xóa tag_A đang liên kết một hoặc nhiều note. | Tag mất, link tham chiếu tag mất; note và messages vẫn còn. |
| C03 | A xóa book_A còn note tham chiếu. | 23503 ngay; book và note còn nguyên, book_id không tự NULL. |
| C04 | A gỡ book khỏi note hoặc xóa note trước, sau đó xóa book_A. | Xóa book thành công; các ghi chú khác (không thuộc sách bị xóa) giữ nguyên. |
| C05 | Khi thực hiện C01–C04, kiểm tra fixture của B bằng admin sau mỗi thao tác; chạy đối xứng cho B. | Không cascade/xóa sang owner còn lại; không mất dữ liệu ngoài phạm vi. |
| C06 | Admin xóa một auth user thử nghiệm chỉ dùng case này (user riêng, có profile/tag mặc định và các bảng không vướng book, hoặc xóa note trước book nếu cần). | Profile và dữ liệu owner theo FK được dọn, user khác còn nguyên. Chưa nghiệm thu xóa tài khoản đầy đủ hoặc xóa file Storage (KL-28). |

### N — Anonymous/no-sub và fail-closed (3 mã)

| Mã | Role / thao tác | Kỳ vọng |
|---|---|---|
| N01 | Role anon: SELECT/INSERT/UPDATE/DELETE trực tiếp trên cả bảy bảng. Có fixture đúng và câu lệnh hợp lệ, mỗi tổ hợp role-bảng-hành động độc lập. | 42501 vì không có quyền SQL; không đọc/ghi được. Admin kiểm tra fixture không đổi. Không chấp nhận lỗi cú pháp/tham chiếu bảng sai thay thế kiểm thử quyền. |
| N02 | Role authenticated với JWT thiếu sub đã xác nhận auth.uid() NULL: SELECT cả bảy bảng. | Mỗi bảng 0 hàng, **kể cả plan_limits**; fail closed mặc dù role SQL có quyền SELECT. |
| N03 | Role authenticated thiếu sub: INSERT với explicit user_id hợp lệ vào cả năm bảng owner; UPDATE/DELETE nhắm các hàng A/B. Thử ghi profiles và plan_limits. | INSERT owner-table 42501; UPDATE/DELETE owner-table 0 hàng; ghi hai bảng chỉ đọc 42501; tất cả fixture được admin xác nhận không đổi. |

## 4. Nghiệm thu ngoài test SQL

| Mã | Bước | Kỳ vọng |
|---|---|---|
| P01 | Khởi tạo local và reset database từ trạng thái sạch bằng migration KL-02. | Không SQL lỗi; đủ các bảng, seed, trigger, RLS, quyền và constraint. Không có thao tác phụ thủ công Dashboard. |
| P02 | Sau khi reset, chạy `supabase test db` trên local và lưu output nguyên vẹn. | Tất cả file test/class và assertion pass; không case skip/todo; số lượng test khớp plan; exit code 0. Nếu có blocker (Docker/CLI/mạng), ghi chưa chạy, không báo pass. |
| P03 | Lặp db reset (local) và test lần nữa; team review migration và output. | Rebuild tái lập được, cùng kết quả và seed; không migration phụ để chữa local; output lưu trong báo cáo KL-02. Chỉ thực hiện reset local lần nữa nếu dữ liệu local có thể mất. |

## 5. Quy tắc báo cáo và giới hạn

- Báo số kịch bản và assertion thực tế: pass/fail/skip, case thất bại và SQLSTATE; không báo "đã kiểm thử RLS" nếu chỉ kiểm tra syntax hoặc chạy bằng postgres.
- Mọi thay đổi migration phát sinh từ test cần ghi nguyên nhân và review lại; không chuyển case chưa đạt thành "optional" sau khi thấy fail.
- Không kiểm thử Google OAuth thật, SDK Flutter, HTTP/PostgREST end-to-end, Storage bucket, tìm kiếm, tag-normalization, Gemini/chat nghiệp vụ, usage counters, payment, quy trình xóa tài khoản đầy đủ; thuộc ticket sau. RLS ở mức database không tự chứng minh client app/OAuth hoặc truy cập file đã an toàn.
- Kiểm thử thủ công bằng tài khoản local (app-side) có thể bổ sung ở KL-03/KL-04; không thay thế test pgTAP.

### Tài liệu tham khảo

- [Supabase Database Testing](https://supabase.com/docs/guides/local-development/testing/overview)
- [Supabase CLI — test db](https://supabase.com/docs/reference/cli/supabase-test)
- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [PostgreSQL Error Codes](https://www.postgresql.org/docs/current/errcodes-appendix.html)
- [pgTAP Documentation](https://pgtap.org/documentation.html)

Xem [bộ test RLS](../../../supabase/tests/rls_test.sql) và [kết quả chạy](../../report/KL-02.md).
