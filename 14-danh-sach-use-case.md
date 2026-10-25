# Danh sách tác nhân và Use Case

> Nguồn: báo cáo `report/` bản `main` = `b3ed07e`: 1.2, 1.3, 2.1, bảng 2.4, 2.5, Phần 3. Soạn 05/10/2026, cập nhật 06/10/2026.
> 11 gói, 53 use case. Bản trước có 74 use case; đã gộp các use case tách quá vụn và bỏ các việc hệ thống tự chạy (xem mục 4).

## 1. Phân công

| Người | Gói | Mã | Số UC |
|---|---|---|---|
| **Thành** | Nền tảng và tài khoản; Thông báo; Trợ lý AI; Báo cáo; biểu đồ tổng quát | PI, NO, AI, RP | 14 |
| **Khoa** | Sản phẩm và giá; Kho; Mua hàng; Bán hàng và duyệt đơn | CP, IN, PU, SF | 22 |
| **Khang** | Thanh toán và tài chính; Kết nối sàn; Hộp thư | PF, CH, IB | 18 |

Mỗi người chạy skill `use-case` cho từng use case của mình (`/use-case <mã>`, xem `.claude/skills/use-case/HUONG-DAN.md`). Mỗi lần: đặc tả theo mẫu ở mục 6 → duyệt → thêm vào biểu đồ của gói → duyệt → đưa vào báo cáo. Quy tắc nghiệp vụ lấy ở mục 5, ví dụ đặc tả ở mục 7.

Thứ tự:
- Thành chạy use case đầu tiên. Lần đó skill dựng khung `sections/use-case.tex` trong báo cáo; hai người còn lại pull về rồi mới bắt đầu.
- Biểu đồ tổng quát (Thành) vẽ sau cùng, khi mọi gói đã có biểu đồ.

Use case nối giữa hai gói (ví dụ UC-IB-04 include UC-SF-01) thì người giữ gói chứa use case đó vẽ, và chỉ ghi mã use case của gói kia (elip xám), không vẽ lại, không cần chờ gói kia làm xong.

## 2. Tác nhân

### 2.1. Tác nhân trong hệ thống

| Tác nhân | Ghi chú |
|---|---|
| Nhân viên công ty | Tác nhân trừu tượng. Mọi người dùng thuộc một công ty kế thừa tác nhân này |
| CEO | Kế thừa Admin. Mặc định giữ mọi quyền tài chính và quyền duyệt đơn mua |
| Admin | Cấu hình và vận hành; không có quyền kho, mua hàng, tài chính |
| Sale | Bán qua hộp thư, xử lý đơn hộp thư và đơn tạo tay |
| Nhân viên kho | Vai trò tuỳ biến do CEO tạo. Trên biểu đồ ghi chú là ví dụ về một tập quyền |
| Kế toán | Vai trò tuỳ biến do CEO tạo. Làm các use case tài chính khi được CEO gán quyền |
| Quản trị nền tảng | Không thuộc công ty nào. Tài khoản tạo sẵn khi dựng hệ thống |

Kế thừa: CEO, Admin, Sale, Nhân viên kho, Kế toán → Nhân viên công ty; CEO → Admin.

"Người có quyền tài chính" trong các bảng dưới là CEO, hoặc Kế toán khi được CEO gán quyền tương ứng.

### 2.2. Tác nhân bên ngoài

