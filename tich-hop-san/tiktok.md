# TikTok Shop

Thuộc MVP từ 03/11/2026 (cùng Lazada). File này ghi cách thử và các dữ kiện đã kiểm trên shop thử. Endpoint chọn theo OAS trong skill `tts-openapi-guide`; khi làm adapter phải soát lại docv2 xem có bản mới hơn.

## 1. App và shop thử

- App Testing (app key `6lpv406mm6n2p`, ghi trong `backend/.env`, không commit secret).
- Shop thử Việt Nam tạo ở Partner Center (Development Shop). Đơn thử tạo và chuyển trạng thái bằng giao diện Partner Center.
- Thao tác của khách trên shop thử loại Core Function làm ở Buyer View, trên web, không cần app TikTok: Development Kits → Development Shops → Test functions → Customer view. Buyer View cho khách xin huỷ (đơn On Hold, Awaiting Shipment), mở yêu cầu trả hoặc hoàn tiền (Awaiting Collection, In Transit, Delivered) và gửi hàng trả (Return package, chọn Virtual Return shipping, tự nhập mã vận đơn). Nguồn: [Seller Center development shops](https://partner.tiktokshop.com/docv2/page/seller-center-development-shops), mục "Test cancellations, returns, and fulfillment" (đọc 20/11/2026). Nút gửi hàng trả không có trong tài liệu, thấy trên giao diện ngày 20/11/2026.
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
- Gọi thật 19/11/2026 (`npm run smoke:tiktok -- orders 1`, request_id `202611190418006BC7E952AF7AC30C913D`): đơn 586945714962334730 giao 2026-11-03T09:16Z (`delivery_time`), đang `COMPLETED`, `update_time` 2026-11-18T17:31:25Z (sau mốc giao 15 ngày). Đơn sang `COMPLETED` thì `update_time` tăng, nên lượt kéo theo `update_time` thấy. Adapter báo `returnWindowEndedAt = update_time` khi đơn `COMPLETED` hoặc `CANCELLED` (commerio-backend#236 PR 2).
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
| Đồng ý trả hàng, hoàn tiền | `POST /return_refund/202309/returns/{return_id}/approve` `{ decision }`: `APPROVE_RETURN` (đồng ý trả hàng; kèm `buyer_keep_item: true` là hoàn tiền cho khách giữ hàng), `APPROVE_REFUND` (yêu cầu chỉ hoàn tiền) |
| Đồng ý hoàn tiền sau kiểm hàng | Như trên, `decision = APPROVE_RECEIVED_PACKAGE`. Theo docv2 nghĩa là người bán đã kiểm hàng xong và **đồng ý hoàn tiền**: app gửi sau khi phiếu kiểm hàng hoàn ghi sổ, không lúc quét; phiếu có khiếu nại thì không gửi (commerio-backend#392) |
| Từ chối | `POST /return_refund/202606/returns/{return_id}/reject` `{ decision, reject_reason, comment, images? }`; `images[] { image_id }` là `uri` lấy từ Upload Product Image (app tải với `use_case = DESCRIPTION_IMAGE`, commerio-backend#476); `decision` `REJECT_RETURN` (yêu cầu trả hàng) hoặc `REJECT_REFUND` (chỉ hoàn tiền); `reject_reason` bắt buộc |
| Lý do từ chối yêu cầu trả | `GET /return_refund/202601/decision_eligibility?return_or_cancel_id=&check_decisions=REJECT_RETURN\|REJECT_REFUND&locale=vi-VN` → `decisions[] { decision, eligible, ineligible_code, ineligible_reason, available_reject_reasons[] { name, text } }`. Reject Return 202606 ghi lấy lý do ở đây, và đọc lại ngay trước khi từ chối vì lý do đổi theo trạng thái |
| Lịch sử yêu cầu trả | `GET /return_refund/202309/returns/{return_id}/records?locale=vi-VN` → `records[] { create_time, role, description, reason_text, note, images[], videos[] }`, không có trạng thái |

#### Kết quả gọi thật trên shop thử VN (07/11/2026, chỉ đọc)

- Search Returns: 1 yêu cầu (`return_type: REFUND`, `RETURN_OR_REFUND_REQUEST_COMPLETE`, đơn 586932266789143562, `refund_total` "61300" VND). `next_page_token` khác rỗng dù `total_count` = 1; trang sau rỗng với token rỗng. `update_time_ge` lấy cả mốc.
- Search Cancellations: 3 lần huỷ, đều `CANCEL` + `CANCELLATION_REQUEST_COMPLETE`: một do người bán (`seller_cancel_unpaid_reason_out_of_stock`), hai do hệ thống (`system_cancel_order_reason_shipping_timeout`). Có trường `should_replenish_stock`.
- Aftersale Eligibility (người bán, CANCEL): đơn đã giao trả `eligible: false`, 25011050 "seller can't cancel non-cod order after shipped"; đơn đã huỷ trả 25001010 "there are completed reverse order exists". `available_reason_names` có thể trùng tên trong một danh sách.
- Decision Eligibility: trả `decisions[]` theo từng quyết định; với lần huỷ đã xong trả `{}`.
- TikTok VN không huỷ từng món (Cancel Order 202602: chỉ US, UK); adapter chặn khi bên gọi chỉ đưa một phần món.

#### Gọi thật ngày 19/11/2026 (chỉ đọc, `npm run smoke:tiktok -- return-records|return-reasons`)

- Shop thử có 3 yêu cầu trả, đều `RETURN_OR_REFUND_REQUEST_COMPLETE`.
- Get Return Records (yêu cầu 4043112067747775498, `RETURN_AND_REFUND`): 4 bản ghi theo thời gian, `role` `BUYER`/`SELLER`, `description` tiếng Việt khi `locale=vi-VN` (vd "Khách hàng đã gửi yêu cầu trả hàng", "Người bán đã phê duyệt kiện hàng trả"), `reason_text` có ở bản ghi khách mở yêu cầu.
- Get Decision Eligibility `REJECT_RETURN` với yêu cầu đã duyệt: `eligible: false`, 25011011 "Aftersales has been approved and cannot be rejected." App báo lại câu của sàn, không gọi Reject Return.

#### Gọi thật ngày 20/11/2026 (thao tác ghi, commerio-backend#364, #476)

Shop thử `SANDBOX_VN7705912557178406662`. Phía khách làm trên Buyer View (mục 1). App là staging, sau khi #451 và #490 đã deploy. Mỗi bước đọc lại bằng Get Return Records (`npm run smoke:tiktok -- return-records <id>`).

- **Gửi hàng trả → quét nhận → kiểm hàng → báo sàn đồng ý hoàn tiền.** Yêu cầu 4043145646158087178 (YCT-000006).
  - Khách gửi hàng với vận đơn `TRRET201101`. Lượt kéo ghi mã này vào yêu cầu, sàn báo `BUYER_SHIPPED_ITEM`.
  - Kho quét theo mã vận đơn ra phiếu kiểm hàng hoàn. Ghi sổ (bán lại 1) thì yêu cầu `closed`/`inspected`.
  - Lượt kéo kế tiếp gửi `APPROVE_RECEIVED_PACKAGE` (`refund_approval = done`). Records có thêm dòng "Người bán đã phê duyệt kiện hàng trả", request_id `202611210025339D7F5D85056B7F17B1C7`.
- **Khách mở yêu cầu trả.** Đơn 587277844759217162, lý do "Product doesn't match description". Lượt kéo kế tiếp tạo yêu cầu `requested` (`RETURN_OR_REFUND_REQUEST_PENDING`, `RETURN_AND_REFUND`), có hạn trả lời 24 giờ.
- **Từ chối kèm ảnh.** Cùng yêu cầu 4043159743310955530, lý do `seller_reject_apply_reason_is_unclear_or_lack_of_evidence`, kèm 1 ảnh PNG 400×400.
  - Records ghi "Người bán đã từ chối yêu cầu trả hàng · Thiếu bằng chứng · … · 1 ảnh", request_id `202611210019273CE3204EE64369172D43`.
  - Lượt kéo sau thấy `REFUND_OR_RETURN_REQUEST_REJECT`.
  - Cả ba lý do sàn trả về đều không bắt buộc ảnh.
- **Khách xin huỷ.** Đơn 587277827881075722 (Awaiting shipment), huỷ cả đơn. Buyer View hiện "Pending seller view action". Lượt kéo đơn kế tiếp bật cờ `cancel_requested` qua `is_buyer_request_cancel` của đơn, không cần gọi Search Cancellations.
- **Người bán huỷ (US-DH-13).** Đơn 587277725427598346 (DH-000029, `processing`, kiện chưa đóng gói). Lý do sàn trả: `seller_cancel_reason_out_of_stock` "Hết hàng", `seller_cancel_reason_wrong_price` "Sai giá". App gửi Cancel Order 202602 lúc 16:33:19 UTC, đơn mang cờ `cancelling`. Lượt kéo đơn sau đó khoảng 2 phút thấy sàn đã huỷ: đơn `cancelled`, kiện `cancelled`. Không có request_id của lời gọi huỷ vì app chưa ghi vào log (commerio-backend#504).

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
- Kho đã quét (`received`) hay đã kiểm hàng và đóng (`closed`, `inspected`) mà sàn còn báo `BUYER_SHIPPED_ITEM` (người bán chưa báo sàn đã nhận, hoặc báo lỗi đang thử lại): app đi trước sàn, không bật Cần xử lý. Sàn báo trạng thái app không đi tới được thì bật Cần xử lý với câu "Sàn báo …"; lượt sau sàn khớp lại thì tự gỡ (lỗi TRA-B04 test đêm 18/11/2026; commerio-backend#364, #392).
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

### 2.5 Sản phẩm có sẵn trên shop (bước ghép ở thiết lập, commerio-backend#282; gọi thật 09/11/2026)

Shop thử `7495013067939481105`, chỉ gọi API đọc, lệnh `npm run smoke:tiktok -- products` của backend.

- Danh sách: `POST /product/202502/products/search` (bản mới nhất trên docv2 ngày 09/11/2026), body `{"status":"ALL"}`, `page_size` tối đa 100, lật bằng `page_token` = `next_page_token` của trang trước. Shop thử 3 sản phẩm, 4 SKU: trang 1 trả cả 4 SKU kèm `next_page_token` khác rỗng, trang 2 rỗng. Tổng quá 10 000 sản phẩm sàn không cho đọc tiếp (mã 12052180), adapter báo lỗi thay vì trả thiếu.
- Tổng: `data` của response chỉ có `total_count`, `products`, `next_page_token` (docv2 và OAS, tra 11/11/2026). `total_count` là số **sản phẩm** khớp điều kiện lọc, không phải số SKU; sàn không trả tổng số SKU, muốn đếm SKU phải đọc hết các trang. Lúc nối BE trả `remoteProductCount` từ `total_count`; `remoteSkuCount` chỉ có khi trang đầu đã chứa hết sản phẩm (`total_count` ≤ số sản phẩm của trang), không thì `null` (`21` mục 18.7.4). Gọi thật 11/11/2026 trên shop thử: `status: ALL` **có tính** sản phẩm `DELETED` vào `total_count` (`ALL` 5 = `ACTIVATE` 2 + `DELETED` 3; `status: DELETED` trả 3), `total_count` không đổi theo `page_size`. Vì vậy số sản phẩm = `total_count` của `ALL` trừ `total_count` của `DELETED`: gian hàng không quá 100 sản phẩm thì đếm ngay trên trang đầu (một lời gọi), nhiều hơn thì thêm một lời gọi `status: DELETED`, `page_size` 1.
- Trường dùng: `products[].id` (mã sản phẩm), `products[].title`, `products[].status`, `skus[].id` (`externalSkuId`), `skus[].seller_sku`, `skus[].inventory[].quantity` (tổng các kho), `skus[].status_info`. Search **không** trả ảnh, thuộc tính biến thể.
- Mọi SKU của một sản phẩm có chung `title`: cốc `1738338487553328657` có `CM-TEST-MUG-TRANG` và `CM-TEST-MUG-DEN` cùng một tên, bảng ghép không phân biệt được. Adapter đọc `GET /product/202309/products/{product_id}` cho sản phẩm nhiều SKU (tối đa 50 sản phẩm mỗi lần mở thiết lập; hoàn tất bằng `decisions` thì không đọc; Get Product không trả sản phẩm `FREEZE`, `DELETED` nên không gọi) và lấy `skus[].sales_attributes[].value_name`: tiêu đề thành "… - Trắng", "… - Đen". Thiếu thuộc tính, sàn từ chối đọc hoặc sản phẩm thứ 51 trở đi thì nhãn là SKU người bán, và các SKU đó không được gợi ý ghép theo tên (tiêu đề không nói màu, cỡ). Sàn lỗi tạm, lỗi chung (105005 thiếu scope, 106001, 36009004) hay cùng một mã hai lần liền thì dừng đọc nhãn và ghi một dòng log, bước ghép vẫn chạy. Dòng có thuộc tính chỉ ghép theo tên khi giá trị thuộc tính trùng nhãn biến thể Commerio (nhãn cỡ một ký tự gần như không đổi điểm trigram). Get Product cũng là nguồn ảnh (thêm 09/11/2026, `21` §18.7.5 `imageUrl`): adapter đọc tối đa 50 sản phẩm mỗi lần mở thiết lập, sản phẩm nhiều SKU trước rồi sản phẩm một SKU, lấy `main_images[0].urls[0]` (OAS get-product-202309: `main_images[]` có `uri`, `urls[]`, `thumb_urls[]`, `width`, `height`; ảnh theo giá trị thuộc tính ở `skus[].sales_attributes[].sku_img` chưa dùng). Ảnh đầu không có URL, sản phẩm thứ 51 trở đi, `FREEZE` hay sàn từ chối đọc thì `imageUrl` null. URL trả về là CDN `p16-oec-sg.ibyteimg.com` kèm tham số ký (`t`, `ps`, `shcp`…), chỉ hiện, không lưu.
- Trạng thái (`21` §18.7.5 `status`): `products[].status` của Search Products 202502 (OAS, giá trị: `DRAFT`, `PENDING`, `FAILED`, `ACTIVATE`, `SELLER_DEACTIVATED`, `PLATFORM_DEACTIVATED`, `FREEZE`, `DELETED`) và `skus[].status_info.status` (`NORMAL`, `DEACTIVATED`) kèm `deactivation_source` (`SELLER`, `PLATFORM`, `COMBO_RELATION`). Bảng đổi: `ACTIVATE` → `live` (SKU `DEACTIVATED` do `SELLER` → `inactive`, nguồn khác → `hold`); `PENDING` → `review`; `FAILED` → `rejected`; `FREEZE`, `PLATFORM_DEACTIVATED` → `hold`; `DRAFT`, `SELLER_DEACTIVATED`, giá trị lạ → `inactive`; `DELETED` bỏ khỏi danh sách.
- Hai lời gọi Search và một lời gọi Get Product đều `code` 0 (request_id 202611091641345F1E6F818A42B202F094, 20261109164134A45FBA93325D31034009, 202611091641342663587E56CDEA02F08A).
- Gọi thật ảnh 09/11/2026 (`npm run smoke:tiktok -- products`): shop thử lúc đó 2 sản phẩm, 3 SKU; hai lời gọi Get Product (request_id 202611092145069CE25DCB88911A028CC9, 202611092145078CD46435568D1202993E) đều trả `main_images`, cả ba SKU có `imageUrl`.
- `GET /channel/shops/:id/setup` trên backend chạy ở máy với shop thử: 4 dòng, `CM-TEST-MUG-TRANG` ghép `sku`, SKU đen ghép `name` nhờ tiêu đề có nhãn, token và `shop_cipher` không có trong response, log.

## 3. API dùng cho MVP

| Việc | API |
|---|---|
| Sản phẩm có sẵn (thiết lập) | `POST /product/202502/products/search`, nhãn biến thể `GET /product/202309/products/{product_id}` |
| Kéo đơn | `POST /order/202309/orders/search`, chi tiết `GET /order/202507/orders` |
| Kiện | `POST /fulfillment/202309/packages/search`, giao `POST /fulfillment/202309/packages/{package_id}/ship` |
| Tách kiện | `GET /fulfillment/202309/orders/split_attributes`, `POST /fulfillment/202309/orders/{order_id}/split` |
| Tồn, giá, ẩn/hiện | `POST /product/202309/products/{product_id}/inventory/update`, `.../prices/update`, `POST /product/202309/products/deactivate`, `.../activate` |
| Huỷ, trả hàng | `GET /return_refund/202602/orders/{order_id}/aftersale_eligibility`, `POST /return_refund/202602/cancellations`, `.../202602/cancellations/search`, `.../202309/cancellations/{cancel_id}/approve\|reject`, `GET /return_refund/202601/decision_eligibility`, `POST /return_refund/202602/returns/search` |
| Quyết toán | `GET /finance/202309/statements`, `GET /finance/202501/statements/{statement_id}/statement_transactions` |
| Đăng, sửa, gỡ sản phẩm | Xem mục 4 |

Kéo đơn mỗi 5 phút như Lazada, không dùng webhook (`21` §14.5).

### Vận đơn

`GET /fulfillment/202309/packages/{package_id}/shipping_documents` (docv2 `get-package-shipping-document-202309`) nhận `document_type=SHIPPING_LABEL`, `document_size=A6`, `document_format=PDF`. Trả `doc_url` có hạn 24 giờ và `tracking_number`. Kiện đã báo giao, chưa bị lấy hàng và chưa huỷ mới in được. Mã `21042104` (chưa giao), `21023035` (chưa arrange), `11034037` (ĐVVC đang tạo tệp) trả `document_not_ready`. Mã `21042102` (đã lấy hàng) và `21023059` (đã huỷ) trả `package_status_not_allowed`. `21011001` là không tìm thấy kiện.

**Mã vận đơn sau khi báo giao** (commerio-backend#239, KH-B02): Ship Package không trả mã vận đơn, app gọi ngay `GET /fulfillment/202309/packages/{package_id}` (docv2 Get Package Detail, tra 19/11/2026): mã ở `shipping_info[0].tracking_number` (trường mới), rỗng thì `tracking_number` phẳng (dữ liệu cũ), cả hai rỗng là sàn chưa cấp. Đọc lỗi chỉ ghi log, lượt kéo đơn điền mã. Test đêm 18/11/2026 thấy sàn cấp mã ngay khi báo giao (app hiện mã sau lượt kéo khoảng 2 phút). **Chưa gọi thật** Get Package Detail từ app: chờ smoke `npm run smoke:tiktok -- ship <kiện>` rồi `package <kiện>`.

**Khách đang xin huỷ khi báo giao**: Ship Package trả `21042061` "pending cancellation" (thấy ở test đêm 18/11/2026, KH-B07); app đổi sang 409 `cancel_requested`, không bật cờ Lỗi lấy mã vận đơn (`21` §19.3). Chưa gọi lại bằng smoke.

## 4. Đăng sản phẩm (gọi thử 09/11/2026, commerio-backend#283)

Gọi thật trên shop thử VN của test seller `Commerio_Testing_Acc` (app Custom), ký bằng `createTiktokClient` của adapter (`backend/src/modules/channel/channel/service/marketplaces/tiktok-client.ts`). Token, cipher, app secret không ghi ở đây. Mã kho và `uri` ảnh rút gọn bằng `…`. Phiên bản API chọn theo cách của skill `tts-openapi-guide`: OAS cục bộ làm mốc, rồi tra docv2 xem có bản mới hơn (tra 09/11/2026 qua `https://partner.tiktokshop.com/api/v1/document/detail?document_id=<slug>&workspace_id=3`).

### 4.1 Các API và phiên bản

| Bước | API | Bản | Ghi chú phiên bản |
|---|---|---|---|
| Điều kiện đăng của shop | `GET /product/202312/prerequisites` | 202312 | Mới nhất trên docv2 |
| Cây danh mục | `GET /product/202309/categories?category_version=v2` | 202309 | Không có bản mới hơn |
| Thuộc tính danh mục | `GET /product/202309/categories/{category_id}/attributes?category_version=v2` | 202309 | Không có bản mới hơn |
| Luật danh mục | `GET /product/202309/categories/{category_id}/rules?category_version=v2` | 202309 | Không có bản mới hơn |
| Thương hiệu | `GET /product/202309/brands` | 202309 | Không có bản mới hơn |
| Tải ảnh | `POST /product/202309/images/upload` (multipart) | 202309 | Không có bản mới hơn |
| Tạo sản phẩm | `POST /product/202309/products` | 202309 | Thử `create-product-202509`, `-202601` trên docv2: không có |
| Xem sản phẩm, trạng thái duyệt | `GET /product/202309/products/{product_id}` | 202309 | `get-product-202509` không có |
| Sửa một phần (gồm thêm SKU) | `POST /product/202509/products/{product_id}/partial_edit` | **202509** | Có cả 202309; chọn 202509 vì mới hơn |
| Sửa toàn bộ | `PUT /product/202509/products/{product_id}` | **202509** | Chưa gọi thử (chỉ cho shop đã xong KYC; ghi đè mọi trường) |
| Tắt | `POST /product/202309/products/deactivate` | 202309 | |
| Xoá | `DELETE /product/202309/products` | 202309 | |
| Tra sản phẩm theo `seller_sku` | `POST /product/202502/products/search` | **202502** | Có 202309, 202312, 202502; adapter đang dùng 202502. Chưa gọi lại trong lần thử này |
| Kiểm body trước khi tạo | `POST /product/202309/products/listing_check` | 202309 | Ứng viên, chưa gọi thử. Có thêm `GET /product/202407/listing_schemas` (lược đồ trường theo danh mục) |

Tham số chung: `app_key`, `timestamp`, `sign`, `shop_cipher` trong query; header `x-tts-access-token`, `content-type: application/json`. Riêng tải ảnh: không gửi `shop_cipher`, body multipart không đưa vào chuỗi ký.

### 4.2 Từng bước

**1. Điều kiện đăng.** `GET /product/202312/prerequisites` trả `check_results[]`, mỗi mục `check_item`, `is_failed`, `fail_reasons`. Shop thử qua hết 10 mục: `SHOP_STATUS`, `SHOP_TAX`, `PRODUCT_QUANTITY_LIMIT`, `EXTENDED_PRODUCER_RESPONSIBILITY`, `PICKUP_WAREHOUSE`, `RETURN_WAREHOUSE`, `DELIVERY_OPTION`, `SHIPPING_TEMPLATE`, `BANk_ACCOUNT` (sàn viết sai hoa thường), `CONTACT_INFO`. Gọi trước khi cho đẩy để báo người dùng shop còn thiếu gì. request_id `202611091629265E090092619FC402AD69`.

**2. Danh mục.** Shop VN phải gửi `category_version=v2` (cây 7 cấp). Trả 2692 nút, 2369 lá. Mỗi nút có `id`, `parent_id` (`"0"` là gốc), `local_name` tiếng Việt, `is_leaf`, `permission_statuses`.
- Chỉ tạo sản phẩm ở lá (`is_leaf: true`).
- Danh mục **có giới hạn theo shop** qua `permission_statuses`: `AVAILABLE` dùng được; `INVITE_ONLY` cần xin quyền ở Qualification Center; `NON_MAIN_CATEGORY` ngoài phạm vi shop; `PROHIBITED` cấm (SEA có áp dụng). Shop thử: cả 2369 lá đều `AVAILABLE`, nên chưa thấy giới hạn thật. Shop thật có thể khác: app phải lọc theo shop, không dùng chung một cây cho mọi gian hàng.
- Có `POST /product/202309/categories/recommend` gợi ý danh mục theo tiêu đề, ~~chưa thử~~ gọi thật trên shop thử 18/11/2026 (`product_title`, `category_version: v2`): 7/7 ca tên hợp lệ trả leaf đúng (vd "Cốc sứ men lam vẽ tay 350ml có quai cầm" → `600042` Cốc có quai; "Giày sneaker nam vải canvas…" → `601357` Giày thể thao thường ngày; "Son thỏi lì mịn môi…" → `601534` Son môi & Son bóng), kèm `categories[]` cả đường dẫn có `permission_statuses`; tên dưới 25 ký tự ("Áo thun Oversize") lỗi `12052051`; thỉnh thoảng sàn trả `unavailable`, gọi lại thì được.

**3. Thuộc tính** (danh mục 600042 "Đồ dùng nhà bếp > Đồ dùng uống nước > Cốc có quai"). Mỗi thuộc tính có `id`, `name`, `type`, `is_requried` (sàn viết sai), `is_multiple_selection`, `is_customizable`, `values[]` (`id`, `name`), có khi `value_data_format` (vd `POSITIVE_INT_OR_DECIMAL`) và `requirement_conditions`.
- `type: PRODUCT_PROPERTY` là thuộc tính sản phẩm. Bắt buộc ở danh mục này: `100149` Quốc gia xuất xứ (203 giá trị, Việt Nam = `1000854`), `101489` Tên tổ chức chịu trách nhiệm hàng hoá, `101490` Địa chỉ tổ chức chịu trách nhiệm (hai thuộc tính sau không có giá trị sẵn, tự nhập). 13 thuộc tính còn lại tuỳ chọn.
- `type: SALES_PROPERTY` là thuộc tính bán hàng (biến thể): danh mục này có `100000` Màu sắc, `values` rỗng, tự đặt tên. Khi tạo sản phẩm, mỗi SKU khai `sales_attributes[]` bằng `id` + `value_id` (giá trị có sẵn) hoặc `name` + `value_name` (tự đặt); sàn sinh `id` và `value_id` mới cho giá trị tự đặt.
- Giá trị gửi lên: `product_attributes: [{ id, values: [{ id }] }]` cho giá trị có sẵn, `[{ name }]` cho giá trị tự nhập.
- request_id `20261109162928F62458EAFA171E0290EE`.

**4. Luật danh mục** (600042). Trả `cod.is_supported: true`, `epr.is_required: false`, `manufacturer.is_required: false`, `package_dimension.is_required: false`, `product_certifications: []`, `responsible_person.is_required: false`, `size_chart: { is_required: false, is_supported: false }`. Danh mục khác có thể đòi chứng nhận (`product_certifications[]`, mỗi mục `id`, `is_required`, ảnh mẫu) hay bảng size: app phải đọc luật theo danh mục đích trước khi đẩy. request_id `20261109162929688F3B8B918C1402C426`.

**5. Thương hiệu.** `GET /product/202309/brands` với `page_size` (bắt buộc), `category_id`, `brand_name`, `page_token` tuỳ chọn. Trả `brands[]` (`id`, `name`, `authorized_status`, `brand_status`, `is_t1_brand`), `total_count` (10000, tức danh sách chung của sàn), `next_page_token`. Mọi mục thấy ở shop thử đều `UNAUTHORIEZD` (sàn viết sai). Theo docv2: chỉ chọn được thương hiệu đã uỷ quyền có danh mục đó, hoặc thương hiệu **chưa uỷ quyền và không phải T1**; thương hiệu chưa uỷ quyền không hiện trên trang sản phẩm. **Không có thương hiệu thì bỏ trống `brand_id`** (trường tuỳ chọn); sản phẩm test tạo không có `brand_id` vẫn được duyệt. Gửi `brand_id` sai thì sàn tự xoá và trả cảnh báo trong `warnings[]`, không báo lỗi. Có `POST /product/202309/brands` tạo thương hiệu riêng, chưa thử. request_id `202611091629294456ABBD6015CB028D6B`.

**6. Tải ảnh.** Multipart: `data` (file), `use_case` (`MAIN_IMAGE`, `ATTRIBUTE_IMAGE`, …). Sàn chỉ nhận file, không nhận URL. Trả `uri`, `url` (link CDN có hạn), `width`, `height`, `use_case`. Lúc tạo, sửa sản phẩm chỉ dùng `uri` (`main_images[].uri`, `skus[].sales_attributes[].sku_img.uri`). Đã tải hai PNG 800×800 (một `MAIN_IMAGE`, một `ATTRIBUTE_IMAGE`), mỗi lần 0,3–0,7 giây.

```json
{ "uri": "tos-alisg-i-aphluv4xwc-sg/8d23…", "url": "https://p16-oec-sg.ibyteimg.com/…", "width": 800, "height": 800, "use_case": "MAIN_IMAGE" }
```

**7. Tạo sản phẩm 2 SKU.** Request rút gọn:

```json
{
  "save_mode": "LISTING",
  "title": "CM-TEST-202611090830 Hàng test API Commerio 2 SKU, không bán",
  "description": "<p>Sản phẩm test của đồ án Commerio (#283)…</p>",
  "category_id": "600042", "category_version": "v2",
  "main_images": [{ "uri": "tos-alisg-…/8d23…" }],
  "package_weight": { "value": "0.3", "unit": "KILOGRAM" },
  "package_dimensions": { "length": "10", "width": "10", "height": "10", "unit": "CENTIMETER" },
  "product_attributes": [
    { "id": "100149", "values": [{ "id": "1000854" }] },
    { "id": "101489", "values": [{ "name": "…" }] },
    { "id": "101490", "values": [{ "name": "…" }] }
  ],
  "idempotency_key": "cm283-202611090830",
  "skus": [
    { "seller_sku": "CM-TEST-202611090830-TRANG",
      "sales_attributes": [{ "name": "Màu sắc", "value_name": "Trắng", "sku_img": { "uri": "…/8d23…" } }],
      "price": { "amount": "99000", "currency": "VND" },
      "inventory": [{ "warehouse_id": "7703…", "quantity": 5 }] },
    { "seller_sku": "CM-TEST-202611090830-DEN",
      "sales_attributes": [{ "name": "Màu sắc", "value_name": "Đen", "sku_img": { "uri": "…/96bb…" } }],
      "price": { "amount": "109000", "currency": "VND" },
      "inventory": [{ "warehouse_id": "7703…", "quantity": 3 }] }
  ]
}
```

Response (`code` 0, 0,85 giây, request_id `202611091630328AD7019D436A9802CA6E`):

```json
{
  "product_id": "1738459195227407889",
  "skus": [
    { "id": "1738459242174449169", "seller_sku": "CM-TEST-202611090830-TRANG", "sales_attributes": [{ "id": "7655453890762082069", "value_id": "7677216742334007047" }] },
    { "id": "1738459242174514705", "seller_sku": "CM-TEST-202611090830-DEN",   "sales_attributes": [{ "id": "7655453890762082069", "value_id": "7678966877007300373" }] }
  ],
  "warnings": []
}
```

- Response không có trạng thái; phải đọc lại bằng Get Product.
- `sales_attributes[].id` sàn sinh cho "Màu sắc" tự đặt (7655…) khác mã có sẵn `100000`.
- Bắt buộc với VN theo lần gọi này: tiêu đề 25–255 ký tự (gọi 07/11/2026), 3 thuộc tính bắt buộc của danh mục, ảnh chính, giá VND, kho. Kích thước gói (`package_dimensions`) là tuỳ chọn với mọi danh mục ở VN (OAS: "Optional for ID, TH, VN regions"); cân nặng gói (`package_weight`) không có ghi chú tuỳ chọn. Adapter vẫn gửi cả hai.
- **Gửi lại đúng body (cùng `idempotency_key`)**: sàn từ chối `12052996` "Precondition Required. This operation requires a unique `external_id`…" (bảng lỗi docv2: "external_id duplicated"), không tạo bản thứ hai. docv2 chỉ ghi khoá "unique within the shop for each request", không nói sàn nhớ khoá bao lâu. request_id `202611091631145E7BBD4084D99202A0BB`.

**8. Trạng thái duyệt.** `GET /product/202309/products/{id}` trả `status` (gộp trạng thái sản phẩm và duyệt: `DRAFT`, `PENDING`, `FAILED`, `ACTIVATE`, `SELLER_DEACTIVATED`, `PLATFORM_DEACTIVATED`, `FREEZE`, `DELETED`, `SCHEDULED`), `product_status` (chỉ trạng thái sản phẩm, không tính duyệt), `audit.status` (`NONE`, `AUDITING`, `FAILED`, `PRE_APPROVED`, `APPROVED`), `audit.pre_approved_reasons`, `audit.not_submitted_reasons`, `audit_failed_reasons[]`, `skus[]` (kèm `sales_attributes[].name`, `value_name`, `sku_img`), `listing_quality_tier`.
- Shop thử: 1 giây sau khi tạo đã `status: ACTIVATE`, `audit.status: NONE` (sàn thử không qua duyệt thật). Shop thật thời gian duyệt chưa đo được; docv2 Create Product chỉ ghi "After creation, it will be sent for audit review", không nêu thời hạn.
- **Lý do từ chối** đọc ở `audit_failed_reasons[]`: `listing_platform` (`TIKTOK_SHOP`), `position` (vd `product`), `reasons[]` (câu ngắn, vd "violate listing rules"), `suggestions[]` (hướng sửa). Shop thử không từ chối nên chưa thấy dữ liệu thật; cấu trúc lấy từ docv2 Get Product 202309.
- docv2 khuyên theo dõi bằng webhook "Product status change"; Commerio kéo định kỳ (đồng bộ listing 15 phút) nên đọc Get Product là đủ.

**9. Sửa một phần.** `POST /product/202509/products/{id}/partial_edit` chỉ gửi mô tả mới: `code` 0, response `{ "product_id", "audit": { "status": "APPROVED" }, "skus": [] }` (request_id `202611091630446AD7D25165521F031134`). Đọc lại ngay: `status` vẫn `ACTIVATE`, `audit.status: AUDITING`; khoảng 2 giây sau là `APPROVED`. Vậy **sửa nội dung vào duyệt lại**, bản đang bán giữ nguyên tới khi bản mới qua duyệt (docv2: duyệt trượt thì giữ bản cũ). Sửa giá, tồn không phải duyệt lại.

**10. Thêm SKU vào sản phẩm đã có.** Cũng dùng `partial_edit` 202509, gửi `skus[]` gồm **mọi SKU cũ** (theo `id`, `sales_attributes[{ id, value_id }]`) và SKU mới (`seller_sku`, `sales_attributes[{ id: <mã Màu sắc sàn sinh>, value_name: "Đỏ" }]`, giá, kho).
- Lần 1 lỗi `12052522`: "Parameter `skus[].sales_attributes[].sku_img.uri` received `variants missing a main image: "Trắng","Đen"` … Upload an image with use_case=ATTRIBUTE_IMAGE, set the returned URI for every listed variant". Khi đã dùng ảnh biến thể thì mọi SKU gửi lên phải kèm `sku_img.uri`, kể cả SKU cũ. request_id `202611091630466AD7D25165521F031171`.
- Lần 2 kèm `sku_img.uri` cho cả 3 SKU: `code` 0, trả đủ 3 SKU, SKU mới `1738459322546423313`. Ngay sau đó Get Product vẫn trả 2 SKU (`audit.status: AUDITING`); 12 giây sau trả 3 SKU, `APPROVED`. Lý do: Get Product mặc định trả **bản đang bán** (`return_under_review_version=false`, docv2: "Retrieves a snapshot of the product information that is live and online (before the edit)"), không phải sàn trễ; bản có SKU mới chỉ hiện khi qua duyệt. Muốn đọc bản đang duyệt thì gửi `return_under_review_version=true`. Thêm SKU cũng vào duyệt lại.

**11. Gỡ.** `POST /product/202309/products/deactivate` `{ "product_ids": [...] }` → `code` 0, `data` rỗng, sản phẩm sang `SELLER_DEACTIVATED`. Rồi `DELETE /product/202309/products` cùng body → `code` 0, Get Product trả `status: DELETED`, `audit.status: NONE`. request_id `202611091631267AB485C6374C3E029A91`, `202611091631277AB485C6374C3E029AA5`. Docv2 có `POST /product/202309/products/recover` khôi phục sản phẩm đã xoá, chưa thử.

**Sản phẩm test đã gỡ**: `1738459195227407889` (3 SKU `CM-TEST-202611090830-*`) đã tắt rồi xoá ngày 09/11/2026. Sản phẩm `1738417412913137169` (SKU `CM-TEST-202611061719`) tạo lúc thử #219 ngày 07/11/2026 cũng đã tắt rồi xoá ngày 09/11/2026 (Thành duyệt), Get Product trả `status: DELETED`; request_id `20261109172526D4B26DF527DA8E00BE21`, `2026110917252795D0CD1A5FE05400B7B2`.

### 4.3 Lỗi gặp

| Mã | Khi nào | Cách xử lý |
|---|---|---|
| `12052522` | Thêm SKU khi có SKU thiếu `sku_img.uri` | Gửi `sku_img.uri` cho mọi SKU (đọc từ Get Product) |
| `12052996` | Tạo lại với `idempotency_key` đã dùng | Coi như đã tạo: tra `POST /product/202502/products/search` theo `seller_sku` lấy `product_id`; Search còn trễ (chưa thấy) thì giữ `pushing`, xem 4.5 mục 1 |
| `12052901` | Tắt, bật sản phẩm đã ở trạng thái đích (gọi 07/11/2026) | Adapter đã xử lý: đọc trạng thái rồi coi là xong |

### 4.4 So với Lazada và trường Commerio còn thiếu

| Trường | TikTok | Lazada | Commerio hiện có |
|---|---|---|---|
| Danh mục | Lá v2, lọc theo `permission_statuses` của từng shop | Lá theo cây chung | ~~`category_maps` ghép một danh mục sàn cho mọi gian hàng~~ Từ 18/11/2026: category chọn theo sản phẩm, một bộ mỗi sàn (`channel.product_specs`); quyền category theo gian hàng ở `channel.shop_category_permissions` (`19-mo-hinh-du-lieu.md` mục 3.3) |
| Thuộc tính bắt buộc | Theo danh mục; VN thường đòi xuất xứ, tên và địa chỉ tổ chức chịu trách nhiệm | Theo danh mục | Có, nhưng chỉ thuộc tính luôn bắt buộc; bỏ `requirement_conditions` |
| Thông tin tổ chức chịu trách nhiệm | Hai thuộc tính tự nhập, giống nhau cho mọi sản phẩm của công ty | Không | **Thiếu**: nên lấy từ hồ sơ công ty, điền tự động |
| Thương hiệu | `brand_id` tuỳ chọn | `brand` (thường "No Brand") | Chốt 18/11/2026: cột `catalog.products.brand` (tuỳ chọn, tối đa 100 ký tự, null hoặc rỗng là không thương hiệu; `21` mục 17.2, commerio-backend#340), dùng chung mọi sàn; chưa có trong code |
| Biến thể | Một sản phẩm nhiều SKU qua `sales_attributes` (tên thuộc tính + giá trị) | Một sản phẩm nhiều SKU qua thuộc tính SKU | Đẩy mỗi SKU thành một sản phẩm riêng; **thiếu** tên trục biến thể (Màu sắc, Cỡ) và giá trị theo trục |
| Ảnh biến thể | `sku_img.uri` cho từng SKU; có một SKU dùng thì mọi SKU phải có | `Images` trong từng `Sku` của CreateProduct, nhưng chỉ trục Variation1 được gắn ảnh: "hasImage: Sales attribute image settings, Only Variation1 Can set hasImage to true" (FAQ "Custom sales attributes", open.lazada.com docId 11067, mục GetProductItem upgrade; truy cập 18/11/2026) | **Thiếu** ảnh phân loại (catalog mới lưu ảnh theo sản phẩm, `21` mục 5.2). Chốt 18/11/2026: lưu theo giá trị của một thuộc tính gắn ảnh, không theo SKU (`21` mục 17.2, commerio-backend#340) |
| Kích thước, cân nặng gói | `package_weight` kg, `package_dimensions` cm (số nguyên). VN: kích thước tuỳ chọn, cân nặng bắt buộc | Bắt buộc | Có |
| Chứng nhận, bảng size | Theo `rules` của danh mục | Ít gặp | **Thiếu**; MVP có thể chặn đẩy danh mục đòi chứng nhận và báo người dùng |

### 4.5 Ảnh hưởng tới luồng đẩy listing (#219, #226)

Đối chiếu với hợp đồng `Documents/21-hop-dong-api-fe-be.md` mục 18.3 (máy trạng thái listing), 18.5 (đẩy, đồng bộ), 18.6.4 (thử lại) và `Documents/25-vong-doi-ly-tuong.md` mục 6.4.

1. **Chống tạo trùng bằng `idempotency_key`.** Sàn chặn được lần tạo lặp (`12052996`).
   - Khoá **giữ nguyên qua mọi lần việc nền thử lại** của cùng một lượt đẩy (21 mục 18.6.4: lỗi tạm thử tối đa 5 lần trong 30 phút), chỉ đổi khi người dùng bấm `push` lại từ `push_failed`, `rejected`, `platform_hold`. Ví dụ `cm-<listingId>-<số lượt push>` (tối đa 128 ký tự). Lấy theo số lần thử (`pushAttempts`) thì mỗi lần thử lại một khoá mới, mất tác dụng đúng ở ca cần nhất (hết thời gian chờ mà sàn đã tạo).
   - Có khoá ổn định thì lớp bọc token gọi lại `createProduct` được (hiện adapter không gọi lại, `backend/src/modules/channel/channel/CLAUDE.md` mục TikTok).
   - Gặp `12052996`: tra `POST /product/202502/products/search` theo `seller_sku`. Search trễ vài giây sau khi tạo (gọi 07/11/2026), nên chưa thấy thì **giữ `pushing`** để lượt đồng bộ sau (đọc theo SellerSku, 21 mục 18.5) nhận ra; quá 30 phút mới `fail`, đúng quy tắc sẵn có.
   - Chưa rõ sàn nhớ khoá bao lâu; không dựa vào khoá còn hiệu lực sau nhiều giờ.
2. **Ánh xạ trạng thái**, đọc `status` + `audit.status` của Get Product, chia theo thời điểm cho khớp 21 mục 18.3:

   | Thời điểm | Trạng thái sàn | Chuyển listing |
   |---|---|---|
   | Ngay sau khi tạo (từ `pushing`) | `ACTIVATE` + `audit.status` ∈ {`APPROVED`, `NONE`} | `go_live` (21 mục 18.3, sửa 11/11/2026 theo commerio-backend#294) |
   | | `PENDING`, `audit.status` ∈ {`AUDITING`, `PRE_APPROVED`} | `send_review` |
   | | `FAILED` | `send_review`; lượt đồng bộ sau `reject` (21 mục 18.3 dòng `approve` / `reject`; `fail` là lỗi gọi sàn, không phải duyệt trượt) |
   | | Đọc lại lỗi | Tạo mới: coi như đang duyệt, `send_review`; lượt đồng bộ sau `approve` hoặc `reject`. Đẩy lại sản phẩm đã có: lỗi tạm thì giữ `pushing`, việc nền thử lại (21 mục 18.6.4) |
   | Đồng bộ 15 phút, từ `under_review` | `ACTIVATE` | `approve` |
   | | `FAILED` | `reject`, `rejectReason` ghép từ `audit_failed_reasons[].reasons` và `suggestions` |
   | Đồng bộ, từ `live`, `hidden` | `PLATFORM_DEACTIVATED`, `FREEZE` | `hold` |
   | Đồng bộ, từ `platform_hold` | về `ACTIVATE` | `release` |
   | Đồng bộ | `SELLER_DEACTIVATED` | Adapter đọc SKU ra `inactive`. Listing đang `hidden` (app tự ẩn) thì giữ nguyên; tắt ngoài app khi listing `live` thì `outside_hold`: listing sang `hidden`, gắn `outsideChange`, chờ CEO quyết (21 mục 18.3, sửa 17/11/2026 theo commerio-backend#360) |
   | Đồng bộ | `DELETED` | Adapter ra `deleted` → `delist` (21 mục 18.3, commerio-backend#219, #294) |

3. **Sửa nội dung: đã chốt 11/11/2026 (commerio-backend#294), làm ở #293.** Hợp đồng hiện tại (21 mục 18.3 dòng `update_content`, 25 mục 6.4): sửa nội dung mà sàn đòi duyệt lại thì listing sang `under_review`. Gọi thử cho thấy bản cũ vẫn `ACTIVATE` và vẫn bán trong lúc bản sửa `AUDITING`; duyệt trượt thì giữ bản cũ (docv2 Partial Edit). Đã chốt:
   - Listing giữ `live` khi sửa nội dung; thêm trường `ChannelListing.pendingRevision: { status: 'auditing' | 'failed', rejectReason: string | null, at: string } | null`.
   - Đồng bộ đọc bản đang duyệt bằng `GET /product/202309/products/{id}?return_under_review_version=true`; qua duyệt thì xoá `pendingRevision`, trượt thì `status: 'failed'` kèm lý do.
   - Đã sửa theo (commerio-backend#294): `Documents/25-vong-doi-ly-tuong.md` mục 6.4, `Documents/21-hop-dong-api-fe-be.md` mục 18.3 (dòng `update_content`) và 18.5 (dòng `already_listed`).
   - Hợp đồng chi tiết (17/11/2026, commerio-backend#293): `Documents/21-hop-dong-api-fe-be.md` mục 18.3 (route `POST …/listings/:listingId/update-content`, dòng `request_review` khi sàn trả `PENDING`) và 18.5 (mã `listing_unmanaged`, `shared_remote_product`); `Documents/19-mo-hinh-du-lieu.md` bảng `channel.listings` (cột `revision_status`, `revision_reject_reason`, `revision_at`); ca C2-25 và C2-R1 đến C2-R8 ở `Documents/kiem-thu/ca-theo-so-do.md`.
4. **Giá, tồn (#226) không đổi.** `partial_edit` giá, tồn không vào duyệt; #226 vẫn dùng `inventory/update`, `prices/update` 202309 như bảng mục 3.
5. **Gom biến thể.** `25-vong-doi-ly-tuong.md` mục 5.4 đã chốt: "Trên sàn, một sản phẩm cha là **một sản phẩm có nhiều phân loại**; mỗi SKU là một phân loại", thêm biến thể là "thêm phân loại vào sản phẩm sẵn có trên sàn". Adapter hiện đẩy mỗi SKU thành một sản phẩm, lệch 25 (file 25 thắng). TikTok làm được: lưu `product_id` chung và mã `sales_attributes` sàn sinh ra, mỗi lần thêm SKU gửi lại toàn bộ SKU kèm ảnh; ẩn, hiện theo cả sản phẩm (gọi 07/11/2026). Việc này ở #295, sau #204.
6. **Kiểm trước khi đẩy**: Check Listing Prerequisites (`GET /product/202312/prerequisites`) theo gian hàng, `rules` theo danh mục đích, và ứng viên `POST /product/202309/products/listing_check` (kiểm cả body tạo, chưa gọi thử). Thiếu chứng nhận, bảng size thì báo lỗi theo dòng trước khi gọi tạo.
7. Shop thử duyệt ngay nên không đo được thời gian duyệt thật; đồng bộ 15 phút phải chịu được sản phẩm nằm `PENDING`/`AUDITING` nhiều giờ.

### 4.6 Đề xuất phần làm thật

Số issue trong bảng là của `DA-EC-System/commerio-backend` (FE#135 là `DA-EC-System/FE`). Issue tạo ngày 09/11/2026; việc gắn vào issue có sẵn đã ghi ở comment của [#219](https://github.com/DA-EC-System/commerio-backend/issues/219#issuecomment-6736662119), [#204](https://github.com/DA-EC-System/commerio-backend/issues/204#issuecomment-6736662912).

| Việc | Phía | Cỡ | Issue | Người |
|---|---|---|---|---|
| Adapter: `idempotency_key` ổn định qua các lần thử lại, xử lý `12052996` (tra `seller_sku`, Search trễ thì giữ `pushing`), cho phép gọi lại `createProduct` | BE | S | #219 | Thành |
| Đọc `status`, `audit.status`, `audit_failed_reasons` khi tạo và khi đồng bộ, ánh xạ theo bảng 4.5 mục 2 | BE | M | #219 | Thành |
| Kiểm `prerequisites` của gian hàng, `rules` của danh mục, thử `listing_check` trước khi đẩy; lọc danh mục theo `permission_statuses` từng gian hàng | BE | S | #219 | Thành |
| Thuộc tính bắt buộc theo điều kiện (`requirement_conditions`) ở ~~màn ghép danh mục~~ bước Attributes của trang đẩy (cột `required_when`, đổi 18/11/2026) | BE + FE | M | #219 (FE trang gian hàng: FE#135, Khoa) | Thành, Khoa |
| Hồ sơ công ty có tên, địa chỉ tổ chức chịu trách nhiệm; channel đọc qua cổng (21 mục 11) để tự điền 101489, 101490 | BE + FE | S | #292 | Chưa phân |
| Thương hiệu (tuỳ chọn) ở sản phẩm; channel ánh xạ `brand_id` TikTok, `brand` Lazada | BE + FE | S | #340 (catalog), phần ánh xạ ở ~~#295~~ #400 (chốt 18/11/2026) | Thành |
| Trục biến thể (Màu sắc, Cỡ) và ảnh phân loại theo giá trị của thuộc tính gắn ảnh ở catalog | BE + FE | M | #204 (trục), #340 (ảnh) | Khang |
| Sửa nội dung sản phẩm đã đẩy qua `partial_edit` 202509 và `pendingRevision` (theo 4.5 mục 3, đã chốt 11/11/2026) | BE + FE | M | #293 | Thành |
| Sửa `Documents/25` mục 6.4, `Documents/21` mục 18.3, 18.5 theo 4.5 mục 3 và các chuyển còn thiếu ở 4.5 mục 2 (xong 11/11/2026) | Tài liệu | S | #294 | Thành |
| Gom biến thể thành một sản phẩm sàn qua `sales_attributes` (theo 25 mục 5.4) | BE + FE | L | #295, sau #204 | Chưa phân |

## 5. Giới hạn gọi (thêm 15/11/2026, commerio-backend#215)

Theo trang Rate limits của docv2 (nguồn ở cuối file):
- TikTok cấp QPS động theo App ID × gian hàng đã uỷ quyền. Không có hạn mức ngày, không có API trả QPS cố định. Giới hạn riêng ghi ở tài liệu của từng endpoint thì thắng trang chung.
- Mức khởi điểm gợi ý (không cam kết), tính theo App ID × gian hàng: ghi nặng hoặc phân tích 0,2–1 req/s; ghi thường 1–3; đọc, đồng bộ 3–10; đọc nhẹ hoặc lô 5–20. Tăng 20–30% mỗi 10–15 phút.
- Bị giới hạn: HTTP 429 hoặc mã `36009002`. Lùi theo hàm mũ có jitter.

Commerio:
- Giãn đọc 5 req/s, ghi 2 req/s mỗi gian hàng (`TIKTOK_RATE_LIMIT`, commerio-backend#285).
- `TIKTOK_DAILY_CALL_LIMIT` (mặc định 20000) là ngân sách ngày Commerio tự đặt, không phải hạn mức của TikTok; chia theo công ty như `21-hop-dong-api-fe-be.md` mục 18.6.8.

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

Truy cập 09/11/2026 (mục 2.5):
- [Search Products 202502](https://partner.tiktokshop.com/docv2/page/search-products-202502)
- [Get Product 202309](https://partner.tiktokshop.com/docv2/page/get-product-202309)

Truy cập 09/11/2026 (mục 4):
- [Check Listing Prerequisites 202312](https://partner.tiktokshop.com/docv2/page/check-listing-prerequisites-202312)
- [Get Categories 202309](https://partner.tiktokshop.com/docv2/page/get-categories-202309)
- [Get Category Attributes 202309](https://partner.tiktokshop.com/docv2/page/get-category-attributes-202309)
- [Get Category Rules 202309](https://partner.tiktokshop.com/docv2/page/get-category-rules-202309)
- [Get Brands 202309](https://partner.tiktokshop.com/docv2/page/get-brands-202309)
- [Upload Product Image 202309](https://partner.tiktokshop.com/docv2/page/upload-product-image-202309)
- [Create Product 202309](https://partner.tiktokshop.com/docv2/page/create-product-202309)
- [Get Product 202309](https://partner.tiktokshop.com/docv2/page/get-product-202309)
- [Partial Edit Product 202509](https://partner.tiktokshop.com/docv2/page/partial-edit-product-202509)
- [Edit Product 202509](https://partner.tiktokshop.com/docv2/page/edit-product-202509)
- [Deactivate Products 202309](https://partner.tiktokshop.com/docv2/page/deactivate-products-202309)
- [Delete Products 202309](https://partner.tiktokshop.com/docv2/page/delete-products-202309)
- [Search Products 202502](https://partner.tiktokshop.com/docv2/page/search-products-202502)
- [Check Product Listing 202309](https://partner.tiktokshop.com/docv2/page/check-product-listing-202309)
- OAS cục bộ của skill `tts-openapi-guide` (`.claude/skills/tts-openapi-guide/references/oas/paths/product.json`)

Truy cập 11/11/2026 (tổng sản phẩm, mục 2.5):
- [Search Products 202502](https://partner.tiktokshop.com/docv2/page/search-products-202502)

Truy cập 13/11/2026 (mục 5):
- [Rate limits](https://partner.tiktokshop.com/docv2/page/rate-limits)

Truy cập 19/11/2026 (commerio-backend#392):
- [Reject Return 202606](https://partner.tiktokshop.com/docv2/page/reject-return-202606)
- [Get Return Records 202309](https://partner.tiktokshop.com/docv2/page/get-return-records-202309)
- Approve Return 202309 (OAS cục bộ của skill `tts-openapi-guide`)
