# TikTok Shop OpenAPI theo từng feature trong báo cáo

> **Kiến trúc đã đổi ngày 13/10/2026** (`17-modular-monolith.md`): `xxx-service` nay là module `xxx` trong một modular monolith (`order-service` → `sales`); gọi giữa module là gọi hàm, không qua Gateway; xác nhận đơn và giữ tồn chạy chung một giao dịch nên không còn saga. Kafka vẫn dùng cho sự kiện sang `worker` (đẩy tồn, đối soát) và `realtime`. Sàn giả lập viết bằng Node.js. Các luồng dưới đây chưa sửa theo.

> Tổng hợp luồng gọi API, request và response của TikTok Shop OpenAPI cho các feature đã viết trong báo cáo giai đoạn 1 (`report/sections/gioi-thieu.tex` §1.3, `giai-phap.tex` §2.4, `cong-nghe.tex` §3.2.9). Đây là bản cho **một sàn** để làm adapter đầu tiên của `channel-service`; Shopee và Lazada làm tương tự sau.
>
> **Nguồn chính:** đặc tả OpenAPI (OAS) kèm skill `tts-openapi-guide` của bộ `@tts-open-toolkit/cli` 0.1.7, cài ngày 01/10/2026 tại `.claude/skills/tts-openapi-guide/references/oas/` (405 path, 25 module). Mọi tên trường, enum, giới hạn dưới đây chép từ OAS này. Trang `partner.tiktokshop.com/docv2` dựng bằng JavaScript, công cụ đọc web chỉ thấy tiêu đề, nên những chỗ **không có trong OAS** (ký request, endpoint lấy token, định dạng webhook) ghi theo tài liệu công khai và đánh dấu ⚠ *kiểm tra lại trên Partner Center trước khi code*.
>
> Truy cập các nguồn ngày 01/10/2026.

## 0. Bản đồ feature → API

| Feature trong báo cáo | Phân hệ / dịch vụ | Module TikTok | Mục |
|---|---|---|---|
| Kết nối gian hàng qua uỷ quyền OAuth | Channel / `channel-service` | authorization, seller, event | §2 |
| Ghép biến thể với SKU trên sàn, đẩy sản phẩm ra kênh | Channel + Catalog | product, logistics | §3 |
| Giá riêng theo kênh | Channel + Pricing | product | §3.4 |
| Đẩy tồn lên sàn mỗi khi tồn đổi | Channel + Inventory | product | §4 |
| Kéo đơn từ sàn về luồng duyệt đơn chung | Channel → Sales | event (webhook), order | §5 |
| Cập nhật trạng thái đơn lên sàn, lấy trạng thái giao | Fulfillment ↔ Channel | fulfillment, order | §6 |
| Huỷ đơn khi thiếu hàng, duyệt yêu cầu huỷ của khách | Fulfillment ↔ Channel | return_refund | §6.4 |
| Đối soát tiền sàn, lãi thực theo kênh | Channel → Finance | finance | §7 |
| Chat sàn vào hộp thư chung | Inbox / `inbox-service` | customer_service, event | §8 |
| Thông báo thời gian thực (đơn mới, đổi trạng thái) | Notification | event (webhook) | §5.1, §9 |
| Sàn giả lập / môi trường test | Kiểm thử | sandbox (Partner Center) | §10 |

Phiên bản API: trong OAS, cùng một chức năng có thể có nhiều version (`/order/202309/orders` và `/order/202507/orders`). Bảng dưới chọn **version cao nhất còn áp dụng cho Việt Nam**; chỗ nào phải dùng version cũ có ghi lý do.

## 1. Quy ước chung cho mọi lời gọi

### 1.1 Host, tham số chung, header

⚠ Phần này không nằm trong OAS kèm skill. Ghi theo tài liệu "Sign your API request" trên Partner Center.

| Thành phần | Giá trị |
|---|---|
| Base URL | `https://open-api.tiktokglobalshop.com` |
| Query bắt buộc trên mọi request | `app_key`, `timestamp` (Unix giây), `sign`, và `shop_cipher` với API theo gian hàng |
| Header | `x-tts-access-token: <access_token>`, `content-type: application/json` (riêng upload ảnh là `multipart/form-data`) |

Cách tính `sign` (HMAC-SHA256, hex):

1. Lấy mọi query param trừ `sign` và `access_token`, sắp xếp theo tên, nối thành `{key}{value}{key}{value}…`.
2. Đặt path của request lên trước: `{path}{chuỗi ở bước 1}`.
3. Nếu có body JSON và không phải multipart, nối thêm chuỗi body nguyên bản.
4. Bọc hai đầu bằng `app_secret`: `{app_secret}{chuỗi}{app_secret}`.
5. `sign = hex(HMAC_SHA256(key = app_secret, data = chuỗi ở bước 4))`.

Khớp với thiết kế: `app_secret` chỉ nằm trong `.env` của `channel-service`, không bao giờ xuống frontend (`CLAUDE.md` mục Dữ liệu và bảo mật).

### 1.2 Khuôn response

Mọi API trả cùng khuôn (chép từ OAS):

```json
{ "code": 0, "message": "Success", "request_id": "2024...", "data": { } }
```

`code` khác 0 là lỗi nghiệp vụ dù HTTP 200. Adapter phải kiểm `code` trước khi đọc `data`, và lưu `request_id` vào log để tra với TikTok khi cần (KT-04, KT-08 trong báo cáo).

### 1.3 Phân trang

Mọi API danh sách dùng cursor: query `page_size` + `page_token`, response trả `next_page_token`. Hết trang thì `next_page_token` rỗng. Không có `page_number`.

### 1.4 Giới hạn và thử lại

OAS không ghi hạn mức. Theo thiết kế ở `cong-nghe.tex` §3.2.3, bộ đếm giới hạn gọi API đặt trong Redis theo từng `shop_cipher`, mọi bản sao `channel-service` dùng chung. Lỗi mạng hoặc HTTP 429/5xx thì thử lại có giãn cách bằng Resilience4j.

## 2. Kết nối gian hàng (uỷ quyền OAuth)

**Báo cáo:** "Kết nối gian hàng qua uỷ quyền OAuth của từng sàn… Token OAuth của từng gian hàng được mã hoá trước khi lưu và tự làm mới trước khi hết hạn" (`gioi-thieu.tex` §1.3; `cong-nghe.tex` §3.2.9). Người dùng: Admin công ty.

### 2.1 Luồng

```
Admin (trình duyệt)      channel-service                 TikTok
   │ bấm "Kết nối TikTok Shop"  │                             │
   │──────────────────────────▶│ sinh state = {companyId, nonce}, lưu Redis 10 phút
   │◀── 302 tới URL uỷ quyền ──│                             │
   │────────────────────────────────── đăng nhập Seller Center, đồng ý scope ──▶│
   │◀──────────────────────── redirect về redirect_uri?code=…&state=… ────────│
   │──────────────────────────▶│ (1) kiểm state, đổi code lấy token            │
   │                           │──────── GET /api/v2/token/get ───────────────▶│
   │                           │◀─────── access_token, refresh_token ──────────│
   │                           │ (2) GET /authorization/202309/shops ──────────▶│
   │                           │◀─────── shops[].cipher, id, region ───────────│
   │                           │ (3) GET /logistics/202309/warehouses ─────────▶│  (lấy warehouse_id cho §3, §4)
   │                           │ (4) PUT /event/202309/webhooks × từng event ──▶│
   │                           │ lưu ChannelAccount{companyId, platform=TIKTOK, shopId, shopCipher, region,
   │                           │      accessToken(mã hoá), refreshToken(mã hoá), expiresAt, warehouseId}
   │◀── "Đã kết nối gian hàng X" │                             │
```

