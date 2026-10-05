# Ghi chú rà soát logic — Kế hoạch sửa báo cáo theo docs/13

> Tài liệu rà soát và phản hồi cho file `can-sua-theo-docs13.md` (Thành gửi ngày 05/10/2026).
> Người rà soát: Khoa (phụ trách mục 2.1–2.4).
> Mục đích: Thống nhất các điểm logic, xác nhận các thay đổi so với `docs/13-cho-ho-truoc-use-case.md` trước khi cả nhóm tiến hành chỉnh sửa trực tiếp vào repo `Report`.

---

## I. Đánh giá chung

Bản kế hoạch trong `can-sua-theo-docs13.md` được chuẩn bị **rất chi tiết, bám sát từng dòng trong file `.tex` hiện tại** và giải quyết triệt để các khoảng hở nghiệp vụ. Nhóm hoàn toàn có thể bám sát danh sách này để thực hiện.

Đặc biệt, có **4 điểm điều chỉnh tích cực (quay xe)** so với `docs/13` giúp tinh gọn hệ thống và giảm tải rất nhiều khối lượng công việc, cần được toàn đội ngũ xác nhận chính thức.

---

## II. 4 Điểm điều chỉnh tích cực so với `docs/13` cần xác nhận

| # | Hạng mục | Trong `docs/13` | Chốt trong `can-sua-theo-docs13.md` | Ý nghĩa kỹ thuật & Nghiệp vụ |
|---|---|---|---|---|
| **1** | **Q10: Xử lý giao thiếu** | Chọn phương án b: Giao nhiều đợt (*Backorder*). | **Quay về phương án a:** Mỗi đơn chỉ xuất kho 1 lần. Kho nhặt thiếu thì báo thiếu $\rightarrow$ đơn quay về nhánh thiếu hàng để Sale liên hệ khách chọn: chờ đủ hàng, bớt dòng thiếu hoặc huỷ đơn. | **Rất có lợi:** Không phải tách khái niệm "Lần giao / Shipment" khỏi đơn hàng; giữ nguyên quan hệ đơn hàng và phiếu xuất là $1 - 1$; không làm phức tạp hóa `order-service`. |
| **2** | **Q16: Thanh toán nhiều đợt** | Chia nhiều đợt thanh toán cho 1 đơn. | **Bỏ hoàn toàn:** Mỗi đơn thanh toán một lần; đưa "Trả góp, đặt cọc" vào danh mục Ngoài phạm vi. | Tinh giản tối đa `payment-service` và `finance-service`; mỗi đơn chỉ có 1 vòng đời thanh toán trọn vẹn. |
| **3** | **Q2: Đơn "Giao không thành công"** | Chờ quyết (so sánh phương án a và b). | **Chốt phương án a:** "Giao không thành công" là trạng thái cuối. Hàng về kho thì Kho lập Phiếu nhập hoàn để hoàn tồn; đối soát tiền sàn tự nhận diện và gắn nhãn hoàn tiền. | Không phải dựng State Machine đổi trả/hoàn tiền phức tạp; không phải gọi API trả hàng của sàn. |
| **4** | **G1 & G2: Hai câu hỏi mới** | Chưa có trong `docs/13`. | **Nhất trí với đề xuất của Thành:**<br>- **G1:** Cả Admin và Kho đều nhận cảnh báo tồn; hệ thống tự sinh Đơn mua nháp (lấy NCC gần nhất, để trống SL), Kho điền SL $\rightarrow$ gửi CEO duyệt.<br>- **G2:** Tách riêng `Payment Status` (Chờ thu COD $\rightarrow$ Đã thu COD) khỏi `Order Fulfillment Status`. | Giữ State Machine giao hàng chuẩn mực, không bị xáo trộn bởi luồng thu tiền COD. |

---

## III. 6 Điểm lưu ý về Logic cần Note lại cho nhóm

### 1. Thống nhất tên gọi phân hệ: `Purchasing` thay vì `Logistics`
- Trong file của Thành đã dùng thống nhất tên gọi **`Purchasing`** (Mua hàng).
- Tuy nhiên, trong repo `Report` hiện tại vẫn còn sót tên cũ:
  - `giai-phap.tex:111` (Bảng 2.3 Ánh xạ giải pháp): cột phân hệ ghi `Inventory, Logistics, Notification`.
  - `cong-nghe.tex:70` (Bảng 6): `inventory-service` ghi sở hữu `Inventory, Logistics`.
- **Hành động:** 
  - Khoa sửa tiêu đề `\subsubsection{Purchasing}` và sửa chữ `Logistics` $\rightarrow$ `Purchasing` ở Bảng 2.3 trong `giai-phap.tex`.
  - Khang cập nhật `Logistics` $\rightarrow$ `Purchasing` ở Bảng 6 trong `cong-nghe.tex`.

