# Chỗ hở trước khi dựng Use Case

> Nguồn: `report/main.pdf` (build từ commit `0c6defc`, 29/09/2026), `report/draft/nhan-xet-gvhd-gd1.md`, `report/draft/can-sua-gd1.md`. Rà ngày 04/10/2026.
> Trạng thái: **đã quyết**, xem mục [Quyết định](#quyết-định-04102026) ở cuối file.

Cách trả lời: ghi "ok" hoặc chọn phương án khác vào dòng **Quyết định**.

Mỗi mục có ghi **độ chắc** của đề xuất:
- **Chắc:** ít rủi ro, có thể ok luôn.
- **Cân nhắc:** đề xuất có điểm yếu, đọc kỹ phần lý do.
- **Không tự quyết được:** phải hỏi thầy, client hoặc người viết mục đó.

| # | Chỗ hở | Độ chắc |
|---|---|---|
| 1 | Khách hàng và giỏ hàng | Không tự quyết được (thầy) |
| 2 | Đơn "Giao không thành công" | Chắc |
| 3 | Bình luận Facebook | Chắc |
| 4 | Bật/tắt phân hệ | Chắc |
| 5 | CEO kế thừa Admin | Chắc |
| 6 | Vai trò tuỳ biến | Chắc, nhưng phải sửa bảng 2.1 |
| 7 | Tài khoản Quản trị nền tảng | Chắc |
| 8 | Hệ thống bên ngoài | Chắc |
| 9 | Ai huỷ đơn | Cân nhắc |
| 10 | Giao thiếu | Không tự quyết được (Khoa) |
| 11 | Hoàn tiền | Chắc |
| 12 | Hoá đơn bán | Cân nhắc |
| 13 | Duyệt đơn mua | Chắc |
| 14 | Phiếu "đã duyệt" | Chắc |
| 15 | Đồng ý gửi dữ liệu tới OpenAI | Chắc |
| 16 | Thanh toán nhiều đợt | Chắc |
| 17 | Thanh toán và xuất kho, COD | Cân nhắc |
| 18 | Hoàn tiền qua API cổng | Cân nhắc |

## A. Phạm vi

### 1. Khách hàng và giỏ hàng

- **Chỗ hở:** Đề bài có ba vai trò Admin, Sale, Khách hàng, và có giỏ hàng. Báo cáo bỏ giỏ hàng (1.3) và ghi "Khách hàng không đăng nhập" (2.1). Mục A2 chưa có ý kiến thầy, mục #1 trong `can-sua-gd1.md` chưa viết.
- **Lựa chọn:**
  - a) Khách hàng là tác nhân bên ngoài. Khách nhắn tin vào hộp thư, nhận mã QR hoặc link thanh toán, trả tiền ở trang của cổng. Khách không đăng nhập.
  - b) Thêm trang mua hàng tối thiểu: xem sản phẩm, giỏ hàng, đặt hàng.
- **Đề xuất:** a.
- **Lý do:** Hệ thống là công cụ cho người bán, người mua đặt trên sàn. Phương án b thêm hẳn một hệ thống con (tài khoản người mua, giỏ hàng, trang sản phẩm) trong khi phạm vi đã bị chê là quá lớn (A4). Vẽ Khách hàng thành tác nhân bên ngoài vẫn cho thấy Khách hàng có mặt trong biểu đồ, đúng với đề bài ở mức tác nhân.
- **Điểm yếu:** Đề bài ghi "RBAC ba vai trò", trong đó có Khách hàng. Theo phương án a, Khách hàng không đăng nhập nên không có RBAC, tức là hụt một yêu cầu viết rõ trong đề bài. Phương án a được đề xuất vì đỡ việc, không phải vì chắc chắn được chấp nhận. Người quyết là thầy và hội đồng, nên hỏi thầy sớm nhất có thể.
- **Độ chắc:** Không tự quyết được (thầy).
- **Quyết định:**

### 2. Đơn "Giao không thành công" đi tiếp đâu

- **Chỗ hở:** 2.4 Fulfillment có trạng thái này nhưng không có bước sau. Hàng hoàn đang bị bỏ (PR #7) và còn chờ hỏi client.
- **Lựa chọn:**
  - a) Đây là trạng thái cuối. Hàng về kho thì nhân viên kho lập phiếu nhập hoàn để cộng lại tồn.
  - b) Làm luồng hàng hoàn, đổi trả đầy đủ.
- **Đề xuất:** a.
- **Lý do:** Tồn vẫn đúng mà không thêm luồng nghiệp vụ mới. Đơn sàn thì sàn tự lo hoàn hàng, hệ thống chỉ cần ghi nhận hàng về.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 3. Bình luận Facebook trong hộp thư

