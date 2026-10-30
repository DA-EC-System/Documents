# Epic TH: Trả hàng

> Đối tượng vòng đời: **D3** (yêu cầu trả), cùng phiếu kiểm hàng về (**B3b**). Issue: DA-EC-System/Documents#31. Khung chung và mẫu story: `27`.
> Căn cứ: `25` §7.3 (phiếu kiểm hàng về), §9 (yêu cầu trả), §10.1–10.2 (tiền), §12 E62, E65–E71; `21` §20 (hợp đồng API); `kiem-thu/ca-theo-so-do.md` mục D3, B3b; `kiem-thu/ma-tran-quyen.md`.
> Hiện trạng đối chiếu code ngày 30/10/2026.

Phạm vi: khách trả **sau khi đã nhận hàng**. Sàn quyết định phần lớn; app ghi nhận, xử lý phần hàng về kho và phần tiền.

Giáp ranh với epic khác:
- Khách huỷ đơn trước khi giao (cờ `cancel_requested`, `21` §19.3), kiện giao thất bại rồi hoàn về (`returning → returned`, sự kiện `fulfillment.package_returned`): **DH**.
- Phiếu trả NCC, phiếu xuất huỷ sinh ra từ phiếu kiểm hàng về: **NH**, **TK**.
- Khớp quyết toán thật của sàn: **TI**.

Hiện trạng chung:
- FE có đủ màn: danh sách, chi tiết, quét nhận, kiện không khớp, phiếu kiểm hàng về. Tất cả chạy trên mock; mock phiếu kiểm hàng về chưa theo bảng biến động `25` §7.3 (lúc nhận chưa cộng chờ xử lý, lúc ghi sổ mới cộng phần hỏng và trả NCC vào chờ xử lý).
- BE mới có bảng `sales.return_requests`, `sales.return_request_lines`, loại phiếu `return_inspection` trong `inventory.stock_document_kind`, và cờ `return_requested` trên đơn. **Chưa có route `/returns`, chưa có route phiếu kho.**
- Cờ `return_requested` của BE đang coi yêu cầu `refund_only` là còn mở (`order-views.ts`, chỉ loại `rejected`, `closed`); theo `21` §20 yêu cầu mở chỉ gồm `requested`, `awaiting_return`, `received`.
- Phân hệ tiền đã có hàm ghi sổ cho `sales.return_refunded`, `inventory.return_inspected`, nhưng **chưa module nào phát các sự kiện này**.

## Vai trò

| Vai trò | Quyền | Làm gì |
|---|---|---|
| CEO, Admin, Sale | `sales.return.view`, `sales.return.process` | Xem, chấp nhận, từ chối, hoàn tiền, ghi nhận sàn phân xử, khách không gửi hàng |
| Kho | `sales.return.view`, `fulfillment.order.process`, `inventory.receipt.create` | Quét nhận hàng trả, xử lý kiện không khớp, lập và ghi sổ phiếu kiểm hàng về |
| Mua hàng | | Không thấy yêu cầu trả |
| Hệ thống (sàn) | | Tạo yêu cầu, khách rút yêu cầu, đóng yêu cầu khi phiếu kiểm hàng về ghi sổ |

## Danh sách

| Mã | Story | Vai trò | Route FE | Hiện trạng |
|---|---|---|---|---|
| US-TH-01 | Nhận yêu cầu trả từ sàn | Hệ thống, Sale | `/c/:companyId/sales/returns` | FE có (mock); BE chưa có |
| US-TH-02 | Lập yêu cầu trả cho đơn tạo tay | Sale | `/c/:companyId/sales/orders/:orderId` | FE có (mock); BE chưa có |
| US-TH-03 | Chấp nhận, từ chối, hoàn tiền không trả hàng | Sale | `/c/:companyId/sales/returns/:returnId` | FE có (mock); BE chưa có |
| US-TH-04 | Ghi nhận sàn phân xử cho khách | Sale | `/c/:companyId/sales/returns/:returnId` | FE có (mock); BE chưa có |
| US-TH-05 | Đóng yêu cầu khi khách không gửi hoặc rút | Sale, Hệ thống | `/c/:companyId/sales/returns/:returnId` | FE có (mock); BE chưa có |
| US-TH-06 | Quét nhận hàng trả | Kho | `/c/:companyId/sales/returns` | FE có (mock); BE chưa có |
| US-TH-07 | Xử lý kiện trả không khớp yêu cầu | Kho | `/c/:companyId/sales/returns?tab=unmatched` | FE có (mock); BE chưa có |
| US-TH-08 | Kiểm hàng về và chia hướng xử lý | Kho, CEO | `/c/:companyId/inventory/documents/:docId` | FE có (mock); BE chưa có route phiếu kho |
| US-TH-09 | Tiền của đơn khi có trả hàng | CEO | `/c/:companyId/sales/orders/:orderId` | Hàm ghi sổ có; chưa có nguồn phát sự kiện |

