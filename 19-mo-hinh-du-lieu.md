# Mô hình dữ liệu (ERD bản nháp)

> Nguồn: `docs/17` (modular monolith, PostgreSQL, 19 module), `docs/03`, `docs/04`, `docs/08`, `docs/12`, `docs/13`, `docs/14` (QT-xx), `report/sections/giai-phap.tex`, `report/sections/cong-nghe.tex`, 53 đặc tả UC trong `report/sections/uc/`. Soạn 13/10/2026 (Thành).
> Bản nháp. Mục 2 là các chỗ nguồn mâu thuẫn hoặc bỏ ngỏ, đã chọn một hướng để vẽ được; người giữ gói xác nhận hoặc sửa (phân công ở `docs/18` mục 3).

## 1. Hình và cách sửa

Thư mục `report/assets/erd/`. Mỗi hình có một file spec `.json`, sinh ra `.drawio` và `.png` bằng:

```
node report/assets/erd/build_erd.mjs report/assets/erd/<tên>.json
```

Sửa ở file `.json`, không sửa tay `.drawio` vì lần chạy sau ghi đè. Cần draw.io Desktop để xuất PNG (máy khác đặt `DRAWIO_CLI`).

| Hình | Module | Số bảng |
|---|---|---|
| `tong-quat` | bảng chính của mọi module, không có cột | 33 |
| `nen-tang` | platform, identity, staff, access, audit, files | 13 |
| `san-pham-gia` | catalog, pricing | 9 |
| `kho-mua-hang` | inventory, purchasing | 11 |
| `ban-hang` | sales, fulfillment | 7 |
| `thanh-toan` | payment | 5 |
| `tai-chinh` | finance | 8 |
| `kenh` | channel, inbox | 10 |
| `tro-ly-bao-cao` | assistant, report | 4 |

`notification` không có bảng (`docs/17`): tiến trình `realtime` đẩy sự kiện, không lưu thông báo.

Quy ước trên hình:
- Ký hiệu chân chim. Bảng viền nét đứt là bảng của module khác, chỉ ghi khoá.
- Mọi bảng nghiệp vụ còn có `company_id` (RLS), `created_at`, `updated_at`; bảng có xử lý xung đột 409 có `version`. Các cột này không vẽ.
- Tên bảng tiếng Anh, `snake_case`, số nhiều. Tiền `numeric(18,2)`.

## 1b. Hai bản DBML cho dbdiagram.io

Nằm ở `Documents/erd/`, sinh bằng `node build_dbml.mjs <Documents>/erd` trong `Report/assets/erd/` từ cùng các file `.json`. Cùng thư mục có script SQL tạo nhanh các bảng (`supabase-core.sql`, `supabase-mo-rong.sql`) để xem dữ liệu:

| File | Nội dung | Bảng |
|---|---|---|
| `commerio-core.dbml` | 10 phân hệ luôn bật (bảng phân hệ trong báo cáo) | 47 |
| `commerio-mo-rong.dbml` | 5 phân hệ tuỳ chọn theo công ty (Purchasing, Channel, Inbox, Assistant, Report), cùng đối soát tiền sàn và hoá đơn nhà cung cấp | 20, cộng 10 bảng chính vẽ rút gọn (màu xám) |

"Tuỳ chọn" là CEO chọn bật cho công ty, vẫn trong phạm vi đồ án.

## 2. Quyết định đã chọn khi vẽ (cần xác nhận)