- **Chỗ hở:** Chờ hỏi client, PR #7 đang bỏ.
- **Đề xuất:** Bỏ. Hộp thư chỉ gom tin nhắn.
- **Lý do:** Bình luận cần thêm quyền Page riêng của Meta và luồng xử lý khác tin nhắn. Không tiêu chí nào ở 2.5 cần tới.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 4. Bật/tắt từng phân hệ cho mỗi công ty

- **Chỗ hở:** Chờ hỏi client, PR #7 đang bỏ.
- **Đề xuất:** Bỏ. Mọi công ty dùng đủ 15 phân hệ.
- **Lý do:** Thêm một tầng cấu hình mà không giải khó khăn nào trong KK-01 đến KK-09.
- **Độ chắc:** Chắc.
- **Quyết định:**

## B. Tác nhân

### 5. CEO có làm được mọi việc của Admin không

- **Chỗ hở:** 2.1 nói CEO xem số liệu, tạo tài khoản, hỏi AI. Báo cáo không nói CEO có cấu hình danh mục, lập đơn mua hay không.
- **Lựa chọn:**
  - a) Có. Trên biểu đồ, CEO kế thừa Admin và có thêm quyền tài chính.
  - b) Không. Hai tác nhân tách riêng.
- **Đề xuất:** a.
- **Lý do:** CEO là vai trò cao nhất, và theo 3.2.6 người tạo vai trò chỉ cấp được quyền mình đang có. CEO cấp được mọi quyền thì CEO phải có mọi quyền. Vẽ kế thừa cũng bớt được một nửa số đường nối.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 6. Vẽ vai trò tuỳ biến thế nào

- **Chỗ hở:** Nhân viên kho có trong 2.1. Kế toán chỉ được nhắc làm ví dụ, nhưng các việc tài chính (phiếu chi, gán tay khoản thu VietQR ở 3.2.8) đều ghi là của "người có quyền tài chính".
- **Lựa chọn:**
  - a) Vẽ hai tác nhân riêng, "Nhân viên kho" và "Kế toán", có chú thích là vai trò tuỳ biến, ví dụ về một tập quyền.
  - b) Gộp thành một tác nhân "Nhân viên (vai trò tuỳ biến)".
- **Đề xuất:** a.
- **Lý do:** Phương án b không cho biết use case nào thuộc về ai. Thêm Kế toán thì các việc tài chính có chủ rõ ràng, không dồn hết vào CEO.
- **Kéo theo:** Bảng 2.1 (`report/sections/giai-phap.tex`, bảng `tab:nhom-nguoi-dung`) chưa có Kế toán. Chọn a thì phải thêm một dòng Kế toán vào bảng, không thì biểu đồ Use Case lệch với báo cáo.
- **Độ chắc:** Chắc, nhưng phải sửa bảng 2.1.
- **Quyết định:**

### 7. Tài khoản Quản trị nền tảng lấy từ đâu

- **Chỗ hở:** Công ty tự đăng ký, người đăng ký là CEO. Báo cáo không nói Quản trị nền tảng có tài khoản bằng cách nào.
- **Lựa chọn:**
  - a) Tạo sẵn khi dựng hệ thống (seed), không có use case đăng ký.
  - b) Có màn hình mời hoặc tạo Quản trị nền tảng khác.
- **Đề xuất:** a.
- **Lý do:** Hệ thống chỉ có một nhóm vận hành. Một màn hình quản lý người vận hành không giải khó khăn nào của người bán.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 8. Vẽ hệ thống bên ngoài thành tác nhân

- **Chỗ hở:** Hình 1 có sàn TMĐT, cổng thanh toán, OpenAI, Messenger, email. 3.2.8 và 3.2.9 có tác vụ định kỳ. 3.2.6 có Google OAuth. 3.2.8 có SePay.
- **Đề xuất:** Có. Vẽ các tác nhân: Bộ hẹn giờ, Sàn TMĐT, Cổng thanh toán, SePay, OpenAI, Kênh tin nhắn, Google.
- **Lý do:** Nhiều use case do bên ngoài khởi động (đơn mới từ sàn, webhook thanh toán, kéo báo cáo thanh toán). Không vẽ thì các use case này không có tác nhân.
- **Độ chắc:** Chắc.
- **Quyết định:**

## C. Ai làm việc gì

### 9. Ai huỷ đơn