Để sau, nhóm xét lại khi implement (chưa viết story):
- Làm việc với API sàn thật (`21` §20.1, còn là đề xuất 28/10/2026): từ chối yêu cầu sàn theo danh mục lý do và ảnh bắt buộc (`PlatformRejectDialog`), lịch sử trạng thái sàn, báo sàn đã nhận hàng khi quét khớp (`confirmDelivery`).
- Khách gửi trả thành nhiều kiện: `25` §9 cho kiện sau quét thêm vào phiếu nháp, nhưng `21` §20 trả 409 `return_not_awaiting` khi yêu cầu đã `received`.
- Lập phiếu kiểm hàng về thủ công cho kiện lạ đã bỏ qua (`25` §9): FE chỉ cho lập tay kiểm kê, xuất huỷ, chuyển chờ xử lý; hợp đồng chưa có API.
- Dòng phiếu kiểm hàng về chưa ghép SKU: phần bán lại chỉ ghi sổ được sau khi ghép (`25` §7.3).
- Phí khi hoàn, trả (phí không được hoàn, ship chiều về) lúc yêu cầu trả đóng (`25` §10.1); `21` §20 để phí trả hàng ở sổ tiền (§21).
- Khiếu nại ĐVVC hoặc sàn khi hàng về thiếu, sai: story chỉ bật cờ, chưa có luồng khiếu nại.

---

### US-TH-01 Nhận yêu cầu trả từ sàn

**Là** Sale, **tôi muốn** yêu cầu trả của khách trên sàn tự về app và gắn đúng đơn, dòng, kiện, **để** không phải vào từng Seller Center để theo dõi.

- Route: `/c/:companyId/sales/returns` (`ReturnListPage`), thẻ trả hàng ở chi tiết đơn (`OrderReturnsCard`). API: `GET /returns`, `GET /returns/:id`.
- Quyền: `sales.return.view`.
- Căn cứ: `25` §9 "Gắn với đơn", E65, E67; `21` §20 (việc `return.requested`, hạn 2 ngày).

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Đơn sàn có kiện `delivered` | Sàn báo yêu cầu trả 1 trong 2 áo | Yêu cầu `requested` gắn dòng áo, số lượng 1, kiện chứa nó; đơn bật cờ "Có yêu cầu trả"; sinh việc hạn 2 ngày |
| 2 | Kiện còn `in_transit`, `self_delivering` hoặc `delivery_failed` | Sàn báo yêu cầu trả | Vẫn nhận; kiện nhảy sang `delivered`, bật cờ Cần xử lý |
| 3 | Kiện đang `returning` hoặc `lost` | Sàn báo yêu cầu trả | Kiện giữ nguyên; yêu cầu và đơn bật cờ Cần xử lý |
| 4 | Kiện đã `returned` | Sàn báo yêu cầu trả | Kiện giữ nguyên; yêu cầu bật cờ Cần xử lý; **không** sinh phiếu kiểm hàng về lần nữa |
| 5 | Đơn `processing` có yêu cầu đang mở | Mọi kiện đã dừng | Đơn chưa `completed` |
| 6 | Đơn đã `completed` | Yêu cầu tới muộn (E65) | Gắn vào đơn, chỉ cho phần trong kiện đã giao; đơn giữ `completed`, chỉ bật cờ |
| 7 | Mua hàng | Mở `/sales/returns` | Không thấy menu; API 403 |

### US-TH-02 Lập yêu cầu trả cho đơn tạo tay

**Là** Sale, **tôi muốn** lập yêu cầu trả cho đơn bán ngoài sàn, **để** hàng khách gửi lại cũng đi qua kiểm hàng về như đơn sàn.

- Route: `/c/:companyId/sales/orders/:orderId` (`OrderReturnsCard`). API: `GET /returns/returnable`, `POST /returns`.
- Quyền: `sales.return.process`.
- Căn cứ: `21` §20.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Đơn tạo tay đã giao 3 cái | Lập yêu cầu trả 2 cái, có lý do | Yêu cầu `requested` |
| 2 | Đã có yêu cầu khác trả 2 cái | Xem số trả được | Còn 1; yêu cầu bị từ chối hoặc khách rút không tính |
| 3 | Nhập vượt số đã giao | Lưu | 422 `return_exceeds_delivered` ở dòng đó |
| 4 | Đơn từ sàn | Lập tay | 422 `marketplace_return` |