### 2.2 API

| Bước | Method, path | Request | Response cần lấy |
|---|---|---|---|
| URL uỷ quyền ⚠ | `https://services.tiktokshop.com/open/authorize?service_id={service_id}&state={state}` | `service_id` lấy trong Partner Center khi tạo app; `state` do hệ thống sinh để chống CSRF | TikTok redirect về `redirect_uri` đã khai báo, kèm `code` và `state` |
| Đổi code lấy token ⚠ | `GET https://auth.tiktok-shops.com/api/v2/token/get` | query `app_key`, `app_secret`, `auth_code`, `grant_type=authorized_code` | `data.access_token`, `access_token_expire_in`, `refresh_token`, `refresh_token_expire_in`, `open_id`, `seller_name`, `seller_base_region` |
| Làm mới token ⚠ | `GET https://auth.tiktok-shops.com/api/v2/token/refresh` | query `app_key`, `app_secret`, `refresh_token`, `grant_type=refresh_token` | như trên, cặp token mới |
| Lấy shop_cipher | `GET /authorization/202309/shops` | header `x-tts-access-token` | `data.shops[]`: `cipher`, `id`, `code`, `name`, `region`, `seller_type` (`CROSS_BORDER` hoặc local) |
| Kiểm shop còn hoạt động | `GET /seller/202309/shops` | header token | `data.shops[]`: `id`, `region`. Ghi chú trong OAS: seller nội địa chỉ có 1 shop |
| Huỷ kết nối | `DELETE /authorization/202403/shops?shop_cipher=` | | `data` rỗng; TikTok tự gửi email cho seller |

Ghi chú từ OAS: `cipher` là token mã hoá định danh shop, **không cần giải mã**, dùng nguyên làm `shop_cipher` cho mọi API theo gian hàng. Thiếu hoặc sai `shop_cipher` với shop cross-border thì response sai.

### 2.3 Hết hạn uỷ quyền

Hai webhook liên quan (danh sách enum đầy đủ ở §9): `UPCOMING_AUTHORIZATION_EXPIRATION` bắn 30 ngày trước khi uỷ quyền hết hạn, lặp mỗi ngày lúc 0:00 cho tới khi seller uỷ quyền lại; `SELLER_DEAUTHORIZATION` bắn khi seller rút quyền. Nhận webhook này thì đổi `ChannelAccount.status` và phát thông báo cho Admin (phân hệ Notification). ⚠ Hạn của `access_token` và `refresh_token` lấy từ chính response `token/get`, không ghi cứng.

### 2.4 Điều kiện để nhóm có quyền gọi

Skill `tts-developer-onboarding-guide` chia hai đường: **ISV** (app cho nhiều seller, cần hồ sơ pháp nhân, qua App Review) và **Seller Developer** (app riêng cho shop của chính mình, không cần review khi không phục vụ seller khác). Với đồ án, đường Seller Developer trên gian hàng thử nghiệm là khả thi hơn; đây là điều `05-pham-vi-chuc-nang.md` §3 ghi "chưa kiểm tra". Nếu không được thì rơi về sàn giả lập (§10).

## 3. Ghép biến thể với SKU trên sàn, đẩy sản phẩm ra kênh

**Báo cáo:** "Ghép biến thể với SKU trên sàn và đẩy sản phẩm ra kênh" (§1.3), KK-07 → Catalog, Pricing, Channel. Người dùng: Admin.

Hai tình huống. Gian hàng **đã có sản phẩm** trên TikTok thì ghép (3.1). Sản phẩm **chưa có** thì đẩy lên từ Catalog (3.2).

### 3.1 Ghép SKU đã có trên sàn

```
Admin mở màn hình "Ghép SKU TikTok"
  → channel-service: POST /product/202502/products/search  (lặp theo next_page_token)
  → với mỗi products[].skus[]: seller_sku, id (sku_id), product_id, inventory[].warehouse_id, price
  → gợi ý ghép tự động khi seller_sku == ProductVariant.sku của Catalog; còn lại Admin chọn tay
  → lưu ChannelListing{companyId, channelAccountId, variantId, externalProductId, externalSkuId, externalSellerSku}
```

| Method, path | Request | Response cần lấy |
|---|---|---|
| `POST /product/202502/products/search?page_size=100&shop_cipher=` | body (đều tuỳ chọn): `status` (`ACTIVATE`…), `seller_skus[]`, `sku_ids[]` (≤ 10), `update_time_ge/le`, `create_time_ge/le` | `data.products[]`: `id`, `title`, `status` (`DRAFT`, `PENDING`, `FAILED`, `ACTIVATE`, `SELLER_DEACTIVATED`…), `skus[]{id, seller_sku, inventory[]{warehouse_id, quantity}, price{currency, sale_price, tax_exclusive_price}, status_info{status: NORMAL/DEACTIVATED}}`, `next_page_token`, `total_count` |
| `GET /product/202309/products/{product_id}?shop_cipher=` | | toàn bộ sản phẩm: `skus[]` thêm `sales_attributes[]{id, name, value_id, value_name}` để hiện tên biến thể ("Đen, M"), `main_images[]`, `category_chains[]`, `brand`, `package_weight`, `package_dimensions` |

Version: search có 202309, 202312, 202502; chọn 202502 vì cùng chức năng và mới nhất. Get Product chỉ có 202309.

### 3.2 Đẩy sản phẩm mới từ Catalog lên sàn

Thứ tự bắt buộc theo OAS: ảnh phải upload qua API của TikTok trước ("You will not be able to use any image URLs that are not hosted by TikTok Shop"), category phải là **lá**, thuộc tính lấy theo category.

```
(1) GET /product/202309/categories                       → chọn category lá (leaf)
    hoặc POST /product/202309/categories/recommend       → TikTok gợi ý category từ title, ảnh
(2) GET /product/202309/categories/{category_id}/rules   → thuộc tính bắt buộc, có cần size chart, chứng nhận không
(3) GET /product/202309/categories/{category_id}/attributes → danh sách attribute id, value id (thuộc tính bán hàng và thuộc tính chung)
(4) GET /product/202309/brands                           → brand_id (tuỳ chọn)
(5) GET /logistics/202309/warehouses                     → warehouse_id (đã lấy lúc kết nối, §2.1 bước 3)
(6) POST /product/202309/images/upload  (multipart)      → từng ảnh: uri, url, width, height
(7) POST /product/202309/products/listing_check          → kiểm trước, tránh tạo rồi bị audit FAILED
(8) POST /product/202309/products                        → product_id, skus[]{id, seller_sku, sales_attributes[]}
(9) lưu ChannelListing cho từng SKU trả về; chờ webhook PRODUCT_STATUS_CHANGE báo kết quả audit
```

