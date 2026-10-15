# Thiết kế kiến trúc nghiệp vụ

Bản v0.1, viết ngày 22/09/2026. Tài liệu chốt cách chia phân hệ, mô hình chứng từ và các luồng nghiệp vụ. Phạm vi lấy từ `docs/00-de-tai.md`. Nghiệp vụ tham chiếu Odoo 19 qua `docs/01-nghien-cuu-odoo.md`.

Tài liệu không bàn thư viện, cấu trúc thư mục hay cách triển khai. Stack đã cố định trong đề bài, và những quyết định dưới đây đúng với bất kỳ stack nào.

Đây là bản đề xuất của một người thiết kế. Mục 16 liệt kê chỗ chưa chốt.

> **Phạm vi đã đổi ngày 26/09/2026, bản này chưa sửa theo.** Xem `05-pham-vi-chuc-nang.md` §3. Ba chỗ trong tài liệu này đã cũ:
> - Không còn website bán hàng, giỏ hàng, tài khoản khách hàng. Luồng ở §5 bắt đầu từ giỏ hàng; cột Khách hàng trong bảng quyền §11 không còn.
> - Thêm phân hệ **Logistics** (nhà cung cấp, yêu cầu mua, đơn mua, nhận hàng sinh phiếu nhập). Quyết định "Phiếu mua hàng: đang bỏ" ở §16 và mục mua hàng ở §15 không còn đúng.
> - Thêm phân hệ Channel, Inbox, Report, Assistant. Hệ thống có nhiều công ty.

## 1. Bốn quyết định nền

Bốn điều này quyết định hình dáng của toàn bộ phần còn lại. Sai một cái thì sửa rất đắt về sau.

### 1.1 Một thao tác nghiệp vụ sinh nhiều chứng từ

Đơn hàng không giữ trạng thái giao hàng. Đơn hàng cũng không giữ trạng thái thanh toán. Ba chuyện đó là ba bản ghi: `Order`, `StockIssue`, `Invoice`, cộng thêm `PaymentTransaction` cho mỗi lần thử trả tiền.

Lý do là vòng đời của chúng lệch nhau. Một đơn có thể giao hai lần vì thiếu hàng. Một đơn có thể thử trả tiền bốn lần mới thành công. Một đơn trả hàng một phần thì kho và tiền đi hai hướng khác nhau. Nhồi hết vào một trường `status` trên `Order` thì tới tuần thứ sáu sẽ phải đập đi.

Hệ quả thiết kế: mỗi chứng từ có máy trạng thái riêng, mục 10.

### 1.2 Nháp không đụng sổ

Chứng từ nháp không sinh hệ quả. Hoá đơn nháp không tạo công nợ. Phiếu kho nháp không ảnh hưởng tồn dự báo. Giỏ hàng không giữ hàng.

Sang trạng thái ghi sổ thì chứng từ bị khoá. Muốn sửa phải kéo về nháp nếu còn được phép, hoặc phát hành chứng từ đảo. Số chứng từ cấp lúc ghi sổ, không cấp lúc tạo bản nháp, nếu không dải số sẽ thủng lỗ chỗ vì mọi giỏ hàng bỏ dở đều đã ăn mất một số.

### 1.3 Tồn kho là sổ, không phải biến đếm

Không có trường `quantity` nào để tăng giảm. Mọi biến động tồn là một `StockMove` từ vị trí này sang vị trí kia. Nhập hàng là move từ vị trí nhà cung cấp vào kho. Bán là move từ kho sang vị trí khách. Kiểm kê thừa là move từ vị trí ảo vào kho.

Đổi lại được hai thứ. Mọi chênh lệch tồn truy được ra chứng từ gây ra nó. Và báo cáo tồn tại một thời điểm bất kỳ tính được bằng cách cộng dồn move tới thời điểm đó.

Con số tồn hiển thị trên biến thể là kết quả tổng hợp. Nó có thể cache, nhưng không phải nguồn sự thật.

### 1.4 Mọi chuyển trạng thái đi qua một cửa