### US-TH-03 Chấp nhận, từ chối, hoàn tiền không trả hàng

**Là** Sale, **tôi muốn** quyết định trên từng yêu cầu, **để** khách nhận được kết quả trong hạn và kho biết hàng nào sắp về.

- Route: `/c/:companyId/sales/returns/:returnId` (`ReturnDetailPage`). API: `POST /returns/:id/accept`, `/reject`, `/refund-only` (kèm `version`).
- Quyền: `sales.return.process`.
- Căn cứ: `25` §9, E69. Ca kiểm thử: D3-01…D3-03, D3-01q…D3-03q, D3-02r, D3-X01, D3-X02, D3-X04, D3-X06.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Yêu cầu `requested` | Chấp nhận | `awaiting_return` (D3-01) |
| 2 | Yêu cầu `requested` | Từ chối, có lý do | `rejected` (D3-02) |
| 3 | Từ chối không ghi lý do | Gửi | 422 `reason_required` (D3-02r) |
| 4 | Yêu cầu `requested` | Hoàn tiền, khách giữ hàng | `refund_only`, kết thúc; không đổi tồn; ghi hoàn tiền khách (US-TH-09) (D3-03, E69) |
| 5 | Kho, Mua hàng | Gọi chấp nhận, từ chối, hoàn tiền | 403 `forbidden` (D3-01q…D3-03q) |
| 6 | Hai người xử lý cùng lúc | Người sau gửi | 409 `version_conflict` kèm bản mới nhất |
| 7 | Yêu cầu `requested` | Gọi `receive`, `no_show`, `close`, `platform_reopen`, `platform_refund` | 409 `invalid_transition` (D3-X01) |
| 8 | Yêu cầu `awaiting_return` | Gọi chấp nhận, từ chối, hoàn tiền, `platform_*`, `close` | 409 `invalid_transition` (D3-X02) |
| 9 | Yêu cầu `refund_only` hoặc `closed` | Gọi mọi thao tác | 409 `invalid_transition` (D3-X04, D3-X06) |
| 10 | Yêu cầu `rejected` hoặc `refund_only` | Xét hoàn tất đơn | Không tính là yêu cầu đang mở |

### US-TH-04 Ghi nhận sàn phân xử cho khách

**Là** Sale, **tôi muốn** ghi lại khi sàn xử cho khách sau khi shop đã từ chối, **để** trạng thái trong app khớp với sàn.

- Route: `/c/:companyId/sales/returns/:returnId` (`ReturnDetailPage`, nút sàn xử trả hàng và sàn xử hoàn tiền). API: `POST /returns/:id/platform-reopen`, `/platform-refund`.
- Quyền: `sales.return.process`.
- Căn cứ: `25` §9, E66. Ca kiểm thử: D3-04, D3-05, D3-04q, D3-05q, D3-04g, D3-05g, D3-X03.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Yêu cầu sàn `rejected` | Sàn xử khách trả hàng | `awaiting_return` (D3-04) |
| 2 | Yêu cầu sàn `rejected` | Sàn xử hoàn tiền | `refund_only` (D3-05) |
| 3 | Yêu cầu tạo tay `rejected` | Gọi hai thao tác trên | 409 `not_marketplace` (D3-04g, D3-05g) |
| 4 | Đơn đã `completed` | Sàn mở lại | Đơn giữ `completed`, chỉ bật cờ |
| 5 | Kho, Mua hàng | Gọi | 403 `forbidden` (D3-04q, D3-05q) |
| 6 | Yêu cầu `rejected` | Gọi chấp nhận, từ chối, hoàn tiền, `receive`, `no-show`, `close`, `buyer_cancel` | 409 `invalid_transition` (D3-X03) |

### US-TH-05 Đóng yêu cầu khi khách không gửi hoặc rút

**Là** Sale, **tôi muốn** đóng yêu cầu khi khách không gửi hàng, và để hệ thống tự đóng khi khách rút, **để** danh sách chỉ còn việc thật.

