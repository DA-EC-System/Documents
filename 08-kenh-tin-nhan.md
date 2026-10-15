# Kênh tin nhắn: Pancake làm thế nào, đồ án nên làm gì

> Tìm hiểu cho mục "Kênh tin nhắn" trong phạm vi (`06-khung-bao-cao.md` §1.3). Truy cập các nguồn ngày 26/09/2026.
>
> Trang hướng dẫn của Pancake (docs.pancake.biz) dựng bằng JavaScript, công cụ tra chỉ đọc được mục lục. Phần mô hình dữ liệu dưới đây lấy từ đặc tả OpenAPI công khai của Pancake, phần điều kiện từng kênh lấy từ tài liệu chính thức của Meta, Zalo, TikTok và nguồn bên thứ ba cho Shopee.

## 1. Pancake gom tin nhắn thế nào

### 1.1 Kênh hỗ trợ

Facebook, Instagram, TikTok, Shopee, Lazada, Google Messaging, WhatsApp, Line, Telegram, Zalo OA, Zalo cá nhân (qua Zalo Business), chat trên website. Tài liệu ghi Zalo cá nhân không kết nối trực tiếp được; muốn dùng thì tạo Zalo Official Account.

### 1.2 Mô hình dữ liệu

Đọc từ đặc tả OpenAPI của Pancake, mọi kênh được quy về cùng một khuôn:

| Khái niệm | Ý nghĩa | Thao tác trong API |
|---|---|---|
| `page` | Một tài khoản kênh: một fanpage, một OA, một gian hàng Shopee… | Liệt kê, cấp `page_access_token` riêng cho từng page |
| `conversation` | Một cuộc hội thoại với một khách trên một page | Liệt kê, gắn tag, **giao cho nhân viên**, đánh dấu đã đọc/chưa đọc |
| `message` | Tin trong hội thoại | Đọc lịch sử, gửi tin |
| `page_customer` | Khách hàng gắn với page | Xem, sửa thông tin, thêm/sửa/xoá ghi chú |
| `tag` | Nhãn phân loại hội thoại | Liệt kê, thống kê theo tag |
| `statistics` | Thống kê theo page, nhân viên, tag, khách mới, tương tác | Nhiều endpoint thống kê |

Hai chi tiết đáng chép:
- **Mỗi page một token riêng**, token page không hết hạn cho đến khi bị thu hồi. Token người dùng sống tối đa 90 ngày.
- **Giới hạn 5 lời gọi mỗi giây cho mỗi page**, vượt thì trả HTTP 429.

Điểm rút ra: Pancake không làm giao diện riêng cho từng kênh. Họ chuẩn hoá mọi kênh thành page, conversation, message, rồi làm một hộp thư chung trên khuôn đó. Phân biệt kênh chỉ nằm ở lớp kết nối.

## 2. Điều kiện của từng kênh

Phần khó không nằm ở Pancake mà ở luật của từng nền tảng: được trả lời khách trong bao lâu, cần quyền gì.

| Kênh | Cách kết nối | Luật gửi tin | Điều kiện để đồ án dùng được |
|---|---|---|---|
| **Facebook Messenger** | Messenger Platform, webhook tin đến, Send API | Trả lời tự do trong **24 giờ** từ tin cuối của khách. Tag Human Agent cho phép **nhân viên** trả lời trong **7 ngày**; tin tự động không được dùng tag này. Tag không được chứa khuyến mãi | Tạo app Meta, fanpage thử nghiệm của nhóm. Chưa kiểm tra: mức truy cập nào dùng được khi chưa qua App Review |
| **Instagram** | Instagram Messaging API, chung chính sách với Messenger | Giống Messenger | Cần tài khoản Instagram doanh nghiệp nối với fanpage |
| **Zalo OA** | OA OpenAPI | Chỉ gửi được khi khách đã tương tác trong **7 ngày** gần nhất. **8 tin đầu trong 48 giờ** từ tương tác cuối miễn phí, sau đó **55đ/tin** trừ khi gói OA có hạn mức | Cần một Zalo OA. Chưa kiểm tra: sinh viên có tạo và xác thực OA được không |
| **Shopee chat** | Shopee Open Platform (sellerchat): đọc hội thoại, gửi tin, webhook tin mới | Gửi ảnh phải tải ảnh lên trước, lấy URL rồi mới gửi | Quyền chat là scope OAuth riêng, **không cấp tự động** cho mọi partner, có thể phải xin đội partner của Shopee (nguồn bên thứ ba) |
| **TikTok Shop** | Customer Service API, webhook `NEW_MESSAGE` | Webhook phải trả 200 trong **3 giây**, xử lý bất đồng bộ, xác minh chữ ký trên body gốc. TikTok cảnh báo webhook **không đủ làm nguồn chân lý**, phải đối chiếu lại bằng API lấy tin | Có quy trình xét duyệt riêng cho Customer Service API |
| **Email** | IMAP/SMTP, hoặc webhook nhận mail của nhà cung cấp gửi mail | Không giới hạn cửa sổ | Làm được ngay |
| **SMS** | Nhà mạng hoặc nhà cung cấp SMS brandname | Tính phí từng tin, brandname phải đăng ký | Tốn tiền, không hợp đồ án |
| **Zalo cá nhân** | Không có API chính thức; Pancake cũng không kết nối trực tiếp | — | Không làm |