Không nơi nào trong code được viết thẳng `order.status = 'shipped'`. Mỗi loại chứng từ có đúng một hàm chuyển trạng thái. Hàm đó tra bảng chuyển hợp lệ, chạy điều kiện tiền đề, ghi trạng thái mới, ghi một dòng `StateTransition` gồm ai bấm và lúc nào, rồi phát một sự kiện.

Bảng lịch sử này phục vụ ba việc: truy vết khi lệch số, màn hình timeline cho khách, và biểu đồ trong báo cáo tổng kết.

## 2. Bản đồ phân hệ

Mười phân hệ. Cột phụ thuộc đọc là "gọi sang", chiều ngược lại bị cấm.

| Phân hệ | Sở hữu dữ liệu gì | Phụ thuộc |
|---|---|---|
| Identity | `User`, `Role`, `Session`, `Customer` | không |
| Catalog | `Category`, `Product`, `ProductVariant`, `Attribute`, `AttributeValue`, `Media` | không |
| Pricing | `Pricelist`, `PricelistItem` | Catalog |
| Inventory | `Location`, `StockMove`, `StockLevel`, `StockReceipt`, `StockIssue`, `Reservation`, `ReorderRule` | Catalog |
| Sales | `Order`, `OrderLine`, `Address` | Catalog, Pricing, Inventory, Identity |
| Fulfillment | không sở hữu bảng riêng, điều phối `Order` với `StockIssue` | Sales, Inventory |
| Finance | `Invoice`, `InvoiceLine`, `CreditNote`, `Payment` | Sales |
| Payment | `PaymentTransaction`, adapter từng cổng | Finance |
| Notification | `Notification`, kênh đẩy | không, chỉ nghe sự kiện |
| Platform | `Sequence`, `StateTransition`, `AuditLog`, `OutboxMessage` | không |

Hai chỗ dễ làm sai.

Inventory không được biết `Order` là gì. Nó nhận lệnh `reserve(variantId, qty, owner)` với `owner` là một tham chiếu mờ dạng `{ type, id }`. Phiếu xuất cũng chỉ mang trường `origin` cùng dạng. Nhờ vậy sau này thêm nguồn xuất khác, ví dụ xuất huỷ hay xuất mẫu, không phải sửa Inventory.

Notification không được ai gọi trực tiếp. Nó chỉ tiêu thụ sự kiện ở mục 12. Nếu Sales gọi thẳng Notification thì mọi thay đổi về nội dung thông báo sẽ kéo theo sửa Sales.

## 3. Đồ thị chứng từ

Bảy loại chứng từ, nối nhau bằng khoá, không bao giờ xoá.

```
Order ──────┬──> StockIssue ──> StockMove
            │         │
            │         └──(giao thiếu)──> StockIssue (backorder)
            │
            └──> Invoice ──> Payment <── PaymentTransaction
                    │
                    └──> CreditNote

StockReceipt ──> StockMove        (nhập hàng, không gắn Order)
```

`Order` là gốc của chuỗi bán. `StockReceipt` đứng riêng vì đồ án nhập kho tay, không có đơn mua.

Huỷ là một trạng thái, không phải lệnh xoá. Một đơn bị huỷ vẫn nằm đó với đủ dòng, đủ lịch sử, đủ giao dịch thanh toán thất bại. Đây là điều kiện để đối soát về sau.

## 4. Mô hình dữ liệu logic

Chỉ liệt kê thực thể với quan hệ. ERD chi tiết thuộc về tài liệu SRS.

Catalog tách hai tầng theo đúng Odoo. `Product` giữ tên, mô tả, ảnh, danh mục. `ProductVariant` giữ SKU, phụ giá theo thuộc tính, và là đơn vị duy nhất được đếm tồn. Một sản phẩm không có thuộc tính nào vẫn sinh đúng một biến thể mặc định, để phần còn lại của hệ thống chỉ phải biết một loại đối tượng.

`Attribute` cùng `AttributeValue` sinh ra tổ hợp biến thể lúc lưu sản phẩm. Sinh ngay, không sinh động, vì sinh động kéo theo cả một lớp giải quyết tồn kho ảo.

Sales giữ `Order` với `OrderLine`. Mỗi dòng ghi cứng bốn thứ tại thời điểm thêm vào giỏ: biến thể, số lượng, đơn giá đã áp bảng giá, tên hiển thị. Giá không đọc lại từ `ProductVariant` khi render đơn cũ, nếu không đơn năm ngoái sẽ tự đổi tổng tiền khi admin sửa giá.

