# Ma trận vai trò × quyền

> File sinh tự động bằng `sinh-ca-kiem-thu.ts` từ `BUILTIN_ROLES` của backend. Không sửa tay. Cách kiểm ở `26-ke-hoach-kiem-thu.md` §4.

51 quyền, 4 vai trò có sẵn. Ô trống: gọi API cần quyền đó phải nhận 403 `forbidden`, nút tương ứng không hiện.

| Phân hệ | Quyền | Việc | CEO | Admin | Sale | Kho |
|---|---|---|:-:|:-:|:-:|:-:|
| platform | `platform.module.manage` | Bật, tắt tính năng | ✓ |  |  |  |
|  | `platform.audit.view` | Xem nhật ký thao tác | ✓ | ✓ |  |  |
|  | `platform.job.manage` | Xem, chạy lại tác vụ lỗi | ✓ | ✓ |  |  |
|  | `platform.company.manage` | Xem, sửa hồ sơ công ty | ✓ | ✓ |  |  |
| identity | `identity.account.view` | Xem danh sách nhân viên | ✓ | ✓ |  |  |
|  | `identity.account.manage` | Mời nhân viên, gán vai trò, khoá tài khoản | ✓ | ✓ |  |  |
|  | `identity.role.view` | Xem vai trò | ✓ | ✓ |  |  |
|  | `identity.role.manage` | Tạo, sửa, xoá vai trò tự tạo | ✓ | ✓ |  |  |
| catalog | `catalog.product.view` | Xem, tra cứu sản phẩm | ✓ | ✓ | ✓ | ✓ |
|  | `catalog.product.manage` | Thêm, sửa sản phẩm và variant | ✓ | ✓ |  |  |
|  | `catalog.group.manage` | Nhóm hàng, thuộc tính, cài đặt sản phẩm (quy tắc SKU, gợi ý) | ✓ | ✓ |  |  |
| pricing | `pricing.pricelist.view` | Xem bảng giá | ✓ | ✓ | ✓ |  |
|  | `pricing.pricelist.manage` | Tạo bảng giá, sửa giá | ✓ | ✓ |  |  |
| inventory | `inventory.stock.view` | Xem tồn kho | ✓ | ✓ |  | ✓ |
|  | `inventory.receipt.create` | Lập phiếu kho (kiểm kho, xuất huỷ, chuyển hàng lỗi/chờ kiểm), kiểm hàng hoàn | ✓ |  |  | ✓ |
|  | `inventory.document.approve` | Duyệt, từ chối phiếu kho | ✓ |  |  |  |
|  | `inventory.reorder.manage` | Đặt tồn tối thiểu | ✓ | ✓ |  |  |
|  | `inventory.cost.view` | Xem giá vốn, giá trị tồn | ✓ |  |  | ✓ |
| purchasing | `purchasing.request.manage` | Quản lý NCC; lập, gửi, rút đề nghị nhập hàng; chốt đặt với NCC; ghi nhận NCC giao thiếu | ✓ |  |  | ✓ |
|  | `purchasing.request.approve` | Duyệt, yêu cầu sửa, từ chối, đóng đề nghị thiếu hàng, huỷ đề nghị nhập hàng; duyệt, huỷ phiếu trả hàng NCC | ✓ |  |  |  |
|  | `purchasing.receipt.manage` | Lập, kiểm đếm, nhập kho, huỷ phiếu nhập kho | ✓ |  |  | ✓ |
|  | `purchasing.return.manage` | Lập, gửi duyệt phiếu trả hàng NCC; ghi nhận NCC hoàn tiền, đổi hàng | ✓ |  |  | ✓ |
| sales | `sales.customer.view` | Xem hồ sơ khách hàng | ✓ | ✓ | ✓ |  |
|  | `sales.order.view` | Xem, theo dõi đơn, xem đơn theo kênh | ✓ | ✓ | ✓ |  |
|  | `sales.order.create` | Tạo, xác nhận đơn; xử lý đơn không đủ hàng | ✓ | ✓ | ✓ |  |
|  | `sales.order.cancel` | Huỷ đơn | ✓ | ✓ | ✓ |  |
|  | `sales.return.view` | Xem trả hàng/hoàn tiền | ✓ | ✓ | ✓ | ✓ |
|  | `sales.return.process` | Lập, chấp nhận, từ chối trả hàng/hoàn tiền | ✓ | ✓ | ✓ |  |
| fulfillment | `fulfillment.order.process` | Đóng gói, tách kiện, sẵn sàng giao, bàn giao kiện, nhận hàng hoàn, báo thất lạc | ✓ |  |  | ✓ |
|  | `fulfillment.delivery.update` | Cập nhật giao hàng đơn shop tự giao | ✓ |  |  | ✓ |
|  | `fulfillment.handover.revert` | Huỷ bàn giao kiện | ✓ |  |  |  |
| finance | `finance.invoice.view` | Xem sổ giao dịch, trạng thái thanh toán, đối soát công nợ sàn, cấu hình phí và thuế | ✓ |  |  |  |
|  | `finance.voucher.create` | Nhập sao kê của sàn từ file (môi trường thử) | ✓ |  |  |  |
|  | `finance.config.manage` | Soạn, tính thử cấu hình phí sàn, thuế, ngưỡng chênh lệch đối soát | ✓ | ✓ |  |  |
|  | `finance.config.approve` | Duyệt, từ chối cấu hình phí sàn, thuế, ngưỡng chênh lệch đối soát | ✓ |  |  |  |
|  | `finance.settlement.resolve` | Xử lý chênh lệch đối soát trong hạn mức tự xử lý | ✓ | ✓ |  |  |
|  | `finance.settlement.approve` | Duyệt xử lý chênh lệch đối soát vượt hạn mức tự xử lý | ✓ |  |  |  |
| channel | `channel.shop.view` | Xem gian hàng | ✓ | ✓ | ✓ |  |
|  | `channel.shop.connect` | Kết nối gian hàng | ✓ | ✓ |  |  |
|  | `channel.shop.update` | Sửa gian hàng | ✓ | ✓ |  |  |
|  | `channel.shop.disconnect` | Ngắt kết nối gian hàng | ✓ | ✓ |  |  |
|  | `channel.shop.sync` | Đồng bộ gian hàng | ✓ | ✓ |  |  |
|  | `channel.listing.manage` | Đăng bán, gỡ listing; đồng bộ giá, tồn lên sàn | ✓ | ✓ |  |  |
|  | `channel.listing.match` | Liên kết SKU sàn với variant | ✓ | ✓ | ✓ |  |
| inbox | `inbox.conversation.view` | Xem hội thoại | ✓ | ✓ | ✓ |  |
|  | `inbox.conversation.reply` | Trả lời khách, tạo đơn từ hội thoại | ✓ | ✓ | ✓ |  |
|  | `inbox.conversation.assign` | Phân công hội thoại | ✓ | ✓ |  |  |
| assistant | `assistant.chat.use` | Hỏi trợ lý AI (chỉ trả số liệu người hỏi có quyền xem) | ✓ | ✓ | ✓ | ✓ |
|  | `assistant.document.manage` | Quản lý tài liệu cho trợ lý AI | ✓ | ✓ |  |  |
| report | `report.dashboard.view` | Xem báo cáo | ✓ | ✓ |  |  |
|  | `report.dashboard.export` | Xuất file báo cáo | ✓ | ✓ |  |  |
| | | **Số quyền** | **51** | **36** | **13** | **11** |
