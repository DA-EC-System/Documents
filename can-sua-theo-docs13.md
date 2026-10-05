# Cần sửa — báo cáo theo quyết định ở docs/13

> Mốc: `main` = `0c6defc` (29/09/2026), khớp `origin/main` lúc rà. Đọc lại `sections/gioi-thieu.tex`, `sections/giai-phap.tex`, `sections/cong-nghe.tex` ngày 05/10/2026, đối chiếu với `docs/13-cho-ho-truoc-use-case.md` (phần Quyết định).
> Số dòng là số dòng trong file `.tex` ở mốc trên. Ai sửa một chỗ thì số dòng phía sau lệch đi, nên tìm theo câu trích ở cột "Hiện tại".
> Cột "Theo" là số mục trong docs/13. Người sửa theo cách chia ở `can-sua-gd1.md`: Thành Phần 1 và 2.5, Khoa 2.1–2.4, Khang Phần 3.

## Cần quyết trước khi sửa

Hai chỗ sinh ra khi đọc lại báo cáo, docs/13 chưa nói tới.

| # | Chỗ hở | Đề xuất |
|---|---|---|
| G1 | Tồn dưới ngưỡng thì **ai nhận thông báo**? Tiêu chí 2.5 (`giai-phap.tex:247`) ghi "Admin nhận thông báo". Nhưng theo Q13, người xử lý đơn mua nháp sinh ra lúc đó là Nhân viên kho | Nhân viên kho và Admin cùng nhận. Nhân viên kho hoàn thiện đơn mua nháp; Admin là người đặt ngưỡng |
| G2 | "Chờ thu COD" (Q17) là **trạng thái đơn** hay **trạng thái thanh toán**? Nếu là trạng thái đơn thì phải chen vào State Machine sau "Đã giao" | Trạng thái thanh toán, tách khỏi trạng thái giao: Chưa thanh toán → Đã thanh toán (trả trước), hoặc Chờ thu COD → Đã thu COD. State Machine giao hàng giữ nguyên |

Các đoạn sửa bên dưới viết theo hai đề xuất này. Chọn khác thì sửa lại hai dòng 2.5 và 2.4 Payment.

## Phần 1 — `gioi-thieu.tex` (Thành)