Request `POST /product/202309/products` (trường chính, chép từ OAS):

```json
{
  "title": "…",                      // độ dài theo thị trường, "Other" (VN) ngắn hơn US
  "description": "<p>…</p>",         // HTML
  "category_id": "…",                // category lá
  "brand_id": "…",                   // tuỳ chọn
  "main_images": [{ "uri": "…" }],   // ≤ 9, uri từ bước (6)
  "package_weight": { "value": "0.5", "unit": "KILOGRAM" },
  "package_dimensions": { "length": "20", "width": "15", "height": "5", "unit": "CENTIMETER" },
  "product_attributes": [{ "id": "…", "values": [{ "id": "…" }] }],
  "skus": [{
    "seller_sku": "AO-THUN-DEN-M",                 // chính là ProductVariant.sku của Catalog, 1–50 ký tự
    "external_sku_id": "<variantId nội bộ>",       // OAS: định danh ở hệ thống ngoài, dùng để đối chiếu
    "sales_attributes": [{ "id": "…", "value_id": "…" }],   // hoặc name/value_name tự đặt
    "price": { "amount": "199000", "currency": "VND" },
    "inventory": [{ "warehouse_id": "…", "quantity": 10 }]
  }],
  "save_mode": "LISTING",            // hoặc AS_DRAFT
  "idempotency_key": "<uuid>"        // OAS: chống tạo trùng khi retry
}
```

Response: `data.product_id`, `data.skus[]{id, seller_sku, external_sku_id, sales_attributes[]{id, value_id}}`, `data.warnings[]`.

Sửa sau khi đã tạo: `PUT /product/202509/products/{product_id}` (sửa toàn bộ) hoặc `POST /product/202509/products/{product_id}/partial_edit` (sửa một phần). Hai API này có 202309 và 202509; chọn 202509. Ngừng bán: `POST /product/202309/products/deactivate`; bán lại: `…/activate`.

### 3.3 Trường nào của Catalog ứng với trường nào trên sàn

| Catalog (báo cáo §2.4) | TikTok |
|---|---|
| `Product.name`, `description`, `Media` | `title`, `description`, `main_images[].uri` |
| `Attribute`, `AttributeValue` (kích cỡ, màu) | `skus[].sales_attributes[]` |
| `ProductVariant.sku` (sinh theo SKU Rules) | `skus[].seller_sku` |
| `ProductVariant.id` | `skus[].external_sku_id` |
| Giá theo kênh (Pricing) | `skus[].price.amount` |
| Tồn khả dụng (Inventory) | `skus[].inventory[].quantity` |

### 3.4 Giá riêng theo kênh

**Báo cáo:** Pricing có "giá riêng theo từng kênh… phí mỗi sàn khác nhau nên giá theo kênh cũng khác". Khi Admin đổi bảng giá kênh TikTok, `catalog-service` phát sự kiện giá đổi, `channel-service` gọi:

| Method, path | Request | Ghi chú từ OAS |
|---|---|---|
| `POST /product/202309/products/{product_id}/prices/update?shop_cipher=` | `{"skus":[{"id":"<sku_id>","price":{"amount":"199000","currency":"VND"}}]}` | Chỉ với sản phẩm `ACTIVATE` và **không đang trong khuyến mãi**; `data` luôn rỗng |

Một lần gọi chỉ sửa SKU của **một** `product_id`, nên gom SKU theo `externalProductId` trước khi gọi.

## 4. Đẩy tồn lên sàn mỗi khi tồn đổi

**Báo cáo:** KK-03 → "Mỗi khi tồn khả dụng đổi, hệ thống đẩy số mới lên mọi sàn đã ghép SKU"; tiêu chí "tồn trên các kênh còn lại giảm theo trong vòng 1 phút"; cơ chế "luôn đẩy số mới nhất chứ không đẩy phần chênh lệch" (`cong-nghe.tex` §3.2.9).

### 4.1 Luồng

```
inventory-service: tồn khả dụng của variant V đổi → event stock.changed{companyId, variantId} lên Kafka
channel-service (consumer):
  (1) lấy khoá Redis "stock-push:{variantId}" (mỗi biến thể một tiến trình đẩy)
  (2) GET /api/inventory/variants/{V}/available  (gọi inventory-service, lấy số MỚI NHẤT)
  (3) với mỗi ChannelListing của V trên TikTok:
        POST /product/202309/products/{externalProductId}/inventory/update
  (4) ghi ChannelSyncLog{variantId, channel, quantity, request_id, result}; lỗi → retry topic
```

### 4.2 API

| Method, path | Request | Response |
|---|---|---|
| `POST /product/202309/products/{product_id}/inventory/update?shop_cipher=` | `{"skus":[{"id":"<sku_id>","inventory":[{"warehouse_id":"<từ §2.1>","quantity": 7}]}]}` | `data.errors[]{code, message, detail}` theo từng SKU lỗi; `data` rỗng là thành công |
| `POST /product/202309/inventory/search?shop_cipher=` | lọc theo `product_ids`, `sku_ids` | tồn hiện có trên sàn, dùng để đối chiếu định kỳ |

Ba ghi chú chép từ OAS, ảnh hưởng trực tiếp đến thiết kế:

- Phải gửi **đủ mọi** `warehouse_id` đã gán cho SKU, kèm số lượng của từng kho. Đồ án một kho nên mảng `inventory` luôn một phần tử.
- SKU phải thuộc sản phẩm **không** ở trạng thái `FREEZE` hoặc `DELETED`.
- `quantity` ghi "Valid range: [1, 99,999]". ⚠ Chưa rõ cách báo **hết hàng (0)**; phải thử trên sandbox. Nếu không nhận 0 thì khi tồn về 0 phải gọi `products/deactivate` thay vì update inventory. Đây là điểm cần chốt trước khi viết tiêu chí "đồng bộ trong 1 phút" thành test.

Vì hai yêu cầu đẩy tồn cho cùng SKU có thể tới gần nhau, cách "đọc số mới nhất rồi đẩy" (bước 2) kết hợp khoá Redis (bước 1) bảo đảm sự kiện đến sai thứ tự hay lặp vẫn cho kết quả đúng, đúng như lập luận trong báo cáo.

## 5. Kéo đơn từ sàn về luồng duyệt đơn chung

**Báo cáo:** "Kéo đơn từ sàn về… Đơn từ sàn tự xác nhận khi giữ được hàng… Webhook của sàn được lưu nguyên bản rồi mới xử lý; tác vụ định kỳ vẫn kéo đơn mới để bù webhook bị mất; mã đơn của sàn là duy nhất nên đơn nhận trùng không bị ghi hai lần" (§1.3, §3.2.9).

### 5.1 Webhook `ORDER_STATUS_CHANGE`

Đăng ký một lần lúc kết nối (§2.1 bước 4):

| Method, path | Request | Response |
|---|---|---|
| `PUT /event/202309/webhooks?shop_cipher=` | `{"event_type":"ORDER_STATUS_CHANGE","address":"https://<domain>/webhooks/tiktok/orders"}` (address ≤ 255 ký tự) | `data` rỗng |
| `GET /event/202309/webhooks?shop_cipher=` | | `data.webhooks[]{event_type, address, create_time, update_time}`, `total_count` |
| `DELETE /event/202309/webhooks?shop_cipher=` | `{"event_type":"…"}` | luôn success dù chưa cấu hình |

