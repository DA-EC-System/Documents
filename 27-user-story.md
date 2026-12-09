# User story theo luồng MVP

> Soạn 30/10/2026 (Thành, [Documents#26](https://github.com/DA-EC-System/Documents/issues/26)). Phạm vi MVP chốt 26/10/2026: toàn bộ [so-do-vong-doi/chuc-nang-vong-doi.html](so-do-vong-doi/chuc-nang-vong-doi.html), thiết kế đích ở [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md). Route FE lấy từ [FE/src/router/routes.ts](https://github.com/DA-EC-System/FE/blob/main/src/router/routes.ts) (nhánh `main`, 30/10/2026); quyền lấy từ [kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md); mã ca kiểm thử lấy từ [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md).

User story là tầng thiết kế đầu tiên của Commerio. Use case, sơ đồ hoạt động và phần kết quả trong Report đều suy ra từ các story ở đây. Story viết và duyệt trên file này trước, rồi mới chuyển sang [Report/sections/user-story.tex](https://github.com/DA-EC-System/Report/blob/main/sections/user-story.tex) ([Report#64](https://github.com/DA-EC-System/Report/issues/64)).

## 1. Cách đọc

- Mỗi story là một việc một người làm trên một màn hình, có kết quả kiểm được. Việc do hệ thống tự chạy (lấy đơn, đồng bộ tồn, nhắc hạn) viết với vai trò "Hệ thống", kèm màn nơi người dùng thấy kết quả.
- Story bám luồng trên giao diện, không bám bảng CSDL hay route API. Muốn biết API nào phục vụ story thì tra [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 14–20 theo route FE.
- Story về sàn viết theo năng lực chung của adapter (`capabilities`: OAuth, cập nhật tồn lên sàn, duyệt listing, lấy đơn theo con trỏ…), không viết theo tên sàn. Sàn cụ thể chỉ xuất hiện ở tiêu chí chấp nhận, ghi rõ là Lazada thật hay sàn giả lập.
- Tiêu chí chấp nhận dùng mã ca có sẵn ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md) khi trùng khớp. Ca chưa có thì ghi `(chưa có ca)`; lý do từng tiêu chí chưa có ca ghi ở mục 8 ([#32](https://github.com/DA-EC-System/Documents/issues/32)).
- Cột **Ca** trong bảng tiêu chí là mã ca kiểm thử ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md), file sinh tự động từ bảng chuyển trạng thái của FE. Mỗi mã ứng với một mũi tên trên sơ đồ: `[C1-01](kiem-thu/ca-theo-so-do.md#c1)` là gian hàng `connecting` được CEO hoặc Admin hoàn tất thiết lập thì sang `active`. Hậu tố là ca bị chặn: `q` thiếu quyền (403 `forbidden`), `p` người lập tự làm bước cần người duyệt khác, `r` thiếu lý do, `g` sai điều kiện dữ liệu, `x` người dùng gọi bước của hệ thống, `X` thao tác không có mũi tên từ trạng thái đó. Bấm mã để mở đúng sơ đồ trong file ca.
- Tham chiếu tài liệu ghi bằng link tới file, kèm số mục. Issue, PR ở repo khác ghi link GitHub đầy đủ.

## 2. Mẫu story

```markdown
#### US-<EPIC>-<nn>. <Tên ngắn, bắt đầu bằng động từ>

Là **<vai trò>**, tôi muốn <việc cần làm>, để <giá trị nhận được>.

- **Màn hình:** `<route FE>` (<tên màn>)
- **Quyền:** `<mã quyền>`; <quy tắc người duyệt khác người làm nếu có>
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
- Mỗi story có ít nhất một tiêu chí đường đúng và một tiêu chí bị chặn: thiếu quyền, thiếu người duyệt khác, thiếu lý do hoặc sai điều kiện.
- Route ghi dạng đường dẫn, bỏ phần `/c/:companyId`. Ví dụ: `/purchasing/requests/new`.
- Tiêu chí chỉ ghi điều nhìn thấy được trên màn hoặc qua API: trạng thái, số, thông báo lỗi, mã lỗi. Không ghi cách code làm.

### 2.1 Ví dụ

#### US-NH-01. Lập và gửi đề nghị nhập

Là **nhân viên kho**, tôi muốn lập đề nghị nhập gồm nhiều dòng hàng rồi gửi CEO duyệt, để công ty chỉ đặt hàng NCC khi đã có người duyệt.

- **Màn hình:** `/purchasing/requests/new` (lập đề nghị), `/purchasing/requests/:id` (chi tiết)
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3; sơ đồ A1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị nháp có ít nhất một dòng | Kho bấm "Gửi duyệt" | Đề nghị sang Chờ duyệt, CEO nhận nhắc việc | [A1-01](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị nháp không có dòng nào | Kho bấm "Gửi duyệt" | 409 `empty_document`, báo đề nghị trống | [A1-01g](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Đề nghị đang nháp | Admin hoặc Sale gửi duyệt | Không thấy nút; API 403 `forbidden` | [A1-01q](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Chờ duyệt do một người có quyền duyệt nhưng không phải CEO tự lập, công ty có hơn một người | Người đó bấm "Duyệt" | 409 `second_person_required`, cần người duyệt khác | [A1-04p](kiem-thu/ca-theo-so-do.md#a1) |

Bản đầy đủ của story này ở mục 6.5. Dòng 4 thuộc bước duyệt (US-NH-03), để ở đây làm ví dụ cho ca hậu tố `p`. CEO tự lập thì được tự duyệt (mục 3, ngoại lệ tự duyệt).

## 3. Vai trò

| Vai trò | Là ai | Việc thường ngày ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11) |
|---|---|---|
| CEO | Chủ công ty, người đăng ký | Có mọi quyền. Duyệt đề nghị nhập, phiếu kho, phiếu trả NCC, cấu hình phí, mức lệch cho phép |
| Admin | Quản lý do CEO mời | Hoàn thiện sản phẩm, đẩy lên sàn, giá, ghép SKU, kết nối gian hàng, nhân viên, xử lý lệch quyết toán |
| Sale | Nhân viên bán hàng | Xử lý đơn cần chú ý, huỷ đơn, yêu cầu trả |
| Nhân viên kho | Người ở kho | Lập đề nghị nhập, làm việc với NCC, nhận hàng, phiếu trả NCC, đóng gói, bàn giao kiện, nhận hàng hoàn, lập phiếu kho |
| Quản trị nền tảng | Người vận hành Commerio (cờ `is_platform_admin`), không thuộc công ty nào | Xem, khoá công ty, xem nhật ký; không thấy dữ liệu kinh doanh |
| Hệ thống | Tiến trình nền | Lấy đơn, đồng bộ tồn và giá, cập nhật trạng thái giao, nhắc hạn |

Khách mua hàng đặt trên sàn, không đăng nhập Commerio, nên không có story.

Quy tắc người duyệt khác người làm ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11): người duyệt khác người lập; ngoại lệ khi người lập là CEO hoặc công ty chỉ có một người dùng. Story có bước cần người duyệt khác thì ghi ở dòng **Quyền**.

## 4. Luồng tổng

Bảy bước theo [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 1, sửa theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) (giữ hàng khi lấy đơn, trừ tồn khi bàn giao kiện; Lazada là sàn chính), thêm hai nhánh sau giao hàng:

| Bước | Ai | Việc | Epic |
|---|---|---|---|
| 0 | CEO, Admin | Đăng ký công ty, mời nhân viên, gán vai trò, kết nối gian hàng | CT, GH |
| 1 | Kho, CEO | Lập đề nghị nhập, CEO duyệt, đặt NCC | NH |
| 2 | Nhân viên kho | Hàng về, kiểm và ghi phiếu nhận, tồn tăng; hàng lỗi trả NCC | NH, TK |
| 3 | Admin | Hoàn thiện sản phẩm: giá bán, ngưỡng tồn, thông tin bắt buộc | SP, TK |
| 4 | Admin | Đẩy lên sàn qua bộ lọc giá theo sàn, theo dõi listing | GH |
| 5 | Hệ thống, Sale | Lấy đơn từ sàn, giữ hàng, xử lý đơn cần chú ý | DH, TK |
| 6 | Nhân viên kho | Đóng gói, bàn giao kiện cho đơn vị vận chuyển của sàn, trừ tồn | DH, TK |
| 7 | Hệ thống | Cập nhật trạng thái giao theo sàn tới khi khách nhận | DH |
| 7a | Sale, Nhân viên kho | Huỷ, giao thất bại, khách trả: nhận hàng về, kiểm, nhập lại tồn | TH, TK |
| 7b | Admin, CEO | Ghi sổ thu chi theo đơn, đối soát quyết toán sàn, tính lãi | TI |

## 5. Epic

| Epic | Tên | Đối tượng vòng đời | Người viết | Issue |
|---|---|---|---|---|
| CT | Công ty và người dùng | E (công ty, người dùng, vai trò, nhật ký) | Khoa | [#30](https://github.com/DA-EC-System/Documents/issues/30) |
| SP | Sản phẩm và giá | B1 Sản phẩm, SKU | Khoa | [#30](https://github.com/DA-EC-System/Documents/issues/30) |
| GH | Gian hàng và lên sàn | C1 Gian hàng, C2 Listing | Thành | [#27](https://github.com/DA-EC-System/Documents/issues/27) |
| DH | Đơn và kiện | D1 Đơn bán, D2 Kiện | Thành | [#28](https://github.com/DA-EC-System/Documents/issues/28) |
| NH | Nhập hàng | A1 Đề nghị nhập, A2 Phiếu nhận, B4 Phiếu trả NCC | Thành | [#29](https://github.com/DA-EC-System/Documents/issues/29) |
| TK | Tồn kho | B2 Tồn, B3 Phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý, kiểm hàng hoàn) | Thành | [#29](https://github.com/DA-EC-System/Documents/issues/29) |
| TH | Trả hàng | D3 Yêu cầu trả | Khoa | [#31](https://github.com/DA-EC-System/Documents/issues/31) |
| TI | Tiền | D4.1 Sổ thu chi và lãi theo đơn, D4.2 Trạng thái thanh toán của đơn, D4.3 Đối soát, D4.4 Phiên bản cấu hình phí, thuế, mức lệch cho phép | Thành | [#29](https://github.com/DA-EC-System/Documents/issues/29) |

Rà chéo toàn bộ story theo màn FE và ca kiểm thử: Khoa, [#32](https://github.com/DA-EC-System/Documents/issues/32). Kết quả rà ghi ở mục 8.

## 6. Story theo epic

### 6.1 CT. Công ty và người dùng

> Khoa, [#30](https://github.com/DA-EC-System/Documents/issues/30). Căn cứ chung: [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6 (onboarding), [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11 (vai trò, quy tắc người duyệt khác người làm), [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 2–4, `BE/src/modules/core/staff/CLAUDE.md`. CT là nền tảng chung (E), không có sơ đồ vòng đời nên không có ca ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md). Cột Ca của CT vì vậy ghi test tích hợp của backend đang kiểm tiêu chí đó, đường dẫn tính từ `commerio-backend/test/integration/core/`, kèm mã AC trong tên test hoặc ý chính của test khi tên không có mã. Tiêu chí chỉ kiểm được trên giao diện (chuyển trang, ẩn menu) ghi "(chưa có ca)". Hiện trạng đối chiếu code ngày 31/10/2026.

**Danh sách**

| Mã | Story | Vai trò | Hiện trạng |
|---|---|---|---|
| US-CT-01 | Đăng ký công ty | CEO | Có |
| US-CT-02 | Đăng nhập và chọn công ty | Mọi người | Có |
| US-CT-03 | Biết việc cần làm khi vào công ty | Mọi người | Có |
| US-CT-04 | Bật, tắt phân hệ | CEO | Có |
| US-CT-05 | Tạo link mời nhân viên | CEO, Admin | BE, FE có (FE#148). Huỷ link và tab "Link đã tạo" (AC 4–6) đang làm |
| US-CT-06 | Tham gia công ty qua link mời | Người được mời | BE, FE có (`/tham-gia`, FE#148). Thư báo người duyệt (AC 9) đang làm |
| US-CT-07 | Duyệt yêu cầu tham gia | CEO, Admin | BE, FE có (tab Chờ duyệt, FE#148). Thư báo kết quả (AC 6) đang làm |
| US-CT-08 | Đổi vai trò, khoá nhân viên | CEO, Admin | Có |
| US-CT-09 | Tạo vai trò tuỳ biến | CEO, Admin | Có |
| US-CT-10 | Xem nhật ký thao tác | CEO, Admin | Có |
| US-CT-11 | Quản trị nền tảng xem và khoá công ty | Quản trị nền tảng | Có |
| US-CT-12 | Được dẫn thiết lập ngay sau đăng ký | CEO | Chưa |
| US-CT-13 | Theo dõi checklist thiết lập ở Tổng quan | CEO, Admin | Chưa (commerio-backend#461) |
| US-CT-14 | Xem giới thiệu Commerio trước khi đăng ký | Chủ shop chưa có tài khoản | Chưa |

Xác thực hai lớp: không làm (mục 7).

#### US-CT-01. Đăng ký công ty

Là **chủ shop**, tôi muốn đăng ký một công ty trên Commerio, để bắt đầu quản lý hàng và gian hàng của mình.

- **Màn hình:** `/register` (form, rồi bước nhập mã xác minh), xong vào thẳng `/c/:companyId`
- **Quyền:** công khai, có giới hạn tần suất
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.1 bước 1; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 2.1

Giới hạn hiện tại: chỉ email chưa có tài khoản mới đăng ký được công ty, nên một tài khoản chỉ đăng ký được một công ty. Muốn dùng thêm công ty thì đăng ký bằng email khác, hoặc được công ty đó mời (US-CT-06).

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Form hợp lệ (tên công ty, mã số thuế, họ tên, email, mật khẩu) | Gửi form | Gửi mã 6 số tới email; chưa tạo công ty hay tài khoản | (chưa có ca) |
| 2 | Đã nhận mã | Nhập đúng mã | Một giao dịch tạo công ty, tài khoản, phân hệ mặc định, gán vai trò CEO, ghi nhật ký; vào thẳng Tổng quan của công ty mới, không qua `/login`, `/select-company` | (chưa có ca) |
| 3 | Đã nhận mã | Nhập sai, mã quá 5 phút, hoặc sai 5 lần | Không tạo gì; báo mã sai hoặc hết hạn, xin mã mới được sau 60 giây, tối đa 5 lần gửi; hết lượt gửi thì báo đăng ký lại từ đầu | (chưa có ca) |
| 4 | Email đã có tài khoản | Gửi form | Màn và thời gian phản hồi như ca 1; thư gửi tới email báo email đã có tài khoản, chỉ cách đăng nhập (tối đa một thư mỗi 24 giờ); không có mã nào đúng, không tạo gì | (chưa có ca) |
| 5 | Mã số thuế sai định dạng (sau khi bỏ khoảng trắng, dấu chấm, dấu gạch: không phải 10, 12 hay 13 số) | Gửi form | 422, báo ở ô mã số thuế | (chưa có ca) |
| 6 | Mã số thuế đã có công ty dùng (so sau chuẩn hoá) | Gửi form | 409, báo "Mã số thuế này đã có công ty đăng ký. Nếu đây là doanh nghiệp của bạn, liên hệ hỗ trợ."; không tạo gì. Công ty khác vừa dùng mã này trong lúc chờ mã: báo như vậy ở bước nhập mã, quay về form | (chưa có ca) |
| 7 | Một email đã gửi form 3 lần còn hạn, hoặc đã nhận 5 thư trong một giờ | Gửi form lần nữa | 429, báo thử lại sau; như nhau dù email có tài khoản hay không | (chưa có ca) |
| 8 | Email đang có yêu cầu tham gia công ty khác chờ duyệt (chưa có tài khoản) | Đăng ký và nhập đúng mã | Tạo công ty và tài khoản như ca 2; yêu cầu tham gia vẫn chờ, được duyệt thì gắn vào tài khoản vừa tạo (mục 3.1 của 21) | (chưa có ca) |
| 9 | Hai lần gửi cùng một mã đúng cùng lúc | Nhập mã | Chỉ một công ty được tạo; lần kia báo phiên đăng ký đã hết hạn | (chưa có ca) |
| 10 | Bước nào trong giao dịch lỗi | Nhập mã | Không còn công ty hay tài khoản dở dang | `identity/auth.test.ts` AC-21 |

Ca 5 nhận 12 số vì từ 01/07/2025 hộ, cá nhân kinh doanh dùng số định danh cá nhân làm mã số thuế (Thông tư 86/2024/TT-BTC khoản 2 Điều 38; nguồn ở [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 2.1).

#### US-CT-02. Đăng nhập và chọn công ty

Là **người dùng**, tôi muốn đăng nhập bằng mật khẩu hoặc Google rồi chọn công ty, để làm việc đúng công ty mình thuộc.

- **Màn hình:** `/login`, `/select-company`, rồi `/` (trang chủ công ty)
- **Quyền:** đăng nhập công khai, có giới hạn tần suất; chọn công ty cần đã đăng nhập và có membership đang hoạt động ở công ty đó
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.1 bước 2–3, mục 6.3 bước 4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Tài khoản thuộc hai công ty | Đăng nhập | Hiện danh sách công ty; chọn xong nhận token gắn công ty đó | `identity/auth.test.ts` AC-9 |
| 2 | Tài khoản chỉ có một công ty dùng được | Đăng nhập | Vào thẳng trang chủ công ty đó (`/c/:companyId`), không qua danh sách | FE `auth/companyEntry.test.ts` |
| 3 | Email Google chưa có tài khoản | Đăng nhập Google | Từ chối; Google không tự tạo tài khoản | `identity/google-login.test.ts` AC-A3 |
| 4 | Membership bị khoá | Gọi API bất kỳ | 403 `forbidden` `account_locked`, có hiệu lực ngay (không chờ token hết hạn) | `access/roles.test.ts` AC-5; `identity/auth.test.ts` AC-10 |
| 5 | Tài khoản quản trị nền tảng | Đăng nhập | Vào `/platform`, không có khu công ty | (chưa có ca) |
| 6 | Tài khoản thuộc hai công ty, một công ty bị khoá hoặc tài khoản bị khoá ở công ty đó | Đăng nhập | Vào thẳng công ty còn dùng được; hiện một lần thông báo gộp mọi chỗ bị khoá, vd "X đang bị khoá, dữ liệu vẫn giữ nguyên; tài khoản của bạn bị khoá ở Y. Liên hệ CEO công ty đó." | FE `auth/companyEntry.test.ts` |
| 7 | Mọi công ty của tài khoản đều bị khoá | Đăng nhập | Danh sách hiện mờ, không chọn được, kèm lời nhắn liên hệ CEO công ty hoặc quản trị nền tảng; gọi `select-company` vẫn bị chặn 403 `company_locked` / `account_locked` | FE `auth/companyEntry.test.ts`; `identity/auth.test.ts` AC-10, 18 |

#### US-CT-03. Biết việc cần làm khi vào công ty

Là **nhân viên**, tôi muốn thấy các chứng từ đang tới hạn mà mình xử lý được, để không bỏ sót việc.

- **Màn hình:** `/` (trang chủ công ty) (`CompanyHomePage`, `TaskList`)
- **Quyền:** mọi thành viên đã chọn công ty; mỗi việc chỉ hiện với người có quyền xem chứng từ đó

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
| 1 | Phân hệ đang bật | CEO tắt | Menu và route của phân hệ ẩn với mọi người; API của phân hệ từ chối | `platform/modules.test.ts` (tắt phân hệ: 403 `forbidden` `module_disabled`) |
| 2 | Admin | Mở trang phân hệ | Không thấy nút bật/tắt; API 403 `forbidden` | `platform/modules.test.ts` (Admin 403 `forbidden`) |
| 3 | Phân hệ đã có dữ liệu | Tắt | 409 `module_has_data`, không tắt | `platform/modules.test.ts` (`module_has_data`) |
| 4 | Phân hệ lõi (không thuộc danh sách tuỳ chọn; Kênh bán là phân hệ lõi từ 20/11/2026, commerio-backend#459) | Gọi API | 404 `module_not_found`; trang chỉ liệt kê bốn phân hệ tuỳ chọn: Nhập hàng, Hộp thư chung, Trợ lý AI, Báo cáo | `platform/modules.test.ts` (`module_not_found`) |
| 5 | Phiên khác vừa đổi | Bấm lại | 409 `module_state_changed` kèm trạng thái mới | `platform/modules.test.ts` (`module_state_changed`) |

#### US-CT-05. Tạo link mời nhân viên

Là **Admin**, tôi muốn tạo link mời kèm vai trò sẽ gán, để nhân viên tự đăng ký mà tôi không phải gửi mật khẩu.

- **Màn hình:** `/admin/staff` (`InviteStaffDialog`)
- **Quyền:** `identity.account.manage`
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.5 dòng "Mời nhân viên"

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Admin chọn vai trò Sale | Tạo link | Nhận link `/tham-gia#<token>` hạn 72 giờ; nhật ký ghi `create` lời mời | `staff/invitations-admin.test.ts` AC-C1 |
| 2 | Admin chọn vai trò **tự tạo** có quyền Admin không có | Tạo link | 403 `forbidden` `permission_not_held`; vai trò có sẵn Sale, Nhân viên kho thì tạo được link như dòng 1 | `staff/invitations-admin.test.ts` AC-C2 |
| 3 | Bất kỳ | Chọn vai trò CEO | 403 `forbidden` `protected_account` | `staff/invitations-admin.test.ts` AC-C2 |
| 4 | Link `open` hoặc `claimed` | Admin xem tab "Link đã tạo" | Thấy link chưa nộp: vai trò, người tạo, hạn, email (khi `claimed`) | `staff/invitations-revoke.test.ts` |
| 5 | Link `open` hoặc `claimed` | Admin huỷ link | Lời mời sang `revoked`; nhật ký ghi "Huỷ link" (`update`, `operation` `revoke`); người cầm link mở lại thì 410 `invitation_invalid` | `staff/invitations-revoke.test.ts` |
| 6 | Yêu cầu đã nộp (`pending`), đã duyệt, đã từ chối hoặc đã huỷ | Admin huỷ link | 409 `invalid_transition` kèm `current` (lời mời, trạng thái hiện tại); không đổi gì | `staff/invitations-revoke.test.ts` |
| 7 | Lệch `version` (người được mời vừa xin mã hay nộp, Admin khác vừa huỷ) | Admin huỷ link | 409 `version_conflict` kèm `current` | `staff/invitations-revoke.test.ts` |

**Ghi chú:** FE dùng `POST /identity/invitations`, hiện link để sao chép (FE#148, PR FE#237). Tab "Link đã tạo" đọc `GET /identity/invitations?status=open,claimed`.

#### US-CT-06. Tham gia công ty qua link mời

Là **người được mời**, tôi muốn mở link, xác minh email và đặt mật khẩu, để gửi yêu cầu vào công ty.

- **Màn hình:** `/tham-gia#<token>` (FE#148)
- **Quyền:** công khai, chỉ cần token của link; giới hạn tần suất theo IP và email; không API nào trả 401
- **Căn cứ:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 3.1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Link còn hạn | Mở link | Thấy tên công ty, form email và họ tên | `staff/join-flow.test.ts` |
| 2 | Đã gửi email | Xin mã | Thư chứa mã OTP; giao diện không hiện mã | `staff/join-edge.test.ts` AC-C4, C20 |
| 3 | Nhập đúng mã, email mới | Đặt mật khẩu và nộp | Yêu cầu sang `pending`, hiện "chờ duyệt"; chưa tạo tài khoản | `staff/join-edge.test.ts` AC-C7, C8 |
| 4 | Nhập đúng mã, email đã có tài khoản | Nộp | Kiểm mật khẩu hiện có, không đổi mật khẩu | `staff/join-edge.test.ts` AC-C9 |
| 5 | Email đã là thành viên | Nhập mã | 409 `already_member` | `staff/join-edge.test.ts` AC-C10 |
| 6 | Nhập sai mã nhiều lần, hoặc xin mã liên tục |  | 429; bộ đếm theo email không bị người khác đốt | `staff/join-edge.test.ts` AC-C5, C6; `staff/join-limits.test.ts` |
| 7 | Link hết hạn hoặc sai | Mở link | 410 hoặc 422; không trả 401 | `staff/join-edge.test.ts` AC-C3 |
| 8 | Link đã bị Admin huỷ | Mở link, xin mã, nhập mã hoặc nộp | 410 `invitation_invalid` | `staff/invitations-revoke.test.ts` |
| 9 | Đã nhập đúng mã | Nộp yêu cầu | Thành viên `active` có quyền `identity.account.manage` nhận thư "có yêu cầu chờ duyệt" kèm link tab Chờ duyệt | `staff/invitation-mail.test.ts` |

#### US-CT-07. Duyệt yêu cầu tham gia

Là **Admin**, tôi muốn duyệt hoặc từ chối người đã đăng ký qua link, để chỉ đúng người vào công ty.

- **Màn hình:** `/admin/staff?tab=pending`, tab "Chờ duyệt" (FE#148)
- **Quyền:** `identity.account.manage` (duyệt), `identity.account.view` (xem)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu `pending` | Duyệt | Tạo tài khoản (nếu mới), membership, gán vai trò của link; người đó đăng nhập được | `staff/invitations-admin.test.ts` AC-C13, C14 |
| 2 | Vai trò của link đã bị xoá | Duyệt | 409 `invitation_outdated` | `staff/invitations-admin.test.ts` AC-C16 |
| 3 | Link đã hết hạn | Duyệt | Vẫn duyệt được | `staff/invitations-admin.test.ts` (link quá 72 giờ) |
| 4 | Yêu cầu `pending` | Từ chối | Không tạo gì; nhật ký ghi "Từ chối" (`update`, `operation` `reject`) | `staff/invitations-admin.test.ts` AC-C15 |
| 5 | Cầm link nhưng chưa được duyệt | Đăng nhập | Không vào được công ty | (chưa có ca) |
| 6 | Yêu cầu `pending` | Duyệt hoặc từ chối | Người đăng ký nhận thư báo kết quả (duyệt: kèm link đăng nhập); SMTP lỗi thì việc duyệt vẫn thành công | `staff/invitation-mail.test.ts` |
| 7 | Lời mời chưa nộp (`open`, `claimed`) hoặc đã quyết định | Duyệt hoặc từ chối | 409 `invalid_transition` kèm `current`; câu báo nói lời mời đang ở bước nào | `staff/invitations-admin.test.ts` AC-C17 |

#### US-CT-08. Đổi vai trò, khoá nhân viên

Là **Admin**, tôi muốn đổi vai trò hoặc khoá một nhân viên, để quyền luôn khớp việc người đó đang làm.

- **Màn hình:** `/admin/staff` (`EditStaffRolesDialog`)
- **Quyền:** `identity.account.manage`
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.2 bước 4, [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) E75

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Nhân viên Sale | Admin thêm vai trò Kho | Lưu theo `version`; nhật ký ghi "Đổi vai trò" và tên vai trước, sau | `staff/members.test.ts` AC-B2 |
| 2 | Đích là CEO hoặc chính mình | Đổi vai trò, khoá | 403 `forbidden` `protected_account` | `staff/members.test.ts` AC-B4 |
| 3 | Hai Admin sửa cùng lúc | Người sau lưu | 409 `version_conflict` kèm bản mới nhất | `staff/members.test.ts` AC-B6 |
| 4 | Nhân viên còn phiếu đang làm | Khoá | Phiếu vẫn còn, người có quyền khác làm tiếp | (chưa có ca) |
| 5 | Vai trò tự tạo có quyền Admin không có | Admin thêm hoặc gỡ vai đó cho nhân viên | 403 `forbidden` `permission_not_held`; vai trò có sẵn Sale, Nhân viên kho thì lưu được (dòng 1) | `staff/members.test.ts` AC-B3 |
| 6 | Nhân viên đang bị khoá (hoặc đang hoạt động) | Khoá (hoặc mở khoá) | 409 `invalid_transition` kèm `current` (nhân viên); không ghi nhật ký | `staff/members.test.ts` AC-B6 |

#### US-CT-09. Tạo vai trò tuỳ biến

Là **Admin**, tôi muốn tạo vai trò với tập quyền chọn từ danh sách, để phân việc sát cách công ty vận hành.

- **Màn hình:** `/admin/roles` (`RolesPage`, `RoleFormDialog`)
- **Quyền:** `identity.role.manage`; xem danh sách vai trò cần `identity.role.view`

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Admin | Tạo vai trò chỉ gồm quyền mình có | Lưu được | `access/roles.test.ts` AC-10 |
| 2 | Admin | Chọn quyền mình không có (ví dụ `inventory.cost.view`) | 403 `forbidden` `permission_not_held` | `access/roles.test.ts` AC-13 |
| 3 | Vai trò có sẵn (CEO, Admin, Sale, Kho) | Sửa, xoá | 403 `forbidden` `builtin_role` | `access/roles.test.ts` AC-14 |

#### US-CT-10. Xem nhật ký thao tác

Là **CEO**, tôi muốn xem ai làm gì, lúc nào, để truy được sai sót và các lần tự duyệt.

- **Màn hình:** `/admin/audit-logs`
- **Quyền:** `platform.audit.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11 (ngoại lệ tự duyệt gắn nhãn)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có thao tác ghi | Mở nhật ký | Thấy người làm, thời gian (giờ Việt Nam), thao tác cụ thể (Tạm khoá, Mở khoá, Đổi vai trò, Huỷ link, bước duyệt…), đối tượng bằng tên (nhân viên "Họ tên (email)", số chứng từ, tên gian hàng; không tên bảng, không mã id), trước/sau (vai trò bằng tên) | `audit/logs.test.ts` |
| 2 | CEO tự duyệt phiếu mình lập | Xem nhật ký | Dòng đó có nhãn tự duyệt | `core/platform/self-approval.test.ts` (nhật ký) |
| 3 | Sale | Mở trang | Không thấy menu; API 403 `forbidden` | `audit/logs.test.ts` (Sale 403 `forbidden`) |

#### US-CT-11. Quản trị nền tảng xem và khoá công ty

Là **quản trị nền tảng**, tôi muốn xem các công ty và khoá công ty vi phạm, để vận hành Commerio mà không đụng dữ liệu kinh doanh.

- **Màn hình:** `/platform/overview`, `/platform/companies`, `/platform/audit-logs`
- **Quyền:** tài khoản mang cờ quản trị nền tảng (không phải vai trò trong công ty, không có trong [kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md)); gỡ cờ thì bị chặn ngay ở request kế tiếp
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Công ty đang hoạt động | Khoá kèm lý do | Mọi thành viên của công ty bị chặn; nhật ký nền tảng ghi lại | `platform/admin.test.ts` (khoá công ty) |
| 2 | Quản trị nền tảng | Gọi API đơn, sản phẩm của một công ty | Bị chặn | `platform/admin.test.ts` (token không có công ty) |
| 3 | Người dùng công ty | Mở `/platform` | Không vào được | `platform/admin.test.ts` (không có cờ: 403 `forbidden`) |
| 4 | Công ty giữ mã số thuế không phải của mình | Quản trị nền tảng gỡ mã số thuế, kèm lý do | Công ty đó không còn mã số thuế, CEO nhận thư báo kèm lý do và tự nhập lại mã đúng ở hồ sơ công ty; doanh nghiệp đúng đăng ký được bằng mã này; nhật ký nền tảng ghi lại ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 2.1) | (chưa có ca) |

#### US-CT-12. Được dẫn thiết lập ngay sau đăng ký

Là **CEO vừa đăng ký**, tôi muốn được dẫn lần lượt qua các việc bắt buộc trước khi bán trong một wizard, thấy còn bao nhiêu bước, để bắt đầu bán mà không phải tự mò từng trang.

- **Màn hình:** `/c/:companyId/welcome`, khung wizard riêng không có menu app. Thanh bước ngang 8 bước: Hồ sơ công ty và thuế, Kết nối gian hàng, Liên kết SKU sàn, Danh mục sản phẩm, Đồng bộ tồn lần đầu, Phí sàn, Đồng bộ đơn từ thời điểm nào, Tồn đầu kỳ (đổi 09/12/2026: thêm thuế vào bước 1 và bước Phí sàn, `24-flow-mvp-moi.md` mục 6.1). Thiết lập gian hàng (US-GH-03) và phiếu kiểm kê đầu kỳ nhúng trong wizard, không chuyển trang
- **Quyền:** mỗi bước theo quyền của mục tương ứng ở [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 23
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.1 bước 4; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 23, 18.1, 18.4 (kết nối OAuth), 18.7.5 (tạo SKU kho từ SKU sàn)
- **Đổi 20/11/2026:** bỏ bước Tính năng (phân hệ có mặc định dùng được ngay); sản phẩm đầu tiên thành việc tuỳ chọn ở Tổng quan
- **Đổi 24/11/2026:** onboarding bắt buộc, không lối thoát; thanh bước ngang 7 bước thay 4 bước lồng wizard con; thêm bước Danh mục sản phẩm (Thành chốt 21/11 và 24/11/2026)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | CEO vừa nhập đúng mã đăng ký (US-CT-01 ca 2) | Vào công ty mới | Mở `/welcome` ở bước Hồ sơ công ty; thanh bước 0/7, không có menu app | (chưa có ca) |
| 2 | Đang ở một bước chưa xong | Xem nút Tiếp | Nút khoá, cạnh nút ghi việc cần làm để mở bước sau; xong theo dữ liệu thật (`GET /onboarding`) thì nút mở | (chưa có ca) |
| 3 | Đang ở bước Kết nối gian hàng | Chọn Lazada hoặc TikTok | Đi luồng uỷ quyền như US-GH-01; uỷ quyền xong về thẳng bước Liên kết SKU sàn; khối tiến độ category của sàn hiện ở đầu bước | (chưa có ca) |
| 3b | Đang ở bước Kết nối gian hàng, sàn có `methods` chứa `token` (shop thử Lazada) | Dán access token, refresh token ngay trong bước rồi bấm Kết nối | Như US-GH-02 ca 1; không mở hộp hay trang khác, sang bước Liên kết SKU sàn | (chưa có ca) |
| 4 | Shop đã bán trên sàn, chưa có sản phẩm trong Commerio | Ở bước Liên kết SKU sàn, chọn "Tạo SKU kho" cho các SKU sàn chưa khớp; ở bước Danh mục sản phẩm chọn danh mục cho từng sản phẩm sàn (có gợi ý); rồi hoàn tất | Mỗi SKU sàn chọn tạo có một SKU kho mã là SKU người bán và listing `live` ghép với nó; biến thể cùng sản phẩm sàn thành một sản phẩm cha, đúng danh mục đã chọn; phiếu kiểm kê đầu kỳ gồm các SKU đó | (chưa có ca) |
| 4b | Ba sản phẩm sàn chọn tạo: áo khoác, hộp cơm, móc khoá | Mở bước Danh mục sản phẩm | Ba dòng, mỗi dòng một sản phẩm sàn kèm số biến thể, ô danh mục điền sẵn gợi ý từ category sàn; dòng không có gợi ý để trống; nút Tiếp khoá tới khi mọi dòng có danh mục | (chưa có ca) |
| 4c | Không chọn Tạo SKU kho cho SKU nào | Bấm Tiếp ở bước Liên kết SKU sàn | Bước Danh mục sản phẩm có dấu xong, đi thẳng sang Đồng bộ tồn lần đầu | (chưa có ca) |
| 5 | Đang ở bước nào cũng được, công ty chưa xong onboarding lần nào | Gõ URL một trang khác của công ty (vd `/c/:id/sales/orders`) | Về `/welcome` ở bước đầu tiên chưa xong. Không có nút "Để sau", menu, Ctrl K, chuông, đổi công ty; chỉ còn Đăng xuất | (chưa có ca) |
| 6 | Người dùng tải lại trang, hoặc đăng xuất rồi đăng nhập lại | Mở trang | Đứng ở bước bắt buộc đầu tiên chưa xong; bước đã xong có dấu xong, bấm xem lại được; không có cờ "đã xem"; lựa chọn ở bước 3–6 còn nguyên, bước đã bấm Tiếp vẫn có dấu xong (bản nháp) | (chưa có ca) |
| 7 | Người thiếu quyền của một bước | Mở `/welcome` | Bỏ bước đó; không còn bước nào thì vào app bình thường, đầu trang có dải "Công ty đang thiết lập" | (chưa có ca) |
| 8 | Mọi bước bắt buộc đã xong | Ở bước cuối | Trang "Sẵn sàng bán" liệt kê việc tuỳ chọn, nút "Vào Tổng quan"; từ đó mở app không về `/welcome` nữa, kể cả khi sau này ngắt hết gian hàng | (chưa có ca) |
| 9 | Đang ở bước Liên kết SKU sàn, đã đánh dấu Tạo SKU kho cho 18 SKU | Xem bộ đếm | Ghi "18 sẽ tạo khi hoàn tất", không ghi "Đã liên kết 18 / 18" | (chưa có ca) |
| 10 | Gian hàng TikTok đầu tiên của nền tảng, cây category chưa có | Nối xong | Khối tiến độ ghi đang tải category; tải xong ghi số category và số category gian hàng được bán; lỗi thì có nút Thử lại; không chặn nút Tiếp | (chưa có ca) |
| 11 | Đang ở bước 5 hoặc 7 | Bấm "Mời nhân viên kho", nhập email | Hộp mời mở trong wizard, vai trò Nhân viên kho chọn sẵn; gửi xong ở lại bước; mục `invite_staff` tính xong | (chưa có ca) |
| 12 | Công ty ở bước 3; nhân viên kho đã được mời | Nhân viên kho đăng nhập | Không bị đưa vào wizard; đầu trang có dải "Công ty đang thiết lập" | (chưa có ca) |
| 13 | Công ty ở bước 7, phiếu đầu kỳ nháp | Nhân viên kho đăng nhập | Vào thẳng bước 7; bấm "Điền theo tồn sàn" thì hiện nhắc kiểm lại từng dòng; gửi duyệt xong ra khỏi wizard; CEO đăng nhập thì vào bước 7 để duyệt | (chưa có ca) |
| 14 | Bỏ qua mọi SKU sàn, công ty chưa có sản phẩm | Hoàn tất thiết lập | Phiếu đầu kỳ rỗng ghi sổ ngay; bước 7 có dấu xong; sang trang "Sẵn sàng bán" | (chưa có ca) |
| 15 | Đang ở bước 4, gian hàng mất uỷ quyền | Mở lại wizard | Bước 4 hiện "Kết nối lại"; kết nối xong về bước 4, lựa chọn cũ còn nguyên | (chưa có ca) |
| 16 | Đang ở bước 3, nối nhầm gian hàng | Bấm "Ngắt, nối gian hàng khác" | Gian hàng bị ngắt, nháp xoá, về bước 2 | (chưa có ca) |

#### US-CT-13. Theo dõi checklist thiết lập ở Tổng quan

Là **CEO hoặc Admin của công ty mới**, tôi muốn thấy còn việc thiết lập nào chưa làm và tới thẳng màn làm việc đó, để công ty sẵn sàng bán.

- **Màn hình:** `/` (trang chủ công ty, `CompanyHomePage`): dải tiến độ việc bắt buộc và bảng "Việc nên làm thêm"
- **Quyền:** mọi thành viên đã chọn công ty; mỗi mục chỉ hiện với người có quyền làm việc đó (bảng mục 23 của 21)
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 6.1 bước 4, 6.5; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 23
- **Đổi 20/11/2026:** tách thẻ một danh sách thành dải việc bắt buộc và bảng việc tuỳ chọn; thêm sản phẩm và bật Báo cáo là tuỳ chọn
- **Đổi 24/11/2026:** dải chỉ hiện khi công ty đã xong onboarding lần đầu; trước đó người có quyền bị đưa về `/welcome`. Ca "công ty vừa đăng ký" chuyển sang US-CT-12 ca 1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Công ty đã xong onboarding, rồi ngắt mọi gian hàng | CEO vào Tổng quan | Dải "Còn n việc trước khi bắt đầu bán", việc kế tiếp là Kết nối gian hàng, nút "Tiếp tục thiết lập" mở `/welcome`; không ép chuyển trang | (chưa có ca) |
| 1b | Công ty vừa xong onboarding | Vào Tổng quan | Bảng "Việc nên làm thêm" có thêm sản phẩm, mời nhân viên, bật Báo cáo, mỗi mục một nút tới màn làm việc | (chưa có ca) |
| 2 | Đã làm xong một việc (vd đã lưu địa chỉ công ty) | Quay lại Tổng quan | Việc đó tự tính xong; không có nút "đánh dấu xong" tay | (chưa có ca) |
| 3 | Đã kết nối gian hàng nhưng chưa hoàn tất thiết lập | Bấm "Tiếp tục thiết lập" | Mở `/welcome` ở bước đầu tiên chưa xong trong bốn bước thiết lập của gian hàng đó, thiết lập ngay trong wizard | (chưa có ca) |
| 4 | Gian hàng đầu tiên đã hoàn tất thiết lập, phiếu kiểm kê đầu kỳ chưa ghi sổ | Bấm "Tiếp tục thiết lập" | Mở bước Tồn đầu kỳ, phiếu đó hiện ngay trong bước | (chưa có ca) |
| 5 | Mọi việc bắt buộc đã xong | Vào Tổng quan | Không có dải tiến độ; bảng việc tuỳ chọn còn tới khi mọi mục tuỳ chọn xong | (chưa có ca) |
| 6 | Đăng nhập Sale (không có quyền mục nào) | Vào Tổng quan | Không có dải, không có bảng | (chưa có ca) |
| 7 | Người dùng thu gọn bảng việc tuỳ chọn | Tải lại trang | Bảng vẫn thu gọn trên trình duyệt đó (bộ nhớ trình duyệt, không lưu ở BE) | (chưa có ca) |
| 8 | Công ty chưa xong onboarding; Admin được mời không có quyền mục nào còn lại | Vào app | Vào được các trang theo quyền, đầu trang có dải "Công ty đang thiết lập" | (chưa có ca) |

#### US-CT-14. Xem giới thiệu Commerio trước khi đăng ký

Là **chủ shop bán trên Lazada, TikTok Shop chưa có tài khoản Commerio**, tôi muốn xem Commerio làm được gì ngay ở trang đầu, để quyết định có đăng ký công ty hay không.

- **Màn hình:** `/` gốc của ứng dụng (không nằm trong `/c/:companyId`) khi chưa đăng nhập: trang giới thiệu. Nút "Đăng ký công ty" mở `/register` (US-CT-01), nút "Đăng nhập" mở `/login` (US-CT-02)
- **Quyền:** công khai; không gọi API cần đăng nhập
- **Căn cứ:** [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 1 (luồng 7 bước, trục của trang), mục 6.1 bước 1; nội dung chỉ nhắc chức năng đã có route trên `main` của commerio-backend, theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3–11

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Chưa đăng nhập | Mở `/` | Hiện trang giới thiệu: Commerio quản lý hàng, kho, đơn và tiền cho người bán trên Lazada, TikTok Shop, theo luồng 7 bước; có nút "Đăng ký công ty" và "Đăng nhập". Không chuyển sang `/login` như trước | (chưa có ca) |
| 2 | Đang ở trang giới thiệu | Bấm "Đăng ký công ty" hoặc "Đăng nhập" | Mở `/register` hoặc `/login`; đăng ký xong vào thẳng công ty mới như US-CT-01 | (chưa có ca) |
| 3 | Đã đăng nhập | Mở `/` | Không thấy trang giới thiệu; đi như trước: quản trị nền tảng vào `/platform`, đã chọn công ty vào `/c/:companyId`, chưa chọn thì `/select-company` | (chưa có ca) |
| 4 | Chưa đăng nhập, mở link sâu (vd `/c/:companyId/sales/orders`) | Mở link | Vẫn chuyển sang `/login` rồi quay lại link đó sau khi đăng nhập; trang giới thiệu chỉ ở `/` | (chưa có ca) |
| 5 | Trang giới thiệu | Đọc mọi khối | Mỗi chức năng được nhắc đều có màn chạy với API thật trên staging; ảnh minh hoạ chụp từ staging (dữ liệu thử của nhóm). Chức năng chưa làm hoặc ngoài MVP (cổng thanh toán, trợ lý AI, dự báo dòng tiền, xuất sang MISA, nhiều kho) không xuất hiện | (chưa có ca) |

**Ghi chú:** trang tĩnh của FE, không cần route BE. Chức năng ra hay vào MVP thì sửa trang trong cùng PR đổi chức năng đó. Câu về trang dẫn thiết lập `/welcome` (US-CT-12) chỉ thêm sau khi commerio-backend#461 merge.

### 6.2 SP. Sản phẩm và giá

> Khoa, [#30](https://github.com/DA-EC-System/Documents/issues/30). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5 (sản phẩm), mục 6.2 (bộ lọc giá), mục 12 E15–E19; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 5, 17; sơ đồ B1. Hiện trạng đối chiếu code ngày 30/10/2026.

Giáp ranh với epic khác:
- SKU sinh ra khi ghi sổ phiếu nhận có dòng sản phẩm mới: **NH** (đổi 22/11/2026, trước đây là lúc CEO duyệt đề nghị).
- Đẩy lên sàn, listing, duyệt giá mới: **GH**.
- Phiên bản cấu hình phí, thuế: **TI** (D4.4).
- Ngưỡng tồn và cảnh báo dưới ngưỡng: **TK**.

**Danh sách**

| Mã | Story | Vai trò | Hiện trạng |
|---|---|---|---|
| US-SP-01 | Thiết lập nhóm hàng, thuộc tính, quy tắc SKU của công ty | CEO, Admin | Có |
| US-SP-02 | Tạo sản phẩm có biến thể | CEO, Admin | Có; giới hạn 2 trục mới chặn ở DB (`position in (0, 1)`), service chưa trả lỗi rõ |
| US-SP-03 | Hoàn thiện thông tin sản phẩm | Admin | Có nhãn Chờ hoàn thiện; cần kiểm đủ trường bắt buộc [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.2 |
| US-SP-04 | Điền hàng loạt có gợi ý | Admin | **Chưa có** (bảng tính, Excel, giá trị gợi ý) |
| US-SP-05 | Thêm, bỏ biến thể | CEO, Admin | Có thêm và lưu trữ biến thể; luật đổi trục chưa kiểm |
| US-SP-06 | Tạm ngừng, ngừng nhập, bán lại | CEO, Admin | FE có; **BE chưa có route chuyển** (chỉ có lưu trữ) |
| US-SP-07 | Lưu trữ, khôi phục sản phẩm | CEO, Admin | BE lưu trữ không điều kiện; chưa kiểm điều kiện lưu trữ, chưa có `archive_blocked`, chưa có khôi phục |
| US-SP-08 | Tìm và lọc sản phẩm theo nhãn | Mọi vai trò có `catalog.product.view` | Có |
| US-SP-09 | Xem trước giá niêm yết theo gian hàng | Admin | (bỏ, trùng US-GH-09) |
| US-SP-10 | Cảnh báo listing rơi dưới giá thấp nhất khi giá vốn đổi | Admin | (bỏ, trùng US-GH-09) |
| US-SP-11 | Xem trang sản phẩm đủ thông tin (category theo sàn, tồn, listing) | Mọi vai trò có `catalog.product.view` | **Chưa có** ([commerio-backend#467](https://github.com/DA-EC-System/commerio-backend/issues/467)) |

Để sau, nhóm xét lại khi implement (chưa viết story):
- Nhập sản phẩm từ file bằng AI ([commerio-backend#121](https://github.com/DA-EC-System/commerio-backend/issues/121), [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 22): thuộc MVP nhưng chưa viết story.
- Xoá hẳn SKU "Chờ hoàn thiện" chưa có chứng từ ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.1): BE chưa có route xoá hẳn, `DELETE` hiện là lưu trữ.

#### US-SP-01. Thiết lập nhóm hàng, thuộc tính, quy tắc SKU của công ty

Là **Admin**, tôi muốn sắp sản phẩm theo nhóm hàng, đặt một mẫu mã SKU cho cả công ty và quản thuộc tính (màu, size), để sản phẩm có mã đồng nhất và lọc được theo nhóm (đổi 19/11/2026: thay danh mục giữ quy tắc SKU).

- **Màn hình:** `/catalog/setup` (`CatalogSetupPage`, `CategoryFormDialog`, `AttributeFormDialog`)
- **Quyền:** `catalog.group.manage` (tên cũ `catalog.category.manage`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Công ty có mẫu `AO-{SEQ}-{VAL}` (cú pháp ở [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 5.1) | Tạo áo trắng size M | Mã SKU sinh theo mẫu, ví dụ `AO-0001-TRANG-M` | (chưa có ca) |
| 1a | Nhóm "Áo" còn 3 sản phẩm | Xoá nhóm | Pop-up danh sách sản phẩm; chuyển hết sang nhóm khác thì mới xoá được | (chưa có ca) |
| 2 | Thuộc tính đang dùng ở biến thể | Xoá | Bị chặn | (chưa có ca) |
| 3 | Sale | Mở trang | Không thấy nút sửa; API 403 `forbidden` | (chưa có ca) |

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
| 3 | Thêm trục thứ ba | Lưu | Nút thêm nhóm phân loại bị khoá, câu "tối đa 2" (giới hạn của Lazada); API 422 `errors.axes` | (chưa có ca) |
| 3a | Gõ tên trục "Hoạ tiết" chưa có, giá trị "Kẻ caro" | Lưu | Thuộc tính, giá trị tạo cùng sản phẩm; trục gắn nhãn "Tự đặt" | (chưa có ca) |
| 3b | Tên trục 16 ký tự hoặc giá trị 21 ký tự | Rời ô | Báo lỗi ngay tại ô (luật Lazada 15/20) | (chưa có ca) |
| 4 | Hai SKU trùng tổ hợp giá trị | Lưu | 409 `variant_exists` | (chưa có ca) |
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
| 2 | Điền đủ tên, SKU, nhóm hàng, giá muốn bán, ngưỡng tồn, 1 ảnh, cân nặng, kích thước gói | Lưu | SKU "Sẵn sàng" | (chưa có ca) |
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
| 1 | SKU `selling` có listing `live` | Tạm ngừng bán | `paused`; mọi listing `live` → `hidden` | [B1-01](kiem-thu/ca-theo-so-do.md#b1) |
| 2 | SKU `paused` | Listing vừa được sàn duyệt lên `live` | Tự ẩn ngay (E25) | (chưa có ca) |
| 3 | SKU `paused` | Bỏ tạm ngừng | `selling`; listing `hidden` → `live` | [B1-03](kiem-thu/ca-theo-so-do.md#b1) |
| 4 | SKU `selling` | Ngừng nhập | `discontinued`; vẫn bán hết tồn, không lập được đề nghị nhập mới | [B1-04](kiem-thu/ca-theo-so-do.md#b1) |
| 5 | SKU `discontinued` | Tạm ngừng bán | `paused` | [B1-02](kiem-thu/ca-theo-so-do.md#b1) |
| 6 | SKU `paused` | Ngừng nhập | `discontinued` | [B1-05](kiem-thu/ca-theo-so-do.md#b1) |
| 7 | SKU `discontinued` | Nhập lại | `selling` | [B1-06](kiem-thu/ca-theo-so-do.md#b1) |
| 8 | Sale, Kho | Gọi bất kỳ thao tác chuyển | 403 `forbidden` | [B1-01q](kiem-thu/ca-theo-so-do.md#b1)…[B1-06q](kiem-thu/ca-theo-so-do.md#b1) |
| 9 | Thao tác không hợp lệ với trạng thái hiện tại (ví dụ `unpause` khi đang `selling`) | Gọi | 409 `invalid_transition`, trạng thái không đổi | [B1-X01](kiem-thu/ca-theo-so-do.md#b1)…[B1-X04](kiem-thu/ca-theo-so-do.md#b1) |
| 10 | Sản phẩm cha 6 SKU | Tạm ngừng bán ở cha | Thao tác hàng loạt; nhãn cha "Đang tạm ngừng bán 6/6" | (chưa có ca) |

#### US-SP-07. Lưu trữ, khôi phục sản phẩm

Là **Admin**, tôi muốn lưu trữ mẫu đã bỏ hẳn, để danh sách gọn mà lịch sử chứng từ vẫn còn.

- **Màn hình:** `/catalog/products/:productId`
- **Quyền:** `catalog.product.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.1 "Điều kiện lưu trữ", N8

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU `discontinued`; tồn thực, đang về, chờ xử lý đều = 0; không có đơn mở, yêu cầu trả mở, phiếu trả NCC chưa kết thúc, listing Đang đăng | Lưu trữ | `archived`; gỡ mọi listing; ẩn khỏi danh sách | [B1-07](kiem-thu/ca-theo-so-do.md#b1) |
| 2 | Vướng một trong các điều kiện ở dòng 1 | Lưu trữ | 409 `archive_blocked`, liệt kê lý do chặn | [B1-07g](kiem-thu/ca-theo-so-do.md#b1) |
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
| 2 | Có listing `live` và một listing `rejected` | Xem | Nhãn chính "Đang bán", nhãn phụ "Listing lỗi" | (chưa có ca) |
| 3 | Cha có 4/6 SKU đang bán | Xem | "Đang bán 4/6" | (chưa có ca) |
| 4 | Mọi SKU `archived` | Xem danh sách mặc định | Cha không hiện | (chưa có ca) |
| 5 | Sale | Mở sản phẩm | Không thấy giá vốn (chỉ CEO có `inventory.cost.view`) | (chưa có ca) |

#### US-SP-09. Xem trước giá niêm yết theo gian hàng (bỏ, trùng US-GH-09)

Tiêu chí hộ kinh doanh cộng thuế sàn, cảnh báo phí > 50% và ghi chú không hiện giá vốn đã chuyển sang US-GH-09.

#### US-SP-10. Cảnh báo listing rơi dưới giá thấp nhất khi giá vốn đổi (bỏ, trùng US-GH-09)

US-GH-09 tiêu chí 3, 4 đã gồm tính lại khi đầu vào đổi và cảnh báo rơi dưới giá thấp nhất.

#### US-SP-11. Xem trang sản phẩm đủ thông tin

Là **nhân viên**, tôi muốn mở một sản phẩm là thấy ngay category của nó trên từng sàn, tồn theo biến thể và listing ở từng gian hàng, để không phải mở Kho, Gian hàng, trang đẩy mới biết sản phẩm đang ra sao.

- **Màn hình:** `/catalog/products/:id` (`ProductFormPage`)
- **Quyền:** `catalog.product.view`; khối sàn và listing cần thêm `shop.view`; số tồn, thẻ kho cần `inventory.stock.view`; giá vốn cần `inventory.cost.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục Nhóm hàng / Category sàn, mục 5.1 "Hiển thị", mục 7; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 15.2 (`productId` của `GET /inventory/stock`), 18.5 (`GET /channel/products/:productId/specs/:platform`, `GET /channel/products/:productId/listings`); Thành chốt hướng 20/11/2026 ([commerio-backend#467](https://github.com/DA-EC-System/commerio-backend/issues/467))

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Sản phẩm có 4 SKU: 3 `selling`, 1 `paused` | Mở trang | Đầu trang hiện nhóm hàng, "3 đang bán · 1 tạm ngừng" (đếm theo SKU), tổng có thể bán (cộng `available` các SKU), số gian hàng có listing `live` | (chưa có ca) |
| 2 | Sản phẩm đã có spec TikTok | Mở trang | Khối "Trên sàn" hiện đường dẫn category TikTok đủ từ gốc tới lá (các cấp cùng cỡ chữ, lá đậm), nguồn ("Chọn lúc đẩy" hoặc "Đọc từ sàn khi ghép"), đủ hay thiếu bao nhiêu attribute | (chưa có ca) |
| 3 | Công ty có gian hàng Lazada, sản phẩm chưa có spec Lazada | Mở trang | Dòng Lazada hiện "Chưa chọn category Lazada" và nút Chọn category mở trang đẩy | (chưa có ca) |
| 4 | Spec `categoryStatus` là `changed` hoặc `removed` | Mở trang | Dòng sàn đó có cảnh báo category đã đổi hoặc bị xoá trên sàn, nút Sửa category | (chưa có ca) |
| 5 | Một listing có `externalCategoryId` khác category của spec | Mở trang | Dòng sàn hiện "Trên <gian hàng> đang ở: <đường dẫn đủ>"; đổi category làm ở trang đẩy (`apply-category`) | (chưa có ca) |
| 6 | Người xem có `inventory.stock.view` | Mở trang | Bảng biến thể có tồn thực, đang giữ, có thể bán từng SKU; có `inventory.cost.view` thì thêm giá vốn bình quân, không có thì không hiện cột | (chưa có ca) |
| 7 | SKU có listing ở hai gian hàng | Mở trang | Ô "Trên sàn" của SKU hiện mỗi gian hàng một nhãn kèm trạng thái listing | (chưa có ca) |
| 8 | Bấm một SKU | Mở chi tiết | Thấy bảy con số tồn và thẻ kho gần nhất; danh sách listing từng gian hàng (trạng thái, giá đang bán, giá đã đẩy, tồn trên sàn, lỗi đồng bộ) | (chưa có ca) |
| 9 | Người xem thiếu `shop.view` hoặc `inventory.stock.view` | Mở trang | Không hiện khối, cột cần quyền đó; phần còn lại vẫn xem được, không báo lỗi 403 | (chưa có ca) |

Để sau: link sang sản phẩm trên sàn (chưa có trường URL trong listing); lịch sử thay đổi sản phẩm (chờ nhật ký commerio-backend#352).

### 6.3 GH. Gian hàng và lên sàn

> Thành, [#27](https://github.com/DA-EC-System/Documents/issues/27). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18, sơ đồ C1 (gian hàng), C2 (listing). Điểm khác nhau giữa các sàn đi qua `capabilities` của gian hàng: `listingReview` (sàn duyệt listing trước khi bán), `hideBy` (ẩn bằng tắt sản phẩm hay bằng tồn 0). Cột **Cho** ghi "Lazada" khi tiêu chí kiểm trên shop thử Lazada thật, "giả lập" khi kiểm trên sàn giả lập (WireMock, [commerio-backend#115](https://github.com/DA-EC-System/commerio-backend/issues/115)).

#### US-GH-01. Kết nối gian hàng qua OAuth

Là **Admin**, tôi muốn kết nối gian hàng trên sàn với công ty bằng cách uỷ quyền trên trang của sàn, để Commerio đọc được sản phẩm, đơn và đẩy được tồn, giá mà không cần giữ mật khẩu shop.

- **Màn hình:** `/channel/shops` (danh sách, khu Kết nối gian hàng), `/channel/:platform/callback` (sàn trả về; tự chuyển tiếp sang `/c/:companyId/channel/shops/oauth-callback/:platform`)
- **Quyền:** `channel.shop.connect`; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.1, 18.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Môi trường có adapter Lazada đủ cấu hình OAuth | Admin mở `/channel/shops` | Khu Kết nối chỉ hiện các sàn API trả về, nút theo `methods`; không có sàn nào thì báo "Chưa có sàn nào được bật" | (chưa có ca) |
| 2 | Lazada | Admin bấm Kết nối, uỷ quyền trên sàn | Sàn trả về callback; gian hàng mới tạo ở Chờ thiết lập, FE mở trang thiết lập (US-GH-03) | (chưa có ca) |
| 3 | Một lần uỷ quyền gắn nhiều shop (giả lập tài khoản chính) | Callback trả về | Mọi shop được tạo; FE về danh sách thay vì mở thiết lập | (chưa có ca) |
| 4 | Người dùng bấm từ chối trên trang sàn | Sàn trả về kèm `error` | FE báo đã huỷ uỷ quyền, không gọi BE | (chưa có ca) |
| 5 | Mở trang uỷ quyền quá 10 phút mới quay về | Callback gọi BE | 422 `oauth_state_invalid`, báo phiên kết nối hết hạn | (chưa có ca) |
| 6 | Shop đang gắn với công ty khác, chưa ngắt | Callback gọi BE | 409 `shop_connected_elsewhere`, không tạo gian hàng | (chưa có ca) |
| 7 | Đăng nhập bằng Sale hoặc Kho | Mở `/channel/shops` | Không thấy khu Kết nối; API 403 `forbidden` | (chưa có ca) |

**Ghi chú:** OAuth lần đầu tạo gian hàng ở `connecting`, chưa phải một mũi tên trên sơ đồ C1 nên chưa có ca; [#32](https://github.com/DA-EC-System/Documents/issues/32) cần thêm.

#### US-GH-02. Kết nối gian hàng bằng token dán tay

Là **Admin**, tôi muốn kết nối gian hàng bằng access token lấy trên console của sàn, để nối được shop thử không có mật khẩu đăng nhập.

- **Màn hình:** `/channel/shops` (biểu mẫu Nhập access token); gian hàng đầu tiên thì ô dán token nằm ngay trong bước Kết nối gian hàng của `/welcome` (US-CT-12 ca 3b, đổi 24/11/2026)
- **Quyền:** `channel.shop.connect`; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.4 (`POST /channel/shops/:platform/token`); [tich-hop-san/lazada.md](tich-hop-san/lazada.md) mục 2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, sàn có `methods` chứa `token` | Admin dán access token và refresh token | Gian hàng tạo ở Chờ thiết lập, có hạn token; FE mở thiết lập | (chưa có ca) |
| 2 | Lazada | Admin chỉ dán access token | Gian hàng tạo được, không có hạn; hết hạn thì phải dán token mới | (chưa có ca) |
| 3 | Token sai | Admin bấm Kết nối | Báo sàn từ chối token, không tạo gian hàng | (chưa có ca) |

#### US-GH-03. Thiết lập gian hàng lần đầu

Là **Admin**, tôi muốn ghép các sản phẩm shop đã bán sẵn trên sàn với SKU ở Commerio và chọn cách xử lý tồn đầu kỳ, để gian hàng bắt đầu đồng bộ mà không đẩy nhầm tồn 0 lên sàn.

- **Màn hình:** `/channel/shops/:id/setup` cho gian hàng thứ hai trở đi (các bước: Liên kết SKU sàn, Danh mục sản phẩm, Đồng bộ tồn lần đầu, Đồng bộ đơn từ thời điểm nào; lựa chọn lưu nháp như onboarding). Gian hàng đầu tiên thiết lập trong wizard `/welcome` (US-CT-12), cùng thành phần, không có khung app. Bỏ bước con "Đồng bộ lần đầu" vì không có màn (đổi 24/11/2026)
- **Quyền:** `channel.shop.connect`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Kết nối lần đầu); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.2, 18.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Chờ thiết lập, sàn có SKU người bán trùng SKU Commerio | Admin mở thiết lập | Bảng gợi ý ghép: SKU sàn, SKU Commerio, số có thể bán, tồn trên sàn | (chưa có ca) |
| 2 | Admin đã chọn cách xử lý tồn đầu kỳ | Sang bước Thời điểm bắt đầu lấy đơn | Hiện mốc do BE đề xuất kèm câu giải thích: đơn bàn giao trước mốc chỉ lưu, sau mốc trừ tồn. Admin không sửa được mốc, chỉ xác nhận hoặc quay lại đổi cách xử lý tồn | (chưa có ca) |
| 3 | Gian hàng thứ hai trở đi của công ty; Admin chọn các dòng ghép, tồn đầu kỳ `push`, xác nhận mốc | Bấm Hoàn tất | Mỗi dòng thành listing Đang hoạt động (không đẩy lại); số có thể bán được đẩy lên sàn; gian hàng sang Đã kết nối; thời điểm bắt đầu lấy đơn là lúc hoàn tất | [C1-01](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Gian hàng đầu tiên của công ty; Admin chọn tồn đầu kỳ `stocktake`, xác nhận mốc | Bấm Hoàn tất | Sinh phiếu kiểm kê đầu kỳ nháp; gian hàng ở chế độ chờ kiểm kê lần đầu: không cập nhật tồn lên sàn, không đối chiếu tồn, không giữ hàng; thời điểm bắt đầu lấy đơn là thời điểm đếm; phiếu ghi sổ xong thì trừ tồn các kiện đã bàn giao từ thời điểm đếm trước, rồi phân hàng cho các kiện chưa bàn giao, rồi mới cập nhật tồn lên sàn | (chưa có ca) |
| 4b | Gian hàng đầu tiên của công ty | Chọn tồn đầu kỳ `push` | 422 `errors.openingStock`, báo gian hàng đầu tiên phải kiểm kê đầu kỳ | (chưa có ca) |
| 5 | Admin chưa xác nhận mốc | Bấm Hoàn tất | Không cho hoàn tất, báo cần xác nhận thời điểm bắt đầu lấy đơn | (chưa có ca) |
| 6 | Thiết lập xong | Hệ thống lấy đơn còn mở | Kiện chưa bàn giao được giữ hàng; kiện bàn giao trước mốc chỉ lưu; kiện bàn giao sau mốc trừ tồn | (chưa có ca) |
| 7 | Gian hàng đã Đã kết nối | Gọi lại thiết lập | 409 `invalid_transition` | [C1-X02](kiem-thu/ca-theo-so-do.md#c1) |
| 8 | Đăng nhập Sale hoặc Kho | Hoàn tất thiết lập | 403 `forbidden` | [C1-01q](kiem-thu/ca-theo-so-do.md#c1) |

**Ghi chú:**
- Thời điểm bắt đầu lấy đơn: BE quyết, người dùng xác nhận (chốt 30/10/2026). BE trả mốc đề xuất ở `GET /channel/shops/:id/setup`, FE hiện để Admin xác nhận, không cho sửa (~~commerio-backend#169~~ [commerio-backend#198](https://github.com/DA-EC-System/commerio-backend/issues/198)). FE hiện còn ô "Lấy đơn từ ngày" cho chọn tự do, phải đổi thành bước xem và xác nhận.
- ~~`stocktake` chờ phiếu kiểm kê ([commerio-backend#112](https://github.com/DA-EC-System/commerio-backend/issues/112)); trước đó BE trả 422 `errors.openingStock`.~~ `stocktake` lập phiếu qua cổng của [commerio-backend#245](https://github.com/DA-EC-System/commerio-backend/issues/245); trước khi #245 xong BE trả 501 `not_implemented` (đổi 06/11/2026, commerio-backend#198).

#### US-GH-04. Ghép SKU sàn với biến thể

Là **Admin** hoặc **Sale**, tôi muốn tự ghép SKU trên sàn với biến thể ở Commerio khi mã không trùng nhau, để đơn về trừ đúng tồn và tồn, giá đẩy đúng sản phẩm.

- **Màn hình:** `/channel/shops/:id` (cột SKU sàn, hộp thoại Ghép SKU sàn với biến thể)
- **Quyền:** `channel.listing.match` (CEO, Admin, Sale); ghép sang "không quản tồn" hoặc đổi ghép đã có đơn cần CEO duyệt; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4 (Ghép listing có sẵn), mục 11

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có SKU sàn chưa ghép | Admin chọn biến thể, Lưu ghép | Tạo listing Đang hoạt động, không đẩy lại; dòng hiện "Đã ghép" | (chưa có ca) |
| 2 | SKU đã ghép, đã có đơn dùng ghép này | Admin đổi ghép sang biến thể khác | Chờ CEO duyệt mới đổi | (chưa có ca) |
| 3 | Mọi SKU sàn đã ghép | Admin mở hộp thoại | Báo "Mọi SKU trên sàn đã được ghép" | (chưa có ca) |

**Ghi chú:** chốt 05/11/2026, thay chốt 30/10/2026 (chỉ CEO, Admin): Sale cũng ghép được, qua quyền riêng `channel.listing.match` chỉ dùng để ghép. Quyền `channel.listing.manage` (đẩy, gỡ, đổi giá trên sàn) vẫn chỉ CEO, Admin. Rủi ro ghép sai (đơn trừ nhầm tồn) giữ ở mức chấp nhận được vì đổi ghép đã có đơn và ghép sang "không quản tồn" vẫn chờ CEO duyệt. [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11 sửa theo.

#### US-GH-05. Chọn category và attribute khi đẩy sản phẩm lên sàn

~~Là **Admin**, tôi muốn ghép mỗi danh mục Commerio với một danh mục lá của sàn và điền thuộc tính bắt buộc một lần, để mọi sản phẩm trong danh mục đẩy lên được mà không phải khai lại.~~ (đổi 18/11/2026: bỏ ghép danh mục Commerio → danh mục sàn, Thành chốt)

Là **Admin**, tôi muốn chọn category và điền attribute của sàn cho từng sản phẩm ngay lúc đẩy lên sàn, với gợi ý category của chính sàn, để sản phẩm lên đúng category mà không phải khai lại cho từng gian hàng cùng sàn.

- **Màn hình:** ~~`/channel/shops/:id` (khu Ghép danh mục).~~ Trang đẩy sản phẩm lên sàn, 4 bước: Category · Attributes · Variants · Xem lại & ảnh (đổi 18/11/2026). Trang "Danh mục & thuộc tính", tab Lazada, TikTok để xem cây và attribute (chỉ đọc).
- **Quyền:** `channel.listing.manage`; xem màn gian hàng, xem category và spec cần `channel.shop.view`
- **Căn cứ:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5 (~~Ghép danh mục~~ Category và attribute của sàn); [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 5.2, 5.3; [19-mo-hinh-du-lieu.md](19-mo-hinh-du-lieu.md) mục 3.3 (`product_specs`)

**Tiêu chí chấp nhận**

~~| 1 | Lazada | Admin gõ tìm danh mục sàn | Hiện tối đa 50 danh mục lá, tên là cả đường dẫn | (chưa có ca) |~~
~~| 2 | Đã chọn danh mục lá | Admin điền đủ thuộc tính bắt buộc, lưu | Lưu ghép; sản phẩm thuộc danh mục hết lỗi `category_unmapped` | (chưa có ca) |~~
~~| 3 | Thiếu thuộc tính bắt buộc hoặc chọn ngoài danh sách | Lưu | 422, báo đúng thuộc tính | (chưa có ca) |~~
~~| 4 | Người khác vừa sửa ghép này | Lưu bằng `version` cũ | 409, nhận bản mới nhất | (chưa có ca) |~~
(bốn tiêu chí trên bỏ 18/11/2026, thay bằng bảng dưới)

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Sản phẩm chưa có spec Lazada, có tên và ảnh | Admin mở bước Category | Hiện tối đa 5 gợi ý của Lazada (`GetCategorySuggestion`), đề xuất đầu chọn sẵn, mỗi dòng cả đường dẫn | (chưa có ca) |
| 2 | Gian hàng TikTok, tên sản phẩm từ 25 ký tự | Admin mở bước Category | Hiện 1 leaf gợi ý của TikTok (`Recommend Category`) kèm quyền bán của gian hàng; leaf không `available` thì báo, không cho chọn | (chưa có ca) |
| 3 | Gian hàng TikTok, tên sản phẩm dưới 25 ký tự | Admin mở bước Category | Báo `product_name_too_short` (cần ít nhất 25 ký tự), vẫn cho tìm hoặc duyệt cây | (chưa có ca) |
| 4 | Gợi ý sai hoặc sàn không đoán được (Lazada `701`) | Admin gõ tìm có dấu hoặc không dấu, hoặc duyệt cây | Hiện tối đa 50 leaf `active`, tên là cả đường dẫn; chọn được leaf bất kỳ | (chưa có ca) |
| 5 | Đã chọn leaf | Admin mở bước Attributes | Attribute chia ba tab: Category attributes (lưu theo sản phẩm × sàn), Product info (xuất xứ, thương hiệu của sản phẩm), Company info (tổ chức chịu trách nhiệm, điền sẵn từ hồ sơ công ty); attribute bắt buộc, bắt buộc theo điều kiện được đánh dấu | (chưa có ca) |
| 6 | Sản phẩm có trục phân loại (vd Màu, Cỡ) | Admin mở bước Variants | Mỗi trục ánh xạ sang một sales attribute của sàn hoặc tên trục tự đặt; mỗi giá trị chọn giá trị chuẩn của sàn, bỏ trống thì gửi giá trị tự đặt | (chưa có ca) |
| 7 | Thiếu attribute bắt buộc, chọn ngoài danh sách khi sàn không cho tự nhập, hoặc trục chưa ánh xạ | Lưu spec | 422, báo đúng attribute hoặc trục | (chưa có ca) |
| 8 | Spec đủ | Admin ở bước Xem lại & ảnh, chọn một hay nhiều gian hàng cùng sàn, bấm Đẩy | Lưu spec một lần cho sàn; mỗi gian hàng một dòng đẩy (US-GH-06); gian hàng TikTok không được bán category đó báo `category_not_permitted`, gian hàng khác vẫn đẩy | (chưa có ca) |
| 9 | Sản phẩm đã có spec Lazada | Admin đẩy lên gian hàng Lazada thứ hai | Mở sẵn spec cũ, không phải chọn lại category, attribute | (chưa có ca) |
| 10 | Người khác vừa sửa spec này | Lưu bằng `version` cũ | 409, nhận bản mới nhất | (chưa có ca) |
| 11 | Ghép SKU sàn có sẵn vào biến thể của sản phẩm chưa có spec của sàn đó (US-GH-04, thiết lập gian hàng) | Ghép thành công | Lưu spec nguồn "ghép" với category, attribute đọc từ sản phẩm trên sàn (Lazada `GetProductItem`, TikTok Get Product); attribute không khớp danh sách thì hiện là còn thiếu | (chưa có ca) |
| 12 | Người bán đổi category của sản phẩm trên Seller Center | Lượt đồng bộ listing chạy | Listing ghi category mới; spec lấy từ listing đó báo "Category đã đổi", chặn đẩy mới bằng `spec_incomplete` tới khi lưu lại spec; tồn, giá vẫn đẩy | (chưa có ca) |

**Ghi chú:** gợi ý category theo sản phẩm tương tự (mô hình AI) làm sau; trước mắt chỉ dùng API gợi ý của sàn (gọi thật 18/11/2026: 8/8 ca Lazada, 7/7 ca TikTok tên hợp lệ đề xuất đầu đúng; [tich-hop-san/lazada.md](tich-hop-san/lazada.md) mục 7.2, [tich-hop-san/tiktok.md](tich-hop-san/tiktok.md)).

#### US-GH-06. Đẩy sản phẩm lên sàn

Là **Admin**, tôi muốn chọn nhiều biến thể và đẩy lên một gian hàng, xem kết quả từng dòng, để đưa hàng mới lên bán mà biết ngay dòng nào lỗi, vì sao.

- **Màn hình:** `/channel/shops/:id` (chọn dòng, Đẩy lên sàn, Đẩy lại)
- **Quyền:** `channel.listing.manage`; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.3, 6.4; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, 18.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Đã kết nối, chọn 1–20 biến thể có giá, ảnh, kích thước gói, ~~danh mục đã ghép~~ sản phẩm có spec đủ của sàn (US-GH-05; đổi 18/11/2026) | Admin bấm Đăng lên sàn | Mỗi dòng sang Đang đăng rồi nhận kết quả của riêng dòng đó | [C2-01](kiem-thu/ca-theo-so-do.md#c2)…[C2-04](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Lazada, sàn cho bán ngay | Sàn trả kết quả | Listing sang Đang hoạt động | [C2-05](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Gian hàng có `listingReview` | Sàn trả kết quả | Listing sang Chờ sàn duyệt | [C2-06](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Dòng thiếu giá, ảnh, kích thước hoặc ~~chưa ghép danh mục~~ sản phẩm chưa có spec của sàn, spec còn thiếu (đổi 18/11/2026) | Đẩy | Dòng đó báo `price_missing`, `images_missing`, `dimensions_missing`~~ hoặc `category_unmapped`~~, `category_unmapped` (chưa chọn category sàn) hoặc `spec_incomplete`; các dòng khác vẫn đẩy | (chưa có ca) |
| 5 | Sàn từ chối dữ liệu | Đẩy | Listing sang Đăng lỗi, hiện nguyên văn câu của sàn | [C2-07](kiem-thu/ca-theo-so-do.md#c2) |
| 6 | Giả lập: sàn lỗi tạm | Đẩy | Tự thử lại tối đa 5 lần; quá 30 phút chưa xong thì Đăng lỗi | [C2-07](kiem-thu/ca-theo-so-do.md#c2) |
| 7 | Listing Đang đăng | Đẩy lại | Dòng báo `push_in_progress` | [C2-X05](kiem-thu/ca-theo-so-do.md#c2) |
| 8 | Lazada khoá sản phẩm vì lỗi nội dung (listing Bị sàn khoá) | Admin sửa nội dung rồi đẩy lại | Listing sang Đang đăng, sàn duyệt lại | [C2-04](kiem-thu/ca-theo-so-do.md#c2) |
| 9 | Đăng nhập Sale hoặc Kho | Gọi đẩy | 403 `forbidden` | [C2-01q](kiem-thu/ca-theo-so-do.md#c2)…[C2-04q](kiem-thu/ca-theo-so-do.md#c2) |

**Ghi chú:**
- Màn xem trước theo sản phẩm cha ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.3: giá niêm yết, thực nhận, biên lãi, tồn sẽ đẩy) chưa có.
- Bản hiện tại đẩy mỗi SKU thành một sản phẩm trên sàn, chưa gom phân loại ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5).
- Đẩy lại listing Bị sàn khoá theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4 (chốt 30/10/2026). Máy trạng thái FE đã có mũi tên này (ca C2-04, FE#149). [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, 18.5 đã bỏ mã chặn `platform_hold` (11/11/2026); backend còn mã này trong mô tả `PushResult` (`src/modules/channel/channel/api/schemas.ts`), gỡ ở [commerio-backend#219](https://github.com/DA-EC-System/commerio-backend/issues/219).

#### US-GH-07. Theo dõi kết quả duyệt và khoá từ sàn

Là **Hệ thống**, tôi muốn đọc trạng thái listing trên sàn và cập nhật về Commerio, để Admin thấy listing nào đã bán được, bị từ chối hay bị khoá mà không phải mở Seller Center.

- **Màn hình:** `/channel/shops/:id` (cột Trạng thái, lý do từ chối, nhãn "Sàn đang khoá listing")
- **Quyền:** bước của hệ thống; người dùng gọi thì 409; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, 18.5 (Đồng bộ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Listing Chờ sàn duyệt | Sàn duyệt | Mọi SKU cùng sản phẩm sàn sang Đang hoạt động | [C2-08](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Listing Chờ sàn duyệt | Sàn từ chối | Sang Bị từ chối, hiện lý do; Admin sửa rồi đẩy lại được | [C2-09](kiem-thu/ca-theo-so-do.md#c2), [C2-03](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Listing Đang hoạt động hoặc Tạm ẩn | Sàn tạm ẩn | Sang Bị sàn khoá, hiện lý do | [C2-12](kiem-thu/ca-theo-so-do.md#c2), [C2-13](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Listing Bị sàn khoá | Sàn gỡ khoá | Về Đang hoạt động, không cần đẩy lại | [C2-14](kiem-thu/ca-theo-so-do.md#c2) |
| 5 | Listing kẹt Đang đăng quá 30 phút | Lượt đồng bộ chạy | Sang Đăng lỗi | [C2-07](kiem-thu/ca-theo-so-do.md#c2) |
| 6 | Người dùng gọi thẳng các bước này | | 409 `invalid_transition` | [C2-05x](kiem-thu/ca-theo-so-do.md#c2)…[C2-09x](kiem-thu/ca-theo-so-do.md#c2), [C2-12x](kiem-thu/ca-theo-so-do.md#c2)…[C2-14x](kiem-thu/ca-theo-so-do.md#c2) |

#### US-GH-08. Đồng bộ tồn và giá lên sàn

Là **Admin**, tôi muốn tồn và giá trên sàn luôn theo số ở Commerio, và biết SKU nào đẩy lỗi, để không bán quá số hàng có và không bán sai giá.

- **Màn hình:** `/channel/shops/:id` (nhãn "Đồng bộ tồn lỗi", "Đồng bộ giá lỗi", "Lệch tồn: sàn N", dòng đồng bộ "Chờ đồng bộ giá mới, sàn đang X", "Bị tắt trên Seller Center · chờ CEO", "Giá bị sửa trên Seller Center: X · chờ CEO"; chữ theo FE, `21-hop-dong-api-fe-be.md` mục 18.6.6); `/channel/shops` (nút Đồng bộ)
- **Quyền:** `channel.shop.sync` cho nút đồng bộ tay; đẩy định kỳ là bước của hệ thống; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.5; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5 (Đồng bộ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có thể bán của SKU đổi (nhận hàng, giữ hàng cho đơn) | Lượt đồng bộ chạy | Đẩy số có thể bán mới nhất cho mọi listing còn trên sàn; đồng bộ tồn về Đã đồng bộ | (chưa có ca) |
| 2 | Lazada, đẩy theo lô có một SKU bị sàn từ chối | Đồng bộ | Chỉ SKU đó báo lỗi, kèm câu của sàn; SKU khác vẫn Đã đồng bộ | (chưa có ca) |
| 3 | Đối chiếu 15 phút: tồn trên sàn cao hơn số có thể bán | Đối chiếu | Đẩy giảm ngay | (chưa có ca) |
| 4 | Đối chiếu: tồn trên sàn thấp hơn số có thể bán | Đối chiếu hai lần liền vẫn lệch | Lần thứ hai liền nhau vẫn thấp hơn thì đẩy tăng và bật cờ "Lệch tồn" ngay ở lần đó | (chưa có ca) |
| 5 | Gian hàng Cần kết nối lại | Có thể bán đổi | Việc đẩy vào hàng chờ, chạy khi kết nối lại | (chưa có ca) |
| 6 | Listing Đang hoạt động; người bán tắt SKU trên Seller Center | Lượt đồng bộ | Listing sang Tạm ẩn, nhãn "Bị tắt trên Seller Center · chờ CEO"; thôi đẩy tồn | (chưa có ca) |
| 7 | Listing Đang hoạt động; người bán sửa giá gốc trên sàn khác giá app | Lượt đồng bộ | Listing sang Tạm ẩn, nhãn "Giá bị sửa trên Seller Center: X · chờ CEO"; app tắt SKU hoặc đưa tồn sàn về 0 | (chưa có ca) |
| 8 | Listing có nhãn sàn đổi ngoài app | CEO chọn đẩy lại giá app, nhận giá sàn hoặc gỡ | Về Đang hoạt động với giá đã chọn, hoặc Đã gỡ khỏi sàn; Admin không thấy nút, API 403 `forbidden` | (chưa có ca) |

**Ghi chú:** đồng bộ định kỳ chờ việc nền [commerio-backend#102](https://github.com/DA-EC-System/commerio-backend/issues/102); trước đó chạy bằng nút đồng bộ tay.

#### US-GH-09. Đặt giá theo từng gian hàng

Là **Admin**, tôi muốn nhập giá muốn thực nhận rồi để hệ thống tính giá niêm yết theo phí của từng gian hàng, để mỗi sàn bán ra đều đạt biên lãi tối thiểu.

- **Màn hình:** `/channel/shops/:id` (cột Giá gian hàng, Giá trên sàn)
- **Quyền:** `channel.listing.manage`; duyệt giá mới trước khi đẩy; cấu hình phí và lãi tối thiểu do CEO duyệt (epic TI, D4.4); xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.2, 6.5 (Giá)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng có cấu hình phí đã duyệt | Admin nhập giá muốn bán | Hiện giá niêm yết sau bù phí và làm tròn, thực nhận, có trên giá thấp nhất không | (chưa có ca) |
| 2 | Thực nhận dưới `giá vốn × (1 + lãi tối thiểu)` | Lưu, kể cả giá ghi đè tay | Dòng bị chặn, không đẩy được | (chưa có ca) |
| 3 | Cấu hình phí hoặc giá muốn bán đổi | Hệ thống tính lại | Ra giá mới chờ xác nhận; Admin xác nhận mới đẩy | (chưa có ca) |
| 4 | Giá vốn tăng làm listing đang bán rơi dưới giá thấp nhất | Hệ thống kiểm lại | Cảnh báo, đề xuất giá mới, không tự đổi | (chưa có ca) |
| 5 | Sàn từ chối giá (đang khuyến mãi) | Đẩy giá | Giữ giá cũ, báo Admin | (chưa có ca) |
| 6 | Công ty là hộ kinh doanh | Xem giá niêm yết | Tổng phí % cộng 1,5% thuế sàn khấu trừ | (chưa có ca) |
| 7 | Tổng phí % > 50% | Xem giá niêm yết | Cảnh báo có thể nhập nhầm | (chưa có ca) |

**Ghi chú:** BE hiện đẩy giá chuẩn (`priceSource: 'standard'`, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5). Bộ lọc giá theo gian hàng chưa có code. Bảng giá `/pricing` của FE không dùng trong MVP ([19-mo-hinh-du-lieu.md](19-mo-hinh-du-lieu.md) D9; đơn tạo tay ngoài MVP). Admin không có `inventory.cost.view`, nên màn chỉ hiện "dưới giá thấp nhất" hay "trên giá thấp nhất", không hiện giá vốn và giá thấp nhất.

#### US-GH-10. Ẩn, hiện listing theo trạng thái sản phẩm

Là **Admin**, tôi muốn khi tạm ngừng bán một SKU thì listing của nó tự ẩn trên mọi sàn, bỏ tạm ngừng thì hiện lại, để không phải vào từng sàn tắt tay.

- **Màn hình:** `/catalog/products/:id` (đổi trạng thái kinh doanh); `/channel/shops/:id` (nhãn trạng thái "Tạm ẩn" kèm "Vì SKU ngừng bán" khi sàn tắt được SKU, hoặc "Tạm ẩn (đặt tồn 0)" khi sàn không ẩn riêng phân loại; chữ theo FE)
- **Quyền:** `catalog.product.manage` để đổi trạng thái SKU; ẩn, hiện listing là bước của hệ thống; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4 (Theo sản phẩm cha); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Listing Đang hoạt động, gian hàng có `hideBy = deactivate` | Admin tạm ngừng SKU | Listing sang Tạm ẩn, sản phẩm tắt trên sàn | [C2-15](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Gian hàng có `hideBy = zero_stock` | Admin tạm ngừng SKU | Listing sang Tạm ẩn, cập nhật tồn lên sàn 0 lên sàn | [C2-15](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Listing Tạm ẩn (không có nhãn sàn đổi ngoài app) | Admin bỏ tạm ngừng | Về Đang hoạt động, đẩy lại số có thể bán; listing có nhãn sàn đổi ngoài app thì vẫn Tạm ẩn, chờ CEO quyết | [C2-16](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Người dùng gọi thẳng `hide`, `unhide` | | 409 `invalid_transition` | [C2-15x](kiem-thu/ca-theo-so-do.md#c2), [C2-16x](kiem-thu/ca-theo-so-do.md#c2) |

#### US-GH-11. Gỡ listing khỏi sàn

Là **Admin**, tôi muốn gỡ một listing khỏi gian hàng, để thôi bán SKU đó trên sàn này mà vẫn bán ở sàn khác.

- **Màn hình:** `/channel/shops/:id` (Gỡ khỏi sàn)
- **Quyền:** `channel.listing.manage`; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Listing ở mọi trạng thái còn trên sàn trừ Đang đăng | Admin xác nhận gỡ | Tắt sản phẩm trên sàn, listing sang Đã gỡ khỏi sàn (trạng thái kết thúc); vẫn giữ ghép SKU | [C2-19](kiem-thu/ca-theo-so-do.md#c2)…[C2-24](kiem-thu/ca-theo-so-do.md#c2) |
| 2 | Listing Đang đăng | Gỡ | 409 `invalid_transition` | [C2-X05](kiem-thu/ca-theo-so-do.md#c2) |
| 3 | Listing Đã gỡ khỏi sàn | Admin đưa SKU lên lại sàn này | Tạo listing mới ở Chưa đăng, liên kết listing cũ, rồi đẩy listing mới; listing cũ giữ Đã gỡ khỏi sàn | [C2-01](kiem-thu/ca-theo-so-do.md#c2), [C2-X09](kiem-thu/ca-theo-so-do.md#c2) |
| 4 | Đăng nhập Sale hoặc Kho | Gỡ | 403 `forbidden` | [C2-19q](kiem-thu/ca-theo-so-do.md#c2)…[C2-24q](kiem-thu/ca-theo-so-do.md#c2) |

#### US-GH-12. Được báo trước khi uỷ quyền gian hàng sắp hết hạn

Là **Admin**, tôi muốn được báo trước khi uỷ quyền sắp hết hạn và biết ngay khi gian hàng mất quyền, để kết nối lại kịp trước khi đơn và tồn ngừng đồng bộ.

- **Màn hình:** `/channel/shops` (nhãn "Sắp hết hạn", trạng thái Cần kết nối lại); nhắc việc `shop.reauth`
- **Quyền:** xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Kết nối lại); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.4
- Tách từ US-GH-12 cũ ngày 04/11/2026 (INVEST, mỗi story một năng lực); phần kết nối lại sang US-GH-14.

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Đã kết nối, hạn uỷ quyền hoặc refresh token còn dưới 3 ngày | Admin mở danh sách | Nhãn "Sắp hết hạn", có nhắc việc kết nối lại | (chưa có ca) |
| 2 | Giả lập: refresh token thất bại hoặc seller gỡ app trên sàn | Lần làm mới token hoặc lần gọi sàn kế tiếp bị từ chối | Gian hàng sang Cần kết nối lại; việc đẩy vào hàng chờ | [C1-03](kiem-thu/ca-theo-so-do.md#c1) |

#### US-GH-13. Ngắt gian hàng

Là **Admin**, tôi muốn ngắt một gian hàng và chọn có đưa tồn trên sàn về 0 hay không, để thôi bán trên shop đó mà khách không đặt được hàng trong lúc gỡ.

- **Màn hình:** `/channel/shops` (Ngắt kết nối, hộp thoại "Ngắt kết nối gian hàng?")
- **Quyền:** `channel.shop.disconnect`; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Ngắt gian hàng); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, 18.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Đã kết nối | Admin ngắt, chọn đưa tồn về 0 | Cập nhật tồn lên sàn 0 trước; listing còn trên sàn sang Đã gỡ khỏi sàn; gian hàng sang Đã ngắt kết nối; xoá token, bỏ hàng chờ | [C1-07](kiem-thu/ca-theo-so-do.md#c1) |
| 2 | Gian hàng không gọi được sàn | Ngắt kèm đưa tồn về 0 | 422 `zero_stock_unavailable`, chưa ngắt | (chưa có ca) |
| 3 | Gian hàng Chờ thiết lập hoặc Cần kết nối lại | Admin ngắt, không đưa tồn về 0 | Sang Đã ngắt kết nối | [C1-06](kiem-thu/ca-theo-so-do.md#c1), [C1-08](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Gian hàng còn đơn chưa hoàn tất hoặc chưa huỷ | Admin ngắt | 409 `shop_has_open_orders`, báo số đơn và link tới danh sách đơn đó; gian hàng không đổi ([commerio-backend#178](https://github.com/DA-EC-System/commerio-backend/issues/178)) | (chưa có ca) |
| 5 | Gian hàng Đã ngắt kết nối | Ngắt lần nữa | 409 `invalid_transition` | [C1-X04](kiem-thu/ca-theo-so-do.md#c1) |
| 6 | Đăng nhập Sale hoặc Kho | Ngắt | 403 `forbidden` | [C1-06q](kiem-thu/ca-theo-so-do.md#c1)…[C1-08q](kiem-thu/ca-theo-so-do.md#c1) |

#### US-GH-14. Kết nối lại gian hàng khi mất uỷ quyền

Là **Admin**, tôi muốn kết nối lại được gian hàng đã mất quyền hoặc đã ngắt, để đơn và tồn đồng bộ tiếp từ chỗ dừng mà không phải tạo gian hàng mới.

- **Màn hình:** `/channel/shops` (nút Kết nối lại)
- **Quyền:** `channel.shop.connect`; xem màn gian hàng cần `channel.shop.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Kết nối lại); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.1
- Tách từ US-GH-12 cũ ngày 04/11/2026; dòng 1–4 dưới đây là dòng 3–6 của US-GH-12 cũ.

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng Cần kết nối lại hoặc Đã ngắt kết nối | Admin kết nối lại, uỷ quyền đúng shop | Dùng lại bản ghi cũ, sang Đã kết nối; chạy hàng chờ, lấy đơn từ lần lấy đơn thành công cuối; listing đã gỡ lúc ngắt mà sản phẩm trên sàn còn thì tạo listing mới ở Đang hoạt động, liên kết listing cũ | [C1-04](kiem-thu/ca-theo-so-do.md#c1), [C1-05](kiem-thu/ca-theo-so-do.md#c1) |
| 2 | Gian hàng Đã ngắt kết nối hoặc Cần kết nối lại khi chưa thiết lập xong | Admin kết nối lại | Về Chờ thiết lập để chạy thiết lập | [C1-09](kiem-thu/ca-theo-so-do.md#c1), [C1-10](kiem-thu/ca-theo-so-do.md#c1) |
| 3 | Đăng nhập Sale hoặc Kho | Kết nối lại | 403 `forbidden` | [C1-04q](kiem-thu/ca-theo-so-do.md#c1), [C1-05q](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Người dùng gọi thẳng `lose_auth` | | 409 `invalid_transition` | [C1-03x](kiem-thu/ca-theo-so-do.md#c1) |

### 6.4 DH. Đơn và kiện

> Thành, [#28](https://github.com/DA-EC-System/Documents/issues/28). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19, sơ đồ D1 (đơn), D2 (kiện).
>
> Đơn và kiện là hai thứ khác nhau. **Đơn** là cái khách mua, chỉ có 4 trạng thái: Chưa thanh toán, Đang xử lý, Hoàn thành, Đã huỷ. **Kiện** là cái kho gửi đi, mang một mã vận đơn: giữ hàng, đóng gói, bàn giao, giao, hoàn đều tính theo kiện. Tiến độ giao của đơn suy ra từ kiện. App lập một kiện cho cả đơn; đơn nhiều kiện có khi sàn đã chia hoặc kho tách kiện (US-DH-19).
>
> Với đơn sàn, **sàn là nguồn sự thật cho giao vận**: trạng thái giao do sàn báo về, người dùng không tự bấm "Đã giao". Đơn tạo tay ngoài sàn không thuộc MVP (US-DH-17).

#### US-DH-01. Nhận đơn từ sàn

Là **Hệ thống**, tôi muốn nhận mọi đơn mới và mọi thay đổi của đơn từ sàn, không sót, không trùng, để kho và Sale làm việc trên đúng danh sách đơn thật.

- **Màn hình:** `/sales/orders` (đơn hiện ra), `/fulfillment/packages` (kiện hiện ra)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.1 (Lấy đơn, Lập kiện); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (sàn giả lập `order.created`); [commerio-backend#168](https://github.com/DA-EC-System/commerio-backend/issues/168) (lật trang theo con trỏ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, gian hàng Đã kết nối | Khách đặt đơn | Đơn về ở lượt kéo kế tiếp (5 phút một lượt), ở Chưa thanh toán; lập một kiện (hoặc theo danh sách kiện của sàn); kiện thử giữ hàng ngay | (chưa có ca) |
| 2 | Đơn cập nhật đúng lúc chuyển lượt kéo, hoặc lượt trước lỗi giữa chừng | Lượt kéo sau chạy | Đơn vẫn về, kéo theo mốc cập nhật cuối có chồng lấn vài phút, lật trang theo con trỏ của sàn | (chưa có ca) |
| 3 | Đơn đã có trong app | Lượt kéo sau gặp lại đơn đó | Chỉ cập nhật đơn cũ, không tạo đơn thứ hai | (chưa có ca) |
| 4 | Bản cập nhật cũ tới sau bản mới | Áp cập nhật | Bỏ qua bản cũ | (chưa có ca) |
| 5 | Giả lập: đơn có dòng mà SKU sàn chưa ghép | Đơn về | Dòng mang cờ Chưa liên kết SKU, kiện chưa giữ hàng, nhắc ngay (US-DH-05) | (chưa có ca) |
| 6 | Đơn về lần đầu đã ở trạng thái muộn (đã huỷ, đã giao) | Đơn về | Xử lý tồn theo thời điểm bắt đầu lấy đơn của gian hàng: kiện bàn giao trước mốc chỉ lưu, sau mốc thì trừ tồn | (chưa có ca) |
| 7 | Sàn gửi trạng thái không ánh xạ được | Áp cập nhật | Giữ trạng thái cũ, bật cờ Cần xử lý kèm dữ liệu gốc | (chưa có ca) |

**Ghi chú:** mũi tên "(mới) → Chưa thanh toán" chưa có trên sơ đồ D1 nên chưa có ca.

#### US-DH-02. Đơn chuyển sang Đang xử lý khi khách đã trả

Là **Hệ thống**, tôi muốn chuyển đơn sang Đang xử lý khi sàn báo khách đã trả tiền (hoặc COD đã được sàn xác nhận) và hết thời gian khách được huỷ, để kho chỉ đóng gói đơn chắc chắn đi.

- **Màn hình:** `/sales/orders/:id` (trạng thái đơn); `/fulfillment/packages` (tab Cần đóng gói)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn Chưa thanh toán, kiện Chờ đóng gói | Sàn báo đã trả | Đơn sang Đang xử lý; kiện vào tab Cần đóng gói | [D1-02](kiem-thu/ca-theo-so-do.md#d1) |
| 2 | Đơn Chưa thanh toán | Kho bấm đóng gói | 409 `order_not_processing` | [D2-03g](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Người dùng gọi thẳng `pay` | | 409 `invalid_transition` | [D1-02x](kiem-thu/ca-theo-so-do.md#d1) |

#### US-DH-03. Theo dõi đơn

Là **Sale**, tôi muốn xem mọi đơn của các gian hàng ở một chỗ, biết đơn đang ở giai đoạn nào và đơn nào cần tôi làm gì, để không phải mở từng Seller Center.

- **Màn hình:** `/sales/orders` (lọc theo trạng thái, giai đoạn, cờ, gian hàng), `/sales/orders/:id`
- **Quyền:** `sales.order.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2 (Trạng thái hiển thị, Cờ trên đơn); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.1 (`stage`, `flags`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn Đang xử lý, hai kiện: một Đang vận chuyển, một Đã đóng gói | Sale mở danh sách | Giai đoạn hiện theo kiện đi chậm nhất (Đã đóng gói), kèm "0/2 kiện đã giao" | (chưa có ca) |
| 2 | Đơn có kiện Giao thất bại | Mở danh sách | Giai đoạn hiện Giao thất bại, ưu tiên hơn kiện khác | (chưa có ca) |
| 3 | Đơn mang cờ (Chưa liên kết SKU, Yêu cầu huỷ, Sắp trễ hạn, Đã trễ hạn bàn giao, Cần xử lý…) | Sale lọc theo cờ | Chỉ hiện đơn có cờ đó; đơn đã qua hạn chuẩn bị hàng hiện Đã trễ hạn bàn giao, không hiện Sắp trễ hạn | (chưa có ca) |
| 4 | Đơn sàn | Mở chi tiết | Hiện trạng thái gốc của sàn để đối chiếu, các kiện, lịch sử chuyển trạng thái | (chưa có ca) |
| 5 | Đăng nhập Kho | Mở `/sales/orders` | Không thấy menu; API 403 `forbidden` | (chưa có ca) |

#### US-DH-04. Xử lý đơn thiếu hàng

Là **Sale**, tôi muốn biết ngay kiện nào chưa giữ đủ hàng và quyết định chờ hàng về hay huỷ, để không trễ hạn chuẩn bị hàng của sàn.

- **Màn hình:** `/fulfillment/packages?tab=backordered`, `/sales/orders/:id`
- **Quyền:** `sales.order.view`; huỷ theo US-DH-13
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.4 (Giữ hàng), mục 8.3, mục 8.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có thể bán không đủ cho kiện mới | Kiện được lập | Kiện ở Thiếu hàng, nhắc Sale ngay và khi sắp quá hạn chuẩn bị | (chưa có ca) |
| 2 | Kiện Thiếu hàng | Nhập thêm hàng làm số có thể bán tăng | Hệ thống chia cho kiện thiếu (hạn sớm trước), giữ đủ thì kiện sang Chờ đóng gói | [D2-01](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Kiện Chờ đóng gói chưa đóng gói, tồn thực giảm (kiểm kê, xuất huỷ) | Hệ thống lấy lại phần giữ | Kiện về Thiếu hàng, báo Sale | [D2-02](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Sale quyết định không chờ | Huỷ đơn phía shop | Đi theo US-DH-13 | [D1-08](kiem-thu/ca-theo-so-do.md#d1), [D1-09](kiem-thu/ca-theo-so-do.md#d1) |
| 5 | Người dùng gọi thẳng `hold`, `reclaim` | | 409 `invalid_transition` | [D2-01x](kiem-thu/ca-theo-so-do.md#d2), [D2-02x](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-05. Ghép SKU cho dòng đơn chưa ghép

Là **Admin** hoặc **Sale**, tôi muốn ghép SKU ngay từ dòng đơn bị cờ Chưa liên kết SKU, để kiện giữ được hàng và đi tiếp.

- **Màn hình:** `/sales/orders/:id` (dòng có cờ, nút ghép); `/channel/shops/:id`
- **Quyền:** `channel.listing.match` (CEO, Admin, Sale, như US-GH-04)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.1 (Ghép SKU)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Dòng đơn có cờ Chưa liên kết SKU | Admin ghép với một biến thể | Cờ tắt trên mọi đơn có SKU sàn đó; kiện thử giữ hàng | D2-G01, D2-G02, D2-G03, D2-G04, D2-G05, D2-G08, D2-G09 |
| 2 | Dòng là quà tặng của sàn | Admin ghép sang "không quản tồn" | Chờ CEO duyệt; duyệt xong dòng không trừ tồn, hiện trên báo cáo | D2-G06, D2-G07 (báo cáo riêng cho xuất hàng "không quản tồn" chưa có) |
| 3 | Đơn còn mở đã dùng ghép cũ | CEO đổi ghép | Kiện chưa đóng gói nhả SKU cũ, giữ SKU mới; kiện đã đóng gói phải dỡ kiện về kệ trước (Cần mở "Đổi ghép SKU", US-DH-15), mở ra mới áp; kiện đã bàn giao không đổi | D2-G10, D2-G11, D2-G14, D2-G15, D2-G16, D2-G18 |

#### US-DH-06. Đóng gói kiện

Là **Nhân viên kho**, tôi muốn có danh sách nhặt gộp theo sản phẩm rồi quét từng món vào kiện, để không đóng nhầm hoặc thiếu món.

- **Màn hình:** `/fulfillment/packages` (tab Cần đóng gói, danh sách nhặt), `/fulfillment/packages/:id/pack` (quét)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Đóng gói và bàn giao); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2, 19.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Nhiều kiện Cần đóng gói | Kho in danh sách nhặt | Gộp theo biến thể, kèm số kiện cần | (chưa có ca) |
| 2 | Kiện Chờ đóng gói, đơn Đang xử lý | Kho quét đủ từng món, chọn đơn vị vận chuyển (đơn sàn) | Kiện sang Đã đóng gói | [D2-03](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Số quét lệch một dòng | Bấm xong | 422 `scan_mismatch`, báo đúng dòng | (chưa có ca) |
| 4 | Đơn sàn cần chọn đơn vị vận chuyển mà bỏ trống | Bấm xong | 422 `errors.carrierCode` | (chưa có ca) |
| 5 | Lazada: món đã huỷ hoặc đang xin huỷ trên sàn | Đóng gói | 409 `item_not_packable` | (chưa có ca) |
| 6 | Đăng nhập Admin hoặc Sale | Đóng gói | 403 `forbidden` | [D2-03q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-07. Báo sàn sẵn sàng giao và in vận đơn

Là **Nhân viên kho**, tôi muốn báo sàn kiện đã sẵn sàng và in vận đơn dán lên kiện, để đơn vị vận chuyển của sàn tới lấy.

- **Màn hình:** `/fulfillment/packages/:id` (In vận đơn); `/fulfillment/packages` (in nhiều kiện)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`ready`), mục 19.3 (`documents`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, kiện Đã đóng gói | Kho bấm sẵn sàng giao | Gọi sàn theo đúng thứ tự, nhận mã vận đơn; kiện sang Chờ lấy hàng | [D2-04](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Chọn 1–50 kiện sàn đã cấp vận đơn (có mã kiện sàn và mã vận đơn: Lazada từ lúc đóng gói, TikTok sau khi báo sẵn sàng giao) | In vận đơn | Nhận một tệp PDF in được | (chưa có ca) |
| 3 | Kiện chưa có mã kiện sàn hoặc chưa có mã vận đơn | In | 409 `document_not_ready`, liệt kê mã kiện, không gọi sàn | (chưa có ca) |
| 4 | Sàn lỗi khi lấy vận đơn | Sẵn sàng giao | Kiện ở lại Đã đóng gói, cờ Lỗi lấy mã vận đơn, thử lại được | (chưa có ca) |
| 5 | Kiện tự giao | Sẵn sàng giao | 409 `self_delivery` | [D2-04g](kiem-thu/ca-theo-so-do.md#d2) |
| 6 | Đơn có cờ khách xin huỷ (hoặc sàn báo khách đang xin huỷ) | Sẵn sàng giao | 409 `cancel_requested`, kiện ở lại Đã đóng gói, không bật cờ Lỗi lấy mã vận đơn; chờ Sale trả lời | (chưa có ca) |
| 7 | TikTok, kiện Đã đóng gói | Kho bấm sẵn sàng giao | Kiện sang Chờ lấy hàng kèm mã vận đơn sàn vừa cấp (sàn chưa cấp thì lượt kéo đơn điền) | (chưa có ca) |
| 8 | Lazada, kiện người bán tự giao (SOF) | In vận đơn | 409 `document_not_supported` (sàn không cấp vận đơn cho đơn SOF) | (chưa có ca) |

#### US-DH-08. Bàn giao kiện cho đơn vị vận chuyển

Là **Nhân viên kho**, tôi muốn quét các kiện lúc giao cho shipper, để tồn trừ đúng lúc hàng rời kho.

- **Màn hình:** `/fulfillment/packages` (Bàn giao kiện, chọn hoặc quét nhiều kiện)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Bàn giao kiện); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`hand-over`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | 1–50 kiện Chờ lấy hàng | Kho bàn giao | Mỗi kiện sang Đang vận chuyển; tồn thực và đang giữ giảm đúng các món trong kiện, đúng một lần; lưu giá vốn lúc bàn giao | [D2-05](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Một kiện trong lô lỗi | Bàn giao | Kiện lỗi báo riêng, các kiện khác vẫn bàn giao | (chưa có ca) |
| 3 | Sàn báo đã lấy trước khi kho quét | Kho quét sau | Không trừ tồn lần hai | (chưa có ca) |
| 4 | Kho quét mà 24 giờ sau sàn vẫn chưa xác nhận lấy | | Kiện bật cờ "Sàn chưa xác nhận lấy hàng" | (chưa có ca) |
| 5 | Đăng nhập Admin hoặc Sale | Bàn giao | 403 `forbidden` | [D2-05q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-09. Huỷ bàn giao nhầm khi quét nhầm

Là **CEO**, khi kho báo quét bàn giao nhầm, tôi muốn kiểm và huỷ lần bàn giao đó khi hàng thật vẫn ở kho, để tồn quay về đúng.

- **Màn hình:** `/fulfillment/packages/:id`
- **Quyền:** `fulfillment.handover.revert` (chỉ CEO), bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang vận chuyển do kho quét, sàn chưa xác nhận lấy, hàng còn ở kho | CEO huỷ bàn giao kèm lý do | Kiện về Chờ lấy hàng, tồn thực và đang giữ cộng lại | [D2-06](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Không ghi lý do | Huỷ bàn giao | 422 `reason_required` | [D2-06r](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Đăng nhập Admin, Sale hoặc Kho | Huỷ bàn giao | 403 `forbidden` | [D2-06q](kiem-thu/ca-theo-so-do.md#d2) |

#### US-DH-10. Cập nhật trạng thái giao từ sàn

Là **Hệ thống**, tôi muốn áp trạng thái vận chuyển của từng kiện mà sàn báo về, để đơn trong app luôn khớp Seller Center.

- **Màn hình:** `/sales/orders/:id`, `/fulfillment/packages/:id` (lịch sử trạng thái)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.4 (Quy tắc với cập nhật từ sàn); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (sàn giả lập `package.shipping_update`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang vận chuyển | Sàn báo đã giao, giao thất bại, hoặc đang hoàn | Kiện sang trạng thái tương ứng | (chưa có ca) |
| 2 | Shop thao tác trên app của sàn, kiện nhảy từ Chờ đóng gói tới Đang vận chuyển | Sàn báo | Áp nhảy cóc, bù trừ tồn đúng một lần | (chưa có ca) |
| 3 | Kiện Thiếu hàng mà sàn báo đã giao cho ĐVVC | Sàn báo | Bàn giao bắt buộc: trừ tồn theo sàn, bật cờ Cần xử lý, bắt lập phiếu kiểm kê | [D2-32](kiem-thu/ca-theo-so-do.md#d2), [D2-32x](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Sàn báo một chuyển không có trong bảng | Sàn báo | Giữ trạng thái cũ, bật cờ Cần xử lý | (chưa có ca) |
| 5 | Đơn sàn | Người dùng bấm "Đã giao" | 409 `not_allowed_for_source` | [D2-16g](kiem-thu/ca-theo-so-do.md#d2) |

**Ghi chú:** các mũi tên do sàn báo (Đang vận chuyển → Đã giao…) trên sơ đồ D2 hiện chỉ có ca cho người bấm tay với đơn tạo tay; cần thêm ca cho đường sàn.

#### US-DH-11. Nhận kiện hoàn về kho

Là **Nhân viên kho**, tôi muốn quét kiện bị hoàn trước khi khách nhận, để hàng về kho được kiểm và cộng lại tồn.

- **Màn hình:** `/fulfillment/packages?tab=returning`, `/fulfillment/packages/:id` (ô Mã kiện hoặc mã vận đơn)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Giao và kết thúc), mục 8.4 quy tắc 6

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang hoàn hàng | Kho quét mã kiện hoặc mã vận đơn | Kiện sang Đã hoàn về kho, hàng vào chờ xử lý, sinh phiếu kiểm hàng hoàn (epic TK) | [D2-26](kiem-thu/ca-theo-so-do.md#d2) |
| 2 | Quét mã của kiện khác | | 422 `package_mismatch` | (chưa có ca) |
| 3 | Đăng nhập Admin hoặc Sale | Quét nhận | 403 `forbidden` | [D2-26q](kiem-thu/ca-theo-so-do.md#d2) |

**Ghi chú:** hàng khách trả **sau khi đã nhận** đi theo yêu cầu trả (epic TH), không qua story này.

#### US-DH-12. Báo và xác nhận kiện thất lạc

Là **Nhân viên kho**, tôi muốn báo một kiện thất lạc kèm mã khiếu nại và để người khác xác nhận, để không ai một mình xoá được hàng.

- **Màn hình:** `/fulfillment/packages/:id` (Báo thất lạc, Xác nhận thất lạc)
- **Quyền:** `fulfillment.order.process`; người xác nhận khác người báo; kiện tự giao thì còn phải khác người đi giao
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3, 11; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`report-lost`, `confirm-lost`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đang vận chuyển quá 14 ngày | Kho A báo thất lạc, nhập mã khiếu nại | Kiện giữ trạng thái, bật cờ đã báo | (chưa có ca) |
| 2 | Kiện đã báo | Kho B hoặc CEO xác nhận | Kiện sang Thất lạc; tồn không đổi (đã trừ lúc bàn giao) | [D2-27](kiem-thu/ca-theo-so-do.md#d2)…[D2-30](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Kiện đã báo | Kho A tự xác nhận | 409 `second_person_required` | [D2-27p](kiem-thu/ca-theo-so-do.md#d2)…[D2-30p](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Kiện Thất lạc | Kho tìm thấy, quét nhận | Kiện sang Đã hoàn về kho, sinh phiếu kiểm hàng hoàn | [D2-31](kiem-thu/ca-theo-so-do.md#d2) |
| 5 | Đăng nhập Admin hoặc Sale | Báo hoặc xác nhận | 403 `forbidden` | [D2-27q](kiem-thu/ca-theo-so-do.md#d2)…[D2-30q](kiem-thu/ca-theo-so-do.md#d2) |
| 6 | Kiện đã báo, CEO là người báo (hoặc công ty một người) | CEO tự xác nhận | Kiện sang Thất lạc, lịch sử ghi tự duyệt | (chưa có ca) |
| 7 | Kiện Đang vận chuyển | Sàn báo thất lạc | Kiện sang Thất lạc không cần người duyệt; phát `fulfillment.package_lost` | (chưa có ca: máy FE chưa có `platform_lost`) |
| 8 | Kiện Thất lạc do người xác nhận | Sàn báo đang giao hoặc đã giao | Kiện theo sàn, kiện và đơn bật cờ Cần xử lý | [D2-39](kiem-thu/ca-theo-so-do.md#d2), [D2-41](kiem-thu/ca-theo-so-do.md#d2) |

**Ghi chú (commerio-backend#238, 15/11/2026):** `lose` không còn từ Chờ ĐVVC lấy: ba ca của nó (D2-25, D2-25p, D2-25q theo số cũ) đã bỏ khỏi `ca-theo-so-do.md` khi sinh lại từ máy FE ngày 09/12/2026; kiện đã đóng mà mất đi US-DH-15 dòng 4.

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
| 3 | Có kiện đã đóng gói | Xác nhận huỷ | Đơn mang cờ Đang huỷ, kho nhận việc dỡ kiện về kệ (US-DH-15); mở hết thì đơn sang Đã huỷ | (chưa có ca) |
| 4 | Sàn không cho huỷ ở trạng thái này | Mở Huỷ đơn | 409 `marketplace_rejected`, hiện nguyên câu của sàn | (chưa có ca) |
| 5 | Đã có kiện bàn giao | Huỷ | 409 `already_handed_over` | [D1-08g](kiem-thu/ca-theo-so-do.md#d1), [D1-09g](kiem-thu/ca-theo-so-do.md#d1) |
| 6 | Đăng nhập Kho | Huỷ | 403 `forbidden` | [D1-08q](kiem-thu/ca-theo-so-do.md#d1), [D1-09q](kiem-thu/ca-theo-so-do.md#d1) |

#### US-DH-14. Xử lý huỷ do sàn hoặc khách

Là **Sale**, tôi muốn trả lời yêu cầu huỷ của khách trong hạn của sàn, và đơn tự cập nhật khi sàn huỷ, để không đóng gói đơn đã huỷ.

- **Màn hình:** `/sales/orders?flag=cancel_requested`, `/sales/orders/:id` (Chấp nhận, Từ chối yêu cầu huỷ)
- **Quyền:** `sales.order.cancel` để trả lời; sàn huỷ là bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2 (Sàn huỷ đơn khi đã có kiện bàn giao), mục 8.3 (Yêu cầu huỷ từ khách); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.3 (`cancel-request`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Khách xin huỷ trên sàn | Đơn về | Cờ Yêu cầu huỷ, nhắc ngay kèm hạn của sàn; trạng thái giữ nguyên | (chưa có ca) |
| 2 | Đơn có cờ | Sale chấp nhận | Đi như huỷ (US-DH-13) | (chưa có ca) |
| 3 | Đơn có cờ | Sale từ chối | Gỡ cờ, đơn chạy tiếp | (chưa có ca) |
| 4 | Đơn không có cờ | Gọi trả lời | 409 `invalid_transition` | (chưa có ca) |
| 5 | Sàn huỷ, chưa kiện nào bàn giao | Sàn báo | Đơn sang Đã huỷ, kiện huỷ, trả hàng giữ (kiện đã đóng thì qua dỡ kiện về kệ) | [D1-06](kiem-thu/ca-theo-so-do.md#d1), [D1-07](kiem-thu/ca-theo-so-do.md#d1) |
| 6 | Sàn huỷ khi đã có kiện bàn giao | Sàn báo | Đơn không huỷ, bật cờ Sàn đã huỷ; kiện đã bàn giao chạy tiếp theo sàn, hàng cộng lại khi hoàn về kho | (chưa có ca) |

#### US-DH-15. Dỡ kiện về kệ đã đóng

Là **Nhân viên kho**, tôi muốn được giao việc mở một kiện đã đóng khi đơn bị huỷ, sàn chia lại kiện hay ghép SKU của món trong kiện đổi, và xác nhận khi đã đưa hàng về kệ, để tồn chỉ trả lại khi hàng thật đã về kệ.

- **Màn hình:** `/fulfillment/packages?tab=needs_open`, `/fulfillment/packages/:id` (Dỡ kiện về kệ)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.3 (Dỡ kiện về kệ); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`open`), mục 19.3 (repack phía sàn)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện Đã đóng gói hoặc Chờ lấy hàng cần huỷ | Hệ thống nhận lệnh huỷ | Kiện bật cờ Cần mở lại kiện, vẫn giữ hàng; kho nhận việc | (chưa có ca) |
| 2 | Kiện còn món, mã kiện sàn vẫn còn | Kho xác nhận đã mở | Kiện về Chờ đóng gói; phần bị bỏ trả về số có thể bán; Lazada đóng gói lại phía sàn | [D2-07](kiem-thu/ca-theo-so-do.md#d2), [D2-08](kiem-thu/ca-theo-so-do.md#d2) |
| 3 | Đơn huỷ hoặc kiện hết món | Kho xác nhận đã mở | Kiện sang Đã huỷ, trả hàng giữ | [D2-09](kiem-thu/ca-theo-so-do.md#d2), [D2-10](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Kho không tìm thấy kiện, sàn không báo đã lấy | Kho báo, người duyệt khác xác nhận | Ghi bàn giao rồi chuyển Thất lạc | [D2-33](kiem-thu/ca-theo-so-do.md#d2), [D2-33p](kiem-thu/ca-theo-so-do.md#d2), [D2-33r](kiem-thu/ca-theo-so-do.md#d2), [D2-33q](kiem-thu/ca-theo-so-do.md#d2) |
| 5 | Đăng nhập Admin hoặc Sale | Dỡ kiện về kệ | 403 `forbidden` | [D2-07q](kiem-thu/ca-theo-so-do.md#d2)…[D2-10q](kiem-thu/ca-theo-so-do.md#d2) |
| 6 | Kiện Đã đóng gói hoặc Chờ lấy hàng mà CEO đổi ghép SKU của một món trong kiện | Kho dỡ kiện về kệ | Trước khi dỡ: kiện ở tab Cần mở với lý do "Đổi ghép SKU", món phải đổi có dấu, không báo sẵn sàng hay quét bàn giao được; dỡ xong: món mang SKU mới, giữ hàng theo SKU mới (thiếu thì kiện về Thiếu hàng) | D2-G11, D2-G12, D2-G13, D2-G17 |

#### US-DH-16. Đơn tự hoàn tất

Là **Hệ thống**, tôi muốn tự chuyển đơn sang Hoàn thành khi mọi kiện đã dừng và hết hạn trả hàng, để báo cáo doanh thu chỉ tính đơn đã chốt.

- **Màn hình:** `/sales/orders/:id` (Hoàn thành, kết quả đơn, lý do chưa hoàn tất)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8.2 (dòng `processing → completed`, Kết quả đơn); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.1 (`completionBlocker`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Mọi kiện đã dừng, có kiện Đã giao, đã qua hạn trả tính từ kiện giao sau cùng, không còn yêu cầu trả mở | Việc hoàn tất chạy | Đơn sang Hoàn thành, ghi kết quả Giao đủ (mọi kiện không huỷ đều Đã giao) hoặc Giao một phần | [D1-03](kiem-thu/ca-theo-so-do.md#d1) |
| 1b | Mọi kiện không huỷ đều Đã hoàn hoặc Thất lạc, không còn yêu cầu trả mở | Việc hoàn tất chạy | Đơn sang Hoàn thành ngay, không chờ hạn trả; kết quả Không giao được | [D1-R](kiem-thu/ca-theo-so-do.md#d1) |
| 2 | Còn trong hạn trả hoặc còn yêu cầu trả mở | Việc chạy | Đơn chưa hoàn tất, chi tiết đơn hiện lý do đang chờ | [D1-W](kiem-thu/ca-theo-so-do.md#d1) |
| 3 | Đơn Hoàn thành, một kiện Thất lạc được sàn báo đã giao | Sàn báo | Đơn giữ Hoàn thành, bật cờ Cần xử lý | [D2-41](kiem-thu/ca-theo-so-do.md#d2) |
| 3b | Mọi kiện của đơn đều Đã huỷ | Việc hoàn tất chạy | Đơn không hoàn tất mà sang Đã huỷ | [D1-10](kiem-thu/ca-theo-so-do.md#d1), [D1-10x](kiem-thu/ca-theo-so-do.md#d1) |
| 4 | Người dùng gọi thẳng `complete` | | 409 `invalid_transition` | [D1-03x](kiem-thu/ca-theo-so-do.md#d1) |

#### US-DH-17. (bỏ, ngoài MVP) Đơn tạo tay, tự giao, thu COD

Chốt 30/10/2026: đơn bán ngoài sàn (tại chỗ, qua mạng xã hội) không thuộc MVP, theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 13. Code đã có màn tạo đơn tay `/sales/orders/new` và các nút giao tay; không viết story, không kiểm thử trong MVP.

#### US-DH-18. Đơn không treo khi gian hàng mất kết nối

Là **Admin**, tôi muốn đơn của gian hàng không bao giờ bị bỏ dở vì mất kết nối với sàn, để đơn nào cũng đi tới Hoàn thành hoặc Đã huỷ và tồn luôn khớp.

- **Màn hình:** `/channel/shops` (Ngắt kết nối, Kết nối lại); `/sales/orders?shopId=…`
- **Quyền:** `channel.shop.disconnect`, `channel.shop.connect`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.1 (Ngắt gian hàng, Kết nối lại)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Gian hàng còn 5 đơn Đang xử lý | Admin ngắt | 409 `shop_has_open_orders`, báo "Còn 5 đơn chưa xong", link tới 5 đơn đó (US-GH-13) | (chưa có ca) |
| 2 | Mọi đơn của gian hàng đã Hoàn thành hoặc Đã huỷ | Admin ngắt | Ngắt được | [C1-07](kiem-thu/ca-theo-so-do.md#c1) |
| 3 | Token hết hạn hoặc seller gỡ app khi còn đơn đang giao | Hệ thống phát hiện | Gian hàng sang Cần kết nối lại, đơn giữ nguyên, nhắc Admin kết nối lại (US-GH-12) | [C1-03](kiem-thu/ca-theo-so-do.md#c1) |
| 4 | Gian hàng Cần kết nối lại 3 ngày, trong lúc đó 2 kiện đã giao | Admin kết nối lại | Lấy lại đơn bị sót từ lần lấy đơn thành công cuối, 2 kiện cập nhật sang Đã giao, đơn chạy tiếp tới Hoàn thành | [C1-04](kiem-thu/ca-theo-so-do.md#c1) |
| 5 | Gian hàng Cần kết nối lại, còn đơn mở | Admin ngắt | 409 `shop_has_open_orders` như dòng 1: phải kết nối lại để các đơn chạy xong | (chưa có ca) |

**Ghi chú:** chốt 30/10/2026, thay cách cũ "Admin chuyển tay đơn của gian hàng đã ngắt". BE làm ở [commerio-backend#178](https://github.com/DA-EC-System/commerio-backend/issues/178). Cờ đơn `shop_disconnected` ở [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.1 không còn dùng.

#### US-DH-19. Tách kiện để gửi phần có hàng trước

Là **Nhân viên kho**, tôi muốn tách một kiện chưa đóng gói thành nhiều kiện, để gửi ngay phần đã có hàng và gửi phần thiếu khi hàng về.

- **Màn hình:** `/sales/orders/:id` hoặc `/fulfillment/packages/:id` (hộp thoại Tách kiện)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8 (đơn và kiện); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2 (`split`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn gồm áo trắng, quần jean (đã giữ) và áo đỏ (hết hàng); một kiện Thiếu hàng | Kho tách áo đỏ ra kiện riêng | Kiện 1 (áo trắng, quần) sang Chờ đóng gói, đóng gói được ngay; kiện 2 (áo đỏ) ở Thiếu hàng; mỗi kiện một mã kiện | D2-S01, D2-S02 |
| 2 | Đơn sàn | Tách kiện | Tách theo mức sàn cho phép (`capabilities.splitLevel`, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.4). Lazada (`unit`): không có API tách, app chỉ chia dòng trong app; mỗi kiện thành kiện riêng trên sàn khi đóng gói (`/order/fulfill/pack` với các dòng của kiện đó). TikTok VN (`sku`): gọi sàn tách trước (`POST /fulfillment/202309/orders/{order_id}/split`), chỉ tách theo SKU, chia đôi cùng một SKU thì 422 `split_not_supported`; sàn từ chối thì không tách trong app, hiện câu của sàn. Sàn `none`: 422 `split_not_supported` | D2-S03, D2-S04, D2-S05, D2-S12, D2-S13, D2-S14, D2-S15 |
| 3 | Kiện Đã đóng gói | Tách | 409 `package_sealed`, phải dỡ kiện về kệ trước | D2-S09 |
| 4 | Chia sao cho kiện cũ không còn món nào | Tách | 422, báo kiện phải còn ít nhất một món | D2-S11 |
| 5 | Sau khi tách | Mở chi tiết đơn | Tổng số lượng các kiện bằng số lượng của từng dòng đơn; đơn hiện "x/2 kiện đã giao" | D2-S06, D2-S17 |
| 6 | Đăng nhập Admin hoặc Sale | Tách | 403 `forbidden` | D2-S01q |

**Ghi chú:** chốt 30/10/2026: tách kiện thuộc MVP (trước đó ghi ngoài MVP). BE làm ở [commerio-backend#177](https://github.com/DA-EC-System/commerio-backend/issues/177), việc đầu tiên là tra tài liệu Lazada xem seller có tự tách được không. FE đã có hộp thoại `SplitPackageDialog` trên mock. Phần app làm ở commerio-backend#205 (PR 1: commerio-backend#329, 14/11/2026). Tách kiện không là mũi tên trên sơ đồ D2, nên ca API mang mã `D2-Snn` ghi ở [26-ke-hoach-kiem-thu.md](26-ke-hoach-kiem-thu.md) §3.2, không có trong `kiem-thu/ca-theo-so-do.md`. TikTok (`sku`) tạm chỉ tách khi đơn có một kiện chưa huỷ; dòng chưa ghép SKU ở lại kiện cũ (FE đang lọc các dòng đó khỏi hộp thoại).

### 6.5 NH. Nhập hàng

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3, 4, 11 và mục 12 phần Nhập và nhận; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 16; sơ đồ A1 (đề nghị nhập), A2 (phiếu nhận), B4 (phiếu trả NCC).
>
> Ba chứng từ nối nhau. **Đề nghị nhập** xin và đặt hàng của một NCC. **Phiếu nhận** là một đợt NCC giao. **Phiếu trả NCC** đưa hàng lỗi trả lại. Mỗi dòng đề nghị có `còn chờ = số đặt − đã nhận − đã đóng do giao thiếu`; **đang về** của SKU là tổng còn chờ của các đề nghị đã đặt NCC, tính lại từ nguồn. Giá nhập chốt khi CEO duyệt và là giá vốn của hàng nhận về.
>
> Chỗ sơ đồ hoặc file ca lệch [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) thì story theo file 25 và ghi chỗ lệch ở **Ghi chú**.

#### US-NH-01. Lập và gửi đề nghị nhập

Là **Nhân viên kho**, tôi muốn lập đề nghị nhập gồm nhiều dòng hàng của một NCC rồi gửi CEO duyệt, để công ty chỉ đặt hàng khi đã có người duyệt.

- **Màn hình:** `/purchasing/requests/new` (lập đề nghị), `/purchasing/requests/:id` (chi tiết)
- **Quyền:** `purchasing.request.manage` (CEO, Kho)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.1, 3.2; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 16.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Nháp có NCC và ít nhất một dòng; mỗi dòng có SKU có sẵn hoặc "sản phẩm mới" (tên, giá trị phân loại, sản phẩm cha), số lượng > 0, giá nhập > 0 | Kho bấm "Gửi duyệt" | Đề nghị sang Chờ duyệt, khoá sửa; CEO nhận nhắc việc | [A1-01](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Nháp không có dòng nào | Gửi duyệt | 409 `empty_document` | [A1-01g](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Nháp có dòng giá nhập 0 (nháp lưu được) | Gửi duyệt | 422, báo đúng dòng thiếu giá | (chưa có ca) |
| 4 | NCC đã ngừng giao dịch | Gửi duyệt | 422 `supplier_inactive` | (chưa có ca) |
| 5 | Đăng nhập Admin hoặc Sale | Mở nháp | Không thấy nút; API 403 `forbidden` | [A1-01q](kiem-thu/ca-theo-so-do.md#a1) |

**Ghi chú:** chốt 02/11/2026: không có vai trò Mua hàng; việc nhập hàng do Kho và CEO làm, vai trò Kho có sẵn mang `purchasing.request.manage` và `purchasing.return.manage`. Kho lập đề nghị thì người ghi sổ phiếu nhận phải là kho khác hoặc CEO (US-NH-07).

#### US-NH-02. Sửa, rút lại, gửi lại hoặc huỷ đề nghị chưa duyệt

Là **Nhân viên kho**, tôi muốn rút đề nghị đang chờ duyệt về sửa, sửa theo lý do CEO trả về rồi gửi lại, hoặc huỷ đề nghị không cần nữa, để CEO luôn duyệt trên bản đúng.

- **Màn hình:** `/purchasing/requests/:id`
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2, mục 12 (E2)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Chờ duyệt | Kho bấm "Rút lại" | Về Nháp, sửa được | [A1-02](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị Cần chỉnh sửa, có lý do của CEO | Kho sửa rồi bấm "Gửi lại" | Sang Chờ duyệt | [A1-03](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Đề nghị Cần chỉnh sửa đã bị xoá hết dòng | Gửi lại | 409 `empty_document` | [A1-03g](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Nháp, Cần chỉnh sửa hoặc Chờ duyệt | Kho bấm "Huỷ" | Sang Đã huỷ, không cần lý do | [A1-13](kiem-thu/ca-theo-so-do.md#a1), [A1-14](kiem-thu/ca-theo-so-do.md#a1), [A1-15](kiem-thu/ca-theo-so-do.md#a1) |
| 5 | Đề nghị Chờ duyệt | Sửa dòng | 409 `not_draft`; phải rút lại trước | (chưa có ca) |
| 6 | Đăng nhập Admin hoặc Sale | Rút lại, gửi lại hoặc huỷ | 403 `forbidden` | [A1-02q](kiem-thu/ca-theo-so-do.md#a1), [A1-03q](kiem-thu/ca-theo-so-do.md#a1), [A1-13q](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-03. Duyệt đề nghị nhập

Là **CEO**, tôi muốn duyệt, trả về hoặc từ chối đề nghị nhập và loại được từng dòng không cần, để công ty chỉ đặt những gì đã được xét.

- **Màn hình:** `/purchasing` (lọc Chờ duyệt), `/purchasing/requests/:id`
- **Quyền:** `purchasing.request.approve` (CEO); người duyệt khác người lập, trừ ngoại lệ tự duyệt ở mục 3
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2, 5.4, mục 12 (E1)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Chờ duyệt do Kho lập | CEO bấm "Duyệt" | Sang Đã duyệt, giá nhập chốt; dòng "sản phẩm mới" ~~sinh SKU, các dòng chung một sản phẩm cha mới sinh một sản phẩm cha~~ chưa sinh SKU (sinh khi ghi sổ phiếu nhận, US-NH-07; đổi 22/11/2026) | [A1-04](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị Chờ duyệt có 3 dòng | CEO loại 1 dòng kèm lý do rồi duyệt | Đã duyệt với 2 dòng; dòng bị loại có còn chờ 0 và hiện lý do; CEO không sửa được số trên dòng | [A1-04](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | CEO đã loại mọi dòng | Duyệt | 409 `all_lines_excluded` | [A1-04g](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Chờ duyệt | CEO loại dòng không ghi lý do | 422 `reason_required` | (chưa có ca) |
| 5 | Đề nghị Chờ duyệt | CEO trả về kèm lý do | Sang Cần chỉnh sửa, người lập nhận nhắc việc | [A1-05](kiem-thu/ca-theo-so-do.md#a1) |
| 6 | Đề nghị Chờ duyệt | CEO từ chối kèm lý do | Sang Đã từ chối, kết thúc | [A1-06](kiem-thu/ca-theo-so-do.md#a1) |
| 7 | Đề nghị Chờ duyệt | Trả về hoặc từ chối không ghi lý do | 422 `reason_required` | [A1-05r](kiem-thu/ca-theo-so-do.md#a1), [A1-06r](kiem-thu/ca-theo-so-do.md#a1) |
| 8 | Đề nghị do một người có quyền duyệt nhưng không phải CEO tự lập, công ty có hơn một người | Người đó duyệt, trả về hoặc từ chối | 409 `second_person_required` | [A1-04p](kiem-thu/ca-theo-so-do.md#a1), [A1-05p](kiem-thu/ca-theo-so-do.md#a1), [A1-06p](kiem-thu/ca-theo-so-do.md#a1) |
| 9 | Đề nghị do CEO tự lập | CEO duyệt | Được; nhật ký gắn nhãn tự duyệt, lọc riêng được ở nhật ký | `core/platform/self-approval.test.ts` |
| 10 | Đăng nhập Admin, Sale hoặc Kho | Duyệt, trả về hoặc từ chối | Không thấy nút; API 403 `forbidden` | [A1-04q](kiem-thu/ca-theo-so-do.md#a1), [A1-05q](kiem-thu/ca-theo-so-do.md#a1), [A1-06q](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-04. Đánh dấu đã đặt NCC

Là **Nhân viên kho**, tôi muốn ghi lại lúc đã gửi đơn cho NCC kèm ngày giao dự kiến, để tồn kho thấy hàng đang về và app nhắc khi NCC giao trễ.

- **Màn hình:** `/purchasing/requests/:id`; `/inventory` (cột Đang về)
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.1 (Đang về), 3.2, 8.5, mục 12 (E12)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đã duyệt, dòng áo trắng 50 | Kho bấm "Đã đặt hàng", nhập ngày giao dự kiến và mã đơn NCC nếu có | Sang Đã đặt hàng; đang về của áo trắng tăng 50 | [A1-07](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị Đã duyệt | Đặt NCC không nhập ngày giao dự kiến | 422, báo thiếu ngày | (chưa có ca) |
| 3 | Quá ngày giao dự kiến, chưa có phiếu nhận | Việc nhắc chạy | Người lập nhận nhắc; đề nghị vẫn Đã đặt hàng | (chưa có ca) |
| 4 | Đăng nhập Admin hoặc Sale | Đặt NCC | 403 `forbidden` | [A1-07q](kiem-thu/ca-theo-so-do.md#a1) |
| 5 | Đề nghị Nháp | Gọi `order` | 409 `invalid_transition` | [A1-X01](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-05. Huỷ đề nghị đã duyệt

Là **CEO**, tôi muốn huỷ đề nghị đã duyệt hoặc đã đặt khi NCC không giao được hay đòi đổi giá trước khi giao, để đang về không treo số ảo.

- **Màn hình:** `/purchasing/requests/:id`
- **Quyền:** `purchasing.request.approve`, bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2 (Khi cần đổi số lượng hoặc giá), mục 12 (E3, E4)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đã duyệt | CEO huỷ kèm lý do | Sang Đã huỷ | [A1-16](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị Đã đặt hàng, chưa có phiếu nhận | CEO huỷ kèm lý do | Sang Đã huỷ; đang về giảm đúng còn chờ; dòng sản phẩm mới chưa sinh SKU nên không có sản phẩm nào phải lưu trữ (22/11/2026) | [A1-17](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Đề nghị đã có phiếu nhận (không tính phiếu đã huỷ) | Huỷ | 409 `has_receipts`; dùng đóng do giao thiếu (US-NH-10) | [A1-16g](kiem-thu/ca-theo-so-do.md#a1), [A1-17g](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Đã duyệt hoặc Đã đặt hàng | Huỷ không ghi lý do | 422 `reason_required` | [A1-16r](kiem-thu/ca-theo-so-do.md#a1), [A1-17r](kiem-thu/ca-theo-so-do.md#a1) |
| 5 | Đăng nhập Kho | Huỷ đề nghị đã duyệt | 403 `forbidden` | [A1-16q](kiem-thu/ca-theo-so-do.md#a1), [A1-17q](kiem-thu/ca-theo-so-do.md#a1) |
| 6 | NCC đòi tăng giá sau khi đã đặt | Kho tìm cách sửa giá trên đề nghị | Không có thao tác sửa giá; CEO huỷ (chưa nhận lần nào) hoặc đóng do giao thiếu, rồi Kho lập đề nghị mới theo giá mới | (chưa có ca) |

#### US-NH-06. Lập phiếu nhận khi hàng tới

Là **Nhân viên kho**, tôi muốn lập phiếu nhận trên đúng đề nghị khi NCC giao, chọn cách giao và đính ảnh phiếu giao, biên bản, để mỗi đợt giao có chứng từ đối chiếu với NCC.

- **Màn hình:** `/purchasing/requests/:id` (nút Nhận hàng), `/purchasing/receipts/:id`, `/purchasing?tab=receipts`
- **Quyền:** `purchasing.receipt.manage` (CEO, Kho)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1 (Hai cách giao, trạng thái phiếu nhận), mục 12 (E10, E158, E161, E168, E169)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đã đặt hàng hoặc Đã nhận một phần | Kho lập phiếu, chọn "Người giao chờ kiểm" | Phiếu ở Đang kiểm hàng; tồn chưa đổi, đang về vẫn tính phần này | (chưa có ca) |
| 2 | Lô lớn, người giao để hàng rồi đi | Kho chọn "Người giao rời đi", đính biên bản ký theo số thùng | Phiếu ở Đang kiểm hàng, hàng chưa bán được | (chưa có ca) |
| 3 | Phiếu Đang kiểm hàng quá 24 giờ | Việc nhắc chạy | Kho và CEO nhận nhắc | (chưa có ca) |
| 4 | Hàng về mà không có đề nghị, hoặc đề nghị ở Nháp, Đã nhận đủ, Đã đóng (thiếu hàng), Đã huỷ | Lập phiếu nhận | Bị chặn; phải lập đề nghị mới, CEO duyệt rồi mới nhận | (chưa có ca) |
| 5 | NCC giao không kèm phiếu giao | Kho nhập số người giao khai | Lưu được, dòng ghi chú "không có phiếu" | (chưa có ca) |
| 6 | Đăng nhập Admin hoặc Sale | Lập phiếu nhận | Không thấy nút; API 403 `forbidden` | (chưa có ca) |

**Ghi chú:** bước lập phiếu (mới → Đang kiểm hàng) chưa là mũi tên trên sơ đồ A2 nên chưa có ca.

#### US-NH-07. Kiểm đếm và ghi sổ phiếu nhận

Là **Nhân viên kho**, tôi muốn nhập số báo giao, số đạt, số lỗi giữ lại, số trả tại chỗ cho từng dòng rồi ghi sổ một lần, để tồn tăng đúng số hàng đạt và chỗ lệch với NCC được ghi lại.

- **Màn hình:** `/purchasing/receipts/:id`
- **Quyền:** `purchasing.receipt.manage`; người ghi sổ khác người lập đề nghị (mục 3)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1 (Mỗi dòng ghi), 4.2, 7.1 (Giá vốn), 7.4, mục 12 (E5, E6, E7, E15, E155, E159, E160, E162, E172)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Dòng áo trắng: báo giao 60, đạt 60 | Kho bấm "Nhập kho" | Phiếu sang Đã nhập kho; tồn thực +60, đang về −60; giá vốn bình quân tính lại theo giá dòng đề nghị; kiện Thiếu hàng của SKU được phân hàng cho kiện trước, phần còn lại mới đẩy lên sàn | [A2-01](kiem-thu/ca-theo-so-do.md#a2) |
| 2 | Báo giao 60, đạt 55 | Kho bấm "Nhập kho, báo thiếu" | Phiếu sang "Thiếu hàng, chờ xử lý", thiếu 5; Kho nhận nhắc việc | [A2-02](kiem-thu/ca-theo-so-do.md#a2) |
| 3 | Phiếu có dòng thiếu | Bấm "Nhập kho" (khớp) | 409 `has_shortage` | [A2-01g](kiem-thu/ca-theo-so-do.md#a2) |
| 4 | Phiếu không dòng nào thiếu | Bấm "Nhập kho, báo thiếu" | 409 `no_shortage` | [A2-02g](kiem-thu/ca-theo-so-do.md#a2) |
| 5 | Người giao đã đi, mở thùng thấy 3 áo lỗi | Kho ghi lỗi giữ lại 3 kèm lý do và ảnh mở thùng, ghi sổ | Chờ xử lý +3, đang về −3; sinh phiếu trả NCC nháp tham chiếu phiếu nhận (US-NH-12) | (chưa có ca) |
| 6 | Người giao còn đó, 2 áo lỗi | Kho ghi trả tại chỗ 2 kèm lý do, ghi sổ | Tồn không đổi cho 2 áo này; chúng vẫn nằm trong còn chờ | (chưa có ca) |
| 7 | Dòng còn chờ 10 | Ghi đạt + lỗi giữ lại = 12 | 422 `over_outstanding` theo dòng; phần thừa không ghi sổ, báo Kho | (chưa có ca) |
| 8 | Dòng có thiếu, lỗi hoặc trả tại chỗ, không ghi lý do | Ghi sổ | 422, báo đúng dòng thiếu lý do | (chưa có ca) |
| 9 | Người giao đã đi, có lỗi hoặc thiếu, chưa đính ảnh mở thùng | Ghi sổ | 422 `evidence_required`, báo thiếu bằng chứng | (chưa có ca) |
| 10 | Người lập đề nghị đang trực kho và có quyền nhận hàng | Người đó ghi sổ | 409 `second_person_required`; người kho khác ghi | [A2-01p](kiem-thu/ca-theo-so-do.md#a2), [A2-02p](kiem-thu/ca-theo-so-do.md#a2) |
| 11 | Sản phẩm của dòng chưa hoàn thiện | Ghi sổ | Vẫn ghi được; trang tổng quan báo "có tồn mà chưa bán" | (chưa có ca) |
| 12 | Đăng nhập Admin hoặc Sale | Ghi sổ | 403 `forbidden` |
| 13 | Đề nghị có 3 dòng sản phẩm mới chung cha "Áo thun B" (Trắng/M, Trắng/L, Đen/M); phiếu này nhận Trắng/M 20, Trắng/L 10, Đen/M 0 (thêm 22/11/2026) | Kho ghi sổ | Sinh một sản phẩm cha "Áo thun B" với 2 SKU `Chờ hoàn thiện`, tồn thực +20, +10; Đen/M chưa sinh SKU, sinh ở phiếu nhận sau có hàng | (chưa có ca) |
| 14 | Sau lúc duyệt, Admin tạo tay sản phẩm tên "Áo thun B" (thêm 22/11/2026) | Kho ghi sổ phiếu có dòng cha mới "Áo thun B" | 409 `new_product_name_taken` báo đúng dòng, phiếu vẫn Đang kiểm hàng; đổi tên sản phẩm kia rồi ghi sổ lại | (chưa có ca) | [A2-01q](kiem-thu/ca-theo-so-do.md#a2), [A2-02q](kiem-thu/ca-theo-so-do.md#a2) |

**Ghi chú:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1 và 11 chặn người ghi sổ trùng **người lập đề nghị**; ca A2-01p, A2-02p sinh từ máy trạng thái ghi "người lập" (người lập phiếu nhận). Story theo file 25; máy trạng thái `FE/src/lib/machines/purchasing.ts` và file ca cần sửa ([commerio-backend#109](https://github.com/DA-EC-System/commerio-backend/issues/109)). Bắt buộc ảnh mở thùng (dòng 9) chưa có trong [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 16.

#### US-NH-08. Huỷ phiếu nhận lập nhầm

Là **Nhân viên kho**, tôi muốn huỷ phiếu nhận lập nhầm đề nghị hoặc lập trùng khi còn đang kiểm, để phiếu sai không chặn việc đóng do giao thiếu hay huỷ đề nghị.

- **Màn hình:** `/purchasing/receipts/:id`
- **Quyền:** `purchasing.receipt.manage`, bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1, 4.2 (Ghi sổ nhầm số), mục 12 (E11, E173)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Đang kiểm hàng lập trên nhầm đề nghị | Kho huỷ kèm lý do | Phiếu sang Đã huỷ, tồn không đổi; kho lập phiếu mới trên đề nghị đúng | [A2-03](kiem-thu/ca-theo-so-do.md#a2) |
| 2 | Phiếu Đang kiểm hàng | Huỷ không ghi lý do | 422 `reason_required` | [A2-03r](kiem-thu/ca-theo-so-do.md#a2) |
| 3 | Phiếu đã ghi sổ (Đã nhập kho, "Thiếu hàng, chờ xử lý") | Huỷ | 409 `invalid_transition`; sửa số bằng phiếu kiểm kê tham chiếu phiếu nhận (US-TK-06) | [A2-X02](kiem-thu/ca-theo-so-do.md#a2), [A2-X03](kiem-thu/ca-theo-so-do.md#a2) |
| 4 | Đăng nhập Admin hoặc Sale | Huỷ | 403 `forbidden` | [A2-03q](kiem-thu/ca-theo-so-do.md#a2) |

#### US-NH-09. Ghi kết quả làm việc với NCC cho phiếu giao thiếu

Là **Nhân viên kho**, tôi muốn ghi kết quả làm việc với NCC cho từng phiếu giao thiếu, để biết phần thiếu đã được bù, đóng hay do NCC nhầm phiếu.

- **Màn hình:** `/purchasing?tab=receipts` (lọc "Thiếu hàng, chờ xử lý"), `/purchasing/receipts/:id`; `/purchasing` (cờ NCC giao thiếu trên đề nghị)
- **Quyền:** `purchasing.request.manage` (CEO, Kho); chọn "Chấp nhận thiếu, đóng đề nghị" cần thêm `purchasing.request.approve` (CEO)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1 (bảng chuyển phiếu nhận), mục 12 (E163, E165, E166, E167); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 16.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu PN-1 "Thiếu hàng, chờ xử lý" 5; NCC giao bù bằng phiếu PN-2 cùng đề nghị | Kho chọn "NCC giao bù", nhập số PN-2, ghi chú | PN-1 sang Đã xử lý thiếu, lưu người, lúc; còn chờ không đổi | [A2-05](kiem-thu/ca-theo-so-do.md#a2), [A2-05r](kiem-thu/ca-theo-so-do.md#a2) |
| 2 | Số phiếu giao bù thuộc đề nghị khác hoặc đã huỷ | Ghi kết quả | 422 `follow_up_invalid` | (chưa có ca) |
| 3 | NCC chứng minh đã giao đủ, kho nhận nhầm phiếu | Kho chọn "NCC giao đủ, kho đếm sai" kèm ghi chú | Sang Đã xử lý thiếu | [A2-05](kiem-thu/ca-theo-so-do.md#a2) |
| 4 | Phiếu đã ghi kết quả | Ghi lần hai | 409 `resolution_recorded` | (chưa có ca) |
| 5 | Phiếu "Thiếu hàng, chờ xử lý"; giao bù làm đề nghị Đã nhận đủ, hoặc CEO đóng đề nghị do giao thiếu | Hệ thống | Phiếu tự sang Đã xử lý thiếu, kết quả "giao bù" hoặc "đóng do giao thiếu" | [A2-04](kiem-thu/ca-theo-so-do.md#a2) |
| 6 | Phiếu "Thiếu hàng, chờ xử lý" quá 7 ngày | Việc nhắc chạy | Kho nhận nhắc; đề nghị vẫn hiện cờ NCC giao thiếu | (chưa có ca) |
| 7 | Người dùng gọi thẳng `auto_resolve` | | 409 `invalid_transition` | [A2-04x](kiem-thu/ca-theo-so-do.md#a2) |
| 8 | Đăng nhập Admin hoặc Sale | Ghi kết quả | 403 `forbidden` | [A2-05q](kiem-thu/ca-theo-so-do.md#a2) |

**Ghi chú:** mũi tên `short → resolved` do người làm ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1) chưa có trên sơ đồ A2; máy trạng thái FE chỉ có `auto_resolve` nên dòng 1–4 chưa có ca. BE đã làm bước này ở [commerio-backend#147](https://github.com/DA-EC-System/commerio-backend/pull/147) (`POST /goods-receipts/:id/short-resolution`, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 16.2); chỉ bảng chuyển trạng thái FE (`src/lib/machines/purchasing.ts`) còn thiếu.

#### US-NH-10. Đóng đề nghị do giao thiếu

Là **CEO**, tôi muốn đóng đề nghị khi NCC không giao nốt phần còn lại, để đang về giảm đúng phần sẽ không về và Kho không phải chờ.

- **Màn hình:** `/purchasing/requests/:id`
- **Quyền:** `purchasing.request.approve`, bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2, 4.1, mục 12 (E5, E158, E165, E171)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đã nhận một phần: đặt 100, đã nhận 70 | CEO đóng do giao thiếu kèm lý do | Sang Đã đóng (thiếu hàng); dòng có đã đóng do giao thiếu 30, còn chờ 0; đang về giảm 30 | [A1-12](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị Đã nhận một phần, có phiếu nhận "Thiếu hàng, chờ xử lý" | CEO đóng do giao thiếu | Sang Đã đóng (thiếu hàng); phiếu "Thiếu hàng, chờ xử lý" tự sang Đã xử lý thiếu, kết quả "đóng do giao thiếu" | [A2-04](kiem-thu/ca-theo-so-do.md#a2) |
| 2b | Đề nghị Đã đặt hàng, chưa có phiếu nhận nào | CEO tìm nút Đóng đề nghị thiếu hàng | Không có nút; dùng Huỷ đề nghị kèm lý do (US-NH-05). Đóng đề nghị thiếu hàng chỉ từ Đã nhận một phần ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2) | (chưa có ca) |
| 3 | Còn phiếu nhận Đang kiểm hàng | Đóng đề nghị thiếu hàng | 409 `receipt_counting`; kho ghi sổ phiếu trước | [A1-12g](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Đã nhận một phần | Đóng đề nghị thiếu hàng không ghi lý do | 422 `reason_required` | [A1-12r](kiem-thu/ca-theo-so-do.md#a1) |
| 5 | Đề nghị đã Đã đóng (thiếu hàng), NCC lại giao tiếp | Kho lập phiếu nhận | Bị chặn; trả người giao hoặc lập đề nghị mới | [A1-X09](kiem-thu/ca-theo-so-do.md#a1) |
| 6 | Đăng nhập Admin, Sale hoặc Kho | Đóng đề nghị thiếu hàng | 403 `forbidden` | [A1-12q](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-11. Đề nghị tự chuyển theo phiếu nhận

Là **Hệ thống**, tôi muốn chuyển đề nghị sang Đã nhận một phần hoặc Đã nhận đủ mỗi khi một phiếu nhận ghi sổ, để Kho biết đề nghị nào còn chờ hàng.

- **Màn hình:** `/purchasing` (cột trạng thái), `/purchasing/requests/:id` (số đã nhận, còn chờ từng dòng)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2, 4.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đã đặt hàng: đặt 100 | Phiếu nhận ghi sổ đạt 60 | Sang Đã nhận một phần, còn chờ 40 | [A1-08](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị Đã nhận một phần, còn chờ 40 | Phiếu tiếp ghi sổ đạt 20 | Vẫn Đã nhận một phần, còn chờ 20 | [A1-09](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Còn chờ 20 | Phiếu ghi sổ đạt 18, lỗi giữ lại 2 | Sang Đã nhận đủ (lỗi giữ lại cũng trừ còn chờ) | [A1-11](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Đã đặt hàng: đặt 100 | Một phiếu ghi sổ đạt 100 | Sang thẳng Đã nhận đủ | [A1-10](kiem-thu/ca-theo-so-do.md#a1) |
| 5 | Người dùng gọi thẳng `receive_partial`, `receive_all` | | 409 `invalid_transition` | [A1-08x](kiem-thu/ca-theo-so-do.md#a1), [A1-10x](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-12. Lập phiếu trả NCC

Là **Nhân viên kho**, tôi muốn lập phiếu trả cho hàng lỗi do NCC đang nằm ở chờ xử lý rồi gửi CEO duyệt, để lấy lại tiền hoặc hàng từ NCC.

- **Màn hình:** `/purchasing?tab=returns`, `/purchasing/returns/new`, `/purchasing/returns/:id`
- **Quyền:** `purchasing.return.manage` (CEO, Kho)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3 (Nguồn), 4.2, 7.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu nhận ghi sổ có lỗi giữ lại 3 | Ghi sổ xong | Có phiếu trả NCC nháp: NCC của đề nghị, 3 cái, tham chiếu phiếu nhận | (chưa có ca) |
| 2 | Chờ xử lý của SKU có 4 (thấy trên kệ, khách trả lỗi sản xuất) | Kho lập tay phiếu trả 4 cái | Phiếu nháp | (chưa có ca) |
| 3 | Chờ xử lý chỉ có 4 | Lập phiếu trả 5 | 422 theo dòng | (chưa có ca) |
| 4 | Nháp đủ NCC và dòng | Gửi duyệt | Sang Chờ duyệt; CEO nhận nhắc việc | [B4-01](kiem-thu/ca-theo-so-do.md#b4) |
| 5 | Nháp chưa chọn NCC, hoặc không có dòng | Gửi duyệt | 409 `supplier_required` hoặc `empty_document` | [B4-01g](kiem-thu/ca-theo-so-do.md#b4) |
| 6 | Đăng nhập Admin hoặc Sale | Gửi duyệt | 403 `forbidden` | [B4-01q](kiem-thu/ca-theo-so-do.md#b4) |

#### US-NH-13. Duyệt và gửi trả NCC

Là **CEO**, tôi muốn duyệt mọi phiếu trả NCC trước khi hàng rời kho, để không ai đưa hàng ra khỏi sổ mà không có người xét.

- **Màn hình:** `/purchasing?tab=returns` (lọc Chờ duyệt), `/purchasing/returns/:id`
- **Quyền:** `purchasing.request.approve` (CEO)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3 (Ai làm), mục 12 (E14)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Chờ duyệt 3 cái | CEO bấm "Duyệt và gửi NCC" | Sang Đã gửi NCC; chờ xử lý −3 | [B4-03](kiem-thu/ca-theo-so-do.md#b4) |
| 2 | Phiếu Chờ duyệt | CEO trả về kèm lý do | Về Nháp | [B4-02](kiem-thu/ca-theo-so-do.md#b4) |
| 3 | Phiếu Chờ duyệt | Trả về không ghi lý do | 422 `reason_required` | [B4-02r](kiem-thu/ca-theo-so-do.md#b4) |
| 4 | Phiếu Đã gửi NCC quá 14 ngày chưa có kết quả | Việc nhắc chạy | Kho nhận nhắc | (chưa có ca) |
| 5 | Đăng nhập Admin, Sale hoặc Kho | Duyệt hoặc trả về | 403 `forbidden` | [B4-02q](kiem-thu/ca-theo-so-do.md#b4), [B4-03q](kiem-thu/ca-theo-so-do.md#b4) |

**Ghi chú:** chốt 30/10/2026: duyệt và gửi là một bước ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3). Hàng lỗi nằm ở chờ xử lý, không bán được, nên lệch vài ngày tới lúc hàng thật rời kho chỉ ảnh hưởng con số chờ xử lý. Kho chỉ giao hàng thật cho NCC, không có thao tác trên app.

#### US-NH-14. Ghi kết quả trả NCC

Là **Nhân viên kho**, tôi muốn ghi NCC đã hoàn tiền, bù hàng hay không nhận hàng trả, để chờ xử lý và sổ thu chi phản ánh đúng kết quả.

- **Màn hình:** `/purchasing/returns/:id`; `/purchasing/requests/new?from=<mã phiếu trả>` (lập đề nghị bù hàng)
- **Quyền:** `purchasing.return.manage`; người ghi kết quả khác người gửi
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3, 10.1, mục 12 (E8, E9)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Đã gửi NCC | Kho chọn "Ghi NCC hoàn tiền", nhập 300.000đ | Sang NCC đã hoàn tiền; sổ thu chi có dòng NCC hoàn 300.000đ chờ khớp ngân hàng (US-TI-09) | [B4-04](kiem-thu/ca-theo-so-do.md#b4), `D41-08` (ca tích hợp, test BE) |
| 2 | Phiếu Đã gửi NCC | Chọn hoàn tiền không nhập số tiền | 422 `refund_required` | (chưa có ca) |
| 3 | Phiếu Đã gửi NCC | Chọn "Ghi NCC đổi hàng" | Sang NCC đã đổi hàng; mở lập đề nghị nhập điền sẵn NCC, dòng, giá bằng giá dòng gốc, có liên kết phiếu trả; đi lại luồng duyệt | [B4-05](kiem-thu/ca-theo-so-do.md#b4) |
| 4 | Phiếu Đã gửi NCC | Chọn "Ghi NCC từ chối" | Sang NCC từ chối nhận, kết thúc; hàng hoàn chờ xử lý, Kho lập phiếu xuất huỷ (US-TK-07); CEO từ chối xuất huỷ thì nhập lại tồn | [B4-06](kiem-thu/ca-theo-so-do.md#b4) |
| 5 | Người gửi tự ghi kết quả | Ghi kết quả | 409 `second_person_required` | [B4-04p](kiem-thu/ca-theo-so-do.md#b4), [B4-05p](kiem-thu/ca-theo-so-do.md#b4), [B4-06p](kiem-thu/ca-theo-so-do.md#b4) |
| 6 | Đăng nhập Admin hoặc Sale | Ghi kết quả | 403 `forbidden` | [B4-04q](kiem-thu/ca-theo-so-do.md#b4), [B4-05q](kiem-thu/ca-theo-so-do.md#b4), [B4-06q](kiem-thu/ca-theo-so-do.md#b4) |

**Ghi chú:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3, 11 chặn người ghi kết quả trùng **người gửi**; ca B4-04p…06p ghi "người lập". Story theo file 25. Đề nghị bù hàng (`sourceReturnId`) BE chưa nhận ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 16.2).

#### US-NH-15. Huỷ phiếu trả NCC

Là **CEO**, tôi muốn huỷ phiếu trả NCC và chọn cách xử lý hàng đang nằm ở chờ xử lý, để hàng không kẹt ở chờ xử lý mãi.

- **Màn hình:** `/purchasing/returns/:id`
- **Quyền:** `purchasing.request.approve` (CEO), bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3 (Huỷ phiếu), 7.1 (Giá vốn), 7.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Nháp hoặc Chờ duyệt | CEO huỷ kèm lý do, chọn "Đưa về kho bán (bán tiếp)" | Sang Đã huỷ; chờ xử lý −q, tồn thực +q theo giá vốn bình quân hiện tại (hàng nguồn khách trả thì theo giá vốn trên dòng kiện); kiện Thiếu hàng được chia trước | [B4-07](kiem-thu/ca-theo-so-do.md#b4), [B4-08](kiem-thu/ca-theo-so-do.md#b4) |
| 2 | Phiếu Nháp hoặc Chờ duyệt | CEO huỷ, chọn "Tạo phiếu xuất huỷ" | Sang Đã huỷ; sinh phiếu xuất huỷ nháp nguồn chờ xử lý, cần CEO duyệt (US-TK-07) | [B4-07](kiem-thu/ca-theo-so-do.md#b4), [B4-08](kiem-thu/ca-theo-so-do.md#b4) |
| 3 | Phiếu Nháp hoặc Chờ duyệt | Huỷ không chọn cách xử lý hàng | 422 `cancel_decision_required` | (chưa có ca) |
| 4 | Phiếu Nháp hoặc Chờ duyệt | Huỷ không ghi lý do | 422 `reason_required` | [B4-07r](kiem-thu/ca-theo-so-do.md#b4), [B4-08r](kiem-thu/ca-theo-so-do.md#b4) |
| 5 | Phiếu Đã gửi NCC | Huỷ | 409 `invalid_transition` | [B4-X03](kiem-thu/ca-theo-so-do.md#b4) |
| 6 | Phiếu NCC từ chối nhận (kết thúc) | Huỷ | 409 `invalid_transition`; hàng xử lý bằng phiếu xuất huỷ (US-NH-14 dòng 4) | [B4-X06](kiem-thu/ca-theo-so-do.md#b4) |
| 7 | Đăng nhập Admin, Sale hoặc Kho | Huỷ | 403 `forbidden` | [B4-07q](kiem-thu/ca-theo-so-do.md#b4), [B4-08q](kiem-thu/ca-theo-so-do.md#b4) |

**Ghi chú:** chốt 30/10/2026: chỉ huỷ được từ Nháp hoặc Chờ duyệt; NCC không nhận (`returned_to_us`) là trạng thái kết thúc ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3), khớp sơ đồ B4 và máy trạng thái.

#### US-NH-16. Quản lý nhà cung cấp và xem chất lượng giao hàng

Là **Nhân viên kho**, tôi muốn giữ danh sách NCC và xem NCC nào hay giao thiếu, giao lỗi, để chọn NCC cho lần đặt sau.

- **Màn hình:** `/purchasing?tab=suppliers`
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 0 (N7, N8), 4.1 (Theo dõi NCC), mục 12 (E164)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | | Kho thêm NCC, lưu | NCC hiện trong danh sách, chọn được khi lập đề nghị | (chưa có ca) |
| 2 | NCC đã có đề nghị nhập | Kho tìm cách xoá | Không xoá được, chỉ chuyển Ngừng giao dịch | (chưa có ca) |
| 3 | NCC có 10 phiếu nhận, 3 phiếu từng "Thiếu hàng, chờ xử lý" | Mở báo cáo NCC | Hiện số phiếu nhận, số lần giao thiếu, tỉ lệ hàng lỗi; chỉ để tham khảo, không chặn đặt hàng | (chưa có ca) |
| 4 | Hai người sửa cùng NCC | Người sau lưu | 409 kèm bản mới nhất | (chưa có ca) |
| 5 | Đăng nhập Admin hoặc Sale | Thêm, sửa NCC | 403 `forbidden` | (chưa có ca) |

### 6.6 TK. Tồn kho

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7, 4.2 và mục 12 phần Tồn và đơn; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 15; sơ đồ B2 (tồn), B3a (kiểm kê, xuất huỷ, chuyển chờ xử lý), B3b (kiểm hàng hoàn).
>
> Tồn không có trạng thái riêng, chỉ là các con số theo SKU: tồn thực, đang giữ, giữ lại chờ duyệt phiếu, số có thể bán, đang về, chờ xử lý, còn thiếu cho đơn. Không ai sửa tay số tồn; mỗi lần đổi là một dòng thẻ kho gắn với một phiếu. Phiếu kiểm kê, xuất huỷ, chuyển chờ xử lý do Kho lập, CEO duyệt. Trong lúc chờ duyệt, số giảm bị **giữ lại chờ duyệt phiếu** nên số có thể bán giảm ngay.
>
> Biến động nào làm số có thể bán tăng thì hệ thống phân hàng cho kiện Thiếu hàng trước (hạn chuẩn bị sớm trước, cùng hạn thì đơn về trước), phần còn lại mới đẩy lên sàn.

#### US-TK-01. Xem tồn theo SKU

Là **Nhân viên kho**, tôi muốn xem mỗi SKU có bao nhiêu hàng bán được, đang giữ cho kiện, đang về, đang chờ xử lý, để biết hàng nào cần nhập, hàng nào đang kẹt.

- **Màn hình:** `/inventory` (tab Tồn kho, ngăn chi tiết SKU)
- **Quyền:** `inventory.stock.view` (CEO, Admin, Kho); giá vốn và giá trị tồn chỉ hiện khi có `inventory.cost.view` (CEO)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.1, 7.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU tồn thực 10, đang giữ 3, giữ lại chờ duyệt phiếu 2 | Kho mở danh sách | Có thể bán 5; tồn thực = số có thể bán + đang giữ + giữ lại chờ duyệt phiếu | (chưa có ca) |
| 2 | Ngưỡng 5 | Có thể bán là 6, 5, 0 | Lần lượt hiện Còn hàng, Sắp hết, Hết hàng | (chưa có ca) |
| 3 | Đề nghị đã đặt còn chờ 20; kiện Thiếu hàng cần thêm 4 | Mở dòng SKU | Nhãn "Đang về 20", "Thiếu 4 cho đơn" | (chưa có ca) |
| 4 | | Lọc "Dưới ngưỡng" hoặc "Có chờ xử lý" | Chỉ hiện SKU khớp lọc; ô tổng (số SKU, dưới ngưỡng, có chờ xử lý, tồn âm) tính trên mọi SKU, không theo lọc | (chưa có ca) |
| 5 | Đăng nhập Kho hoặc Admin | Mở danh sách | Không thấy giá vốn, giá trị tồn; API trả `null` | (chưa có ca) |
| 6 | Đăng nhập Sale | Mở `/inventory` | Không thấy menu; API 403 `forbidden` | (chưa có ca) |

**Ghi chú:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 15.1 cho nhãn `low` khi số có thể bán **<** ngưỡng; [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.2 ghi Sắp hết khi `0 < có thể bán ≤ ngưỡng`. Story theo file 25 (dòng 2); BE [commerio-backend#111](https://github.com/DA-EC-System/commerio-backend/issues/111) và mục 15.1 cần sửa.

#### US-TK-02. Xem thẻ kho của SKU

Là **Nhân viên kho**, tôi muốn xem mọi lần tồn của một SKU thay đổi và chứng từ gây ra nó, để truy được vì sao số trên sổ khác số trên kệ.

- **Màn hình:** `/inventory` (ngăn chi tiết SKU, phần thẻ kho)
- **Quyền:** `inventory.stock.view`; giá trên thẻ kho chỉ khi có `inventory.cost.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 0 (N2, N3), 7.3 (Bảng biến động tổng hợp)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU có phiếu nhận, kiện bàn giao, phiếu kiểm kê | Mở thẻ kho | Mỗi dòng có loại phiếu, khu vực (tồn thực hoặc chờ xử lý), số đổi, người, lúc; mới nhất trước | (chưa có ca) |
| 2 | Dòng thẻ kho của một kiện | Bấm chứng từ gốc | Mở đúng kiện, phiếu nhận hoặc phiếu kho | (chưa có ca) |
| 3 | | Tìm thao tác sửa hay xoá dòng | Không có; sai thì lập phiếu kiểm kê | (chưa có ca) |
| 4 | | Cộng các dòng khu vực tồn thực | Bằng tồn thực hiện tại | (chưa có ca) |

#### US-TK-03. Đặt ngưỡng tồn

Là **Admin**, tôi muốn đặt ngưỡng tồn cho từng SKU, để app báo khi hàng sắp hết và gợi ý số cần nhập.

- **Màn hình:** `/inventory` (hộp thoại Ngưỡng của SKU)
- **Quyền:** `inventory.reorder.manage` (CEO, Admin)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.2, 7.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | SKU có số có thể bán 4, chưa có ngưỡng | Admin đặt ngưỡng 5 | Trạng thái đổi sang Sắp hết; xét cảnh báo ngay (US-TK-04) | (chưa có ca) |
| 2 | SKU có ngưỡng | Admin xoá ngưỡng | Không còn cảnh báo, không gợi ý nhập | (chưa có ca) |
| 3 | Hai người sửa ngưỡng cùng lúc | Người sau lưu | 409 kèm bản mới nhất | (chưa có ca) |
| 4 | Đăng nhập Kho hoặc Sale | Đặt ngưỡng | Không thấy nút; API 403 `forbidden` | (chưa có ca) |

#### US-TK-04. Cảnh báo chạm ngưỡng và gợi ý nhập lại

Là **Hệ thống**, tôi muốn báo khi SKU chạm ngưỡng và gom số cần nhập thành đề nghị nháp theo NCC, để Kho chỉ việc xem lại rồi gửi duyệt.

- **Màn hình:** `/inventory` (nhãn dưới ngưỡng), `/purchasing` (đề nghị nháp do hệ thống tạo), nhắc việc
- **Quyền:** bước của hệ thống; gửi duyệt nháp theo US-NH-01
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Ngưỡng 5; số có thể bán 7, không đang về, không còn thiếu cho đơn | Đơn mới làm số có thể bán còn 4 | Báo một lần; gợi ý `2 × 5 − (4 + 0) + 0 = 6`, thêm vào đề nghị nháp của NCC gần nhất | (chưa có ca) |
| 2 | Đã báo, số có thể bán giảm tiếp | Có thể bán còn 2 | Không báo lại; lên trên ngưỡng rồi chạm lại mới báo | (chưa có ca) |
| 3 | Đã có nháp gợi ý của NCC đó | SKU khác cùng NCC chạm ngưỡng | Thêm dòng vào nháp đó, không lập nháp thứ hai | (chưa có ca) |
| 4 | Có thể bán 3, đang về 10, ngưỡng 5 | Xét ngưỡng | Không báo vì `3 + 10 − 0 > 5` | (chưa có ca) |
| 5 | Sản phẩm ở Đã ngừng nhập hoặc Đã lưu trữ | Chạm ngưỡng | Không báo, không gợi ý | (chưa có ca) |
| 6 | Nháp gợi ý đã có | | Hệ thống không tự gửi duyệt; Kho sửa rồi gửi | (chưa có ca) |

#### US-TK-05. Thêm SKU vào đề nghị nhập từ màn tồn

Là **Nhân viên kho**, tôi muốn thêm SKU đang xem vào một đề nghị nháp ngay trên màn tồn, để khỏi chép mã sang màn nhập hàng.

- **Màn hình:** `/inventory` (hộp thoại Thêm vào đề nghị nhập)
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 16.2 (`add-line`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Có đề nghị nháp của NCC A | Kho chọn nháp đó, nhập 20 | Thêm dòng 20 vào nháp | (chưa có ca) |
| 2 | Nháp đã có dòng của SKU này, 10 cái | Thêm 20 | Cộng dồn thành 30, không thêm dòng thứ hai | (chưa có ca) |
| 3 | Chưa có nháp | Chọn "Đề nghị mới" và NCC | Lập nháp mới có dòng đó | (chưa có ca) |
| 4 | Đăng nhập Admin | Mở `/inventory` | Không thấy nút thêm; API 403 `forbidden` | (chưa có ca) |

#### US-TK-06. Kiểm kê

Là **Nhân viên kho**, tôi muốn lập phiếu kiểm kê với số đếm thực tế rồi gửi CEO duyệt, để số trên sổ khớp với hàng thật mà vẫn truy được vì sao lệch.

- **Màn hình:** `/inventory/documents/new?type=stocktake`, `/inventory/documents/:id`, `/inventory?tab=documents`
- **Quyền:** lập, gửi duyệt `inventory.receipt.create` (CEO, Kho); duyệt theo US-TK-09
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 (Phiếu kiểm kê), 7.1 (Bất biến), 7.4, 4.2 (Ghi sổ nhầm số), mục 12 (E11, E52); US-GH-03 (kiểm kê đầu kỳ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Tồn sổ 20 lúc đếm, đếm được 18 | Kho gửi duyệt | Chờ duyệt; giữ lại chờ duyệt phiếu 2, số có thể bán giảm ngay và đẩy giảm lên sàn | [B3a-01](kiem-thu/ca-theo-so-do.md#b3a) |
| 2 | Phiếu dòng 1; trong lúc chờ duyệt có kiện bàn giao 3 cái | CEO duyệt | `Δ = 18 − 20 = −2` theo tồn sổ lúc đếm; tồn thực chỉ giảm thêm 2 | [B3a-02](kiem-thu/ca-theo-so-do.md#b3a) |
| 3 | Kiểm kê giảm làm tồn thực nhỏ hơn đang giữ | CEO duyệt | Lấy lại phần giữ của kiện Chờ đóng gói: kiện của đơn chưa trả tiền trước, kiện giữ sau cùng trước; kiện về Thiếu hàng, Sale nhận báo | [B3a-02](kiem-thu/ca-theo-so-do.md#b3a), [D2-02](kiem-thu/ca-theo-so-do.md#d2) |
| 4 | Lấy lại hết kiện Chờ đóng gói mà tồn thực vẫn nhỏ hơn đang giữ | CEO duyệt | Vẫn ghi sổ (ngoại lệ bất biến); SKU mang cờ Tồn âm; tạo việc Dỡ kiện về kệ cho các kiện đã đóng của SKU | `product/inventory/documents.test.ts` (tồn âm, `inventory.stocktake_posted`); việc Dỡ kiện ở commerio-backend#238 |
| 5 | Đếm được nhiều hơn sổ | CEO duyệt | Tồn thực tăng; phân hàng cho kiện Thiếu hàng trước rồi cập nhật tồn lên sàn; giá vốn không đổi | [B3a-02](kiem-thu/ca-theo-so-do.md#b3a) |
| 6 | Kho chọn khu vực đếm là chờ xử lý | CEO duyệt | Chỉ chờ xử lý đổi theo Δ, tồn thực giữ nguyên | (chưa có ca) |
| 7 | Phiếu nhận đã ghi sổ nhầm số | Kho lập kiểm kê, ghi chú tham chiếu phiếu nhận | CEO duyệt thì tồn sửa theo Δ; còn chờ và giá vốn không đổi | (chưa có ca) |
| 8 | Phiếu không có dòng | Gửi duyệt | 409 `empty_document` | [B3a-01g](kiem-thu/ca-theo-so-do.md#b3a) |
| 9 | Phiếu Nháp | Kho huỷ | Sang Đã huỷ, tồn không đổi | [B3a-04](kiem-thu/ca-theo-so-do.md#b3a) |
| 10 | Đăng nhập Admin hoặc Sale | Lập, gửi duyệt hoặc huỷ | 403 `forbidden` | [B3a-01q](kiem-thu/ca-theo-so-do.md#b3a), [B3a-04q](kiem-thu/ca-theo-so-do.md#b3a) |

#### US-TK-07. Xuất huỷ

Là **Nhân viên kho**, tôi muốn lập phiếu xuất huỷ cho hàng hỏng không trả NCC được, để đưa hàng ra khỏi sổ có CEO duyệt.

- **Màn hình:** `/inventory/documents/new?type=write_off`, `/inventory/documents/:id`
- **Quyền:** lập, gửi duyệt, chọn cách xử lý khi bị từ chối `inventory.receipt.create` (CEO, Kho); duyệt theo US-TK-09
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 (bảng Phiếu kho), 4.3 (Nguồn)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Nguồn là kệ, 2 cái, số có thể bán 5 | Kho gửi duyệt | Chờ duyệt; giữ lại chờ duyệt phiếu 2 | [B3a-01](kiem-thu/ca-theo-so-do.md#b3a) |
| 2 | Phiếu dòng 1 | CEO duyệt | Tồn thực −2 | [B3a-02](kiem-thu/ca-theo-so-do.md#b3a) |
| 3 | Nguồn là chờ xử lý, 2 cái | CEO duyệt | Chờ xử lý −2, tồn thực không đổi | [B3a-02](kiem-thu/ca-theo-so-do.md#b3a) |
| 4 | Nguồn là chờ xử lý | CEO từ chối kèm lý do | Phiếu Bị từ chối, hiện "Cần quyết định"; Kho bắt buộc chọn nhập lại tồn hoặc lập phiếu trả NCC | [B3a-03](kiem-thu/ca-theo-so-do.md#b3a) |
| 5 | Phiếu đã chọn cách xử lý | Chọn lần hai | 409 `decision_made` | `product/inventory/documents.test.ts` |
| 6 | Có thể bán 3 | Gửi duyệt xuất huỷ 5 từ kệ | 422 `stock_insufficient` theo dòng | `product/inventory/documents.test.ts` |
| 7 | Đăng nhập Admin hoặc Sale | Lập hoặc gửi duyệt | 403 `forbidden` | [B3a-01q](kiem-thu/ca-theo-so-do.md#b3a) |

#### US-TK-08. Chuyển hàng lỗi sang chờ xử lý

Là **Nhân viên kho**, tôi muốn chuyển hàng lỗi thấy trên kệ hoặc lúc nhặt hàng sang chờ xử lý, để hàng đó không bị bán và được trả NCC hoặc xuất huỷ sau.

- **Màn hình:** `/inventory/documents/new?type=to_quarantine`, `/inventory/documents/:id`
- **Quyền:** `inventory.receipt.create`; duyệt theo US-TK-09
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3, 7.4, mục 12 (E14, E53, E156)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Thấy 2 áo lỗi trên kệ | Kho lập phiếu chuyển chờ xử lý, gửi duyệt | Chờ duyệt; giữ lại chờ duyệt phiếu 2, số có thể bán giảm ngay | [B3a-01](kiem-thu/ca-theo-so-do.md#b3a) |
| 2 | Phiếu dòng 1 | CEO duyệt | Tồn thực −2, chờ xử lý +2; tồn thực xuống dưới đang giữ thì lấy lại phần giữ như US-TK-06 dòng 3 | [B3a-02](kiem-thu/ca-theo-so-do.md#b3a) |
| 3 | Hàng đã ở chờ xử lý | Kho lập phiếu trả NCC, hoặc Kho lập xuất huỷ nguồn chờ xử lý | Đi tiếp theo US-NH-12 hoặc US-TK-07 | (chưa có ca) |
| 4 | Hàng ở chờ xử lý quá 7 ngày, chưa có phiếu xử lý | Việc nhắc chạy | Kho nhận nhắc | (chưa có ca) |
| 5 | Đăng nhập Admin hoặc Sale | Lập hoặc gửi duyệt | 403 `forbidden` | [B3a-01q](kiem-thu/ca-theo-so-do.md#b3a) |

#### US-TK-09. Duyệt phiếu kho

Là **CEO**, tôi muốn duyệt hoặc từ chối phiếu kiểm kê, xuất huỷ, chuyển chờ xử lý, để không ai tự đưa hàng ra khỏi sổ.

- **Màn hình:** `/inventory?tab=documents` (lọc Chờ duyệt), `/inventory/documents/:id`
- **Quyền:** `inventory.document.approve` (CEO); người duyệt khác người lập, trừ ngoại lệ tự duyệt ở mục 3
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3, 7.4 (Phân hàng cho kiện), 11

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Chờ duyệt | CEO duyệt | Đã ghi sổ; hết giữ lại chờ duyệt phiếu; thẻ kho có dòng trỏ về phiếu | [B3a-02](kiem-thu/ca-theo-so-do.md#b3a) |
| 2 | Phiếu giảm tồn Chờ duyệt | CEO từ chối kèm lý do | Bị từ chối; hết giữ lại chờ duyệt phiếu, số có thể bán tăng lại, chia cho kiện Thiếu hàng trước rồi cập nhật tồn lên sàn | [B3a-03](kiem-thu/ca-theo-so-do.md#b3a) |
| 3 | Phiếu Chờ duyệt | Từ chối không ghi lý do | 422 `reason_required` | [B3a-03r](kiem-thu/ca-theo-so-do.md#b3a) |
| 4 | Phiếu Chờ duyệt | Kho huỷ hoặc gửi lại | 409 `invalid_transition` | [B3a-X02](kiem-thu/ca-theo-so-do.md#b3a) |
| 5 | Phiếu Đã ghi sổ | Duyệt, từ chối hoặc huỷ | 409 `invalid_transition`; sai thì lập phiếu kiểm kê mới | [B3a-X03](kiem-thu/ca-theo-so-do.md#b3a) |
| 6 | Phiếu do CEO tự lập | CEO duyệt | Được; nhật ký gắn nhãn tự duyệt | `B3a-02s` (`product/inventory/documents.test.ts`) |
| 7 | Đăng nhập Kho, Admin hoặc Sale | Duyệt hoặc từ chối | Không thấy nút; API 403 `forbidden` | [B3a-02q](kiem-thu/ca-theo-so-do.md#b3a), [B3a-03q](kiem-thu/ca-theo-so-do.md#b3a) |

#### US-TK-10. Kiểm hàng hoàn

Là **Nhân viên kho**, tôi muốn quét từng món của kiện hoàn hoặc hàng khách trả rồi chia thành bán lại, hỏng, trả NCC, để chỉ hàng còn bán được mới vào lại tồn.

- **Màn hình:** `/inventory?tab=documents` (phiếu kiểm hàng hoàn do hệ thống sinh), `/inventory/documents/:id`
- **Quyền:** `inventory.receipt.create` (CEO, Kho); phiếu có phần thiếu cần người duyệt khác: CEO hoặc kho khác người quét
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 (Phiếu kiểm hàng hoàn), 7.1 (Giá vốn), 8.3, 9; US-DH-11, epic TH

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện dự kiến 3 món sang Đã hoàn về kho | Kho quét nhận kiện | Hệ thống sinh phiếu kiểm hàng hoàn nháp; chờ xử lý tăng theo số quét thực tế | (chưa có ca) |
| 2 | Quét đủ 3: bán lại 2, hỏng 1 | Kho ghi sổ | Đã ghi sổ; chờ xử lý −2, tồn thực +2 theo giá vốn trên dòng kiện; sinh phiếu xuất huỷ nháp 1 cái | [B3b-01](kiem-thu/ca-theo-so-do.md#b3b) |
| 3 | Dòng có bán lại + hỏng + trả NCC khác số quét | Ghi sổ | 422 theo dòng | (chưa có ca) |
| 4 | Dòng có phần trả NCC | Ghi sổ | Sinh phiếu trả NCC nháp (US-NH-12) | `B3b-01` (`product/inventory/documents.test.ts`) |
| 5 | Dự kiến 3, chỉ quét được 2 | Kho ghi sổ thẳng | 409 `shortage_needs_review` | [B3b-01g](kiem-thu/ca-theo-so-do.md#b3b) |
| 6 | Dòng 5 | Kho gửi duyệt phần thiếu | Chờ duyệt; bật cờ khiếu nại ĐVVC hoặc sàn | [B3b-02](kiem-thu/ca-theo-so-do.md#b3b) |
| 7 | Phiếu không thiếu | Gửi duyệt phần thiếu | 409 `no_shortage` | [B3b-02g](kiem-thu/ca-theo-so-do.md#b3b) |
| 8 | Phiếu Chờ duyệt | Kho khác người quét hoặc CEO duyệt | Đã ghi sổ | [B3b-03](kiem-thu/ca-theo-so-do.md#b3b) |
| 9 | Phiếu Chờ duyệt | Người quét tự duyệt hoặc tự yêu cầu kiểm lại | 409 `second_person_required` | [B3b-03p](kiem-thu/ca-theo-so-do.md#b3b), [B3b-04p](kiem-thu/ca-theo-so-do.md#b3b) |
| 10 | Phiếu Chờ duyệt | Người duyệt khác yêu cầu kiểm lại kèm lý do | Về Nháp | [B3b-04](kiem-thu/ca-theo-so-do.md#b3b), [B3b-04r](kiem-thu/ca-theo-so-do.md#b3b) |
| 11 | Quét được SKU khác SKU dự kiến | Ghi phiếu | Món đó ghi vào dòng của SKU thực nhận; dòng SKU dự kiến tính là thiếu; không rõ SKU thì vào phần hỏng | `product/inventory/documents.test.ts` (sai mẫu) |
| 12 | Dòng nguồn chưa ghép SKU | Ghi sổ phần bán lại | Chưa ghi được tới khi ghép xong | (chưa có ca) |
| 13 | Đăng nhập Admin hoặc Sale | Ghi sổ, gửi duyệt hoặc duyệt | 403 `forbidden` | [B3b-01q](kiem-thu/ca-theo-so-do.md#b3b), [B3b-02q](kiem-thu/ca-theo-so-do.md#b3b), [B3b-03q](kiem-thu/ca-theo-so-do.md#b3b) |

**Ghi chú:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 sinh phiếu trả NCC cho phần trả NCC (dòng 4); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 15.3 chỉ sinh phiếu xuất huỷ cho phần hỏng. Story theo file 25; mục 15.3 và BE [commerio-backend#112](https://github.com/DA-EC-System/commerio-backend/issues/112) cần thêm.

#### US-TK-11. Giữ tồn đúng khi gặp ngoại lệ

Là **Hệ thống**, tôi muốn chặn mọi thao tác làm tồn tệ hơn, trừ hai ngoại lệ được phép, và đánh dấu SKU đang vỡ bất biến, để số tồn không âm ngầm.

- **Màn hình:** `/inventory` (cờ Tồn âm, lọc Tồn âm)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.1 (Kiểm bất biến), 7.4, 8.4 (quy tắc 3), mục 12 (E39, E40); US-DH-10

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Thao tác thường làm tồn thực âm hoặc đang giữ vượt tồn thực | Ghi sổ | Bị từ chối trong cùng giao dịch, số không đổi | (chưa có ca) |
| 2 | Lazada báo kiện đã giao ĐVVC khi app chưa giữ đủ | Bàn giao bắt buộc | Tồn thực có thể âm; SKU mang cờ Tồn âm; bắt buộc lập phiếu kiểm kê | (chưa có ca) |
| 3 | Kiểm kê CEO đã duyệt có số đếm thấp hơn đang giữ | Ghi sổ | Ghi được; SKU mang cờ Tồn âm | `product/inventory/documents.test.ts` |
| 4 | SKU đang Tồn âm −2 | Phiếu nhận ghi sổ đạt 1 | Được phép dù vẫn âm (−1); giá vốn bằng giá dòng đề nghị vì tồn trước đó ≤ 0 | (chưa có ca) |
| 5 | | Lọc Tồn âm | Chỉ hiện SKU đang vỡ bất biến; ô tổng đếm đúng số SKU đó | (chưa có ca) |
| 6 | Hai kiện Thiếu hàng: kiện đầu cần 5, kiện sau cần 2; số có thể bán tăng lên 3 | Hệ thống phân hàng cho kiện | Bỏ qua kiện đầu, giữ cho kiện sau; phần còn lại 1 mới đẩy lên sàn | [D2-01](kiem-thu/ca-theo-so-do.md#d2) |

### 6.7 TH. Trả hàng

> Khoa, [#31](https://github.com/DA-EC-System/Documents/issues/31). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 (phiếu kiểm hàng hoàn), mục 9 (yêu cầu trả), mục 10.1–10.2 (tiền), mục 12 E62, E65–E71; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20; sơ đồ D3 (yêu cầu trả), B3b (phiếu kiểm hàng hoàn). Hiện trạng đối chiếu code ngày 30/10/2026.

Phạm vi: khách trả **sau khi đã nhận hàng**. Sàn quyết định phần lớn; app ghi nhận, xử lý phần hàng về kho và phần tiền.

Giáp ranh với epic khác:
- Khách huỷ đơn trước khi giao (cờ `cancel_requested`, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.3), kiện giao thất bại rồi hoàn về (`returning → returned`, sự kiện `fulfillment.package_returned`): **DH**.
- Phiếu trả NCC, phiếu xuất huỷ sinh ra từ phiếu kiểm hàng hoàn: **NH**, **TK**.
- Khớp quyết toán thật của sàn: **TI**.

Hiện trạng chung:
- FE có đủ màn: danh sách, chi tiết, quét nhận, kiện không khớp, phiếu kiểm hàng hoàn. Tất cả chạy trên mock; mock phiếu kiểm hàng hoàn chưa theo bảng biến động [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 (lúc nhận chưa cộng chờ xử lý, lúc ghi sổ mới cộng phần hỏng và trả NCC vào chờ xử lý).
- BE mới có bảng `sales.return_requests`, `sales.return_request_lines`, loại phiếu `return_inspection` trong `inventory.stock_document_kind`, và cờ `return_requested` trên đơn. **Chưa có route `/returns`, chưa có route phiếu kho.**
- Cờ `return_requested` của BE đang coi yêu cầu `refund_only` là còn mở (`order-views.ts`, chỉ loại `rejected`, `closed`); theo [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 yêu cầu mở chỉ gồm `requested`, `awaiting_return`, `received`.
- Phân hệ tiền đã có hàm ghi sổ cho `sales.return_refunded`, `inventory.return_inspected`, nhưng **chưa module nào phát các sự kiện này**.

**Danh sách**

| Mã | Story | Vai trò | Hiện trạng |
|---|---|---|---|
| US-TH-01 | Nhận yêu cầu trả từ sàn | Hệ thống, Sale | FE có (mock); BE chưa có |
| US-TH-02 | Lập yêu cầu trả cho đơn tạo tay | Sale | (bỏ, ngoài MVP) |
| US-TH-03 | Chấp nhận, từ chối, hoàn tiền không trả hàng | Sale | FE có (mock); BE chưa có |
| US-TH-04 | Ghi nhận sàn phân xử cho khách | Sale | FE có (mock); BE chưa có |
| US-TH-05 | Đóng yêu cầu khi khách không gửi hoặc rút | Sale, Hệ thống | FE có (mock); BE chưa có |
| US-TH-06 | Quét nhận hàng trả | Kho | FE có (mock); BE chưa có |
| US-TH-07 | Xử lý kiện trả không khớp yêu cầu | Kho | FE có (mock); BE chưa có |
| US-TH-08 | Kiểm hàng hoàn và chia hướng xử lý | Kho, CEO | FE có (mock); BE chưa có route phiếu kho |
| US-TH-09 | Tiền của đơn khi có trả hàng | CEO | Hàm ghi sổ có; chưa có nguồn phát sự kiện |

Để sau, nhóm xét lại khi implement (chưa viết story):
- Làm việc với API sàn thật ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20.1, còn là đề xuất 28/10/2026): từ chối yêu cầu sàn theo danh mục lý do và ảnh bắt buộc (`PlatformRejectDialog`), lịch sử trạng thái sàn, báo sàn đã nhận hàng khi quét khớp (`confirmDelivery`).
- ~~Khách gửi trả thành nhiều kiện: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9 cho kiện sau quét thêm vào phiếu nháp, nhưng [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 trả 409 `return_not_awaiting` khi yêu cầu đã `received`.~~ Đã rõ (đổi 11/11/2026): kiện sau kho tăng `scanned` trên phiếu nháp bằng `PUT /inventory/documents/:id` ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20, thao tác `receive`).
- ~~Lập phiếu kiểm hàng hoàn thủ công cho kiện lạ đã bỏ qua ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9): FE chỉ cho lập tay kiểm kê, xuất huỷ, chuyển chờ xử lý; hợp đồng chưa có API.~~ Đã có (đổi 11/11/2026): nhận kiện không khớp sinh phiếu kiểm hàng hoàn nháp ngay (`receiveBack` nguồn `unmatched_parcel`); bỏ qua kiện thì phiếu vẫn mở để kho xử lý ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20).
- Dòng phiếu kiểm hàng hoàn chưa ghép SKU: phần bán lại chỉ ghi sổ được sau khi ghép ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3).
- Phí khi hoàn, trả (phí không được hoàn, ship chiều về) lúc yêu cầu trả đóng ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.1); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 để phí trả hàng ở sổ thu chi (mục 21).
- Khiếu nại ĐVVC hoặc sàn khi hàng về thiếu, sai: story chỉ bật cờ, chưa có luồng khiếu nại.

#### US-TH-01. Nhận yêu cầu trả từ sàn

Là **Sale**, tôi muốn yêu cầu trả của khách trên sàn tự về app và gắn đúng đơn, dòng, kiện, để không phải vào từng Seller Center để theo dõi.

- **Màn hình:** `/sales/returns` (`ReturnListPage`), thẻ trả hàng ở chi tiết đơn (`OrderReturnsCard`)
- **Quyền:** `sales.return.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 9 "Gắn với đơn", E65, E67; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 20 (việc `return.requested`, hạn 2 ngày)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn sàn có kiện `delivered` | Sàn báo yêu cầu trả 1 trong 2 áo | Yêu cầu `requested` gắn dòng áo, số lượng 1, kiện chứa nó; đơn bật cờ "Yêu cầu trả hàng"; sinh việc hạn 2 ngày | (chưa có ca) |
| 2 | Kiện còn `in_transit`, `self_delivering` hoặc `delivery_failed` | Sàn báo yêu cầu trả | Vẫn nhận; kiện nhảy sang `delivered`, bật cờ Cần xử lý | (chưa có ca) |
| 3 | Kiện đang `returning` hoặc `lost` | Sàn báo yêu cầu trả | Kiện giữ nguyên; yêu cầu và đơn bật cờ Cần xử lý | (chưa có ca) |
| 4 | Kiện đã `returned` | Sàn báo yêu cầu trả | Kiện giữ nguyên; yêu cầu bật cờ Cần xử lý; **không** sinh phiếu kiểm hàng hoàn lần nữa | (chưa có ca) |
| 5 | Đơn `processing` có yêu cầu đang mở | Mọi kiện đã dừng | Đơn chưa `completed` | (chưa có ca) |
| 6 | Đơn đã `completed` | Yêu cầu tới muộn (E65) | Gắn vào đơn, chỉ cho phần trong kiện đã giao; đơn giữ `completed`, chỉ bật cờ | (chưa có ca) |

#### US-TH-02. Lập yêu cầu trả cho đơn tạo tay (bỏ, ngoài MVP)

Đơn tạo tay không thuộc MVP (US-DH-17), nên yêu cầu trả chỉ đến từ sàn (US-TH-01).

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
| 5 | Kho | Gọi chấp nhận, từ chối, hoàn tiền | 403 `forbidden` | [D3-01q](kiem-thu/ca-theo-so-do.md#d3)…[D3-03q](kiem-thu/ca-theo-so-do.md#d3) |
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
| 4 | Đơn đã `completed` | Sàn mở lại | Đơn giữ `completed`, chỉ bật cờ | (chưa có ca) |
| 5 | Kho | Gọi | 403 `forbidden` | [D3-04q](kiem-thu/ca-theo-so-do.md#d3), [D3-05q](kiem-thu/ca-theo-so-do.md#d3) |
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
| 5 | Kho | Gọi `no-show` | 403 `forbidden` | [D3-07q](kiem-thu/ca-theo-so-do.md#d3) |

#### US-TH-06. Quét nhận hàng trả

Là **Kho**, tôi muốn quét mã trên kiện hàng trả về, để app tự tìm yêu cầu và mở phiếu kiểm hàng hoàn.

- **Màn hình:** `/sales/returns` (`ReceiveReturnDialog`)
- **Quyền:** `fulfillment.order.process`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3, mục 9

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Yêu cầu `awaiting_return` | Quét mã vận đơn chiều về | `received`; sinh phiếu kiểm hàng hoàn nháp; chờ xử lý tăng theo số quét | [D3-06](kiem-thu/ca-theo-so-do.md#d3) |
| 2 | Mã khớp yêu cầu `received` (phiếu kiểm hàng hoàn còn nháp) | Quét | 409 `return_not_awaiting`; kho quét thêm vào phiếu nháp | (chưa có ca) |
| 2a | Mã khớp yêu cầu `requested`, `rejected`, `refund_only` hoặc `closed` | Quét | Nhận như kiện không khớp (US-TH-07), ghi chú nêu mã và trạng thái yêu cầu (đổi 20/11/2026, commerio-backend#495) | (chưa có ca) |
| 3 | Mã không khớp yêu cầu nào | Quét | Kiện vào chờ xử lý, thành kiện không khớp (US-TH-07) | (chưa có ca) |
| 4 | Admin, Sale | Gọi nhận | 403 `forbidden` | [D3-06q](kiem-thu/ca-theo-so-do.md#d3) |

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

#### US-TH-08. Kiểm hàng hoàn và chia hướng xử lý

Là **Kho**, tôi muốn kiểm từng món hàng trả và chọn bán lại, hỏng hay trả NCC, để tồn có thể bán chỉ tăng với hàng còn bán được.

- **Màn hình:** `/inventory/documents/:docId` (`StockDocPage`, loại `return_inspection`)
- **Quyền:** `inventory.receipt.create`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 7.3 "Phiếu kiểm hàng hoàn", E62, E68

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu nháp, dòng quét 2 | Chia bán lại 1, hỏng 1, không thiếu, ghi sổ | Bán lại → tồn thực +1, chờ xử lý −1; hỏng → sinh phiếu xuất huỷ | [B3b-01](kiem-thu/ca-theo-so-do.md#b3b) |
| 2 | Hàng lỗi sản xuất | Chia trả NCC rồi ghi sổ | Sinh phiếu trả NCC nháp (E68) | (chưa có ca) |
| 3 | Dự kiến 2, quét 1 | Ghi sổ | 409 `shortage_needs_review`; phải gửi duyệt | [B3b-01g](kiem-thu/ca-theo-so-do.md#b3b) |
| 4 | Có phần thiếu | Gửi duyệt | `pending`; bật cờ khiếu nại (E62) | [B3b-02](kiem-thu/ca-theo-so-do.md#b3b) |
| 5 | Không có phần thiếu | Gửi duyệt | 409 `no_shortage` | [B3b-02g](kiem-thu/ca-theo-so-do.md#b3b) |
| 6 | Phiếu `pending` | Chính người lập duyệt hoặc yêu cầu kiểm lại | 409 `second_person_required` | [B3b-03p](kiem-thu/ca-theo-so-do.md#b3b), [B3b-04p](kiem-thu/ca-theo-so-do.md#b3b) |
| 7 | Phiếu `pending` | Người duyệt khác (CEO hoặc Kho khác) duyệt | Đã ghi sổ | [B3b-03](kiem-thu/ca-theo-so-do.md#b3b) |
| 8 | Phiếu `pending` | Người duyệt khác yêu cầu kiểm lại, có lý do | Về `draft` | [B3b-04](kiem-thu/ca-theo-so-do.md#b3b) |
| 9 | Phiếu `pending` | Yêu cầu kiểm lại không lý do | 422 `reason_required` | [B3b-04r](kiem-thu/ca-theo-so-do.md#b3b) |
| 10 | Quét được SKU khác SKU dự kiến | Ghi | Ghi vào dòng SKU thực nhận; dòng dự kiến tính là thiếu; không rõ SKU thì vào hỏng | (chưa có ca) |
| 11 | Phiếu của yêu cầu trả ghi sổ |  | Yêu cầu `received → closed`, `closeResult = inspected` | [D3-08](kiem-thu/ca-theo-so-do.md#d3) |
| 12 | Yêu cầu `received` | Người dùng gọi `close` hoặc thao tác khác | 409 `invalid_transition` | [D3-08x](kiem-thu/ca-theo-so-do.md#d3), [D3-X05](kiem-thu/ca-theo-so-do.md#d3) |
| 13 | Admin, Sale | Ghi sổ, gửi duyệt, duyệt, yêu cầu kiểm lại | 403 `forbidden` | [B3b-01q](kiem-thu/ca-theo-so-do.md#b3b)…[B3b-04q](kiem-thu/ca-theo-so-do.md#b3b) |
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
| 1 | Yêu cầu trả 1 áo giá 200.000 | Sang `refund_only`, hoặc đóng sau kiểm hàng hoàn | Ghi dòng "hoàn tiền khách" −200.000, nhãn Ước tính | `D41-07` (ca tích hợp, test BE) |
| 2 | Kiểm hàng hoàn: bán lại 1 | Ghi sổ | Giá vốn của đơn giảm `min(bán lại, số trả) × giá vốn trên dòng kiện đã giao` (dòng đơn ở nhiều kiện thì bình quân gia quyền) | `D41-07` (ca tích hợp, test BE) |
| 3 | Kiểm hàng hoàn: hỏng 1 | Ghi sổ | Giá vốn của phần hỏng vẫn tính vào đơn | (chưa có ca) |
| 4 | Yêu cầu đóng do khách không gửi hoặc rút |  | Không ghi hoàn tiền | (chưa có ca) |
| 5 | Dòng tiền đã ghi | Có sai | Không sửa dòng cũ; ghi dòng điều chỉnh (T1) | (chưa có ca) |
| 6 | Thực nhận thực tế (sau quyết toán, sau hoàn) của đơn thấp hơn giá thấp nhất (sửa 15/11/2026) | Xem đơn | Cờ "Dưới giá thấp nhất thực tế" | (chưa có ca) |

**Ghi chú:** `finance/service/ledger.ts` có `recordReturnRefunded`, `recordReturnInspected`; chưa module nào phát sự kiện tương ứng. FE `OrderProfitCard` kiểm quyền `finance.ledger.view`, quyền này chưa có trong danh mục ([26-ke-hoach-kiem-thu.md](26-ke-hoach-kiem-thu.md) Q3).

### 6.8 TI. Tiền

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10, 11 và mục 12 các phần Tiền và thuế, Thanh toán và đối soát, Phiên bản cấu hình tiền; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21; sơ đồ [so-do-vong-doi/dong-tien.html](so-do-vong-doi/dong-tien.html), [thanh-toan.html](so-do-vong-doi/thanh-toan.html), [doi-soat.html](so-do-vong-doi/doi-soat.html), [phien-ban-cau-hinh.html](so-do-vong-doi/phien-ban-cau-hinh.html).
>
> **Sổ thu chi giống thẻ kho**: mỗi khoản là một dòng có loại khoản, nguồn (kiện, yêu cầu trả, phiếu trả NCC, lần quyết toán), cờ ước tính hay thực tế. Không sửa dòng đã ghi; sai thì ghi dòng `adjustment` kèm lý do. Doanh thu ghi theo giá bán, từng loại phí ghi riêng, không ghi thẳng số thực nhận. App **ước tính** trước theo cấu hình phí của gian hàng; **sàn là nguồn sự thật cho số đã trừ**, quyết toán về thì dòng thực tế thay dòng ước tính. Trạng thái thanh toán của đơn tách khỏi trạng thái đơn: đơn đã Hoàn thành vẫn nhận quyết toán.
>
> Mức phí, thuế suất, ngưỡng trong tiêu chí chỉ là ví dụ. Trong app chúng là cấu hình có phiên bản của từng công ty, CEO duyệt. Ca của D4.2 (trạng thái thanh toán) và D4.4 (phiên bản cấu hình) sinh từ bảng chuyển của BE, ở mục D42, D44 của [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md). D4.1 (sổ thu chi) và D4.3 (đối soát) không có máy trạng thái; mã `D41-nn`, `D43-nn` là ca API viết thẳng trong test BE. Tiêu chí không ứng với mũi tên hay ca API nào giữ `(chưa có ca)`, lý do ở mục 8.5.

#### US-TI-01. Ghi sổ thu chi ước tính khi kiện giao xong

Là **Hệ thống**, tôi muốn ghi các khoản tiền ước tính của đơn ngay khi kiện giao xong, để CEO thấy lãi của đơn trước khi sàn quyết toán.

- **Màn hình:** `/finance/ledger` (tab Dòng sổ), `/sales/orders/:id` (thẻ Lãi theo đơn)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10 (T1, T2, T4), 10.1, 10.4 (Cách app chọn quy tắc)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada; gian hàng có cấu hình phí đang áp dụng; dòng đơn 200.000đ sau voucher shop | Kiện sang Đã giao | Ghi các dòng ước tính: doanh thu 200.000đ, sàn trợ giá, ship, từng loại phí bắt buộc và tuỳ chọn; mỗi dòng lưu mã phiên bản cấu hình đã dùng | (chưa có ca) |
| 2 | Dòng 1 | Mở sổ | Không có dòng "thực nhận"; thực nhận là tổng các dòng | (chưa có ca) |
| 3 | Công ty là hộ kinh doanh | Kiện sang Đã giao | Thêm dòng thuế sàn khấu trừ ước tính theo loại hình thuế đang áp dụng tại ngày giao | (chưa có ca) |
| 4 | Kiện đã bàn giao, giá vốn lưu trên dòng kiện | Kiện sang Đã giao | Ghi dòng giá vốn theo giá vốn trên dòng kiện; dòng này không cộng vào thực nhận | `D41-04` (ca tích hợp, test BE) |
| 5 | Đơn huỷ khi chưa kiện nào bàn giao | Huỷ | Không có dòng nào | (chưa có ca) |
| 6 | Sàn báo kiện giao xong hai lần | Áp cập nhật | Chỉ một bộ dòng | `D41-04` (ca tích hợp, test BE) |
| 7 | Kiện bàn giao trước thời điểm bắt đầu lấy đơn, không có giá vốn | Xem lãi của đơn | Báo thiếu giá vốn; lãi gộp thiếu phần đó | `D41-05` (ca tích hợp, test BE), `D41-05b` (ca tích hợp, test BE) |
| 8 | Cấu hình phí đổi sau khi đơn đã ghi | Mở đơn cũ | Dòng cũ giữ phiên bản cũ, không tính lại | (chưa có ca) |

#### US-TI-02. Ghi sổ khi hoàn, trả, thất lạc

Là **Hệ thống**, tôi muốn ghi đúng các khoản khi kiện hoàn, khách trả hoặc kiện thất lạc được bồi thường, để lãi của đơn phản ánh cả phần mất.

- **Màn hình:** `/finance/ledger`, `/sales/orders/:id`
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.1 (Đơn huỷ, hoàn, trả), 7.1 (Giá vốn), mục 12 (E123, E124, E125, E144)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kiện sang Đã hoàn về kho | Hệ thống ghi | Không có doanh thu cho kiện đó; ghi phí khi hoàn ước tính theo cấu hình "phí khi hoàn" của gian hàng | `D41-06` (ca tích hợp, test BE) |
| 2 | Yêu cầu trả sang hoàn tiền khách | Hệ thống ghi | Dòng hoàn tiền khách | `D41-07` (ca tích hợp, test BE) |
| 3 | Hàng trả kiểm xong, phần bán lại 1 | Phiếu kiểm hàng hoàn ghi sổ | Dòng giảm giá vốn cho 1 món đó | `D41-07` (ca tích hợp, test BE) |
| 4 | Hàng trả về hỏng, đi xuất huỷ | Ghi sổ | Giá vốn vẫn tính vào đơn; đơn lỗ hiện trên báo cáo | (chưa có ca) |
| 5 | Sàn duyệt bồi thường kiện Thất lạc | Hệ thống ghi | Dòng bồi thường thực tế gắn kiện; không có dòng ước tính trước nên không tính là lệch | (chưa có ca) |

#### US-TI-03. Xem sổ thu chi

Là **Admin**, tôi muốn xem mọi khoản tiền theo đơn và gian hàng, biết khoản nào là ước tính, thực tế hay đã bị thay, để biết tiền đang ở sàn bao nhiêu và đã về ngân hàng bao nhiêu.

- **Màn hình:** `/finance/ledger` (tab Dòng sổ)
- **Quyền:** xem khi có một trong các quyền `finance.config.*`, `finance.settlement.*`, `finance.invoice.view` (CEO, Admin); dòng giá vốn chỉ hiện khi có `inventory.cost.view` (CEO)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10 (T1, T3), 10.3; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.0, 21.1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Sổ có dòng ước tính, thực tế và dòng ước tính đã bị thay | Lọc Ước tính, Thực tế, Đã thay | Chỉ hiện đúng loại; dòng đã thay hiện dòng thực tế thay nó | (chưa có ca) |
| 2 | | Lọc theo gian hàng, đơn, loại khoản, khoảng ngày | Danh sách và ô tổng theo lọc | `D41-01` (ca API, test BE) |
| 3 | | Xem ô tổng | Hiện phải thu sàn, số dư shop trên sàn, đã rút về ngân hàng, tiền sẽ ra | `D41-01` (ca API, test BE) |
| 4 | | Tìm thao tác sửa hoặc xoá dòng | Không có | (chưa có ca) |
| 5 | Đăng nhập Admin | Mở sổ | Không thấy dòng giá vốn | (chưa có ca) |
| 6 | Đăng nhập Sale hoặc Kho | Mở `/finance/ledger` | Không thấy menu; API 403 `forbidden` | (chưa có ca) |

#### US-TI-04. Xem lãi theo đơn

Là **CEO**, tôi muốn xem thực nhận và lãi của từng đơn, để biết đơn nào thật sự có lãi sau phí sàn.

- **Màn hình:** `/finance/ledger?tab=profit` (tab Lãi theo đơn), `/sales/orders/:id` (thẻ Lãi theo đơn)
- **Quyền:** như US-TI-03; giá vốn và lãi gộp cần `inventory.cost.view`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.2, 10.4, mục 12 (E127, E131, E132)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn 2 kiện, mới 1 kiện giao xong | Mở lãi theo đơn | Chỉ tính phần đã giao: thực nhận, giá vốn, lãi gộp; nhãn Ước tính | (chưa có ca) |
| 2 | Đơn đã quyết toán | Mở lãi theo đơn | Bỏ nhãn Ước tính, số theo dòng thực tế | (chưa có ca) |
| 3 | Công ty là doanh nghiệp, GTGT 10%, giá bán 110.000đ | Tính lãi | Doanh thu thuần 100.000đ | (chưa có ca) |
| 4 | Đơn có hoa hồng affiliate | Mở lãi theo đơn | Hoa hồng là một dòng phí riêng, không trừ thẳng vào doanh thu | (chưa có ca) |
| 5 | Thực nhận thực tế (sau quyết toán) của đơn thấp hơn giá thấp nhất (giá vốn × (1 + lãi tối thiểu)) | Quyết toán về | Đơn mang cờ Dưới giá thấp nhất thực tế | (chưa có ca) |
| 6 | Đăng nhập Admin | Mở lãi theo đơn | Thấy thực nhận, không thấy giá vốn và lãi gộp | (chưa có ca) |

**Ghi chú:** không tính quảng cáo vào lãi (quảng cáo: không làm, mục 7).

#### US-TI-05. Theo dõi trạng thái thanh toán của đơn

Là **Hệ thống**, tôi muốn giữ cho mỗi đơn một trạng thái thanh toán riêng, đổi theo kiện giao và quyết toán của sàn, để Admin biết đơn nào sàn chưa trả hoặc trả lệch.

- **Màn hình:** `/sales/orders` (cờ lệch quyết toán), `/sales/orders/:id`, `/finance/settlements?tab=discrepancies`
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.3 (bảng trạng thái, Chuyển trạng thái), mục 12 (E122, E138, E139); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn chưa kiện nào giao | | Chưa phát sinh | (chưa có ca) |
| 2 | Đơn Chưa phát sinh | Kiện đầu tiên giao xong | Chờ sàn thanh toán | [D42-01](kiem-thu/ca-theo-so-do.md#d42) |
| 3 | Mức lệch cho phép 1.000đ hoặc 1%; ước tính 180.000đ | Sàn quyết toán 179.500đ | Đã đối soát khớp; số thật thay số ước tính | [D42-02](kiem-thu/ca-theo-so-do.md#d42) |
| 4 | Như dòng 3 | Sàn quyết toán 175.000đ | Chênh lệch; đơn mang cờ lệch quyết toán | [D42-03](kiem-thu/ca-theo-so-do.md#d42) |
| 5 | Đơn Hoàn thành, Chờ sàn thanh toán | Quyết toán về | Trạng thái đơn giữ Hoàn thành; chỉ trạng thái thanh toán đổi | (chưa có ca) |
| 6 | Đơn huỷ khi chưa bàn giao (Chưa phát sinh) | Sàn vẫn thu hoặc trả tiền cho đơn | Sang Chênh lệch | [D42-05](kiem-thu/ca-theo-so-do.md#d42) |
| 7 | Quyết toán về khi app chưa thấy kiện giao xong | Lần quyết toán chạy | Ghi dòng thực tế, kéo lại trạng thái kiện; xét Đã đối soát khớp hay Chênh lệch sau khi kiện giao xong | (chưa có ca) |
| 8 | | Người dùng gọi thẳng thao tác của hệ thống | 409 `invalid_transition` | [D42-01x](kiem-thu/ca-theo-so-do.md#d42), [D42-02x](kiem-thu/ca-theo-so-do.md#d42), [D42-03x](kiem-thu/ca-theo-so-do.md#d42), [D42-04x](kiem-thu/ca-theo-so-do.md#d42), [D42-05x](kiem-thu/ca-theo-so-do.md#d42), [D42-07x](kiem-thu/ca-theo-so-do.md#d42) |

#### US-TI-06. Kéo quyết toán từ sàn

Là **Admin**, tôi muốn kéo bảng kê quyết toán của gian hàng (ngoài lượt kéo định kỳ của hệ thống), để số thật thay số ước tính và chỗ lệch hiện ra.

- **Màn hình:** `/finance/settlements` (tab Bảng kê, nút kéo bảng kê), `/finance/settlements/:id`
- **Quyền:** `finance.settlement.resolve` (CEO, Admin)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.3 (Quy tắc), mục 12 (E126, E130, E135, E140, E141, E142, E143); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.3; [tich-hop-san/README.md](tich-hop-san/README.md) mục Checklist thêm sàn, bước 2 (Quyết toán)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Lazada, gian hàng Hoạt động, có đơn đã giao | Admin bấm kéo bảng kê | 202, lần chạy ở Đang chạy; xong thì mỗi giao dịch thành dòng thực tế theo từng loại phí, dòng ước tính được đánh dấu Đã thay | `D43-01`; `finance/finance/settlement-runs.test.ts` (khớp) |
| 2 | Sàn trả một khoản có mã phí app chưa ánh xạ được | Lần chạy ghi | Ghi dòng `adjustment` kèm mã và tên khoản gốc của sàn, không bỏ khoản đó; khoản này tính vào lệch của đơn | `D43-08` (ca API, test BE) |
| 3 | Lần chạy trước đã ghi | Kéo lại cùng kỳ | Bỏ trùng theo (gian hàng, mã giao dịch sàn); lần chạy hiện số dòng bỏ | `D43-03`; `finance/finance/settlement-runs.test.ts` (khoá chống trùng) |
| 4 | Gian hàng đang có lần chạy | Kéo tiếp | 409 `settlement_running` | `D43-05`; `finance/finance/settlement-runs.test.ts` (gọi sàn lỗi) |
| 5 | Lần chạy lỗi giữa chừng | | Lần chạy Thất bại kèm lỗi; mốc kéo không tiến; chạy lại an toàn | `D43-04`, `D43-05`, `D43-06` (ca API, test BE) |
| 6 | Giao dịch của đơn không có trong app (đơn trước khi kết nối) | Lần chạy ghi | Dòng của gian hàng, cờ Không rõ đơn | `D43-03` (ca API, test BE) |
| 7 | Sàn phạt hoặc trừ khoản không gắn đơn vào số dư | Lần chạy ghi | Dòng của gian hàng, không gắn đơn | `D43-10` (ca API, test BE) |
| 8 | Sàn trừ thuế khác số app ước tính | Lần chạy ghi | Số sàn trừ là số thật; đơn mang cờ Lệch thuế | `finance/finance/settlement-runs.test.ts` (E135) |
| 9 | Số dư sàn báo khác số dư trong sổ | Lần chạy xong | Lần chạy hiện lệch ví; gian hàng mang cờ lệch ví | `finance/finance/settlement-runs.test.ts` (rút tiền, số dư ví lệch); cờ trên gian hàng: `D43-11` |
| 10 | Gian hàng đã ngắt, còn đơn chờ quyết toán | Admin nhập tệp báo cáo của sàn | MVP chưa làm: 422 `file_import_unsupported` | `D43-01` (ca API, test BE) |
| 11 | Đăng nhập Sale hoặc Kho | Kéo bảng kê | 403 `forbidden` | `D43-10` (ca API, test BE) |

**Ghi chú:** ánh xạ mã phí của Lazada sang loại khoản phải tra tài liệu chính thức, nhóm Finance của [Lazada API Reference](https://open.lazada.com/apps/doc/api); Shopee ở nhóm [v2.payment](https://open.shopee.com/documents/v2/v2.payment.get_escrow_detail), TikTok Shop ở [12-tiktok-shop-api-theo-feature.md](12-tiktok-shop-api-theo-feature.md) mục 7. Cờ lệch ví trên gian hàng (dòng 9) theo lần chạy xong gần nhất có số dư sàn báo: bật khi lần đó lệch ví, tắt khi một lần chạy xong sau hết lệch; lần sàn không trả kỳ quyết toán không đổi cờ ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.3).

#### US-TI-07. Chấp nhận khoản lệch quyết toán

Là **Admin**, tôi muốn xem các đơn lệch, tìm nguyên nhân rồi chốt kèm lý do, để đơn lệch không treo mãi; lệch lớn thì CEO duyệt trước.

- **Màn hình:** `/finance/settlements?tab=discrepancies` (tab Chênh lệch), `/sales/orders/:id`
- **Quyền:** `finance.settlement.resolve` (CEO, Admin), bắt buộc lý do; người chốt khác người soạn cấu hình phí đang áp dụng của gian hàng; lệch vượt mức lệch tối đa được tự chấp nhận cần `finance.settlement.approve` (CEO) duyệt trước
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.3, 11, mục 12 (E146); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn Chênh lệch 5.000đ; mức lệch tối đa được tự chấp nhận 50.000đ | Admin chốt kèm lý do | Đã xử lý chênh lệch; lưu người, lúc, lý do | [D42-06](kiem-thu/ca-theo-so-do.md#d42) |
| 2 | Đơn Chênh lệch | Chốt không ghi lý do | 422 `reason_required` | [D42-06r](kiem-thu/ca-theo-so-do.md#d42) |
| 3 | Admin là người soạn cấu hình phí đang áp dụng của gian hàng | Admin chốt | 409 `second_person_required` | [D42-06p](kiem-thu/ca-theo-so-do.md#d42) |
| 4 | Lệch 80.000đ, vượt mức lệch tối đa được tự chấp nhận, CEO chưa duyệt | Admin chốt | 409 `ceo_approval_required` | `finance/finance/settlement-runs.test.ts` (lệch quá ngưỡng) |
| 5 | Dòng 4 | CEO bấm duyệt, sau đó Admin chốt | Đã xử lý chênh lệch; lưu cả người duyệt | `finance/finance/settlement-runs.test.ts` (lệch quá ngưỡng) |
| 6 | Lệch vượt hạn mức | CEO tự chốt | Được, không cần bước duyệt; CEO là người soạn cấu hình phí thì ghi nhãn tự duyệt | `D42-06s` (`finance/finance/settlement-runs.test.ts`) |
| 7 | Lệch trong hạn mức | CEO bấm duyệt | 409 `approval_not_needed` | `finance/finance/settlement-runs.test.ts` (lệch trong hạn mức) |
| 8 | Đăng nhập Sale hoặc Kho | Chốt | 403 `forbidden` | [D42-06q](kiem-thu/ca-theo-so-do.md#d42) |

**Ghi chú:** hai số khác nhau: **mức lệch cho phép** quyết định đơn sang Chênh lệch hay Đã đối soát khớp; **mức lệch tối đa được tự chấp nhận** quyết định Admin tự chốt được hay cần CEO duyệt. Cả hai nằm trong phiên bản cấu hình mức lệch cho phép (US-TI-11).

#### US-TI-08. Ghi điều chỉnh muộn của sàn

Là **Hệ thống**, tôi muốn ghi khoản sàn điều chỉnh sau khi đơn đã quyết toán hoặc đã chấp nhận khoản lệch, để lệch mới không bị bỏ sót.

- **Màn hình:** `/sales/orders/:id`, `/finance/settlements?tab=discrepancies`
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.3 (Chuyển trạng thái), mục 12 (E136, E137, E144)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn Đã đối soát khớp | Sàn điều chỉnh, lệch luỹ kế vẫn trong ngưỡng | Ghi dòng điều chỉnh; giữ Đã đối soát khớp | `D43-09` (ca API, test BE) |
| 2 | Đơn Đã đối soát khớp | Lệch luỹ kế vượt ngưỡng | Sang Chênh lệch | [D42-04](kiem-thu/ca-theo-so-do.md#d42) |
| 3 | Đơn Đã xử lý chênh lệch | Điều chỉnh mới, lệch tính từ lần chốt vượt ngưỡng | Sang Chênh lệch | [D42-07](kiem-thu/ca-theo-so-do.md#d42) |
| 4 | Đơn Đã đối soát khớp, kiện thất lạc | Bồi thường về | Ghi dòng thực tế, không tính là lệch | `D43-09` (ca API, test BE) |
| 5 | | Mọi điều chỉnh | Dòng cũ giữ nguyên, chỉ thêm dòng mới | `shared/rls-coverage.test.ts` (`ledger_entries` không UPDATE, DELETE) |

#### US-TI-09. Khớp tiền về ngân hàng

Là **Admin**, tôi muốn khớp từng lần rút tiền từ ví sàn, tiền NCC hoàn và tiền bồi thường với dòng trên sao kê ngân hàng, để biết tiền nào đã thật sự về.

- **Màn hình:** dự kiến
- **Quyền:** `finance.settlement.resolve` (CEO, Admin)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.3 (Rút tiền), mục 12 (E145); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Dòng rút tiền thực tế chưa khớp | Admin nhập mã giao dịch trên sao kê | Dòng hiện Đã khớp, lưu người, lúc | (chưa có ca) |
| 2 | Dòng đã khớp | Khớp lần hai | 409 `already_matched` | (chưa có ca) |
| 3 | Dòng ước tính, hoặc loại khác rút tiền, NCC hoàn, bồi thường | Khớp | 422 `not_bank_matchable` | (chưa có ca) |
| 4 | Lần rút không thấy trên sao kê | Xem danh sách chưa khớp | Dòng vẫn nằm ở chưa khớp; Admin tìm lại sao kê hoặc hỏi sàn | `D43-02` (ca API, test BE) |
| 5 | Đăng nhập Sale hoặc Kho | Khớp | 403 `forbidden` | (chưa có ca) |

#### US-TI-10. (bỏ, ngoài MVP) Ghi khoản không gắn đơn

Bỏ ngày 30/10/2026: ghi tay chi vận hành, tiền trả NCC không có trong danh sách chức năng MVP ([so-do-vong-doi/chuc-nang-vong-doi.html](so-do-vong-doi/chuc-nang-vong-doi.html) nhóm D4). Giữ mã, không dùng lại.

#### US-TI-11. Soạn và chạy thử phiên bản cấu hình phí, thuế, ngưỡng

Là **Admin**, tôi muốn soạn phiên bản mới cho cấu hình phí của gian hàng, biên lãi tối thiểu, loại hình thuế, quy tắc thuế hoặc mức lệch cho phép, chạy thử để thấy ảnh hưởng rồi mới gửi CEO duyệt, để sàn đổi phí hay luật đổi thuế thì đổi cấu hình, không sửa code.

- **Màn hình:** dự kiến
- **Quyền:** `finance.config.manage` (CEO, Admin)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10 (T5), 10.4 (Vòng đời một phiên bản cấu hình tiền), 6.2, mục 12 (E121, E147, E149, E151); [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.4

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Sàn tăng phí giao dịch từ 5% lên 6% | Admin tạo phiên bản phí mới cho gian hàng, hiệu lực 01/12 | Phiên bản Nháp; phiên bản đang áp dụng không đổi | (chưa có ca) |
| 2 | Phiên bản Nháp | Bấm "Chạy thử" | Hiện tổng phí % mới từng gian hàng, số listing đổi giá, số listing rơi dưới giá thấp nhất, lãi gộp 30 ngày gần nhất hiện tại và nếu áp bản mới; không ghi sổ | (chưa có ca) |
| 3 | Nháp chưa chạy thử | Gửi duyệt | 422 `dry_run_required` | [D44-01](kiem-thu/ca-theo-so-do.md#d44) |
| 4 | Nháp đã chạy thử | Gửi duyệt | Chờ duyệt, khoá sửa, kèm kết quả chạy thử lần cuối; CEO nhận nhắc việc | [D44-01](kiem-thu/ca-theo-so-do.md#d44) |
| 5 | Phiên bản đã duyệt | Sửa | Không sửa được; tạo phiên bản mới | (chưa có ca) |
| 6 | Đã có phiên bản cùng gian hàng, cùng loại, cùng ngày hiệu lực | Tạo bản thường thứ hai | 409 `config_overlap`; bản sửa lỗi ghi rõ thay bản nào thì được | `D44-O` (ca API, test BE) |
| 7 | Phiên bản Chưa có hiệu lực, luật lại đổi | Admin huỷ | Đã huỷ; đã tới ngày hiệu lực thì 409 `config_already_effective` | [D44-07](kiem-thu/ca-theo-so-do.md#d44), [D44-07g](kiem-thu/ca-theo-so-do.md#d44) |
| 8 | Đăng nhập Sale hoặc Kho | Soạn, chạy thử | 403 `forbidden` | [D44-01q](kiem-thu/ca-theo-so-do.md#d44) |

**Ghi chú:** chạy thử chưa trả số listing đổi giá và rơi dưới giá thấp nhất tới khi listing có giá theo sàn ([commerio-backend#104](https://github.com/DA-EC-System/commerio-backend/issues/104)).

#### US-TI-12. Duyệt phiên bản cấu hình

Là **CEO**, tôi muốn duyệt, trả về hoặc từ chối phiên bản cấu hình kèm kết quả chạy thử, để không ai hạ phí trên giấy để lọt giá thấp.

- **Màn hình:** như US-TI-11
- **Quyền:** `finance.config.approve` (CEO); người duyệt khác người soạn, trừ ngoại lệ tự duyệt ở mục 3
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.4 (Vòng đời một phiên bản cấu hình tiền), 6.2, mục 12 (E18, E150, E152, E153)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiên bản Chờ duyệt do Admin soạn, ngày hiệu lực ở tương lai | CEO duyệt | Chưa có hiệu lực | [D44-03](kiem-thu/ca-theo-so-do.md#d44) |
| 2 | Ngày hiệu lực đã qua | CEO duyệt | Sang thẳng Đang áp dụng; ghi dòng điều chỉnh cho giao dịch từ ngày hiệu lực tới hôm nay | (chưa có ca) |
| 3 | Phiên bản Chờ duyệt | CEO trả về hoặc từ chối kèm lý do | Về Nháp, hoặc Đã từ chối | [D44-02](kiem-thu/ca-theo-so-do.md#d44), [D44-04](kiem-thu/ca-theo-so-do.md#d44) |
| 4 | Phiên bản Chờ duyệt | Trả về hoặc từ chối không ghi lý do | 422 `reason_required` | [D44-02r](kiem-thu/ca-theo-so-do.md#d44), [D44-04r](kiem-thu/ca-theo-so-do.md#d44) |
| 5 | Kết quả chạy thử có listing rơi dưới giá thấp nhất | CEO duyệt | Vẫn duyệt được; các listing đó vào danh sách giá chờ xác nhận, kèm cờ Dưới giá thấp nhất | (chưa có ca) |
| 6 | Phiên bản do CEO tự soạn | CEO duyệt | Được; nhật ký gắn nhãn tự duyệt | [D44-03s](kiem-thu/ca-theo-so-do.md#d44) |
| 7 | Phiên bản do Admin soạn | Chính Admin đó duyệt | Không thấy nút; API 403 `forbidden` (Admin không có quyền duyệt) | [D44-03q](kiem-thu/ca-theo-so-do.md#d44) |
| 8 | Đăng nhập Sale hoặc Kho | Duyệt | 403 `forbidden` | [D44-03q](kiem-thu/ca-theo-so-do.md#d44) |

**Ghi chú:** chốt 30/10/2026: CEO tự soạn thì tự duyệt được như mọi chứng từ khác (mục 3), khớp [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.4 (`selfApproved`). [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.4 và E152 đã sửa theo.

#### US-TI-13. Phiên bản cấu hình tự có hiệu lực

Là **Hệ thống**, tôi muốn kích hoạt phiên bản đúng ngày hiệu lực và cho bản cũ hết hiệu lực, để giá và sổ thu chi dùng đúng cấu hình theo ngày phát sinh.

- **Màn hình:** như US-TI-11; `/channel/shops/:id` (giá chờ xác nhận)
- **Quyền:** bước của hệ thống
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.4 (Quy trình khi có luật mới, Trường hợp đặc biệt), 6.5, mục 12 (E129, E134, E148); US-GH-09

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiên bản phí Chưa có hiệu lực từ 01/12 | Tới 01/12 | Bản mới Đang áp dụng; bản cũ Đã thay thế nhưng vẫn dùng cho giao dịch trước 01/12 | [D44-08](kiem-thu/ca-theo-so-do.md#d44), [D44-09](kiem-thu/ca-theo-so-do.md#d44) |
| 2 | Dòng 1 | Bản mới có hiệu lực | Giá niêm yết các listing của gian hàng tính lại thành giá chờ xác nhận; Admin xác nhận mới đẩy | (chưa có ca) |
| 3 | Kiện giao 30/11, quyết toán về 03/12 | Ghi sổ | Dòng ước tính và dòng thuế dùng phiên bản theo ngày giao 30/11 | (chưa có ca) |
| 4 | Phiên bản sửa lỗi hoặc luật hồi tố từ 01/11 | Có hiệu lực | Ghi dòng điều chỉnh cho mọi đơn từ 01/11, mỗi dòng ghi lý do; không sửa dòng cũ | (chưa có ca) |
| 5 | | Người dùng gọi thẳng thao tác kích hoạt | 409 `invalid_transition` | [D44-08x](kiem-thu/ca-theo-so-do.md#d44) |

**Ghi chú:** chốt 02/11/2026: trạng thái Hết hiệu lực là `superseded`, Chờ duyệt là `pending_approval`, ở cả [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.4 và [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.4. BE đã đổi ở commerio-backend#230.

#### US-TI-14. Đặt loại hình thuế và theo dõi mốc doanh thu

Là **CEO**, tôi muốn khai loại hình thuế của công ty và được báo khi doanh thu năm sắp vượt mốc, để số thuế ước tính đúng và kịp đổi loại hình.

- **Màn hình:** `/finance/ledger` (khung cảnh báo thuế); soạn loại hình thuế như US-TI-11
- **Quyền:** soạn `finance.config.manage`, duyệt `finance.config.approve`; xem cảnh báo như US-TI-03
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.4 (bảng loại hình, Khi chính sách thuế đổi), mục 12 (E128, E129, E131, E133, E135)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Công ty là hộ kinh doanh, sàn khấu trừ 1,5% | Kiện giao xong | Có dòng thuế sàn khấu trừ ước tính; bộ lọc giá cộng phần thuế vào tổng phí % | (chưa có ca) |
| 2 | Công ty là doanh nghiệp | Kiện giao xong | Không có dòng thuế khấu trừ; doanh thu trong lãi đã bỏ GTGT đầu ra | (chưa có ca) |
| 3 | Mốc 500 triệu; doanh thu luỹ kế năm 460 triệu | Mở sổ thu chi | Cảnh báo sắp vượt mốc (từ 90%); app không tự đổi loại hình | (chưa có ca) |
| 4 | Hộ kinh doanh lên doanh nghiệp từ 01/01 | CEO duyệt phiên bản loại hình mới | Từ 01/01 tính theo loại mới; đơn trước đó giữ cách cũ; giá mới chờ xác nhận | (chưa có ca) |
| 5 | Luật mới cần kiểu tính chưa có trong danh sách | Soạn quy tắc thuế | Không chọn được kiểu tính đó; phải thêm vào code | (chưa có ca) |
| 6 | | Tìm chức năng khai thuế | Không có; app chỉ cung cấp số liệu và chứng từ | (chưa có ca) |

**Ghi chú:** bậc và thuế suất của quy tắc thuế chờ GVHD trả lời câu hỏi thuế ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.4, [19-mo-hinh-du-lieu.md](19-mo-hinh-du-lieu.md) mục 7). Tỷ lệ trong tiêu chí là ví dụ theo văn bản tới 10/2026.

#### US-TI-15. Xuất chứng từ sang phần mềm kế toán

Là **Admin**, tôi muốn xuất sổ thu chi của một kỳ ra tệp theo mẫu nhập của phần mềm kế toán, để kế toán không phải nhập tay từng đơn sàn.

- **Màn hình:** `/finance/ledger` (nút Xuất chứng từ kiểu MISA)
- **Quyền:** `report.dashboard.export` (CEO, Admin)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.5; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Kỳ tháng 11 có đơn đã giao, phí sàn, tiền về; công ty là doanh nghiệp, đã có bản Tài khoản kế toán | Admin xuất | Tệp `.xlsx` theo mẫu nhập "Chứng từ nghiệp vụ khác" của MISA AMIS; mỗi gian hàng là một đối tượng công nợ, có sheet Danh mục đối tượng; TK Nợ, TK Có theo bản Tài khoản kế toán | (chưa có ca) |
| 2 | | Mở tệp bằng Excel | Tiếng Việt hiện đúng, số tiền đúng định dạng | (chưa có ca) |
| 3 | Đăng nhập Sale hoặc Kho | Xuất | 403 `forbidden` | (chưa có ca) |

**Ghi chú:** số hiệu tài khoản là cấu hình `account_map` ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.4); chỉ xuất dòng thực tế và giá vốn, doanh thu vào MISA ở ngày quyết toán; tệp Excel thay CSV vì MISA chỉ nhập Excel (Thành chốt 24/11/2026). Hộ kinh doanh, cá nhân nhận 409 `export_not_supported`; mẫu sổ đơn giản cho hộ kinh doanh chưa chốt. AMIS Kế toán có sẵn kết nối Lazada, TikTok Shop; tệp này phục vụ chi tiết phí, quyết toán và bản MISA SME.

#### US-TI-16. Xem dự báo dòng tiền

Là **CEO**, tôi muốn thấy tiền sẽ về theo ngày và tiền sẽ ra, để quyết định có nhập thêm hàng được không.

- **Màn hình:** `/finance/ledger` (ô Tiền sẽ ra); tiền sẽ về theo ngày chưa có màn
- **Quyền:** như US-TI-03
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 10.6

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đơn Chờ sàn thanh toán giao 05/11; hạn trả hàng 7 ngày, chu kỳ quyết toán 7 ngày | Mở dự báo | Thực nhận ước tính của đơn rơi vào ngày 19/11 | (chưa có ca) |
| 2 | Đề nghị nhập đã duyệt, tổng 10.000.000đ | Mở dự báo | Tiền sẽ ra gồm 10.000.000đ | (chưa có ca) |
| 3 | Gợi ý nhập lại đang có | Mở gợi ý | Hiện số tiền dự kiến còn lại sau khi nhập; chỉ tham khảo, không chặn | (chưa có ca) |

**Ghi chú:** [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 21.1 mới có tổng tiền sẽ ra (`committedPurchase`), chưa có API tiền sẽ về theo ngày.

## 7. Ngoài phạm vi giai đoạn này

Không viết story cho các phần dưới đây. Report để chúng ở mục Hướng phát triển.

- Hộp thư chung và tạo đơn từ hội thoại.
- Thanh toán qua mã QR hoặc link: VNPay, MoMo, ZaloPay, VietQR. Code cổng thanh toán còn trong repo nhưng không thuộc luồng MVP.
- Trợ lý AI cho người bán. Riêng nhập sản phẩm từ file bằng AI ([commerio-backend#121](https://github.com/DA-EC-System/commerio-backend/issues/121)) vẫn thuộc MVP, viết trong epic SP.
- Các phần [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 13 để sau MVP: nhiều kho, combo trừ tồn theo thành phần, lô và hạn dùng, tồn đệm theo sàn, kiểm hàng mù.
- Đơn bán ngoài sàn (tại chỗ, qua mạng xã hội): tạo đơn tay, tự giao, thu COD (chốt 30/10/2026).
- Không làm (chốt 08/12/2026), Report ghi ở mục Ngoài phạm vi: hoá đơn điện tử, quảng cáo, xác thực hai lớp (TOTP). Backend chỉ có token mục đích `mfa`, chưa có TOTP; FE không có màn nào.

Trả hàng (D3) và dòng tiền, đối soát (D4) **thuộc MVP** theo quyết định 26/10/2026, nên có epic TH và TI. Tách kiện trong app trước ghi ngoài MVP, nay **thuộc MVP** (chốt 30/10/2026, US-DH-19).

## 8. Kết quả rà

> Khoa, [#32](https://github.com/DA-EC-System/Documents/issues/32). Rà ngày 31/10/2026 trên file này, FE `main` (`c82300b`, `src/router/index.tsx`), [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md) và [kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md).

| Epic | Story | Tiêu chí | Có ca | Chưa có ca |
|---|---:|---:|---:|---:|
| CT | 11 | 43 | 36 | 7 |
| SP | 8 | 45 | 11 | 34 |
| GH | 13 | 72 | 32 | 40 |
| DH | 18 | 87 | 35 | 52 |
| NH | 16 | 102 | 65 | 37 |
| TK | 11 | 72 | 30 | 42 |
| TH | 8 | 58 | 31 | 27 |
| TI | 15 | 95 | 27 | 68 |
| **Cộng** | **100** | **574** | **267** | **307** |

Story đã bỏ (5 story) không tính. Ô Ca của CT trỏ tới test tích hợp BE, các epic khác trỏ tới mã ca của sơ đồ.

### 8.1 Màn FE và story

Mọi route FE thuộc ít nhất một story, trừ các route dưới đây.

| Route FE | Lý do không có story |
|---|---|
| `/pricing`, `/pricing/:pricelistId` | Bảng giá không dùng trong MVP (ghi chú US-GH-09) |
| `/sales/orders/new`, `/sales/customers`, `/sales/customers/:customerId` | Đơn bán ngoài sàn, ngoài MVP (mục 7) |
| `/finance/documents`, `/finance/invoices/:id`, `/finance/receipts/:id`, `/finance/payment-vouchers/:id`, `/finance/cod`, `/finance/refunds`, `/finance/unmatched` | Chứng từ thu chi và COD của đơn ngoài sàn, ngoài MVP. Tiền của MVP nằm ở `/finance/ledger` và `/finance/settlements` |
| `/payment/transactions`, `/settings/payment-gateways` | Cổng thanh toán, ngoài MVP (mục 7) |
| `/reports` | Ngoài MVP. Số liệu cần trong MVP nằm ở `/finance/ledger` (tab Lãi theo đơn) và trang chủ. Lần tự duyệt xem ở nhật ký thao tác `/admin/audit-logs?selfApproved=true`, mở bằng link "Xem lần tự duyệt" trên trang chủ (US-CT-10) |
| `/c/:companyId` | Khung bố cục bọc mọi route của công ty, không phải màn chức năng |
| `/dev/marketplace` | Công cụ dev của sàn giả lập, không phải màn người bán |
| `/mock-oauth/authorize` | Trang uỷ quyền của sàn giả lập, công cụ dev |
| `/thanh-toan/ket-qua` | Kết quả cổng thanh toán, ngoài MVP (mục 7) |
| `/change-password` | Đổi mật khẩu của tài khoản, không thuộc luồng nghiệp vụ |
| `*` | Trang không tìm thấy |

Từ [FE#249](https://github.com/DA-EC-System/FE/issues/249) (17/11/2026) các màn ngoài MVP trong bảng trên không còn lối vào từ menu, nút hay Ctrl K. Gõ thẳng `/sales/orders/new`, `/sales/customers*`, `/reports` hiện trang "Ngoài phạm vi MVP" trong khung công ty; `/thanh-toan/ket-qua` đã gỡ, rơi vào trang không tìm thấy.

Có trên màn nhưng chưa story nào nói tới: hộp thoại số hoá đơn (`InvoiceNumberDialog`) trên `/sales/orders/:id`, gọi `PUT /sales/orders/:id/invoice-number` với quyền `sales.order.create`. Đây là thao tác trên đơn sàn, không phải đơn ngoài sàn.

Story ghi màn **chưa có** trên FE:

| Story | Màn còn thiếu |
|---|---|
| US-CT-05 | Tab "Link đã tạo", nút huỷ link ở `/admin/staff` |
| US-SP-04 | Chế độ sửa bảng ở `/catalog` |
| US-TI-09 | Khớp tiền về ngân hàng |
| US-TI-11 | Soạn, chạy thử phiên bản cấu hình ([FE#79](https://github.com/DA-EC-System/FE/issues/79)) |
| US-TI-12 | Duyệt phiên bản cấu hình (chưa có route, cùng [FE#79](https://github.com/DA-EC-System/FE/issues/79)) |
| US-TI-14 | Soạn loại hình thuế (cùng [FE#79](https://github.com/DA-EC-System/FE/issues/79)) |
| US-TI-16 | Tiền sẽ về theo ngày |

### 8.2 Quyền

- Mọi story có dòng **Quyền**. Mọi mã quyền trong story đều có trong [kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md).
- 13 quyền trong ma trận không story nào dùng. 9 quyền thuộc phần ngoài MVP; `sales.order.create` dùng cho số hoá đơn của đơn sàn (mục 8.1); `fulfillment.delivery.update` dùng cho tự giao kiện sàn, thuộc MVP nhưng backend chưa có route (mục 8.6); 2 quyền còn lại ghi ở mục 8.8. Ngày 13/11/2026 bỏ khỏi ma trận `payment.gateway.manage`, `payment.link.create`, `payment.transaction.view`, `finance.reversal.create` (commerio-backend#235).
  - Hộp thư, AI: `inbox.conversation.view`, `inbox.conversation.reply`, `inbox.conversation.assign`, `assistant.chat.use`, `assistant.document.manage`.
  - Đơn ngoài sàn, bảng giá, chứng từ thu chi: `sales.customer.view`, `pricing.pricelist.view`, `pricing.pricelist.manage`, `finance.voucher.create`.
- Story ghi một vai trò dùng được màn nhưng FE hoặc backend đang chặn vai trò đó:

| Story | Màn | Đang chặn bằng | Tình trạng |
|---|---|---|---|
| US-DH-04 (Sale) | `/fulfillment/packages?tab=backordered` | FE: `fulfillment.order.process` (chỉ CEO, Kho) | Quyền của tab chốt cùng [commerio-backend#106](https://github.com/DA-EC-System/commerio-backend/issues/106) |
| US-TI-03, 04, 14, 15, 16 | `/finance/ledger` | FE: `finance.ledger.view`, mã không có trong `catalog.ts` nên không ai vào được | Đang sửa ở FE PR [#111](https://github.com/DA-EC-System/FE/pull/111) |
| US-TI-06, 07 (Admin) | `/finance/settlements` | FE và backend: `finance.invoice.view` (`settlement-routes.ts`) | Xem mục 8.8 |

### 8.3 Phần tạm lược

Không story nào còn nhắc hộp thư, trợ lý AI, cổng thanh toán (VNPay, MoMo, ZaloPay), quảng cáo hay webhook của sàn. Nhập sản phẩm từ file bằng AI vẫn thuộc MVP (mục 7).

### 8.4 Tiêu chí chưa có ca (trừ TI)

Một tiêu chí có mã ca khi nó là một mũi tên trên sơ đồ, hoặc một ca bị chặn của mũi tên đó. Các tiêu chí dưới đây không thuộc loại đó. TI xem mục 8.5.

| Lý do | Tiêu chí | Cách kiểm |
|---|---|---|
| Xem, lọc, nhãn, gợi ý trên màn; ẩn số hoặc menu theo quyền | CT-02 dòng 2, 5; CT-03 dòng 1, 2; SP-03 dòng 1, 3; SP-04 dòng 1–5; SP-06 dòng 10; SP-08 dòng 1–5; GH-01 dòng 1, 7; GH-04 dòng 3; GH-05 dòng 1; GH-09 dòng 1, 6, 7; GH-12 dòng 1; DH-03 dòng 1–5; DH-06 dòng 1; DH-19 dòng 5; NH-16 dòng 3; TK-01 dòng 1–6; TK-02 dòng 1–4; TK-11 dòng 5 | E2E Playwright ([FE#101](https://github.com/DA-EC-System/FE/pull/101)) hoặc kiểm tay; quyền đọc kiểm theo ma trận quyền |
| Tạo, sửa dữ liệu và kiểm hợp lệ khi lưu: luật nằm ở service (422 theo dòng, 409 bản cũ), không phải điều kiện của máy | CT-07 dòng 5; CT-08 dòng 4; SP-01 dòng 1–3; SP-02 dòng 1–5; SP-03 dòng 2, 4–8; SP-04 dòng 6; SP-05 dòng 1–4; GH-03 dòng 5; GH-04 dòng 1, 2; GH-05 dòng 2–4; GH-09 dòng 2; GH-13 dòng 4; DH-06 dòng 3–5; DH-11 dòng 2; DH-18 dòng 1, 5; DH-19 dòng 3, 4, 6; NH-01 dòng 3, 4; NH-02 dòng 5; NH-03 dòng 4; NH-04 dòng 2; NH-05 dòng 6; NH-06 dòng 1, 2, 4–6; NH-07 dòng 5–9, 11; NH-09 dòng 2, 4, 8; NH-12 dòng 1–3; NH-14 dòng 2; NH-15 dòng 3; NH-16 dòng 1, 2, 4, 5; TK-03 dòng 1–4; TK-05 dòng 1–4; TK-06 dòng 4, 6, 7; TK-07 dòng 5, 6; TK-10 dòng 3, 4, 11, 12; TK-11 dòng 1; TH-03 dòng 6; TH-06 dòng 2; TH-07 dòng 2–6; TH-08 dòng 2, 10 | Ca API. Luật nào đưa vào `guard` của máy thì bộ sinh tự tạo ca `g` |
| Việc hệ thống chạy theo lịch: lấy đơn, đồng bộ tồn và giá, nhắc hạn, cảnh báo ngưỡng | GH-03 dòng 6; GH-08 dòng 1–5; GH-09 dòng 3, 4; DH-01 dòng 1–7; DH-08 dòng 4; DH-16 dòng 2; NH-04 dòng 3; NH-06 dòng 3; NH-09 dòng 6; NH-13 dòng 4; TK-04 dòng 1–6; TK-08 dòng 4; TH-08 dòng 15 | Ca tích hợp với sàn giả lập, gọi thẳng việc nền trong test BE |
| Gọi sàn qua adapter: uỷ quyền, token, lý do huỷ, vận đơn, tách kiện, từ chối giá | GH-01 dòng 2–6; GH-02 dòng 1–3; GH-03 dòng 1, 2, 4; GH-06 dòng 4, 8; GH-09 dòng 5; GH-13 dòng 2; DH-07 dòng 2–4; DH-08 dòng 2, 3; DH-13 dòng 1, 4; DH-19 dòng 1, 2 | Ca tích hợp với sàn giả lập ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19.2); Lazada thật kiểm tay |
| Bật, gỡ cờ trên đơn, kiện, yêu cầu; trạng thái giữ nguyên | SP-06 dòng 2; SP-07 dòng 4; DH-04 dòng 1; DH-05 dòng 1–3; DH-10 dòng 3, 4; DH-12 dòng 1; DH-13 dòng 3; DH-14 dòng 1–4, 6; DH-15 dòng 1, 4; DH-16 dòng 3; TK-08 dòng 3; TK-10 dòng 1; TK-11 dòng 2–4; TH-01 dòng 1–7; TH-03 dòng 10; TH-04 dòng 4; TH-06 dòng 3; TH-07 dòng 1 | Ca API kiểm cờ và trạng thái không đổi |
| Nhật ký gắn nhãn tự duyệt | CT-10 dòng 2; NH-03 dòng 9; TK-09 dòng 6 | Ca API, mã chữ theo máy; chờ [commerio-backend#183](https://github.com/DA-EC-System/commerio-backend/issues/183) chốt mã |
| Ghi sổ thu chi khi trả hàng (D4.1, không có máy trạng thái) | TH-09 dòng 3–6 | Như TI ở mục 8.5, mã `D41-nn` |
| Máy trạng thái thiếu mũi tên (xem mục 8.7) | GH-14 dòng 2; DH-10 dòng 1, 2; NH-09 dòng 1, 3 | Sửa máy theo [FE#110](https://github.com/DA-EC-System/FE/issues/110), chạy lại `kiem-thu/sinh-ca-kiem-thu.ts` rồi gắn ca |

### 8.5 Tiêu chí TI chưa có ca

Đối chiếu ngày 31/10/2026 với `kiem-thu/ca-theo-so-do.md` và backend `main` (`src/modules/finance`). Một tiêu chí chỉ có mã ca khi nó là một mũi tên của máy D4.2 (`settlement.ts`) hoặc D4.4 (`config-version.ts`), hoặc đã có ca API mang mã trong `test/blackbox/d4-tien.test.ts`, hoặc ca tích hợp mang mã trong `test/integration/finance/finance/ledger-consumer.test.ts` (sự kiện vòng đời mà hộp đen không phát được; thêm 12/11/2026, commerio-backend#308). Các tiêu chí dưới đây không thuộc hai loại đó.

| Lý do | Tiêu chí | Cách kiểm |
|---|---|---|
| Ghi sổ (D4.1) không có máy trạng thái: dòng sổ chỉ thêm, không chuyển trạng thái | TI-01 dòng 1–3, 5, 8; TI-02 dòng 4, 5; TI-08 dòng 1, 4, 5; TI-13 dòng 3, 4; TI-14 dòng 1, 2 | Ca API, thêm mã `D41-nn` vào test BE khi viết (backend#116) |
| Đối soát (D4.3) không có máy trạng thái: lần chạy kéo bảng kê có trạng thái (Đang chạy, Thất bại) nhưng backend chưa khai bằng `defineMachine`; khớp ngân hàng là một thao tác | TI-06 dòng 1–9, 11; TI-09 dòng 1, 2, 3, 5 | Ca API, mã `D43-nn` (backend#117) |
| Luật nằm ở service, không phải điều kiện của máy: `ceo_approval_required`, `approval_not_needed` (`service/payments.ts`), `config_overlap` (`service/config-versions.ts`), chạy thử, duyệt khi ngày hiệu lực đã qua, tính lại giá chờ xác nhận | TI-07 dòng 4–7; TI-11 dòng 1, 2, 5, 6; TI-12 dòng 2, 5; TI-13 dòng 2; TI-14 dòng 4 (áp loại hình thuế theo ngày hiệu lực) | Ca API, mã chữ theo máy (`D42-…`, `D44-…`) như `D44-V`; nếu đưa luật vào `guard` của máy thì bộ sinh tự tạo ca `g` |
| Không phải chuyển trạng thái của đơn: không phát sinh, trạng thái đơn giữ nguyên, hoặc nối sang module khác | TI-05 dòng 1, 5, 7 | Ca API cùng nhóm D4.2 |
| Xem, lọc, ẩn số theo quyền: không phải mũi tên | TI-03 dòng 1, 4, 5, 6; TI-04 dòng 1–6; TI-14 dòng 3 | Quyền đọc kiểm theo `kiem-thu/ma-tran-quyen.md`; phần hiển thị kiểm bằng E2E (FE#69) |
| Kiểm sự vắng mặt, kiểm tay | TI-14 dòng 5, 6 | Kiểm tay khi duyệt màn hình |
| Backend chưa có route | TI-15 dòng 1–3 (xuất tệp MISA); TI-16 dòng 1–3 (dự báo dòng tiền) | Thêm ca khi có route |

### 8.6 Ca trên sơ đồ chưa story nào trỏ tới

443 mã ca trên 13 sơ đồ (466 dòng; một số mã `g` có nhiều dòng, mỗi dòng một điều kiện), story trỏ tới 306. Ca đúng (mũi tên) chưa được trỏ:

| Ca | Mũi tên | Lý do |
|---|---|---|
| [D1-01](kiem-thu/ca-theo-so-do.md#d1), [D1-04](kiem-thu/ca-theo-so-do.md#d1), [D1-05](kiem-thu/ca-theo-so-do.md#d1) | Xác nhận, huỷ đơn tạo tay | Đơn ngoài sàn, ngoài MVP; với đơn sàn các mũi tên này bị chặn (`not_allowed_for_source`) |
| [D2-15](kiem-thu/ca-theo-so-do.md#d2), [D2-22](kiem-thu/ca-theo-so-do.md#d2) | Tự giao, giao lại tự giao | Thuộc MVP: gian hàng được sàn cho tự vận chuyển (`25-vong-doi-ly-tuong.md` mục 8, Nhân viên kho làm theo mục 11; ca Lazada 18/11/2026 gặp đơn "Shop tự giao"). Backend chưa có route `self-deliver`; thêm story và ca khi có route (commerio-backend#351) |
| [D2-16](kiem-thu/ca-theo-so-do.md#d2)…[D2-21](kiem-thu/ca-theo-so-do.md#d2), [D2-23](kiem-thu/ca-theo-so-do.md#d2)…[D2-25](kiem-thu/ca-theo-so-do.md#d2) | Đã giao, giao thất bại, giao lại qua ĐVVC, hoàn về do người bấm | Chỉ cho đơn tạo tay, ngoài MVP. Với đơn sàn, sàn báo các bước này (US-DH-10, mục 8.7) |
| [D2-13](kiem-thu/ca-theo-so-do.md#d2), [D2-14](kiem-thu/ca-theo-so-do.md#d2) | Hệ thống huỷ kiện Thiếu hàng, Chờ đóng gói | Xảy ra khi đơn huỷ (US-DH-13 dòng 2, US-DH-14 dòng 5), nhưng hai dòng đó đang trỏ ca của đơn (D1) |
| [C1-02](kiem-thu/ca-theo-so-do.md#c1) | Gian hàng Chờ thiết lập mất uỷ quyền | Máy FE có mũi tên này, backend chỉ cho `lose_auth` từ `active` (`domain/shop.ts`). Xem mục 8.8 |
| [D44-05](kiem-thu/ca-theo-so-do.md#d44), [D44-06](kiem-thu/ca-theo-so-do.md#d44) | Huỷ phiên bản cấu hình Nháp, Chờ duyệt | US-TI-11, US-TI-12 chưa có tiêu chí huỷ |

Ca bị chặn chưa được trỏ: 118 mã. Phần lớn là ca `X` (56, gọi thao tác không có mũi tên từ trạng thái đó, cùng một kết quả 409 `invalid_transition`) và ca của các mũi tên ngoài MVP ở trên (D1, D2). Story chỉ cần trỏ ca bị chặn đại diện; danh sách đầy đủ chạy theo [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md).

### 8.7 Máy trạng thái thiếu mũi tên

Chỗ dưới đây story đúng theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) và máy trạng thái của FE thiếu mũi tên nên bộ sinh chưa có ca. [FE#149](https://github.com/DA-EC-System/FE/issues/149) đã thêm `resume_setup` (US-GH-14, ca C1), `resolve` của phiếu nhận (US-NH-09, ca A2-05) và bàn giao bắt buộc (US-DH-10 dòng 3, ca D2-32).

| Story | Theo `25` | Máy hiện tại |
|---|---|---|
| US-DH-10 dòng 1, 2 | Sàn báo đã giao, giao thất bại, đang hoàn; kiện nhảy cóc theo sàn (mục 8.3, 8.4) | `packageMachine` chỉ có các mũi tên này cho người bấm với đơn tạo tay |

### 8.8 Để sau

Các điểm dưới đây chưa đủ căn cứ để sửa trong lượt rà này. Nhóm xem lại khi làm tới phần tương ứng.

- 2 quyền có trong ma trận nhưng chưa story nào nêu: `channel.shop.update`, `report.dashboard.view`.
- US-TI-06, US-TI-07 cho Admin xem và chốt đối soát, nhưng backend chặn `/finance/settlements` bằng `finance.invoice.view`. Hoặc sửa backend cho Admin, hoặc bỏ Admin khỏi hai story.
- [C1-02](kiem-thu/ca-theo-so-do.md#c1) (Chờ thiết lập mất uỷ quyền): máy FE có, backend không có. Chốt bên nào đúng rồi mới gắn ca.
- Gắn [D2-13](kiem-thu/ca-theo-so-do.md#d2), [D2-14](kiem-thu/ca-theo-so-do.md#d2) vào story ở mục 8.6, và thêm tiêu chí huỷ phiên bản cấu hình cho TI.
- Đưa các luật ở mục 8.4 (dòng "Tạo, sửa dữ liệu…") vào `guard` của máy để bộ sinh tự tạo ca, ví dụ `shop_has_open_orders` khi ngắt gian hàng (US-GH-13 dòng 4, US-DH-18 dòng 1).