- Route: `/c/:companyId/sales/returns/:returnId`. API: `POST /returns/:id/no-show`; khách rút đi qua đồng bộ sàn.
- Quyền: `sales.return.process` (`no-show`).
- Căn cứ: `25` §9, E70. Ca kiểm thử: D3-07, D3-09, D3-10, D3-07q, D3-07r, D3-09x, D3-10x.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Yêu cầu `awaiting_return` | Ghi "khách không gửi hàng", có lý do | `closed`, `closeResult = no_show`; không đổi tồn, không hoàn tiền (D3-07) |
| 2 | Không ghi lý do | Gửi | 422 `reason_required` (D3-07r) |
| 3 | Yêu cầu `requested` hoặc `awaiting_return` | Sàn báo khách rút hoặc sàn tự đóng | `closed`, `closeResult = buyer_cancelled` (D3-09, D3-10) |
| 4 | Người dùng | Gọi `buyer_cancel` | 409 `invalid_transition` (D3-09x, D3-10x) |
| 5 | Kho, Mua hàng | Gọi `no-show` | 403 `forbidden` (D3-07q) |

### US-TH-06 Quét nhận hàng trả

**Là** Kho, **tôi muốn** quét mã trên kiện hàng trả về, **để** app tự tìm yêu cầu và mở phiếu kiểm hàng về.

- Route: `/c/:companyId/sales/returns` (`ReceiveReturnDialog`). API: `POST /returns/receive` (`{ code }`: mã yêu cầu, mã vận đơn chiều về hoặc mã đơn).
- Quyền: `fulfillment.order.process`.
- Căn cứ: `25` §7.3, §9. Ca kiểm thử: D3-06, D3-06q.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Yêu cầu `awaiting_return` | Quét mã vận đơn chiều về | `received`; sinh phiếu kiểm hàng về nháp; chờ xử lý tăng theo số quét (D3-06) |
| 2 | Yêu cầu chưa ở `awaiting_return` | Quét khớp | 409 `return_not_awaiting` |
| 3 | Mã không khớp yêu cầu nào | Quét | Kiện vào chờ xử lý, thành kiện không khớp (US-TH-07) |
| 4 | Admin, Sale, Mua hàng | Gọi nhận | 403 `forbidden` (D3-06q) |

### US-TH-07 Xử lý kiện trả không khớp yêu cầu

**Là** Kho, **tôi muốn** giữ kiện trả về không khớp yêu cầu nào ở chờ xử lý rồi gắn vào yêu cầu khi sàn mở, **để** hàng không bị nhập hai lần hay thất lạc trong kho.

- Route: `/c/:companyId/sales/returns?tab=unmatched` (`UnmatchedParcels`). API: `GET /returns/unmatched`, `POST /returns/unmatched/:id/attach`, `/dismiss`.
- Quyền: `sales.return.view` (xem); `fulfillment.order.process` (gắn, bỏ qua).
- Căn cứ: `25` §9 "Kiện trả về không khớp", E71; `21` §20 (việc `return.unmatched`, hạn 24 giờ).

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Kiện quét không khớp | Lưu | Vào chờ xử lý, cờ Cần xử lý, sinh việc hạn 24 giờ |
| 2 | Yêu cầu sàn mở sau cho kiện này đã ở `awaiting_return` | Gắn kiện vào yêu cầu | Yêu cầu sang `received` **không quét lại, không cộng chờ xử lý lần nữa** |
| 3 | Yêu cầu chưa ở `awaiting_return` | Gắn | 409 `return_not_awaiting` |
| 4 | Kiện đã gắn hoặc đã bỏ qua | Gắn lại | 409 `parcel_resolved` |
| 5 | Kiện không thuộc yêu cầu nào | Bỏ qua, có lý do | Kiện `dismissed` |
| 6 | Bỏ qua không ghi lý do | Gửi | 422 |

### US-TH-08 Kiểm hàng về và chia hướng xử lý

**Là** Kho, **tôi muốn** kiểm từng món hàng trả và chọn bán lại, hỏng hay trả NCC, **để** tồn khả dụng chỉ tăng với hàng còn bán được.