| Tác nhân | Tương tác |
|---|---|
| Người đăng ký | Chưa có tài khoản; đăng ký công ty và trở thành CEO |
| Người được mời | Chưa có tài khoản trong công ty; mở link mời, xác minh email bằng mã, đặt mật khẩu hoặc đăng nhập tài khoản đã có, thiết lập xác thực hai lớp, chờ Admin duyệt. Duyệt xong thành Nhân viên công ty (thêm 21/10/2026, #7, chờ Thành chốt) |
| Khách hàng | Không đăng nhập. Nhắn tin qua kênh tin nhắn, trả tiền qua mã QR hoặc link ở trang của cổng |
| Sàn TMĐT | Sàn thật hoặc sàn giả lập: uỷ quyền OAuth, webhook đơn và trạng thái giao, nhận tồn, sản phẩm, trạng thái đơn, cung cấp báo cáo thanh toán |
| Cổng thanh toán | VNPay, MoMo, ZaloPay: tạo mã, huỷ mã, webhook kết quả, tra cứu giao dịch |
| SePay | Báo tiền vào cho mã VietQR |
| Kênh tin nhắn | Messenger, email, chat sàn, Zalo OA |
| OpenAI | Mô hình ngôn ngữ cho trợ lý AI |
| Google | Đăng nhập bằng tài khoản Google (OAuth2) |
| Bộ hẹn giờ | Tác vụ định kỳ: vét đơn và trạng thái giao từ sàn, kéo báo cáo thanh toán, tra cứu thanh toán quá hạn |

## 3. Use Case theo gói

Gói có chữ "(tuỳ chọn)" ứng với phân hệ tuỳ chọn ở bảng 2.4.

### 3.1. Nền tảng và tài khoản (PI) — Thành

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-PI-01 | Đăng ký công ty | Người đăng ký | | Gồm chọn phân hệ tuỳ chọn. Người đăng ký thành CEO |
| UC-PI-02 | Bật, tắt phân hệ tuỳ chọn | CEO | | Tắt chỉ khi phân hệ chưa có dữ liệu |
| UC-PI-03 | Đăng nhập | Nhân viên công ty, Quản trị nền tảng | Google | extend: đăng nhập bằng Google |
| UC-PI-04 | Đổi mật khẩu, quên mật khẩu | Nhân viên công ty, Quản trị nền tảng | | |
| UC-PI-05 | Quản lý tài khoản nhân viên | Admin | | Tạo link mời, duyệt yêu cầu tham gia, gán vai trò, tạm khoá, mở khoá. CEO kế thừa |
| UC-PI-06 | Quản lý vai trò tuỳ biến | Admin | | Chỉ chọn được quyền mình đang có; vai trò có sẵn không sửa được. CEO kế thừa, tạo được vai trò có quyền tài chính |
| UC-PI-07 | Xem nhật ký thao tác trong công ty | Admin | | CEO kế thừa |
| UC-PI-08 | Quản lý công ty | Quản trị nền tảng | | Xem danh sách, khoá, mở khoá công ty; xem nhật ký cấp nền tảng |
| UC-PI-09 | Tham gia công ty qua link mời | Người được mời | | Xác minh email bằng mã, đặt mật khẩu, thiết lập xác thực hai lớp, chờ duyệt. Admin duyệt ở UC-PI-05 (thêm 21/10/2026, #7, chờ Thành chốt) |

### 3.2. Thông báo (NO) — Thành

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-NO-01 | Nhận thông báo thời gian thực | Nhân viên công ty | | Đơn mới, đơn đổi trạng thái, đơn thiếu hàng → Sale; thanh toán thành công → Sale, người có quyền tài chính; tồn dưới ngưỡng, hàng nhập về → Nhân viên kho, Admin; đơn mua chờ duyệt → người có quyền duyệt đơn mua (chốt 07/10/2026) |

### 3.3. Trợ lý AI (AI, tuỳ chọn) — Thành

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-AI-01 | Hỏi trợ lý AI | Nhân viên công ty | OpenAI | Hỏi số liệu và tài liệu nội bộ. Chỉ trong công ty và quyền người hỏi; vượt quyền thì từ chối; câu trả lời về tài liệu ghi nguồn |
| UC-AI-02 | Quản lý tài liệu nội bộ | Admin | | Tải lên, chọn vai trò được xem. CEO kế thừa |

### 3.4. Báo cáo (RP, tuỳ chọn) — Thành

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-RP-01 | Xem báo cáo | Nhân viên công ty | | Theo quyền: bảng tổng quan, dòng tiền, lãi theo kênh, kết quả đối soát (người có quyền tài chính); báo cáo vận hành đơn, kho, giao hàng, mua hàng (Admin) |
| UC-RP-02 | Xuất báo cáo ra tệp | Nhân viên công ty | | extend UC-RP-01 |

### 3.5. Sản phẩm và giá (CP) — Khoa

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-CP-01 | Quản lý danh mục, thuộc tính, quy tắc SKU | Admin | | |
| UC-CP-02 | Quản lý sản phẩm, biến thể | Admin | | Gồm sinh SKU theo quy tắc, tải ảnh |
| UC-CP-03 | Quản lý bảng giá | Admin | | Giá chuẩn và giá theo kênh |
| UC-CP-04 | Tra cứu sản phẩm | Sale | | CEO, Admin cũng xem được |

### 3.6. Kho (IN) — Khoa

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-IN-01 | Xem tồn kho | Nhân viên kho, Admin | | Tồn, lịch sử biến động. Giá vốn, giá trị tồn chỉ hiện với CEO |
| UC-IN-02 | Đặt ngưỡng tồn | Admin | | |
| UC-IN-03 | Lập phiếu nhập hoàn | Nhân viên kho | | Hàng của đơn giao không thành công quay về |

### 3.7. Mua hàng (PU, tuỳ chọn) — Khoa

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-PU-01 | Quản lý nhà cung cấp | Admin | | |
| UC-PU-02 | Lập đơn mua, gửi duyệt | Nhân viên kho | | Gồm hoàn thiện đơn nháp hệ thống sinh khi tồn dưới ngưỡng |
| UC-PU-03 | Duyệt, từ chối đơn mua | CEO | | Vai trò được CEO gán quyền duyệt cũng làm được. Ví dụ đặc tả ở mục 7 |
| UC-PU-04 | Huỷ đơn mua | Nhân viên kho, CEO | | Nhân viên kho: khi Nháp hoặc Chờ duyệt. CEO: khi đã duyệt mà chưa nhận hàng |
| UC-PU-05 | Nhận hàng theo đơn mua | Nhân viên kho | | Gồm lập phiếu nhập. Nhận thiếu thì phần còn lại chờ đợt sau |

### 3.8. Bán hàng và duyệt đơn (SF) — Khoa

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-SF-01 | Tạo đơn tạo tay | Sale | | Gồm chọn trả trước hoặc COD |
| UC-SF-02 | Xem hồ sơ khách hàng | Sale | | |
| UC-SF-03 | Nhận đơn từ sàn | Sàn TMĐT, Bộ hẹn giờ | | Webhook, có tác vụ định kỳ vét bù. Giữ được hàng thì tự xác nhận |
| UC-SF-04 | Xác nhận đơn | Sale | | Đơn hộp thư, đơn tạo tay. Gồm giữ hàng |
| UC-SF-05 | Xử lý đơn không đủ hàng | Sale | | Đơn sàn: chờ hàng, hoặc huỷ trên Seller Center rồi hệ thống kéo trạng thái về |
| UC-SF-06 | Huỷ đơn | Sale, Admin | Cổng thanh toán | Đơn hộp thư, đơn tạo tay, trước khi xuất kho. Gồm trả hàng đang giữ, huỷ mã thanh toán chưa trả |
| UC-SF-07 | Nhặt hàng, đóng gói theo lô | Nhân viên kho | | |
| UC-SF-08 | Xuất kho | Nhân viên kho | | Đơn hộp thư, đơn tạo tay trả trước phải đã thu đủ. Gồm lập phiếu xuất, sinh hoá đơn bán |
| UC-SF-09 | Cập nhật trạng thái giao | Sale | Sàn TMĐT, Bộ hẹn giờ | Sale cập nhật đơn hộp thư, đơn tạo tay; đơn sàn đồng bộ từ sàn |
| UC-SF-10 | Theo dõi đơn | Admin | | CEO kế thừa |

### 3.9. Thanh toán và tài chính (PF) — Khang

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-PF-01 | Tạo, gửi mã QR hoặc link thanh toán | Sale | Cổng thanh toán | Đơn trả trước, mỗi đơn một lần |
| UC-PF-02 | Trả tiền qua mã QR hoặc link | Khách hàng | Cổng thanh toán, SePay | Ở trang của cổng hoặc ứng dụng ngân hàng |
| UC-PF-03 | Nhận kết quả thanh toán | Cổng thanh toán, SePay | Bộ hẹn giờ | Webhook, kèm tra cứu thanh toán quá hạn. Gồm sinh phiếu thu; gửi lặp chỉ ghi một lần |
| UC-PF-04 | Xác nhận đã nhận tiền COD | Người có quyền tài chính | | Gồm sinh phiếu thu |
| UC-PF-05 | Lập phiếu chi | Người có quyền tài chính | | |
| UC-PF-06 | Hoàn tiền cho khách | Người có quyền tài chính | | Chuyển khoản tay; include UC-PF-05 |
| UC-PF-07 | Xử lý khoản thu chưa khớp | Người có quyền tài chính | | Gán tay vào đơn hoặc hoàn lại |
| UC-PF-08 | Ghi nhận hoá đơn nhà cung cấp | Người có quyền tài chính | | Trỏ về đơn mua; trả bằng UC-PF-05 |
| UC-PF-09 | Lập chứng từ đảo | Người có quyền tài chính | | Sửa chứng từ đã ghi sổ |
| UC-PF-10 | Đối soát tiền sàn | Bộ hẹn giờ | Sàn TMĐT | Kéo báo cáo, khớp từng đơn, đánh dấu chênh lệch, gắn nhãn hoàn tiền, sinh phiếu thu |
| UC-PF-11 | Cấu hình khoá kết nối cổng thanh toán | Admin | | |

### 3.10. Kết nối sàn (CH, tuỳ chọn) — Khang

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-CH-01 | Kết nối gian hàng | Admin | Sàn TMĐT | Uỷ quyền OAuth |
| UC-CH-02 | Ghép SKU, đẩy sản phẩm và giá lên sàn | Admin | Sàn TMĐT | |
| UC-CH-03 | Xem đơn theo kênh | Sale | | |

### 3.11. Hộp thư (IB, tuỳ chọn) — Khang

| Mã | Use case | Tác nhân chính | Tác nhân phụ | Quan hệ, ghi chú |
|---|---|---|---|---|
| UC-IB-01 | Nhận tin nhắn của khách | Kênh tin nhắn | | Khách hàng nhắn qua kênh |
| UC-IB-02 | Phân công hội thoại | Admin | | |
| UC-IB-03 | Trả lời khách | Sale | Kênh tin nhắn, OpenAI | Gồm gắn nhãn, ghi chú. extend: xem gợi ý trả lời của trợ lý AI (cần bật Assistant); Sale sửa hoặc duyệt rồi mới gửi |
| UC-IB-04 | Tạo đơn từ hội thoại | Sale | | Thông tin khách điền sẵn. include UC-SF-01; extend UC-PF-01 |

## 4. Việc hệ thống tự chạy

Không vẽ thành use case riêng vì không có người khởi động. Ghi vào luồng của use case tương ứng:

| Việc | Ghi vào luồng của |
|---|---|
| Cảnh báo tồn dưới ngưỡng, sinh đơn mua nháp | UC-PU-05, UC-SF-08 (lúc tồn giảm); UC-PU-02 (bước nhận đơn nháp) |
| Đẩy tồn lên sàn | Mọi use case làm tồn khả dụng đổi: UC-SF-03, UC-SF-04, UC-SF-06, UC-SF-08, UC-PU-05, UC-IN-03 |
| Cập nhật trạng thái đơn lên sàn | UC-SF-07, UC-SF-08 |
| Tra cứu thanh toán quá hạn | UC-PF-03 |

CEO đồng ý gửi dữ liệu tới OpenAI: không tách use case riêng; là bước khi bật phân hệ Assistant trong UC-PI-01 và UC-PI-02 (chốt 08/10/2026, docs/13 #15). Khi tải tài liệu nội bộ (UC-AI-02), Admin chọn được mọi vai trò của công ty làm vai trò được xem (chốt 08/10/2026).

## 5. Mục tiêu và quy tắc nghiệp vụ

Tổng hợp từ báo cáo bản `main` = `b3ed07e` (06/10/2026). Cột "Nguồn" là mục trong báo cáo. Dùng khi viết các bước của luồng (đặc tả không ghi mã QT). Báo cáo đổi thì sửa bảng này trước, rồi mới sửa đặc tả.

### 5.1. Mục tiêu (mục 1.2)

| Mã | Mục tiêu |
|---|---|
| MT-1 | Nhiều công ty dùng chung một hệ thống web, dữ liệu mỗi công ty tách riêng |
| MT-2 | Đáp ứng chuỗi nghiệp vụ: mua hàng, nhận hàng vào kho, bán trên các kênh, duyệt đơn và giao, xuất hoá đơn và thu tiền, trả nhà cung cấp, đối soát và tính lãi thực theo kênh |
| MT-3 | Phân tích và đặc tả yêu cầu (SRS, Use Case, DFD, ERD, OpenAPI, UI Design System) |
| MT-4 | Nền tảng kỹ thuật: backend bốn lớp, xử lý lỗi tập trung, kiểm chứng dữ liệu đầu vào |
| MT-5 | Các phân hệ nghiệp vụ: xác thực và phân quyền theo vai trò; danh mục, biến thể; phiếu nhập, phiếu xuất, cảnh báo tồn; duyệt đơn theo State Machine; hoá đơn, chứng từ thu chi, thanh toán trực tuyến |
| MT-6 | Thông báo thời gian thực và trợ lý AI cho nhân viên |
| MT-7 | Chất lượng và vận hành: test tự động, bộ đệm, Docker, Kubernetes, giám sát |

### 5.2. Quy tắc nghiệp vụ

**Công ty, tài khoản, phân quyền**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-01 | Công ty tự đăng ký trên hệ thống; người đăng ký là CEO của công ty đó | 1.3, 2.1 |
| QT-02 | Mọi dữ liệu nghiệp vụ gắn mã công ty. Một người có thể làm việc cho nhiều công ty; mỗi lần đăng nhập chọn một công ty và chỉ xem, thao tác được dữ liệu của công ty đó | 1.2, 1.3, 2.4 Platform |
| QT-03 | Quản trị nền tảng chỉ theo dõi, khoá công ty và xem nhật ký cấp nền tảng; không xem được dữ liệu kinh doanh hay nhật ký thao tác bên trong công ty | 1.3, 2.1 |
| QT-04 | Năm phân hệ tuỳ chọn (Purchasing, Channel, Inbox, Assistant, Report) do CEO chọn khi đăng ký và bật thêm được khi đang dùng; phân hệ đã có dữ liệu thì không tắt được; mười phân hệ còn lại luôn bật | 1.3, 2.4 |
| QT-05 | Vai trò có sẵn: CEO, Admin, Sale; quyền của vai trò có sẵn không sửa được | 1.3, 2.4 Identity |
| QT-06 | Vai trò tuỳ biến tạo bằng cách chọn quyền; người tạo chỉ chọn được quyền mình đang có | 1.3, 2.4 Identity, 2.5 |
| QT-07 | Quyền xem doanh thu, dòng tiền, giá vốn, lãi và làm các việc liên quan tới tiền mặc định chỉ CEO có; CEO gán được các quyền này cho vai trò khác | 1.3, 2.1, 2.3 KK-02 |
| QT-08 | Admin chỉ vận hành hệ thống: không có quyền kho, mua hàng, tài chính, không duyệt đơn mua; vì vậy nhân viên kho, kế toán do CEO tạo | 1.3, 2.1, 2.4 Identity |
| QT-09 | Mọi thao tác thêm, sửa, xoá được ghi nhật ký: ai, lúc nào, sửa gì, giá trị trước và sau | 1.3, 2.4 Platform |
| QT-10 | Đăng nhập bằng mật khẩu hoặc tài khoản Google, kèm mã xác thực hai lớp từ app Authenticator (thêm 21/10/2026, #7). Tài khoản, công ty bị khoá hay phân hệ bị tắt thì bị chặn ngay, không chờ token hết hạn | 1.3, 2.4 Identity, Phần 3 module `identity` |

**Sản phẩm, giá**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-11 | Mỗi biến thể có một SKU, sinh tự động theo quy tắc của từng loại sản phẩm; mỗi công ty cấu hình được quy tắc | 1.3, 2.4 Catalog |
| QT-12 | Có bảng giá chuẩn và giá riêng theo từng kênh | 1.3, 2.4 Pricing |

**Kho**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-13 | Mỗi công ty một kho | 1.3 |
| QT-14 | Giữ hàng khi đơn được xác nhận; tồn khả dụng là tồn trừ số đang giữ; tồn không được âm | 1.3, 2.4 Inventory, 3.2.3 |
| QT-15 | Giá vốn tính theo bình quân gia quyền, cập nhật mỗi lần nhập hàng | 1.3, 2.4 Inventory |
| QT-16 | Tồn khả dụng xuống dưới ngưỡng thì Nhân viên kho và Admin nhận thông báo; nếu bật Purchasing thì hệ thống sinh sẵn đơn mua nháp | 1.3, 2.5 |

**Mua hàng**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-17 | Đơn mua đi qua Nháp → Chờ duyệt → Đã duyệt → Đang nhận hàng → Đã nhận đủ; bị từ chối thì về Nháp | 2.4 Purchasing |
| QT-18 | Mọi đơn mua đều phải duyệt, không có ngưỡng tiền; CEO duyệt và gán được quyền duyệt cho vai trò tuỳ biến | 1.3, 2.4 Purchasing |
| QT-19 | Nhân viên kho lập đơn mua; huỷ được đơn còn Nháp hoặc Chờ duyệt. CEO huỷ được đơn đã duyệt mà chưa nhận hàng | 2.4 Purchasing |
| QT-20 | Đơn mua nháp do hệ thống sinh lấy nhà cung cấp của lần nhập gần nhất, để trống số lượng | 2.4 Purchasing |
| QT-21 | Chỉ đơn đã duyệt mới nhận hàng được; nhận hàng sinh phiếu nhập theo số thực nhận, tồn tăng đúng số đó; nhận thiếu thì phần còn lại chờ đợt sau | 1.3, 2.4 Purchasing, 2.5 |

**Đơn hàng, duyệt đơn**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-22 | Đơn đến từ các sàn, từ hộp thư, hoặc do Sale tạo tay; mỗi đơn mang kênh nguồn | 1.3, 2.4 Sales |
| QT-23 | Đơn sàn tự sang Đã xác nhận khi giữ được hàng; đơn hộp thư và đơn tạo tay do Sale xác nhận | 1.3, 2.4 Fulfillment |
| QT-24 | Không đủ hàng thì đơn ở lại Chờ xác nhận, được đánh dấu thiếu hàng, Sale nhận thông báo và xử lý | 2.1, 3.2.5 |
| QT-25 | Vòng đời đơn: Chờ xác nhận → Đã xác nhận → Nhặt hàng → Đóng gói → Đã xuất kho → Đang giao → Đã giao, hoặc Giao không thành công (trạng thái cuối). Chuyển sai bị từ chối, đơn giữ nguyên trạng thái; mọi lần chuyển đúng ghi lịch sử | 1.3, 2.4 Fulfillment, 2.5 |
| QT-26 | Hai người cùng chuyển một đơn hay một chứng từ thì chỉ một người thành công | 3.2.2 |
| QT-27 | Đơn hộp thư, đơn tạo tay huỷ được trước khi xuất kho (Sale, Admin); đơn sàn không huỷ trong hệ thống mà theo trạng thái kéo từ sàn về. Huỷ sau khi đã giữ hàng thì trả lại số đang giữ | 1.3, 2.4 Fulfillment, 3.2.5 |
| QT-28 | Mỗi đơn chỉ xuất kho một lần, không tách giao nhiều lần | 1.3, 2.4 Fulfillment |
| QT-29 | Nhặt hàng và đóng gói xử lý được theo lô | 1.3, 2.4 Fulfillment |
| QT-30 | Đơn sàn lấy trạng thái giao từ sàn; đơn hộp thư, đơn tạo tay do Sale cập nhật trạng thái giao | 1.3, 2.4 Fulfillment |
| QT-31 | Hàng của đơn giao không thành công quay về thì Nhân viên kho lập phiếu nhập hoàn | 1.3, 2.4 Fulfillment |

**Thanh toán**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-32 | Mỗi đơn thanh toán một lần; không trả góp, không đặt cọc | 1.3 |
| QT-33 | Đơn hộp thư, đơn tạo tay chọn trả trước hoặc COD khi tạo; đơn trả trước chỉ xuất kho khi đã thu đủ; đơn sàn không áp điều kiện này | 1.3, 2.4 Sales, Fulfillment |
| QT-34 | Trạng thái thanh toán tách khỏi trạng thái giao: Chưa thanh toán → Đã thanh toán; hoặc Chờ thu COD → Đã thu COD, và sang Không thu nếu đơn COD giao không thành công | 2.4 Payment |
| QT-35 | Kết quả từ cổng thanh toán được kiểm chữ ký; cổng gửi lặp thì mỗi giao dịch chỉ sinh một phiếu thu | 2.4 Payment, 2.5 |
| QT-36 | Huỷ đơn thì mã QR, link chưa trả bị huỷ qua API của cổng, cổng không có API thì để hết hạn; tiền về cho đơn đã huỷ vào danh sách khoản thu chưa khớp, không gắn vào đơn | 1.3, 2.4 Payment, 2.5 |
| QT-37 | Mỗi mã VietQR mang mã thanh toán riêng trong nội dung chuyển khoản; khoản tiền không có mã hoặc lệch số tiền vào danh sách khoản thu chưa khớp | 3.2.8 |
| QT-38 | Tiền COD do người có quyền tài chính xác nhận khi đơn vị vận chuyển chuyển về; hệ thống không đối soát với đơn vị vận chuyển | 1.3 |

**Tài chính**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-39 | Hệ thống tự lập hoá đơn bán khi đơn xuất kho | 1.3, 2.4 Finance |
| QT-40 | Phiếu thu sinh từ kết quả thanh toán của cổng, từ đối soát tiền sàn, hoặc khi xác nhận đã nhận tiền COD | 2.4 Finance |
| QT-41 | Hoàn tiền: công ty chuyển khoản trả khách rồi ghi phiếu chi trỏ về đơn; không hoàn qua API của cổng | 1.3, 2.4 Finance |
| QT-42 | Hoá đơn nhà cung cấp trỏ về đơn mua, trả bằng phiếu chi | 1.3, 2.4 Finance |
| QT-43 | Chứng từ đã ghi sổ thì không sửa; muốn sửa thì lập chứng từ đảo | 2.4 Finance, 3.1 KT-05 |
| QT-44 | Đối soát tiền sàn: khớp từng đơn đến đồng, tách từng loại phí, đơn lệch bị đánh dấu chênh lệch, khoản sàn đã hoàn cho khách được gắn nhãn hoàn tiền | 1.3, 2.4 Finance, 2.5 |
| QT-45 | Lãi thực theo kênh = doanh thu − giá vốn − phí sàn − phí cổng thanh toán − phí vận chuyển | 1.3, 2.4 Finance |

**Kết nối sàn, hộp thư, trợ lý AI, thông báo, khách hàng**

| Mã | Quy tắc | Nguồn |
|---|---|---|
| QT-46 | Mỗi khi tồn khả dụng đổi, hệ thống đẩy số mới nhất lên mọi sàn đã ghép SKU, trong vòng 1 phút | 1.3, 2.5, 3.2.9 |
| QT-47 | Sàn chưa cấp quyền thử nghiệm thì dùng sàn giả lập theo đúng định dạng API công khai của sàn | 1.3 |
| QT-48 | Trợ lý AI chỉ đọc, chỉ trong công ty và trong quyền của người hỏi; câu hỏi vượt quyền bị từ chối; tài liệu nội bộ chỉ vai trò được chọn mới hỏi ra; câu trả lời về tài liệu ghi nguồn | 1.3, 2.4 Assistant, 2.5 |
| QT-49 | Câu trả lời gợi ý của trợ lý AI trong hộp thư phải được Sale sửa hoặc duyệt rồi mới gửi khách | 1.3, 2.4 Inbox |
| QT-50 | Thông báo chỉ tới người dùng đúng công ty và có quyền xem loại thông báo đó | 2.4 Notification |
| QT-51 | Khách hàng không đăng nhập; trong hệ thống, khách là một hồ sơ thuộc Sales và là người nhận mã QR hoặc link thanh toán | 1.3, 2.1 |

## 6. Mẫu đặc tả use case

Theo mẫu bảng nhóm đã chọn (dòng: mã và tên, Dependencies, Description, Precondition, Ordinary Sequence, Postcondition, Exceptions). Tên dòng và tiêu đề cột Step / Action viết tiếng Anh, nội dung viết tiếng Việt. Mỗi use case một bảng ba cột; dòng không chia bước thì để trống cột Step.

| **UC-XX-nn** | | **Tên use case** (động từ + đối tượng) |
|---|---|---|
| **Dependencies** | | Chỉ ghi use case liên quan, mỗi dòng một use case: mã, tên, quan hệ trong ngoặc (include, extend, xảy ra trước, xảy ra sau) |
| **Description** | | "Hệ thống phải xử lý như use case dưới đây khi *<ai làm gì>*." |
| **Precondition** | | Điều phải đúng trước khi bắt đầu: đã đăng nhập, có quyền gì, đối tượng ở trạng thái nào, phân hệ đã bật |
| **Ordinary Sequence** | **Step** | **Action** |
| | 1 | *<tên tác nhân>* … |
| | 2 | Hệ thống … |
| | … | Mỗi bước một câu, bắt đầu bằng tên tác nhân (vd "CEO") hoặc "Hệ thống" |
| **Postcondition** | | Trạng thái, dữ liệu, chứng từ sau khi luồng chính kết thúc |
| **Exceptions** | **Step** | **Action** |
| | n | Nếu *<điều kiện>*, hệ thống *<xử lý>*, sau đó use case này *kết thúc* / *tiếp tục ở bước m* |

Quy ước viết:
- Viết thao tác cụ thể ("CEO bấm Duyệt"), không viết chung chung ("người dùng xử lý").
- Trạng thái ghi đúng tên trong báo cáo (Nháp, Chờ duyệt, Đã duyệt…).
- Nhánh rẽ (ví dụ từ chối thay vì duyệt) và lỗi đều ghi ở dòng Exceptions, đánh số theo bước nơi rẽ ra.
- Use case nào đọc hoặc ghi dữ liệu thì Precondition nói quyền cần có, Exceptions có trường hợp thiếu quyền và dữ liệu của công ty khác.
- Bước nào sinh chứng từ, đổi tồn, phát thông báo thì ghi ra, vì đó là chỗ nối sang DFD và ERD sau này.

## 7. Ví dụ đặc tả: UC-PU-03

| **UC-PU-03** | | **Duyệt, từ chối đơn mua** |
|---|---|---|
| **Dependencies** | | UC-PU-02 Lập đơn mua, gửi duyệt (xảy ra trước)<br>UC-PU-05 Nhận hàng theo đơn mua (xảy ra sau) |
| **Description** | | Hệ thống phải xử lý như use case dưới đây khi *CEO duyệt hoặc từ chối một đơn mua do nhân viên kho gửi lên*. |
| **Precondition** | | CEO (hoặc người có vai trò được CEO gán quyền duyệt đơn mua) đã đăng nhập. Công ty đã bật phân hệ Purchasing. Có ít nhất một đơn mua ở trạng thái Chờ duyệt |
| **Ordinary Sequence** | **Step** | **Action** |
| | 1 | *CEO* mở danh sách đơn mua Chờ duyệt, từ thông báo "đơn mua chờ duyệt" hoặc từ màn hình đơn mua. |
| | 2 | Hệ thống *hiện các đơn mua Chờ duyệt của công ty: nhà cung cấp, người lập, ngày gửi, tổng tiền*. |
| | 3 | *CEO* chọn một đơn. |
| | 4 | Hệ thống *hiện chi tiết đơn: từng dòng biến thể, số lượng, đơn giá, thành tiền*. |
| | 5 | *CEO* bấm Duyệt. |
| | 6 | Hệ thống *kiểm người dùng có quyền duyệt và đơn vẫn đang Chờ duyệt*. |
| | 7 | Hệ thống *chuyển đơn sang Đã duyệt, ghi lịch sử trạng thái (người duyệt, thời điểm) và nhật ký thao tác*. |
| | 8 | Hệ thống *báo đơn đã được duyệt*. |
| **Postcondition** | | Đơn mua ở trạng thái Đã duyệt; nhân viên kho nhận hàng được theo đơn này (UC-PU-05). |
| **Exceptions** | **Step** | **Action** |
| | 5 | Nếu *CEO bấm Từ chối*, hệ thống *yêu cầu nhập lý do, kiểm như bước 6, chuyển đơn về Nháp và ghi lịch sử kèm lý do*, sau đó use case này *kết thúc*. |
| | 6 | Nếu *người dùng không có quyền duyệt đơn mua*, hệ thống *từ chối yêu cầu (lỗi 403)*, sau đó use case này *kết thúc*; đơn giữ nguyên trạng thái. |
| | 6 | Nếu *đơn vừa bị người khác duyệt, từ chối hoặc huỷ*, hệ thống *báo trạng thái hiện tại của đơn và không đổi gì*, sau đó use case này *tiếp tục ở bước 2*. |
