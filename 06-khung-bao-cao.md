# Khung báo cáo đồ án chuyên ngành

> Khung cho báo cáo giai đoạn đầu, dựng theo bố cục ghi tay của nhóm ngày 25/09/2026 (Giới thiệu → Giải pháp → Công nghệ). Mỗi mục ghi: nội dung cần viết, người viết, và tài liệu trong `docs/` để lấy nội dung.
>
> Phạm vi chức năng lấy theo `05-pham-vi-chuc-nang.md`; quyết định phạm vi và các điểm lệch đề bài ở §3 của file đó. Hệ thống mẫu: AmoIQ Reach (`09-tham-chieu-amoiq.md`) cho phần ngoài, Odoo (`01-nghien-cuu-odoo.md`) cho lõi nghiệp vụ. Mục 1.3 và 1.4 đã viết thành văn.
>
> Cập nhật 27/09/2026: bỏ mục Khảo sát nghiệp vụ và hệ thống tương tự theo quyết định của nhóm; các mục Phần 2 đánh số lại. Số liệu khảo sát vẫn còn ở `07-khao-sat-he-thong.md`.
>
> Cập nhật 20/10/2026: báo cáo cuối kỳ theo khung mẫu 10 mục (Report#53, khung LaTeX ở Report#54), gồm 12 phần. Khảo sát được thêm lại thành Phần 2, Kiến thức nền tảng là Phần 3. Giải pháp và Công nghệ lùi thành Phần 4 và 5, sau đó là Use Case, Phân tích yêu cầu, Thiết kế, Thực nghiệm, Kết quả, Đánh giá, Kết luận. Đánh số dưới đây theo bố cục mới.

---

## Trang bìa

- ĐẠI HỌC QUỐC GIA TP.HCM · TRƯỜNG ĐẠI HỌC BÁCH KHOA · KHOA KHOA HỌC VÀ KỸ THUẬT MÁY TÍNH
- ĐỒ ÁN CHUYÊN NGÀNH · **HK261-DAGD1-569**
- **PHÁT TRIỂN HỆ THỐNG THƯƠNG MẠI ĐIỆN TỬ DOANH NGHIỆP**
- Giảng viên hướng dẫn: ThS. Nguyễn Tuấn Khôi (004350), ThS. Vũ Ngọc Tú (004352)
- Ngành: Liên ngành KHMT – KTMT
- Sinh viên thực hiện: Trần Đăng Khoa (2211648), Nguyễn Công Thành (2313119), Nguyễn Chí Duy Khang (2311436)
- TP. Hồ Chí Minh, 09-2026

## Mục lục · Danh sách hình vẽ · Danh sách bảng

## Danh sách thành viên

| STT | Họ và tên | MSSV | Công việc | % Hoàn thành |
|---|---|---|---|---|
| 1 | Nguyễn Chí Duy Khang | 2311436 | Khó khăn kỹ thuật, công nghệ lựa chọn, kiến trúc tổng thể | – |
| 2 | Nguyễn Công Thành | 2313119 | Giới thiệu, tiêu chí thành công, tổng hợp báo cáo | – |
| 3 | Trần Đăng Khoa | 2211648 | Nhóm người dùng, khó khăn của người dùng, hướng giải pháp, các phân hệ chức năng | – |

Bảng trên là phân công viết báo cáo giai đoạn đầu.

Phân công hiện thực và báo cáo cuối kỳ, lấy theo người được giao issue trên commerio-backend và FE (19/10/2026). Cột % điền ở Report#52.

| Họ và tên | Hiện thực | Báo cáo cuối kỳ | % |
|---|---|---|---|
| Nguyễn Công Thành | Backend: nền tảng, đăng ký, đăng nhập, phân quyền; sản phẩm và kho; outbox và Kafka; thông báo thời gian thực; thanh toán, hoá đơn, đối soát, bảng tổng quan; staging, Kubernetes, Prometheus và Grafana | Khảo sát; Đánh giá; Kết luận; kết quả đo phần thanh toán, bảo mật, triển khai | – |
| Nguyễn Chí Duy Khang | Backend: quản trị công ty, đăng nhập Google, nhật ký; ảnh và bảng giá; sàn giả lập, kết nối gian hàng, ghép SKU, đồng bộ đơn và tồn; khách hàng, tạo đơn, duyệt đơn; trợ lý AI; hộp thư; mua hàng | Kiến thức nền tảng; kết quả đo phần đa kênh, kho, đơn hàng, trợ lý AI | – |
| Trần Đăng Khoa | Frontend toàn bộ màn hình; acceptance criteria và kiểm thử E2E | Thực nghiệm; gom Kết quả | – |

---

## 1. Giới thiệu — *Thành*

### 1.1 Bối cảnh và động lực
- Doanh nghiệp bán lẻ cùng lúc mở gian hàng trên nhiều sàn (Shopee, Lazada, TikTok Shop) và bán qua tin nhắn. Mỗi sàn có trang quản lý riêng, nên sản phẩm, tồn kho, đơn hàng và tiền nằm rời ở nhiều nơi.
- Hệ quả: một kho bán trên nhiều sàn, cập nhật tồn chậm là bán quá số hàng có; nhân viên mở nhiều trang để duyệt đơn; nhập hàng theo cảm tính vì không thấy tồn tổng; đối soát tiền sàn trả về bằng tay.
- Phí sàn năm 2026 cao (phí giao dịch 6% mỗi đơn ở TikTok Shop và Shopee, chưa kể hoa hồng; nguồn ở `07-khao-sat-he-thong.md` §3), nên doanh nghiệp cần biết lãi thực của từng kênh.
- Các công cụ đa kênh hiện có phải thuê bao, muốn đủ tính năng thì từ 600.000–750.000đ/tháng (`07` §2). Doanh nghiệp vừa và nhỏ cần một nền tảng dùng chung hoặc tự cài được.
- Cần thêm số liệu có nguồn: quy mô thị trường TMĐT Việt Nam, thị phần các sàn, tỉ lệ người bán dùng nhiều sàn cùng lúc.

### 1.2 Mục tiêu đồ án
- Một trang quản lý vận hành bán hàng đa kênh cho nhiều doanh nghiệp trên cùng một nền tảng, dữ liệu mỗi doanh nghiệp tách biệt.
- Bao quát chuỗi: mua hàng → nhận hàng vào kho → bán trên các kênh → duyệt đơn và giao → hoá đơn và thu tiền → trả nhà cung cấp → đối soát và lãi thực theo kênh.
- Giao diện và mô hình nhiều công ty theo AmoIQ Reach; lõi nghiệp vụ (chứng từ, kho, State Machine, phân quyền) theo Odoo.
- Doanh nghiệp tự cài đặt được, không phải trả phí thuê bao.

### 1.3 Phạm vi

Hệ thống là **một trang quản lý vận hành bán hàng đa kênh** cho **nhiều doanh nghiệp bán lẻ trên cùng một nền tảng**. Mỗi doanh nghiệp kết nối gian hàng của mình trên các sàn thương mại điện tử và các kênh tin nhắn, rồi quản lý sản phẩm, mua hàng, tồn kho, đơn hàng và tài chính của mọi kênh tại một chỗ. Người dùng hệ thống là nhân viên của doanh nghiệp; người mua không đăng nhập vào hệ thống. Phạm vi bám theo chuỗi nghiệp vụ, từ lúc đặt mua hàng của nhà cung cấp đến lúc thu được tiền và biết lãi của từng kênh.

**Trong phạm vi đồ án:**

- **Nhiều công ty.** Quản trị nền tảng tạo và quản lý các công ty. Mỗi công ty có danh mục, kho, đơn hàng, tài chính và nhân sự riêng; người dùng thuộc về một công ty và chỉ thấy dữ liệu của công ty đó.
- **Tài khoản và phân quyền.** Đăng nhập bằng JWT, hoặc qua OAuth2 (Google). Phân quyền theo vai trò trong từng công ty: Admin, Sale, và các vai trò tuỳ biến do Admin tạo, ví dụ nhân viên kho. Mọi thao tác thay đổi dữ liệu được ghi vào nhật ký (ai, lúc nào, sửa gì).
- **Danh mục sản phẩm.** Danh mục, thuộc tính, sản phẩm và biến thể theo thuộc tính (kích cỡ, màu…). Mỗi biến thể có SKU và giá riêng. SKU sinh tự động theo quy tắc của từng loại sản phẩm, mỗi công ty cấu hình được. Có lưu trữ hình ảnh và bảng giá đơn giản.
- **Kho.** Phiếu nhập, phiếu xuất, lịch sử biến động tồn theo từng biến thể. Giữ hàng khi đơn được xác nhận. Tự động cảnh báo khi tồn xuống dưới ngưỡng và sinh yêu cầu mua hàng.
- **Mua hàng.** Nhà cung cấp, yêu cầu mua hàng, đơn mua hàng. Nhận hàng sinh phiếu nhập kho; nhận thiếu thì phần còn lại chờ đợt sau. Hoá đơn nhà cung cấp trỏ về đơn mua, trả tiền bằng phiếu chi.
- **Tích hợp sàn thương mại điện tử** (Shopee, Lazada, TikTok Shop). Kết nối gian hàng qua uỷ quyền OAuth của từng sàn. Ghép biến thể với SKU trên sàn và đẩy sản phẩm ra kênh. Kéo đơn từ sàn về. Đẩy tồn lên mọi sàn mỗi khi tồn thay đổi. Cập nhật trạng thái đơn ngược lên sàn. Sàn nào không cấp được quyền truy cập thử nghiệm thì dùng sàn giả lập theo đúng định dạng API công khai của sàn đó.
- **Đơn hàng.** Đơn đến từ các sàn, từ hội thoại trong hộp thư, hoặc do Sale tạo tay; mỗi đơn mang kênh nguồn. Hồ sơ khách hàng gom thông tin liên hệ, định danh trên từng kênh và lịch sử đơn.
- **Duyệt đơn và giao hàng.** Đơn từ mọi kênh đi chung một luồng: xác nhận, nhặt hàng, đóng gói, xuất đi; xử lý được theo lô. Vòng đời đơn quản lý bằng State Machine; mọi chuyển trạng thái được kiểm tra điều kiện và ghi lịch sử. Có xử lý giao thiếu và huỷ đơn.
- **Tài chính.** Hoá đơn bán, chứng từ thu chi, hoàn tiền. Tra cứu và đối soát giao dịch theo từng cổng thanh toán.
- **Đối soát tiền sàn và lãi thực theo kênh.** Tự động kéo báo cáo thanh toán của Shopee, Lazada, TikTok Shop, khớp tiền sàn trả về với từng đơn, đánh dấu chênh lệch và sinh phiếu thu. Tính lãi thực theo từng kênh (doanh thu trừ giá vốn, phí sàn, phí cổng thanh toán, phí vận chuyển) trên cùng một sổ chứng từ.
- **Thanh toán qua link.** Sale tạo link thanh toán VNPay, MoMo, ZaloPay hoặc VietQR cho một đơn và gửi khách qua hộp thư; cổng báo kết quả về qua webhook và đơn tự cập nhật. Hỗ trợ thanh toán nhiều đợt. Chạy trên môi trường sandbox của từng cổng.
- **Hộp thư chung.** Gom tin nhắn khách hàng từ nhiều kênh, theo mô hình của Pancake. Giao hội thoại cho Sale, gắn nhãn, ghi chú, trả lời ngay trong hệ thống, tạo đơn và gửi link thanh toán từ hội thoại. Hiện thực với Facebook Messenger và email; chat Shopee và TikTok Shop làm cùng đợt tích hợp sàn nếu sàn cấp quyền; Zalo OA làm nếu nhóm tạo được tài khoản OA.
- **Thông báo thời gian thực** qua WebSocket/SSE: đơn mới, đơn đổi trạng thái, thanh toán thành công, tồn dưới ngưỡng, hàng nhập về.
- **Trợ lý AI cho người bán**, có mặt ở mọi màn hình. Admin và Sale hỏi bằng tiếng Việt trên dữ liệu gộp của mọi kênh, ví dụ "kênh nào lãi nhất tháng này sau phí sàn?", "món nào sắp hết, đơn mua nào chưa về?". Trong hộp thư, trợ lý gợi ý câu trả lời để Sale tư vấn khách; Sale duyệt rồi mới gửi. Trợ lý chỉ đọc dữ liệu, không tự sửa.
- **Báo cáo** hiệu quả bán hàng, đơn, sản phẩm, giao hàng, mua hàng, lãi theo kênh; xuất được báo cáo.
- **Hạ tầng và chất lượng.** Unit test và E2E test. Đóng gói Docker, triển khai Kubernetes, giám sát bằng Prometheus và Grafana.
- **Tự cài đặt.** Doanh nghiệp tự triển khai được trên hạ tầng của mình bằng Docker Compose hoặc Kubernetes. Mọi cấu hình truyền qua biến môi trường, không phụ thuộc dịch vụ trả phí bắt buộc.

**Ngoài phạm vi đồ án:**

- **Website bán hàng, giỏ hàng và tài khoản người mua.** Người mua đặt hàng trên sàn hoặc qua tin nhắn.
- **CRM và marketing:** pipeline khách tiềm năng, khách thân thiết, khôi phục giỏ hàng, chiến dịch quảng cáo.
- **Nhân sự và chi phí nội bộ:** bảng lương, lịch ca, chi phí vận hành.
- **Sản phẩm đặc thù ngành** (bán theo cân, trang sức, sản phẩm đặt làm riêng) và **dịch vụ** (đặt lịch, thẻ thành viên, thẻ quà tặng).
- **Kế toán kép đầy đủ** với hệ thống tài khoản, và đối chiếu sao kê ngân hàng.
- **Nhiều kho, theo dõi lô và số serial, nhiều tiền tệ, định giá tồn kho theo FIFO, sản xuất.**
- **Xử lý tiền thật.** Mọi cổng thanh toán chỉ chạy trên sandbox.
- **Dịch vụ vận chuyển bên thứ ba** (GHN, GHTK…). Đơn từ sàn giao theo vận chuyển của chính sàn; đơn từ hộp thư do Sale cập nhật trạng thái giao.
- **Các chức năng riêng của từng sàn** như quảng cáo, khuyến mãi, livestream, đánh giá sản phẩm.
- **Tin nhắn qua SMS, Zalo cá nhân, Instagram, WhatsApp, Line, Telegram.**

Các mục ngoài phạm vi đều là những khối việc riêng, mỗi khối tốn vài tuần. Giữ ranh giới này để thời gian dồn vào phần trọng tâm: chuỗi hàng từ mua đến giao, đồng bộ tồn và đơn giữa các kênh, duyệt đơn theo State Machine, và chuỗi tiền từ thanh toán đến đối soát.

### 1.4 Bố cục báo cáo

Bản trong báo cáo ở `gioi-thieu.tex` mục Bố cục báo cáo; sửa ở đây thì sửa cả bên đó.

**Phần 1** giới thiệu bối cảnh, mục tiêu và phạm vi của đồ án.

**Phần 2** khảo sát các hệ thống bán hàng đa kênh hiện có và những vấn đề các hệ thống này chưa giải quyết.

**Phần 3** giải thích các kiến thức nền tảng mà giải pháp và công nghệ của đồ án dựa vào.

**Phần 4** phân tích nhóm người dùng cùng những khó khăn họ đang gặp, rồi trình bày hướng giải pháp, các phân hệ chức năng và tiêu chí đánh giá thành công.

**Phần 5** trình bày các khó khăn kỹ thuật của hệ thống và công nghệ được chọn để giải quyết từng khó khăn đó.

**Phần 6** mô tả các tác nhân và use case của hệ thống, chia theo nhóm chức năng. Mỗi nhóm có một biểu đồ Use Case và bảng đặc tả cho từng use case.

**Phần 7** phân tích yêu cầu bằng biểu đồ trạng thái, biểu đồ hoạt động và biểu đồ luồng dữ liệu. **Phần 8** trình bày thiết kế: mẫu thiết kế, biểu đồ lớp, biểu đồ tuần tự, kiến trúc và mô hình dữ liệu.

**Phần 9** mô tả môi trường, dữ liệu, điều kiện và kịch bản thực nghiệm. **Phần 10** trình bày kết quả đo theo từng tiêu chí thành công.

**Phần 11** đánh giá điểm mạnh và điểm yếu của hệ thống. **Phần 12** kết luận và nêu hướng phát triển.

## 2. Khảo sát hệ thống hiện có — *Thành* (Report#48)

File `khao-sat.tex`. Không cần MVP.

- Đoạn mở: khảo sát bằng cách nào, bao nhiêu hệ thống, thời gian khảo sát.
- **2.1 Các hệ thống đã có:** mỗi hệ thống một đoạn ngắn: Odoo, Sapo, Haravan, Nhanh.vn, KiotViet, Pancake, BigSeller, Seller Center của sàn.
- **2.2 So sánh:** bảng theo tiêu chí, mỗi ô có nguồn và ngày truy cập. Kiểm lại từng ô theo `07-khao-sat-he-thong.md` §5.
- **2.3 Những vấn đề chưa được giải quyết:** mỗi vấn đề nối tới một khó khăn KK-xx ở 4.2.
- Nguồn nháp: Report `draft/2.1-khao-sat.md`. Bản nháp bị bỏ ngày 27/09/2026; đọc lại lý do trước khi dùng.

## 3. Kiến thức nền tảng — *Khang* (Report#49)

File `kien-thuc-nen-tang.tex`. Không cần MVP. Mỗi khái niệm 1–2 đoạn: nó là gì, giải quyết vấn đề gì, đồ án dùng nó ở đâu; ít nhất một nguồn trong `ref.bib`. Cơ chế cụ thể trong Commerio để ở Phần 5, không lặp lại.

- **3.1 Kiến trúc modular monolith**, so với microservice (`17-modular-monolith.md`).
- **3.2 Transactional outbox và hàng đợi sự kiện:** outbox, Kafka, consumer chống xử lý trùng.
- **3.3 State Machine:** vòng đời đơn hàng, chuyển trạng thái hợp lệ (QT-25, `19-mo-hinh-du-lieu.md` §4).
- **3.4 Xác thực và phân quyền:** OAuth2, JWT, RBAC, Row-Level Security theo `company_id`.
- **3.5 Idempotency:** cổng thanh toán gửi lại webhook.
- **3.6 Truyền dữ liệu thời gian thực:** WebSocket, SSE.
- **3.7 Truy xuất tăng cường cho mô hình ngôn ngữ:** RAG, embedding, pgvector.
- **3.8 Container, Kubernetes và giám sát:** mức khái niệm.

## 4. Giải pháp

### 4.1 Nhóm người dùng — *Khoa*
- Bảng: vai trò, bối cảnh sử dụng, tần suất, việc chính.
- Quản trị nền tảng: tạo và quản lý công ty.
- Admin công ty: cấu hình danh mục, SKU Rules, kho, nhà cung cấp, nhân viên và vai trò, kết nối sàn; xem báo cáo và lãi theo kênh.
- Sale: xử lý hộp thư, tạo đơn và gửi link thanh toán, duyệt đơn từ mọi kênh.
- Nhân viên kho (vai trò tuỳ biến): nhận hàng từ đơn mua, nhặt hàng, đóng gói, xuất đi.
- Người mua không phải người dùng; họ xuất hiện như hồ sơ khách hàng và người nhận link thanh toán.

### 4.2 Khó khăn của người dùng hiện nay — *Khoa*
- Bảng: khó khăn và hệ quả, theo từng vai trò.

### 4.3 Hướng giải pháp — *Khoa*
- Bảng ánh xạ khó khăn sang giải pháp: mỗi khó khăn ở 4.2 có một cơ chế cụ thể trong hệ thống trả lời.

### 4.4 Các phân hệ chức năng — *Khoa*
- Platform, Identity, Catalog, Pricing, Inventory, Logistics, Sales, Fulfillment, Finance, Payment, Channel, Inbox, Notification, Assistant, Report.
- Mỗi phân hệ: làm được gì, cho vai trò nào, nối với phân hệ nào. Nguồn: `05-pham-vi-chuc-nang.md` §1, `03-thiet-ke-kien-truc.md` §2–12, `04-cong-thanh-toan.md`, `08-kenh-tin-nhan.md`, `09-tham-chieu-amoiq.md` §3.

### 4.5 Tiêu chí thành công — *Thành*
- Trong báo cáo chia sáu nhóm: Đồng bộ đa kênh, Kho và mua hàng, Đơn hàng và thanh toán, Bảo mật, Trợ lý AI, Triển khai và giám sát. Phần 9 và Phần 10 đo theo đúng sáu nhóm này.
- Mỗi tiêu chí phải đo được. Ví dụ:
  - Đơn đặt trên sàn xuất hiện trong hệ thống sau tối đa N phút.
  - Bán một món ở một kênh thì tồn trên mọi kênh còn lại giảm theo.
  - Nhận hàng từ đơn mua thì tồn tăng đúng số nhận, phần thiếu còn chờ.
  - Người dùng công ty A gọi API với mã bản ghi của công ty B thì bị từ chối.
  - Đơn chỉ chuyển trạng thái theo State Machine; chuyển sai bị từ chối.
  - Webhook thanh toán gửi lặp không tạo hai khoản thu.
  - Tồn dưới ngưỡng thì Admin nhận thông báo trong vài giây, kèm yêu cầu mua hàng.
  - Lãi theo kênh khớp báo cáo thanh toán của sàn, sai lệch dưới 1%.
  - Trợ lý AI trả lời đúng một bộ câu hỏi mẫu về doanh thu, lãi, tồn so với truy vấn trực tiếp.
  - Cài mới toàn bộ hệ thống từ mã nguồn bằng một lệnh theo hướng dẫn.

## 5. Công nghệ sử dụng — *Khang*

### 5.1 Khó khăn kỹ thuật
Mỗi khó khăn phát sinh từ bài toán, không phải từ điều kiện làm đồ án:
- Một kho, nhiều kênh bán: đơn về từ nhiều sàn gần như cùng lúc, tồn trên sàn cập nhật có độ trễ, nên có thể bán quá số hàng có. Các nhà cung cấp hiện có tự thừa nhận điều này (`07` §2).
- Mỗi sàn một API khác nhau (ký request, uỷ quyền OAuth, làm mới token, giới hạn số lần gọi, webhook hoặc phải hỏi định kỳ). Cần một lớp adapter chung để phần còn lại của hệ thống không phải biết sàn nào.
- Ghép sản phẩm giữa hệ thống và từng sàn: một biến thể ứng với các SKU khác nhau trên mỗi sàn.
- Đối soát tiền sàn: báo cáo thanh toán của mỗi sàn một định dạng, tiền về trễ và gộp nhiều đơn, phải khớp ngược về từng đơn.
- Mỗi kênh tin nhắn một luật trả lời khác nhau (Messenger 24 giờ, 7 ngày nếu nhân viên trả lời; Zalo OA 7 ngày). Webhook tin đến có thể lỡ hoặc trùng. Nguồn: `08-kenh-tin-nhan.md` §2–3.
- Một thao tác sinh nhiều chứng từ phải nhất quán: xác nhận đơn giữ hàng; nhận hàng sinh phiếu nhập và cập nhật đơn mua; thanh toán sinh phiếu thu.
- Webhook thanh toán gửi lặp hoặc đến trễ; bốn cổng có bốn cách ký và xác minh khác nhau.
- Vòng đời đơn bán và đơn mua nhiều nhánh (giao thiếu, nhận thiếu, huỷ, hoàn), phải chặn mọi chuyển trạng thái sai.
- Sự kiện từ giao dịch sang tiến trình nền (`worker`, `realtime`) có thể mất, lặp, sai thứ tự (KT-13, `17-modular-monolith.md` §5).
- Thông báo thời gian thực tới đúng người theo công ty và vai trò.
- Tách dữ liệu giữa các công ty trên cùng một cơ sở dữ liệu: quên lọc `companyId` ở một truy vấn là lộ dữ liệu công ty khác. Trợ lý AI cũng không được đọc vượt công ty.
- Phân quyền theo vai trò tuỳ biến trong từng công ty và theo quan hệ sở hữu dữ liệu.

### 5.2 Công nghệ lựa chọn
Stack theo đề bài, trừ cơ sở dữ liệu đổi sang PostgreSQL (`17-modular-monolith.md`). Mục này không so sánh các phương án, mà nói mỗi công nghệ giải khó khăn nào ở 5.1:
- **5.2.1 Kiến trúc tổng thể:** modular monolith, 19 module (mỗi phân hệ một module, Identity tách auth/staff/access, thêm audit, files), mỗi module 4 lớp và một schema; ba tiến trình `api`, `realtime`, `worker` dùng chung một image.
- **5.2.2 Backend:** Node.js/Express, TypeScript, Zod, xử lý lỗi tập trung.
- **5.2.3 Cơ sở dữ liệu:** PostgreSQL 18, Row-Level Security theo `company_id`, khoá dòng, CHECK, UNIQUE, `numeric`, `jsonb`, pgvector; Redis cho bộ đệm, khoá, giới hạn gọi sàn.
- **5.2.4 Frontend:** Next.js 16, React 19, TailwindCSS v4.
- **5.2.5 Giao tiếp giữa các module:** gọi đồng bộ qua API công khai của module, cùng tiến trình và cùng giao dịch; sự kiện bất đồng bộ sang `worker`, `realtime` qua Kafka + transactional outbox (KT-13).
- **5.2.6 Xác thực và phân quyền:** OAuth2, JWT mang công ty và vai trò, RBAC với vai trò tuỳ biến theo từng công ty, audit log.
- **5.2.7 Thời gian thực:** WebSocket/SSE.
- **5.2.8 Thanh toán:** link thanh toán VNPay, MoMo, ZaloPay, VietQR trên sandbox. Nguồn: `04-cong-thanh-toan.md`.
- **5.2.9 Tích hợp sàn:** adapter chung cho từng sàn, hàng đợi đồng bộ trên Redis để chịu giới hạn số lần gọi và thử lại khi lỗi, nhận webhook của sàn.
- **5.2.10 Trợ lý AI cho người bán:** hỏi đáp trên dữ liệu gộp, chỉ đọc, luôn lọc theo `companyId` của người hỏi.
- **5.2.11 Kiểm thử:** unit test, E2E (Cypress).
- **5.2.12 Triển khai và giám sát:** Docker, Kubernetes, Prometheus, Grafana; quy trình Git Flow.

### 5.3 Tổng hợp
- Bảng: lớp, công nghệ, khó khăn được đáp ứng.

## 6. Use Case — *cả nhóm*

File `use-case.tex`, mỗi use case một file trong `sections/uc/`. Danh sách use case ở `14-danh-sach-use-case.md`.

- **6.1 Tác nhân.**
- **6.2–6.12** mỗi gói một mục, có biểu đồ Use Case và bảng đặc tả: Nền tảng và tài khoản; Sản phẩm và giá; Kho; Mua hàng; Bán hàng và duyệt đơn; Thanh toán và tài chính; Kết nối sàn; Hộp thư; Thông báo; Trợ lý AI; Báo cáo. Gói ghi "tuỳ chọn" trong báo cáo giữ nguyên nhãn đó.

## 7. Phân tích yêu cầu — *cả nhóm*

File `phan-tich-yeu-cau.tex`. Danh sách hình, người vẽ và quy ước vẽ ở `18-danh-sach-bieu-do.md`.

- **Biểu đồ trạng thái:** đơn hàng, phiếu xuất (Report#41), hoá đơn (Report#38).
- **Biểu đồ hoạt động:** mua hàng → nhập kho, đơn không đủ hàng (Report#41); xử lý đơn sàn, đối soát tiền sàn, bán hàng → thu tiền (Report#38).
- **DFD:** mức 0, mức 1, mức 2 Thanh toán (Report#34); mức 2 Bán hàng (Report#40); mức 2 Kết nối sàn (Report#37).

## 8. Thiết kế — *cả nhóm*

File `thiet-ke.tex`. Pattern theo `16-design-pattern.md`, kiến trúc theo `17-modular-monolith.md`, dữ liệu theo `19-mo-hinh-du-lieu.md`.

- **Mẫu thiết kế và biểu đồ lớp:** State đơn hàng (Report#42), Strategy + Factory cổng thanh toán (Report#36), Adapter + Abstract Factory nhiều sàn, Template Method webhook (Report#39).
- **Biểu đồ tuần tự:** duyệt đơn → xuất kho, đẩy tồn lên sàn, tạo đơn từ hội thoại (Report#42); thanh toán qua cổng, middleware xác thực (Report#36); nhận đơn sàn (Report#39).
- **Kiến trúc và triển khai:** package 19 module, kiến trúc tổng thể, deployment, CI/CD (Report#35).
- **Mô hình dữ liệu:** ERD theo nhóm module và ERD tổng quát (Report#33, #37, #40).

## 9. Thực nghiệm — *Khoa* (Report#50)

File `thuc-nghiem.tex`. Đợt 1 làm ngay, đợt 2 cần MVP.

- Đoạn mở: thực nghiệm để kiểm các tiêu chí ở 4.5.
- **9.1 Môi trường thực nghiệm:** cấu hình máy, cụm Kubernetes, tên miền; Docker Compose cho môi trường phát triển (đợt 2).
- **9.2 Dữ liệu thực nghiệm:** dữ liệu giả, số công ty, sản phẩm, biến thể, đơn; cách sinh.
- **9.3 Điều kiện thực nghiệm:** cổng thanh toán sandbox, sàn giả lập thay sàn thật và giới hạn của phép đo đối soát.
- **9.4 Kịch bản đo:** bảng tiêu chí → cách đo (test tự động hay kiểm tay) → kịch bản → số liệu cần ghi; công cụ: unit test, Cypress E2E, công cụ tải.

## 10. Kết quả — *cả nhóm, Khoa gom* (Report#51)

File `ket-qua.tex`. Cần MVP. Mỗi mục là một nhóm tiêu chí ở 4.5; người làm chức năng nào thì đo phần đó.

- **10.1 Đồng bộ đa kênh** — Khang. **10.2 Kho và mua hàng** — Khang.
- **10.3 Đơn hàng và thanh toán** — State Machine: Khang; thanh toán, đối soát: Thành.
- **10.4 Bảo mật** — Thành. **10.5 Trợ lý AI** — Khang. **10.6 Triển khai và giám sát** — Thành.
- **10.7 Tổng hợp** — Khoa: bảng đạt / chưa đạt cho từng tiêu chí. Tiêu chí chưa đạt ghi rõ lý do; ghi rõ đo trên sàn thật hay sàn giả lập.

## 11. Đánh giá — *Thành* (Report#52)

File `danh-gia.tex`. Chờ Phần 10; không viết cảm tính.

- **11.1 Điểm mạnh:** từ các tiêu chí đạt; so với các hệ thống ở Phần 2.
- **11.2 Điểm yếu:** tiêu chí chưa đạt, phần dùng sàn giả lập, phần ngoài phạm vi.

## 12. Kết luận và hướng phát triển — *Thành* (Report#52)

File `ket-luan.tex`.

- **12.1 Kết luận:** đối chiếu từng mục tiêu ở 1.2.
- **12.2 Hướng phát triển:** từ các việc còn dở lúc nộp, theo danh sách issue ở Report#52.

## Tài liệu tham khảo
- Theo mẫu báo cáo cũ: tác giả, tiêu đề, năm, URL, ngày truy cập.

---

## Báo cáo cuối kỳ — khung mẫu 10 mục

Cập nhật 19/10/2026 theo khung mẫu report và presentation của nhóm, sửa 20/10/2026 theo Report#54. Theo dõi chung ở Report#53. Bảng này nối mục trong mẫu với phần trong báo cáo; nội dung từng phần ở các mục 1–12 phía trên.

| # | Mục trong mẫu | Phần trong báo cáo | File | Người viết | Issue |
|---|---|---|---|---|---|
| 1 | Vấn đề → tóm tắt giải pháp | 1. Giới thiệu | `gioi-thieu.tex` | Thành | đã có |
| 2 | Lit review | 2. Khảo sát hệ thống hiện có | `khao-sat.tex` | Thành | Report#48 |
| 3 | Kiến thức nền tảng | 3. Kiến thức nền tảng | `kien-thuc-nen-tang.tex` | Khang | Report#49 |
| 4 | Tiếp cận của nhóm | 4. Giải pháp, 5. Công nghệ, 6. Use Case, 7. Phân tích yêu cầu, 8. Thiết kế (Hiện thực còn để dành) | `giai-phap`, `cong-nghe`, `use-case`, `phan-tich-yeu-cau`, `thiet-ke` | cả nhóm | biểu đồ: Report#33–#42 |
| 5 | Thí nghiệm | 9. Thực nghiệm | `thuc-nghiem.tex` | Khoa | Report#50 |
| 6 | Kết quả | 10. Kết quả | `ket-qua.tex` | cả nhóm, Khoa gom | Report#51 |
| 7–8 | Điểm mạnh, điểm yếu | 11. Đánh giá | `danh-gia.tex` | Thành | Report#52 |
| 9 | Kết luận, hướng cải tiến | 12. Kết luận và hướng phát triển | `ket-luan.tex` | Thành | Report#52 |
| 10 | Phân công công việc | Danh sách thành viên | `danh-sach-thanh-vien.tex` | Thành | Report#52 (% hoàn thành) |
