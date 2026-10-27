# Phạm vi chức năng

> Gộp từ đề bài (`00-de-tai.md`), ghi chú tay của nhóm ngày 25/09/2026, và hai hệ thống mẫu: AmoIQ Reach (`09-tham-chieu-amoiq.md`) cho phần ngoài, Odoo (`01-nghien-cuu-odoo.md`) cho lõi nghiệp vụ. Cột **Nguồn**: *Đề bài* là bắt buộc, *Nhóm* là nhóm tự thêm.
>
> Hệ thống **không có website bán hàng và không có tài khoản người mua**. Những chỗ lệch với đề bài và lý do ghi ở §3.
>
> Cập nhật 26/09/2026.

## 1. Chức năng nghiệp vụ

| Phân hệ | Chức năng | Nguồn |
|---|---|---|
| Platform | Nhiều công ty trên một nền tảng, dữ liệu tách riêng theo công ty; quản trị nền tảng tạo và quản lý công ty (Tenant Management) | Nhóm |
| Platform | Nhật ký thao tác (audit log): ai, lúc nào, sửa gì trên bản ghi nào | Nhóm |
| Identity | Đăng nhập bằng JWT; đăng nhập qua OAuth2 (Google) cho nhân viên | Đề bài |
| Identity | Phân quyền theo vai trò (RBAC) trong từng công ty: Admin, Sale, và vai trò tuỳ biến do Admin tạo (ví dụ nhân viên kho) | Đề bài |
| Identity | Quản lý nhân viên của công ty: tạo tài khoản, gán vai trò; cài đặt công ty | Nhóm |
| Catalog | Danh mục, thuộc tính, sản phẩm và biến thể (SKU, phụ giá) | Đề bài |
| Catalog | Quy tắc sinh SKU theo loại sản phẩm (SKU Rules), cấu hình được cho từng công ty | Nhóm |
| Catalog | Lưu trữ hình ảnh sản phẩm | Đề bài |
| Pricing | Bảng giá đơn giản | Nhóm |
| Inventory | Phiếu nhập, phiếu xuất, lịch sử biến động tồn | Đề bài |
| Inventory | Cảnh báo ngưỡng tồn kho tự động; chạm ngưỡng thì tự sinh yêu cầu mua hàng | Đề bài |
| Logistics | Nhà cung cấp | Nhóm |
| Logistics | Yêu cầu mua hàng → đơn mua hàng → nhận hàng; nhận hàng sinh phiếu nhập, nhận thiếu sinh phần còn lại | Nhóm |
| Logistics | Hàng xuất (outbound) gắn với phiếu xuất của đơn bán | Nhóm |
| Sales | Đơn hàng từ mọi kênh (sàn, hộp thư, Sale tạo tay), mang trường kênh nguồn | Đề bài |
| Sales | Hồ sơ khách hàng: thông tin liên hệ, địa chỉ, định danh trên từng kênh, lịch sử đơn. Khách hàng là dữ liệu, không phải người dùng | Nhóm |
| Fulfillment | Duyệt đơn và giao hàng theo State Machine: nhặt hàng, đóng gói, xuất đi; xử lý theo lô | Đề bài |
| Finance | Hoá đơn bán, chứng từ thu chi, hoàn tiền | Đề bài |
| Finance | Hoá đơn nhà cung cấp trỏ về đơn mua; phiếu chi trả nhà cung cấp | Nhóm |
| Finance | Quản lý giao dịch: tra cứu, lọc, đối soát theo cổng thanh toán | Nhóm |
| Finance | Đối soát tiền sàn tự động: kéo báo cáo thanh toán của Shopee, Lazada, TikTok Shop, khớp với từng đơn, đánh dấu chênh lệch, sinh phiếu thu | Nhóm |
| Finance | Lãi thực theo kênh: doanh thu − giá vốn − phí sàn − phí cổng thanh toán − phí vận chuyển, cho mọi kênh trên cùng sổ chứng từ | Nhóm |
| Payment | VNPay, MoMo, ZaloPay, VietQR (sandbox) qua **link thanh toán**: Sale tạo link cho đơn và gửi khách qua hộp thư; webhook của cổng cập nhật đơn. Hỗ trợ thanh toán nhiều đợt (Payment Plans) | Đề bài |
| Channel | Kết nối gian hàng Shopee, Lazada, TikTok Shop vào công ty | Nhóm |
| Channel | Ghép biến thể với SKU trên từng sàn; đẩy sản phẩm ra kênh (Channel feeds) | Nhóm |
| Channel | Kéo đơn từ sàn về luồng duyệt đơn chung; đẩy tồn lên mọi sàn khi tồn đổi; cập nhật trạng thái đơn ngược lên sàn | Nhóm |
| Inbox | Hộp thư chung: Messenger và email làm thật; chat Shopee, TikTok Shop, Zalo OA tuỳ quyền truy cập. Giao hội thoại cho Sale, gắn nhãn, tạo đơn và gửi link thanh toán từ hội thoại (`08-kenh-tin-nhan.md`) | Nhóm |
| Notification | Thông báo thời gian thực qua WebSocket/SSE: đơn mới, đổi trạng thái đơn, tồn dưới ngưỡng, thanh toán thành công, hàng nhập về | Đề bài |
| Assistant | Trợ lý AI cho người bán, có mặt ở mọi màn hình: hỏi đáp tiếng Việt trên dữ liệu gộp của mọi kênh (doanh thu, lãi sau phí sàn, tồn, đơn, đơn mua); gợi ý câu trả lời cho Sale trong hộp thư, Sale duyệt rồi mới gửi. Chỉ đọc, không tự sửa dữ liệu | Đề bài |
| Report | Hiệu quả bán hàng, đơn, sản phẩm, giao hàng, logistics, lãi theo kênh; xuất báo cáo | Nhóm |