Mỗi `OrderLine` giữ thêm hai con số chạy dần: `deliveredQty` và `invoicedQty`. Hai con số này là thứ cho phép giao một phần và xuất hoá đơn một phần mà không cần bảng phụ.

Finance giữ `Invoice` trỏ về `Order`, `Payment` trỏ về `Invoice`, `CreditNote` trỏ về `Invoice` gốc. `PaymentTransaction` nằm ở phân hệ Payment và trỏ về `Invoice`, không trỏ về `Order`. Một hoá đơn chịu được nhiều giao dịch.

## 5. Luồng bán hàng tới thu tiền

Đây là luồng xương sống. Bảng dưới đọc theo hàng, mỗi hàng là một bước.

| Bước | Ai làm | Chứng từ sinh ra | Tác động kho | Tác động tiền |
|---|---|---|---|---|
| Thêm vào giỏ | Khách | `Order` trạng thái `cart` | không | không |
| Checkout | Khách | giữ nguyên `Order`, sang `pending_payment` | giữ hàng có hạn | không |
| Trả tiền | Cổng thanh toán | `PaymentTransaction` | không | ghi nhận đã thu |
| Xác nhận | Hệ thống hoặc Sale | `Order` sang `confirmed` | giữ hàng chuyển thành chắc | không |
| Duyệt đơn | Sale | `StockIssue` trạng thái `draft` | không | không |
| Soạn hàng | Kho | `StockIssue` sang `ready` | không | không |
| Validate phiếu | Kho | `StockMove` sang `done` | trừ tồn thực, nhả phần giữ | không |
| Xuất hoá đơn | Sale | `Invoice` trạng thái `draft` rồi `posted` | không | sinh công nợ |
| Đối chiếu | Hệ thống | `Payment` gắn vào `Invoice` | không | công nợ về không |

Vài chỗ cần nói rõ.

Giỏ hàng là đơn nháp có chủ, không phải bảng riêng. Khách chưa đăng nhập thì đơn gắn với một khách vãng lai định danh bằng cookie, hợp nhất vào tài khoản thật khi khách đăng nhập. Nhờ giỏ là đơn, việc đếm giỏ bỏ quên chỉ còn là một truy vấn theo trạng thái với mốc thời gian.

Giữ hàng xảy ra lúc checkout, không phải lúc thanh toán xong. Nếu chờ tới lúc tiền về thì khách trả tiền xong mới bị báo hết hàng, và khi đó phải hoàn tiền. Đổi lại, phần giữ phải có hạn, mục 7.3.

Thanh toán chuyển khoản tay thì đơn nằm ở `pending_payment` cho tới khi Sale thấy tiền rồi bấm xác nhận. Đây là lý do bước xác nhận không gộp vào bước trả tiền.

Chính sách xuất hoá đơn theo số lượng đã giao. Hoá đơn ra sau khi phiếu xuất validate, lấy `deliveredQty` làm số lượng. Chọn cách này vì nó khớp với luồng thương mại điện tử giao rồi mới chốt, và vì nó bắt buộc `deliveredQty` phải đúng, tức là kiểm tra chéo được phân hệ kho.

## 6. Thanh toán và webhook

Bốn cổng theo đề bài là VNPay, MoMo, ZaloPay, VietQR. Chúng khác nhau ở định dạng chữ ký và tên tham số. Chúng giống nhau ở hình dạng luồng.

Một interface chung, bốn adapter. Interface cần bốn hàm: tạo yêu cầu thanh toán, xác minh chữ ký của một thông điệp gọi về, ánh xạ mã trạng thái của cổng sang trạng thái nội bộ, và truy vấn lại giao dịch khi nghi ngờ.

Ba luật của phần này.

Trình duyệt quay về không phải bằng chứng. Người dùng có thể đóng tab, có thể sửa URL, có thể mất mạng đúng lúc. Trang kết quả chỉ hiển thị trạng thái đang có và hỏi lại máy chủ sau vài giây. Nguồn sự thật là thông điệp cổng gửi trực tiếp về máy chủ.

