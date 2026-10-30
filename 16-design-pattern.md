# Design pattern theo bài toán

> Nguồn: catalog GoF của Refactoring.Guru (https://refactoring.guru/design-patterns/catalog, truy cập 13/10/2026); bài toán lấy từ `docs/03`, `docs/05`, `docs/08`, `docs/12`, `docs/13`, `docs/14`. Soạn 13/10/2026.
> Mỗi dòng đi theo thứ tự: bài toán → hỏng gì nếu làm thẳng → pattern → áp dụng thế nào. Chỉ giữ pattern trả lời được bằng một hậu quả cụ thể.

## 1. Bảng bài toán và pattern

| # | Bài toán | Nếu làm thẳng thì hỏng gì | Pattern | Áp dụng thế nào | Diagram |
|---|---|---|---|---|---|
| 1 | Bán trên nhiều sàn (Shopee, Lazada, TikTok Shop), mỗi sàn một kiểu API; có thể không xin được quyền sàn thật (`docs/05` dòng 71) | `if (platform === ...)` rải khắp Sales, Inventory, Finance; thêm sàn phải sửa mọi phân hệ; không test được khi chưa có sàn | **Adapter** + **Abstract Factory** | Mỗi sàn một adapter. Factory sinh cả bộ thành phần của sàn đó (đọc đơn, đẩy tồn, chat, đối soát) để không lắp lẫn. Sàn giả lập là một factory nữa | Class: `MarketplaceFactory` → `TikTokFactory`/`ShopeeFactory`/`MockFactory`, mỗi factory sinh `OrderReader`, `StockPusher`… |
| 2 | Tồn đổi thì phải đẩy lên mọi sàn; 6 UC làm tồn đổi (`docs/14` mục 4) | Inventory phụ thuộc Channel; quên một chỗ thì sàn hiện sai tồn, **bán vượt số hàng đang có** | **Observer** | Inventory phát `stock.available_changed`, Channel nghe rồi đẩy lên các sàn đã ghép SKU | Sequence: phiếu xuất → Inventory phát sự kiện → Channel → các sàn |
| 3 | Gọi API sàn bị giới hạn tần suất, token hết hạn, mạng lỗi (`docs/12` mục 1.4, 2.3) | Logic thử lại, làm mới token, giới hạn tần suất bị chép vào mọi hàm của mọi adapter | **Decorator** | `Retry(RateLimit(TokenRefresh(adapter)))`, mỗi lớp bọc lo một việc, dùng chung cho mọi sàn. Ngưỡng làm mới do adapter khai; làm mới trong khoá theo gian hàng vì refresh token của một số sàn chỉ dùng một lần (Shopee) | Class, kèm sequence ngắn request đi qua từng lớp bọc |
| 4 | Đơn sàn về qua webhook: có thể trùng, lỡ, sai thứ tự (`docs/08` mục 3.3) | Sàn nào thiếu bước chống trùng thì **đơn nhân đôi, giữ hàng hai lần** | **Template Method** | Lớp cha giữ khung: xác minh chữ ký → chống trùng → lấy chi tiết → chuyển thành `Order` → giữ hàng. Sàn chỉ viết các bước riêng | Class (lớp cha trừu tượng, lớp con từng sàn), kèm sequence các bước |
| 5 | Một SKU đổi tồn nhiều lần trong vài giây, đúng lúc sàn đang lỗi | Gửi dồn thì bị sàn chặn vì vượt giới hạn; gọi lỗi là mất luôn | **Command** | Mỗi lần đồng bộ là một lệnh trong hàng đợi, thử lại được; các lệnh cùng SKU gộp còn lệnh mới nhất | Class, hoặc sequence cảnh gộp lệnh |
| 6 | Tin nhắn từ Messenger, email, Zalo OA, chat sàn; mỗi kênh có cửa sổ trả lời riêng (`docs/08` mục 3.3) | Sale gửi tin sau khi hết cửa sổ thì kênh báo lỗi; màn hình hộp thư phải biết từng kênh | **Adapter** + **Strategy** + **Factory Method** | Adapter đưa tin về `Message` chuẩn; Strategy quyết định cửa sổ trả lời từng kênh; Factory chọn adapter theo `ChannelAccount` | Class |
| 7 | Đơn đến từ ba nguồn: sàn, hội thoại, Sale tạo tay (QT-22) | Ba hàm tạo đơn, mỗi hàm kiểm một kiểu; đơn từ một nguồn nào đó thiếu kênh nguồn hoặc thiếu bước giữ hàng | **Builder** | `fromMarketplace()`, `fromConversation()`, `manual()`, cùng kết thúc bằng một hàm `build()` kiểm đủ điều kiện | Class |
| 8 | Duyệt đơn qua nhiều trạng thái; luật khác nhau theo nguồn đơn (QT-23, QT-27) | `if (status && source)` rải khắp service; đơn nhảy sai trạng thái | **State** | Mỗi trạng thái tự quyết định thao tác hợp lệ; mọi lần chuyển trạng thái đều ghi `StateTransition` (`docs/03` mục 1.4) | **State** (trạng thái đơn), kèm class mỗi trạng thái một lớp |
| 9 | Bốn cổng thanh toán VNPay, MoMo, ZaloPay, VietQR, mỗi cổng ký khác nhau; khách chọn cổng lúc trả (`docs/04`) | Service phải biết chi tiết từng cổng; thêm cổng phải sửa luồng thanh toán | **Strategy** + **Factory Method** | Interface 4 hàm (`docs/03` mục 6), mỗi cổng một strategy, factory chọn theo cổng khách bấm. Webhook thanh toán dùng lại khung của #4 | Class: `PaymentGateway`, 4 lớp cổng, `GatewayFactory`, `PaymentService` |
| 10 | Phiếu nhập, phiếu xuất, phiếu nhập hoàn có chung quy trình ghi sổ | Một loại phiếu quên bước kiểm ngưỡng thì không phát cảnh báo tồn | **Template Method** | Khung: kiểm tra → tạo `StockMove` → cập nhật tồn → kiểm ngưỡng; từng loại phiếu chỉ khác chiều cộng hay trừ | Class |
| 11 | Mỗi request phải qua xác thực, phân quyền theo vai trò tuỳ biến (Q6, `docs/13`), kiểm dữ liệu | Controller nào cũng tự kiểm, sót một chỗ là lỗ hổng phân quyền | **Chain of Responsibility** | Middleware Express: `authenticate → authorize → validate(zod) → controller` | Sequence: request → authenticate → authorize → validate → controller |
| 12 | Danh mục và sản phẩm được đọc nhiều hơn ghi rất nhiều | Mọi lượt xem đều truy vấn PostgreSQL | **Proxy** | `CachedProductRepository` bọc repository gốc, kiểm Redis trước; xoá cache khi Catalog đổi | Sequence hai nhánh: có và không có trong cache |

## 2. Pattern không dùng

| Pattern | Lý do |
|---|---|
| Prototype | Không có đối tượng nào tốn kém đến mức phải clone |
| Bridge | Không có hai chiều thay đổi độc lập nào cần tách |
| Flyweight | Không có số lượng lớn đối tượng nhỏ trong bộ nhớ |
| Memento | Chứng từ đã ghi sổ không hoàn tác mà lập phiếu đảo hoặc `CreditNote` (`docs/03` mục 9) |
| Visitor | Không có cấu trúc đối tượng ổn định nào cần thêm nhiều phép toán |
| Iterator | JavaScript có sẵn `for…of`, PostgreSQL có cursor |
| Mediator, Composite, Facade, Singleton | Có thể xuất hiện trong code (Fulfillment điều phối `Order` với `StockIssue`, cây danh mục, kết nối DB) nhưng không gắn với bài toán nào đáng trình bày |

## 3. Cách đưa vào báo cáo

Mỗi bài toán viết bốn ý, kèm diagram ghi ở cột "Diagram":

**Bối cảnh** (trích use case hoặc quy tắc nghiệp vụ) → **Vấn đề nếu làm thẳng** → **Pattern và cách áp dụng** → **Đánh đổi**

Phần ghi ở cột "Nếu làm thẳng thì hỏng gì" là chỗ hội đồng hay hỏi nhất.

Không vẽ đủ 12 dòng. Chọn 5–6 dòng tiêu biểu để vẽ: #1, #2, #4, #8, #9, #11; các dòng còn lại chỉ nằm trong bảng. Class diagram chỉ vẽ các lớp tham gia pattern, không vẽ cả phân hệ. State diagram ở #8 dùng lại cho phần SRS vì đề bài yêu cầu State Machine cho duyệt đơn. Vẽ bằng skill drawio-academic, giống biểu đồ Use Case.

## 4. Người phụ trách

Theo phân công ở `docs/14` mục 1:

| Dòng | Gói | Người |
|---|---|---|
| 1–6, 9 | CH, IB, PF | Khang |
| 7, 8, 10, 12 | SF, IN, CP | Khoa |
| 11 | PI | Thành |

Dòng nào thuộc gói của ai thì người đó xác nhận trước khi đưa vào báo cáo.
