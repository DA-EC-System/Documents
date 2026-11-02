# Ma trận vai trò × quyền

> File sinh tự động bằng `sinh-ca-kiem-thu.ts` từ `BUILTIN_ROLES` của backend. Không sửa tay. Cách kiểm ở `26-ke-hoach-kiem-thu.md` §4.

53 quyền, 4 vai trò có sẵn (CEO, Admin, Sale, Kho; không có vai trò Mua hàng, chốt 02/11/2026). Ô trống: gọi API cần quyền đó phải nhận 403 `forbidden`, nút tương ứng không hiện.

> Bản đích sửa tay ngày 02/11/2026 theo `25-vong-doi-ly-tuong.md` mục 11: backend sửa `BUILTIN_ROLES` (bỏ vai trò Mua hàng, thêm `purchasing.request.manage` và `purchasing.return.manage` cho Kho, thêm `platform.job.manage` cho CEO và Admin) rồi chạy lại `sinh-ca-kiem-thu.ts`; bản sinh lại phải trùng bảng này.

| Phân hệ | Quyền | Việc | CEO | Admin | Sale | Kho |
|---|---|---|:-:|:-:|:-:|:-:|
| platform | `platform.module.manage` | Bật, tắt phân hệ | ✓ |  |  |  |
|  | `platform.audit.view` | Xem nhật ký thao tác | ✓ | ✓ |  |  |
|  | `platform.job.manage` | Xem, chạy lại việc nền lỗi (`21` mục 14.5) | ✓ | ✓ |  |  |
| identity | `identity.account.view` | Xem tài khoản nhân viên | ✓ | ✓ |  |  |
|  | `identity.account.manage` | Thêm nhân viên, gán vai trò, khoá tài khoản | ✓ | ✓ |  |  |
|  | `identity.role.view` | Xem vai trò | ✓ | ✓ |  |  |
|  | `identity.role.manage` | Tạo, sửa, xoá vai trò tuỳ biến | ✓ | ✓ |  |  |
| catalog | `catalog.product.view` | Xem, tra cứu sản phẩm | ✓ | ✓ | ✓ | ✓ |
|  | `catalog.product.manage` | Thêm, sửa sản phẩm và biến thể | ✓ | ✓ |  |  |
|  | `catalog.category.manage` | Danh mục, thuộc tính, quy tắc SKU | ✓ | ✓ |  |  |
| pricing | `pricing.pricelist.view` | Xem bảng giá | ✓ | ✓ | ✓ |  |
|  | `pricing.pricelist.manage` | Tạo bảng giá, sửa giá | ✓ | ✓ |  |  |
| inventory | `inventory.stock.view` | Xem tồn kho | ✓ | ✓ |  | ✓ |
|  | `inventory.receipt.create` | Lập phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý), kiểm hàng về | ✓ |  |  | ✓ |
|  | `inventory.document.approve` | Duyệt, từ chối phiếu kho | ✓ |  |  |  |
|  | `inventory.reorder.manage` | Đặt ngưỡng tồn | ✓ | ✓ |  |  |
|  | `inventory.cost.view` | Xem giá vốn, giá trị tồn | ✓ |  |  |  |
| purchasing | `purchasing.request.manage` | Nhà cung cấp; lập, gửi, rút đề nghị nhập; đặt NCC; ghi kết quả giao thiếu | ✓ |  |  | ✓ |
|  | `purchasing.request.approve` | Duyệt, trả về, từ chối, đóng thiếu, huỷ đề nghị nhập; duyệt, huỷ phiếu trả NCC | ✓ |  |  |  |
|  | `purchasing.receipt.manage` | Lập, kiểm đếm, ghi sổ, huỷ phiếu nhận | ✓ |  |  | ✓ |
|  | `purchasing.return.manage` | Lập, gửi duyệt phiếu trả NCC; ghi kết quả từ NCC | ✓ |  |  | ✓ |
| sales | `sales.customer.view` | Xem hồ sơ khách hàng | ✓ | ✓ | ✓ |  |
|  | `sales.order.view` | Xem, theo dõi đơn, xem đơn theo kênh | ✓ | ✓ | ✓ |  |
|  | `sales.order.create` | Tạo, xác nhận đơn; xử lý đơn không đủ hàng | ✓ | ✓ | ✓ |  |
|  | `sales.order.cancel` | Huỷ đơn | ✓ | ✓ | ✓ |  |
|  | `sales.return.view` | Xem yêu cầu trả hàng | ✓ | ✓ | ✓ | ✓ |
|  | `sales.return.process` | Lập, chấp nhận, từ chối yêu cầu trả hàng | ✓ | ✓ | ✓ |  |
| fulfillment | `fulfillment.order.process` | Đóng gói, bàn giao kiện, nhận hàng hoàn, báo thất lạc | ✓ |  |  | ✓ |
|  | `fulfillment.delivery.update` | Cập nhật trạng thái giao | ✓ |  | ✓ | ✓ |
|  | `fulfillment.handover.revert` | Đảo bàn giao kiện | ✓ |  |  |  |
| payment | `payment.link.create` | Tạo, gửi mã QR hoặc link thanh toán | ✓ | ✓ | ✓ |  |
|  | `payment.transaction.view` | Xem giao dịch thanh toán | ✓ |  |  |  |
|  | `payment.gateway.manage` | Cấu hình khoá cổng thanh toán | ✓ | ✓ |  |  |
| finance | `finance.invoice.view` | Xem hoá đơn, phiếu thu, phiếu chi, sổ quỹ, kết quả đối soát | ✓ |  |  |  |
|  | `finance.voucher.create` | Xác nhận COD, lập phiếu chi, hoàn tiền, xử lý khoản thu chưa khớp, ghi hoá đơn nhà cung cấp | ✓ |  |  |  |
|  | `finance.reversal.create` | Lập chứng từ đảo | ✓ |  |  |  |
|  | `finance.config.manage` | Soạn, chạy thử phiên bản cấu hình phí, thuế, ngưỡng lệch | ✓ | ✓ |  |  |
|  | `finance.config.approve` | Duyệt, từ chối phiên bản cấu hình | ✓ |  |  |  |
|  | `finance.settlement.resolve` | Chốt lệch quyết toán trong ngưỡng | ✓ | ✓ |  |  |
|  | `finance.settlement.approve` | Duyệt chốt lệch quyết toán vượt ngưỡng | ✓ |  |  |  |
| channel | `channel.shop.view` | Xem gian hàng | ✓ | ✓ | ✓ |  |
|  | `channel.shop.connect` | Kết nối gian hàng | ✓ | ✓ |  |  |
|  | `channel.shop.update` | Sửa gian hàng | ✓ | ✓ |  |  |
|  | `channel.shop.disconnect` | Ngắt gian hàng | ✓ | ✓ |  |  |
|  | `channel.shop.sync` | Đồng bộ gian hàng | ✓ | ✓ |  |  |
|  | `channel.listing.manage` | Ghép SKU, đẩy sản phẩm và giá lên sàn | ✓ | ✓ |  |  |
| inbox | `inbox.conversation.view` | Xem hội thoại | ✓ | ✓ | ✓ |  |
|  | `inbox.conversation.reply` | Trả lời khách, tạo đơn từ hội thoại | ✓ | ✓ | ✓ |  |
|  | `inbox.conversation.assign` | Phân công hội thoại | ✓ | ✓ |  |  |
| assistant | `assistant.chat.use` | Hỏi trợ lý AI (chỉ trả số liệu người hỏi có quyền xem) | ✓ | ✓ | ✓ | ✓ |
|  | `assistant.document.manage` | Quản lý tài liệu nội bộ | ✓ | ✓ |  |  |
| report | `report.dashboard.view` | Xem báo cáo | ✓ | ✓ |  |  |
|  | `report.dashboard.export` | Xuất báo cáo ra tệp | ✓ | ✓ |  |  |
| | | **Số quyền** | **53** | **36** | **14** | **10** |