- **Chỗ hở:** 2.4 ghi "đơn huỷ được trước khi xuất kho", không ghi ai huỷ.
- **Đề xuất:**
  - Đơn từ hộp thư và đơn tạo tay: Sale và Admin huỷ được, chỉ trước khi xuất kho. Huỷ sau khi đã giữ hàng thì hệ thống trả lại số đang giữ (3.2.5).
  - Đơn sàn: hệ thống không có nút huỷ. Đơn bị huỷ trên sàn (khách huỷ, sàn huỷ, hoặc người bán huỷ trong Seller Center) thì hệ thống kéo trạng thái huỷ về và trả lại số đang giữ.
  - Đơn sàn bị huỷ sau khi đã xuất kho thì không đi nhánh huỷ, mà đi nhánh hàng về kho ở mục 2.
- **Lý do:** Khớp với cách chia hiện có: Sale xác nhận và cập nhật giao cho đơn hộp thư và đơn tạo tay, còn đơn sàn đi theo sàn. Người bán tự huỷ đơn sàn thường bị sàn trừ điểm gian hàng, nên không nên có nút đó trong hệ thống.
- **Điểm cần cân nhắc:** Bản trước của mục này ghi "Admin huỷ được mọi đơn", mâu thuẫn với "đơn sàn huỷ theo sàn"; đã sửa. Nếu muốn Admin huỷ được cả đơn sàn từ hệ thống thì phải gọi API huỷ đơn của từng sàn, thêm việc cho phân hệ Channel.
- **Độ chắc:** Cân nhắc.
- **Quyết định:**

### 10. Ai xử lý giao thiếu

- **Chỗ hở:** 2.4 Fulfillment ghi "có xử lý giao thiếu", không ghi ai làm và làm thế nào. Câu này hiểu được theo hai nghĩa, cần hỏi Khoa (người viết 2.4) ý là nghĩa nào.
- **Lựa chọn:**
  - a) **Kho phát hiện thiếu.** Lúc nhặt hàng, nhân viên kho thấy số thực tế ít hơn số trên hệ thống (hàng hỏng, đếm sai). Kho báo thiếu, đơn quay về nhánh "không đủ hàng" ở 3.2.5, Sale chọn chờ hàng, bớt dòng thiếu, hoặc huỷ đơn.
  - b) **Giao nhiều đợt (backorder, cách của Odoo).** Giao trước phần đang có, phần còn lại thành một lần giao sau. Chỉ áp dụng cho đơn hộp thư và đơn tạo tay; đơn sàn không tách được vì sàn yêu cầu giao đủ một lần.
  - c) Làm cả hai.
- **Đề xuất:** a. Nếu Khoa xác nhận ý là b thì chọn c.
- **Lý do:** a dùng lại nhánh thiếu hàng đã có, không thêm trạng thái mới. b cần thêm khái niệm "lần giao" tách khỏi đơn, ảnh hưởng tới phiếu xuất, hoá đơn và trạng thái đơn.
- **Độ chắc:** Không tự quyết được (Khoa).
- **Quyết định:**

### 11. Ai hoàn tiền cho khách

- **Chỗ hở:** 2.4 Finance có "hoàn tiền cho khách", không ghi ai làm.
- **Đề xuất:** Người có quyền tài chính (CEO, Kế toán) lập phiếu chi hoàn tiền, có trỏ về đơn.
- **Lý do:** Hoàn tiền là chi tiền ra. Báo cáo đã giao phiếu chi cho người có quyền tài chính.
- **Liên quan:** Hoàn tiền bằng cách nào xem mục 18.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 12. Hoá đơn bán do ai lập, lập lúc nào

- **Chỗ hở:** 2.4 Finance có hoá đơn bán, không ghi ai lập hay khi nào.
- **Lựa chọn:**
  - a) Hệ thống tự sinh khi đơn được xác nhận.
  - b) Hệ thống tự sinh khi đơn xuất kho.
  - c) Hệ thống tự sinh khi đơn đã giao.
- **Đề xuất:** b. Không có use case người lập; người có quyền tài chính chỉ xem.
- **Lý do:**
  - Đơn còn huỷ được sau khi xác nhận (mục 9). Sinh hoá đơn lúc xác nhận thì mỗi lần huỷ phải lập thêm chứng từ đảo.
  - Nghị định 123/2020/NĐ-CP quy định thời điểm lập hoá đơn bán hàng hoá là lúc chuyển giao quyền sở hữu cho người mua. Xuất kho giao cho đơn vị vận chuyển gần với thời điểm này nhất mà hệ thống biết chắc. Điều khoản cụ thể **chưa kiểm lại**; nếu đưa vào báo cáo phải mở văn bản gốc để trích.
  - c) phụ thuộc vào trạng thái giao, mà trạng thái giao của đơn hộp thư do Sale cập nhật tay, dễ trễ.
- **Điểm cần cân nhắc:** Bản trước của mục này đề xuất a; đã đổi sang b vì hai lý do đầu. Hoá đơn ở đây là chứng từ nội bộ, không phải hoá đơn điện tử gửi cơ quan thuế; xuất hoá đơn điện tử thật vẫn ngoài phạm vi.
- **Độ chắc:** Cân nhắc.
- **Quyết định:**

