# User story theo luồng MVP

> Soạn 30/10/2026 (Thành, [Documents#26](https://github.com/DA-EC-System/Documents/issues/26)). Phạm vi MVP chốt 26/10/2026: toàn bộ [so-do-vong-doi/chuc-nang-vong-doi.html](so-do-vong-doi/chuc-nang-vong-doi.html), thiết kế đích ở [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md). Route FE lấy từ [FE/src/router/routes.ts](https://github.com/DA-EC-System/FE/blob/main/src/router/routes.ts) (nhánh `main`, 30/10/2026); quyền lấy từ [kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md); mã ca kiểm thử lấy từ [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md).

User story là tầng thiết kế đầu tiên của Commerio. Use case, sơ đồ hoạt động và phần kết quả trong Report đều suy ra từ các story ở đây. Story viết và duyệt trên file này trước, rồi mới chuyển sang [Report/sections/user-story.tex](https://github.com/DA-EC-System/Report/blob/main/sections/user-story.tex) ([Report#64](https://github.com/DA-EC-System/Report/issues/64)).

## 1. Cách đọc

- Mỗi story là một việc một người làm trên một màn hình, có kết quả kiểm được. Việc do hệ thống tự chạy (kéo đơn, đồng bộ tồn, nhắc hạn) viết với vai trò "Hệ thống", kèm màn nơi người dùng thấy kết quả.
- Story bám luồng trên giao diện, không bám bảng CSDL hay route API. Muốn biết API nào phục vụ story thì tra [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 14–20 theo route FE.
- Story về sàn viết theo năng lực chung của adapter (`capabilities`: OAuth, đẩy tồn, duyệt listing, kéo đơn theo con trỏ…), không viết theo tên sàn. Sàn cụ thể chỉ xuất hiện ở tiêu chí chấp nhận, ghi rõ là Lazada thật hay sàn giả lập.
- Tiêu chí chấp nhận dùng mã ca có sẵn ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md) khi trùng khớp. Ca chưa có thì ghi `(chưa có ca)`; lượt rà [#32](https://github.com/DA-EC-System/Documents/issues/32) sẽ thêm ca hoặc ghi lý do.
- Cột **Ca** trong bảng tiêu chí là mã ca kiểm thử ở [kiem-thu/ca-theo-so-do.md](kiem-thu/ca-theo-so-do.md), file sinh tự động từ bảng chuyển trạng thái của FE. Mỗi mã ứng với một mũi tên trên sơ đồ: `C1-01` là gian hàng `connecting` được CEO hoặc Admin hoàn tất thiết lập thì sang `active`. Hậu tố là ca bị chặn: `q` thiếu quyền (403), `p` người lập tự làm bước cần người thứ hai, `r` thiếu lý do, `g` sai điều kiện dữ liệu, `x` người dùng gọi bước của hệ thống, `X` thao tác không có mũi tên từ trạng thái đó. Bấm mã để mở đúng sơ đồ trong file ca.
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

> Khoa, [#30](https://github.com/DA-EC-System/Documents/issues/30). Chưa viết.

### 6.2 SP. Sản phẩm và giá

> Khoa, [#30](https://github.com/DA-EC-System/Documents/issues/30). Chưa viết.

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

**Ghi chú:** BE hiện đẩy giá chuẩn (`priceSource: 'standard'`, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5). Bộ lọc giá theo gian hàng chưa có code.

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
| 4 | Gian hàng còn đơn mở | Ngắt | Đơn giữ nguyên trạng thái, gắn cờ "Gian hàng đã ngắt" để chuyển tay (epic DH) | (chưa có ca) |
| 5 | Gian hàng Đã ngắt | Ngắt lần nữa | 409 `invalid_transition` | [C1-X04](kiem-thu/ca-theo-so-do.md#c1) |
| 6 | Đăng nhập Sale, Kho hoặc Mua hàng | Ngắt | 403 | [C1-05q](kiem-thu/ca-theo-so-do.md#c1)…[C1-07q](kiem-thu/ca-theo-so-do.md#c1) |

### 6.4 DH. Đơn và kiện

> Thành, [#28](https://github.com/DA-EC-System/Documents/issues/28). Chưa viết.

### 6.5 NH. Nhập hàng

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Chưa viết. `US-NH-01` ở mục 2.1 là ví dụ, sẽ chuyển vào đây.

### 6.6 TK. Tồn kho

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Chưa viết.

### 6.7 TH. Trả hàng

> Khoa, [#31](https://github.com/DA-EC-System/Documents/issues/31). Chưa viết.

### 6.8 TI. Tiền

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Chưa viết.

## 7. Ngoài phạm vi giai đoạn này

Không viết story cho các phần dưới đây. Report để chúng ở mục Hướng phát triển.

- Hộp thư chung và tạo đơn từ hội thoại.
- Thanh toán qua mã QR hoặc link: VNPay, MoMo, ZaloPay, VietQR. Code cổng thanh toán còn trong repo nhưng không thuộc luồng MVP.
- Trợ lý AI cho người bán. Riêng nhập sản phẩm từ file bằng AI ([commerio-backend#121](https://github.com/DA-EC-System/commerio-backend/issues/121)) vẫn thuộc MVP, viết trong epic SP.
- Các phần [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 13 để sau MVP: nhiều kho, tách kiện trong app, combo trừ tồn theo thành phần, lô và hạn dùng, tồn đệm theo sàn, kiểm hàng mù, đơn bán tại chỗ, hoá đơn điện tử.

Trả hàng (D3) và dòng tiền, đối soát (D4) **thuộc MVP** theo quyết định 26/10/2026, nên có epic TH và TI.

## 8. Kết quả rà

> Khoa, [#32](https://github.com/DA-EC-System/Documents/issues/32). Điền khi các epic đã viết xong.