Payload webhook TikTok gửi tới hệ thống ⚠ (không có trong OAS; theo tài liệu Partner Center và bài kiểm tra của UnifyPort):

```json
{
  "type": 1,
  "tts_notification_id": "…",
  "shop_id": "…",
  "timestamp": 1760000000,
  "data": { "order_id": "576461413038785752", "order_status": "AWAITING_SHIPMENT",
            "is_on_hold_order": false, "update_time": 1760000000 }
}
```

- Xác minh: header `Authorization` là HMAC-SHA256 với khoá `app_secret` trên chuỗi `app_key + raw_body`. So sánh constant-time. Sai thì trả 401.
- Phải trả **HTTP 200 body rỗng trong 3 giây**. Xử lý sau, bất đồng bộ.
- TikTok thử lại tối đa 4 lần khi không nhận được 200: sau 2 phút, 30 phút, 3 giờ, 12 giờ. Vì vậy `tts_notification_id` là khoá chống trùng ở bảng `webhook_inbox`.
- Webhook **không mang đủ dữ liệu đơn**, chỉ có `order_id` và `order_status`. Luôn phải gọi Get Order Detail (5.2).

Luồng nhận:

```
POST /webhooks/tiktok/orders  (qua Gateway tới channel-service)
  (1) kiểm chữ ký → 401 nếu sai
  (2) INSERT webhook_inbox(tts_notification_id UNIQUE, shop_id, event_type, payload jsonb, received_at)
      trùng khoá → vẫn trả 200, dừng
  (3) trả 200 ngay
  (4) worker: GET /order/202507/orders?ids=<order_id>  → chuẩn hoá → gửi order-service (5.3)
```

### 5.2 Kéo đơn chủ động (bù webhook)

`@Scheduled` mỗi 2 phút cho từng `ChannelAccount`, cửa sổ `[lastSyncAt - 5 phút, now)` để chồng lấn, chống lọt.

| Method, path | Request | Response cần lấy |
|---|---|---|
| `POST /order/202309/orders/search?page_size=100&sort_field=update_time&sort_order=ASC&shop_cipher=` | body `{"update_time_ge": <unix>, "update_time_lt": <unix>}`; tuỳ chọn `order_status`, `shipping_type` | `data.orders[]` (cùng cấu trúc Get Order Detail), `next_page_token`, `total_count` |
| `GET /order/202507/orders?ids=<id1>&ids=<id2>…&shop_cipher=` | `ids` tối đa **50** mỗi lần | `data.orders[]` chi tiết, xem 5.3 |

Version: Order search chỉ có 202309. Get Order Detail có 202309 và 202507, chọn 202507.

### 5.3 Đọc đơn TikTok thành `Order` nội bộ

Trường của `data.orders[]` cần lấy (chép từ OAS `GET /order/202507/orders`):

| Nhóm | Trường TikTok | Vào đâu trong hệ thống |
|---|---|---|
| Định danh | `id`, `create_time`, `update_time`, `paid_time` | `Order.externalOrderId` (UNIQUE cùng `channelAccountId`), `channel = TIKTOK` |
| Trạng thái | `status` ∈ `UNPAID`, `ON_HOLD`, `AWAITING_SHIPMENT`, `PARTIALLY_SHIPPING`, `AWAITING_COLLECTION`, `IN_TRANSIT`, `DELIVERED`, `COMPLETED`, `CANCELLED` | ánh xạ sang State Machine, bảng ở §6.1 |
| Dòng hàng | `line_items[]{id, product_id, sku_id, seller_sku, sku_name, product_name, sku_image, sale_price, original_price, seller_discount, platform_discount, currency, package_id, package_status, display_status, cancel_reason}` | `OrderLine`: tra `ChannelListing` theo `sku_id` (ưu tiên) rồi `seller_sku` để ra `variantId`; không tra được thì đơn gắn cờ "SKU chưa ghép" cho Admin xử lý; `sale_price` ghi cứng vào dòng (bất biến 7 ở `03-thiet-ke-kien-truc.md` §14) |
| Tiền | `payment{currency, total_amount, sub_total, shipping_fee, original_shipping_fee, shipping_fee_platform_discount, shipping_fee_seller_discount, seller_discount, platform_discount, tax}` | tổng đơn và phần khách trả; phí sàn **không** có ở đây, lấy ở §7 |
| Người nhận | `recipient_address{name, phone_number, full_address, address_detail, address_line1..2, district_info[], postal_code, region_code}`; `buyer_nickname`, `buyer_email` (đã ẩn danh), `user_id`, `buyer_message` | `Customer` + `CustomerIdentity{platform=TIKTOK, externalId=user_id}`; OAS ghi tên và số điện thoại bị **che một phần** khi dùng vận chuyển của sàn; không có `recipient_address` khi `UNPAID`/`ON_HOLD` |
| Giao hàng | `shipping_type` (`TIKTOK` sàn giao, `SELLER` tự giao), `fulfillment_type` (`FULFILLMENT_BY_SELLER`…), `packages[]{id}`, `tracking_number`, `shipping_provider`, `rts_sla_time` (hạn phải giao), `delivery_sla_time` | `Fulfillment` dùng ở §6; `rts_sla_time` hiện lên màn hình duyệt đơn để ưu tiên |
| Huỷ | `cancel_reason`, `cancel_time`, `cancellation_initiator` (`SELLER`/`BUYER`/`SYSTEM`), `is_buyer_request_cancel`, `cancel_order_sla_time` | §6.4 |
| Ghi chú | `seller_note`, `is_cod`, `is_sample_order`, `order_type` | hiển thị |

Dữ liệu gốc lưu nguyên vào cột `jsonb` (KT-08) trước khi chuẩn hoá.

Luồng sang `order-service` (saga xác nhận đơn, `cong-nghe.tex` §3.2.5):

```
channel-service → event order.imported{companyId, channel, externalOrderId, lines[], customer, payment}
order-service   → tạo Order(status=PENDING_CONFIRMATION, source=TIKTOK) → ghi yêu cầu giữ hàng vào outbox
inventory-service → giữ hàng → event reserved | insufficient_stock
order-service   → reserved: Order → CONFIRMED (đơn sàn không cần Sale bấm)
                → insufficient_stock: giữ PENDING_CONFIRMATION, cờ "thiếu hàng", Sale nhận thông báo
                  Sale có thể huỷ trên sàn (§6.4) hoặc chờ nhập hàng
notification-service → "đơn mới từ TikTok Shop" tới Sale, Admin đúng công ty
```

Chỉ nhập đơn có `status` từ `AWAITING_SHIPMENT` trở đi (đã thanh toán). Đơn `UNPAID`, `ON_HOLD` chỉ lưu dạng theo dõi, không giữ hàng, vì OAS ghi khách còn huỷ được mà không cần seller duyệt.

## 6. Cập nhật trạng thái đơn lên sàn, lấy trạng thái giao

