# TikTok Shop

Thuộc MVP từ 03/11/2026 (cùng Lazada). File này ghi cách thử và các dữ kiện đã kiểm trên shop thử. Endpoint chọn theo OAS trong skill `tts-openapi-guide`; khi làm adapter phải soát lại docv2 xem có bản mới hơn.

## 1. App và shop thử

- App Testing (app key `6lpv406mm6n2p`, ghi trong `backend/.env`, không commit secret).
- Shop thử Việt Nam tạo ở Partner Center (Development Shop). Đơn thử tạo và chuyển trạng thái bằng giao diện Partner Center.
- `tts_open_toolkit` (`@tts-open-toolkit/cli`): với VN chỉ `sandbox shop list --region-code 704` chạy được; các lệnh lấy sản phẩm, tạo đơn, chuyển trạng thái trả về dữ liệu không phải JSON (thử 03/11/2026).
- Gọi API bằng API Testing Tool của Partner Center sau khi uỷ quyền app cho shop thử. Uỷ quyền này hết hạn sau 4 giờ. Token không ghi ở đây.

## 2. Kết quả thử (03/11/2026)

Đơn 586945714962334730, 2 SKU.

### 2.1 Tách kiện

- Đơn mới tạo ở `ON_HOLD`. Lúc này `GET /fulfillment/202309/orders/split_attributes` trả lỗi 21001008 "cannot find fulfill_order".
- Sang `AWAITING_SHIPMENT` thì có 1 kiện chung cho cả 2 dòng. `split_attributes` trả `can_split: true`, `must_split_reasons: []`, `order_id`. Tên trường là `must_split_reasons`.
- `POST /fulfillment/202309/orders/{order_id}/split` với `splittable_groups: [{ id: "1", order_line_item_ids: [...] }, { id: "2", ... }]` thành công. `id` của nhóm phải là chuỗi số ("must be convertible to Int64"); gửi `"g1"` bị từ chối.
- Kiện cũ 1217168516373251082 mất, thay bằng 1217168734748574730 và 1217168734748509194; `line_items[].package_id` ở Get Order Detail (`GET /order/202507/orders`) đổi theo. App phát hiện sàn chia lại kiện qua trường này (`25` §8.1).
- TikTok VN chỉ tách theo SKU (Confirm Order Split, "all-units split… SEA"). Adapter khai `splitLevel: 'sku'`.

### 2.2 Hạn trả hàng

- Sau khi giao: `status: DELIVERED`, có `delivery_time` (mốc giao); dòng hàng `package_status: COMPLETED`. Không có trường hạn trả.
- Tài liệu `GET /order/202507/orders`: "`COMPLETED`: The order is completed, and no further returns or refunds are allowed." Vậy đơn sang `COMPLETED` là hết hạn trả. Adapter khai `returnWindow: 'platform_status'` (`21` §18.4, §19).
- `GET /return_refund/202309/orders/{order_id}/aftersale_eligibility` chỉ cho biết người bán được mở yêu cầu gì (REFUND được; RETURN_AND_REFUND bị chặn "not in allowlist"; CANCEL bị chặn sau khi đã gửi), không phải hạn trả của người mua.
- `POST /return_refund/202309/returns/search`: mỗi yêu cầu có `return_id`, `order_id`, `return_status`, `return_type`, `role`, `refund_amount`, `create_time`, `update_time`, `return_line_items`, `return_reason`; không có trường hạn trả.

### 2.3 Huỷ và trả hàng (thử 07/11/2026)

#### API (bản mới nhất trên docv2 ngày 07/11/2026)

OAS trong skill `tts-openapi-guide` chỉ có bản 202309 cho Cancel Order, Search Cancellations, Search Returns và 202512 cho Get Aftersale Eligibility; docv2 đã có bản mới hơn, adapter dùng bản docv2.