## 2. Yêu cầu kỹ thuật và sản phẩm nộp

| Hạng mục | Nội dung | Nguồn |
|---|---|---|
| Tài liệu phân tích | SRS gồm Use Case, DFD, ERD; REST API Spec theo OpenAPI/Swagger | Đề bài |
| Thiết kế giao diện | UI Design System dùng chung cho toàn hệ thống | Đề bài |
| Kiến trúc nền | Backend Node.js/Express + TypeScript, 4 lớp, xử lý lỗi tập trung, kiểm chứng bằng Zod; frontend Next.js 16, React 19, TailwindCSS v4 | Đề bài |
| Quy trình | Git Flow; Docker Compose cho PostgreSQL, Kafka và Redis (đề bài ghi MongoDB, đổi theo `17-modular-monolith.md`) | Đề bài |
| Hiệu năng | Bộ đệm Redis, tối ưu hiệu năng | Đề bài |
| Kiểm thử | Unit test, E2E test | Đề bài |
| Triển khai | Đóng gói Docker, triển khai Kubernetes | Đề bài |
| Giám sát | Prometheus, Grafana | Đề bài |
| Báo cáo | Báo cáo tổng kết | Đề bài |
| Tự cài đặt | Doanh nghiệp tự triển khai được bằng Docker Compose hoặc Kubernetes, cấu hình qua biến môi trường, không phụ thuộc dịch vụ trả phí bắt buộc | Nhóm |

## 3. Quyết định phạm vi

Nhóm chốt ngày 26/09/2026.

**Hình dung sản phẩm.** Một trang quản lý vận hành bán hàng cho doanh nghiệp bán lẻ, nhiều công ty cùng dùng trên một nền tảng. Giao diện và cách chia module theo AmoIQ Reach; lõi nghiệp vụ theo Odoo. Người dùng là nhân viên của doanh nghiệp; người mua không đăng nhập vào hệ thống.

**Nhiều công ty.** Mọi collection nghiệp vụ mang `companyId`, mọi truy vấn lọc theo công ty đang đăng nhập, RBAC là vai trò trong từng công ty. Có một vai trò quản trị nền tảng đứng trên Admin của từng công ty để tạo và quản lý công ty, theo mô hình Tenant Management của AmoIQ.

**Mua hàng từ nhà cung cấp: làm** (phân hệ Logistics). Chuỗi nghiệp vụ trọn vẹn: mua → nhận hàng vào kho → bán trên các kênh → giao → thu tiền → trả nhà cung cấp. Thay cho quyết định cũ "nhập kho bằng phiếu tay" ở `03-thiet-ke-kien-truc.md` §16; phiếu nhập tay vẫn giữ cho trường hợp nhập không qua đơn mua.

**Không có website bán hàng.** Đơn đến từ các sàn, từ hội thoại trong hộp thư, hoặc do Sale tạo tay.