**Báo cáo:** Fulfillment: "Chờ xác nhận → Đã xác nhận → Nhặt hàng → Đóng gói → Đã xuất kho → Đang giao → Đã giao… Đơn từ sàn lấy trạng thái giao từ sàn… qua Channel cập nhật trạng thái đơn lên sàn và kéo về mã vận đơn". Người dùng: Nhân viên kho (nhặt, đóng gói, xuất kho).

### 6.1 Ánh xạ hai máy trạng thái

Nhặt hàng và đóng gói là trạng thái **nội bộ**, TikTok không có. TikTok chỉ cần biết một việc: seller đã bàn giao gói hàng chưa.

| Trạng thái nội bộ (báo cáo §2.4) | Trạng thái TikTok | Ai đổi |
|---|---|---|
| Chờ xác nhận | `AWAITING_SHIPMENT` (vừa về) | hệ thống khi nhập đơn |
| Đã xác nhận, Nhặt hàng, Đóng gói | vẫn `AWAITING_SHIPMENT` | nội bộ, không gọi sàn |
| Đã xuất kho | `AWAITING_COLLECTION` sau khi gọi Ship Package (6.2) | hệ thống gọi sàn |
| Đang giao | `IN_TRANSIT` | sàn, về qua webhook |
| Đã giao | `DELIVERED`, rồi `COMPLETED` | sàn, về qua webhook |
| Giao không thành công | không có enum riêng; theo dõi qua Get Tracking và `RETURN_STATUS_CHANGE` | sàn |
| Đã huỷ | `CANCELLED` | §6.4 |

### 6.2 Xuất kho: Ship Package

Hai kiểu theo `shipping_type` của đơn (OAS, mục ShipPackage):

- `TIKTOK`: sàn giao. Seller hẹn giờ lấy hàng (`PICKUP`) hoặc tự mang ra điểm gửi (`DROP_OFF`), rồi **in nhãn do TikTok cấp**.
- `SELLER`: seller tự giao, phải nộp `tracking_number` và `shipping_provider_id`.

```
Nhân viên kho bấm "Xuất kho" cho lô đơn TikTok
  order-service: Order → SHIPPED (State Machine kiểm điều kiện: mọi dòng đã đóng gói)
               → inventory-service trừ tồn (phiếu xuất done) → event order.shipped
  channel-service:
    (1) package_id = line_items[].package_id (đã có từ Get Order Detail; mọi dòng cùng gói nếu không tách)
        hoặc GET /fulfillment/202309/packages/{package_id} để xem delivery_option, pickup_slot
    (2) shipping_type = TIKTOK:
          GET /fulfillment/202309/packages/{package_id}/handover_time_slots   → khung giờ lấy hàng
          POST /fulfillment/202309/packages/{package_id}/ship
               {"handover_method":"PICKUP","pickup_slot":{"start_time":…,"end_time":…}}
          GET /fulfillment/202309/packages/{package_id}/shipping_documents?document_type=SHIPPING_LABEL
               → doc_url (PDF, hạn 24 giờ), tracking_number  → gửi về màn hình kho để in
        shipping_type = SELLER:
          GET /logistics/202309/delivery_options/{delivery_option_id}/shipping_providers → shipping_provider_id
          POST /fulfillment/202309/packages/{package_id}/ship
               {"handover_method":"DROP_OFF","self_shipment":{"tracking_number":"…","shipping_provider_id":"…"}}
    (3) lưu tracking_number vào Fulfillment; nhiều gói thì POST /fulfillment/202309/packages/ship (batch)
```

| Method, path | Request | Response |
|---|---|---|
| `POST /fulfillment/202309/packages/{package_id}/ship?shop_cipher=` | `handover_method` ∈ `PICKUP`, `DROP_OFF`; `pickup_slot{start_time, end_time}`; `self_shipment{tracking_number, shipping_provider_id}` khi tự giao | `data` rỗng |
| `POST /fulfillment/202309/packages/ship?shop_cipher=` | nhiều gói một lần | kết quả từng gói |
| `GET /fulfillment/202309/packages/{package_id}/shipping_documents?document_type=SHIPPING_LABEL\|PACKING_SLIP&document_size=&document_format=PDF` | chỉ cho đơn `TIKTOK`; phải gọi Ship Package trước | `data.doc_url` (hạn 24 giờ), `data.tracking_number` |
| `GET /fulfillment/202309/packages/{package_id}?shop_cipher=` | | `package_status` (`PROCESSING`, `FULFILLING`, `COMPLETED`, `CANCELLED`), `tracking_number`, `shipping_provider_name`, `pickup_slot`, `handover_method`, `order_line_item_ids[]`, `recipient_address`, `sender_address`, `weight`, `dimension` |

**Không dùng cho Việt Nam:** `POST /fulfillment/202309/orders/{order_id}/packages` (MarkPackageAsShipped) — OAS ghi "exclusive to US, UK, ES, IE, IT, DE, FR, JP". Với VN, seller tự giao vẫn đi qua Ship Package với `self_shipment`.

Giao thiếu (báo cáo có "xử lý giao thiếu"): TikTok cho tách đơn bằng `GET /fulfillment/202309/orders/{order_id}/split_attributes` rồi `POST /fulfillment/202309/orders/{order_id}/split`, mỗi phần thành một `package_id` riêng để ship riêng. Phần không giao được thì huỷ dòng (§6.4; với VN chỉ huỷ được cả đơn). Đây là nhánh phức tạp, nên để sau MVP.

### 6.3 Lấy trạng thái giao về

Hai đường, giống phần đơn:

- Webhook `ORDER_STATUS_CHANGE` báo `AWAITING_COLLECTION` → `IN_TRANSIT` → `DELIVERED` → `COMPLETED`; `PACKAGE_UPDATE` khi gói bị gộp, tách, đổi địa chỉ. Worker gọi lại Get Order Detail rồi phát `order.channel_status_changed` cho `order-service` đổi trạng thái Đang giao, Đã giao.
- Chủ động: `GET /fulfillment/202309/orders/{order_id}/tracking?shop_cipher=` → `data.tracking[]{description, update_time_millis}` để hiện timeline giao hàng trên màn hình đơn. Gọi theo lịch cho đơn đang ở `IN_TRANSIT`, không gọi cho mọi đơn.

### 6.4 Huỷ đơn

Báo cáo: "Đơn huỷ được trước khi xuất kho"; nhánh "không đủ hàng" của saga do Sale xử lý tay.

| Việc | Method, path | Request | Response |
|---|---|---|---|
| Seller huỷ (thiếu hàng) | `POST /return_refund/202309/cancellations?shop_cipher=` | `{"order_id":"…","cancel_reason":"<mã lý do theo Return API Overview>"}`; `order_line_item_ids[]` hoặc `skus[]{sku_id, quantity}` để huỷ **một phần, chỉ US/UK** | `data.cancel_id`, `data.cancel_status` (`CANCELLATION_REQUEST_PENDING`, …) |
| Khách xin huỷ | webhook `REVERSE_STATUS_UPDATE` / `CANCELLATION_STATUS_CHANGE`, hoặc `POST /return_refund/202309/cancellations/search` | | `cancel_id`, lý do |
| Duyệt / từ chối yêu cầu của khách | `POST /return_refund/202309/cancellations/{cancel_id}/approve?idempotency_key=` hoặc `…/reject` | lý do từ chối lấy ở `GET /return_refund/202309/reject_reasons` | `data` rỗng |

