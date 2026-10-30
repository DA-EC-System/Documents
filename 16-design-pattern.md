# Design pattern theo bài toán

> **Đã bỏ 30/10/2026 (ngoài MVP, xem lịch sử git):** bài toán tin nhắn đa kênh (dòng 6 cũ), tạo đơn từ hội thoại (một nguồn của dòng 7 cũ), bốn cổng thanh toán (dòng 9 cũ). Các dòng còn lại đánh số lại.

> Nguồn: catalog GoF của Refactoring.Guru (https://refactoring.guru/design-patterns/catalog, truy cập 13/10/2026); bài toán lấy từ [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md), [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md), [tich-hop-san/README.md](tich-hop-san/README.md). Soạn 13/10/2026, sửa theo phạm vi MVP 30/10/2026.
> Mỗi dòng đi theo thứ tự: bài toán → hỏng gì nếu làm thẳng → pattern → áp dụng thế nào. Chỉ giữ pattern trả lời được bằng một hậu quả cụ thể.

## 1. Bảng bài toán và pattern

| # | Bài toán | Nếu làm thẳng thì hỏng gì | Pattern | Áp dụng thế nào | Diagram |
|---|---|---|---|---|---|
| 1 | Bán trên nhiều sàn (Shopee, Lazada, TikTok Shop), mỗi sàn một kiểu API; có thể không xin được quyền sàn thật ([tich-hop-san/README.md](tich-hop-san/README.md)) | `if (platform === ...)` rải khắp Sales, Inventory, Finance; thêm sàn phải sửa mọi phân hệ; không test được khi chưa có sàn | **Adapter** + **Abstract Factory** | Mỗi sàn một adapter. Factory sinh cả bộ thành phần của sàn đó (đọc đơn, đẩy tồn, đối soát) để không lắp lẫn. Sàn giả lập là một factory nữa | Class: `MarketplaceFactory` → `TikTokFactory`/`ShopeeFactory`/`MockFactory`, mỗi factory sinh `OrderReader`, `StockPusher`… |
| 2 | Tồn đổi thì phải đẩy lên mọi sàn; nhiều loại phiếu kho làm tồn đổi ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 15) | Inventory phụ thuộc Channel; quên một chỗ thì sàn hiện sai tồn, **bán vượt số hàng đang có** | **Observer** | Inventory phát `stock.available_changed`, Channel nghe rồi đẩy lên các sàn đã ghép SKU | Sequence: phiếu xuất → Inventory phát sự kiện → Channel → các sàn |
| 3 | Gọi API sàn bị giới hạn tần suất, token hết hạn, mạng lỗi ([tich-hop-san/README.md](tich-hop-san/README.md)) | Logic thử lại, làm mới token, giới hạn tần suất bị chép vào mọi hàm của mọi adapter | **Decorator** | `Retry(RateLimit(TokenRefresh(adapter)))`, mỗi lớp bọc lo một việc, dùng chung cho mọi sàn. Ngưỡng làm mới do adapter khai; làm mới trong khoá theo gian hàng vì refresh token của một số sàn chỉ dùng một lần (Shopee) | Class, kèm sequence ngắn request đi qua từng lớp bọc |
| 4 | Đơn sàn về qua webhook: có thể trùng, lỡ, sai thứ tự ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 18.4) | Sàn nào thiếu bước chống trùng thì **đơn nhân đôi, giữ hàng hai lần** | **Template Method** | Lớp cha giữ khung: xác minh chữ ký → chống trùng → lấy chi tiết → chuyển thành `Order` → giữ hàng. Sàn chỉ viết các bước riêng | Class (lớp cha trừu tượng, lớp con từng sàn), kèm sequence các bước |
| 5 | Một SKU đổi tồn nhiều lần trong vài giây, đúng lúc sàn đang lỗi | Gửi dồn thì bị sàn chặn vì vượt giới hạn; gọi lỗi là mất luôn | **Command** | Mỗi lần đồng bộ là một lệnh trong hàng đợi, thử lại được; các lệnh cùng SKU gộp còn lệnh mới nhất | Class, hoặc sequence cảnh gộp lệnh |
| 6 | Đơn đến từ hai nguồn: sàn và Sale tạo tay | Hai hàm tạo đơn, mỗi hàm kiểm một kiểu; đơn từ một nguồn thiếu gian hàng nguồn hoặc thiếu bước giữ hàng | **Builder** | `fromMarketplace()`, `manual()`, cùng kết thúc bằng một hàm `build()` kiểm đủ điều kiện | Class |
| 7 | Đơn và kiện qua nhiều trạng thái; luật khác nhau theo nguồn đơn (sơ đồ D1, D2; [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 19) | `if (status && source)` rải khắp service; đơn nhảy sai trạng thái | **State** | Mỗi trạng thái tự quyết định thao tác hợp lệ; mọi lần chuyển trạng thái đều ghi lịch sử ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 14.1) | **State** (trạng thái đơn, kiện), kèm class mỗi trạng thái một lớp |
| 8 | Phiếu nhận, phiếu xuất, phiếu kiểm hàng về, kiểm kê có chung quy trình ghi sổ ([21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 15) | Một loại phiếu quên bước kiểm ngưỡng thì không phát cảnh báo tồn | **Template Method** | Khung: kiểm tra → tạo dòng biến động tồn → cập nhật tồn → kiểm ngưỡng; từng loại phiếu chỉ khác con số nào cộng, con số nào trừ | Class |
| 9 | Mỗi request phải qua xác thực, phân quyền theo vai trò tuỳ biến ([kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md)), kiểm dữ liệu | Controller nào cũng tự kiểm, sót một chỗ là lỗ hổng phân quyền | **Chain of Responsibility** | Middleware Express: `authenticate → authorize → validate(zod) → controller` | Sequence: request → authenticate → authorize → validate → controller |
| 10 | Danh mục và sản phẩm được đọc nhiều hơn ghi rất nhiều | Mọi lượt xem đều truy vấn PostgreSQL | **Proxy** | `CachedProductRepository` bọc repository gốc, kiểm Redis trước; xoá cache khi Catalog đổi | Sequence hai nhánh: có và không có trong cache |

## 2. Pattern không dùng

| Pattern | Lý do |
|---|---|
| Prototype | Không có đối tượng nào tốn kém đến mức phải clone |
| Bridge | Không có hai chiều thay đổi độc lập nào cần tách |
| Flyweight | Không có số lượng lớn đối tượng nhỏ trong bộ nhớ |
| Memento | Chứng từ đã ghi sổ không hoàn tác mà lập phiếu hoặc dòng sổ điều chỉnh |
| Visitor | Không có cấu trúc đối tượng ổn định nào cần thêm nhiều phép toán |
| Iterator | JavaScript có sẵn `for…of`, PostgreSQL có cursor |
| Mediator, Composite, Facade, Singleton | Có thể xuất hiện trong code (Fulfillment điều phối đơn với kiện, cây danh mục, kết nối DB) nhưng không gắn với bài toán nào đáng trình bày |

## 3. Cách đưa vào báo cáo

Mỗi bài toán viết bốn ý, kèm diagram ghi ở cột "Diagram":

**Bối cảnh** (trích user story hoặc quy tắc nghiệp vụ) → **Vấn đề nếu làm thẳng** → **Pattern và cách áp dụng** → **Đánh đổi**

Phần ghi ở cột "Nếu làm thẳng thì hỏng gì" là chỗ hội đồng hay hỏi nhất.

Không vẽ đủ 10 dòng. Chọn 5 dòng tiêu biểu để vẽ: #1, #2, #4, #7, #9; các dòng còn lại chỉ nằm trong bảng. Class diagram chỉ vẽ các lớp tham gia pattern, không vẽ cả phân hệ. State diagram ở #7 dùng lại sơ đồ D1, D2 ở `so-do-vong-doi/`. Vẽ bằng skill drawio-academic, giống biểu đồ Use Case.

## 4. Người phụ trách

Phần thiết kế của báo cáo, gồm mục này, theo issue Report#68 (Khoa). Dòng nào đụng module người khác đang làm thì người đó xác nhận trước khi đưa vào báo cáo.