Webhook phải chịu được gọi trùng. Cổng nào cũng có thể gửi lại cùng một thông điệp. Khoá chống trùng đặt trên mã giao dịch của cổng, kiểm tra trước khi xử lý. Gọi lần thứ hai trả về đúng kết quả lần đầu, không sinh thêm `Payment` nào.

Webhook chỉ được đổi trạng thái `PaymentTransaction`. Việc hoá đơn thành đã trả và đơn hàng thành đã xác nhận là hệ quả, do một handler nghe sự kiện `payment.succeeded` thực hiện. Tách ra vì handler đó còn phải chạy được khi Sale xác nhận tiền chuyển khoản bằng tay.

Số tiền phải khớp trước khi chấp nhận. Chữ ký hợp lệ nhưng số tiền lệch thì ghi nhận giao dịch ở trạng thái cần xem lại, không tự động xác nhận đơn.

## 7. Kho

### 7.1 Vị trí

Tối thiểu bốn vị trí: `vendor`, `internal`, `customer`, `inventory_loss`. Ba cái ngoài `internal` là vị trí ảo, chúng tồn tại để mọi move đều có hai đầu.

Nhập hàng là move `vendor` sang `internal`. Bán là `internal` sang `customer`. Trả hàng là `customer` sang `internal`. Kiểm kê lệch là move giữa `inventory_loss` và `internal`, chiều nào tuỳ thừa hay thiếu.

Đồ án làm một kho. Cấu trúc vị trí nhiều cấp để sau, nhưng kiểu vị trí thì phải có ngay, nếu không luồng trả hàng sẽ không mô tả được.

### 7.2 Ba con số tồn

Trộn ba con số này là lỗi phổ biến nhất trong phần kho.

| Con số | Công thức | Dùng ở đâu |
|---|---|---|
| Tồn thực | tổng move đã `done` vào trừ ra khỏi `internal` | báo cáo kho, kiểm kê |
| Đã giữ | tổng `Reservation` còn hiệu lực | nội bộ, không hiển thị cho khách |
| Còn bán được | tồn thực trừ đã giữ | trang sản phẩm, kiểm tra lúc checkout |
| Tồn dự báo | tồn thực trừ đã giữ cộng hàng đang về | cảnh báo ngưỡng, quyết định nhập thêm |

Trang sản phẩm đọc con số thứ ba. Cảnh báo ngưỡng chạy trên con số thứ tư. Nếu cảnh báo chạy trên tồn thực thì hệ thống sẽ kêu thiếu hàng trong khi phiếu nhập đã về tới cửa.

### 7.3 Giữ hàng

`Reservation` là một bản ghi riêng, gồm biến thể, số lượng, chủ sở hữu, hạn hết hiệu lực. Không phải một trường trên biến thể.

Tạo lúc checkout với hạn mặc định mười lăm phút. Đơn trả tiền thành công thì hạn bị gỡ, phần giữ thành chắc cho tới khi phiếu xuất validate. Đơn quá hạn thì một tác vụ nền nhả phần giữ và đưa đơn về `cart` hoặc `cancelled`.

Chỗ này là điểm tranh chấp duy nhất của toàn hệ thống. Hai khách bấm mua món cuối cùng cách nhau vài mili giây. Đọc tồn rồi mới ghi là hỏng, vì giữa hai bước có người khác chen vào. Cách làm: ghi có điều kiện, chỉ thành công khi số còn bán được vẫn đủ tại đúng thời điểm ghi. Thất bại thì báo hết hàng, không thử lại.

### 7.4 Giao thiếu

Kho validate phiếu xuất với số lượng ít hơn đặt. Hệ thống hỏi có tạo phiếu cho phần còn lại không. Có thì sinh `StockIssue` mới cho phần thiếu, đơn hàng vẫn chưa đóng. Không thì phần thiếu coi như huỷ, dòng đơn ghi nhận số lượng giao thực tế.

Trạng thái phiếu suy ra từ các move con. Còn move nháp thì phiếu nháp, mọi move `done` thì phiếu `done`. Không ai set tay trạng thái phiếu.

## 8. Ngưỡng tồn và cảnh báo

