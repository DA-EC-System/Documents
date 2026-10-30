# Epic CT: Công ty và người dùng

> Đối tượng vòng đời: **E** (nền tảng chung). Issue: DA-EC-System/Documents#30. Khung chung và mẫu story: `27` (Documents#26).
> Căn cứ: `24` §6 (onboarding), `25` §11 (vai trò, tách nhiệm), `kiem-thu/ma-tran-quyen.md`, `BE/src/modules/core/staff/CLAUDE.md`.
> Hiện trạng đối chiếu code ngày 30/10/2026.

## Vai trò

| Vai trò | Ai | Ghi chú |
|---|---|---|
| CEO | Người đăng ký công ty | Mọi quyền; không ai đổi vai trò hay khoá được CEO |
| Admin | Quản lý trong công ty | Không duyệt nhập, không bật/tắt phân hệ, không xem giá vốn |
| Sale, Kho, Mua hàng | Nhân viên | Thấy menu theo quyền và phân hệ đang bật |
| Quản trị nền tảng | Người vận hành Commerio | Không thuộc công ty nào; không thấy dữ liệu kinh doanh |
| Người được mời | Chưa có trong công ty | Chỉ đi qua trang tham gia công khai |

## Danh sách

| Mã | Story | Vai trò | Route FE | Hiện trạng |
|---|---|---|---|---|
| US-CT-01 | Đăng ký công ty | CEO | `/register` | Có |
| US-CT-02 | Đăng nhập và chọn công ty | Mọi người | `/login`, `/select-company` | Có |
| US-CT-03 | Biết việc cần làm khi vào công ty | Mọi người | `/c/:companyId` | Một phần: có Việc cần làm, chưa có checklist thiết lập lần đầu |
| US-CT-04 | Bật, tắt phân hệ | CEO | `/c/:companyId/admin/modules` | Có |
| US-CT-05 | Tạo link mời nhân viên | CEO, Admin | `/c/:companyId/admin/staff` | **Lệch**: BE có `POST /invitations`; FE còn gọi `POST /identity/staff` (mời kèm mật khẩu tạm), BE không có route này |
| US-CT-06 | Tham gia công ty qua link mời | Người được mời | `/tham-gia#<token>` | BE có `/join/*`; **FE chưa có trang** |
| US-CT-07 | Duyệt yêu cầu tham gia | CEO, Admin | `/c/:companyId/admin/staff` | BE có; FE chưa có danh sách chờ duyệt |
| US-CT-08 | Đổi vai trò, khoá nhân viên | CEO, Admin | `/c/:companyId/admin/staff` | Có |
| US-CT-09 | Tạo vai trò tuỳ biến | CEO, Admin | `/c/:companyId/admin/roles` | Có |
| US-CT-10 | Xem nhật ký thao tác | CEO, Admin | `/c/:companyId/admin/audit-logs` | Có |
| US-CT-11 | Quản trị nền tảng xem và khoá công ty | Quản trị nền tảng | `/platform/*` | Có |
| US-CT-12 | Xác thực hai lớp | Mọi người | | **Chờ chốt** MVP hay sau (spec #7 ghi "cắt được"); BE mới có token mục đích `mfa`, chưa có TOTP |

---

### US-CT-01 Đăng ký công ty

**Là** chủ shop, **tôi muốn** đăng ký một công ty trên Commerio, **để** bắt đầu quản lý hàng và gian hàng của mình.

- Route: `/register`. API: `POST /identity/register`.
- Quyền: công khai, có giới hạn tần suất.
- Căn cứ: `24` §6.1 bước 1.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Email chưa có tài khoản | Gửi form đăng ký hợp lệ | Một giao dịch tạo công ty, tài khoản, các phân hệ mặc định, gán vai trò CEO, ghi nhật ký; vào `/select-company` |
| 2 | Email đã có tài khoản | Đăng ký | Từ chối, báo email đã dùng; không tạo gì |
| 3 | Bước nào trong giao dịch lỗi | Đăng ký | Không còn công ty hay tài khoản dở dang |

### US-CT-02 Đăng nhập và chọn công ty

**Là** người dùng, **tôi muốn** đăng nhập bằng mật khẩu hoặc Google rồi chọn công ty, **để** làm việc đúng công ty mình thuộc.

- Route: `/login`, `/select-company`, rồi `/c/:companyId`. API: `POST /identity/login`, `/google`, `/select-company`, `/refresh`, `/logout`.
- Căn cứ: `24` §6.1 bước 2–3, §6.3 bước 4.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Tài khoản thuộc hai công ty | Đăng nhập | Hiện danh sách công ty; chọn xong nhận token gắn công ty đó |
| 2 | Tài khoản thuộc một công ty | Đăng nhập | Vào thẳng `/c/:companyId` |
| 3 | Email Google chưa có tài khoản | Đăng nhập Google | Từ chối; Google không tự tạo tài khoản |
| 4 | Membership bị khoá | Gọi API bất kỳ | 403 `account_locked`, có hiệu lực ngay (không chờ token hết hạn) |
| 5 | Tài khoản quản trị nền tảng | Đăng nhập | Vào `/platform`, không có khu công ty |

### US-CT-03 Biết việc cần làm khi vào công ty

**Là** CEO vừa đăng ký, **tôi muốn** thấy danh sách việc thiết lập theo thứ tự (phân hệ, nhân viên, danh mục, gian hàng) và việc đang tới hạn, **để** không phải tự mò từng trang.

- Route: `/c/:companyId` (`CompanyHomePage`, `TaskList`).
- Căn cứ: `24` §6.5 dòng "Thiết lập lần đầu".

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Công ty mới, chưa làm gì | CEO vào trang chủ | Thấy checklist: bật phân hệ → mời nhân viên → danh mục sản phẩm → kết nối gian hàng; mỗi mục có link tới trang tương ứng |
| 2 | Đã kết nối một gian hàng | Vào trang chủ | Mục kết nối gian hàng đánh dấu xong |
| 3 | Có chứng từ tới hạn mà người xem có quyền | Vào trang chủ | Hiện trong Việc cần làm, nhãn Quá hạn / Sắp tới hạn / Còn hạn, bấm mở chứng từ |
| 4 | Người xem không có quyền với chứng từ | Vào trang chủ | Không thấy việc đó |

### US-CT-04 Bật, tắt phân hệ

**Là** CEO, **tôi muốn** bật hoặc tắt từng phân hệ, **để** nhân viên chỉ thấy phần công ty đang dùng.

- Route: `/c/:companyId/admin/modules`. API: `PUT /modules/:code`.
- Quyền: `platform.module.manage` (chỉ CEO).

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Phân hệ đang bật | CEO tắt | Menu và route của phân hệ ẩn với mọi người; API của phân hệ từ chối |
| 2 | Admin | Mở trang phân hệ | Không thấy nút bật/tắt; gọi API nhận 403 |
| 3 | Phân hệ đã có dữ liệu | Tắt | 409 `module_has_data`, không tắt |
| 4 | Phân hệ lõi (không thuộc danh sách tuỳ chọn) | Gọi API | 404 `module_not_found`; trang chỉ liệt kê phân hệ tuỳ chọn |
| 5 | Phiên khác vừa đổi | Bấm lại | 409 `module_state_changed` kèm trạng thái mới |

### US-CT-05 Tạo link mời nhân viên

**Là** Admin, **tôi muốn** tạo link mời kèm vai trò sẽ gán, **để** nhân viên tự đăng ký mà tôi không phải gửi mật khẩu.

- Route: `/c/:companyId/admin/staff` (`InviteStaffDialog`). API: `POST /identity/invitations`.
- Quyền: `identity.account.manage`.
- Căn cứ: `24` §6.5 dòng "Mời nhân viên", `staff/CLAUDE.md` mục Luồng mời.
- Việc cần làm: FE đổi từ `POST /identity/staff` sang `POST /identity/invitations`, hiện link để sao chép.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Admin chọn vai trò Sale | Tạo link | Nhận link `/tham-gia#<token>` hạn 72 giờ; nhật ký ghi `create` lời mời |
| 2 | Admin chọn vai trò có quyền Admin không có | Tạo link | 403 `permission_not_held` |
| 3 | Bất kỳ | Chọn vai trò CEO | 403 `protected_account` |

### US-CT-06 Tham gia công ty qua link mời

**Là** người được mời, **tôi muốn** mở link, xác minh email và đặt mật khẩu, **để** gửi yêu cầu vào công ty.

- Route: `/tham-gia#<token>` (công khai, **chưa có trang FE**). API: `POST /identity/join/check`, `/join/otp`, `/join/verify`, `/join/complete`.
- Căn cứ: `staff/CLAUDE.md` mục Luồng mời.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Link còn hạn | Mở link | Thấy tên công ty, form email và họ tên |
| 2 | Đã gửi email | Xin mã | Thư chứa mã OTP; giao diện không hiện mã |
| 3 | Nhập đúng mã, email mới | Đặt mật khẩu và nộp | Yêu cầu sang `pending`, hiện "chờ duyệt"; chưa tạo tài khoản |
| 4 | Nhập đúng mã, email đã có tài khoản | Nộp | Kiểm mật khẩu hiện có, không đổi mật khẩu |
| 5 | Email đã là thành viên | Nhập mã | 409 `already_member` |
| 6 | Nhập sai mã nhiều lần, hoặc xin mã liên tục | | 429; bộ đếm theo email không bị người khác đốt |
| 7 | Link hết hạn hoặc sai | Mở link | 410 hoặc 422; không trả 401 |

### US-CT-07 Duyệt yêu cầu tham gia

**Là** Admin, **tôi muốn** duyệt hoặc từ chối người đã đăng ký qua link, **để** chỉ đúng người vào công ty.

- Route: `/c/:companyId/admin/staff`, thêm tab "Chờ duyệt" (**chưa có**). API: `GET /identity/invitations`, `POST /invitations/:id/approve`, `/reject`.
- Quyền: `identity.account.manage` (duyệt), `identity.account.view` (xem).

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Yêu cầu `pending` | Duyệt | Tạo tài khoản (nếu mới), membership, gán vai trò của link; người đó đăng nhập được |
| 2 | Vai trò của link đã bị xoá | Duyệt | 409 `invitation_outdated` |
| 3 | Link đã hết hạn | Duyệt | Vẫn duyệt được |
| 4 | Yêu cầu `pending` | Từ chối | Không tạo gì; nhật ký ghi `update` |
| 5 | Cầm link nhưng chưa được duyệt | Đăng nhập | Không vào được công ty |

### US-CT-08 Đổi vai trò, khoá nhân viên

**Là** Admin, **tôi muốn** đổi vai trò hoặc khoá một nhân viên, **để** quyền luôn khớp việc người đó đang làm.

- Route: `/c/:companyId/admin/staff` (`EditStaffRolesDialog`). API: `PUT /identity/staff/:accountId/roles`, `POST /staff/:accountId/lock`, `/unlock`.
- Quyền: `identity.account.manage`.
- Căn cứ: `24` §6.2 bước 4, `25` E75.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Nhân viên Sale | Admin thêm vai trò Kho | Lưu theo `version`; nhật ký ghi vai trò trước và sau |
| 2 | Đích là CEO hoặc chính mình | Đổi vai trò, khoá | 403 `protected_account` |
| 3 | Hai Admin sửa cùng lúc | Người sau lưu | 409 `version_conflict` kèm bản mới nhất |
| 4 | Nhân viên còn phiếu đang làm | Khoá | Phiếu vẫn còn, người có quyền khác làm tiếp |

### US-CT-09 Tạo vai trò tuỳ biến

**Là** Admin, **tôi muốn** tạo vai trò với tập quyền chọn từ danh sách, **để** phân việc sát cách công ty vận hành.

- Route: `/c/:companyId/admin/roles` (`RolesPage`, `RoleFormDialog`). API: `GET /identity/permissions`, `POST|PUT|DELETE /identity/roles`.
- Quyền: `identity.role.manage`.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Admin | Tạo vai trò chỉ gồm quyền mình có | Lưu được |
| 2 | Admin | Chọn quyền mình không có (ví dụ `inventory.cost.view`) | 403 `permission_not_held` |
| 3 | Vai trò có sẵn (CEO, Admin, Sale, Kho, Mua hàng) | Sửa, xoá | 403 `builtin_role` |

### US-CT-10 Xem nhật ký thao tác

**Là** CEO, **tôi muốn** xem ai làm gì, lúc nào, **để** truy được sai sót và các lần tự duyệt.

- Route: `/c/:companyId/admin/audit-logs`. API: `GET /audit-logs`.
- Quyền: `platform.audit.view`.
- Căn cứ: `25` §11 (ngoại lệ tự duyệt gắn nhãn).

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Có thao tác ghi | Mở nhật ký | Thấy người làm, thời gian (giờ Việt Nam), đối tượng, trước/sau |
| 2 | CEO tự duyệt phiếu mình lập | Xem nhật ký | Dòng đó có nhãn tự duyệt |
| 3 | Sale | Mở trang | Không thấy menu; API 403 |

### US-CT-11 Quản trị nền tảng xem và khoá công ty

**Là** quản trị nền tảng, **tôi muốn** xem các công ty và khoá công ty vi phạm, **để** vận hành Commerio mà không đụng dữ liệu kinh doanh.

- Route: `/platform/overview`, `/platform/companies`, `/platform/audit-logs`. API: `GET /platform/companies`, `POST /platform/companies/:id/lock`, `/unlock`.
- Căn cứ: `24` §6.4.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Công ty đang hoạt động | Khoá kèm lý do | Mọi thành viên của công ty bị chặn; nhật ký nền tảng ghi lại |
| 2 | Quản trị nền tảng | Gọi API đơn, sản phẩm của một công ty | Bị chặn |
| 3 | Người dùng công ty | Mở `/platform` | Không vào được |

### US-CT-12 Xác thực hai lớp (chờ chốt)

**Là** CEO, **tôi muốn** bật mã xác thực hai lớp cho tài khoản, **để** lộ mật khẩu cũng không vào được công ty.

- BE mới có token mục đích `mfa` (`shared/auth/purpose-token.ts`), chưa có TOTP, mã khôi phục, màn FE. Spec `BE/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md` ghi phần này cắt được.
- Cần nhóm chốt: giữ trong MVP hay đưa xuống "Ngoài phạm vi" ở `27` và Report.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Tài khoản đã bật 2FA | Đăng nhập đúng mật khẩu, không có mã | Không đăng nhập được |
| 2 | Mất thiết bị | Dùng mã khôi phục | Đăng nhập được, mã đó hết hiệu lực |