### 13. Ai duyệt đơn mua

- **Chỗ hở:** 2.4 Purchasing ghi Admin "lập và duyệt đơn mua".
- **Lựa chọn:**
  - a) Admin vừa lập vừa duyệt, không tách người duyệt.
  - b) Tách: Admin lập, CEO duyệt (ví dụ đơn trên một mức tiền).
- **Đề xuất:** a.
- **Lý do:** Khách hàng mục tiêu là công ty bán lẻ nhỏ và vừa. Muốn tách người duyệt thì sau này thêm một quyền "duyệt đơn mua", không đổi biểu đồ.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 14. Phiếu nhập, phiếu xuất, phiếu thu "đã duyệt" nghĩa là gì

- **Chỗ hở:** KT-05 và 3.2.2 ghi các phiếu này "không được sửa sau khi đã duyệt", nhưng không mục nào ghi ai duyệt.
- **Đề xuất:** Không có bước duyệt riêng; "đã duyệt" nghĩa là đã ghi sổ. Nhân viên kho xác nhận phiếu nhập và phiếu xuất. Phiếu thu do hệ thống tự sinh từ webhook thanh toán hoặc từ đối soát tiền sàn. Muốn sửa phiếu đã ghi sổ thì lập phiếu đảo (cách của Odoo, `docs/01`).
- **Lý do:** Thêm một bước duyệt nữa sẽ làm chậm kho, mà KK-05 chính là phàn nàn về chuyện xử lý chậm.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 15. Ai đồng ý cho gửi dữ liệu tới OpenAI

- **Chỗ hở:** 3.2.10 ghi "mỗi công ty phải đồng ý" trước khi dùng trợ lý, không ghi ai bấm đồng ý.
- **Đề xuất:** CEO bật trong cài đặt công ty. Chưa bật thì không ai trong công ty dùng được trợ lý.
- **Lý do:** Đây là quyết định đưa dữ liệu công ty ra ngoài, nên cần người cao nhất chịu trách nhiệm.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 16. Thanh toán nhiều đợt: ai chia đợt

- **Chỗ hở:** 3.2.8 có cơ chế nhiều mã thanh toán cho một đơn, không ghi ai quyết định số đợt.
- **Đề xuất:** Sale chọn số đợt và số tiền mỗi đợt khi tạo mã QR hoặc link. Đơn đủ tiền khi tổng các giao dịch thành công bằng tổng đơn.
- **Lý do:** Sale là người thoả thuận với khách trong hội thoại.
- **Độ chắc:** Chắc.
- **Quyết định:**

### 17. Thanh toán ràng buộc xuất kho thế nào, có COD không

- **Chỗ hở:** Báo cáo không nhắc tới thu tiền khi giao (COD), và không nói đơn hộp thư phải trả xong mới được xuất kho hay không. Mục này quyết định bước nào trong luồng duyệt đơn phải kiểm "đã thanh toán". Đơn sàn không liên quan, vì sàn thu tiền của khách rồi trả lại người bán qua đối soát.
- **Lựa chọn:**
  - a) Đơn hộp thư và đơn tạo tay phải thu đủ tiền mới được xuất kho. Không có COD.
  - b) Sale chọn "trả trước" hoặc "COD" khi tạo đơn. Đơn trả trước chỉ xuất kho khi đã thu đủ. Đơn COD xuất kho ngay; khi đơn đã giao, Sale ghi nhận tiền thu được, hệ thống sinh phiếu thu.
- **Đề xuất:** b.
- **Lý do:** Bán qua tin nhắn ở Việt Nam dùng COD rất nhiều; bỏ COD thì luồng hộp thư khó dùng thật. b chỉ thêm một lựa chọn lúc tạo đơn và một use case "Ghi nhận tiền COD".
- **Điểm cần cân nhắc:** 1.3 ghi đơn vận chuyển bên thứ ba ngoài phạm vi. Với COD, tiền do đơn vị vận chuyển thu hộ rồi chuyển lại theo đợt; hệ thống không đối soát khoản này, chỉ ghi theo xác nhận của Sale. Nếu thấy chưa đủ thì chọn a cho gọn.
- **Độ chắc:** Cân nhắc.
- **Quyết định:**

### 18. Hoàn tiền có gọi API hoàn tiền của cổng không

