# User story theo luồng MVP

> Soạn 30/10/2026 (Thành, [Documents#26](https://github.com/DA-EC-System/Documents/issues/26)). Phạm vi MVP chốt 26/10/2026: toàn bộ [so-do-vong-doi/chuc-nang-vong-doi.html](so-do-vong-doi/chuc-nang-vong-doi.html), thiết kế đích ở [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md). Route FE lấy từ [FE/src/router/routes.ts](https://github.com/DA-EC-System/FE/blob/main/src/router/routes.ts) (nhánh `main`, 30/10/2026); quyền lấy từ [kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md); mã ca kiểm thử lấy từ [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md).

User story là tầng thiết kế đầu tiên của Commerio. Use case, sơ đồ hoạt động và phần kết quả trong Report đều suy ra từ các story ở đây. Story viết và duyệt trên file này trước, rồi mới chuyển sang [Report/sections/user-story.tex](https://github.com/DA-EC-System/Report/blob/main/sections/user-story.tex) ([Report#64](https://github.com/DA-EC-System/Report/issues/64)).

## 1. Cách đọc

- Mỗi story là một việc một người làm trên một màn hình, có kết quả kiểm được. Việc do hệ thống tự chạy (kéo đơn, đồng bộ tồn, nhắc hạn) viết với vai trò "Hệ thống", kèm màn nơi người dùng thấy kết quả.
- Story bám luồng trên giao diện, không bám bảng CSDL hay route API. Muốn biết API nào phục vụ story thì tra [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 14–20 theo route FE.
- Story về sàn viết theo năng lực chung của adapter (`capabilities`: OAuth, đẩy tồn, duyệt listing, kéo đơn theo con trỏ…), không viết theo tên sàn. Sàn cụ thể chỉ xuất hiện ở tiêu chí chấp nhận, ghi rõ là Lazada thật hay sàn giả lập.
- Tiêu chí chấp nhận dùng mã ca có sẵn ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md) khi trùng khớp. Ca chưa có thì ghi `(chưa có ca)`; lượt rà [#32](https://github.com/DA-EC-System/Documents/issues/32) sẽ thêm ca hoặc ghi lý do.
- Cột **Ca** trong bảng tiêu chí là mã ca kiểm thử ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md), file sinh tự động từ bảng chuyển trạng thái của FE. Mỗi mã ứng với một mũi tên trên sơ đồ: `[C1-01](kiem-thu/ca-theo-so-do.md#c1)` là gian hàng `connecting` được CEO hoặc Admin hoàn tất thiết lập thì sang `active`. Hậu tố là ca bị chặn: `q` thiếu quyền (403), `p` người lập tự làm bước cần người thứ hai, `r` thiếu lý do, `g` sai điều kiện dữ liệu, `x` người dùng gọi bước của hệ thống, `X` thao tác không có mũi tên từ trạng thái đó. Bấm mã để mở đúng sơ đồ trong file ca.
- Tham chiếu tài liệu ghi bằng link tới file, kèm số mục. Issue, PR ở repo khác ghi link GitHub đầy đủ.

## 2. Mẫu story

```markdown
#### US-<EPIC>-<nn>. <Tên ngắn, bắt đầu bằng động từ>

Là **<vai trò>**, tôi muốn <việc cần làm>, để <giá trị nhận được>.

- **Màn hình:** `<route FE>` (<tên màn>)
- **Quyền:** `<mã quyền>`; <tách nhiệm nếu có>
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục <số mục>; sơ đồ `<mã sơ đồ>`

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | <trạng thái, dữ liệu ban đầu> | <người dùng làm gì> | <kết quả thấy được> | <mã ca> |

**Ghi chú:** <chỗ còn mở, phụ thuộc, khác biệt giữa sàn>. Bỏ mục này nếu không có.
```

Quy ước:
- Mã `US-<EPIC>-<nn>`, `nn` hai chữ số, đánh liên tục trong epic. Story đã bỏ thì giữ mã, ghi "(bỏ, lý do)"; không dùng lại mã.
- Câu chính viết theo vai trò ở mục 3. Không dùng "người dùng" chung chung.
- Mỗi story có ít nhất một tiêu chí đường đúng và một tiêu chí bị chặn: thiếu quyền, thiếu người thứ hai, thiếu lý do hoặc sai điều kiện.
- Route ghi dạng đường dẫn, bỏ phần `/c/:companyId`. Ví dụ: `/purchasing/requests/new`.
- Tiêu chí chỉ ghi điều nhìn thấy được trên màn hoặc qua API: trạng thái, số, thông báo lỗi, mã lỗi. Không ghi cách code làm.

### 2.1 Ví dụ

#### US-NH-01. Lập và gửi đề nghị nhập

Là **nhân viên mua hàng**, tôi muốn lập đề nghị nhập gồm nhiều dòng hàng rồi gửi CEO duyệt, để công ty chỉ đặt hàng NCC khi đã có người duyệt.

- **Màn hình:** `/purchasing/requests/new` (lập đề nghị), `/purchasing/requests/:id` (chi tiết)
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3; sơ đồ A1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị nháp có ít nhất một dòng | Mua hàng bấm "Gửi duyệt" | Đề nghị sang Chờ duyệt, CEO nhận nhắc việc | [A1-01](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị nháp không có dòng nào | Mua hàng bấm "Gửi duyệt" | Bị chặn, báo đề nghị trống | [A1-01g](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Đề nghị đang nháp | Admin, Sale hoặc Kho gửi duyệt | Không thấy nút; gọi API nhận 403 | [A1-01q](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Chờ duyệt do chính CEO lập, công ty có hơn một người | CEO bấm "Duyệt" | Bị chặn, cần người thứ hai | [A1-04p](kiem-thu/ca-theo-so-do.md#a1) |

## 3. Vai trò

| Vai trò | Là ai | Việc thường ngày ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11) |
|---|---|---|
| CEO | Chủ công ty, người đăng ký | Có mọi quyền. Duyệt đề nghị nhập, phiếu kho, phiếu trả NCC, cấu hình phí, ngưỡng lệch |
| Admin | Quản lý do CEO mời | Hoàn thiện sản phẩm, đẩy lên sàn, giá, kết nối gian hàng, nhân viên, xử lý lệch quyết toán |
| Sale | Nhân viên bán hàng | Ghép SKU, xử lý đơn cần chú ý, huỷ đơn, yêu cầu trả, tự giao |
| Nhân viên kho | Người ở kho | Nhận hàng, đóng gói, bàn giao kiện, nhận hàng hoàn, lập phiếu kho |
| Mua hàng | Nhân viên mua hàng | Lập đề nghị nhập, làm việc với NCC, phiếu trả NCC |
| Quản trị nền tảng | Người vận hành Commerio (cờ `is_platform_admin`), không thuộc công ty nào | Xem, khoá công ty, xem nhật ký; không thấy dữ liệu kinh doanh |
| Hệ thống | Tiến trình nền, webhook sàn | Kéo đơn, đồng bộ tồn và giá, cập nhật trạng thái giao, nhắc hạn |

Khách mua hàng đặt trên sàn, không đăng nhập Commerio, nên không có story.

Tách nhiệm ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11): người duyệt khác người lập; ngoại lệ khi người lập là CEO hoặc công ty chỉ có một người dùng. Story có bước cần người thứ hai thì ghi ở dòng **Quyền**.

## 4. Luồng tổng

Bảy bước theo [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 1, sửa theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) (giữ hàng khi kéo đơn, trừ tồn khi bàn giao kiện; Lazada là sàn chính), thêm hai nhánh sau giao hàng:

| Bước | Ai | Việc | Epic |
|---|---|---|---|
| 0 | CEO, Admin | Đăng ký công ty, mời nhân viên, gán vai trò, kết nối gian hàng | CT, GH |
| 1 | Mua hàng, CEO | Lập đề nghị nhập, CEO duyệt, đặt NCC | NH |
| 2 | Nhân viên kho | Hàng về, kiểm và ghi phiếu nhận, tồn tăng; hàng lỗi trả NCC | NH, TK |
| 3 | Admin | Hoàn thiện sản phẩm: giá bán, ngưỡng tồn, thông tin bắt buộc | SP, TK |
| 4 | Admin | Đẩy lên sàn qua bộ lọc giá theo sàn, theo dõi listing | GH |
| 5 | Hệ thống, Sale | Kéo đơn từ sàn, giữ hàng, xử lý đơn cần chú ý | DH, TK |
| 6 | Nhân viên kho | Đóng gói, bàn giao kiện cho đơn vị vận chuyển của sàn, trừ tồn | DH, TK |
| 7 | Hệ thống | Cập nhật trạng thái giao theo sàn tới khi khách nhận | DH |
| 7a | Sale, Nhân viên kho | Huỷ, giao thất bại, khách trả: nhận hàng về, kiểm, nhập lại tồn | TH, TK |
| 7b | Admin, CEO | Ghi sổ tiền theo đơn, đối soát quyết toán sàn, tính lãi | TI |

## 5. Epic

| Epic | Tên | Đối tượng vòng đời | Người viết | Issue |
|---|---|---|---|---|
| CT | Công ty và người dùng | E (công ty, người dùng, vai trò, nhật ký) | Khoa | [#30](https://github.com/DA-EC-System/Documents/issues/30) |
| SP | Sản phẩm và giá | B1 Sản phẩm, SKU | Khoa | [#30](https://github.com/DA-EC-System/Documents/issues/30) |
| GH | Gian hàng và lên sàn | C1 Gian hàng, C2 Listing | Thành | [#27](https://github.com/DA-EC-System/Documents/issues/27) |
| DH | Đơn và kiện | D1 Đơn bán, D2 Kiện | Thành | [#28](https://github.com/DA-EC-System/Documents/issues/28) |
| NH | Nhập hàng | A1 Đề nghị nhập, A2 Phiếu nhận, B4 Phiếu trả NCC | Thành | [#29](https://github.com/DA-EC-System/Documents/issues/29) |
| TK | Tồn kho | B2 Tồn, B3 Phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý, kiểm hàng về) | Thành | [#29](https://github.com/DA-EC-System/Documents/issues/29) |
| TH | Trả hàng | D3 Yêu cầu trả | Khoa | [#31](https://github.com/DA-EC-System/Documents/issues/31) |
| TI | Tiền | D4.1 Sổ tiền và lãi theo đơn, D4.2 Trạng thái thanh toán của đơn, D4.3 Đối soát, D4.4 Phiên bản cấu hình phí, thuế, ngưỡng lệch | Thành | [#29](https://github.com/DA-EC-System/Documents/issues/29) |

Rà chéo toàn bộ story theo màn FE và ca kiểm thử: Khoa, [#32](https://github.com/DA-EC-System/Documents/issues/32). Kết quả rà ghi ở mục 8.

## 6. Story theo epic

### 6.1 CT. Công ty và người dùng

> Khoa, [#30](https://github.com/DA-EC-System/Documents/issues/30). Căn cứ chung: [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6 (onboarding), [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11 (vai trò, tách nhiệm), [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 2–4, `BE/src/modules/core/staff/CLAUDE.md`. CT chưa có sơ đồ trạng thái nên chưa có ca ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md) (chỉ lời mời có máy trạng thái `open → claimed → pending → approved | rejected`); tiêu chí dưới đây là nguồn để viết ca. Hiện trạng đối chiếu code ngày 30/10/2026.

**Danh sách**

| Mã | Story | Vai trò | Hiện trạng |
|---|---|---|---|
| US-CT-01 | Đăng ký công ty | CEO | Có |
| US-CT-02 | Đăng nhập và chọn công ty | Mọi người | Có |
| US-CT-03 | Biết việc cần làm khi vào công ty | Mọi người | Có |
| US-CT-04 | Bật, tắt phân hệ | CEO | Có |
| US-CT-05 | Tạo link mời nhân viên | CEO, Admin | **Lệch**: BE có `POST /invitations`; FE còn gọi `POST /identity/staff` (mời kèm mật khẩu tạm), BE không có route này |
| US-CT-06 | Tham gia công ty qua link mời | Người được mời | BE có `/join/*`; **FE chưa có trang** |
| US-CT-07 | Duyệt yêu cầu tham gia | CEO, Admin | BE có; FE chưa có danh sách chờ duyệt |
| US-CT-08 | Đổi vai trò, khoá nhân viên | CEO, Admin | Có |
| US-CT-09 | Tạo vai trò tuỳ biến | CEO, Admin | Có |
| US-CT-10 | Xem nhật ký thao tác | CEO, Admin | Có |
| US-CT-11 | Quản trị nền tảng xem và khoá công ty | Quản trị nền tảng | Có |

Để sau, nhóm xét lại khi implement (chưa viết story):
- Checklist thiết lập lần đầu ở trang chủ công ty ([24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.5).
- Xác thực hai lớp: ngoài MVP; BE mới có token mục đích `mfa`, chưa có TOTP.

#### US-CT-01. Đăng ký công ty

Là **chủ shop**, tôi muốn đăng ký một công ty trên Commerio, để bắt đầu quản lý hàng và gian hàng của mình.

- **Màn hình:** `/register`
- **Quyền:** công khai, có giới hạn tần suất
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.1 bước 1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Email chưa có tài khoản | Gửi form đăng ký hợp lệ | Một giao dịch tạo công ty, tài khoản, các phân hệ mặc định, gán vai trò CEO, ghi nhật ký; chuyển về `/login`, email điền sẵn (`RegisterPage`; [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.1 bước 2 là đăng nhập) | (chưa có ca) |
| 2 | Email đã có tài khoản | Đăng ký | Từ chối, báo email đã dùng; không tạo gì | (chưa có ca) |
| 3 | Bước nào trong giao dịch lỗi | Đăng ký | Không còn công ty hay tài khoản dở dang | (chưa có ca) |

#### US-CT-02. Đăng nhập và chọn công ty

Là **người dùng**, tôi muốn đăng nhập bằng mật khẩu hoặc Google rồi chọn công ty, để làm việc đúng công ty mình thuộc.

- **Màn hình:** `/login`, `/select-company`, rồi `/` (trang chủ công ty)
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.1 bước 2–3, mục 6.3 bước 4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Tài khoản thuộc hai công ty | Đăng nhập | Hiện danh sách công ty; chọn xong nhận token gắn công ty đó | (chưa có ca) |
| 2 | Tài khoản thuộc một công ty | Đăng nhập | Vào thẳng `/` (trang chủ công ty) | (chưa có ca) |
| 3 | Email Google chưa có tài khoản | Đăng nhập Google | Từ chối; Google không tự tạo tài khoản | (chưa có ca) |
| 4 | Membership bị khoá | Gọi API bất kỳ | 403 `account_locked`, có hiệu lực ngay (không chờ token hết hạn) | (chưa có ca) |
| 5 | Tài khoản quản trị nền tảng | Đăng nhập | Vào `/platform`, không có khu công ty | (chưa có ca) |

#### US-CT-03. Biết việc cần làm khi vào công ty

Là **nhân viên**, tôi muốn thấy các chứng từ đang tới hạn mà mình xử lý được, để không bỏ sót việc.

- **Màn hình:** `/` (trang chủ công ty) (`CompanyHomePage`, `TaskList`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có chứng từ tới hạn mà người xem có quyền | Vào trang chủ | Hiện trong Việc cần làm, nhãn Quá hạn / Sắp tới hạn / Còn hạn, bấm mở chứng từ | (chưa có ca) |
| 2 | Người xem không có quyền với chứng từ | Vào trang chủ | Không thấy việc đó | (chưa có ca) |

#### US-CT-04. Bật, tắt phân hệ

Là **CEO**, tôi muốn bật hoặc tắt từng phân hệ, để nhân viên chỉ thấy phần công ty đang dùng.

- **Màn hình:** `/admin/modules`
- **Quyền:** `platform.module.manage` (chỉ CEO)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phân hệ đang bật | CEO tắt | Menu và route của phân hệ ẩn với mọi người; API của phân hệ từ chối | (chưa có ca) |
| 2 | Admin | Mở trang phân hệ | Không thấy nút bật/tắt; gọi API nhận 403 | (chưa có ca) |
| 3 | Phân hệ đã có dữ liệu | Tắt | 409 `module_has_data`, không tắt | (chưa có ca) |
| 4 | Phân hệ lõi (không thuộc danh sách tuỳ chọn) | Gọi API | 404 `module_not_found`; trang chỉ liệt kê phân hệ tuỳ chọn | (chưa có ca) |
| 5 | Phiên khác vừa đổi | Bấm lại | 409 `module_state_changed` kèm trạng thái mới | (chưa có ca) |

#### US-CT-05. Tạo link mời nhân viên

Là **Admin**, tôi muốn tạo link mời kèm vai trò sẽ gán, để nhân viên tự đăng ký mà tôi không phải gửi mật khẩu.

- **Màn hình:** `/admin/staff` (`InviteStaffDialog`)
- **Quyền:** `identity.account.manage`
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.5 dòng "Mời nhân viên", `staff/CLAUDE.md` mục Luồng mời

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Admin chọn vai trò Sale | Tạo link | Nhận link `/tham-gia#<token>` hạn 72 giờ; nhật ký ghi `create` lời mời | (chưa có ca) |
| 2 | Admin chọn vai trò có quyền Admin không có | Tạo link | 403 `permission_not_held` | (chưa có ca) |
| 3 | Bất kỳ | Chọn vai trò CEO | 403 `protected_account` | (chưa có ca) |

**Ghi chú:** FE đổi từ `POST /identity/staff` sang `POST /identity/invitations`, hiện link để sao chép.

#### US-CT-06. Tham gia công ty qua link mời

Là **người được mời**, tôi muốn mở link, xác minh email và đặt mật khẩu, để gửi yêu cầu vào công ty.

- **Màn hình:** `/tham-gia#<token>` (công khai, **chưa có trang FE**)
- **Căn cứ:** `staff/CLAUDE.md` mục Luồng mời

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Link còn hạn | Mở link | Thấy tên công ty, form email và họ tên | (chưa có ca) |
| 2 | Đã gửi email | Xin mã | Thư chứa mã OTP; giao diện không hiện mã | (chưa có ca) |
| 3 | Nhập đúng mã, email mới | Đặt mật khẩu và nộp | Yêu cầu sang `pending`, hiện "chờ duyệt"; chưa tạo tài khoản | (chưa có ca) |
| 4 | Nhập đúng mã, email đã có tài khoản | Nộp | Kiểm mật khẩu hiện có, không đổi mật khẩu | (chưa có ca) |
| 5 | Email đã là thành viên | Nhập mã | 409 `already_member` | (chưa có ca) |
| 6 | Nhập sai mã nhiều lần, hoặc xin mã liên tục |  | 429; bộ đếm theo email không bị người khác đốt | (chưa có ca) |
| 7 | Link hết hạn hoặc sai | Mở link | 410 hoặc 422; không trả 401 | (chưa có ca) |

#### US-CT-07. Duyệt yêu cầu tham gia

Là **Admin**, tôi muốn duyệt hoặc từ chối người đã đăng ký qua link, để chỉ đúng người vào công ty.

- **Màn hình:** `/admin/staff`, thêm tab "Chờ duyệt" (**chưa có**)
- **Quyền:** `identity.account.manage` (duyệt), `identity.account.view` (xem)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu `pending` | Duyệt | Tạo tài khoản (nếu mới), membership, gán vai trò của link; người đó đăng nhập được | (chưa có ca) |
| 2 | Vai trò của link đã bị xoá | Duyệt | 409 `invitation_outdated` | (chưa có ca) |
| 3 | Link đã hết hạn | Duyệt | Vẫn duyệt được | (chưa có ca) |
| 4 | Yêu cầu `pending` | Từ chối | Không tạo gì; nhật ký ghi `update` | (chưa có ca) |
| 5 | Cầm link nhưng chưa được duyệt | Đăng nhập | Không vào được công ty | (chưa có ca) |

#### US-CT-08. Đổi vai trò, khoá nhân viên

Là **Admin**, tôi muốn đổi vai trò hoặc khoá một nhân viên, để quyền luôn khớp việc người đó đang làm.

- **Màn hình:** `/admin/staff` (`EditStaffRolesDialog`)
- **Quyền:** `identity.account.manage`
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.2 bước 4, [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) E75

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Nhân viên Sale | Admin thêm vai trò Kho | Lưu theo `version`; nhật ký ghi vai trò trước và sau | (chưa có ca) |
| 2 | Đích là CEO hoặc chính mình | Đổi vai trò, khoá | 403 `protected_account` | (chưa có ca) |
| 3 | Hai Admin sửa cùng lúc | Người sau lưu | 409 `version_conflict` kèm bản mới nhất | (chưa có ca) |
| 4 | Nhân viên còn phiếu đang làm | Khoá | Phiếu vẫn còn, người có quyền khác làm tiếp | (chưa có ca) |

#### US-CT-09. Tạo vai trò tuỳ biến

Là **Admin**, tôi muốn tạo vai trò với tập quyền chọn từ danh sách, để phân việc sát cách công ty vận hành.

- **Màn hình:** `/admin/roles` (`RolesPage`, `RoleFormDialog`)
- **Quyền:** `identity.role.manage`

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Admin | Tạo vai trò chỉ gồm quyền mình có | Lưu được | (chưa có ca) |
| 2 | Admin | Chọn quyền mình không có (ví dụ `inventory.cost.view`) | 403 `permission_not_held` | (chưa có ca) |
| 3 | Vai trò có sẵn (CEO, Admin, Sale, Kho, Mua hàng) | Sửa, xoá | 403 `builtin_role` | (chưa có ca) |

#### US-CT-10. Xem nhật ký thao tác

Là **CEO**, tôi muốn xem ai làm gì, lúc nào, để truy được sai sót và các lần tự duyệt.

- **Màn hình:** `/admin/audit-logs`
- **Quyền:** `platform.audit.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11 (ngoại lệ tự duyệt gắn nhãn)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có thao tác ghi | Mở nhật ký | Thấy người làm, thời gian (giờ Việt Nam), đối tượng, trước/sau | (chưa có ca) |
| 2 | CEO tự duyệt phiếu mình lập | Xem nhật ký | Dòng đó có nhãn tự duyệt | (chưa có ca) |
| 3 | Sale | Mở trang | Không thấy menu; API 403 | (chưa có ca) |

#### US-CT-11. Quản trị nền tảng xem và khoá công ty

Là **quản trị nền tảng**, tôi muốn xem các công ty và khoá công ty vi phạm, để vận hành Commerio mà không đụng dữ liệu kinh doanh.

- **Màn hình:** `/platform/overview`, `/platform/companies`, `/platform/audit-logs`
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Công ty đang hoạt động | Khoá kèm lý do | Mọi thành viên của công ty bị chặn; nhật ký nền tảng ghi lại | (chưa có ca) |
| 2 | Quản trị nền tảng | Gọi API đơn, sản phẩm của một công ty | Bị chặn | (chưa có ca) |
| 3 | Người dùng công ty | Mở `/platform` | Không vào được | (chưa có ca) |

### 6.2 SP. Sản phẩm và giá

> Khoa, [#30](https://github.com/DA-EC-System/Documents/issues/30). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5 (sản phẩm), mục 6.2 (bộ lọc giá), mục 12 E15–E19; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 5, 17; sơ đồ B1. Hiện trạng đối chiếu code ngày 30/10/2026.

Giáp ranh với epic khác:
- SKU sinh ra khi CEO duyệt đề nghị nhập: **NH**.
- Đẩy lên sàn, listing, duyệt giá mới: **GH**.
- Phiên bản cấu hình phí, thuế: **TI** (D4.4).
- Ngưỡng tồn và cảnh báo dưới ngưỡng: **TK**.

**Danh sách**

| Mã | Story | Vai trò | Hiện trạng |
|---|---|---|---|
| US-SP-01 | Thiết lập danh mục, quy tắc SKU, thuộc tính | CEO, Admin | Có |
| US-SP-02 | Tạo sản phẩm có biến thể | CEO, Admin | Có; giới hạn 2 trục mới chặn ở DB (`position in (0, 1)`), service chưa trả lỗi rõ |
| US-SP-03 | Hoàn thiện thông tin sản phẩm | Admin | Có nhãn Chờ hoàn thiện; cần kiểm đủ trường bắt buộc [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.2 |
| US-SP-04 | Điền hàng loạt có gợi ý | Admin | **Chưa có** (bảng tính, Excel, giá trị gợi ý) |
| US-SP-05 | Thêm, bỏ biến thể | CEO, Admin | Có thêm và lưu trữ biến thể; luật đổi trục chưa kiểm |
| US-SP-06 | Tạm ngừng, ngừng nhập, bán lại | CEO, Admin | FE có; **BE chưa có route chuyển** (chỉ có lưu trữ) |
| US-SP-07 | Lưu trữ, khôi phục sản phẩm | CEO, Admin | BE lưu trữ không điều kiện; chưa kiểm điều kiện lưu trữ, chưa có `archive_blocked`, chưa có khôi phục |
| US-SP-08 | Tìm và lọc sản phẩm theo nhãn | Mọi vai trò có `catalog.product.view` | Có |
| US-SP-09 | Xem trước giá niêm yết theo gian hàng | Admin | (bỏ, trùng US-GH-09) |
| US-SP-10 | Cảnh báo listing rơi dưới đáy khi giá vốn đổi | Admin | (bỏ, trùng US-GH-09) |

Để sau, nhóm xét lại khi implement (chưa viết story):
- Nhập sản phẩm từ file bằng AI ([commerio-backend#121](https://github.com/DA-EC-System/commerio-backend/issues/121), [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 22): thuộc MVP nhưng chưa viết story.
- Xoá hẳn SKU "Chờ hoàn thiện" chưa có chứng từ ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.1): BE chưa có route xoá hẳn, `DELETE` hiện là lưu trữ.

#### US-SP-01. Thiết lập danh mục, quy tắc SKU, thuộc tính

Là **Admin**, tôi muốn tạo danh mục kèm quy tắc sinh mã SKU và các thuộc tính (màu, size), để sản phẩm tạo sau có mã đồng nhất và biến thể chọn từ danh sách sẵn.

- **Màn hình:** `/catalog/setup` (`CatalogSetupPage`, `CategoryFormDialog`, `AttributeFormDialog`)
- **Quyền:** `catalog.category.manage`

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Danh mục "Áo" có quy tắc `AO-{màu}-{size}` | Tạo sản phẩm thuộc "Áo" | Mã SKU sinh theo quy tắc | (chưa có ca) |
| 2 | Thuộc tính đang dùng ở biến thể | Xoá | Bị chặn | (chưa có ca) |
| 3 | Sale | Mở trang | Không thấy nút sửa; API 403 | (chưa có ca) |

#### US-SP-02. Tạo sản phẩm có biến thể

Là **Admin**, tôi muốn tạo một sản phẩm cha với tối đa 2 trục phân loại, để trên sàn nó là một sản phẩm nhiều phân loại.

- **Màn hình:** `/catalog/products/new` (`ProductFormPage`, `VariantBuilder`)
- **Quyền:** `catalog.product.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Trục Màu (Đỏ, Xanh) × Size (S, M, L) | Lưu | 1 sản phẩm cha, 6 SKU, mỗi SKU ở `selling` | (chưa có ca) |
| 2 | Mặt hàng không biến thể | Lưu | Sản phẩm cha có đúng 1 SKU, giao diện không hiện lớp cha | (chưa có ca) |
| 3 | Thêm trục thứ ba | Lưu | Bị chặn (giới hạn 2 trục theo TikTok Shop, Shopee) | (chưa có ca) |
| 4 | Hai SKU trùng tổ hợp giá trị | Lưu | Bị chặn | (chưa có ca) |
| 5 | Không ai chọn trạng thái | Tạo | SKU mặc định `selling` | (chưa có ca) |

#### US-SP-03. Hoàn thiện thông tin sản phẩm

Là **Admin**, tôi muốn thấy SKU nào còn thiếu thông tin và điền cho đủ, để sản phẩm sẵn sàng đẩy lên sàn.

- **Màn hình:** `/catalog/products/:productId`
- **Quyền:** `catalog.product.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.1 lớp 1, mục 5.2, E15, E16

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU thiếu cân nặng | Xem danh sách | Nhãn phụ "Chờ hoàn thiện"; mở ra thấy trường còn thiếu | (chưa có ca) |
| 2 | Điền đủ tên, SKU, danh mục, giá muốn bán, ngưỡng tồn, 1 ảnh, cân nặng, kích thước gói | Lưu | SKU "Sẵn sàng" | (chưa có ca) |
| 3 | Sản phẩm cha thiếu trường chung | Xem | Mọi SKU con "Chờ hoàn thiện" | (chưa có ca) |
| 4 | Hàng đã về mà sản phẩm chưa hoàn thiện | Ghi sổ phiếu nhận | Vẫn ghi sổ; báo "có tồn mà chưa bán" | (chưa có ca) |
| 5 | Thiếu danh mục sàn của Lazada | Xem trước đẩy lên Lazada | Chỉ chặn Lazada, sàn khác vẫn đẩy được | (chưa có ca) |
| 6 | SKU đã có listing hoặc chứng từ | Sửa mã SKU | Bị chặn | (chưa có ca) |
| 7 | Sản phẩm còn listing chưa gỡ | Xoá trống trường bắt buộc chung | Bị chặn | (chưa có ca) |
| 8 | Hai người sửa cùng lúc | Người sau lưu | 409 kèm bản mới nhất | (chưa có ca) |

#### US-SP-04. Điền hàng loạt có gợi ý

Là **Admin vừa nhận lô hàng mới**, tôi muốn sửa nhiều SKU cùng lúc dạng bảng và nhận giá trị gợi ý, để hoàn thiện nhanh thay vì mở từng sản phẩm.

- **Màn hình:** `/catalog` (chế độ sửa bảng, **chưa có**)
- **Quyền:** `catalog.product.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.3, [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 7 "Gợi ý điền tự động"

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU sinh từ đề nghị nhập | Mở bảng sửa | Tên, giá nhập, NCC lấy sẵn | (chưa có ca) |
| 2 | Danh mục có hệ số lãi 1,4, giá nhập 100.000 | Xem giá muốn bán | Gợi ý 140.000 (đã làm tròn), ghi rõ là "gợi ý" | (chưa có ca) |
| 3 | SKU có lịch sử bán | Xem ngưỡng tồn | Gợi ý `tốc độ bán/ngày × số ngày chờ hàng + tồn an toàn` | (chưa có ca) |
| 4 | SKU mới thêm vào cha có sẵn | Xem | Cân nặng, kích thước, giá chép từ SKU anh em gần nhất | (chưa có ca) |
| 5 | Giá trị gợi ý | Chưa xác nhận | Không lưu | (chưa có ca) |
| 6 | File Excel đúng mẫu | Nhập | Cập nhật hàng loạt; dòng lỗi báo riêng, dòng đúng vẫn lưu | (chưa có ca) |

#### US-SP-05. Thêm, bỏ biến thể

Là **Admin**, tôi muốn thêm màu mới hoặc bỏ một size khỏi sản phẩm đang bán, để danh mục hàng khớp với thực tế.

- **Màn hình:** `/catalog/products/:productId` (`AddVariantDialog`)
- **Quyền:** `catalog.product.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.4 "Sửa cấu trúc"

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Sản phẩm đã có trên gian hàng Lazada | Thêm SKU | SKU mới `not_listed` trên gian hàng đó; đẩy lên là thêm phân loại | (chưa có ca) |
| 2 | SKU có listing | Bỏ biến thể | SKU lưu trữ, listing `delisted` | (chưa có ca) |
| 3 | Sản phẩm đã đăng | Đổi trục phân loại | Bị chặn; gợi ý lập sản phẩm cha mới | (chưa có ca) |
| 4 | Đổi "Xanh" thành "Xanh navy" | Lưu | Được; tính là sửa nội dung listing | (chưa có ca) |

#### US-SP-06. Tạm ngừng, ngừng nhập, bán lại

Là **Admin**, tôi muốn tạm ngừng bán hoặc thôi nhập một SKU, để dừng bán trên mọi sàn mà không phải vào từng sàn.

- **Màn hình:** `/catalog/products/:productId` (`businessStatus.tsx`)
- **Quyền:** `catalog.product.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.1 lớp 2, E25

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU `selling` có listing `live` | Tạm ngừng | `paused`; mọi listing `live` → `hidden` | [B1-01](kiem-thu/ca-theo-so-do.md#b1) |
| 2 | SKU `paused` | Listing vừa được sàn duyệt lên `live` | Tự ẩn ngay (E25) | (chưa có ca) |
| 3 | SKU `paused` | Bỏ tạm ngừng | `selling`; listing `hidden` → `live` | [B1-03](kiem-thu/ca-theo-so-do.md#b1) |
| 4 | SKU `selling` | Ngừng nhập | `discontinued`; vẫn bán hết tồn, không lập được đề nghị nhập mới | [B1-04](kiem-thu/ca-theo-so-do.md#b1) |
| 5 | SKU `discontinued` | Tạm ngừng | `paused` | [B1-02](kiem-thu/ca-theo-so-do.md#b1) |
| 6 | SKU `paused` | Ngừng nhập | `discontinued` | [B1-05](kiem-thu/ca-theo-so-do.md#b1) |
| 7 | SKU `discontinued` | Nhập lại | `selling` | [B1-06](kiem-thu/ca-theo-so-do.md#b1) |
| 8 | Sale, Kho, Mua hàng | Gọi bất kỳ thao tác chuyển | 403 `forbidden` | [B1-01q](kiem-thu/ca-theo-so-do.md#b1)…[B1-06q](kiem-thu/ca-theo-so-do.md#b1) |
| 9 | Thao tác không hợp lệ với trạng thái hiện tại (ví dụ `unpause` khi đang `selling`) | Gọi | 409 `invalid_transition`, trạng thái không đổi | [B1-X01](kiem-thu/ca-theo-so-do.md#b1)…[B1-X04](kiem-thu/ca-theo-so-do.md#b1) |
| 10 | Sản phẩm cha 6 SKU | Tạm ngừng ở cha | Thao tác hàng loạt; nhãn cha "Tạm ngừng 6/6" | (chưa có ca) |

#### US-SP-07. Lưu trữ, khôi phục sản phẩm

Là **Admin**, tôi muốn lưu trữ mẫu đã bỏ hẳn, để danh sách gọn mà lịch sử chứng từ vẫn còn.

- **Màn hình:** `/catalog/products/:productId`
- **Quyền:** `catalog.product.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.1 "Điều kiện lưu trữ", N8

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU `discontinued`, tồn = 0, không đơn mở | Lưu trữ | `archived`; gỡ mọi listing; ẩn khỏi danh sách | [B1-07](kiem-thu/ca-theo-so-do.md#b1) |
| 2 | Còn tồn hoặc đơn mở | Lưu trữ | 409 `archive_blocked`, liệt kê lý do chặn | [B1-07g](kiem-thu/ca-theo-so-do.md#b1) |
| 3 | SKU `archived` | Khôi phục | `discontinued` | [B1-08](kiem-thu/ca-theo-so-do.md#b1) |
| 4 | SKU `archived` | Hàng hoàn về | Tự khôi phục `discontinued`, bật cờ Cần xử lý | (chưa có ca) |

#### US-SP-08. Tìm và lọc sản phẩm theo nhãn

Là **nhân viên**, tôi muốn tìm sản phẩm và lọc theo nhãn, để biết ngay mặt hàng nào đang bán, đang lỗi trên sàn, hay còn thiếu thông tin.

- **Màn hình:** `/catalog` (`ProductListPage`)
- **Quyền:** `catalog.product.view` (mọi vai trò có sẵn)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.1 "Hiển thị"

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU `selling`, có listing `live` | Xem | Nhãn chính "Đang bán" | (chưa có ca) |
| 2 | Có listing `live` và một listing `rejected` | Xem | Nhãn chính "Đang bán", nhãn phụ "Có lỗi" | (chưa có ca) |
| 3 | Cha có 4/6 SKU đang bán | Xem | "Đang bán 4/6" | (chưa có ca) |
| 4 | Mọi SKU `archived` | Xem danh sách mặc định | Cha không hiện | (chưa có ca) |
| 5 | Sale | Mở sản phẩm | Không thấy giá vốn (chỉ CEO có `inventory.cost.view`) | (chưa có ca) |

#### US-SP-09. Xem trước giá niêm yết theo gian hàng (bỏ, trùng US-GH-09)

Tiêu chí hộ kinh doanh cộng thuế sàn, cảnh báo phí > 50% và ghi chú không hiện giá vốn đã chuyển sang US-GH-09.

#### US-SP-10. Cảnh báo listing rơi dưới đáy khi giá vốn đổi (bỏ, trùng US-GH-09)

US-GH-09 tiêu chí 3, 4 đã gồm tính lại khi đầu vào đổi và cảnh báo rơi dưới đáy.

### 6.3 GH. Gian hàng và lên sàn

> Thành, [#27](https://github.com/DA-EC-System/Documents/issues/27). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18, sơ đồ C1 (gian hàng), C2 (listing). Điểm khác nhau giữa các sàn đi qua `capabilities` của gian hàng: `listingReview` (sàn duyệt listing trước khi bán), `hideBy` (ẩn bằng tắt sản phẩm hay bằng tồn 0). Cột **Cho** ghi "Lazada" khi tiêu chí kiểm trên shop thử Lazada thật, "giả lập" khi kiểm trên sàn giả lập (WireMock, [commerio-backend#115](https://github.com/DA-EC-System/commerio-backend/issues/115)).

#### US-GH-01. Kết nối gian hàng qua OAuth

Là **Admin**, tôi muốn kết nối gian hàng trên sàn với công ty bằng cách uỷ quyền trên trang của sàn, để Commerio đọc được sản phẩm, đơn và đẩy được tồn, giá mà không cần giữ mật khẩu shop.

- **Màn hình:** `/channel/shops` (danh sách, khu Kết nối gian hàng), `/channel/:platform/callback` (sàn trả về)
- **Quyền:** `channel.shop.connect`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.1, 18.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Môi trường có adapter Lazada đủ cấu hình OAuth | Admin mở `/channel/shops` | Khu Kết nối chỉ hiện các sàn API trả về, nút theo `methods`; không có sàn nào thì báo "Chưa có sàn nào được bật" | (chưa có ca) |
| 2 | Lazada | Admin bấm Kết nối, uỷ quyền trên sàn | Sàn trả về callback; gian hàng mới tạo ở Đang kết nối, FE mở trang thiết lập (US-GH-03) | (chưa có ca) |
| 3 | Một lần uỷ quyền gắn nhiều shop (giả lập tài khoản chính) | Callback trả về | Mọi shop được tạo; FE về danh sách thay vì mở thiết lập | (chưa có ca) |
| 4 | Người dùng bấm từ chối trên trang sàn | Sàn trả về kèm `error` | FE báo đã huỷ uỷ quyền, không gọi BE | (chưa có ca) |
| 5 | Mở trang uỷ quyền quá 10 phút mới quay về | Callback gọi BE | 422 `oauth_state_invalid`, báo phiên kết nối hết hạn | (chưa có ca) |
| 6 | Shop đang gắn với công ty khác, chưa ngắt | Callback gọi BE | 409 `shop_connected_elsewhere`, không tạo gian hàng | (chưa có ca) |
| 7 | Đăng nhập bằng Sale, Kho hoặc Mua hàng | Mở `/channel/shops` | Không thấy khu Kết nối; gọi API nhận 403 | (chưa có ca) |

**Ghi chú:** OAuth lần đầu tạo gian hàng ở `connecting`, chưa phải một mũi tên trên sơ đồ C1 nên chưa có ca; [#32](https://github.com/DA-EC-System/Documents/issues/32) cần thêm.

#### US-GH-02. Kết nối gian hàng bằng token dán tay

Là **Admin**, tôi muốn kết nối gian hàng bằng access token lấy trên console của sàn, để nối được shop thử không có mật khẩu đăng nhập.

- **Màn hình:** `/channel/shops` (biểu mẫu Nhập access token)
- **Quyền:** `channel.shop.connect`
- **Căn cứ:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.4 (`POST /channel/shops/:platform/token`); [tich-hop-san/lazada.md](tich-hop-san/lazada.md) mục 2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, sàn có `methods` chứa `token` | Admin dán access token và refresh token | Gian hàng tạo ở Đang kết nối, có hạn token; FE mở thiết lập | (chưa có ca) |
| 2 | Lazada | Admin chỉ dán access token | Gian hàng tạo được, không có hạn; hết hạn thì phải dán token mới | (chưa có ca) |
| 3 | Token sai | Admin bấm Kết nối | Báo sàn từ chối token, không tạo gian hàng | (chưa có ca) |

#### US-GH-03. Thiết lập gian hàng lần đầu

Là **Admin**, tôi muốn ghép các sản phẩm shop đã bán sẵn trên sàn với SKU ở Commerio và chọn cách xử lý tồn đầu kỳ, để gian hàng bắt đầu đồng bộ mà không đẩy nhầm tồn 0 lên sàn.

- **Màn hình:** `/channel/shops/:id/setup` (các bước: ghép listing có sẵn, tồn đầu kỳ, xác nhận mốc kéo đơn, hoàn tất)
- **Quyền:** `channel.shop.connect`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Kết nối lần đầu); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.2, 18.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Đang kết nối, sàn có SKU người bán trùng SKU Commerio | Admin mở thiết lập | Bảng gợi ý ghép: SKU sàn, SKU Commerio, khả dụng, tồn trên sàn | (chưa có ca) |
| 2 | Admin đã chọn cách xử lý tồn đầu kỳ | Sang bước Mốc kéo đơn | Hiện mốc do BE đề xuất kèm câu giải thích: đơn bàn giao trước mốc chỉ lưu, sau mốc trừ tồn. Admin không sửa được mốc, chỉ xác nhận hoặc quay lại đổi cách xử lý tồn | (chưa có ca) |
| 3 | Admin chọn các dòng ghép, tồn đầu kỳ `push`, xác nhận mốc | Bấm Hoàn tất | Mỗi dòng thành listing Đang hiển thị (không đẩy lại); khả dụng được đẩy lên sàn; gian hàng sang Hoạt động; mốc kéo đơn là lúc hoàn tất | [C1-01](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Admin chọn tồn đầu kỳ `stocktake`, xác nhận mốc | Bấm Hoàn tất | SKU lệch số giữ đồng bộ tồn ở Chờ; sinh phiếu kiểm kê nháp cho các SKU đó; mốc kéo đơn là thời điểm đếm; phiếu ghi sổ mới đẩy tồn | (chưa có ca) |
| 5 | Admin chưa xác nhận mốc | Bấm Hoàn tất | Không cho hoàn tất, báo cần xác nhận mốc kéo đơn | (chưa có ca) |
| 6 | Thiết lập xong | Hệ thống kéo đơn còn mở | Kiện chưa bàn giao được giữ hàng; kiện bàn giao trước mốc chỉ lưu; kiện bàn giao sau mốc trừ tồn | (chưa có ca) |
| 7 | Gian hàng đã Hoạt động | Gọi lại thiết lập | 409 `invalid_transition` | [C1-X02](kiem-thu/ca-theo-so-do.md#c1) |
| 8 | Đăng nhập Sale, Kho hoặc Mua hàng | Hoàn tất thiết lập | 403 | [C1-01q](kiem-thu/ca-theo-so-do.md#c1) |

**Ghi chú:**
- Mốc kéo đơn: BE quyết, người dùng xác nhận (chốt 30/10/2026). BE trả mốc đề xuất ở `GET /channel/shops/:id/setup`, FE hiện để Admin xác nhận, không cho sửa ([commerio-backend#169](https://github.com/DA-EC-System/commerio-backend/issues/169)). FE hiện còn ô "Kéo đơn từ ngày" cho chọn tự do, phải đổi thành bước xem và xác nhận.
- `stocktake` chờ phiếu kiểm kê ([commerio-backend#112](https://github.com/DA-EC-System/commerio-backend/issues/112)); trước đó BE trả 422 `errors.openingStock`.

#### US-GH-04. Ghép SKU sàn với biến thể

Là **Admin**, tôi muốn tự ghép SKU trên sàn với biến thể ở Commerio khi mã không trùng nhau, để đơn về trừ đúng tồn và tồn, giá đẩy đúng sản phẩm.

- **Màn hình:** `/channel/shops/:id` (cột SKU sàn, hộp thoại Ghép SKU sàn với biến thể)
- **Quyền:** `channel.listing.manage`; ghép sang "không quản tồn" hoặc đổi ghép đã có đơn cần CEO duyệt
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4 (Ghép listing có sẵn), mục 11

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có SKU sàn chưa ghép | Admin chọn biến thể, Lưu ghép | Tạo listing Đang hiển thị, không đẩy lại; dòng hiện "Đã ghép" | (chưa có ca) |
| 2 | SKU đã ghép, đã có đơn dùng ghép này | Admin đổi ghép sang biến thể khác | Chờ CEO duyệt mới đổi | (chưa có ca) |
| 3 | Mọi SKU sàn đã ghép | Admin mở hộp thoại | Báo "Mọi SKU trên sàn đã được ghép" | (chưa có ca) |

**Ghi chú:** chỉ CEO, Admin được ghép (chốt 30/10/2026): ghép sai thì đơn trừ nhầm tồn và tồn trên sàn lệch. [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11 đã sửa theo, bỏ Sale khỏi việc ghép SKU.

#### US-GH-05. Ghép danh mục với danh mục sàn

Là **Admin**, tôi muốn ghép mỗi danh mục Commerio với một danh mục lá của sàn và điền thuộc tính bắt buộc một lần, để mọi sản phẩm trong danh mục đẩy lên được mà không phải khai lại.

- **Màn hình:** `/channel/shops/:id` (khu Ghép danh mục). BE đã có API, FE làm ở [FE#105](https://github.com/DA-EC-System/FE/issues/105)
- **Quyền:** `channel.listing.manage`
- **Căn cứ:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5 (Ghép danh mục)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada | Admin gõ tìm danh mục sàn | Hiện tối đa 50 danh mục lá, tên là cả đường dẫn | (chưa có ca) |
| 2 | Đã chọn danh mục lá | Admin điền đủ thuộc tính bắt buộc, lưu | Lưu ghép; sản phẩm thuộc danh mục hết lỗi `category_unmapped` | (chưa có ca) |
| 3 | Thiếu thuộc tính bắt buộc hoặc chọn ngoài danh sách | Lưu | 422, báo đúng thuộc tính | (chưa có ca) |
| 4 | Người khác vừa sửa ghép này | Lưu bằng `version` cũ | 409, nhận bản mới nhất | (chưa có ca) |

#### US-GH-06. Đẩy sản phẩm lên sàn

Là **Admin**, tôi muốn chọn nhiều biến thể và đẩy lên một gian hàng, xem kết quả từng dòng, để đưa hàng mới lên bán mà biết ngay dòng nào lỗi, vì sao.

- **Màn hình:** `/channel/shops/:id` (chọn dòng, Đẩy lên sàn, Đẩy lại)
- **Quyền:** `channel.listing.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.3, 6.4; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, 18.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Hoạt động, chọn 1–20 biến thể có giá, ảnh, kích thước gói, danh mục đã ghép | Admin bấm Đẩy lên sàn | Mỗi dòng sang Đang đẩy rồi nhận kết quả của riêng dòng đó | [C2-01](kiem-thu/ca-theo-so-do.md#c2)…[C2-05](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Lazada, sàn cho bán ngay | Sàn trả kết quả | Listing sang Đang hiển thị | [C2-06](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Gian hàng có `listingReview` | Sàn trả kết quả | Listing sang Chờ sàn duyệt | [C2-07](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Dòng thiếu giá, ảnh, kích thước hoặc chưa ghép danh mục | Đẩy | Dòng đó báo `price_missing`, `images_missing`, `dimensions_missing` hoặc `category_unmapped`; các dòng khác vẫn đẩy | (chưa có ca) |
| 5 | Sàn từ chối dữ liệu | Đẩy | Listing sang Lỗi đẩy, hiện nguyên văn câu của sàn | [C2-08](kiem-thu/ca-theo-so-do.md#c2) |
| 6 | Giả lập: sàn lỗi tạm | Đẩy | Tự thử lại tối đa 5 lần; quá 30 phút chưa xong thì Lỗi đẩy | [C2-08](kiem-thu/ca-theo-so-do.md#c2) |
| 7 | Listing Đang đẩy hoặc Sàn khoá | Đẩy lại | Dòng báo `push_in_progress` hoặc `platform_hold` | [C2-X06](kiem-thu/ca-theo-so-do.md#c2) |
| 8 | Đăng nhập Sale, Kho hoặc Mua hàng | Gọi đẩy | 403 | [C2-01q](kiem-thu/ca-theo-so-do.md#c2)…[C2-05q](kiem-thu/ca-theo-so-do.md#c2) |

**Ghi chú:**
- Màn xem trước theo sản phẩm cha ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.3: giá niêm yết, thực nhận, biên lãi, tồn sẽ đẩy) chưa có.
- Bản hiện tại đẩy mỗi SKU thành một sản phẩm trên sàn, chưa gom phân loại ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5).

#### US-GH-07. Theo dõi kết quả duyệt và khoá từ sàn

Là **Hệ thống**, tôi muốn đọc trạng thái listing trên sàn và cập nhật về Commerio, để Admin thấy listing nào đã bán được, bị từ chối hay bị khoá mà không phải mở Seller Center.

- **Màn hình:** `/channel/shops/:id` (cột Trạng thái, lý do từ chối, nhãn "Sàn đang khoá listing")
- **Quyền:** bước của hệ thống; người dùng gọi thì 409
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, 18.5 (Đồng bộ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Listing Chờ sàn duyệt | Sàn duyệt | Mọi SKU cùng sản phẩm sàn sang Đang hiển thị | [C2-09](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Listing Chờ sàn duyệt | Sàn từ chối | Sang Sàn từ chối, hiện lý do; Admin sửa rồi đẩy lại được | [C2-10](kiem-thu/ca-theo-so-do.md#c2), [C2-02](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Listing Đang hiển thị hoặc Đã ẩn | Sàn khoá | Sang Sàn khoá, hiện lý do | [C2-11](kiem-thu/ca-theo-so-do.md#c2), [C2-12](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Listing Sàn khoá | Sàn gỡ khoá | Về Đang hiển thị, không cần đẩy lại | [C2-13](kiem-thu/ca-theo-so-do.md#c2) |
| 5 | Listing kẹt Đang đẩy quá 30 phút | Lượt đồng bộ chạy | Sang Lỗi đẩy | [C2-08](kiem-thu/ca-theo-so-do.md#c2) |
| 6 | Người dùng gọi thẳng các bước này | | 409 `invalid_transition` | [C2-06x](kiem-thu/ca-theo-so-do.md#c2)…[C2-13x](kiem-thu/ca-theo-so-do.md#c2) |

#### US-GH-08. Đồng bộ tồn và giá lên sàn

Là **Admin**, tôi muốn tồn và giá trên sàn luôn theo số ở Commerio, và biết SKU nào đẩy lỗi, để không bán quá số hàng có và không bán sai giá.

- **Màn hình:** `/channel/shops/:id` (nhãn "Đẩy tồn lỗi", "Đẩy giá lỗi", "Giá đã đổi, chưa đẩy"); `/channel/shops` (nút Đồng bộ)
- **Quyền:** `channel.shop.sync` cho nút đồng bộ tay; đẩy định kỳ là bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.5; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5 (Đồng bộ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Khả dụng của SKU đổi (nhận hàng, giữ hàng cho đơn) | Lượt đồng bộ chạy | Đẩy số khả dụng mới nhất cho mọi listing còn trên sàn; đồng bộ tồn về Đã đồng bộ | (chưa có ca) |
| 2 | Lazada, đẩy theo lô có một SKU bị sàn từ chối | Đồng bộ | Chỉ SKU đó báo lỗi, kèm câu của sàn; SKU khác vẫn Đã đồng bộ | (chưa có ca) |
| 3 | Đối chiếu 15 phút: tồn trên sàn cao hơn khả dụng | Đối chiếu | Đẩy giảm ngay | (chưa có ca) |
| 4 | Đối chiếu: tồn trên sàn thấp hơn khả dụng | Đối chiếu hai lần liền vẫn lệch | Lần thứ hai mới đẩy tăng; lệch lặp lại thì bật cờ "Lệch tồn" | (chưa có ca) |
| 5 | Gian hàng Cần kết nối lại | Khả dụng đổi | Việc đẩy vào hàng chờ, chạy khi kết nối lại | (chưa có ca) |

**Ghi chú:** đồng bộ định kỳ chờ việc nền [commerio-backend#102](https://github.com/DA-EC-System/commerio-backend/issues/102); trước đó chạy bằng nút đồng bộ tay.

#### US-GH-09. Đặt giá theo từng gian hàng

Là **Admin**, tôi muốn nhập giá muốn thực nhận rồi để hệ thống tính giá niêm yết theo phí của từng gian hàng, để mỗi sàn bán ra đều đạt biên lãi tối thiểu.

- **Màn hình:** `/pricing`, `/pricing/:pricelistId` (bảng giá); `/channel/shops/:id` (cột Giá gian hàng, Giá trên sàn)
- **Quyền:** `pricing.pricelist.manage`; duyệt giá mới trước khi đẩy; cấu hình phí và biên tối thiểu do CEO duyệt (epic TI, D4.4)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.2, 6.5 (Giá)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng có cấu hình phí đã duyệt | Admin nhập giá muốn bán | Hiện giá niêm yết sau bù phí và làm tròn, thực nhận, có qua đáy không | (chưa có ca) |
| 2 | Thực nhận dưới `giá vốn × (1 + biên tối thiểu)` | Lưu, kể cả giá ghi đè tay | Dòng bị chặn, không đẩy được | (chưa có ca) |
| 3 | Cấu hình phí hoặc giá muốn bán đổi | Hệ thống tính lại | Ra giá mới chờ xác nhận; Admin xác nhận mới đẩy | (chưa có ca) |
| 4 | Giá vốn tăng làm listing đang bán rơi dưới đáy | Hệ thống kiểm lại | Cảnh báo, đề xuất giá mới, không tự đổi | (chưa có ca) |
| 5 | Sàn từ chối giá (đang khuyến mãi) | Đẩy giá | Giữ giá cũ, báo Admin | (chưa có ca) |
| 6 | Công ty là hộ kinh doanh | Xem giá niêm yết | Tổng phí % cộng 1,5% thuế sàn khấu trừ | (chưa có ca) |
| 7 | Tổng phí % > 50% | Xem giá niêm yết | Cảnh báo có thể nhập nhầm | (chưa có ca) |

**Ghi chú:** BE hiện đẩy giá chuẩn (`priceSource: 'standard'`, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5). Bộ lọc giá theo gian hàng chưa có code. Admin không có `inventory.cost.view`, nên màn chỉ hiện "dưới đáy" hay "qua đáy", không hiện giá vốn và con số đáy.

#### US-GH-10. Ẩn, hiện listing theo trạng thái sản phẩm

Là **Admin**, tôi muốn khi tạm ngừng bán một SKU thì listing của nó tự ẩn trên mọi sàn, bỏ tạm ngừng thì hiện lại, để không phải vào từng sàn tắt tay.

- **Màn hình:** `/catalog/products/:id` (đổi trạng thái kinh doanh); `/channel/shops/:id` (nhãn "Đã ẩn trên sàn", "Sàn không ẩn riêng phân loại: đã đẩy tồn 0")
- **Quyền:** `catalog.product.manage` để đổi trạng thái SKU; ẩn, hiện listing là bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4 (Theo sản phẩm cha); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Listing Đang hiển thị, gian hàng có `hideBy = deactivate` | Admin tạm ngừng SKU | Listing sang Đã ẩn, sản phẩm tắt trên sàn | [C2-14](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Gian hàng có `hideBy = zero_stock` | Admin tạm ngừng SKU | Listing sang Đã ẩn, đẩy tồn 0 lên sàn | [C2-14](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Listing Đã ẩn | Admin bỏ tạm ngừng | Về Đang hiển thị, đẩy lại khả dụng | [C2-15](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Người dùng gọi thẳng `hide`, `unhide` | | 409 `invalid_transition` | [C2-14x](kiem-thu/ca-theo-so-do.md#c2), [C2-15x](kiem-thu/ca-theo-so-do.md#c2) |

#### US-GH-11. Gỡ listing khỏi sàn

Là **Admin**, tôi muốn gỡ một listing khỏi gian hàng, để thôi bán SKU đó trên sàn này mà vẫn bán ở sàn khác.

- **Màn hình:** `/channel/shops/:id` (Gỡ khỏi sàn)
- **Quyền:** `channel.listing.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Listing ở mọi trạng thái còn trên sàn trừ Đang đẩy | Admin xác nhận gỡ | Tắt sản phẩm trên sàn, listing sang Đã gỡ; vẫn giữ ghép để đẩy lại sau | [C2-16](kiem-thu/ca-theo-so-do.md#c2)…[C2-21](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Listing Đang đẩy | Gỡ | 409 `invalid_transition` | [C2-X06](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Listing Đã gỡ | Admin đẩy lại | Tạo lượt đẩy mới | [C2-03](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Đăng nhập Sale, Kho hoặc Mua hàng | Gỡ | 403 | [C2-16q](kiem-thu/ca-theo-so-do.md#c2)…[C2-21q](kiem-thu/ca-theo-so-do.md#c2) |

#### US-GH-12. Kết nối lại gian hàng khi mất uỷ quyền

Là **Admin**, tôi muốn được báo trước khi uỷ quyền sắp hết hạn và kết nối lại được khi gian hàng mất quyền, để đơn và tồn không ngừng đồng bộ.

- **Màn hình:** `/channel/shops` (nhãn "Sắp hết hạn", trạng thái Cần kết nối lại, nút Kết nối lại); nhắc việc `shop.reauth`
- **Quyền:** `channel.shop.connect`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Kết nối lại); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.1, 18.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Hoạt động, hạn uỷ quyền hoặc refresh token còn dưới 3 ngày | Admin mở danh sách | Nhãn "Sắp hết hạn", có nhắc việc kết nối lại | (chưa có ca) |
| 2 | Giả lập: refresh token thất bại hoặc seller gỡ app trên sàn | Hệ thống nhận tin | Gian hàng sang Cần kết nối lại; việc đẩy vào hàng chờ | [C1-02](kiem-thu/ca-theo-so-do.md#c1) |
| 3 | Gian hàng Cần kết nối lại hoặc Đã ngắt | Admin kết nối lại, uỷ quyền đúng shop | Dùng lại bản ghi cũ, sang Hoạt động; chạy hàng chờ, kéo đơn từ mốc kéo thành công cuối, đưa lên lại listing gỡ do ngắt | [C1-03](kiem-thu/ca-theo-so-do.md#c1), [C1-04](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Gian hàng Đã ngắt khi chưa thiết lập xong | Admin kết nối lại | Về Đang kết nối để chạy thiết lập | (chưa có ca) |
| 5 | Đăng nhập Sale, Kho hoặc Mua hàng | Kết nối lại | 403 | [C1-03q](kiem-thu/ca-theo-so-do.md#c1), [C1-04q](kiem-thu/ca-theo-so-do.md#c1) |
| 6 | Người dùng gọi thẳng `lose_auth` | | 409 `invalid_transition` | [C1-02x](kiem-thu/ca-theo-so-do.md#c1) |

#### US-GH-13. Ngắt gian hàng

Là **Admin**, tôi muốn ngắt một gian hàng và chọn có đưa tồn trên sàn về 0 hay không, để thôi bán trên shop đó mà khách không đặt được hàng trong lúc gỡ.

- **Màn hình:** `/channel/shops` (Ngắt kết nối, hộp thoại "Ngắt kết nối gian hàng?")
- **Quyền:** `channel.shop.disconnect`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Ngắt gian hàng); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, 18.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Hoạt động | Admin ngắt, chọn đưa tồn về 0 | Đẩy tồn 0 trước; listing còn trên sàn sang Đã gỡ; gian hàng sang Đã ngắt; xoá token, bỏ hàng chờ | [C1-06](kiem-thu/ca-theo-so-do.md#c1) |
| 2 | Gian hàng không gọi được sàn | Ngắt kèm đưa tồn về 0 | 422 `zero_stock_unavailable`, chưa ngắt | (chưa có ca) |
| 3 | Gian hàng Đang kết nối hoặc Cần kết nối lại | Admin ngắt, không đưa tồn về 0 | Sang Đã ngắt | [C1-05](kiem-thu/ca-theo-so-do.md#c1), [C1-07](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Gian hàng còn đơn chưa hoàn tất hoặc chưa huỷ | Admin ngắt | 409 `shop_has_open_orders`, báo số đơn và link tới danh sách đơn đó; gian hàng không đổi ([commerio-backend#178](https://github.com/DA-EC-System/commerio-backend/issues/178)) | (chưa có ca) |
| 5 | Gian hàng Đã ngắt | Ngắt lần nữa | 409 `invalid_transition` | [C1-X04](kiem-thu/ca-theo-so-do.md#c1) |
| 6 | Đăng nhập Sale, Kho hoặc Mua hàng | Ngắt | 403 | [C1-05q](kiem-thu/ca-theo-so-do.md#c1)…[C1-07q](kiem-thu/ca-theo-so-do.md#c1) |

### 6.4 DH. Đơn và kiện

> Thành, [#28](https://github.com/DA-EC-System/Documents/issues/28). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19, sơ đồ D1 (đơn), D2 (kiện).
>
> Đơn và kiện là hai thứ khác nhau. **Đơn** là cái khách mua, chỉ có 4 trạng thái: Chờ thanh toán, Đang xử lý, Hoàn tất, Đã huỷ. **Kiện** là cái kho gửi đi, mang một mã vận đơn: giữ hàng, đóng gói, bàn giao, giao, hoàn đều tính theo kiện. Tiến độ giao của đơn suy ra từ kiện. App lập một kiện cho cả đơn; đơn nhiều kiện có khi sàn đã chia hoặc kho tách kiện (US-DH-19).
>
> Với đơn sàn, **sàn là nguồn sự thật cho giao vận**: trạng thái giao do sàn báo về, người dùng không tự bấm "Đã giao". Đơn tạo tay ngoài sàn không thuộc MVP (US-DH-17).

#### US-DH-01. Nhận đơn từ sàn

Là **Hệ thống**, tôi muốn nhận mọi đơn mới và mọi thay đổi của đơn từ sàn, không sót, không trùng, để kho và Sale làm việc trên đúng danh sách đơn thật.

- **Màn hình:** `/sales/orders` (đơn hiện ra), `/fulfillment/packages` (kiện hiện ra)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.1 (Kéo đơn, Lập kiện); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (sàn giả lập `order.created`); [commerio-backend#168](https://github.com/DA-EC-System/commerio-backend/issues/168) (lật trang theo con trỏ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, gian hàng Hoạt động | Khách đặt đơn | Đơn về qua webhook, ở Chờ thanh toán; lập một kiện (hoặc theo danh sách kiện của sàn); kiện thử giữ hàng ngay | (chưa có ca) |
| 2 | Webhook bị mất | Lượt kéo bù 5 phút chạy | Đơn vẫn về, kéo theo mốc cập nhật cuối có chồng lấn vài phút, lật trang theo con trỏ của sàn | (chưa có ca) |
| 3 | Đơn đã có trong app | Webhook tới lần hai, hoặc kéo lại | Chỉ cập nhật đơn cũ, không tạo đơn thứ hai | (chưa có ca) |
| 4 | Bản cập nhật cũ tới sau bản mới | Áp cập nhật | Bỏ qua bản cũ | (chưa có ca) |
| 5 | Giả lập: đơn có dòng mà SKU sàn chưa ghép | Đơn về | Dòng mang cờ Chưa ghép SKU, kiện chưa giữ hàng, nhắc ngay (US-DH-05) | (chưa có ca) |
| 6 | Đơn về lần đầu đã ở trạng thái muộn (đã huỷ, đã giao) | Đơn về | Xử lý tồn theo mốc kéo đơn của gian hàng: kiện bàn giao trước mốc chỉ lưu, sau mốc thì trừ tồn | (chưa có ca) |
| 7 | Sàn gửi trạng thái không ánh xạ được | Áp cập nhật | Giữ trạng thái cũ, bật cờ Cần xử lý kèm dữ liệu gốc | (chưa có ca) |

**Ghi chú:** mũi tên "(mới) → Chờ thanh toán" chưa có trên sơ đồ D1 nên chưa có ca.

#### US-DH-02. Đơn chuyển sang Đang xử lý khi khách đã trả

Là **Hệ thống**, tôi muốn chuyển đơn sang Đang xử lý khi sàn báo khách đã trả tiền (hoặc COD đã được sàn xác nhận) và hết thời gian khách được huỷ, để kho chỉ đóng gói đơn chắc chắn đi.

- **Màn hình:** `/sales/orders/:id` (trạng thái đơn); `/fulfillment/packages` (tab Cần đóng gói)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn Chờ thanh toán, kiện Đã giữ hàng | Sàn báo đã trả | Đơn sang Đang xử lý; kiện vào tab Cần đóng gói | [D1-02](kiem-thu/ca-theo-so-do.md#d1) |
| 2 | Đơn Chờ thanh toán | Kho bấm đóng gói | Bị chặn, báo đơn chưa ở Đang xử lý | [D2-03g](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Người dùng gọi thẳng `pay` | | 409 `invalid_transition` | [D1-02x](kiem-thu/ca-theo-so-do.md#d1) |

#### US-DH-03. Theo dõi đơn

Là **Sale**, tôi muốn xem mọi đơn của các gian hàng ở một chỗ, biết đơn đang ở giai đoạn nào và đơn nào cần tôi làm gì, để không phải mở từng Seller Center.

- **Màn hình:** `/sales/orders` (lọc theo trạng thái, giai đoạn, cờ, gian hàng), `/sales/orders/:id`
- **Quyền:** `sales.order.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2 (Trạng thái hiển thị, Cờ trên đơn); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.1 (`stage`, `flags`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn Đang xử lý, hai kiện: một Đang giao, một Đã đóng gói | Sale mở danh sách | Giai đoạn hiện theo kiện đi chậm nhất (Đã đóng gói), kèm "0/2 kiện đã giao" | (chưa có ca) |
| 2 | Đơn có kiện Giao thất bại | Mở danh sách | Giai đoạn hiện Giao thất bại, ưu tiên hơn kiện khác | (chưa có ca) |
| 3 | Đơn mang cờ (Chưa ghép SKU, Đang yêu cầu huỷ, Sắp trễ hạn, Cần xử lý…) | Sale lọc theo cờ | Chỉ hiện đơn có cờ đó | (chưa có ca) |
| 4 | Đơn sàn | Mở chi tiết | Hiện trạng thái gốc của sàn để đối chiếu, các kiện, lịch sử chuyển trạng thái | (chưa có ca) |
| 5 | Đăng nhập Kho hoặc Mua hàng | Mở `/sales/orders` | Không thấy menu; gọi API nhận 403 | (chưa có ca) |

#### US-DH-04. Xử lý đơn thiếu hàng

Là **Sale**, tôi muốn biết ngay kiện nào chưa giữ đủ hàng và quyết định chờ hàng về hay huỷ, để không trễ hạn chuẩn bị hàng của sàn.

- **Màn hình:** `/fulfillment/packages?tab=backordered`, `/sales/orders/:id`
- **Quyền:** `sales.order.view`; huỷ theo US-DH-13
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.4 (Giữ hàng), mục 8.3, mục 8.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Khả dụng không đủ cho kiện mới | Kiện được lập | Kiện ở Thiếu hàng, nhắc Sale ngay và khi sắp quá hạn chuẩn bị | (chưa có ca) |
| 2 | Kiện Thiếu hàng | Nhập thêm hàng làm khả dụng tăng | Hệ thống chia cho kiện thiếu (hạn sớm trước), giữ đủ thì kiện sang Đã giữ hàng | [D2-01](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Kiện Đã giữ hàng chưa đóng gói, tồn thực giảm (kiểm kê, xuất huỷ) | Hệ thống lấy lại phần giữ | Kiện về Thiếu hàng, báo Sale | [D2-02](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Sale quyết định không chờ | Huỷ đơn phía shop | Đi theo US-DH-13 | [D1-08](kiem-thu/ca-theo-so-do.md#d1), [D1-09](kiem-thu/ca-theo-so-do.md#d1) |
| 5 | Người dùng gọi thẳng `hold`, `reclaim` | | 409 `invalid_transition` | [D2-01x](kiem-thu/ca-theo-so-do.md#d2), [D2-02x](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-05. Ghép SKU cho dòng đơn chưa ghép

Là **Admin**, tôi muốn ghép SKU ngay từ dòng đơn bị cờ Chưa ghép SKU, để kiện giữ được hàng và đi tiếp.

- **Màn hình:** `/sales/orders/:id` (dòng có cờ, nút ghép); `/channel/shops/:id`
- **Quyền:** `channel.listing.manage` (CEO, Admin, như US-GH-04)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.1 (Ghép SKU)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Dòng đơn có cờ Chưa ghép SKU | Admin ghép với một biến thể | Cờ tắt trên mọi đơn có SKU sàn đó; kiện thử giữ hàng | (chưa có ca) |
| 2 | Dòng là quà tặng của sàn | Admin ghép sang "không quản tồn" | Chờ CEO duyệt; duyệt xong dòng không trừ tồn, hiện trên báo cáo | (chưa có ca) |
| 3 | Kiện đã đóng gói | Đổi ghép | Phải mở kiện trước (US-DH-15) | (chưa có ca) |

#### US-DH-06. Đóng gói kiện

Là **Nhân viên kho**, tôi muốn có danh sách nhặt gộp theo sản phẩm rồi quét từng món vào kiện, để không đóng nhầm hoặc thiếu món.

- **Màn hình:** `/fulfillment/packages` (tab Cần đóng gói, danh sách nhặt), `/fulfillment/packages/:id/pack` (quét)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Đóng gói và bàn giao); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2, 19.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Nhiều kiện Cần đóng gói | Kho in danh sách nhặt | Gộp theo biến thể, kèm số kiện cần | (chưa có ca) |
| 2 | Kiện Đã giữ hàng, đơn Đang xử lý | Kho quét đủ từng món, chọn đơn vị vận chuyển (đơn sàn) | Kiện sang Đã đóng gói | [D2-03](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Số quét lệch một dòng | Bấm xong | 422 `scan_mismatch`, báo đúng dòng | (chưa có ca) |
| 4 | Đơn sàn cần chọn đơn vị vận chuyển mà bỏ trống | Bấm xong | 422 `errors.carrierCode` | (chưa có ca) |
| 5 | Lazada: món đã huỷ hoặc đang xin huỷ trên sàn | Đóng gói | 409 `item_not_packable` | (chưa có ca) |
| 6 | Đăng nhập Admin, Sale hoặc Mua hàng | Đóng gói | 403 | [D2-03q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-07. Báo sàn sẵn sàng giao và in vận đơn

Là **Nhân viên kho**, tôi muốn báo sàn kiện đã sẵn sàng và in vận đơn dán lên kiện, để đơn vị vận chuyển của sàn tới lấy.

- **Màn hình:** `/fulfillment/packages/:id` (In vận đơn); `/fulfillment/packages` (in nhiều kiện)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`ready`), mục 19.3 (`documents`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, kiện Đã đóng gói | Kho bấm sẵn sàng giao | Gọi sàn theo đúng thứ tự, nhận mã vận đơn; kiện sang Chờ ĐVVC lấy | [D2-04](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Chọn 1–50 kiện đã có mã kiện sàn | In vận đơn | Nhận một tệp PDF in được | (chưa có ca) |
| 3 | Kiện chưa có mã kiện sàn | In | 409 `document_not_ready`, liệt kê mã kiện | (chưa có ca) |
| 4 | Sàn lỗi khi lấy vận đơn | Sẵn sàng giao | Kiện ở lại Đã đóng gói, cờ Lỗi lấy vận đơn, thử lại được | (chưa có ca) |
| 5 | Kiện tự giao | Sẵn sàng giao | 409 `self_delivery` | [D2-04g](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-08. Bàn giao kiện cho đơn vị vận chuyển

Là **Nhân viên kho**, tôi muốn quét các kiện lúc giao cho shipper, để tồn trừ đúng lúc hàng rời kho.

- **Màn hình:** `/fulfillment/packages` (Bàn giao kiện, chọn hoặc quét nhiều kiện)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Bàn giao kiện); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`hand-over`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | 1–50 kiện Chờ ĐVVC lấy | Kho bàn giao | Mỗi kiện sang Đang giao; tồn thực và đang giữ giảm đúng các món trong kiện, đúng một lần; lưu giá vốn lúc bàn giao | [D2-05](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Một kiện trong lô lỗi | Bàn giao | Kiện lỗi báo riêng, các kiện khác vẫn bàn giao | (chưa có ca) |
| 3 | Sàn báo đã lấy trước khi kho quét | Kho quét sau | Không trừ tồn lần hai | (chưa có ca) |
| 4 | Kho quét mà 24 giờ sau sàn vẫn chưa xác nhận lấy | | Kiện bật cờ "Chưa thấy sàn xác nhận lấy" | (chưa có ca) |
| 5 | Đăng nhập Admin, Sale hoặc Mua hàng | Bàn giao | 403 | [D2-05q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-09. Đảo bàn giao khi quét nhầm

Là **CEO**, tôi muốn đảo một lần bàn giao do kho quét nhầm khi hàng thật vẫn ở kho, để tồn quay về đúng.

- **Màn hình:** `/fulfillment/packages/:id`
- **Quyền:** `fulfillment.handover.revert` (chỉ CEO), bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang giao do kho quét, sàn chưa xác nhận lấy, hàng còn ở kho | CEO đảo kèm lý do | Kiện về Chờ ĐVVC lấy, tồn thực và đang giữ cộng lại | [D2-06](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Không ghi lý do | Đảo | 422 `reason_required` | [D2-06r](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Đăng nhập Admin, Sale, Kho hoặc Mua hàng | Đảo | 403 | [D2-06q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-10. Cập nhật trạng thái giao từ sàn

Là **Hệ thống**, tôi muốn áp trạng thái vận chuyển của từng kiện mà sàn báo về, để đơn trong app luôn khớp Seller Center.

- **Màn hình:** `/sales/orders/:id`, `/fulfillment/packages/:id` (lịch sử trạng thái)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.4 (Quy tắc với cập nhật từ sàn); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (sàn giả lập `package.shipping_update`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang giao | Sàn báo đã giao, giao thất bại, hoặc đang hoàn | Kiện sang trạng thái tương ứng | (chưa có ca) |
| 2 | Shop thao tác trên app của sàn, kiện nhảy từ Đã giữ hàng tới Đang giao | Sàn báo | Áp nhảy cóc, bù trừ tồn đúng một lần | (chưa có ca) |
| 3 | Kiện Thiếu hàng mà sàn báo đã giao cho ĐVVC | Sàn báo | Bàn giao bắt buộc: trừ tồn theo sàn, bật cờ Cần xử lý, bắt lập phiếu kiểm kê | (chưa có ca) |
| 4 | Sàn báo một chuyển không có trong bảng | Sàn báo | Giữ trạng thái cũ, bật cờ Cần xử lý | (chưa có ca) |
| 5 | Đơn sàn | Người dùng bấm "Đã giao" | 409 `not_allowed_for_source` | [D2-14g](kiem-thu/ca-theo-so-do.md#d2) |

**Ghi chú:** các mũi tên do sàn báo (Đang giao → Đã giao…) trên sơ đồ D2 hiện chỉ có ca cho người bấm tay với đơn tạo tay; cần thêm ca cho đường sàn.

#### US-DH-11. Nhận kiện hoàn về kho

Là **Nhân viên kho**, tôi muốn quét kiện bị hoàn trước khi khách nhận, để hàng về kho được kiểm và cộng lại tồn.

- **Màn hình:** `/fulfillment/packages?tab=returning`, `/fulfillment/packages/:id` (ô Mã kiện hoặc mã vận đơn)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Giao và kết thúc), mục 8.4 quy tắc 6

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang hoàn | Kho quét mã kiện hoặc mã vận đơn | Kiện sang Đã hoàn về kho, hàng vào chờ xử lý, sinh phiếu kiểm hàng về (epic TK) | [D2-24](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Quét mã của kiện khác | | 422 `package_mismatch` | (chưa có ca) |
| 3 | Đăng nhập Admin, Sale hoặc Mua hàng | Quét nhận | 403 | [D2-24q](kiem-thu/ca-theo-so-do.md#d2) |

**Ghi chú:** hàng khách trả **sau khi đã nhận** đi theo yêu cầu trả (epic TH), không qua story này.

#### US-DH-12. Báo và xác nhận kiện thất lạc

Là **Nhân viên kho**, tôi muốn báo một kiện thất lạc kèm mã khiếu nại và để người khác xác nhận, để không ai một mình xoá được hàng.

- **Màn hình:** `/fulfillment/packages/:id` (Báo thất lạc, Xác nhận thất lạc)
- **Quyền:** `fulfillment.order.process`; người xác nhận khác người báo; kiện tự giao thì còn phải khác người đi giao
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3, 11; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`report-lost`, `confirm-lost`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang giao quá 14 ngày | Kho A báo thất lạc, nhập mã khiếu nại | Kiện giữ trạng thái, bật cờ đã báo | (chưa có ca) |
| 2 | Kiện đã báo | Kho B hoặc CEO xác nhận | Kiện sang Thất lạc; tồn không đổi (đã trừ lúc bàn giao) | [D2-25](kiem-thu/ca-theo-so-do.md#d2)…[D2-29](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Kiện đã báo | Kho A tự xác nhận | 409 `second_person_required` | [D2-25p](kiem-thu/ca-theo-so-do.md#d2)…[D2-29p](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Kiện Thất lạc | Kho tìm thấy, quét nhận | Kiện sang Đã hoàn về kho, sinh phiếu kiểm hàng về | [D2-30](kiem-thu/ca-theo-so-do.md#d2) |
| 5 | Đăng nhập Admin, Sale hoặc Mua hàng | Báo hoặc xác nhận | 403 | [D2-25q](kiem-thu/ca-theo-so-do.md#d2)…[D2-29q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-13. Huỷ đơn sàn từ phía shop

Là **Sale**, tôi muốn huỷ đơn sàn ngay trong app với lý do sàn cho phép, để không phải vào Seller Center khi hết hàng hoặc khách đổi ý.

- **Màn hình:** `/sales/orders/:id` (Huỷ đơn, hộp thoại chọn lý do của sàn)
- **Quyền:** `sales.order.cancel`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.3 (`cancel-reasons`, `platform-cancel`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, đơn chưa có kiện bàn giao | Sale mở Huỷ đơn | Hiện danh sách lý do lấy từ sàn | (chưa có ca) |
| 2 | Kiện chưa đóng gói | Sale chọn lý do, xác nhận | Kiện huỷ, trả hàng giữ; đơn sang Đã huỷ khi sàn xác nhận | [D1-08](kiem-thu/ca-theo-so-do.md#d1), [D1-09](kiem-thu/ca-theo-so-do.md#d1) |
| 3 | Có kiện đã đóng gói | Xác nhận huỷ | Đơn mang cờ Đang huỷ, kho nhận việc mở kiện (US-DH-15); mở hết thì đơn sang Đã huỷ | (chưa có ca) |
| 4 | Sàn không cho huỷ ở trạng thái này | Mở Huỷ đơn | 409 `marketplace_rejected`, hiện nguyên câu của sàn | (chưa có ca) |
| 5 | Đã có kiện bàn giao | Huỷ | 409 `already_handed_over` | [D1-08g](kiem-thu/ca-theo-so-do.md#d1), [D1-09g](kiem-thu/ca-theo-so-do.md#d1) |
| 6 | Đăng nhập Kho hoặc Mua hàng | Huỷ | 403 | [D1-08q](kiem-thu/ca-theo-so-do.md#d1), [D1-09q](kiem-thu/ca-theo-so-do.md#d1) |

#### US-DH-14. Xử lý huỷ do sàn hoặc khách

Là **Sale**, tôi muốn trả lời yêu cầu huỷ của khách trong hạn của sàn, và đơn tự cập nhật khi sàn huỷ, để không đóng gói đơn đã huỷ.

- **Màn hình:** `/sales/orders?flag=cancel_requested`, `/sales/orders/:id` (Chấp nhận, Từ chối yêu cầu huỷ)
- **Quyền:** `sales.order.cancel` để trả lời; sàn huỷ là bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2 (Sàn huỷ đơn khi đã có kiện bàn giao), mục 8.3 (Yêu cầu huỷ từ khách); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.3 (`cancel-request`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Khách xin huỷ trên sàn | Đơn về | Cờ Đang yêu cầu huỷ, nhắc ngay kèm hạn của sàn; trạng thái giữ nguyên | (chưa có ca) |
| 2 | Đơn có cờ | Sale chấp nhận | Đi như huỷ (US-DH-13) | (chưa có ca) |
| 3 | Đơn có cờ | Sale từ chối | Gỡ cờ, đơn chạy tiếp | (chưa có ca) |
| 4 | Đơn không có cờ | Gọi trả lời | 409 `invalid_transition` | (chưa có ca) |
| 5 | Sàn huỷ, chưa kiện nào bàn giao | Sàn báo | Đơn sang Đã huỷ, kiện huỷ, trả hàng giữ (kiện đã đóng thì qua mở kiện) | [D1-06](kiem-thu/ca-theo-so-do.md#d1), [D1-07](kiem-thu/ca-theo-so-do.md#d1) |
| 6 | Sàn huỷ khi đã có kiện bàn giao | Sàn báo | Đơn không huỷ, bật cờ Sàn đã huỷ; kiện đã bàn giao chạy tiếp theo sàn, hàng cộng lại khi hoàn về kho | (chưa có ca) |

#### US-DH-15. Mở kiện đã đóng

Là **Nhân viên kho**, tôi muốn được giao việc mở một kiện đã đóng khi đơn bị huỷ hay sàn chia lại kiện, và xác nhận khi đã đưa hàng về kệ, để tồn chỉ trả lại khi hàng thật đã về kệ.

- **Màn hình:** `/fulfillment/packages?tab=needs_open`, `/fulfillment/packages/:id` (Mở kiện)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Mở kiện); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`open`), mục 19.3 (repack phía sàn)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đã đóng gói hoặc Chờ ĐVVC lấy cần huỷ | Hệ thống nhận lệnh huỷ | Kiện bật cờ Chờ mở kiện, vẫn giữ hàng; kho nhận việc | (chưa có ca) |
| 2 | Kiện còn món, mã kiện sàn vẫn còn | Kho xác nhận đã mở | Kiện về Đã giữ hàng; phần bị bỏ trả ra khả dụng; Lazada đóng gói lại phía sàn | [D2-07](kiem-thu/ca-theo-so-do.md#d2), [D2-08](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Đơn huỷ hoặc kiện hết món | Kho xác nhận đã mở | Kiện sang Đã huỷ, trả hàng giữ | [D2-09](kiem-thu/ca-theo-so-do.md#d2), [D2-10](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Kho không tìm thấy kiện, sàn không báo đã lấy | Kho báo, người thứ hai xác nhận | Ghi bàn giao rồi chuyển Thất lạc | (chưa có ca) |
| 5 | Đăng nhập Admin, Sale hoặc Mua hàng | Mở kiện | 403 | [D2-07q](kiem-thu/ca-theo-so-do.md#d2)…[D2-10q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-16. Đơn tự hoàn tất

Là **Hệ thống**, tôi muốn tự chuyển đơn sang Hoàn tất khi mọi kiện đã dừng và hết hạn trả hàng, để báo cáo doanh thu chỉ tính đơn đã chốt.

- **Màn hình:** `/sales/orders/:id` (Hoàn tất, kết quả đơn, lý do chưa hoàn tất)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2 (dòng `processing → completed`, Kết quả đơn); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.1 (`completionBlocker`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Mọi kiện đã dừng, có kiện Đã giao, đã qua hạn trả, không còn yêu cầu trả mở | Việc hoàn tất chạy | Đơn sang Hoàn tất, ghi kết quả Giao đủ, Giao một phần hoặc Không giao được | [D1-03](kiem-thu/ca-theo-so-do.md#d1) |
| 2 | Còn trong hạn trả hoặc còn yêu cầu trả mở | Việc chạy | Đơn chưa hoàn tất, chi tiết đơn hiện lý do đang chờ | (chưa có ca) |
| 3 | Đơn Hoàn tất, một kiện Thất lạc được sàn báo đã giao | Sàn báo | Đơn giữ Hoàn tất, bật cờ Cần xử lý | (chưa có ca) |
| 4 | Người dùng gọi thẳng `complete` | | 409 `invalid_transition` | [D1-03x](kiem-thu/ca-theo-so-do.md#d1) |

#### US-DH-17. (bỏ, ngoài MVP) Đơn tạo tay, tự giao, thu COD

Chốt 30/10/2026: đơn bán ngoài sàn (tại chỗ, qua mạng xã hội) không thuộc MVP, theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 13. Code đã có màn tạo đơn tay `/sales/orders/new` và các nút giao tay; không viết story, không kiểm thử trong MVP.

#### US-DH-18. Đơn không treo khi gian hàng mất kết nối

Là **Admin**, tôi muốn đơn của gian hàng không bao giờ bị bỏ dở vì mất kết nối với sàn, để đơn nào cũng đi tới Hoàn tất hoặc Đã huỷ và tồn luôn khớp.

- **Màn hình:** `/channel/shops` (Ngắt kết nối, Kết nối lại); `/sales/orders?shopId=…`
- **Quyền:** `channel.shop.disconnect`, `channel.shop.connect`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Ngắt gian hàng, Kết nối lại)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng còn 5 đơn Đang xử lý | Admin ngắt | Bị chặn, báo "Còn 5 đơn chưa xong", link tới 5 đơn đó (US-GH-13) | (chưa có ca) |
| 2 | Mọi đơn của gian hàng đã Hoàn tất hoặc Đã huỷ | Admin ngắt | Ngắt được | [C1-06](kiem-thu/ca-theo-so-do.md#c1) |
| 3 | Token hết hạn hoặc seller gỡ app khi còn đơn đang giao | Hệ thống phát hiện | Gian hàng sang Cần kết nối lại, đơn giữ nguyên, nhắc Admin kết nối lại (US-GH-12) | [C1-02](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Gian hàng Cần kết nối lại 3 ngày, trong lúc đó 2 kiện đã giao | Admin kết nối lại | Kéo bù đơn từ mốc kéo thành công cuối, 2 kiện cập nhật sang Đã giao, đơn chạy tiếp tới Hoàn tất | [C1-03](kiem-thu/ca-theo-so-do.md#c1) |
| 5 | Gian hàng Cần kết nối lại, còn đơn mở | Admin ngắt | Bị chặn như dòng 1: phải kết nối lại để các đơn chạy xong | (chưa có ca) |

**Ghi chú:** chốt 30/10/2026, thay cách cũ "Admin chuyển tay đơn của gian hàng đã ngắt". BE làm ở [commerio-backend#178](https://github.com/DA-EC-System/commerio-backend/issues/178). Cờ đơn `shop_disconnected` ở [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.1 không còn dùng.

#### US-DH-19. Tách kiện để gửi phần có hàng trước

Là **Nhân viên kho**, tôi muốn tách một kiện chưa đóng gói thành nhiều kiện, để gửi ngay phần đã có hàng và gửi phần thiếu khi hàng về.

- **Màn hình:** `/sales/orders/:id` hoặc `/fulfillment/packages/:id` (hộp thoại Tách kiện)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8 (đơn và kiện); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`split`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn gồm áo trắng, quần jean (đã giữ) và áo đỏ (hết hàng); một kiện Thiếu hàng | Kho tách áo đỏ ra kiện riêng | Kiện 1 (áo trắng, quần) sang Đã giữ hàng, đóng gói được ngay; kiện 2 (áo đỏ) ở Thiếu hàng; mỗi kiện một mã kiện | (chưa có ca) |
| 2 | Lazada | Tách kiện đơn sàn | Gọi sàn tách trước; sàn từ chối thì không tách trong app, hiện câu của sàn | (chưa có ca) |
| 3 | Kiện Đã đóng gói | Tách | 409 `package_sealed`, phải mở kiện trước | (chưa có ca) |
| 4 | Chia sao cho kiện cũ không còn món nào | Tách | 422, báo kiện phải còn ít nhất một món | (chưa có ca) |
| 5 | Sau khi tách | Mở chi tiết đơn | Tổng số lượng các kiện bằng số lượng của từng dòng đơn; đơn hiện "x/2 kiện đã giao" | (chưa có ca) |
| 6 | Đăng nhập Admin, Sale hoặc Mua hàng | Tách | 403 | (chưa có ca) |

**Ghi chú:** chốt 30/10/2026: tách kiện thuộc MVP (trước đó ghi ngoài MVP). BE làm ở [commerio-backend#177](https://github.com/DA-EC-System/commerio-backend/issues/177), việc đầu tiên là tra tài liệu Lazada xem seller có tự tách được không. FE đã có hộp thoại `SplitPackageDialog` trên mock. Tách kiện chưa là mũi tên trên sơ đồ D2 nên chưa có ca.

### 6.5 NH. Nhập hàng

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Chưa viết. `US-NH-01` ở mục 2.1 là ví dụ, sẽ chuyển vào đây.

### 6.6 TK. Tồn kho

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Chưa viết.

### 6.7 TH. Trả hàng

> Khoa, [#31](https://github.com/DA-EC-System/Documents/issues/31). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 (phiếu kiểm hàng về), mục 9 (yêu cầu trả), mục 10.1–10.2 (tiền), mục 12 E62, E65–E71; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20; sơ đồ D3 (yêu cầu trả), B3b (phiếu kiểm hàng về). Hiện trạng đối chiếu code ngày 30/10/2026.

Phạm vi: khách trả **sau khi đã nhận hàng**. Sàn quyết định phần lớn; app ghi nhận, xử lý phần hàng về kho và phần tiền.

Giáp ranh với epic khác:
- Khách huỷ đơn trước khi giao (cờ `cancel_requested`, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.3), kiện giao thất bại rồi hoàn về (`returning → returned`, sự kiện `fulfillment.package_returned`): **DH**.
- Phiếu trả NCC, phiếu xuất huỷ sinh ra từ phiếu kiểm hàng về: **NH**, **TK**.
- Khớp quyết toán thật của sàn: **TI**.

Hiện trạng chung:
- FE có đủ màn: danh sách, chi tiết, quét nhận, kiện không khớp, phiếu kiểm hàng về. Tất cả chạy trên mock; mock phiếu kiểm hàng về chưa theo bảng biến động [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 (lúc nhận chưa cộng chờ xử lý, lúc ghi sổ mới cộng phần hỏng và trả NCC vào chờ xử lý).
- BE mới có bảng `sales.return_requests`, `sales.return_request_lines`, loại phiếu `return_inspection` trong `inventory.stock_document_kind`, và cờ `return_requested` trên đơn. **Chưa có route `/returns`, chưa có route phiếu kho.**
- Cờ `return_requested` của BE đang coi yêu cầu `refund_only` là còn mở (`order-views.ts`, chỉ loại `rejected`, `closed`); theo [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 yêu cầu mở chỉ gồm `requested`, `awaiting_return`, `received`.
- Phân hệ tiền đã có hàm ghi sổ cho `sales.return_refunded`, `inventory.return_inspected`, nhưng **chưa module nào phát các sự kiện này**.

**Danh sách**

| Mã | Story | Vai trò | Hiện trạng |
|---|---|---|---|
| US-TH-01 | Nhận yêu cầu trả từ sàn | Hệ thống, Sale | FE có (mock); BE chưa có |
| US-TH-02 | Lập yêu cầu trả cho đơn tạo tay | Sale | FE có (mock); BE chưa có |
| US-TH-03 | Chấp nhận, từ chối, hoàn tiền không trả hàng | Sale | FE có (mock); BE chưa có |
| US-TH-04 | Ghi nhận sàn phân xử cho khách | Sale | FE có (mock); BE chưa có |
| US-TH-05 | Đóng yêu cầu khi khách không gửi hoặc rút | Sale, Hệ thống | FE có (mock); BE chưa có |
| US-TH-06 | Quét nhận hàng trả | Kho | FE có (mock); BE chưa có |
| US-TH-07 | Xử lý kiện trả không khớp yêu cầu | Kho | FE có (mock); BE chưa có |
| US-TH-08 | Kiểm hàng về và chia hướng xử lý | Kho, CEO | FE có (mock); BE chưa có route phiếu kho |
| US-TH-09 | Tiền của đơn khi có trả hàng | CEO | Hàm ghi sổ có; chưa có nguồn phát sự kiện |

Để sau, nhóm xét lại khi implement (chưa viết story):
- Làm việc với API sàn thật ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20.1, còn là đề xuất 28/10/2026): từ chối yêu cầu sàn theo danh mục lý do và ảnh bắt buộc (`PlatformRejectDialog`), lịch sử trạng thái sàn, báo sàn đã nhận hàng khi quét khớp (`confirmDelivery`).
- Khách gửi trả thành nhiều kiện: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9 cho kiện sau quét thêm vào phiếu nháp, nhưng [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 trả 409 `return_not_awaiting` khi yêu cầu đã `received`.
- Lập phiếu kiểm hàng về thủ công cho kiện lạ đã bỏ qua ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9): FE chỉ cho lập tay kiểm kê, xuất huỷ, chuyển chờ xử lý; hợp đồng chưa có API.
- Dòng phiếu kiểm hàng về chưa ghép SKU: phần bán lại chỉ ghi sổ được sau khi ghép ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3).
- Phí khi hoàn, trả (phí không được hoàn, ship chiều về) lúc yêu cầu trả đóng ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.1); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 để phí trả hàng ở sổ tiền (mục 21).
- Khiếu nại ĐVVC hoặc sàn khi hàng về thiếu, sai: story chỉ bật cờ, chưa có luồng khiếu nại.

#### US-TH-01. Nhận yêu cầu trả từ sàn

Là **Sale**, tôi muốn yêu cầu trả của khách trên sàn tự về app và gắn đúng đơn, dòng, kiện, để không phải vào từng Seller Center để theo dõi.

- **Màn hình:** `/sales/returns` (`ReturnListPage`), thẻ trả hàng ở chi tiết đơn (`OrderReturnsCard`)
- **Quyền:** `sales.return.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9 "Gắn với đơn", E65, E67; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 (việc `return.requested`, hạn 2 ngày)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn sàn có kiện `delivered` | Sàn báo yêu cầu trả 1 trong 2 áo | Yêu cầu `requested` gắn dòng áo, số lượng 1, kiện chứa nó; đơn bật cờ "Có yêu cầu trả"; sinh việc hạn 2 ngày | (chưa có ca) |
| 2 | Kiện còn `in_transit`, `self_delivering` hoặc `delivery_failed` | Sàn báo yêu cầu trả | Vẫn nhận; kiện nhảy sang `delivered`, bật cờ Cần xử lý | (chưa có ca) |
| 3 | Kiện đang `returning` hoặc `lost` | Sàn báo yêu cầu trả | Kiện giữ nguyên; yêu cầu và đơn bật cờ Cần xử lý | (chưa có ca) |
| 4 | Kiện đã `returned` | Sàn báo yêu cầu trả | Kiện giữ nguyên; yêu cầu bật cờ Cần xử lý; **không** sinh phiếu kiểm hàng về lần nữa | (chưa có ca) |
| 5 | Đơn `processing` có yêu cầu đang mở | Mọi kiện đã dừng | Đơn chưa `completed` | (chưa có ca) |
| 6 | Đơn đã `completed` | Yêu cầu tới muộn (E65) | Gắn vào đơn, chỉ cho phần trong kiện đã giao; đơn giữ `completed`, chỉ bật cờ | (chưa có ca) |
| 7 | Mua hàng | Mở `/sales/returns` | Không thấy menu; API 403 | (chưa có ca) |

#### US-TH-02. Lập yêu cầu trả cho đơn tạo tay

Là **Sale**, tôi muốn lập yêu cầu trả cho đơn bán ngoài sàn, để hàng khách gửi lại cũng đi qua kiểm hàng về như đơn sàn.

- **Màn hình:** `/sales/orders/:orderId` (`OrderReturnsCard`)
- **Quyền:** `sales.return.process`
- **Căn cứ:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn tạo tay đã giao 3 cái | Lập yêu cầu trả 2 cái, có lý do | Yêu cầu `requested` | (chưa có ca) |
| 2 | Đã có yêu cầu khác trả 2 cái | Xem số trả được | Còn 1; yêu cầu bị từ chối hoặc khách rút không tính | (chưa có ca) |
| 3 | Nhập vượt số đã giao | Lưu | 422 `return_exceeds_delivered` ở dòng đó | (chưa có ca) |
| 4 | Đơn từ sàn | Lập tay | 422 `marketplace_return` | (chưa có ca) |

#### US-TH-03. Chấp nhận, từ chối, hoàn tiền không trả hàng

Là **Sale**, tôi muốn quyết định trên từng yêu cầu, để khách nhận được kết quả trong hạn và kho biết hàng nào sắp về.

- **Màn hình:** `/sales/returns/:returnId` (`ReturnDetailPage`)
- **Quyền:** `sales.return.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9, E69

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu `requested` | Chấp nhận | `awaiting_return` | [D3-01](kiem-thu/ca-theo-so-do.md#d3) |
| 2 | Yêu cầu `requested` | Từ chối, có lý do | `rejected` | [D3-02](kiem-thu/ca-theo-so-do.md#d3) |
| 3 | Từ chối không ghi lý do | Gửi | 422 `reason_required` | [D3-02r](kiem-thu/ca-theo-so-do.md#d3) |
| 4 | Yêu cầu `requested` | Hoàn tiền, khách giữ hàng | `refund_only`, kết thúc; không đổi tồn; ghi hoàn tiền khách (US-TH-09) (E69) | [D3-03](kiem-thu/ca-theo-so-do.md#d3) |
| 5 | Kho, Mua hàng | Gọi chấp nhận, từ chối, hoàn tiền | 403 `forbidden` | [D3-01q](kiem-thu/ca-theo-so-do.md#d3)…[D3-03q](kiem-thu/ca-theo-so-do.md#d3) |
| 6 | Hai người xử lý cùng lúc | Người sau gửi | 409 `version_conflict` kèm bản mới nhất | (chưa có ca) |
| 7 | Yêu cầu `requested` | Gọi `receive`, `no_show`, `close`, `platform_reopen`, `platform_refund` | 409 `invalid_transition` | [D3-X01](kiem-thu/ca-theo-so-do.md#d3) |
| 8 | Yêu cầu `awaiting_return` | Gọi chấp nhận, từ chối, hoàn tiền, `platform_*`, `close` | 409 `invalid_transition` | [D3-X02](kiem-thu/ca-theo-so-do.md#d3) |
| 9 | Yêu cầu `refund_only` hoặc `closed` | Gọi mọi thao tác | 409 `invalid_transition` | [D3-X04](kiem-thu/ca-theo-so-do.md#d3), [D3-X06](kiem-thu/ca-theo-so-do.md#d3) |
| 10 | Yêu cầu `rejected` hoặc `refund_only` | Xét hoàn tất đơn | Không tính là yêu cầu đang mở | (chưa có ca) |

#### US-TH-04. Ghi nhận sàn phân xử cho khách

Là **Sale**, tôi muốn ghi lại khi sàn xử cho khách sau khi shop đã từ chối, để trạng thái trong app khớp với sàn.

- **Màn hình:** `/sales/returns/:returnId` (`ReturnDetailPage`, nút sàn xử trả hàng và sàn xử hoàn tiền)
- **Quyền:** `sales.return.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9, E66

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu sàn `rejected` | Sàn xử khách trả hàng | `awaiting_return` | [D3-04](kiem-thu/ca-theo-so-do.md#d3) |
| 2 | Yêu cầu sàn `rejected` | Sàn xử hoàn tiền | `refund_only` | [D3-05](kiem-thu/ca-theo-so-do.md#d3) |
| 3 | Yêu cầu tạo tay `rejected` | Gọi hai thao tác trên | 409 `not_marketplace` | [D3-04g](kiem-thu/ca-theo-so-do.md#d3), [D3-05g](kiem-thu/ca-theo-so-do.md#d3) |
| 4 | Đơn đã `completed` | Sàn mở lại | Đơn giữ `completed`, chỉ bật cờ | (chưa có ca) |
| 5 | Kho, Mua hàng | Gọi | 403 `forbidden` | [D3-04q](kiem-thu/ca-theo-so-do.md#d3), [D3-05q](kiem-thu/ca-theo-so-do.md#d3) |
| 6 | Yêu cầu `rejected` | Gọi chấp nhận, từ chối, hoàn tiền, `receive`, `no-show`, `close`, `buyer_cancel` | 409 `invalid_transition` | [D3-X03](kiem-thu/ca-theo-so-do.md#d3) |

#### US-TH-05. Đóng yêu cầu khi khách không gửi hoặc rút

Là **Sale**, tôi muốn đóng yêu cầu khi khách không gửi hàng, và để hệ thống tự đóng khi khách rút, để danh sách chỉ còn việc thật.

- **Màn hình:** `/sales/returns/:returnId`
- **Quyền:** `sales.return.process` (`no-show`)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9, E70

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu `awaiting_return` | Ghi "khách không gửi hàng", có lý do | `closed`, `closeResult = no_show`; không đổi tồn, không hoàn tiền | [D3-07](kiem-thu/ca-theo-so-do.md#d3) |
| 2 | Không ghi lý do | Gửi | 422 `reason_required` | [D3-07r](kiem-thu/ca-theo-so-do.md#d3) |
| 3 | Yêu cầu `requested` hoặc `awaiting_return` | Sàn báo khách rút hoặc sàn tự đóng | `closed`, `closeResult = buyer_cancelled` | [D3-09](kiem-thu/ca-theo-so-do.md#d3), [D3-10](kiem-thu/ca-theo-so-do.md#d3) |
| 4 | Người dùng | Gọi `buyer_cancel` | 409 `invalid_transition` | [D3-09x](kiem-thu/ca-theo-so-do.md#d3), [D3-10x](kiem-thu/ca-theo-so-do.md#d3) |
| 5 | Kho, Mua hàng | Gọi `no-show` | 403 `forbidden` | [D3-07q](kiem-thu/ca-theo-so-do.md#d3) |

#### US-TH-06. Quét nhận hàng trả

Là **Kho**, tôi muốn quét mã trên kiện hàng trả về, để app tự tìm yêu cầu và mở phiếu kiểm hàng về.

- **Màn hình:** `/sales/returns` (`ReceiveReturnDialog`)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3, mục 9

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu `awaiting_return` | Quét mã vận đơn chiều về | `received`; sinh phiếu kiểm hàng về nháp; chờ xử lý tăng theo số quét | [D3-06](kiem-thu/ca-theo-so-do.md#d3) |
| 2 | Yêu cầu chưa ở `awaiting_return` | Quét khớp | 409 `return_not_awaiting` | (chưa có ca) |
| 3 | Mã không khớp yêu cầu nào | Quét | Kiện vào chờ xử lý, thành kiện không khớp (US-TH-07) | (chưa có ca) |
| 4 | Admin, Sale, Mua hàng | Gọi nhận | 403 `forbidden` | [D3-06q](kiem-thu/ca-theo-so-do.md#d3) |

#### US-TH-07. Xử lý kiện trả không khớp yêu cầu

Là **Kho**, tôi muốn giữ kiện trả về không khớp yêu cầu nào ở chờ xử lý rồi gắn vào yêu cầu khi sàn mở, để hàng không bị nhập hai lần hay thất lạc trong kho.

- **Màn hình:** `/sales/returns?tab=unmatched` (`UnmatchedParcels`)
- **Quyền:** `sales.return.view` (xem); `fulfillment.order.process` (gắn, bỏ qua)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9 "Kiện trả về không khớp", E71; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 (việc `return.unmatched`, hạn 24 giờ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện quét không khớp | Lưu | Vào chờ xử lý, cờ Cần xử lý, sinh việc hạn 24 giờ | (chưa có ca) |
| 2 | Yêu cầu sàn mở sau cho kiện này đã ở `awaiting_return` | Gắn kiện vào yêu cầu | Yêu cầu sang `received` **không quét lại, không cộng chờ xử lý lần nữa** | (chưa có ca) |
| 3 | Yêu cầu chưa ở `awaiting_return` | Gắn | 409 `return_not_awaiting` | (chưa có ca) |
| 4 | Kiện đã gắn hoặc đã bỏ qua | Gắn lại | 409 `parcel_resolved` | (chưa có ca) |
| 5 | Kiện không thuộc yêu cầu nào | Bỏ qua, có lý do | Kiện `dismissed` | (chưa có ca) |
| 6 | Bỏ qua không ghi lý do | Gửi | 422 | (chưa có ca) |

#### US-TH-08. Kiểm hàng về và chia hướng xử lý

Là **Kho**, tôi muốn kiểm từng món hàng trả và chọn bán lại, hỏng hay trả NCC, để tồn khả dụng chỉ tăng với hàng còn bán được.

- **Màn hình:** `/inventory/documents/:docId` (`StockDocPage`, loại `return_inspection`)
- **Quyền:** `inventory.receipt.create`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 "Phiếu kiểm hàng về", E62, E68

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu nháp, dòng quét 2 | Chia bán lại 1, hỏng 1, không thiếu, ghi sổ | Bán lại → tồn thực +1, chờ xử lý −1; hỏng → sinh phiếu xuất huỷ | [B3b-01](kiem-thu/ca-theo-so-do.md#b3b) |
| 2 | Hàng lỗi sản xuất | Chia trả NCC rồi ghi sổ | Sinh phiếu trả NCC nháp (E68) | (chưa có ca) |
| 3 | Dự kiến 2, quét 1 | Ghi sổ | 409 `shortage_needs_review`; phải gửi duyệt | [B3b-01g](kiem-thu/ca-theo-so-do.md#b3b) |
| 4 | Có phần thiếu | Gửi duyệt | `pending`; bật cờ khiếu nại (E62) | [B3b-02](kiem-thu/ca-theo-so-do.md#b3b) |
| 5 | Không có phần thiếu | Gửi duyệt | 409 `no_shortage` | [B3b-02g](kiem-thu/ca-theo-so-do.md#b3b) |
| 6 | Phiếu `pending` | Chính người lập duyệt hoặc yêu cầu kiểm lại | 409 `second_person_required` | [B3b-03p](kiem-thu/ca-theo-so-do.md#b3b), [B3b-04p](kiem-thu/ca-theo-so-do.md#b3b) |
| 7 | Phiếu `pending` | Người thứ hai (CEO hoặc Kho khác) duyệt | Ghi sổ | [B3b-03](kiem-thu/ca-theo-so-do.md#b3b) |
| 8 | Phiếu `pending` | Người thứ hai yêu cầu kiểm lại, có lý do | Về `draft` | [B3b-04](kiem-thu/ca-theo-so-do.md#b3b) |
| 9 | Phiếu `pending` | Yêu cầu kiểm lại không lý do | 422 `reason_required` | [B3b-04r](kiem-thu/ca-theo-so-do.md#b3b) |
| 10 | Quét được SKU khác SKU dự kiến | Ghi | Ghi vào dòng SKU thực nhận; dòng dự kiến tính là thiếu; không rõ SKU thì vào hỏng | (chưa có ca) |
| 11 | Phiếu của yêu cầu trả ghi sổ |  | Yêu cầu `received → closed`, `closeResult = inspected` | [D3-08](kiem-thu/ca-theo-so-do.md#d3) |
| 12 | Yêu cầu `received` | Người dùng gọi `close` hoặc thao tác khác | 409 `invalid_transition` | [D3-08x](kiem-thu/ca-theo-so-do.md#d3), [D3-X05](kiem-thu/ca-theo-so-do.md#d3) |
| 13 | Admin, Sale, Mua hàng | Ghi sổ, gửi duyệt, duyệt, yêu cầu kiểm lại | 403 `forbidden` | [B3b-01q](kiem-thu/ca-theo-so-do.md#b3b)…[B3b-04q](kiem-thu/ca-theo-so-do.md#b3b) |
| 14 | Thao tác sai trạng thái (`approve`/`reject` khi nháp, `post`/`submit` khi chờ duyệt, mọi thao tác khi đã ghi sổ) | Gọi | 409 `invalid_transition` | [B3b-X01](kiem-thu/ca-theo-so-do.md#b3b)…[B3b-X03](kiem-thu/ca-theo-so-do.md#b3b) |
| 15 | Hàng ở chờ xử lý quá 7 ngày chưa có phiếu xử lý |  | Nhắc Kho | (chưa có ca) |

#### US-TH-09. Tiền của đơn khi có trả hàng

Là **CEO**, tôi muốn lãi của đơn tự tính lại khi có hoàn tiền hay hàng trả, để thấy đúng đơn đó lời hay lỗ.

- **Màn hình:** `/sales/orders/:orderId` (thẻ tiền của đơn), báo cáo lãi (TI)
- **Quyền:** xem tiền khi có ít nhất một quyền `finance.config.*`, `finance.settlement.*` hoặc `finance.invoice.view` ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.0); giá vốn chỉ CEO (`inventory.cost.view`)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.1 "Đơn huỷ, hoàn, trả", mục 10.2; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 dòng "Tiền" (thời điểm ghi hoàn tiền theo [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md))

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu trả 1 áo giá 200.000 | Sang `refund_only`, hoặc đóng sau kiểm hàng về | Ghi dòng "hoàn tiền khách" −200.000, nhãn Ước tính | (chưa có ca) |
| 2 | Kiểm hàng về: bán lại 1 | Ghi sổ | Giá vốn của đơn giảm `min(bán lại, số trả) × giá vốn trên dòng kiện đã giao` (dòng đơn ở nhiều kiện thì bình quân gia quyền) | (chưa có ca) |
| 3 | Kiểm hàng về: hỏng 1 | Ghi sổ | Giá vốn của phần hỏng vẫn tính vào đơn | (chưa có ca) |
| 4 | Yêu cầu đóng do khách không gửi hoặc rút |  | Không ghi hoàn tiền | (chưa có ca) |
| 5 | Dòng tiền đã ghi | Có sai | Không sửa dòng cũ; ghi dòng điều chỉnh (T1) | (chưa có ca) |
| 6 | Lãi gộp sau hoàn thấp hơn đáy | Xem đơn | Cờ "Dưới đáy thực tế" | (chưa có ca) |

**Ghi chú:** `finance/service/ledger.ts` có `recordReturnRefunded`, `recordReturnInspected`; chưa module nào phát sự kiện tương ứng. FE `OrderProfitCard` kiểm quyền `finance.ledger.view`, quyền này chưa có trong danh mục ([26-ke-hoach-kiem-thu.md](26-ke-hoach-kiem-thu.md) Q3).

### 6.8 TI. Tiền

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Chưa viết.

## 7. Ngoài phạm vi giai đoạn này

Không viết story cho các phần dưới đây. Report để chúng ở mục Hướng phát triển.

- Hộp thư chung và tạo đơn từ hội thoại.
- Thanh toán qua mã QR hoặc link: VNPay, MoMo, ZaloPay, VietQR. Code cổng thanh toán còn trong repo nhưng không thuộc luồng MVP.
- Trợ lý AI cho người bán. Riêng nhập sản phẩm từ file bằng AI ([commerio-backend#121](https://github.com/DA-EC-System/commerio-backend/issues/121)) vẫn thuộc MVP, viết trong epic SP.
- Các phần [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 13 để sau MVP: nhiều kho, combo trừ tồn theo thành phần, lô và hạn dùng, tồn đệm theo sàn, kiểm hàng mù, hoá đơn điện tử.
- Đơn bán ngoài sàn (tại chỗ, qua mạng xã hội): tạo đơn tay, tự giao, thu COD (chốt 30/10/2026).

Trả hàng (D3) và dòng tiền, đối soát (D4) **thuộc MVP** theo quyết định 26/10/2026, nên có epic TH và TI. Tách kiện trong app trước ghi ngoài MVP, nay **thuộc MVP** (chốt 30/10/2026, US-DH-19).

## 8. Kết quả rà

> Khoa, [#32](https://github.com/DA-EC-System/Documents/issues/32). Điền khi các epic đã viết xong.