| # | Dòng | Hiện tại | Sửa thành | Theo |
|---|---|---|---|---|
| 1.1 | 56 | "…Người dùng là nhân viên của doanh nghiệp. Người mua không đăng nhập. Phạm vi bám theo chuỗi nghiệp vụ…" | Giữ câu cũ, chèn sau "Người mua không đăng nhập.": "Đề bài có vai trò Khách hàng và giỏ hàng. Hệ thống là công cụ cho người bán, không phải nơi người mua đặt hàng: người mua đặt trên sàn hoặc chốt đơn qua tin nhắn, nên hệ thống không có giỏ hàng và tài khoản người mua. Phân quyền theo vai trò áp cho nhân viên của doanh nghiệp. Khách hàng có mặt trong hệ thống dưới dạng hồ sơ khách và là người nhận mã QR hoặc link thanh toán. Phần tư vấn khách hàng làm qua hộp thư chung: trợ lý AI gợi ý câu trả lời, Sale duyệt rồi gửi." | 1 |
| 1.2 | 61 | Gạch "Nhiều công ty: …khoá công ty khi cần, nhưng không xem được dữ liệu kinh doanh của công ty nào." | Thêm cuối gạch: "Khi đăng ký, CEO chọn các phân hệ tuỳ chọn công ty dùng; các phân hệ lõi luôn bật. Trong quá trình dùng, CEO bật thêm được; phân hệ đã có dữ liệu thì không tắt được." | 4 |
| 1.3 | 62 | "…các vai trò tuỳ biến do CEO hoặc Admin tạo, ví dụ nhân viên kho, kế toán. Mặc định chỉ CEO xem được doanh thu, dòng tiền, giá vốn và lãi." | "…các vai trò tuỳ biến do CEO hoặc Admin tạo bằng cách chọn quyền; người tạo chỉ chọn được quyền mình đang có. Quyền của vai trò có sẵn không sửa được. Admin chỉ vận hành hệ thống, không có quyền nghiệp vụ kho, mua hàng hay tài chính, nên vai trò như nhân viên kho, kế toán do CEO tạo. Việc tài chính mặc định chỉ CEO làm; CEO gán được cho vai trò khác." | 6 |
| 1.4 | 64 | "…Tự động cảnh báo khi tồn xuống dưới ngưỡng và sinh yêu cầu mua hàng." | "…Tự động cảnh báo khi tồn xuống dưới ngưỡng và sinh sẵn đơn mua nháp." | 13 |
| 1.5 | 65 | "Mua hàng: nhà cung cấp, yêu cầu mua hàng, đơn mua hàng. Nhận hàng sinh phiếu nhập kho…" | "Mua hàng: nhà cung cấp, đơn mua hàng. Nhân viên kho lập đơn mua, CEO duyệt; chỉ đơn đã duyệt mới nhận hàng được. Nhận hàng sinh phiếu nhập kho…" | 13 |
| 1.6 | 68 | "…Có xử lý giao thiếu và huỷ đơn." | "…Kho thiếu hàng lúc nhặt thì đơn quay về để Sale chọn chờ hàng, bớt dòng hoặc huỷ; mỗi đơn chỉ xuất kho một lần. Đơn không giao được kết thúc ở trạng thái giao không thành công; hàng về kho thì lập phiếu nhập hoàn. Đơn từ hộp thư và đơn tạo tay huỷ được trước khi xuất kho; đơn sàn huỷ theo sàn." | 2, 9, 10 |
| 1.7 | 69 | "Tài chính: hoá đơn bán, chứng từ thu chi, hoàn tiền. Tra cứu và đối soát giao dịch theo từng cổng thanh toán." | "Tài chính: hoá đơn bán sinh tự động khi đơn xuất kho, chứng từ thu chi, hoàn tiền bằng chuyển khoản tay rồi ghi phiếu chi. Tra cứu và đối soát giao dịch theo từng cổng thanh toán." | 12, 18 |
| 1.8 | 70 | "…khớp tiền sàn trả về với từng đơn, đánh dấu chênh lệch và sinh phiếu thu…" | "…khớp tiền sàn trả về với từng đơn, đánh dấu chênh lệch, gắn nhãn hoàn tiền cho các khoản sàn đã hoàn cho khách, và sinh phiếu thu…" | 2 |
| 1.9 | 71 | Gạch "Thanh toán qua mã QR hoặc link: …và đơn tự chuyển sang đã thanh toán. Hỗ trợ trả làm nhiều đợt. Mọi cổng chạy trên môi trường sandbox." | Bỏ "Hỗ trợ trả làm nhiều đợt." Thêm: "Mỗi đơn thanh toán một lần. Sale chọn trả trước hoặc thu tiền khi giao (COD) lúc tạo đơn; đơn trả trước chỉ xuất kho khi đã thu đủ. Đơn bị huỷ thì mã QR, link chưa trả bị vô hiệu." | 9, 16, 17 |
| 1.10 | 81–90 | Danh sách "Ngoài phạm vi đồ án" | Thêm hai gạch: "Trả hàng, đổi hàng sau khi khách đã nhận hàng." và "Trả góp, đặt cọc; hoàn tiền qua API của cổng thanh toán." | 2, 16, 18 |
| 1.11 | 89 | "Dịch vụ vận chuyển bên thứ ba (GHN, GHTK\ldots). Đơn từ sàn giao theo vận chuyển của chính sàn; đơn từ hộp thư do Sale cập nhật trạng thái giao." | Thêm: "Tiền COD do người có quyền tài chính xác nhận khi đơn vị vận chuyển chuyển về; hệ thống không đối soát với đơn vị vận chuyển." | 17 |

