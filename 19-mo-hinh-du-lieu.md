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
| D6 | Tồn là sổ cái hay biến đếm | Cả hai: `stock_moves` là sổ cái, `stock_levels` là số tổng có `CHECK` không âm, khoá dòng khi giữ hàng | `docs/03` mục 1.3 cho phép bảng tổng; `cong-nghe.tex` cần khoá dòng tồn | Khoa, đã chốt 17/10/2026 |
| D7 | Bảng vị trí kho | Bỏ. `stock_moves.qty_change` mang dấu; nối về dòng phiếu bằng hai khoá ngoại, đúng một khoá có giá trị | QT-13: mỗi công ty một kho | Khoa, đã chốt 17/10/2026 |
| D8 | Giữ hàng có hạn không | Không có `expires_at`; giữ khi xác nhận đơn | QT-14, `cong-nghe.tex`; giỏ hàng đã bỏ | Khoa, đã chốt 17/10/2026 |
| D9 | Trừ tồn lúc nhặt (UC-SF-07) hay lúc xuất kho (UC-SF-08) | Lúc xuất kho: phiếu xuất giảm cả `on_hand` lẫn `reserved`. **UC-SF-07 cần sửa** (mục 4) | Nhặt hàng chưa rời kho | Khoa, đã chốt 17/10/2026 |
| D10 | Trạng thái đơn nằm ở `sales` hay `fulfillment` | Cột `status`, `is_short_stock` trên `sales.orders`; lịch sử ở `fulfillment.order_status_history`. Chỉ module fulfillment được đổi cột này | Bớt một bảng 1–1; vẫn giữ một cửa chuyển trạng thái | Khoa, đã chốt 17/10/2026 |
| D11 | Trả trước hay COD đặt ở đâu | `sales.orders.payment_method`; trạng thái tiền ở `payment.order_payments`. Đơn sàn để trống, đơn hộp thư và đơn tạo tay bắt buộc có (CHECK) | Sale chọn lúc tạo đơn; trạng thái tiền theo QT-34 thuộc payment | Khoa, đã chốt 17/10/2026; chờ Khang |
| D12 | Định danh khách trên từng kênh | `sales.customer_identities`, dùng chung cho đơn sàn và hộp thư. Duy nhất theo (`channel_kind`, `external_user_id`) trong công ty, không theo riêng `external_user_id` | Cả nhập đơn sàn lẫn hộp thư cần | Khoa, đã chốt 17/10/2026; chờ Khang |
| D13 | Đợt nhận hàng (purchasing) trùng phiếu nhập (inventory) | Bỏ bảng đợt nhận; `stock_receipts.purchase_order_id`, cộng `received_qty` trên dòng đơn mua | Tránh hai bảng cùng một việc | Khoa, đã chốt 17/10/2026 |
| D14 | Quy tắc SKU theo "loại sản phẩm" hay danh mục | Theo danh mục: `categories.sku_pattern`, `sku_next_seq` (gộp theo D25). Lấy số thứ tự phải khoá dòng danh mục (`select ... for update`) để hai người tạo cùng lúc không trùng SKU | UC-CP-02 | Khoa, đã chốt 17/10/2026 |
| D15 | "Kênh" trong giá theo kênh | Gian hàng: `pricelists.shop_id` (D29). Bảng giá `channel` bắt buộc có gian hàng, `standard` thì không (CHECK); mỗi công ty đúng một bảng giá `standard` | Giá trên mỗi gian hàng sàn có thể khác nhau | Khoa, đã chốt 17/10/2026 |
| D16 | Danh mục có cây cha–con không | Không, danh mục phẳng | Không nguồn nào yêu cầu cây | Khoa, đã chốt 17/10/2026 |
| D17 | Trạng thái hoá đơn | `posted`, `reversed` | Hoá đơn tự sinh khi xuất kho (QT-39); trạng thái tiền ở payment | Khang |
| D18 | Phiếu thu trỏ về hoá đơn hay đơn | Về đơn (`receipts.order_id`) | Đơn trả trước được trả trước khi có hoá đơn | Khang |
| D19 | Trạng thái giao dịch cổng | `pending`, `succeeded`, `failed`, `needs_review`; bỏ `authorized`, `refunded` | Hoàn tiền bằng chuyển khoản tay + phiếu chi (Q18, QT-41) | Khang |
| D20 | Chứng từ đảo | Cột `reversal_of_id` (UQ) trên `sales_invoices`, `receipts`, `payment_vouchers`, trỏ chứng từ gốc cùng bảng | Mỗi chứng từ đảo một lần (UC-PF-08) | Khang |
| D21 | Một đơn có mấy mã thanh toán | Nhiều theo thời gian, tối đa một mã `active` (UQ một phần) | UC-PF-01 cho tạo lại mã hết hạn | Khang |
| D22 | Phiếu thu đối soát theo bảng kê hay theo đơn | Theo dòng đã khớp: `receipts.settlement_line_id` UQ | UC-PF-09 bước 6 | Khang |
| D23 | Tên `ChannelAccount` bị dùng cho hai thứ | Gian hàng sàn là `channel.shops`; tài khoản nhắn tin là `inbox.message_channels` | `docs/08` và `docs/12` dùng cùng tên cho hai khái niệm | Khang |
| D24 | Webhook thô lưu chung hay riêng | Mỗi module một bảng: `channel.webhook_events`, `payment.webhook_events` | Mỗi bảng có khoá chống trùng riêng | Khang |
| D25 | Bảng chỉ phục vụ một cột | Gộp vào bảng chính: mật khẩu, Google, cờ đổi mật khẩu vào `staff.accounts`; quy tắc SKU vào `catalog.categories`; địa chỉ vào `sales.customers`; phí sàn vào `settlement_lines.fees` (jsonb); lý do từ chối đơn mua vào `purchase_orders.status_reason` | Rà lại theo báo cáo 13/10/2026 | Cả nhóm, Thành chốt 16/10/2026 |
| D26 | Bảng báo cáo không yêu cầu | Bỏ `password_reset_tokens` (không có quên mật khẩu), ~~`invitations` (thư mời chỉ là email)~~, `stock_sync_logs`, `po_status_history`. Sửa 21/10/2026 (#7): `invitations` khôi phục dưới dạng `staff.invitations` (D39) | Báo cáo chỉ đòi lịch sử trạng thái cho đơn bán | Cả nhóm, Thành chốt 16/10/2026; sửa 21/10, Thành chốt 21/10/2026 |
| D27 | Mã giá trị thuộc tính dùng cho SKU (FE P2, 16/10) | Thêm `catalog.attribute_values.code`, mặc định sinh từ giá trị (bỏ dấu, viết hoa, tối đa 6 ký tự), sửa được | Tránh hai giá trị trùng mã sau khi cắt, vd `Xanh navy` và `Xanh nhạt` |
| D28 | Phiếu xuất lập tay (FE K4, 16/10) | `inventory.stock_issues.kind` (`manual`, `order`); thêm `note`, `created_by` cho phiếu nhập và phiếu xuất | Xuất hàng hỏng, mất, kiểm kê lệch; phiếu tay bắt buộc ghi lý do |
| D29 | Bảng giá theo gian hàng (FE G3, 16/10) | `pricing.pricelists.shop_id` unique | Mỗi gian hàng tối đa một bảng giá |
| D30 | Khoá lạc quan (FE C3, 16/10) | Giữ quy ước sẵn có: bảng sửa được có `version`, không vẽ; API gửi `version`, lệch trả 409 `version_conflict` | Hợp đồng API ở `Documents/21` |
| D31 | Đơn mua nháp tự sinh khi tồn dưới ngưỡng (QT-20, soát S2 17/10) | `purchase_order_lines.ordered_qty`, `unit_price` và `purchase_orders.supplier_id` được để trống khi đơn còn `draft`. Gửi duyệt thì bắt buộc đủ: kiểm ở tầng ứng dụng, riêng `supplier_id` có CHECK theo `status` | QT-20 để trống số lượng; biến thể chưa nhập lần nào thì không có nhà cung cấp để điền sẵn | Khoa, đã chốt 17/10/2026 |
| D32 | Chống trùng đơn sàn (soát S2) | UQ `sales.orders` (`shop_id`, `external_order_id`); đơn sàn bắt buộc có hai cột này (CHECK) | Webhook gửi lặp không tạo đơn đôi (`docs/16` #4) | Khoa, đã chốt 17/10/2026 |
| D33 | Một biến thể hai giá trong một bảng giá (soát S2) | UQ `pricelist_items` (`pricelist_id`, `variant_id`) | Giá bán phải xác định duy nhất | Khoa, đã chốt 17/10/2026 |
| D34 | Phiếu kho khớp với loại phiếu (soát S2) | CHECK: phiếu nhập `purchase` ⇔ có `purchase_order_id`, `delivery_return` ⇔ có `order_id`, `manual` không có cả hai; phiếu xuất `order` ⇔ có `order_id` | Chặn phiếu nhập hoàn không trỏ về đơn | Khoa, đã chốt 17/10/2026 |
| D35 | Huỷ phiếu xuất của đơn rồi lập lại (soát S2) | Bỏ UQ `stock_issues.order_id`, thay bằng UQ một phần `where status <> 'cancelled'`. Phiếu nhập hoàn cũng tối đa một phiếu chưa huỷ mỗi đơn (QT-31) | UQ cả phiếu đã huỷ thì đơn không bao giờ xuất lại được | Khoa, đã chốt 17/10/2026 |
| D36 | Mã giá trị thuộc tính trùng (soát S2, bổ sung D27) | UQ `attribute_values` (`attribute_id`, `value`) và (`attribute_id`, `code`) | D27 thêm `code` để tránh trùng nhưng chưa có ràng buộc | Khoa, đã chốt 17/10/2026 |
| D37 | Ai lập đơn mua (soát S2) | Thêm `purchase_orders.created_by` | QT-19: chỉ người lập được huỷ đơn chưa duyệt | Khoa, đã chốt 17/10/2026 |
| D38 | Tồn sau mỗi biến động (soát S2, FE `StockMove.onHandAfter`) | Thêm `stock_moves.on_hand_after`, ghi lúc tạo dòng (bảng chỉ thêm). Người thực hiện lấy từ `posted_by` của phiếu, không thêm cột; giữ hàng UQ (`order_id`, `variant_id`) | Thẻ kho cần tồn sau từng dòng; tính lại bằng window function chậm khi sổ cái dài | Khoa, đã chốt 17/10/2026 |
| D39 | Mời nhân viên bằng link một lần, chờ Admin duyệt (#7, spec 2026-10-21) | Bảng `staff.invitations`: `id` (cũng là `jti` của token link), `company_id` (RLS `company_isolation`, có `WITH CHECK`; `commerio_app` không có quyền DELETE), `role_ids uuid[]` (≥ 1 phần tử), `created_by`, `expires_at` (tạo + 72 giờ), `status` (`open`, `claimed`, `pending`, `approved`, `rejected`), `email`, `full_name`, `account_id` (tài khoản đã có, hoặc tài khoản tạo lúc duyệt), `password_hash` (chỉ khi email mới), `otp_hash`, `otp_expires_at`, `otp_attempts` (0–5), `otp_send_count` (0–5), `otp_requested_at`, `submitted_at`, `decided_by`, `decided_at`, `version`, `created_at`, `updated_at`. CHECK theo trạng thái: có email, họ tên khi khác `open`; `pending` có đúng một trong `password_hash`, `account_id`; `approved` có `account_id`, người duyệt, giờ duyệt; `approved`, `rejected` đã xoá `password_hash`, `otp_hash`. UQ một phần (`company_id`, `email`) `where status = 'pending'`. Index (`company_id`, `status`, `submitted_at desc`, `id`) cho hàng đợi | Link không gắn email nên phải lưu lời mời để dùng một lần, giữ OTP, giữ yêu cầu chờ duyệt. Tài khoản chỉ tạo khi duyệt: từ chối không để lại tài khoản thừa, mà `commerio_app` không xoá được `staff.accounts` (migration 0017). OTP chỉ lưu bản băm `sha256(mã + ':' + id)` | Khang đề xuất, Thành chốt 21/10/2026 |
| D40 | Xác thực hai lớp TOTP (#7 [D]) | `staff.accounts` thêm `totp_secret_enc bytea`, `totp_enabled_at`, `totp_last_step bigint` (chặn dùng lại một mã), `recovery_code_hashes text[]` (mặc định rỗng); CHECK đã bật thì phải có secret. `staff.invitations` thêm `totp_secret_enc`, `totp_confirmed_at`, `recovery_code_hashes`; duyệt xong chép sang tài khoản rồi xoá khỏi lời mời. Secret mã hoá AES-256-GCM bằng khoá riêng (`TOTP_ENCRYPTION_KEY`), AAD gắn id dòng; 2 mã khôi phục, chỉ lưu băm. Ghi cột của `staff.accounts` bằng role chủ bảng, ngoài `withCompany` (migration 0017) | Lộ DB không lộ secret; tài khoản dùng chung nhiều công ty nên 2FA nằm ở tài khoản, không ở membership | Khang đề xuất, Thành chốt 21/10/2026 |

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
- UC-SF-07 trừ tồn lúc nhặt hàng (xem D9). Postcondition phải sửa: nhặt và đóng gói không đổi tồn; `on_hand`, `reserved` chỉ giảm ở UC-SF-08 bước 9.
- UC-SF-06 giao Admin hoàn tiền, trái QT-08, QT-41.
- UC-PI-02 bước 6 còn chữ "Gateway" (đã bỏ theo `docs/17`).
- Mã UC gói PF trong báo cáo đã đánh lại, lệch `docs/14` mục 3.9.