## 3. Đề xuất cho đồ án

### 3.1 Phạm vi

- **Làm thật:** hộp thư chung, Facebook Messenger, email.
- **Làm nếu sàn cấp quyền:** chat Shopee và TikTok Shop, đi cùng đợt tích hợp sàn. Không cấp thì dùng sàn giả lập như phần đơn hàng.
- **Làm nếu tạo được OA:** Zalo OA.
- **Ngoài phạm vi:** SMS, Zalo cá nhân, Instagram, WhatsApp, Line, Telegram.

### 3.2 Chép gì từ Pancake

Chép mô hình ở 1.2, đổi tên theo quy ước code tiếng Anh của đồ án: `ChannelAccount` (page), `Conversation`, `Message`, `CustomerIdentity` (định danh của khách trên từng kênh, trỏ về một `Customer`), `Tag`. Mọi bản ghi mang `companyId`.

Chức năng hộp thư tối thiểu:
- danh sách hội thoại của mọi kênh, lọc theo kênh, tag, trạng thái đọc;
- giao hội thoại cho một Sale;
- gắn tag, ghi chú khách hàng;
- trả lời ngay trong hệ thống;
- **tạo đơn từ hội thoại**, đơn mang kênh nguồn và đi vào luồng duyệt đơn chung.

Mục cuối là chỗ nối với phần còn lại của đồ án. Nó cũng là lý do hộp thư đáng làm: tin nhắn biến thành đơn trong cùng một hệ thống kho và tài chính.

### 3.3 Điểm phải thiết kế từ đầu

- **Cửa sổ trả lời theo từng kênh.** Messenger 24 giờ (7 ngày nếu nhân viên trả lời), Zalo OA 7 ngày. Hộp thư phải hiển thị còn trả lời được không và khoá ô nhập khi hết hạn, thay vì để gửi rồi lỗi.
- **Webhook không đáng tin tuyệt đối.** Nhận webhook, trả 200 ngay, đẩy vào hàng đợi xử lý. Định kỳ gọi API đối chiếu để bù tin bị lỡ. Mỗi tin có khoá chống trùng theo mã tin của kênh.
- **Trợ lý AI chỉ gợi ý, không tự gửi.** Tag Human Agent của Messenger cấm tin tự động trong cửa sổ 7 ngày, nên trả lời ngoài 24 giờ phải do người bấm gửi.
- **Giới hạn số lần gọi theo từng tài khoản kênh**, như Pancake giới hạn theo page.

## Nguồn

- Pancake — Kết nối với các nền tảng: https://docs.pancake.biz/pancake/st-f1/st-p6?lang=vi
- Pancake — Kết nối Zalo cá nhân và Zalo OA: https://docs.pancake.biz/pancake/st-f1/st-p6/st-s6?lang=vi
- Pancake API Docs: https://developer.pancake.biz/ · đặc tả OpenAPI: https://developer.pancake.biz/openapi/openapi.yaml
- Meta — Messenger Platform and IG Messaging API policy: https://developers.facebook.com/documentation/business-messaging/messenger-platform/policy
- Meta — Send a message: https://developers.facebook.com/documentation/business-messaging/messenger-platform/send-messages
- Zalo OA — Tin tư vấn: https://oa.zalo.me/home/documents/guides/tin-tu-van
- Zalo OA — Chính sách gửi tin và phí: https://oa.zalo.me/home/resources/news/thong-bao-chinh-sach-gui-tin-va-quy-dinh-phi-gui-tin_1433049880779375099
- eSMS (bên thứ ba) — Chính sách gửi tin Zalo OA: https://esms.vn/Tin-Tuc/tin-cong-nghe/chinh-sach-gui-tin-tu-zalo-oa
- TikTok Shop — Customer Service API overview: https://partner.tiktokshop.com/docv2/page/customer-service-api-overview
- UnifyPort (bên thứ ba) — TikTok Shop Customer Service webhook: https://www.unifyport.ai/blog/tiktok-shop-customer-service-api-webhook-production-checklist/
- API2Cart (bên thứ ba) — Shopee API guide: https://api2cart.com/api-technology/shopee-api/