## Phần 2.1 — Nhóm người dùng, `giai-phap.tex` (Khoa)

| # | Dòng | Hiện tại | Sửa thành | Theo |
|---|---|---|---|---|
| 2.1 | 32 | Bảng, dòng CEO, cột Việc chính: "Xem bảng tổng quan…; tạo tài khoản và cấp vai trò cho nhân viên; hỏi trợ lý AI về số liệu tài chính." | "Chọn phân hệ công ty dùng; xem bảng tổng quan doanh thu, dòng tiền, lãi thực theo kênh; duyệt đơn mua; lập phiếu chi, hoàn tiền, xác nhận tiền COD; tạo tài khoản và vai trò cho nhân viên; hỏi trợ lý AI về số liệu tài chính." | 4, 6, 13, 17 |
| 2.2 | 33 | Dòng Admin: "…kết nối gian hàng sàn; quản lý nhà cung cấp và đơn mua; theo dõi đơn, tồn và kết nối sàn." | "…kết nối gian hàng sàn; quản lý nhà cung cấp; theo dõi đơn, tồn và kết nối sàn." | 13 |
| 2.3 | 34 | Dòng Sale: "…tạo đơn và gửi link thanh toán; xác nhận đơn từ hộp thư và đơn tạo tay." | "…tạo đơn, chọn trả trước hoặc COD, gửi mã QR hoặc link thanh toán; xác nhận, huỷ và cập nhật giao cho đơn từ hộp thư và đơn tạo tay." | 9, 17 |
| 2.4 | 35 | Dòng Nhân viên kho: "Nhận hàng theo đơn mua, lập phiếu nhập; nhặt hàng và đóng gói theo lô; lập phiếu xuất." | "Lập đơn mua; nhận hàng theo đơn mua, lập phiếu nhập; nhặt hàng và đóng gói theo lô; lập phiếu xuất; lập phiếu nhập hoàn khi hàng giao không thành công quay về." | 2, 13 |
| 2.5 | sau 35 | (chưa có) | Thêm dòng: "Kế toán \| Ghi sổ thu chi thay CEO \| Hằng ngày \| Theo quyền CEO gán: lập phiếu chi, hoàn tiền, xác nhận tiền COD, xử lý khoản thu chưa khớp, ghi nhận hoá đơn nhà cung cấp, duyệt đơn mua." | 6 |
| 2.6 | 46 | Mô tả CEO: "…CEO tạo tài khoản nhân viên và cấp vai trò, kể cả vai trò có quyền xem số liệu tài chính như kế toán…" | Giữ câu này. Thêm: "Khi đăng ký, CEO chọn các phân hệ tuỳ chọn công ty dùng. Việc liên quan tới tiền mặc định do CEO làm: duyệt đơn mua, lập phiếu chi, hoàn tiền, xác nhận tiền COD; CEO gán được các quyền này cho vai trò khác." | 4, 6, 13 |
| 2.7 | 48 | Mô tả Admin: "…bảng giá, ngưỡng tồn an toàn, nhà cung cấp, đơn mua, và kết nối gian hàng… Admin vẫn thấy giá trên từng chứng từ mình xử lý, như đơn giá trên đơn mua hay bảng giá bán…" | Bỏ "đơn mua" khỏi danh sách cấu hình. Đổi ví dụ thành "như bảng giá bán". Thêm: "Admin chỉ vận hành hệ thống cho trơn tru: không có quyền nghiệp vụ kho, mua hàng hay tài chính, không duyệt đơn mua." | 6, 13 |
| 2.8 | 50 | Mô tả Sale: "Sale tạo đơn ngay trong hội thoại và gửi link thanh toán VNPay, MoMo, ZaloPay hoặc VietQR cho khách." | "Sale tạo đơn ngay trong hội thoại, chọn trả trước hoặc COD. Với đơn trả trước, Sale gửi mã QR hoặc link thanh toán VNPay, MoMo, ZaloPay hoặc VietQR cho khách. Với đơn COD, Sale bấm Đã giao khi giao xong; tiền do người có quyền tài chính xác nhận." | 17 |
| 2.9 | 52 | Mô tả Nhân viên kho: "…là một vai trò tuỳ biến do CEO hoặc Admin tạo. Chiều nhập: nhận hàng của nhà cung cấp theo đơn mua…" | "…là một vai trò tuỳ biến do CEO tạo. Chiều nhập: lập đơn mua và gửi CEO duyệt, kể cả hoàn thiện đơn mua nháp hệ thống sinh khi tồn dưới ngưỡng; nhận hàng theo đơn mua đã duyệt…" Cuối đoạn thêm: "Lúc nhặt hàng thấy thiếu thì báo thiếu. Hàng của đơn giao không thành công quay về thì lập phiếu nhập hoàn." | 2, 10, 13 |
| 2.10 | sau 52 | (chưa có) | Thêm gạch: "Kế toán là một vai trò tuỳ biến do CEO tạo để làm bớt việc tài chính. Kế toán làm được việc nào là tuỳ CEO gán quyền: lập phiếu chi, hoàn tiền, xác nhận tiền COD, xử lý khoản thu chưa khớp, ghi nhận hoá đơn nhà cung cấp, duyệt đơn mua." | 6 |
| 2.11 | 55 | "…và là người nhận link thanh toán do Sale gửi." | "…và là người nhận mã QR hoặc link thanh toán do Sale gửi." | 1 |