- **Chỗ hở:** Mục 11 chỉ nói ai lập phiếu chi hoàn tiền, chưa nói tiền đi về khách bằng cách nào.
- **Lựa chọn:**
  - a) Không gọi API. Nhân viên chuyển khoản tay cho khách, rồi người có quyền tài chính ghi phiếu chi hoàn tiền trỏ về đơn.
  - b) Gọi API hoàn tiền của VNPay, MoMo, ZaloPay cho đơn đã trả qua các cổng này. VietQR không có API hoàn tiền nên vẫn chuyển tay.
- **Đề xuất:** a.
- **Lý do:** b thêm một luồng cho mỗi cổng, cộng xử lý kết quả hoàn tiền trả về qua webhook, mà không tiêu chí nào ở 2.5 cần tới. Đơn sàn thì sàn tự hoàn tiền cho khách, hệ thống chỉ thấy khoản trừ trong báo cáo đối soát.
- **Điểm cần cân nhắc:** Nếu muốn demo đủ vòng thanh toán trên sandbox thì b có giá trị trình diễn. Có thể chọn a cho giai đoạn đầu và ghi b là phần mở rộng.
- **Độ chắc:** Cân nhắc.
- **Quyết định:**

## Không cần quyết để vẽ biểu đồ

- Khảo sát nghiệp vụ (A3): chờ thầy tìm client. Ảnh hưởng tới đặc tả use case, không ảnh hưởng tới biểu đồ.
- MVP (A4): ảnh hưởng tới thứ tự ưu tiên use case, không ảnh hưởng tới biểu đồ.

---

## Quyết định (04/10/2026)

Thành quyết ngày 04/10/2026. Team đọc, ai phản đối mục nào thì nói trước khi vẽ biểu đồ.

| # | Chỗ hở | Quyết định | Trạng thái |
|---|---|---|---|
| 1 | Khách hàng và giỏ hàng | Khách hàng không đăng nhập, là tác nhân bên ngoài. Không làm giỏ hàng | Đã quyết, **chờ thầy xác nhận** |
| 2 | Đơn "Giao không thành công" đi tiếp đâu | Đang so hai luồng, xem Q2 | **Chờ quyết** |
| 3 | Bình luận Facebook | Bỏ (theo đề xuất) | Đã quyết |
| 4 | Bật/tắt phân hệ | **Có.** Mỗi công ty bật/tắt phân hệ mình dùng | Đã quyết, khác đề xuất |
| 5 | CEO kế thừa Admin | Có (theo đề xuất) | Đã quyết |
| 6 | Vai trò tuỳ biến | Hai tác nhân riêng: Nhân viên kho, Kế toán (theo đề xuất) | Đã quyết |
| 7 | Tài khoản Quản trị nền tảng | Tạo sẵn khi dựng hệ thống (theo đề xuất) | Đã quyết |
| 8 | Hệ thống bên ngoài | Vẽ thành tác nhân (theo đề xuất) | Đã quyết |
| 9 | Ai huỷ đơn | Sale, Admin huỷ đơn không đến từ sàn. Đơn sàn huỷ theo sàn (theo đề xuất) | Đã quyết |
| 10 | Giao thiếu | **b: Giao nhiều đợt (backorder)** | Đã quyết, khác đề xuất |
| 11 | Ai hoàn tiền | CEO, Kế toán lập phiếu chi hoàn tiền (theo đề xuất) | Đã quyết |
| 12 | Hoá đơn bán | Hệ thống tự sinh khi xuất kho (theo đề xuất) | Đã quyết, còn phải kiểm nguồn luật |
| 13 | Duyệt đơn mua | **b: Admin lập, CEO duyệt** | Đã quyết, khác đề xuất |
| 14 | Phiếu "đã duyệt" | Không có bước duyệt riêng; "đã duyệt" là đã ghi sổ (theo đề xuất) | Đã quyết |
| 15 | Đồng ý gửi dữ liệu tới OpenAI | CEO bật trong cài đặt công ty (theo đề xuất) | Đã quyết |
| 16 | Thanh toán nhiều đợt | Sale chia đợt khi tạo mã QR hoặc link (theo đề xuất) | Đã quyết |
| 17 | Thanh toán và xuất kho, COD | b: Sale chọn trả trước hoặc COD khi tạo đơn (theo đề xuất) | Đã quyết |
| 18 | Hoàn tiền qua API cổng | a: Không gọi API, chuyển khoản tay rồi ghi phiếu chi (theo đề xuất) | Đã quyết |

Mục 4, 10, 13 khác đề xuất, nên kéo theo vài việc nhỏ chưa ai quyết. Các việc này ghi ở dòng **Phát sinh** bên dưới, kèm đề xuất.

### Q1. Khách hàng và giỏ hàng

**Quyết định:** Khách hàng không đăng nhập. Trên biểu đồ, Khách hàng là tác nhân bên ngoài: nhắn tin vào hộp thư, nhận mã QR hoặc link thanh toán, trả tiền ở trang của cổng. Không làm giỏ hàng.