- Route: `/c/:companyId/inventory/documents/:docId` (`StockDocPage`, loại `return_inspection`). API: **BE chưa có route phiếu kho**.
- Quyền: `inventory.receipt.create`.
- Căn cứ: `25` §7.3 "Phiếu kiểm hàng về", E62, E68. Ca kiểm thử: B3b-01…B3b-04, B3b-01q…B3b-04q, B3b-01g, B3b-02g, B3b-03p, B3b-04p, B3b-04r, B3b-X01…X03; D3-08, D3-08x, D3-X05.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Phiếu nháp, dòng quét 2 | Chia bán lại 1, hỏng 1, không thiếu, ghi sổ | Bán lại → tồn thực +1, chờ xử lý −1; hỏng → sinh phiếu xuất huỷ (B3b-01) |
| 2 | Hàng lỗi sản xuất | Chia trả NCC rồi ghi sổ | Sinh phiếu trả NCC nháp (E68) |
| 3 | Dự kiến 2, quét 1 | Ghi sổ | 409 `shortage_needs_review`; phải gửi duyệt (B3b-01g) |
| 4 | Có phần thiếu | Gửi duyệt | `pending`; bật cờ khiếu nại (B3b-02, E62) |
| 5 | Không có phần thiếu | Gửi duyệt | 409 `no_shortage` (B3b-02g) |
| 6 | Phiếu `pending` | Chính người lập duyệt hoặc yêu cầu kiểm lại | 409 `second_person_required` (B3b-03p, B3b-04p) |
| 7 | Phiếu `pending` | Người thứ hai (CEO hoặc Kho khác) duyệt | Ghi sổ (B3b-03) |
| 8 | Phiếu `pending` | Người thứ hai yêu cầu kiểm lại, có lý do | Về `draft` (B3b-04) |
| 9 | Phiếu `pending` | Yêu cầu kiểm lại không lý do | 422 `reason_required` (B3b-04r) |
| 10 | Quét được SKU khác SKU dự kiến | Ghi | Ghi vào dòng SKU thực nhận; dòng dự kiến tính là thiếu; không rõ SKU thì vào hỏng |
| 11 | Phiếu của yêu cầu trả ghi sổ | | Yêu cầu `received → closed`, `closeResult = inspected` (D3-08) |
| 12 | Yêu cầu `received` | Người dùng gọi `close` hoặc thao tác khác | 409 `invalid_transition` (D3-08x, D3-X05) |
| 13 | Admin, Sale, Mua hàng | Ghi sổ, gửi duyệt, duyệt, yêu cầu kiểm lại | 403 `forbidden` (B3b-01q…B3b-04q) |
| 14 | Thao tác sai trạng thái (`approve`/`reject` khi nháp, `post`/`submit` khi chờ duyệt, mọi thao tác khi đã ghi sổ) | Gọi | 409 `invalid_transition` (B3b-X01…X03) |
| 15 | Hàng ở chờ xử lý quá 7 ngày chưa có phiếu xử lý | | Nhắc Kho |

### US-TH-09 Tiền của đơn khi có trả hàng

**Là** CEO, **tôi muốn** lãi của đơn tự tính lại khi có hoàn tiền hay hàng trả, **để** thấy đúng đơn đó lời hay lỗ.

- Route: `/c/:companyId/sales/orders/:orderId` (thẻ tiền của đơn), báo cáo lãi (TI).
- Quyền: xem tiền khi có ít nhất một quyền `finance.config.*`, `finance.settlement.*` hoặc `finance.invoice.view` (`21` §21.0); giá vốn chỉ CEO (`inventory.cost.view`).
- Căn cứ: `25` §10.1 "Đơn huỷ, hoàn, trả", §10.2; `21` §20 dòng "Tiền" (thời điểm ghi hoàn tiền theo `21`).
- Hiện trạng: `finance/service/ledger.ts` có `recordReturnRefunded`, `recordReturnInspected`; chưa module nào phát sự kiện tương ứng. FE `OrderProfitCard` kiểm quyền `finance.ledger.view`, quyền này chưa có trong danh mục (`26` Q3).

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Yêu cầu trả 1 áo giá 200.000 | Sang `refund_only`, hoặc đóng sau kiểm hàng về | Ghi dòng "hoàn tiền khách" −200.000, nhãn Ước tính |
| 2 | Kiểm hàng về: bán lại 1 | Ghi sổ | Giá vốn của đơn giảm `min(bán lại, số trả) × giá vốn trên dòng kiện đã giao` (dòng đơn ở nhiều kiện thì bình quân gia quyền) |
| 3 | Kiểm hàng về: hỏng 1 | Ghi sổ | Giá vốn của phần hỏng vẫn tính vào đơn |
| 4 | Yêu cầu đóng do khách không gửi hoặc rút | | Không ghi hoàn tiền |
| 5 | Dòng tiền đã ghi | Có sai | Không sửa dòng cũ; ghi dòng điều chỉnh (T1) |
| 6 | Lãi gộp sau hoàn thấp hơn đáy | Xem đơn | Cờ "Dưới đáy thực tế" |