### 2. Làm rõ quyền Bật/tắt phân hệ giữa CEO và Quản trị nền tảng
- Quyết định: CEO là người chọn phân hệ khi đăng ký và bật thêm phân hệ trong Cài đặt công ty.
- Trong `giai-phap.tex:44`, phần mô tả Quản trị nền tảng bản cũ có câu: *"chịu trách nhiệm khởi tạo doanh nghiệp... và kích hoạt các phân hệ"*.
- **Hành động (Khoa):** Sửa dứt điểm câu này ở mục 2.1: *Quản trị nền tảng chỉ quản lý hạ tầng dùng chung, tài khoản công ty và giám sát nhật ký cấp nền tảng; việc cấu hình bật/tắt các phân hệ nghiệp vụ thuộc quyền tự chủ của CEO công ty*.

### 3. Phạm vi áp dụng của COD: Chỉ áp dụng cho đơn ngoài sàn
- **Quy tắc nghiệp vụ:** Phương thức thanh toán COD **chỉ áp dụng cho đơn Hộp thư chung (Chat) và đơn do Sale tạo tay**.
- Đối với đơn từ sàn TMĐT (Shopee, Lazada, TikTok Shop), dù khách mua chọn hình thức COD trên app sàn thì sàn vẫn là bên thu hộ và quyết toán định kỳ về qua báo cáo đối soát. Kế toán/Sale **không** thực hiện thao tác "Xác nhận thu tiền COD" cho đơn sàn.

### 4. Logic State Machine khi đơn COD "Giao không thành công"
- Vòng đời thanh toán đơn COD: `Chờ thu COD` $\rightarrow$ Đơn giao thành công $\rightarrow$ Shipper nộp tiền về $\rightarrow$ Kế toán xác nhận $\rightarrow$ `Đã thu COD` $\rightarrow$ Sinh Phiếu thu.
- **Trường hợp giao thất bại (khách từ chối nhận/bom hàng):** Đơn chuyển sang `Giao không thành công` $\rightarrow$ Kho lập Phiếu nhập hoàn.
- **Ràng buộc:** Lúc này `Payment Status` phải tự động chuyển sang trạng thái **`Huỷ thu COD`** (hoặc Đóng giao dịch thanh toán), **tuyệt đối không sinh phiếu thu**.

### 5. Ràng buộc xuất kho đối với đơn Trả trước vs COD
- Cần ghi nhận rõ điều kiện chuyển trạng thái trong State Machine của `Fulfillment`:
  - **Đơn trả trước:** Điều kiện bắt buộc để chuyển sang `Đã xuất kho` là `payment_status == Đã thanh toán`. Khách chưa thanh toán đủ tiền thì hệ thống chặn không cho tạo phiếu xuất kho.
  - **Đơn COD:** Cho phép xuất kho và chuyển sang `Đang giao` ngay khi `payment_status == Chờ thu COD`.

### 6. Note kỹ thuật cho Khang về quy tắc "Không cho tắt phân hệ đã có dữ liệu"
- Thành đưa ra quy tắc rất hay: *"Trong quá trình dùng, CEO bật thêm được; phân hệ đã có dữ liệu thì không tắt được"*.
- **Note cho Khang (Phần 3):** Backend (tại Gateway hoặc `identity-service`) khi nhận request tắt phân hệ từ CEO cần kiểm tra bảng dữ liệu nghiệp vụ của phân hệ đó thuộc `company_id`. Nếu đã có bản ghi (`count > 0`), hệ thống sẽ từ chối với mã lỗi `409 Conflict: Phân hệ đã phát sinh dữ liệu lịch sử, không thể tắt`.

---

## IV. Phân công triển khai sửa Báo cáo

Sau khi nhóm thống nhất các điểm trên, các thành viên triển khai sửa theo phân công:

- **Thành:**
  - `gioi-thieu.tex`: Mục 1.1 đến 1.11.
  - `giai-phap.tex`: Tiêu chí thành công (mục 2.27 đến 2.29).
- **Khoa:**
  - `giai-phap.tex`:
    - Mục 2.1 đến 2.11 (Nhóm người dùng: thêm Kế toán, sửa CEO, Admin, Sale, Kho).
    - Mục 2.12 (Giải pháp KK-06: đơn mua nháp).
    - Mục 2.13 đến 2.26 (15 phân hệ: đổi Logistics thành Purchasing, cập nhật luồng COD, hủy đơn, xuất kho 1 lần, hóa đơn bán sinh lúc xuất kho).
- **Khang:**
  - `cong-nghe.tex`: Mục 3.1 đến 3.8 (Microservices, đổi tên Purchasing, xác thực, hủy link thanh toán, xử lý khoản thu chưa khớp, kiểm tra dữ liệu khi tắt phân hệ).