**Giỏ hàng nằm ở đâu:**

| Chỗ | Nội dung |
|---|---|
| Đề bài, `docs/00` dòng 15 | Liệt kê "giỏ hàng" trong các phân hệ quản trị, cạnh danh mục, kho, duyệt đơn |
| Đề bài, `docs/00` dòng 17, 29 | RBAC cho ba vai trò: Admin, Sale, Khách hàng |
| Đề bài, `docs/00` dòng 31 | Trợ lý AI "tối ưu dịch vụ tư vấn khách hàng" |
| `docs/05` dòng 81 | Ghi "giỏ hàng: Không làm. Hệ thống không bán trực tiếp cho người mua; người mua đặt hàng trên sàn hoặc qua tin nhắn" |
| `docs/03` dòng 10 | Ghi bỏ website bán hàng, giỏ hàng, tài khoản khách. Bản thiết kế cũ ở `docs/03` §5 vẫn còn luồng bắt đầu từ giỏ hàng |
| Báo cáo 1.3, `gioi-thieu.tex:56` | "Người dùng là nhân viên của doanh nghiệp. Người mua không đăng nhập." |
| Báo cáo 1.3, `gioi-thieu.tex:82` | Ngoài phạm vi: "Website bán hàng, giỏ hàng và tài khoản người mua" |
| Báo cáo 2.1, `giai-phap.tex:55` | "Khách hàng (người mua) không đăng nhập vào hệ thống… là một hồ sơ thuộc phân hệ Sales" |

**Ai viết (theo `git log` của repo `report`):**

| Đoạn | Người viết | Commit |
|---|---|---|
| 1.3: "Người mua không đăng nhập" và dòng ngoài phạm vi về giỏ hàng | Thành (ThanhNguyenNCT) | `8806355`, 27/09/2026, "Viet Phan 1 Gioi thieu va muc 2.5…" |
| 2.1: đoạn Khách hàng, bản đầu ("Vị trí của Khách hàng…") | Khoa (khoaphunsonac) | `6cb2f08`, 28/09/2026 |
| 2.1: đoạn Khách hàng, bản hiện tại (rút gọn) | Khang (tài khoản davidnguyen2005, cùng tài khoản đã viết Phần 3) | `49b7c9d`, 29/09/2026, "sua mau thuan giua 3 phan…" |

