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

### 2.3 Sản phẩm có sẵn trên shop (bước ghép ở thiết lập, commerio-backend#282; gọi thật 09/11/2026)

Shop thử `7495013067939481105`, chỉ gọi API đọc, lệnh `npm run smoke:tiktok -- products` của backend.

- Danh sách: `POST /product/202502/products/search` (bản mới nhất trên docv2 ngày 09/11/2026), body `{"status":"ALL"}`, `page_size` tối đa 100, lật bằng `page_token` = `next_page_token` của trang trước. Shop thử 3 sản phẩm, 4 SKU: trang 1 trả cả 4 SKU kèm `next_page_token` khác rỗng, trang 2 rỗng. Tổng quá 10 000 sản phẩm sàn không cho đọc tiếp (mã 12052180), adapter báo lỗi thay vì trả thiếu.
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
| Huỷ, trả hàng | `POST /return_refund/202309/cancellations`, `.../cancellations/search`, `POST /return_refund/202309/returns/search` |
| Quyết toán | `GET /finance/202309/statements`, `GET /finance/202501/statements/{statement_id}/statement_transactions` |

Kéo đơn mỗi 5 phút như Lazada, không dùng webhook (`21` §14.5).

## Nguồn

Truy cập 03/11/2026:
- [TikTok Shop Partner Center docv2](https://partner.tiktokshop.com/docv2)
- [Get Order Detail 202507](https://partner.tiktokshop.com/docv2/page/get-order-detail-202507)
- [Confirm Order Split 202309](https://partner.tiktokshop.com/docv2/page/confirm-order-split-202309)

Truy cập 09/11/2026:
- [Search Products 202502](https://partner.tiktokshop.com/docv2/page/search-products-202502)
- [Get Product 202309](https://partner.tiktokshop.com/docv2/page/get-product-202309)