Khi đơn `CANCELLED` về qua webhook, `order-service` chạy bước bù của saga: trả lại số đang giữ ở `inventory-service`; nếu đã xuất kho thì không huỷ được trên hệ thống, chỉ ghi nhận và đi nhánh trả hàng (`RETURN_STATUS_CHANGE`, module return_refund, ngoài phạm vi báo cáo giai đoạn 1).

## 7. Đối soát tiền sàn và lãi thực theo kênh

**Báo cáo:** KK-01 → "Tự kéo báo cáo thanh toán của từng sàn, khớp với từng đơn, đánh dấu chênh lệch. Tính lãi thực theo kênh: doanh thu trừ giá vốn, phí sàn, phí cổng thanh toán, phí vận chuyển"; tiêu chí "tiền sàn trả và từng loại phí trong hệ thống khớp đến đồng". Người dùng: CEO, kế toán.

### 7.1 Mô hình tiền của TikTok

Theo OAS module finance: TikTok sinh **statement mỗi ngày lúc 00:00 UTC**, gom các đơn đã đủ điều kiện quyết toán (settled) trong ngày. Một statement gồm nhiều transaction; mỗi transaction là **một đơn**, một **điều chỉnh** (adjustment), hoặc một khoản **giữ lại** (reserve). Công thức chép từ OAS:

```
settlement_amount (mỗi đơn) = revenue_amount − shipping_cost_amount − fee_tax_amount − adjustment_amount
payable_amount (statement)  = total_settlement_amount + total_reserve_amount
```

`statement.payment_status` ∈ `PAID` (đã chuyển vào tài khoản seller), `FAILED`, … và có `payment_id`, `payment_time`.

### 7.2 Luồng

```
@Scheduled hằng ngày (hoặc khi CEO bấm "Đối soát"), cho từng ChannelAccount:
  (1) GET /finance/202309/statements?statement_time_ge=&statement_time_lt=&sort_field=statement_time&page_size=100
        → statements[]{id, statement_time, currency, revenue_amount, fee_amount, adjustment_amount,
                       settlement_amount, payment_status, payment_id, payment_time}
  (2) với mỗi statement chưa có trong hệ thống:
        GET /finance/202501/statements/{statement_id}/statement_transactions?sort_field=order_create_time&page_size=100
        → transactions[]{id, type, order_id | adjustment_id, revenue_amount, revenue_breakdown{},
                         shipping_cost_amount, shipping_cost_breakdown{}, fee_tax_amount, fee_tax_breakdown{fee{}, tax{}},
                         adjustment_amount, settlement_amount}
  (3) chuẩn hoá về định dạng chung ChannelSettlementLine{channel, externalOrderId, revenue, fees[]{type, amount},
        shippingCost, adjustment, settlement, statementId, statementTime} → gửi finance-service
  (4) finance-service khớp từng dòng với Order theo externalOrderId:
        - có đơn, số khớp → ghi phí vào sổ, sinh phiếu thu cho payable_amount khi payment_status = PAID
        - có đơn, số lệch → đánh dấu chênh lệch, không bỏ qua (tiêu chí 2.5)
        - type = adjustment, reserve → ghi vào sổ như khoản điều chỉnh, gắn adjustment_order_id nếu có
  (5) cần chi tiết tới SKU (lãi theo sản phẩm):
        GET /finance/202501/orders/{order_id}/statement_transactions
        → sku_transactions[]{sku_id, sku_name, quantity, revenue_amount, fee_tax_amount, fee_tax_breakdown, settlement_amount}
```

Đơn **chưa quyết toán** (vừa giao xong) chưa có trong statement. Muốn ước lãi sớm: `GET /finance/202507/orders/unsettled?search_time_ge=&search_time_lt=&sort_field=order_create_time` trả `transactions[]` kèm `sum_est_fee_amount`, `sum_est_settlement_amount`. OAS nhấn mạnh đây là **số ước tính**, chỉ để tham khảo; số chốt chỉ lấy từ statement. Trong hệ thống nên hiện hai cột "ước tính" và "đã quyết toán".

### 7.3 Phí nào trừ vào đâu

`fee_tax_breakdown.fee` có hơn 30 trường (OAS 202501). Những trường đáng quan tâm cho Việt Nam và cho công thức lãi của báo cáo:

| Trường TikTok | Nghĩa (theo OAS) | Vào loại phí nào trong Finance |
|---|---|---|
| `fee.platform_commission_amount` | hoa hồng sàn | phí sàn: hoa hồng |
| `fee.transaction_fee_amount` | phí giao dịch | phí sàn: phí giao dịch (báo cáo §1.1 nêu 6%) |
| `fee.vn_fix_infrastructure_fee` | phí hạ tầng cố định TikTok Shop thu trên đơn đã giao, **riêng VN** | phí sàn: phí xử lý (báo cáo ghi 3.000đ/đơn ở `07-khao-sat-he-thong.md` §3) |
| `fee.affiliate_commission_amount`, `affiliate_ads_commission_amount`, `tap_shop_ads_commission` | hoa hồng tiếp thị liên kết | phí sàn: affiliate |
| `fee.sfp_service_fee_amount`, `flash_sales_service_fee_amount`, `voucher_xtra_service_fee_amount`… | phí chương trình seller tự tham gia | phí sàn: chương trình |
| `tax.pit_amount`, `tax.local_vat_amount` | thuế sàn nộp hộ | thuế, tách riêng khỏi phí |
| `shipping_cost_breakdown.actual_shipping_fee_amount`, `customer_paid_shipping_fee_amount`, `shipping_fee_discount_amount`, `return_shipping_fee_amount` | phí vận chuyển thực, phần khách trả, trợ giá, phí trả hàng | phí vận chuyển trong công thức lãi |
| `revenue_breakdown.subtotal_before_discount_amount`, `seller_discount_amount`, `refund_subtotal_before_discount_amount` | doanh thu gộp, giảm giá seller chịu, hoàn | doanh thu |
| `transactions.type` adjustment: `PLATFORM_PENALTY`, `CUSTOMER_SERVICE_COMPENSATION`, `CHARGE_BACK`, `GMV_PAYMENT_FOR_ADS`, `PLATFORM_COMMISSION_ADJUSTMENT`… | điều chỉnh | khoản điều chỉnh, có mã loại |

Lãi thực theo kênh TikTok cho một đơn, theo công thức báo cáo và số của TikTok:

```
lãi = revenue_amount − giá vốn (bình quân gia quyền, inventory-service)
      − fee_tax_amount (phí sàn + thuế, hoặc tách fee và tax)
      − shipping_cost_amount
      ± adjustment_amount
```

Phí cổng thanh toán trong công thức báo cáo bằng 0 với đơn sàn, vì sàn thu hộ. Mọi số tiền TikTok trả dạng **chuỗi**; đọc bằng `BigDecimal`, lưu `numeric` (KT-07).

### 7.4 API không dùng được cho Việt Nam