Mỗi `ProductVariant` có một `ReorderRule` tuỳ chọn, gồm ngưỡng tối thiểu và số lượng đề xuất nhập.

Kiểm tra chạy sau mỗi lần tồn dự báo thay đổi, tức là sau khi move sang `done` hoặc sau khi tạo phiếu nhập. Tồn dự báo rơi xuống dưới ngưỡng thì phát sự kiện `stock.below_threshold`.

Sự kiện đó đi hai đường. Một là thông báo thời gian thực cho Admin với Sale. Hai là một dòng trong màn hình đề xuất nhập hàng, để người phụ trách gom lại thành phiếu nhập.

Không tự sinh phiếu nhập. Đồ án không có nhà cung cấp thật, sinh tự động chỉ tạo rác.

Chống dội thông báo: một biến thể đã cảnh báo thì không cảnh báo lại cho tới khi tồn dự báo vượt lên trên ngưỡng rồi tụt xuống lần nữa.

## 9. Trả hàng và hoàn tiền

Không có phân hệ RMA riêng. Trả hàng là hai chứng từ độc lập, một cho hàng và một cho tiền.

Khách gửi yêu cầu trả từ trang đơn của mình, chọn dòng với số lượng. Sale duyệt. Duyệt xong sinh `StockReceipt` với move ngược chiều từ `customer` về `internal`, kho validate khi hàng thực sự về.

Phần tiền đi riêng. Hoá đơn đã `posted` thì không sửa được, nên phải phát hành `CreditNote` tạo từ chính hoá đơn đó. Tiền trả lại khách thực hiện qua cổng thanh toán, sinh một `PaymentTransaction` trạng thái `refunded` trỏ về giao dịch gốc.

Hai chứng từ này không bắt buộc cùng lúc. Hàng có thể về trước khi tiền trả xong, và ngược lại.

## 10. Máy trạng thái

Bốn máy nhỏ thay vì một máy to. Mỗi máy nằm trong đúng một phân hệ.

Đơn hàng:

| Từ | Sự kiện | Sang | Điều kiện tiền đề |
|---|---|---|---|
| `cart` | khách checkout | `pending_payment` | giỏ có dòng, giữ hàng thành công |
| `pending_payment` | thanh toán thành công | `confirmed` | chữ ký hợp lệ, số tiền khớp |
| `pending_payment` | hết hạn giữ hàng | `cancelled` | nhả toàn bộ phần giữ |
| `pending_payment` | khách huỷ | `cancelled` | nhả toàn bộ phần giữ |
| `confirmed` | Sale duyệt | `processing` | phần giữ còn đủ |
| `processing` | phiếu xuất cuối cùng `done` | `shipped` | mọi dòng có số lượng giao |
| `shipped` | xác nhận giao tới nơi | `completed` | |
| `completed` | duyệt yêu cầu trả | `returned` | còn trong thời hạn đổi trả |

Phiếu kho đi qua `draft`, `waiting`, `ready`, `done`, `cancelled`. Trạng thái suy từ move con.

Hoá đơn đi qua `draft`, `posted`, `paid`, `cancelled`. Cấp số lúc sang `posted`. Sang `paid` khi tổng `Payment` gắn vào bằng tổng tiền hoá đơn.

Giao dịch thanh toán đi qua `pending`, `authorized`, `succeeded`, `failed`, `refunded`.

Bốn máy này để hở một chỗ có chủ ý: đơn hàng không có trạng thái nào nói về tiền sau khi đã `confirmed`. Trạng thái tiền nằm ở hoá đơn.

## 11. Phân quyền

Tách hai câu hỏi, đây là điểm đáng mượn nhất từ Odoo.

Câu thứ nhất: vai trò này được gọi thao tác nào trên loại dữ liệu nào. Trả lời bằng một bảng tĩnh, kiểm ở lớp middleware trước khi vào nghiệp vụ.

Câu thứ hai: trong loại dữ liệu đó, vai trò này được thấy bản ghi nào. Trả lời bằng một bộ lọc ghép vào mọi truy vấn của phân hệ đó. Khách chỉ thấy đơn có `customerId` bằng chính mình. Bỏ bước này thì API trả đúng danh sách nhưng đổi một con số trên URL là xem được đơn của người khác.