## Phần 2.3 — Hướng giải pháp, `giai-phap.tex` (Khoa)

| # | Dòng | Hiện tại | Sửa thành | Theo |
|---|---|---|---|---|
| 2.12 | 106 | KK-06: "Cảnh báo khi tồn dưới ngưỡng và sinh sẵn yêu cầu mua hàng. Nhận hàng theo đơn mua…" | "Cảnh báo khi tồn dưới ngưỡng và sinh sẵn đơn mua nháp; nhân viên kho hoàn thiện, CEO duyệt. Nhận hàng theo đơn mua…" | 13 |

KK-02 (dòng 102) giữ nguyên: câu "CEO cấp được cho vai trò khác, ví dụ kế toán" vẫn đúng theo Q6.

## Phần 2.4 — Các phân hệ, `giai-phap.tex` (Khoa)

| # | Dòng | Phân hệ | Sửa gì | Theo |
|---|---|---|---|---|
| 2.13 | 121 | Mở đầu | Sau "Hệ thống gồm 15 phân hệ." thêm: "Mười phân hệ lõi luôn bật. Năm phân hệ Purchasing, Channel, Inbox, Assistant, Report là tuỳ chọn; mỗi công ty bật theo nhu cầu (xem Platform)." | 4 |
| 2.14 | 125–126 | Platform | Chức năng thêm: "Khi đăng ký, CEO chọn các phân hệ tuỳ chọn công ty dùng. Trong quá trình dùng, CEO bật thêm được; phân hệ đã có dữ liệu thì không tắt được. Tắt Purchasing thì vẫn cảnh báo tồn dưới ngưỡng nhưng không sinh đơn mua; tắt Channel hoặc Inbox thì đơn chỉ đến từ các nguồn còn lại." Vai trò thêm: "CEO chọn và bật thêm phân hệ." | 4 |
| 2.15 | 132–133 | Identity | Chức năng: "Vai trò có sẵn: CEO, Admin, Sale; quyền của vai trò có sẵn không sửa được. CEO hoặc Admin tạo thêm vai trò tuỳ biến bằng cách chọn quyền trong danh sách; người tạo chỉ chọn được quyền mình đang có. Admin không có quyền nghiệp vụ kho, mua hàng, tài chính, nên vai trò như nhân viên kho, kế toán do CEO tạo." Vai trò: "CEO tạo mọi vai trò, kể cả vai trò có quyền tài chính. Admin tạo tài khoản và vai trò trong phạm vi quyền vận hành của mình." | 6 |
| 2.16 | 154–155 | Inventory | Vai trò: "Nhân viên kho lập phiếu nhập, phiếu xuất, phiếu nhập hoàn." Liên kết: "…sinh yêu cầu mua hàng sang Purchasing" đổi thành "…báo tồn dưới ngưỡng cho Purchasing để sinh đơn mua nháp". | 2, 13 |
| 2.17 | 160–162 | Purchasing | Viết lại cả mục. Chức năng: "Mua hàng. Nhà cung cấp và đơn mua hàng (PO). Đơn mua đi qua Nháp → Chờ duyệt → Đã duyệt → Đang nhận hàng → Đã nhận đủ; bị từ chối thì quay về Nháp để sửa; có thể huỷ. Mọi đơn mua đều phải duyệt, không có ngưỡng tiền. Tồn dưới ngưỡng thì hệ thống sinh sẵn đơn mua nháp, lấy nhà cung cấp của lần nhập gần nhất, để trống số lượng. Chỉ đơn đã duyệt mới nhận hàng được: kiểm đếm số thực nhận, sinh phiếu nhập; nhận thiếu thì phần còn lại chờ đợt sau." Vai trò: "Nhân viên kho lập đơn mua, điền số lượng cho đơn nháp rồi gửi duyệt, kiểm đếm hàng nhận. CEO duyệt; CEO gán được quyền duyệt cho vai trò tuỳ biến. Admin quản lý danh sách nhà cung cấp." Liên kết: "Nhận cảnh báo tồn dưới ngưỡng từ Inventory; phiếu nhập cập nhật tồn ở Inventory; báo Notification khi có đơn chờ duyệt; đơn mua và số thực nhận chuyển sang Finance để đối chiếu hoá đơn nhà cung cấp." | 13 |
| 2.18 | 167–169 | Sales | Chức năng thêm: "Đơn từ hộp thư và đơn tạo tay chọn trả trước hoặc COD lúc tạo." Liên kết: bỏ "gửi đơn sang Finance để lập hoá đơn" (hoá đơn giờ sinh lúc xuất kho, xem Fulfillment). | 12, 17 |
| 2.19 | 174 | Fulfillment, chức năng | Sau "…chuyển sang Giao không thành công" thêm: ", là trạng thái cuối; hàng quay về kho thì nhân viên kho lập phiếu nhập hoàn." Câu "Đơn huỷ được trước khi xuất kho." đổi thành: "Đơn từ hộp thư và đơn tạo tay huỷ được trước khi xuất kho; đơn sàn không huỷ trong hệ thống mà theo trạng thái kéo từ sàn về." Câu "Có xử lý giao thiếu." đổi thành: "Kho thiếu hàng lúc nhặt thì báo thiếu; đơn quay về nhánh không đủ hàng để Sale chọn chờ hàng, bớt dòng thiếu hoặc huỷ. Mỗi đơn chỉ xuất kho một lần." Thêm: "Đơn trả trước chỉ xuất kho khi đã thu đủ tiền; đơn COD xuất kho ngay." | 2, 9, 10, 17 |
| 2.20 | 175 | Fulfillment, vai trò | "Sale xác nhận, huỷ và cập nhật trạng thái giao của đơn từ hộp thư và đơn tạo tay. Admin theo dõi tiến độ và huỷ được các đơn này. Nhân viên kho nhặt hàng, đóng gói, báo thiếu, xuất kho, lập phiếu nhập hoàn." | 2, 9, 10 |
| 2.21 | 176 | Fulfillment, liên kết | Thêm: "báo \texttt{Finance} sinh hoá đơn khi đơn xuất kho". | 12 |
| 2.22 | 181 | Finance, chức năng | Viết lại: "Hoá đơn bán sinh tự động khi đơn xuất kho. Phiếu thu sinh từ webhook thanh toán, từ đối soát tiền sàn, hoặc khi người có quyền tài chính xác nhận đã nhận tiền COD. Phiếu chi, hoàn tiền cho khách: hoàn tiền bằng chuyển khoản tay rồi ghi phiếu chi trỏ về đơn. Chứng từ đã ghi sổ thì không sửa; muốn sửa thì lập chứng từ đảo. Hoá đơn nhà cung cấp trỏ về đơn mua và được trả bằng phiếu chi. Khoản thu chưa khớp (VietQR sai mã, tiền về cho đơn đã huỷ) chờ người có quyền tài chính gán tay hoặc hoàn lại." Câu đối soát giữ, thêm sau "đánh dấu chênh lệch": "; khoản sàn đã hoàn tiền cho khách được gắn nhãn hoàn tiền". | 2, 9, 12, 14, 17, 18 |
| 2.23 | 182 | Finance, vai trò | "CEO và các vai trò được cấp quyền tài chính xem đối soát, dòng tiền, lãi và lập phiếu chi. Admin ghi nhận hoá đơn nhà cung cấp theo đơn mua." đổi thành: "Việc tài chính mặc định của CEO: xem đối soát, dòng tiền, lãi; lập phiếu chi, hoàn tiền; xác nhận tiền COD; xử lý khoản thu chưa khớp; ghi nhận hoá đơn nhà cung cấp. CEO gán được các quyền này cho vai trò tuỳ biến như kế toán. Admin không có quyền tài chính." | 6, 11 |
| 2.24 | 183 | Finance, liên kết | "Nhận đơn từ \texttt{Sales}" đổi thành "Nhận sự kiện xuất kho từ \texttt{Fulfillment}". | 12 |
| 2.25 | 188 | Payment, chức năng | Bỏ "Thanh toán một lần hoặc nhiều đợt." Thêm: "Mỗi đơn thanh toán một lần. Đơn có trạng thái thanh toán riêng, tách khỏi trạng thái giao: đơn trả trước đi từ Chưa thanh toán sang Đã thanh toán; đơn COD đi từ Chờ thu COD sang Đã thu COD khi người có quyền tài chính xác nhận. Đơn bị huỷ thì mã QR, link VNPay, MoMo, ZaloPay chưa trả bị vô hiệu ngay; VietQR không vô hiệu được, nên tiền về sau khi huỷ vào danh sách khoản thu chưa khớp." | 9, 16, 17, G2 |
| 2.26 | 211 | Notification, liên kết | Thêm sự kiện "đơn mua chờ duyệt" từ \texttt{Purchasing}. Chức năng (dòng 209) thêm "đơn mua chờ duyệt" vào danh sách loại thông báo. | 13 |