| API | Lý do (chép từ OAS) |
|---|---|
| `GET /finance/202309/payments` | "currently unavailable to SEA markets" |
| `GET /finance/202309/orders/{order_id}/statement_transactions` | "exclusive to US, UK"; dùng bản 202501 |
| `GET /finance/202309/statements/{statement_id}/statement_transactions` | "Only for UK and US local sellers"; dùng bản 202501 |
| `GET /finance/202309/withdrawals` | có cho mọi region, nhưng là lịch sử seller rút tiền, không cần cho đối soát theo đơn |

Vì không có Get Payments ở SEA, "tiền đã về tài khoản" lấy từ `statements[].payment_status = PAID` và `payment_time`.

## 8. Chat sàn vào hộp thư chung

**Báo cáo:** Inbox: "Hộp thư chung cho các kênh tin nhắn và chat sàn… Giao hội thoại cho Sale, gắn nhãn… tạo đơn và gửi mã QR hoặc link thanh toán ngay trong hội thoại"; `08-kenh-tin-nhan.md` §2: "Webhook phải trả 200 trong 3 giây… TikTok cảnh báo webhook không đủ làm nguồn chân lý, phải đối chiếu lại bằng API lấy tin". Có quy trình xét duyệt riêng cho Customer Service API (scope `seller.customer_service`).

### 8.1 Ánh xạ sang mô hình Pancake của đồ án

| Mô hình đồ án (`08` §3.2) | TikTok |
|---|---|
| `ChannelAccount` | gian hàng (`shop_cipher`) |
| `Conversation` | `conversations[].id` |
| `Message` | `messages[].id`, `index` (thứ tự trong hội thoại) |
| `CustomerIdentity` | `participants[]{role=BUYER, user_id, im_user_id, nickname, avatar}`; `user_id` là mã dùng tra đơn, `im_user_id` chỉ dùng trong chat |
| Cửa sổ trả lời | `conversations[].can_send_message` |

### 8.2 Luồng

```
Kết nối: PUT /event/202309/webhooks {event_type: NEW_MESSAGE} và {event_type: NEW_CONVERSATION}
         PUT /customer_service/202309/agents/settings {"can_accept_chat": true}   (nhận chat được phân)

Tin đến:
  webhook NEW_MESSAGE → kiểm Authorization → INSERT webhook_inbox (UNIQUE tts_notification_id) → 200 trong 3 giây
  worker: GET /customer_service/202309/conversations/{conversation_id}/messages?page_size=10&sort_field=index
          → upsert Message theo (channelAccountId, message.id); bỏ qua is_visible = false
          → chưa có Conversation thì GET /customer_service/202601/conversations/{conversation_id}
          → event inbox.message_received → notification-service báo Sale được giao hội thoại
  đối chiếu định kỳ: GET /customer_service/202309/conversations?page_size=20 lặp theo next_page_token,
          so unread_count và latest_message.id với bản trong hệ thống để bù tin lỡ

Sale trả lời (trợ lý AI chỉ gợi ý, Sale bấm gửi — luật ở `08` §3.3):
  kiểm can_send_message; false thì khoá ô nhập
  POST /customer_service/202309/conversations/{conversation_id}/messages/read      (đánh dấu đã đọc)
  POST /customer_service/202309/conversations/{conversation_id}/messages
       {"type":"TEXT","content":"{\"content\":\"Dạ còn size M ạ\"}"}
  gửi ảnh: POST /customer_service/202309/images/upload (multipart) → url → type IMAGE
  gửi thẻ sản phẩm: {"type":"PRODUCT_CARD","content":"{\"product_id\":\"…\"}"}
  gửi thẻ đơn:      {"type":"ORDER_CARD","content":"{\"order_id\":\"…\"}"}

Tạo đơn từ hội thoại: khách TikTok đã có đơn trên sàn thì tra bằng
  POST /order/202309/orders/search {"buyer_user_id": participants[role=BUYER].user_id}
  Đơn mới chốt qua chat vẫn phải đặt trên TikTok (sàn không có API tạo đơn hộ khách); nếu khách muốn mua ngoài sàn
  thì tạo đơn kênh "hộp thư" và gửi link thanh toán như luồng Messenger.
```

### 8.3 API

| Method, path | Request | Response |
|---|---|---|
| `GET /customer_service/202309/conversations?page_size=20&page_token=&locale=vi-VN&shop_cipher=` | `page_size` tối đa **20** | `conversations[]{id, create_time, unread_count, can_send_message, participant_count, participants[], latest_message{id, type, content, create_time, index, sender}}`, `next_page_token` |
| `GET /customer_service/202601/conversations/{conversation_id}?shop_cipher=` | | `conversation{…}` một hội thoại (version mới nhất, chỉ có 202601) |
| `GET /customer_service/202309/conversations/{conversation_id}/messages?page_size=10&sort_field=index&sort_order=ASC&shop_cipher=` | `page_size` tối đa **10**; `need_data=true` để lấy thêm `data` của thẻ đơn, thẻ vận đơn | `messages[]{id, index, type, content (chuỗi JSON), data, create_time, is_visible, sender{role, user_id, im_user_id, nickname, avatar}}`, `unsupported_msg_tips`; **không** tự đánh dấu đã đọc |
| `POST …/messages/read?shop_cipher=` | | `data` rỗng |
| `POST …/messages?shop_cipher=` | `type` ∈ `TEXT` (≤ 2000 ký tự), `IMAGE`, `VIDEO`, `PRODUCT_CARD`, `ORDER_CARD`, `RETURN_REFUND_CARD`, `COUPON_CARD`, `LOGISTICS_CARD`; `content` là **chuỗi JSON** theo từng loại | `data.message_id` |
| `POST /customer_service/202309/images/upload?shop_cipher=` (multipart) | tệp ảnh | `url`, `width`, `height` |
| `GET` / `PUT /customer_service/202309/agents/settings?shop_cipher=` | `{"can_accept_chat": true}` | `can_accept_chat` |
| `POST /customer_service/202309/conversations?shop_cipher=` | `{"buyer_user_id": "<orders[].user_id>"}` | `conversation_id`; mở hội thoại chủ động với khách đã mua |

Loại tin (`messages[].type`, chép từ OAS): `TEXT`, `IMAGE`, `VIDEO`, `EMOTICONS`, `PRODUCT_CARD`, `ORDER_CARD`, `RETURN_REFUND_CARD`, `COUPON_CARD`, `LOGISTICS_CARD`, và tin hệ thống `ALLOCATED_SERVICE`, `NOTIFICATION`, `BUYER_ENTER_FROM_TRANSFER`, `BUYER_ENTER_FROM_PRODUCT`, `BUYER_ENTER_FROM_ORDER`, `OTHER`. Hai loại `BUYER_ENTER_FROM_PRODUCT` và `BUYER_ENTER_FROM_ORDER` cho biết khách đang xem sản phẩm hay đơn nào trước khi nhắn, hữu ích để trợ lý AI gợi ý câu trả lời đúng ngữ cảnh.

Điều kiện gửi tin (`can_send_message`, chép từ OAS): có hội thoại trong 30 ngày gần nhất, **hoặc** khách đã đặt đơn ở shop trong 60 ngày, **hoặc** khách có lịch sử trả hàng, hoàn tiền. Hộp thư hiển thị điều kiện này thay vì để gửi rồi lỗi, đúng đề xuất ở `08` §3.3.