| # | Chỗ hở | Đã chọn | Lý do | Người xác nhận |
|---|---|---|---|---|
| D1 | Có đặt khoá ngoại thật giữa hai schema không (`docs/17` luật 2 chỉ cấm join) | Không. Tham chiếu chéo module là cột `uuid`, vẽ nét đứt; khoá ngoại chỉ trong một module | Giữ module tách được; giống ý "tham chiếu mờ" ở `docs/03` mục 2 | Cả nhóm |
| D2 | Bảng outbox và chống trùng sự kiện thuộc module nào | `platform.outbox_messages`, `platform.processed_events` dùng chung | `docs/17` không gán; `cong-nghe.tex` nói phần dùng chung ghi outbox | Thành, đã chốt 16/10/2026 |
| D3 | Tài khoản Quản trị nền tảng lưu ở đâu | Cờ `staff.accounts.is_platform_admin` | Ít bảng nhất; tài khoản tạo bằng seed (Q7) | Thành, đã chốt 16/10/2026 |
| D4 | Nhật ký cấp nền tảng | Chung bảng `audit.audit_logs`, `company_id` để trống; chính sách RLS riêng cho dòng này | Báo cáo không đòi bảng nhật ký riêng cho nền tảng | Thành, đã chốt 16/10/2026 |
| D5 | Khoá tài khoản theo công ty hay toàn cục | Theo công ty: `staff.memberships.status` | UC-PI-03, UC-PI-05 khoá "ở công ty" | Thành, đã chốt 16/10/2026 |
| D6 | Tồn là sổ cái hay biến đếm | Cả hai: `stock_moves` là sổ cái, `stock_levels` là số tổng có `CHECK` không âm, khoá dòng khi giữ hàng | `docs/03` mục 1.3 cho phép bảng tổng; `cong-nghe.tex` cần khoá dòng tồn | Khoa |
| D7 | Bảng vị trí kho | Bỏ. `stock_moves.qty_change` mang dấu; nối về dòng phiếu bằng hai khoá ngoại, đúng một khoá có giá trị | QT-13: mỗi công ty một kho | Khoa |
| D8 | Giữ hàng có hạn không | Không có `expires_at`; giữ khi xác nhận đơn | QT-14, `cong-nghe.tex`; giỏ hàng đã bỏ | Khoa |
| D9 | Trừ tồn lúc nhặt (UC-SF-07) hay lúc xuất kho (UC-SF-08) | Lúc xuất kho. **UC-SF-07 cần sửa** | Nhặt hàng chưa rời kho | Khoa |
| D10 | Trạng thái đơn nằm ở `sales` hay `fulfillment` | Cột `status`, `is_short_stock` trên `sales.orders`; lịch sử ở `fulfillment.order_status_history`. Chỉ module fulfillment được đổi cột này | Bớt một bảng 1–1; vẫn giữ một cửa chuyển trạng thái | Khoa |
| D11 | Trả trước hay COD đặt ở đâu | `sales.orders.payment_method`; trạng thái tiền ở `payment.order_payments` | Sale chọn lúc tạo đơn; trạng thái tiền theo QT-34 thuộc payment | Khoa, Khang |
| D12 | Định danh khách trên từng kênh | `sales.customer_identities`, dùng chung cho đơn sàn và hộp thư | Cả nhập đơn sàn lẫn hộp thư cần | Khoa, Khang |
| D13 | Đợt nhận hàng (purchasing) trùng phiếu nhập (inventory) | Bỏ bảng đợt nhận; `stock_receipts.purchase_order_id`, cộng `received_qty` trên dòng đơn mua | Tránh hai bảng cùng một việc | Khoa |
| D14 | Quy tắc SKU theo "loại sản phẩm" hay danh mục | Theo danh mục: `sku_rules.category_id` UQ | UC-CP-02 | Khoa |
| D15 | "Kênh" trong giá theo kênh | Gian hàng: `pricelists.shop_id` | Giá trên mỗi gian hàng sàn có thể khác nhau | Khoa |
| D16 | Danh mục có cây cha–con không | Không, danh mục phẳng | Không nguồn nào yêu cầu cây | Khoa |
| D17 | Trạng thái hoá đơn | `posted`, `reversed` | Hoá đơn tự sinh khi xuất kho (QT-39); trạng thái tiền ở payment | Khang |
| D18 | Phiếu thu trỏ về hoá đơn hay đơn | Về đơn (`receipts.order_id`) | Đơn trả trước được trả trước khi có hoá đơn | Khang |
| D19 | Trạng thái giao dịch cổng | `pending`, `succeeded`, `failed`, `needs_review`; bỏ `authorized`, `refunded` | Hoàn tiền bằng chuyển khoản tay + phiếu chi (Q18, QT-41) | Khang |
| D20 | Chứng từ đảo | Cột `reversal_of_id` (UQ) trên `sales_invoices`, `receipts`, `payment_vouchers`, trỏ chứng từ gốc cùng bảng | Mỗi chứng từ đảo một lần (UC-PF-08) | Khang |
| D21 | Một đơn có mấy mã thanh toán | Nhiều theo thời gian, tối đa một mã `active` (UQ một phần) | UC-PF-01 cho tạo lại mã hết hạn | Khang |
| D22 | Phiếu thu đối soát theo bảng kê hay theo đơn | Theo dòng đã khớp: `receipts.settlement_line_id` UQ | UC-PF-09 bước 6 | Khang |
| D23 | Tên `ChannelAccount` bị dùng cho hai thứ | Gian hàng sàn là `channel.shops`; tài khoản nhắn tin là `inbox.message_channels` | `docs/08` và `docs/12` dùng cùng tên cho hai khái niệm | Khang |
| D24 | Webhook thô lưu chung hay riêng | Mỗi module một bảng: `channel.webhook_events`, `payment.webhook_events` | Mỗi bảng có khoá chống trùng riêng | Khang |
| D25 | Bảng chỉ phục vụ một cột | Gộp vào bảng chính: mật khẩu, Google, cờ đổi mật khẩu vào `staff.accounts`; quy tắc SKU vào `catalog.categories`; địa chỉ vào `sales.customers`; phí sàn vào `settlement_lines.fees` (jsonb); lý do từ chối đơn mua vào `purchase_orders.status_reason` | Rà lại theo báo cáo 13/10/2026 | Cả nhóm, Thành chốt 16/10/2026 |
| D26 | Bảng báo cáo không yêu cầu | Bỏ `password_reset_tokens` (không có quên mật khẩu), `invitations` (thư mời chỉ là email), `stock_sync_logs`, `po_status_history` | Báo cáo chỉ đòi lịch sử trạng thái cho đơn bán | Cả nhóm, Thành chốt 16/10/2026 |
| D27 | Mã giá trị thuộc tính dùng cho SKU (FE P2, 16/10) | Thêm `catalog.attribute_values.code`, mặc định sinh từ giá trị (bỏ dấu, viết hoa, tối đa 6 ký tự), sửa được | Tránh hai giá trị trùng mã sau khi cắt, vd `Xanh navy` và `Xanh nhạt` |
| D28 | Phiếu xuất lập tay (FE K4, 16/10) | `inventory.stock_issues.kind` (`manual`, `order`); thêm `note`, `created_by` cho phiếu nhập và phiếu xuất | Xuất hàng hỏng, mất, kiểm kê lệch; phiếu tay bắt buộc ghi lý do |
| D29 | Bảng giá theo gian hàng (FE G3, 16/10) | `pricing.pricelists.shop_id` unique | Mỗi gian hàng tối đa một bảng giá |
| D30 | Khoá lạc quan (FE C3, 16/10) | Giữ quy ước sẵn có: bảng sửa được có `version`, không vẽ; API gửi `version`, lệch trả 409 `version_conflict` | Hợp đồng API ở `Documents/21` |