Hệ thống có nhiều công ty (chốt 26/09/2026, `05-pham-vi-chuc-nang.md` §3), nên bộ lọc này luôn ghép thêm điều kiện `companyId` bằng công ty đang đăng nhập, trước mọi điều kiện theo vai trò. Bảng quyền dưới đây hiểu là quyền trong phạm vi một công ty.

| Phân hệ | Admin | Sale | Khách hàng |
|---|---|---|---|
| Catalog | toàn quyền | chỉ đọc | chỉ đọc, chỉ bản đã xuất bản |
| Pricing | toàn quyền | chỉ đọc | không truy cập trực tiếp |
| Inventory | toàn quyền | đọc, validate phiếu | không |
| Order | toàn quyền | đọc mọi đơn, duyệt, huỷ | đọc và sửa đơn của mình |
| Invoice | toàn quyền | tạo, ghi sổ | đọc hoá đơn của mình |
| Payment | toàn quyền | xác nhận thu tay | tạo giao dịch cho đơn của mình |
| Người dùng | toàn quyền | không | sửa hồ sơ của mình |

Chuyển trạng thái tính là một thao tác riêng, không gộp vào quyền sửa. Sale có quyền duyệt đơn nhưng không có quyền sửa dòng đơn đã xác nhận.

## 12. Sự kiện, thông báo và trợ lý AI

Mọi chuyển trạng thái phát một sự kiện. Đây là chỗ nối các phân hệ mà không tạo phụ thuộc vòng.

| Sự kiện | Ai nhận | Hiển thị ở đâu |
|---|---|---|
| `order.confirmed` | Sale, Admin | chuông trong trang quản trị |
| `order.state_changed` | khách chủ đơn | timeline đơn hàng |
| `stock.below_threshold` | Sale, Admin | chuông, màn hình đề xuất nhập |
| `payment.succeeded` | khách chủ đơn, Sale | trang kết quả thanh toán |
| `payment.failed` | khách chủ đơn | trang kết quả thanh toán |
| `picking.validated` | khách chủ đơn | timeline đơn hàng |
| `cart.abandoned` | Sale | danh sách nhắc mua |

Kết nối dài phải tách khỏi tiến trình phục vụ HTTP thường. Odoo học được bài này rồi và phải thêm worker riêng cho `/websocket`. Cấu hình định tuyến từ đầu, đừng để lúc lên Kubernetes mới phát hiện.

Trợ lý AI chịu đúng bộ luật phân quyền ở mục 11. Nó không truy vấn thẳng cơ sở dữ liệu. Nó gọi cùng những hàm nghiệp vụ mà API gọi, dưới danh nghĩa người đang chat. Hệ quả là khách hỏi "đơn của tôi tới đâu rồi" thì trợ lý trả lời được, còn hỏi đơn của người khác thì bộ lọc bản ghi trả về rỗng và không cần luật riêng nào.

Phạm vi trợ lý: tra sản phẩm theo mô tả nhu cầu, so sánh biến thể, kiểm tra còn hàng, tra đơn của chính người hỏi. Không cho nó đặt hàng, không cho nó đổi trạng thái.

## 13. Ranh giới nhất quán

Bốn thao tác dưới đây chạm nhiều bản ghi cùng lúc. Mỗi cái cần một quyết định riêng, vì kho dữ liệu của đồ án không cho sẵn transaction như PostgreSQL của Odoo.

Xác nhận đơn: đổi trạng thái đơn, chuyển phần giữ thành chắc, sinh phiếu xuất. Ba việc trong một transaction.

Validate phiếu xuất: các move sang `done`, cập nhật tồn, cộng `deliveredQty` trên dòng đơn, có thể sinh phiếu backorder. Một transaction.

Ghi sổ hoá đơn: cấp số rồi đổi trạng thái. Cấp số phải nguyên tử và phải nằm cùng transaction với việc ghi số đó lên hoá đơn, nếu không sẽ có số cấp ra mà không chứng từ nào mang.