## 9. Danh sách webhook (event_type)

Enum đầy đủ chép từ OAS `PUT /event/202309/webhooks`, đánh dấu cái đồ án cần:

| event_type | Khi nào | Đồ án |
|---|---|---|
| `ORDER_STATUS_CHANGE` | mọi lần đơn đổi trạng thái, kể cả đơn mới | **Cần** (§5, §6) |
| `PACKAGE_UPDATE` | gói hàng gộp, tách, đổi địa chỉ | Cần (§6.3) |
| `RECIPIENT_ADDRESS_UPDATE` | khách đổi địa chỉ nhận | Cần, cập nhật `Order` trước khi in nhãn |
| `CANCELLATION_STATUS_CHANGE`, `REVERSE_STATUS_UPDATE` | huỷ, hoàn, trả | Cần (§6.4) |
| `RETURN_STATUS_CHANGE` | trả hàng | Sau MVP |
| `NEW_MESSAGE`, `NEW_CONVERSATION` | chat | **Cần** (§8) |
| `PRODUCT_STATUS_CHANGE`, `PRODUCT_AUDIT_STATUS_CHANGE` | kết quả duyệt sản phẩm sau khi đẩy | Cần (§3.2) |
| `PRODUCT_INFORMATION_CHANGE`, `PRODUCT_CREATION`, `PRODUCT_CATEGORY_CHANGE` | sản phẩm bị sửa trên Seller Center | Nên, để báo lệch dữ liệu Catalog ↔ sàn |
| `SELLER_DEAUTHORIZATION`, `UPCOMING_AUTHORIZATION_EXPIRATION` | uỷ quyền | **Cần** (§2.3) |
| `NEW_MESSAGE_LISTENER`, `INVOICE_STATUS_CHANGE` | creator nhắn seller; hoá đơn Brazil | Không |

Mọi webhook đi vào cùng một bảng `webhook_inbox` (payload `jsonb`, UNIQUE `tts_notification_id`), rồi worker chia theo `type`. Đây là cách chung cho mọi sàn và cổng thanh toán, khớp với KT-08 và mẫu outbox ở KT-13.

## 10. Môi trường thử nghiệm

Báo cáo nói "Sàn nào không cấp quyền thử nghiệm thì dùng sàn giả lập theo đúng định dạng API công khai". Với TikTok có thêm lựa chọn ở giữa: **sandbox của Partner Center** (`05-pham-vi-chuc-nang.md` §3 đã dẫn trang development shops).

Bộ CLI đã cài (`tts_open_toolkit`) thao tác được sandbox này qua các lệnh `sandbox shop list`, `sandbox product list`, `sandbox order create`, `sandbox order list`, `sandbox order transition` (skill `tts-openapi-sandbox-materials`). Điểm hữu ích cho E2E test theo chuỗi "đơn từ sàn về → duyệt và giao → đối soát":

- `sandbox order create` tạo đơn giả trên shop sandbox, hệ thống nhận qua webhook hoặc kéo về như đơn thật.
- `sandbox order transition <order-id>` đẩy đơn đi từng bước theo tên trạng thái chuẩn (`UNPAID` → `ON_HOLD` → `AWAITING_SHIPMENT` → `AWAITING_COLLECTION` → `IN_TRANSIT` → `DELIVERED` → `COMPLETED`, hoặc `CANCELLED`), nên test được §6.3 mà không cần giao hàng thật.
- CLI chưa tạo được sản phẩm sandbox; phải tạo tay trên trang sandbox của Partner Center rồi `sandbox product list` lấy `product_id`, `sku_id`.
- Cần đăng nhập Partner Center bằng `tts_open_toolkit auth login`; điều kiện tài khoản sinh viên vẫn là điểm "chưa kiểm tra" từ `05` §3.

Nếu sandbox không cấp được: sàn giả lập (Spring Boot nhỏ, `cong-nghe.tex` §3.2.9) nên **bắt chước đúng các path, tham số và response ở tài liệu này**, kể cả khuôn `{code, message, request_id, data}` và cursor `next_page_token`, để adapter TikTok thật và adapter giả lập dùng chung mã.

## 11. Việc phải kiểm tra trước khi code

1. ⚠ Thuật toán ký (§1.1), endpoint token (§2.2), định dạng và chữ ký webhook (§5.1): mở Partner Center bằng trình duyệt và đối chiếu từng chữ. Ba chỗ này không có trong OAS kèm skill.
2. ⚠ `quantity` của Update Inventory có nhận 0 không (§4.2). Quyết định cách báo hết hàng.
3. Tài khoản sinh viên có đăng ký được app Seller Developer và sandbox không (§2.4, §10). Kết quả quyết định tỉ lệ feature chạy trên sàn thật, điều GVHD sẽ hỏi (`report/draft/nhan-xet-gvhd-gd1.md` §D.3).
4. Scope cần xin khi tạo app: đơn, giao hàng, sản phẩm, tài chính, chăm sóc khách hàng. Tên scope chính xác lấy trên màn hình tạo app; riêng chat cần `seller.customer_service` và có xét duyệt riêng.
5. Mã `cancel_reason` cho Cancel Order (§6.4): OAS chỉ dẫn sang "Return API Overview", chưa có enum.

## Nguồn

Truy cập ngày 01/10/2026.

1. TikTok Shop OpenAPI, đặc tả OpenAPI 3.0 kèm skill `tts-openapi-guide` (bộ `@tts-open-toolkit/cli` 0.1.7): `.claude/skills/tts-openapi-guide/references/oas/index.json` và `paths/{authorization,seller,event,order,product,logistics,fulfillment,return_refund,finance,customer_service}.json`. Tài liệu trực tuyến tương ứng theo mẫu `https://partner.tiktokshop.com/docv2/page/{api-slug}-{version}`.
2. TikTok Shop Partner Center. Seller authorization guide: https://partner.tiktokshop.com/docv2/page/678e3a344ddec3030b238fa0 (trang dựng bằng JavaScript, chưa đọc được nội dung bằng công cụ).
3. TikTok Shop Partner Center. Development shops (sandbox): https://partner.tiktokshop.com/docv2/page/seller-center-development-shops
4. TikTok Shop Partner Center. Customer Service API overview: https://partner.tiktokshop.com/docv2/page/customer-service-api-overview
5. UnifyPort (bên thứ ba). TikTok Shop Customer Service API webhook production checklist: https://www.unifyport.ai/blog/tiktok-shop-customer-service-api-webhook-production-checklist/ — nguồn cho yêu cầu 200 trong 3 giây, lịch thử lại 2 phút / 30 phút / 3 giờ / 12 giờ, header `Authorization`.
6. Skill `tts-developer-onboarding-guide` (cùng bộ CLI): hai đường ISV và Seller Developer.
7. Skill `tts-openapi-sandbox-materials` (cùng bộ CLI): lệnh sandbox và tên trạng thái chuẩn.
8. Tài liệu nội bộ: `docs/03-thiet-ke-kien-truc.md` §6, §12–14; `docs/05-pham-vi-chuc-nang.md` §3; `docs/08-kenh-tin-nhan.md`; `report/sections/cong-nghe.tex` §3.2.