**Còn phải làm:**
- Hỏi thầy. Đề bài ghi RBAC cho Khách hàng; Khách hàng không đăng nhập thì không có RBAC, tức là hụt một yêu cầu viết rõ. Lập luận để trình bày: hệ thống là công cụ cho người bán, người mua đặt trên sàn hoặc qua tin nhắn; phần "tư vấn khách hàng" vẫn làm qua hộp thư chung, trợ lý AI gợi ý câu trả lời, Sale duyệt rồi gửi.
- Viết lập luận trên vào 1.3 (mục #1 trong `report/draft/can-sua-gd1.md`, chưa làm).

### Q2. Đơn "Giao không thành công": so hai luồng (chờ quyết)

`docs/12` dòng 391, 542 cũng ghi nhánh trả hàng của TikTok Shop là "ngoài phạm vi giai đoạn 1", "sau MVP".

Có hai trường hợp hàng quay về, và hai phương án xử lý khác nhau ở trường hợp thứ hai:
- **Giao thất bại:** shipper không giao được (khách không nghe máy, từ chối nhận), hàng quay về kho. Đơn chưa tới tay khách.
- **Trả hàng sau khi đã giao:** khách đã nhận, rồi yêu cầu trả hoặc hoàn tiền (hàng lỗi, sai mẫu).

#### Phương án a: Giao không thành công là trạng thái cuối, không làm luồng trả hàng

```
Đơn sàn:
  Đang giao ──(sàn báo giao thất bại / khách huỷ sau xuất kho)──▶ Giao không thành công
  Hàng về kho ──▶ Nhân viên kho lập phiếu nhập hoàn (trỏ về đơn) ──▶ tồn cộng lại ──▶ đẩy tồn lên sàn
  Tiền: sàn không trả tiền đơn này; phí vận chuyển chiều về hiện trong báo cáo thanh toán

Đơn hộp thư, đơn tạo tay:
  Đang giao ──(Sale cập nhật)──▶ Giao không thành công
  Hàng về kho ──▶ phiếu nhập hoàn ──▶ tồn cộng lại
  Khách đã trả trước ──▶ CEO/Kế toán lập phiếu chi hoàn tiền (mục 11, 18)
  Đơn COD ──▶ không có tiền để hoàn

Khách đã nhận hàng rồi muốn trả:
  Đơn sàn: người bán xử lý trên Seller Center. Hàng về thì kho lập phiếu nhập hoàn tay
  Đơn hộp thư: Sale thoả thuận với khách ngoài hệ thống, hàng về thì lập phiếu nhập hoàn, hoàn tiền bằng phiếu chi
```

| Lợi ích | Khó khăn |
|---|---|
| Không thêm State Machine mới, không thêm trạng thái sau "Đã giao" | Đơn sàn bị hoàn tiền sau khi giao: báo cáo thanh toán của sàn trừ tiền hoàn (`refund_subtotal…`, `return_shipping_fee_amount`, `docs/12` dòng 445–446), nhưng hệ thống không biết đơn đã hoàn. Đối soát sẽ **đánh dấu chênh lệch** các đơn này, phải xử lý tay |
| Không gọi thêm API trả hàng của sàn, sàn giả lập không phải giả lập thêm | Lãi thực theo kênh lệch: doanh thu của đơn đã hoàn vẫn được tính |
| Tồn vẫn đúng với hàng về, nhờ phiếu nhập hoàn | Hàng lỗi trả về cũng bị cộng vào tồn bán được, trừ khi kho không lập phiếu |
| Hợp với phạm vi đang bị chê là quá lớn | Không có lịch sử trả hàng theo đơn, không thống kê được tỉ lệ hoàn theo kênh |

#### Phương án b: Làm luồng trả hàng, hoàn tiền đầy đủ

Giữ nguyên nhánh giao thất bại như phương án a, thêm một luồng riêng cho trả hàng sau khi đã giao:

```
Yêu cầu trả hàng (State Machine riêng, gắn với đơn):
  Khách tạo trên sàn ──(Channel kéo về / webhook)──┐
  Sale tạo từ hội thoại (đơn hộp thư) ─────────────┴──▶ Chờ duyệt
  Chờ duyệt ──(Sale/Admin duyệt; đơn sàn: duyệt qua API sàn)──▶ Chờ hàng về
           └─(từ chối)──▶ Bị từ chối
  Chờ hàng về ──(kho nhận, kiểm hàng)──▶ Đã nhận hàng
     ├─ hàng tốt ──▶ phiếu nhập hoàn, tồn cộng lại
     └─ hàng lỗi ──▶ phiếu nhập hoàn vào tồn hàng lỗi (không bán được)
  Đã nhận hàng ──▶ Hoàn tiền
     ├─ đơn sàn: sàn tự hoàn cho khách; hệ thống ghi nhận khoản trừ khi đối soát
     └─ đơn hộp thư: CEO/Kế toán lập phiếu chi
  ──▶ Lập chứng từ giảm trừ cho hoá đơn đã sinh lúc xuất kho (mục 12) ──▶ Hoàn tất
```

| Lợi ích | Khó khăn |
|---|---|
| Đối soát khớp được các đơn bị hoàn, không báo chênh lệch giả | Thêm một State Machine (6–7 trạng thái), thêm một luồng trong Fulfillment và Finance |
| Lãi thực theo kênh đúng hơn. Tỉ lệ hoàn trên sàn thường cao, nên đây là chi phí đáng kể khi so lãi giữa các kênh | Mỗi sàn một bộ API trả hàng riêng (TikTok Shop: module `return_refund`, webhook `RETURN_STATUS_CHANGE`). Sàn giả lập phải giả lập thêm |
| Tách được hàng lỗi khỏi tồn bán được | "Tồn hàng lỗi" đụng giới hạn "một kho, không theo lô" ở 1.3; phải thêm một loại tồn |
| Thống kê được tỉ lệ hoàn theo kênh, theo sản phẩm | Phải làm chứng từ giảm trừ cho hoá đơn, thêm việc cho Finance |
| Sát nghiệp vụ thật, có thêm nội dung để trình bày | Thêm use case, thêm test, thêm tiêu chí ở 2.5 trong khi phạm vi đã lớn |

#### Gợi ý

Chọn a cho giai đoạn đầu, ghi b là phần mở rộng sau MVP, đúng với `docs/12` đang ghi. Riêng khó khăn "đối soát báo chênh lệch" của a có thể giảm bằng một bước nhỏ: khi đối soát gặp khoản hoàn tiền của sàn, hệ thống gắn nhãn "hoàn tiền" thay vì "chênh lệch", và người có quyền tài chính xác nhận. Bước này không cần API trả hàng của sàn.

**Quyết định:**

### Q4. Bật/tắt phân hệ

**Quyết định:** Có. Lý do: sau này có thể thêm phân hệ, và không phải công ty nào cũng dùng hết.

**Phát sinh (đề xuất, chưa chốt):**
- **Ai bật/tắt:** CEO bật/tắt cho công ty mình. Quản trị nền tảng không bật/tắt hộ.
- **Phân hệ luôn bật:** Platform, Identity, Notification. Đây là nền cho các phân hệ khác.
- **Phân hệ phụ thuộc nhau:** bật một phân hệ thì các phân hệ nó cần cũng phải bật; tắt một phân hệ khi còn phân hệ khác cần nó thì bị chặn. Ví dụ: Fulfillment cần Sales và Inventory; Inbox cần Sales và Catalog; Channel cần Catalog và Inventory; Purchasing cần Inventory.
- **Tắt rồi dữ liệu đi đâu:** dữ liệu giữ nguyên, chỉ ẩn màn hình và chặn API. Bật lại thì dùng tiếp.
- **Use case mới:** "Bật/tắt phân hệ" (CEO). Phân hệ Platform giữ danh sách phân hệ đang bật của mỗi công ty.
- **Mục 15:** có thể gộp việc đồng ý gửi dữ liệu tới OpenAI vào "bật phân hệ Assistant".

### Q10. Giao nhiều đợt

**Quyết định:** b. Hàng chưa đủ thì giao trước phần đang có, phần còn lại thành một lần giao sau, tự xuất khi hàng về.

**Phát sinh (đề xuất, chưa chốt):**
- **Chỉ áp dụng cho đơn hộp thư và đơn tạo tay.** Đơn sàn không tách được vì sàn yêu cầu giao đủ một lần. Đơn sàn thiếu hàng vẫn đi nhánh "không đủ hàng" ở 3.2.5.
- **Kho phát hiện thiếu lúc nhặt hàng** (hàng hỏng, đếm sai) cũng đi luồng này: kho giao phần nhặt được, phần thiếu thành lần giao sau. Không cần luồng riêng, nên không cần chọn c.
- **Ai quyết định tách:** Sale, khi đơn thiếu hàng. Sale cũng có thể chọn chờ đủ hàng, bớt dòng, hoặc huỷ.
- **Mô hình dữ liệu:** thêm khái niệm "lần giao" tách khỏi đơn. Một đơn có một hoặc nhiều lần giao; mỗi lần giao có phiếu xuất và trạng thái giao riêng. Đơn "Đã giao" khi mọi lần giao đã giao.
- **Hoá đơn:** sinh theo từng lần giao, khi lần giao đó xuất kho (khớp mục 12).

### Q13. Admin lập, CEO duyệt đơn mua

**Quyết định:** b.

**Phát sinh (đề xuất, chưa chốt):**
- **Mọi đơn mua đều phải duyệt**, không đặt ngưỡng tiền. Ngưỡng thêm một cấu hình mà giai đoạn đầu chưa cần.
- **Quyền "duyệt đơn mua" cấp được cho vai trò khác**, ví dụ Kế toán, theo mô hình quyền chi tiết ở 3.2.6. Như vậy CEO không bắt buộc tự duyệt mọi đơn.
- **Trạng thái đơn mua:** Nháp → Chờ duyệt → Đã duyệt → Đang nhận hàng → Đã nhận đủ; có nhánh Bị từ chối (về Nháp để sửa) và Đã huỷ. Chỉ đơn đã duyệt mới nhận hàng được.
- **Yêu cầu mua hàng tự sinh khi tồn dưới ngưỡng** vẫn do Admin chuyển thành đơn mua, rồi gửi CEO duyệt.
- **Thông báo:** CEO nhận thông báo khi có đơn mua chờ duyệt; Admin nhận thông báo khi đơn được duyệt hoặc bị từ chối.

### Báo cáo cần sửa theo các quyết định

| Mục | Sửa gì | Theo quyết định | Ai |
|---|---|---|---|
| 1.3 | Viết lập luận Khách hàng không đăng nhập, không làm giỏ hàng | 1 | Thành |
| 1.3 | Thêm bật/tắt phân hệ, COD | 4, 17 | Thành |
| 2.1 | Thêm dòng Kế toán; CEO duyệt đơn mua | 6, 13 | Khoa |
| 2.4 Platform | Bật/tắt phân hệ | 4 | Khoa |
| 2.4 Purchasing | Admin lập, CEO duyệt đơn mua | 13 | Khoa |
| 2.4 Fulfillment | Giao nhiều đợt; ai huỷ đơn | 9, 10 | Khoa |
| 2.4 Sales, Payment | COD | 17 | Khoa |
| Phần 3 | Lần giao trong `order-service`; bật/tắt phân hệ ở Gateway hoặc `identity-service` | 4, 10 | Khang |

Cột Ai lấy theo cách chia ở `report/draft/can-sua-gd1.md` (Khoa phần 2.x, Khang Phần 3).