| Việc | API |
|---|---|
| Lý do người bán huỷ được | `GET /return_refund/202602/orders/{order_id}/aftersale_eligibility?initiate_aftersale_user=SELLER&request_types=CANCEL`, lấy `available_reason_names` (Cancel Order 202602 ghi rõ lấy lý do ở đây) |
| Người bán huỷ | `POST /return_refund/202602/cancellations` `{ order_id, cancel_reason }` |
| Tìm lần huỷ | `POST /return_refund/202602/cancellations/search` |
| Trả lời khách xin huỷ | `POST /return_refund/202309/cancellations/{cancel_id}/approve`, `.../reject` (`reject_reason` bắt buộc) |
| Lý do từ chối yêu cầu huỷ | `GET /return_refund/202601/decision_eligibility?return_or_cancel_id=&check_decisions=REJECT_REQUEST_CANCEL` → `available_reject_reasons[] { name, text }` |
| Kéo yêu cầu trả | `POST /return_refund/202602/returns/search`, lọc `update_time_ge` (tính cả mốc), `sort_field=update_time`, `page_size` 50, lật `page_token` |

#### Kết quả gọi thật trên shop thử VN (07/11/2026, chỉ đọc)

- Search Returns: 1 yêu cầu (`return_type: REFUND`, `RETURN_OR_REFUND_REQUEST_COMPLETE`, đơn 586932266789143562, `refund_total` "61300" VND). `next_page_token` khác rỗng dù `total_count` = 1; trang sau rỗng với token rỗng. `update_time_ge` lấy cả mốc.
- Search Cancellations: 3 lần huỷ, đều `CANCEL` + `CANCELLATION_REQUEST_COMPLETE`: một do người bán (`seller_cancel_unpaid_reason_out_of_stock`), hai do hệ thống (`system_cancel_order_reason_shipping_timeout`). Có trường `should_replenish_stock`.
- Aftersale Eligibility (người bán, CANCEL): đơn đã giao trả `eligible: false`, 25011050 "seller can't cancel non-cod order after shipped"; đơn đã huỷ trả 25001010 "there are completed reverse order exists". `available_reason_names` có thể trùng tên trong một danh sách.
- Decision Eligibility: trả `decisions[]` theo từng quyết định; với lần huỷ đã xong trả `{}`.
- TikTok VN không huỷ từng món (Cancel Order 202602: chỉ US, UK); adapter chặn khi bên gọi chỉ đưa một phần món.

#### Yêu cầu trả: `return_status` + `return_type` → trạng thái app

Trạng thái app theo `25-vong-doi-ly-tuong.md` §9 và `21-hop-dong-api-fe-be.md` §20 (enum `sales.return_status`). Mã ca theo `kiem-thu/ca-theo-so-do.md` mục D3. `return_type`: `REFUND` → `kind = refund`; `RETURN_AND_REFUND` → `kind = return`; `REPLACEMENT`, `EXCHANGE` → `kind = replacement`, trạng thái null (app chưa có luồng đổi hàng).

| `return_status` (TikTok) | `RETURN_AND_REFUND` | `REFUND` | Ghi chú |
|---|---|---|---|
| `RETURN_OR_REFUND_REQUEST_PENDING` | `requested` | `requested` | Khách mở yêu cầu, chờ người bán |
| `AWAITING_BUYER_RESPONSE` | `requested` | `requested` | Người bán đề nghị hoàn một phần, chờ khách |
| `REFUND_OR_RETURN_REQUEST_REJECT` | `rejected` | `rejected` | D3-02 |
| `AWAITING_BUYER_SHIP` | `awaiting_return` | null | D3-01; từ `rejected` là sàn xử cho khách, D3-04 |
| `BUYER_SHIPPED_ITEM` | `awaiting_return` | null | Hàng đang về; app sang `received` khi kho quét (D3-06) |
| `REJECT_RECEIVE_PACKAGE` | `received` | null | Người bán kiểm hàng về rồi từ chối hoàn tiền: hàng đã ở kho |
| `RETURN_OR_REFUND_REQUEST_SUCCESS` | `received` | `refund_only` | Refund: D3-03; từ `rejected`: D3-05 |
| `RETURN_OR_REFUND_REQUEST_COMPLETE` | `received` | `refund_only` | Đã hoàn tiền cho khách |
| `RETURN_OR_REFUND_REQUEST_CANCEL` | `closed` (`buyer_cancelled`) | `closed` (`buyer_cancelled`) | Khách rút, quá hạn gửi hàng, hoặc sàn đóng; D3-09, D3-10 |
| giá trị khác | null | null | Giữ `rawStatus` để hiện |