**Tích hợp sàn.** Shopee, Lazada, TikTok Shop, mỗi sàn qua một adapter chung. Cả ba có cổng cho nhà phát triển và cho gian hàng uỷ quyền qua OAuth; TikTok Shop tạo được gian hàng thử nghiệm trong Partner Center. Chưa kiểm tra: tài khoản sinh viên có được duyệt không, sandbox có mở cho Việt Nam không. Sàn nào không lấy được quyền thì dùng sàn giả lập theo đúng định dạng API công khai. Nguồn, truy cập 26/09/2026: [TikTok Shop Partner Center](https://partner.tiktokshop.com/docv2/page/seller-center-development-shops), [Lazada Open Platform](https://open.lazada.com/apps/doc/doc?nodeId=10434&docId=108056), [Shopee Open Platform (bên thứ ba)](https://publicapis.io/shopee-api).

Kết quả thử bằng tài khoản developer (26–27/10/2026, script `scripts/smoke/` của repo backend):

| Sàn | Kết quả | Chi tiết |
|---|---|---|
| Lazada | **Chạy được** | App loại *Seller In-house APP* (loại LazPay không có quyền sản phẩm, đơn). Testing Tools → Loan Test Account cho mượn shop thử region VN, hạn vài ngày; nút Get Token ở API Explorer cấp token thẳng, không cần mật khẩu shop. `/seller/get`, `/products/get`, `/orders/get` đều trả `code: "0"`. Shop thử dùng chung, có sẵn hàng trăm sản phẩm và đơn, thông tin khách bị che. Create Test Case tạo 10 đơn thử mỗi ngày; đơn thử đi được pending → packed → ready to ship → delivered và có trả hàng, hoàn tiền |
| Shopee | **Không lấy được quyền** | Loại tài khoản Shopee Seller (tự làm app cho shop mình) chỉ mở cho shop Mall hoặc Shop Yêu thích. Loại ISV (đối tác phần mềm) đòi thông tin doanh nghiệp. Mall cần pháp nhân và nhãn hiệu đã đăng ký, không khả thi trong thời gian đồ án |
| TikTok Shop | Chưa thử | |

Nguồn, truy cập 27/10/2026: [Lazada, Seller authorization introduction](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=108260), [Lazada, Test your application](https://open.lazada.com/apps/doc/doc?nodeId=10432&docId=108444), [Lazada, The Process of Creating Test Order](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=121061).

**Mô hình cho trợ lý AI** (27/09/2026, Claude đề xuất theo yêu cầu của nhóm). Trợ lý gọi mô hình qua một lớp giao tiếp chung, chọn nhà cung cấp bằng biến môi trường. Mặc định chạy một mô hình mã nguồn mở trên máy chủ của doanh nghiệp. Doanh nghiệp muốn câu trả lời tốt hơn thì cấu hình gọi API của một nhà cung cấp mô hình. Lý do: giữ được yêu cầu tự cài đặt không phụ thuộc dịch vụ trả phí bắt buộc (§2), và không phải gửi dữ liệu bán hàng ra ngoài khi doanh nghiệp không muốn. Chọn mô hình cụ thể (cần đọc hiểu tiếng Việt, chạy được trên máy chủ cỡ nhỏ) để ở giai đoạn thiết kế.

### Lệch so với đề bài

Đề bài là nguồn chân lý về phạm vi (`00-de-tai.md`). Các điểm dưới đây nhóm cố ý hiểu khác hoặc không làm, cần báo GVHD trước khi nộp báo cáo.

| Đề bài ghi | Đề tài làm | Lý do |
|---|---|---|
| "giỏ hàng" | Không làm | Hệ thống không bán trực tiếp cho người mua; người mua đặt hàng trên sàn hoặc qua tin nhắn |
| Phân quyền cho "Admin, Sale và **Khách hàng**" | Admin, Sale, vai trò tuỳ biến, cộng quản trị nền tảng. Khách hàng là hồ sơ dữ liệu, không phải tài khoản | Người mua không đăng nhập vào công cụ quản lý nội bộ |
| Xác thực OAuth2/JWT | Giữ: OAuth2 (Google) cho nhân viên | |
| Cổng VNPay, MoMo, ZaloPay, VietQR | Giữ, qua link thanh toán gửi khách | Không có trang checkout nên dùng link thanh toán của cổng |
| "Trợ lý AI … tư vấn khách hàng" | Giữ theo nghĩa hỗ trợ Sale tư vấn: gợi ý câu trả lời trong hộp thư, cộng hỏi đáp dữ liệu cho người bán | AI không nói chuyện trực tiếp với người mua |
| "trải nghiệm mua sắm của người dùng cuối" | Gián tiếp: đơn được xử lý nhanh, đúng tồn, trả lời tin nhắn nhanh | Người dùng cuối của hệ thống là nhân viên doanh nghiệp |

## 4. Thứ tự ưu tiên

1. Nền: nhiều công ty, tài khoản và phân quyền, audit log.
2. Chuỗi hàng: danh mục và SKU Rules → kho → mua hàng và nhận hàng → đơn → duyệt đơn và giao.
3. Chuỗi tiền: hoá đơn, chứng từ thu chi, link thanh toán qua bốn cổng.
4. Tích hợp một sàn trước, rồi mở rộng; đối soát tiền sàn và lãi theo kênh.
5. Thông báo thời gian thực, trợ lý AI, báo cáo.
6. Hộp thư chung.