## 3. Chỗ chưa vẽ được, cần nguồn

- **Danh mục quyền** (`access.permissions`): mới có hai ví dụ, chưa có danh sách đầy đủ cho CEO, Admin, Sale.
- **Thông tin đăng ký công ty**: ngoài tên và mã số thuế, chưa có trường nào; chưa có ràng buộc duy nhất.
- **Bảng báo cáo**: chỉ `daily_channel_summary` theo công thức lãi QT-45; báo cáo vận hành (đơn, kho, giao, mua) chưa có cột.
- **Thông báo không lưu**: người dùng offline lúc phát sự kiện sẽ không thấy. Nếu cần chuông thông báo có lịch sử thì thêm `notification.notifications`.
- **Hội thoại không có trạng thái mở/đóng**; ghi chú gắn vào hội thoại, không gắn vào khách như Pancake.

## 4. Đặc tả UC lệch với ERD, cần sửa

Phát hiện khi đối chiếu, chưa sửa:

- UC-SF-03, UC-SF-04, UC-SF-05, UC-SF-07 dùng tên trạng thái khác QT-25 ("Mới tạo", "Chờ lấy hàng", "Chờ giao cho đơn vị vận chuyển", "Chờ đủ hàng").
- UC-SF-03 để Sale xác nhận đơn sàn, trái QT-23.
- UC-SF-05 cho chia đơn, trái QT-28.
- UC-SF-07 trừ tồn lúc nhặt hàng (xem D9).
- UC-SF-06 giao Admin hoàn tiền, trái QT-08, QT-41.
- UC-PI-02 bước 6 còn chữ "Gateway" (đã bỏ theo `docs/17`).
- Mã UC gói PF trong báo cáo đã đánh lại, lệch `docs/14` mục 3.9.
