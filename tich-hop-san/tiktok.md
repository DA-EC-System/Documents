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

## 3. API dùng cho MVP

| Việc | API |
|---|---|
| Kéo đơn | `POST /order/202309/orders/search`, chi tiết `GET /order/202507/orders` |
| Kiện | `POST /fulfillment/202309/packages/search`, giao `POST /fulfillment/202309/packages/{package_id}/ship` |
| Tách kiện | `GET /fulfillment/202309/orders/split_attributes`, `POST /fulfillment/202309/orders/{order_id}/split` |
| Tồn, giá, ẩn/hiện | `POST /product/202309/products/{product_id}/inventory/update`, `.../prices/update`, `POST /product/202309/products/deactivate`, `.../activate` |
| Huỷ, trả hàng | `POST /return_refund/202309/cancellations`, `.../cancellations/search`, `POST /return_refund/202309/returns/search` |
| Quyết toán | `GET /finance/202309/statements`, `GET /finance/202501/statements/{statement_id}/statement_transactions` |
| Đăng, sửa, gỡ sản phẩm | Xem mục 4 |

Kéo đơn mỗi 5 phút như Lazada, không dùng webhook (`21` §14.5).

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
- Có `POST /product/202309/categories/recommend` gợi ý danh mục theo tiêu đề, chưa thử.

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
| Danh mục | Lá v2, lọc theo `permission_statuses` của từng shop | Lá theo cây chung | `category_maps` ghép một danh mục sàn cho mọi gian hàng |
| Thuộc tính bắt buộc | Theo danh mục; VN thường đòi xuất xứ, tên và địa chỉ tổ chức chịu trách nhiệm | Theo danh mục | Có, nhưng chỉ thuộc tính luôn bắt buộc; bỏ `requirement_conditions` |
| Thông tin tổ chức chịu trách nhiệm | Hai thuộc tính tự nhập, giống nhau cho mọi sản phẩm của công ty | Không | **Thiếu**: nên lấy từ hồ sơ công ty, điền tự động |
| Thương hiệu | `brand_id` tuỳ chọn | `brand` (thường "No Brand") | **Thiếu** trường thương hiệu ở sản phẩm |
| Biến thể | Một sản phẩm nhiều SKU qua `sales_attributes` (tên thuộc tính + giá trị) | Một sản phẩm nhiều SKU qua thuộc tính SKU | Đẩy mỗi SKU thành một sản phẩm riêng; **thiếu** tên trục biến thể (Màu sắc, Cỡ) và giá trị theo trục |
| Ảnh biến thể | `sku_img.uri` cho từng SKU; có một SKU dùng thì mọi SKU phải có | Ảnh theo SKU | **Thiếu** ảnh theo biến thể (catalog chưa lưu ảnh) |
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
   | Ngay sau khi tạo (từ `pushing`) | `ACTIVATE` + `audit.status` ∈ {`APPROVED`, `NONE`} | `go_live` (21 mục 18.5 cho `go_live` khi sàn bán ngay; bảng 18.3 đang ghi cứng TikTok → `under_review`, cần sửa một trong hai cho khớp) |
   | | `PENDING`, `audit.status` ∈ {`AUDITING`, `PRE_APPROVED`} | `send_review` |
   | | `FAILED` | `send_review` rồi `reject` trong cùng lượt (18.3 không có chuyển `pushing → rejected`; `fail` là lỗi gọi sàn, không phải duyệt trượt) |
   | | Đọc lại lỗi | Giữ `pushing`, lượt đồng bộ xử lý |
   | Đồng bộ 15 phút, từ `under_review` | `ACTIVATE` | `approve` |
   | | `FAILED` | `reject`, `rejectReason` ghép từ `audit_failed_reasons[].reasons` và `suggestions` |
   | Đồng bộ, từ `live`, `hidden` | `PLATFORM_DEACTIVATED`, `FREEZE` | `hold` |
   | Đồng bộ, từ `platform_hold` | về `ACTIVATE` | `release` |
   | Đồng bộ | `SELLER_DEACTIVATED` | Adapter đọc SKU ra `inactive`. Listing đang `hidden` (app tự ẩn) thì giữ nguyên; tắt ngoài app thì 18.3 chưa có chuyển, ghi lệch để người dùng xử lý |
   | Đồng bộ | `DELETED` | Adapter ra `deleted`. `25` mục 6.4 cho `delisted` khi "gỡ trên sàn (sàn báo về)", nhưng `21` mục 18.3 chỉ cho `delist` do người dùng; cần sửa 21 (#294) |

3. **Sửa nội dung: ĐỀ XUẤT đổi hợp đồng, chưa chốt.** Hợp đồng hiện tại (21 mục 18.3 dòng `update_content`, 25 mục 6.4): sửa nội dung mà sàn đòi duyệt lại thì listing sang `under_review`. Gọi thử cho thấy bản cũ vẫn `ACTIVATE` và vẫn bán trong lúc bản sửa `AUDITING`; duyệt trượt thì giữ bản cũ (docv2 Partial Edit). Đề xuất:
   - Listing giữ `live` khi sửa nội dung; thêm trường `ChannelListing.pendingRevision: { status: 'auditing' | 'failed', rejectReason: string | null, at: string } | null`.
   - Đồng bộ đọc bản đang duyệt bằng `GET /product/202309/products/{id}?return_under_review_version=true`; qua duyệt thì xoá `pendingRevision`, trượt thì `status: 'failed'` kèm lý do.
   - Chỗ phải sửa nếu chốt: `Documents/25-vong-doi-ly-tuong.md` mục 6.4 (sửa trước, file 25 thắng), `Documents/21-hop-dong-api-fe-be.md` mục 18.3 (dòng `update_content`) và 18.5 (dòng "sửa nội dung chưa làm").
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
| Thuộc tính bắt buộc theo điều kiện (`requirement_conditions`) ở màn ghép danh mục | BE + FE | M | #219 (FE trang gian hàng: FE#135, Khoa) | Thành, Khoa |
| Hồ sơ công ty có tên, địa chỉ tổ chức chịu trách nhiệm; channel đọc qua cổng (21 mục 11) để tự điền 101489, 101490 | BE + FE | S | #292 | Chưa phân |
| Thương hiệu (tuỳ chọn) ở sản phẩm; channel ánh xạ `brand_id` TikTok, `brand` Lazada | BE + FE | S | #204 (catalog), phần ánh xạ ở #219 | Khang, Thành |
| Trục biến thể (Màu sắc, Cỡ) và ảnh theo biến thể ở catalog | BE + FE | M | #204 | Khang |
| Sửa nội dung sản phẩm đã đẩy qua `partial_edit` 202509 và `pendingRevision` (chỉ làm nếu đề xuất 4.5 mục 3 được chốt) | BE + FE | M | #293 (chờ chốt 4.5 mục 3) | Thành |
| Sửa `Documents/25` mục 6.4, `Documents/21` mục 18.3, 18.5 theo đề xuất 4.5 mục 3 và các chuyển còn thiếu ở 4.5 mục 2 | Tài liệu | S | #294 | Thành |
| Gom biến thể thành một sản phẩm sàn qua `sales_attributes` (theo 25 mục 5.4) | BE + FE | L | #295, sau #204 | Chưa phân |

## Nguồn

Truy cập 03/11/2026:
- [TikTok Shop Partner Center docv2](https://partner.tiktokshop.com/docv2)
- [Get Order Detail 202507](https://partner.tiktokshop.com/docv2/page/get-order-detail-202507)
- [Confirm Order Split 202309](https://partner.tiktokshop.com/docv2/page/confirm-order-split-202309)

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
