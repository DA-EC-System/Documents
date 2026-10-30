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

#### US-NH-01. Lập và gửi đề nghị nhập (ví dụ rút gọn, bản đầy đủ ở mục 6.5)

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
| 7 | Listing Đang đẩy | Đẩy lại | Dòng báo `push_in_progress` | [C2-X06](kiem-thu/ca-theo-so-do.md#c2) |
| 8 | Lazada khoá sản phẩm vì lỗi nội dung (listing Sàn khoá) | Admin sửa nội dung rồi đẩy lại | Listing sang Đang đẩy, sàn duyệt lại | (chưa có ca) |
| 9 | Đăng nhập Sale, Kho hoặc Mua hàng | Gọi đẩy | 403 | [C2-01q](kiem-thu/ca-theo-so-do.md#c2)…[C2-05q](kiem-thu/ca-theo-so-do.md#c2) |

**Ghi chú:**
- Màn xem trước theo sản phẩm cha ([25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.3: giá niêm yết, thực nhận, biên lãi, tồn sẽ đẩy) chưa có.
- Bản hiện tại đẩy mỗi SKU thành một sản phẩm trên sàn, chưa gom phân loại ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.5).
- Đẩy lại listing Sàn khoá theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.4 (chốt 30/10/2026). [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.3, máy trạng thái FE và ca C2-X08 đang chặn (`platform_hold`), phải sửa ở [commerio-backend#104](https://github.com/DA-EC-System/commerio-backend/issues/104).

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
| 4 | Gian hàng còn đơn chưa hoàn tất hoặc chưa huỷ | Admin ngắt | 409 `shop_has_open_orders`, báo số đơn và link tới danh sách đơn đó; gian hàng không đổi ([commerio-backend#178](https://github.com/DA-EC-System/commerio-backend/issues/178)) | (chưa có ca) |
| 5 | Gian hàng Đã ngắt | Ngắt lần nữa | 409 `invalid_transition` | [C1-X04](kiem-thu/ca-theo-so-do.md#c1) |
| 6 | Đăng nhập Sale, Kho hoặc Mua hàng | Ngắt | 403 | [C1-05q](kiem-thu/ca-theo-so-do.md#c1)…[C1-07q](kiem-thu/ca-theo-so-do.md#c1) |

### 6.4 DH. Đơn và kiện

> Thành, [#28](https://github.com/DA-EC-System/Documents/issues/28). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 8, [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19, sơ đồ D1 (đơn), D2 (kiện).
>
> Đơn và kiện là hai thứ khác nhau. **Đơn** là cái khách mua, chỉ có 4 trạng thái: Chờ thanh toán, Đang xử lý, Hoàn tất, Đã huỷ. **Kiện** là cái kho gửi đi, mang một mã vận đơn: giữ hàng, đóng gói, bàn giao, giao, hoàn đều tính theo kiện. Tiến độ giao của đơn suy ra từ kiện. App lập một kiện cho cả đơn; đơn nhiều kiện chỉ có khi sàn đã chia.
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

> Thành, [#29](https://github.com/DA-EC-System/Documents/issues/29). Căn cứ chung: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3 (đề nghị nhập), mục 4 (nhận hàng, phiếu trả NCC), mục 11 (tách nhiệm); sơ đồ A1 (đề nghị nhập), A2 (phiếu nhận), B4 (phiếu trả NCC).
>
> Ba chứng từ nối nhau: **đề nghị nhập** (mua gì, của NCC nào, giá bao nhiêu; CEO duyệt) → **phiếu nhận** (mỗi đợt NCC giao một phiếu; kho kiểm và ghi sổ, tồn tăng) → **phiếu trả NCC** (hàng lỗi gửi trả). Giá nhập chốt trên đề nghị, không sửa sau khi duyệt. Người lập đề nghị không tự duyệt và không tự ghi sổ phiếu nhận của đề nghị đó.

#### US-NH-01. Lập và gửi đề nghị nhập

Là **nhân viên mua hàng**, tôi muốn lập đề nghị nhập gồm nhiều dòng hàng của một NCC rồi gửi CEO duyệt, để công ty chỉ đặt hàng khi đã có người duyệt.

- **Màn hình:** `/purchasing/requests/new`, `/purchasing/requests/:id`
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.1, 3.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị nháp có NCC và ít nhất một dòng (SKU có sẵn hoặc "sản phẩm mới", số lượng > 0, giá nhập > 0) | Mua hàng bấm Gửi duyệt | Sang Chờ duyệt, khoá sửa, CEO nhận nhắc việc | [A1-01](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị không có dòng nào | Gửi duyệt | 409 `empty_document` | [A1-01g](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Đề nghị Chờ duyệt | Mua hàng rút lại | Về Nháp, sửa được | [A1-02](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | CEO trả về kèm lý do | Mua hàng sửa rồi gửi lại | Sang Chờ duyệt | [A1-03](kiem-thu/ca-theo-so-do.md#a1) |
| 5 | Đăng nhập Admin, Sale hoặc Kho | Gửi duyệt | 403 | [A1-01q](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-02. Duyệt đề nghị nhập

Là **CEO**, tôi muốn duyệt, trả về hoặc từ chối đề nghị nhập, và loại bớt dòng không cần, để chỉ tiền cho hàng thật sự cần mua.

- **Màn hình:** `/purchasing` (tab đề nghị, lọc Chờ duyệt), `/purchasing/requests/:id`
- **Quyền:** `purchasing.request.approve`; người duyệt khác người lập (trừ khi người lập là CEO hoặc công ty chỉ có một người)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2, 11

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Chờ duyệt do Mua hàng lập | CEO duyệt | Sang Đã duyệt; dòng "sản phẩm mới" sinh ra SKU | [A1-04](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị 3 dòng | CEO loại 1 dòng kèm lý do rồi duyệt | Dòng bị loại không đặt; số và giá dòng khác không đổi | (chưa có ca) |
| 3 | CEO loại hết mọi dòng | Duyệt | 409 `all_lines_excluded` | [A1-04g](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Chờ duyệt | CEO trả về hoặc từ chối không ghi lý do | 422 `reason_required` | [A1-05r](kiem-thu/ca-theo-so-do.md#a1), [A1-06r](kiem-thu/ca-theo-so-do.md#a1) |
| 5 | Đề nghị Chờ duyệt | CEO trả về, hoặc từ chối kèm lý do | Sang Cần sửa, hoặc Bị từ chối (kết thúc) | [A1-05](kiem-thu/ca-theo-so-do.md#a1), [A1-06](kiem-thu/ca-theo-so-do.md#a1) |
| 6 | Người có quyền duyệt tự lập đề nghị, công ty có nhiều người | Tự duyệt | 409 `second_person_required` | [A1-04p](kiem-thu/ca-theo-so-do.md#a1) |
| 7 | Đăng nhập Admin, Sale, Kho hoặc Mua hàng | Duyệt | 403 | [A1-04q](kiem-thu/ca-theo-so-do.md#a1) |

**Ghi chú:** CEO tự lập rồi tự duyệt được (ngoại lệ ở [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 11), lần tự duyệt được gắn nhãn trong nhật ký.

#### US-NH-03. Đặt hàng NCC

Là **nhân viên mua hàng**, tôi muốn ghi lại đề nghị đã đặt với NCC kèm ngày giao dự kiến, để kho biết hàng sắp về và hệ thống tính được số đang về.

- **Màn hình:** `/purchasing/requests/:id` (Đã đặt NCC)
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.1 (Đang về), mục 3.2, mục 8.5

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đã duyệt | Mua hàng nhập ngày giao dự kiến, mã đơn NCC (nếu có), bấm Đã đặt NCC | Sang Đang chờ vận chuyển; "đang về" của từng SKU tăng | [A1-07](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Quá ngày giao dự kiến mà chưa nhận đủ | | Nhắc người lập và người đặt | (chưa có ca) |
| 3 | Đăng nhập Admin, Sale hoặc Kho | Đặt NCC | 403 | [A1-07q](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-04. Huỷ đề nghị nhập

Là **nhân viên mua hàng** (trước duyệt) hoặc **CEO** (sau duyệt), tôi muốn huỷ đề nghị không còn cần, để số đang về không bị tính sai.

- **Màn hình:** `/purchasing/requests/:id` (Huỷ đề nghị)
- **Quyền:** Nháp, Cần sửa, Chờ duyệt: `purchasing.request.manage`. Đã duyệt, Đang chờ vận chuyển: `purchasing.request.approve`, bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Nháp, Cần sửa hoặc Chờ duyệt | Mua hàng huỷ | Sang Đã huỷ | [A1-14](kiem-thu/ca-theo-so-do.md#a1), [A1-15](kiem-thu/ca-theo-so-do.md#a1), [A1-16](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Đề nghị Đang chờ vận chuyển, chưa có phiếu nhận | CEO huỷ kèm lý do | Sang Đã huỷ, đang về giảm | [A1-17](kiem-thu/ca-theo-so-do.md#a1), [A1-18](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Đề nghị đã có phiếu nhận (không tính phiếu đã huỷ) | CEO huỷ | 409 `has_receipts`; phải đóng thiếu thay vì huỷ | [A1-17g](kiem-thu/ca-theo-so-do.md#a1), [A1-18g](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đề nghị Đã duyệt | Mua hàng huỷ | 403 | [A1-17q](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-05. Nhận hàng và ghi sổ phiếu nhận

Là **nhân viên kho**, tôi muốn lập phiếu nhận khi NCC giao tới, ghi số nhận, số lỗi, số trả lại ngay, rồi ghi sổ, để tồn tăng đúng số hàng đạt và lệch với NCC được ghi lại.

- **Màn hình:** `/purchasing/requests/:id` (Nhận hàng), `/purchasing/receipts/:id`
- **Quyền:** `purchasing.receipt.manage`; người ghi sổ khác người lập đề nghị
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1, 4.2

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đang chờ vận chuyển 100 áo; NCC báo giao 100 | Kho lập phiếu, đính ảnh phiếu giao và biên bản | Phiếu ở Đang kiểm; tồn chưa đổi | (chưa có ca) |
| 2 | Người giao chờ kiểm: 98 đạt, 2 lỗi trả lại người giao ngay | Kho ghi sổ | Tồn thực +98; phiếu Giao thiếu (thiếu 2 so với phiếu giao); Mua hàng nhận nhắc; đề nghị sang Đã nhận một phần | [A2-02](kiem-thu/ca-theo-so-do.md#a2), [A1-08](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Người giao đã đi: 95 đạt, 5 lỗi giữ lại | Kho ghi sổ | Tồn thực +95, chờ xử lý +5; tự sinh phiếu trả NCC nháp cho 5 cái; phiếu Khớp | [A2-01](kiem-thu/ca-theo-so-do.md#a2) |
| 4 | Ghi sổ xong, có kiện đơn đang Thiếu hàng | | Chia hàng cho kiện thiếu trước, phần còn lại mới đẩy tồn lên sàn | (chưa có ca) |
| 5 | Mọi dòng đã nhận đủ | Ghi sổ đợt cuối | Đề nghị sang Đã nhận xong | [A1-10](kiem-thu/ca-theo-so-do.md#a1), [A1-11](kiem-thu/ca-theo-so-do.md#a1) |
| 6 | Số nhận + số lỗi vượt số còn chờ của dòng | Ghi sổ | Bị chặn, báo dòng vượt | (chưa có ca) |
| 7 | Người lập đề nghị tự ghi sổ phiếu nhận | Ghi sổ | 409 `second_person_required` | [A2-01p](kiem-thu/ca-theo-so-do.md#a2), [A2-02p](kiem-thu/ca-theo-so-do.md#a2) |
| 8 | Có lỗi hoặc thiếu mà người giao đã đi, chưa có ảnh mở thùng | Ghi sổ | Bị chặn, yêu cầu ảnh hoặc video | (chưa có ca) |
| 9 | Phiếu Đang kiểm quá 24 giờ | | Nhắc kho và CEO | (chưa có ca) |
| 10 | Đăng nhập Admin, Sale hoặc Mua hàng | Ghi sổ | 403 | [A2-01q](kiem-thu/ca-theo-so-do.md#a2), [A2-02q](kiem-thu/ca-theo-so-do.md#a2) |

**Ghi chú:** ghi sổ nhầm số thì không đảo phiếu, lập phiếu kiểm kê (epic TK).

#### US-NH-06. Huỷ phiếu nhận lập nhầm

Là **nhân viên kho**, tôi muốn huỷ phiếu nhận lập nhầm (sai đề nghị, trùng phiếu) khi chưa ghi sổ, để không có phiếu rác.

- **Màn hình:** `/purchasing/receipts/:id`
- **Quyền:** `purchasing.receipt.manage`, bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Đang kiểm | Kho huỷ kèm lý do | Sang Đã huỷ, tồn không đổi | [A2-03](kiem-thu/ca-theo-so-do.md#a2) |
| 2 | Không ghi lý do | Huỷ | 422 `reason_required` | [A2-03r](kiem-thu/ca-theo-so-do.md#a2) |
| 3 | Phiếu đã ghi sổ | Huỷ | 409 `invalid_transition`; sai số thì lập phiếu kiểm kê | (chưa có ca) |

#### US-NH-07. Xử lý NCC giao thiếu

Là **nhân viên mua hàng**, tôi muốn ghi kết quả làm việc với NCC cho phiếu nhận giao thiếu, để biết phần thiếu được bù, bỏ hay do NCC ghi nhầm.

- **Màn hình:** `/purchasing?tab=receipts` (lọc Giao thiếu), `/purchasing/receipts/:id` (Ghi kết quả); đề nghị có cờ "NCC giao thiếu"
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1 (bảng chuyển `short → resolved`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Giao thiếu | Mua hàng chọn kết quả (giao bù kèm phiếu nhận bù, đóng thiếu, NCC nhận sai phiếu) và ghi chú | Phiếu sang Đã xử lý, lưu người xử lý và thời điểm | (chưa có ca) |
| 2 | NCC giao bù đủ, đề nghị sang Đã nhận xong | | Phiếu Giao thiếu tự sang Đã xử lý, kết quả "giao bù" | [A2-04](kiem-thu/ca-theo-so-do.md#a2) |
| 3 | Phiếu Giao thiếu quá 7 ngày | | Nhắc mua hàng | (chưa có ca) |
| 4 | Người dùng gọi thẳng `auto_resolve` | | 409 `invalid_transition` | [A2-04x](kiem-thu/ca-theo-so-do.md#a2) |

**Ghi chú:** BE đã làm theo [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1 ở [commerio-backend#147](https://github.com/DA-EC-System/commerio-backend/pull/147) (`POST /goods-receipts/:id/short-resolution`), sơ đồ `so-do-vong-doi/phieu-nhan.html` cũng có bước này. Chỉ bảng chuyển trạng thái của FE (`src/lib/machines/purchasing.ts`) còn thiếu, nên file ca sinh từ đó chưa có ca.

#### US-NH-08. Đóng thiếu đề nghị nhập

Là **CEO**, tôi muốn đóng một đề nghị khi quyết định không chờ phần NCC còn thiếu, để số đang về không treo mãi.

- **Màn hình:** `/purchasing/requests/:id` (Đóng thiếu)
- **Quyền:** `purchasing.request.approve`, bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3.2 (dòng `closed_short`)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị Đã nhận một phần, đặt 100 nhận 80 | CEO đóng thiếu kèm lý do | Sang Đóng, nhận thiếu; đang về giảm 20; phiếu Giao thiếu tự sang Đã xử lý, kết quả "đóng thiếu" | [A1-13](kiem-thu/ca-theo-so-do.md#a1) |
| 2 | Còn phiếu nhận Đang kiểm | Đóng thiếu | 409 `receipt_counting`; phải ghi sổ trước | [A1-12g](kiem-thu/ca-theo-so-do.md#a1), [A1-13g](kiem-thu/ca-theo-so-do.md#a1) |
| 3 | Không ghi lý do | Đóng thiếu | 422 `reason_required` | [A1-12r](kiem-thu/ca-theo-so-do.md#a1), [A1-13r](kiem-thu/ca-theo-so-do.md#a1) |
| 4 | Đăng nhập Admin, Sale, Kho hoặc Mua hàng | Đóng thiếu | 403 | [A1-12q](kiem-thu/ca-theo-so-do.md#a1), [A1-13q](kiem-thu/ca-theo-so-do.md#a1) |

#### US-NH-09. Lập và gửi phiếu trả NCC

Là **nhân viên mua hàng**, tôi muốn lập phiếu trả hàng lỗi cho NCC, CEO duyệt rồi gửi đi, để lấy lại tiền hoặc hàng cho phần lỗi.

- **Màn hình:** `/purchasing?tab=returns`, `/purchasing/returns/new`, `/purchasing/returns/:id`
- **Quyền:** lập, gửi duyệt: `purchasing.return.manage`; duyệt và gửi, trả về: `purchasing.request.approve` (CEO)
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu nhận ghi sổ có 5 cái lỗi giữ lại | | Đã có phiếu trả NCC nháp 5 cái, tham chiếu phiếu nhận | (chưa có ca) |
| 2 | Hàng lỗi thấy trên kệ đã chuyển chờ xử lý | Mua hàng lập phiếu trả, chọn NCC và dòng | Phiếu nháp | (chưa có ca) |
| 3 | Phiếu nháp có NCC và dòng | Gửi duyệt | Sang Chờ duyệt | [B4-01](kiem-thu/ca-theo-so-do.md#b4) |
| 4 | Thiếu NCC hoặc không có dòng | Gửi duyệt | 409 `supplier_required` hoặc `empty_document` | [B4-01g](kiem-thu/ca-theo-so-do.md#b4) |
| 5 | Phiếu Chờ duyệt | CEO duyệt và gửi | Sang Đã gửi trả, chờ xử lý giảm | [B4-03](kiem-thu/ca-theo-so-do.md#b4) |
| 6 | Phiếu Chờ duyệt | CEO trả về kèm lý do | Về Nháp | [B4-02](kiem-thu/ca-theo-so-do.md#b4) |
| 7 | Phiếu Đã gửi trả quá 14 ngày chưa có kết quả | | Nhắc mua hàng hoặc CEO | (chưa có ca) |
| 8 | Đăng nhập Admin, Sale hoặc Kho | Gửi duyệt | 403 | [B4-01q](kiem-thu/ca-theo-so-do.md#b4) |

**Ghi chú:** duyệt và gửi là một bước (chốt 30/10/2026). Hàng lỗi nằm ở chờ xử lý, không bán được và không đẩy lên sàn, nên khoảng lệch vài ngày giữa lúc CEO bấm và lúc hàng thật rời kho chỉ ảnh hưởng con số chờ xử lý.

#### US-NH-10. Ghi kết quả phiếu trả NCC

Là **nhân viên mua hàng**, tôi muốn ghi NCC đã hoàn tiền, bù hàng hay không nhận, để biết phần lỗi đã được xử lý xong.

- **Màn hình:** `/purchasing/returns/:id`
- **Quyền:** `purchasing.return.manage`; người ghi kết quả khác người gửi
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3, 11

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Đã gửi trả | Ghi NCC hoàn tiền kèm số tiền | Sang NCC hoàn tiền (kết thúc); khoản hoàn ghi vào sổ tiền | [B4-04](kiem-thu/ca-theo-so-do.md#b4) |
| 2 | Phiếu Đã gửi trả | Ghi NCC bù hàng | Sang NCC bù bằng hàng; mở đề nghị nhập mới điền sẵn NCC, dòng, giá bằng giá gốc (`/purchasing/requests/new?from=…`) | [B4-05](kiem-thu/ca-theo-so-do.md#b4) |
| 3 | Phiếu Đã gửi trả | Ghi NCC không nhận | Sang NCC không nhận (kết thúc), hàng quay về chờ xử lý; kho xử lý tiếp bằng phiếu xuất huỷ (epic TK) | [B4-06](kiem-thu/ca-theo-so-do.md#b4) |
| 4 | Người gửi tự ghi kết quả | | 409 `second_person_required` | [B4-04p](kiem-thu/ca-theo-so-do.md#b4), [B4-05p](kiem-thu/ca-theo-so-do.md#b4), [B4-06p](kiem-thu/ca-theo-so-do.md#b4) |
| 5 | Đăng nhập Admin, Sale hoặc Kho | Ghi kết quả | 403 | [B4-04q](kiem-thu/ca-theo-so-do.md#b4), [B4-05q](kiem-thu/ca-theo-so-do.md#b4), [B4-06q](kiem-thu/ca-theo-so-do.md#b4) |

#### US-NH-11. Huỷ phiếu trả NCC

Là **CEO**, tôi muốn huỷ phiếu trả NCC và chọn cách xử lý hàng đang ở chờ xử lý, để hàng lỗi không nằm mãi một chỗ.

- **Màn hình:** `/purchasing/returns/:id` (Huỷ phiếu)
- **Quyền:** `purchasing.request.approve`, bắt buộc lý do
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.3 (Huỷ phiếu)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Phiếu Nháp hoặc Chờ duyệt | CEO huỷ, chọn "nhập lại tồn" | Sang Huỷ, hàng về tồn bán được theo giá vốn bình quân | [B4-07](kiem-thu/ca-theo-so-do.md#b4), [B4-08](kiem-thu/ca-theo-so-do.md#b4) |
| 2 | Như trên | CEO huỷ, chọn "xuất huỷ" | Sang Huỷ, sinh phiếu xuất huỷ chờ duyệt (epic TK) | [B4-07](kiem-thu/ca-theo-so-do.md#b4), [B4-08](kiem-thu/ca-theo-so-do.md#b4) |
| 3 | Không ghi lý do | Huỷ | 422 `reason_required` | [B4-07r](kiem-thu/ca-theo-so-do.md#b4), [B4-08r](kiem-thu/ca-theo-so-do.md#b4) |
| 4 | Đăng nhập Admin, Sale, Kho hoặc Mua hàng | Huỷ | 403 | [B4-07q](kiem-thu/ca-theo-so-do.md#b4), [B4-08q](kiem-thu/ca-theo-so-do.md#b4) |

**Ghi chú:** phiếu NCC không nhận không huỷ được (chốt 30/10/2026); hàng quay về chờ xử lý và đi phiếu xuất huỷ như hàng lỗi khác. CEO từ chối xuất huỷ thì nhập lại tồn.

#### US-NH-12. Quản lý nhà cung cấp

Là **nhân viên mua hàng**, tôi muốn lưu danh sách NCC và xem NCC nào hay giao thiếu, giao lỗi, để chọn NCC khi lập đề nghị.

- **Màn hình:** `/purchasing?tab=suppliers`
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 4.1 (Theo dõi NCC), mục 0 nguyên tắc N8 (không xoá dữ liệu đã có chứng từ)

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | | Mua hàng thêm, sửa NCC | NCC hiện trong ô chọn khi lập đề nghị | (chưa có ca) |
| 2 | NCC đã có đề nghị nhập | Xoá | Không xoá được, chỉ lưu trữ | (chưa có ca) |
| 3 | NCC có nhiều phiếu nhận | Mở NCC | Thấy số phiếu từng giao thiếu, số phiếu có hàng lỗi, tỉ lệ hàng lỗi | (chưa có ca) |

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
- Các phần [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 13 để sau MVP: nhiều kho, combo trừ tồn theo thành phần, lô và hạn dùng, tồn đệm theo sàn, kiểm hàng mù, hoá đơn điện tử.
- Đơn bán ngoài sàn (tại chỗ, qua mạng xã hội): tạo đơn tay, tự giao, thu COD (chốt 30/10/2026).

Trả hàng (D3) và dòng tiền, đối soát (D4) **thuộc MVP** theo quyết định 26/10/2026, nên có epic TH và TI. Tách kiện trong app trước ghi ngoài MVP, nay **thuộc MVP** (chốt 30/10/2026, US-DH-19).

## 8. Kết quả rà

> Khoa, [#32](https://github.com/DA-EC-System/Documents/issues/32). Điền khi các epic đã viết xong.