## Phần 2.5 — Tiêu chí thành công, `giai-phap.tex` (Thành)

| # | Dòng | Hiện tại | Sửa thành | Theo |
|---|---|---|---|---|
| 2.27 | 247 | "Tồn xuống dưới ngưỡng thì Admin nhận thông báo ngay trên màn hình đang mở, và hệ thống sinh sẵn một yêu cầu mua hàng." | "Tồn xuống dưới ngưỡng thì Nhân viên kho và Admin nhận thông báo ngay trên màn hình đang mở, và hệ thống sinh sẵn một đơn mua nháp." | 13, G1 |
| 2.28 | 252 | Tiêu chí State Machine của đơn | Thêm gạch: "Đơn đã huỷ thì mã QR, link thanh toán của đơn không dùng được nữa. Tiền về cho đơn đã huỷ vào danh sách khoản thu chưa khớp, không gắn vào đơn." | 9 |
| 2.29 | 260 | "…Admin không tạo được vai trò có quyền mà chính mình không có." | Thêm: "Admin gọi API duyệt đơn mua, lập phiếu chi hay xác nhận tiền COD thì bị từ chối." | 6, 13, 17 |

## Phần 3 — `cong-nghe.tex` (Khang)

| # | Dòng | Hiện tại | Sửa thành | Theo |
|---|---|---|---|---|
| 3.1 | 37 | KT-05: "…Phiếu nhập, phiếu xuất, phiếu thu cũng có trạng thái và không được sửa sau khi đã duyệt…" | "…Phiếu nhập, phiếu xuất, phiếu thu và đơn mua cũng có trạng thái; chứng từ đã ghi sổ thì không sửa được…" | 13, 14 |
| 3.2 | 68 | Bảng 6, `identity-service`: "Công ty, người dùng, vai trò, quyền, nhật ký thao tác" | "Công ty, phân hệ đang bật, người dùng, vai trò, quyền, nhật ký thao tác" | 4 |
| 3.3 | 71 | Bảng 6, `inventory-service`: "…nhà cung cấp, yêu cầu mua, đơn mua" | "…nhà cung cấp, đơn mua" | 13 |
| 3.4 | 140 | "…Phiếu nhập, phiếu xuất và phiếu thu dùng cùng cách này." | "…Đơn mua, phiếu nhập, phiếu xuất và phiếu thu dùng cùng cách này." | 13 |
| 3.5 | 182 | "CEO, Admin, Sale có sẵn tập quyền mặc định; …CEO hoặc Admin tạo vai trò tuỳ biến bằng cách chọn quyền, và chỉ chọn được quyền mình đang có." | Thêm: "Tập quyền của vai trò có sẵn không sửa được." và một câu về bật/tắt phân hệ, ví dụ: "JWT mang thêm danh sách phân hệ công ty đã bật; Gateway từ chối yêu cầu tới phân hệ chưa bật." Cách chặn cụ thể do Khang chọn. | 4, 6 |
| 3.6 | 192 | "…Thanh toán nhiều đợt là nhiều mã thanh toán cho cùng một đơn; đơn đủ tiền khi tổng các giao dịch thành công bằng tổng tiền đơn." | Bỏ câu này. Thêm: "Huỷ đơn thì adapter gọi cổng vô hiệu mã, link chưa trả. Đơn COD không qua cổng: khi người có quyền tài chính xác nhận đã nhận tiền, hệ thống sinh phiếu thu trong cùng một giao dịch." | 9, 16, 17 |
| 3.7 | 194 | "Khoản tiền không có mã hoặc lệch số tiền được đưa vào danh sách khoản thu chưa khớp để người có quyền tài chính gán tay." | "Khoản tiền không có mã, lệch số tiền, hoặc về cho đơn đã huỷ được đưa vào danh sách khoản thu chưa khớp để người có quyền tài chính gán tay hoặc hoàn lại." | 9 |
| 3.8 | 204 | Đối soát: "…khớp từng dòng với đơn, đánh dấu chênh lệch, sinh phiếu thu…" | "…khớp từng dòng với đơn, đánh dấu chênh lệch, gắn nhãn hoàn tiền cho khoản sàn đã hoàn cho khách, sinh phiếu thu…" | 2 |

## Không sửa

- **3.2.10, dòng 216** "Mỗi công ty phải đồng ý cho gửi phần dữ liệu này trước khi dùng trợ lý": giữ nguyên, vì #15 đang hoãn.
- **KK-02, dòng 102**: giữ nguyên, khớp với Q6.
- **#3 bình luận Facebook, #5 CEO kế thừa Admin, #7 tài khoản Quản trị nền tảng, #8 tác nhân bên ngoài**: chỉ ảnh hưởng biểu đồ Use Case, báo cáo không nhắc nên không phải sửa.
- **Các việc còn treo trong `can-sua-gd1.md`** (3b bỏ tên sàn, 4 số trang La Mã, 6 rút gọn 2.4): không nằm trong danh sách này. Riêng mục 6 (rút 2.4 thành bảng) nên làm cùng đợt với các chỗ 2.13–2.26 để khỏi sửa hai lần.
