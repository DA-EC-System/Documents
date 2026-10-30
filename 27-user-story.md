# User story theo luồng MVP

> Soạn 30/10/2026 (Thành, Documents#26). Phạm vi MVP chốt 26/10/2026: toàn bộ `so-do-vong-doi/chuc-nang-vong-doi.html`, thiết kế đích ở `25-vong-doi-ly-tuong.md`. Route FE lấy từ `FE/src/router/routes.ts` (nhánh `main`, 30/10/2026); quyền lấy từ `kiem-thu/ma-tran-quyen.md`; mã ca kiểm thử lấy từ `kiem-thu/ca-theo-so-do.md`.

User story là tầng thiết kế đầu tiên của Commerio. Use case, sơ đồ hoạt động và phần kết quả trong Report đều suy ra từ các story ở đây. Story viết và duyệt trên file này trước, rồi mới chuyển sang `Report/sections/user-story.tex` (DA-EC-System/Report#64).

## 1. Cách đọc

- Mỗi story là một việc một người làm trên một màn hình, có kết quả kiểm được. Việc do hệ thống tự chạy (kéo đơn, đồng bộ tồn, nhắc hạn) viết với vai trò "Hệ thống", kèm màn nơi người dùng thấy kết quả.
- Story bám luồng trên giao diện, không bám bảng CSDL hay route API. Muốn biết API nào phục vụ story thì tra `21` §14–§20 theo route FE.
- Story về sàn viết theo năng lực chung của adapter (`capabilities`: OAuth, đẩy tồn, duyệt listing, kéo đơn theo con trỏ…), không viết theo tên sàn. Sàn cụ thể chỉ xuất hiện ở tiêu chí chấp nhận, ghi rõ là Lazada thật hay sàn giả lập.
- Tiêu chí chấp nhận dùng mã ca có sẵn ở `kiem-thu/ca-theo-so-do.md` khi trùng khớp. Ca chưa có thì ghi `(chưa có ca)`; lượt rà #32 sẽ thêm ca hoặc ghi lý do.

## 2. Mẫu story

```markdown
### US-<EPIC>-<nn>. <Tên ngắn, bắt đầu bằng động từ>

Là **<vai trò>**, tôi muốn <việc cần làm>, để <giá trị nhận được>.

- **Màn hình:** `<route FE>` (<tên màn>)
- **Quyền:** `<mã quyền>`; <tách nhiệm nếu có>
- **Căn cứ:** `25` §<mục>; sơ đồ `<mã sơ đồ>`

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

### US-NH-01. Lập và gửi đề nghị nhập

Là **nhân viên mua hàng**, tôi muốn lập đề nghị nhập gồm nhiều dòng hàng rồi gửi CEO duyệt, để công ty chỉ đặt hàng NCC khi đã có người duyệt.

- **Màn hình:** `/purchasing/requests/new` (lập đề nghị), `/purchasing/requests/:id` (chi tiết)
- **Quyền:** `purchasing.request.manage`
- **Căn cứ:** `25` §3; sơ đồ A1

**Tiêu chí chấp nhận**

| # | Cho | Khi | Thì | Ca |
|---|---|---|---|---|
| 1 | Đề nghị nháp có ít nhất một dòng | Mua hàng bấm "Gửi duyệt" | Đề nghị sang Chờ duyệt, CEO nhận nhắc việc | A1-01 |
| 2 | Đề nghị nháp không có dòng nào | Mua hàng bấm "Gửi duyệt" | Bị chặn, báo đề nghị trống | A1-01g |
| 3 | Đề nghị đang nháp | Admin, Sale hoặc Kho gửi duyệt | Không thấy nút; gọi API nhận 403 | A1-01q |
| 4 | Đề nghị Chờ duyệt do chính CEO lập, công ty có hơn một người | CEO bấm "Duyệt" | Bị chặn, cần người thứ hai | A1-04p |

## 3. Vai trò

| Vai trò | Là ai | Việc thường ngày (`25` §11) |
|---|---|---|
| CEO | Chủ công ty, người đăng ký | Có mọi quyền. Duyệt đề nghị nhập, phiếu kho, phiếu trả NCC, cấu hình phí, ngưỡng lệch |
| Admin | Quản lý do CEO mời | Hoàn thiện sản phẩm, đẩy lên sàn, giá, kết nối gian hàng, nhân viên, xử lý lệch quyết toán |
| Sale | Nhân viên bán hàng | Ghép SKU, xử lý đơn cần chú ý, huỷ đơn, yêu cầu trả, tự giao |
| Nhân viên kho | Người ở kho | Nhận hàng, đóng gói, bàn giao kiện, nhận hàng hoàn, lập phiếu kho |
| Mua hàng | Nhân viên mua hàng | Lập đề nghị nhập, làm việc với NCC, phiếu trả NCC |
| Quản trị nền tảng | Người vận hành Commerio (cờ `is_platform_admin`), không thuộc công ty nào | Xem, khoá công ty, xem nhật ký; không thấy dữ liệu kinh doanh |
| Hệ thống | Tiến trình nền, webhook sàn | Kéo đơn, đồng bộ tồn và giá, cập nhật trạng thái giao, nhắc hạn |

Khách mua hàng đặt trên sàn, không đăng nhập Commerio, nên không có story.

Tách nhiệm (`25` §11): người duyệt khác người lập; ngoại lệ khi người lập là CEO hoặc công ty chỉ có một người dùng. Story có bước cần người thứ hai thì ghi ở dòng **Quyền**.

## 4. Luồng tổng

Bảy bước theo `24` §1, sửa theo `25` (giữ hàng khi kéo đơn, trừ tồn khi bàn giao kiện; Lazada là sàn chính), thêm hai nhánh sau giao hàng:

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
| CT | Công ty và người dùng | E (công ty, người dùng, vai trò, nhật ký) | Khoa | #30 |
| SP | Sản phẩm và giá | B1 Sản phẩm, SKU | Khoa | #30 |
| GH | Gian hàng và lên sàn | C1 Gian hàng, C2 Listing | Thành | #27 |
| DH | Đơn và kiện | D1 Đơn bán, D2 Kiện | Thành | #28 |
| NH | Nhập hàng | A1 Đề nghị nhập, A2 Phiếu nhận, B4 Phiếu trả NCC | Thành | #29 |
| TK | Tồn kho | B2 Tồn, B3 Phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý, kiểm hàng về) | Thành | #29 |
| TH | Trả hàng | D3 Yêu cầu trả | Khoa | #31 |
| TI | Tiền | D4.1 Sổ tiền và lãi theo đơn, D4.2 Trạng thái thanh toán của đơn, D4.3 Đối soát, D4.4 Phiên bản cấu hình phí, thuế, ngưỡng lệch | Thành | #29 |

Rà chéo toàn bộ story theo màn FE và ca kiểm thử: Khoa, #32. Kết quả rà ghi ở mục 8.

## 6. Story theo epic

### 6.1 CT. Công ty và người dùng

> Khoa, #30. Chưa viết.

### 6.2 SP. Sản phẩm và giá

> Khoa, #30. Chưa viết.

### 6.3 GH. Gian hàng và lên sàn

> Thành, #27. Chưa viết.

### 6.4 DH. Đơn và kiện

> Thành, #28. Chưa viết.

### 6.5 NH. Nhập hàng

> Thành, #29. Chưa viết. `US-NH-01` ở mục 2.1 là ví dụ, sẽ chuyển vào đây.

### 6.6 TK. Tồn kho

> Thành, #29. Chưa viết.

### 6.7 TH. Trả hàng

> Khoa, #31. Chưa viết.

### 6.8 TI. Tiền

> Thành, #29. Chưa viết.

## 7. Ngoài phạm vi giai đoạn này

Không viết story cho các phần dưới đây. Report để chúng ở mục Hướng phát triển.

- Hộp thư chung và tạo đơn từ hội thoại.
- Thanh toán qua mã QR hoặc link: VNPay, MoMo, ZaloPay, VietQR. Code cổng thanh toán còn trong repo nhưng không thuộc luồng MVP.
- Trợ lý AI cho người bán. Riêng nhập sản phẩm từ file bằng AI (commerio-backend#121) vẫn thuộc MVP, viết trong epic SP.
- Các phần `25` §13 để sau MVP: nhiều kho, tách kiện trong app, combo trừ tồn theo thành phần, lô và hạn dùng, tồn đệm theo sàn, kiểm hàng mù, đơn bán tại chỗ, hoá đơn điện tử.

Trả hàng (D3) và dòng tiền, đối soát (D4) **thuộc MVP** theo quyết định 26/10/2026, nên có epic TH và TI.

## 8. Kết quả rà

> Khoa, #32. Điền khi các epic đã viết xong.