Xử lý webhook thành công: đổi trạng thái giao dịch, sinh `Payment`, đánh dấu hoá đơn đã trả, xác nhận đơn. Chuỗi này có gọi ra ngoài và có thể chạy lâu, không nên nhốt vào một transaction. Cách làm: ghi trạng thái giao dịch trước, đẩy phần còn lại vào bảng `OutboxMessage`, một worker đọc và thực thi với khoá chống trùng. Chậm hơn vài trăm mili giây, đổi lại không kẹt kết nối khi cổng thanh toán gửi dồn.

Giữ hàng không dùng transaction mà dùng ghi có điều kiện, đã nói ở mục 7.3.

## 14. Bất biến mang sang SRS

Mười hai câu dưới đây viết thẳng vào SRS và dùng làm tiêu chí nghiệm thu.

1. Không chứng từ nào bị xoá khỏi hệ thống.
2. Không thao tác nào ghi thẳng vào số lượng tồn.
3. Số chứng từ cấp lúc ghi sổ, liên tục, không trùng.
4. Chứng từ đã ghi sổ không sửa được nội dung.
5. Mọi chuyển trạng thái để lại một dòng lịch sử có người thực hiện.
6. Trạng thái chứng từ cha suy ra từ dòng con.
7. Giá và tên sản phẩm ghi cứng vào dòng đơn tại thời điểm đặt.
8. Tổng tiền đơn bằng tổng dòng, tính lại ở máy chủ lúc checkout chứ không tin dữ liệu từ trình duyệt.
9. Một mã giao dịch của cổng thanh toán xử lý đúng một lần.
10. Không bao giờ giữ hàng vượt quá tồn thực.
11. Khách chỉ đọc được bản ghi thuộc về mình, kiểm ở tầng truy vấn.
12. Hoá đơn chỉ sang `paid` khi tổng thu bằng tổng tiền.

## 15. Ngoài phạm vi

Không làm: kế toán kép đầy đủ với hệ thống tài khoản, đối chiếu sao kê ngân hàng, sản xuất, nhiều kho, theo dõi lot và serial, nhiều tiền tệ, route cấu hình được lúc chạy, định giá tồn kho theo FIFO.

Mỗi mục là vài tuần làm và không mục nào nằm trong đề bài.

Làm nếu còn thời gian, theo thứ tự ưu tiên: phiếu mua hàng từ nhà cung cấp, kiểm kê sinh move từ vị trí ảo, bảng giá theo nhóm khách với khoảng ngày, giá vốn để ra lãi lỗ theo đơn.

## 16. Quyết định cần chốt

Sáu chỗ tài liệu này chọn một phương án nhưng chưa có ai duyệt.

Thời điểm giữ hàng. Đang chọn lúc checkout với hạn mười lăm phút. Phương án khác là giữ lúc xác nhận thanh toán, đơn giản hơn nhưng phải hoàn tiền khi hết hàng.

Chính sách xuất hoá đơn. Đang chọn theo số lượng đã giao cho mọi sản phẩm. Odoo cho đặt theo từng sản phẩm.

Phiếu mua hàng. Đang bỏ, nhập kho bằng phiếu nhập tay.

Số kho. Đang chọn một kho với bốn vị trí.

Cách giữ nhất quán cho luồng webhook. Đang chọn outbox. Phương án khác là transaction nhiều bản ghi, cần cấu hình replica set ngay từ môi trường dev.

Ai sở hữu phân hệ nào giữa hai thành viên. Chưa phân công.

## 17. Nguồn

Phạm vi và yêu cầu: `docs/00-de-tai.md`, đề bài nhận ngày 19/09/2026.

Nghiệp vụ tham chiếu Odoo 19: `docs/01-nghien-cuu-odoo.md`, tra cứu ngày 22/09/2026. Tài liệu đó liệt kê mười chín trang tài liệu chính thức của Odoo kèm URL. Các mục vay mượn trực tiếp: mô hình chứng từ tách rời ở mục 3, luật nháp với ghi sổ ở mục 5, kho theo bút toán kép ở mục 4.3, ba con số tồn ở mục 4.4, phân tầng quyền ở mục 2.4, tách worker cho kết nối dài ở mục 2.6.

Tài liệu này chưa mở lại trang gốc của Odoo, mọi dẫn chiếu đi qua bản nghiên cứu đã có.