Lưu ý cho máy trạng thái (#202):
- Trạng thái app cao nhất từ sàn là `received`; `closed` sau kiểm hàng hoàn (D3-08) do app quyết. Sàn báo `received` (hoặc `SUCCESS`) mà app còn `awaiting_return` nghĩa là hàng được xử lý ngoài app: bật Cần xử lý, không tự nhận hàng (nhận phải qua quét, sinh phiếu kiểm hàng hoàn).
- `REFUND_OR_RETURN_REQUEST_REJECT` → `RETURN_OR_REFUND_REQUEST_CANCEL` (người bán thắng khiếu nại hoặc khách không khiếu nại): máy trạng thái không có `rejected` → `closed`, giữ `rejected`.
- `REJECT_RECEIVE_PACKAGE` → `RETURN_OR_REFUND_REQUEST_SUCCESS` (sàn xử cho khách sau khi người bán từ chối hàng về): app đã `received`, giữ nguyên.
- `arbitration_status = IN_PROGRESS` → `disputeInProgress` (`ReturnRequest.platform.disputeInProgress`, 21 §20.1).
- `role`: `BUYER` → buyer, `SELLER` → seller, `SYSTEM`, `OPERATOR` → platform.
- Tiền: `refund_amount.refund_total` (VND, chuỗi, theo đồng như gọi thật); theo món ở `return_line_items[].refund_amount.refund_total`; món gắn dòng đơn qua `order_line_item_id`.
- Hạn người bán trả lời: `seller_next_action_response[].deadline` sớm nhất (48 giờ theo chính sách, quá hạn sàn tự duyệt).

#### Lần huỷ: `cancel_status` → trạng thái lần huỷ

Huỷ không vào bảng yêu cầu trả (21 §20.1): khách xin huỷ là cờ `cancel_requested` của đơn, người bán huỷ là cờ `cancelling`, đơn sang `cancelled` khi kéo đơn thấy sàn báo huỷ.

| `cancel_status` | Trạng thái | Với đơn |
|---|---|---|
| `CANCELLATION_REQUEST_PENDING` | `pending` | `cancel_type = BUYER_CANCEL`: bật `cancel_requested`; `CANCEL`: `cancelling` |
| `CANCELLATION_REQUEST_SUCCESS`, `CANCELLATION_REQUEST_COMPLETE` | `cancelled` | Sàn đã huỷ |
| `CANCELLATION_REQUEST_CANCEL` (bộ lọc) / `CANCELLATION_REQUEST_CANCELLED` (phản hồi) | `withdrawn` | Khách rút hoặc người bán từ chối: bỏ cờ |

`cancel_type`: `BUYER_CANCEL` khách xin, người bán phải trả lời (sàn tự duyệt nếu quá hạn); `CANCEL` người bán, hệ thống, nhân viên sàn huỷ thẳng. `role`: `BUYER`, `SELLER`, `SYSTEM`, `OPERATOR`.

### 2.4 Kết quả nối và gọi adapter (06–07/11/2026, commerio-backend#285)

- H11: link uỷ quyền của app (`https://services.tiktokshop.com/open/authorize?service_id=…&state=…`) mở được với test seller của Development Shops; TikTok trả về Redirect URL kèm nguyên `state` của app, cùng `app_key`, `code`, `locale`, `shop_region`. Callback giữ kiểm `state` ký. Nút "Authorize app" trong Development Shops không mang `state` của app, nên không dùng đường đó; dự phòng là dán token.
- Redirect URL của app Custom đổi thành `https://116-118-6-7.sslip.io/channel/tiktok/callback` (07/11/2026).
- Token: access hết hạn sau 7 ngày, refresh của app Custom tới năm 2125; `access_token_expire_in`, `refresh_token_expire_in` là mốc Unix tuyệt đối. Làm mới giữ nguyên cipher.
- Đơn thử 587022741397144586 (4 cốc cùng SKU và 1 SKU khác): chi tiết đơn ra 5 dòng, mỗi dòng một đơn vị. Tách 3 nhóm (2 cốc, 2 cốc, 1 hàng) thành công: shop thử VN **cho tách các đơn vị cùng SKU vào nhiều kiện**, trái câu "all-units split… SEA" ở 2.1. Adapter vẫn khai `splitLevel: 'sku'` cho tới khi kiểm trên shop thật.
- Giao kiện (`ship`) xong thì món sang `AWAITING_COLLECTION`, có vận đơn; `update_time` của đơn tăng dù đơn vẫn `AWAITING_SHIPMENT`.
- Đơn `ON_HOLD` có món `display_status: UNKNOWN`: adapter lấy trạng thái đơn.
- Tồn, giá, ẩn hiện, tạo sản phẩm: `quantity: 0` được nhận dù docv2 ghi [1, 99999]; một mã SKU sai làm sàn từ chối cả lời gọi (12052556); tắt hay bật lặp lại trả 12052901 trong `data.errors` dù `code` 0; ẩn, hiện theo **cả sản phẩm**; bật lại vào duyệt rồi `ACTIVATE` sau vài giây. Request_id ghi ở `commerio-backend/src/modules/channel/channel/CLAUDE.md`.

## 3. API dùng cho MVP

| Việc | API |
|---|---|
| Kéo đơn | `POST /order/202309/orders/search`, chi tiết `GET /order/202507/orders` |
| Kiện | `POST /fulfillment/202309/packages/search`, giao `POST /fulfillment/202309/packages/{package_id}/ship` |
| Tách kiện | `GET /fulfillment/202309/orders/split_attributes`, `POST /fulfillment/202309/orders/{order_id}/split` |
| Tồn, giá, ẩn/hiện | `POST /product/202309/products/{product_id}/inventory/update`, `.../prices/update`, `POST /product/202309/products/deactivate`, `.../activate` |
| Huỷ, trả hàng | `GET /return_refund/202602/orders/{order_id}/aftersale_eligibility`, `POST /return_refund/202602/cancellations`, `.../202602/cancellations/search`, `.../202309/cancellations/{cancel_id}/approve\|reject`, `GET /return_refund/202601/decision_eligibility`, `POST /return_refund/202602/returns/search` |
| Quyết toán | `GET /finance/202309/statements`, `GET /finance/202501/statements/{statement_id}/statement_transactions` |

Kéo đơn mỗi 5 phút như Lazada, không dùng webhook (`21` §14.5).

## Nguồn

Truy cập 03/11/2026:
- [TikTok Shop Partner Center docv2](https://partner.tiktokshop.com/docv2)
- [Get Order Detail 202507](https://partner.tiktokshop.com/docv2/page/get-order-detail-202507)
- [Confirm Order Split 202309](https://partner.tiktokshop.com/docv2/page/confirm-order-split-202309)

Truy cập 07/11/2026:
- [Return, refund, and cancel API overview](https://partner.tiktokshop.com/docv2/page/return-refund-and-cancel-api-overview)
- [Cancel reasons](https://partner.tiktokshop.com/docv2/page/cancel-reasons)
- [Get Aftersale Eligibility 202602](https://partner.tiktokshop.com/docv2/page/get-aftersale-eligibility-202602)
- [Cancel Order 202602](https://partner.tiktokshop.com/docv2/page/cancel-order-202602)
- [Search Cancellations 202602](https://partner.tiktokshop.com/docv2/page/search-cancellations-202602)
- [Search Returns 202602](https://partner.tiktokshop.com/docv2/page/search-returns-202602)
- [Approve Cancellation 202309](https://partner.tiktokshop.com/docv2/page/approve-cancellation-202309), [Reject Cancellation 202309](https://partner.tiktokshop.com/docv2/page/reject-cancellation-202309)
- [Get Decision Eligibility 202601](https://partner.tiktokshop.com/docv2/page/get-decision-eligibility-202601)
