# eBay

eBay Developers Program: [developer.ebay.com](https://developer.ebay.com). Gọi được API Sandbox từ 28/10/2026. eBay có **Sandbox tách riêng** (`api.sandbox.ebay.com`): tài khoản ảo, dữ liệu ảo, tự tạo user bán và user mua. Danh sách API đã gọi được ở mục 7.

eBay là sàn quốc tế, mặc định thị trường Mỹ (`EBAY_US`, USD). Dùng để chứng minh adapter chạy với sàn thứ hai khác hẳn Lazada: REST + JSON, token Bearer, không ký từng request.

## 1. App của nhóm

Trang [Application Keys](https://developer.ebay.com/my/keys), cột **Sandbox**.

| | |
|---|---|
| Keyset | `Commerio_testing` |
| App ID (Client ID) | `ThnhNguy-Commerio-SBX-67942608c-698317e8` |
| Dev ID | Có trên trang, script không dùng |
| Cert ID (Client Secret) | Bấm con mắt để xem. Chỉ để trong `backend/.env` |
| RuName | `Th_nh_Nguy_n-ThnhNguy-Commer-acqgkm`, OAuth Enabled |

- Chỉ dùng keyset **Sandbox**. Không tạo Production keyset.
- Không bấm **Rotate (Reset) Cert ID**: secret cũ mất hiệu lực ngay.
- RuName (eBay Redirect URL) tạo ở trang User Tokens → *Get a Token from eBay via Your Application* → **Add eBay Redirect URL**: Display Title `Commerio`, privacy policy URL `https://116-118-6-7.sslip.io/`, chọn OAuth, **Save**. Không có RuName bật OAuth thì nút lấy user token bị xám.

## 2. User thử và token

### 2.1 User sandbox

Trang [User Tokens](https://developer.ebay.com/my/auth/?env=sandbox) → **Register a new Sandbox user**. Tài khoản ảo, chỉ tồn tại trong sandbox; tên, địa chỉ điền giả.

| User | Vai trò |
|---|---|
| `commerio_seller` | Người bán: uỷ quyền cho app, đăng sản phẩm |
| `commerio_buyer` | Người mua: đặt đơn thử trên `sandbox.ebay.com` |

### 2.2 Lấy user token

Trang User Tokens, Environment **Sandbox** → **OAuth (new security)** → **Sign in to Sandbox for OAuth** → đăng nhập `commerio_seller` → **Agree**. Trang hiện **User Token** (bắt đầu `v^1.1#...`), hạn khoảng **2 giờ**.

- Dùng **cửa sổ thường**. Trong cửa sổ ẩn danh, trang developer báo `OAuth user token could not be obtained (error 14000)`.
- Ghi vào `backend/.env`, **bọc nháy đơn**:

```
EBAY_CLIENT_ID=ThnhNguy-Commerio-SBX-67942608c-698317e8
EBAY_CLIENT_SECRET=...
EBAY_USER_TOKEN='v^1.1#...'
EBAY_RUNAME=Th_nh_Nguy_n-ThnhNguy-Commer-acqgkm
```

  Token có dấu `#`. Không bọc nháy thì Node coi phần sau `#` là chú thích, chỉ đọc được `v^1.1`, mọi API trả `401 Invalid access token`.

**Token dài hạn:** script có lệnh `auth-url` → mở link, đăng nhập `commerio_seller`, Agree → dán URL quay về → `token <code>`. Cách này cho thêm refresh token (hạn khoảng 18 tháng), lệnh `refresh` tự làm mới access token. Chưa chạy thử.

## 3. Cách gọi API

| | Sandbox |
|---|---|
| Host chung | `https://api.sandbox.ebay.com` |
| Host Finances API | `https://apiz.sandbox.ebay.com` (gọi qua host chung trả 404) |
| Xác thực | Header `Authorization: Bearer <user token>` |
| Header khác | `Content-Type: application/json`, `Content-Language: en-US`, `Accept-Language: en-US` (thiếu thì Inventory API trả lỗi 25709) |

Không ký từng request như Lazada; chỉ cần token còn hạn.

### 3.1 API Explorer

Trang developer có [API Explorer](https://developer.ebay.com/my/api_test_tool) cho REST và [GraphQL Explorer](https://developer.ebay.com/my/graphql_explorer). Cả hai tự lấy token bằng phiên đăng nhập sandbox; lỗi 14000 thì xem 2.2.

### 3.2 Script của nhóm

Repo backend, thư mục `backend`, PowerShell:

```powershell
npm run smoke:ebay -- check
npm run smoke:ebay -- call GET "/sell/fulfillment/v1/order?limit=5"
npm run smoke:ebay -- call POST /sell/account/v1/program/opt_in '{"programType":"SELLING_POLICY_MANAGEMENT"}'
```

Script tự chọn host `apiz` cho đường dẫn `/sell/finances/`. Chạy trong Git Bash phải đặt `MSYS_NO_PATHCONV=1` trước lệnh `call`.

## 4. Đăng sản phẩm và đơn thử

User sandbox mới chưa đăng bán được (`sellerRegistrationCompleted: false`, chính sách báo "User is not eligible for Business Policy"). Đã làm bằng API ngày 28/10/2026:

| Bước | API | Kết quả |
|---|---|---|
| 1. Bật Business Policies | `POST /sell/account/v1/program/opt_in` `{"programType":"SELLING_POLICY_MANAGEMENT"}` | 200 |
| 2. Chính sách giao hàng | `POST /sell/account/v1/fulfillment_policy` (USPS Priority, miễn phí, xử lý 1 ngày) | `6263719000` |
| 3. Chính sách thanh toán | `POST /sell/account/v1/payment_policy` | `6263720000` |
| 4. Chính sách trả hàng | `POST /sell/account/v1/return_policy` (30 ngày, người mua trả phí ship) | `6263721000` |
| 5. Kho | `POST /sell/inventory/v1/location/commerio-wh-1` (địa chỉ ở San Jose, CA) | 204 |
| 6. Sản phẩm (SKU) | `PUT /sell/inventory/v1/inventory_item/COMMERIO-MUG-01` (10 cái, NEW) | 204 |
| 7. Offer | `POST /sell/inventory/v1/offer` (danh mục 20695 Mugs, 12,99 USD) | `11981251010` |
| 8. Đăng bán | `POST /sell/inventory/v1/offer/11981251010/publish` | listing `110591466709`, `PUBLISHED` |

- Danh mục bắt buộc thuộc tính riêng. Tra bằng `get_category_suggestions?q=...` rồi `get_item_aspects_for_category`; Mugs bắt buộc `Type`, `Brand`, `Color`.
- Sản phẩm cần ít nhất một ảnh (`imageUrls`, https công khai).

**Đơn thử:** đăng nhập [sandbox.ebay.com](https://sandbox.ebay.com) bằng `commerio_buyer`, mở `https://sandbox.ebay.com/itm/110591466709`, Buy It Now. Sau đó `GET /sell/fulfillment/v1/order` của `commerio_seller` sẽ thấy đơn. Chưa làm.

## 5. Đối chiếu với thiết kế `25`

| Điểm | eBay | `25` |
|---|---|---|
| Sản phẩm và listing | Tách ba lớp: inventory item (SKU, tồn) → offer (giá, chính sách, danh mục) → listing (sau publish) | Sản phẩm (SKU) tách khỏi listing trên từng gian hàng (§5, §6.4): khớp, offer gần với listing ở trạng thái chưa đăng |
| Đồng bộ tồn | Tồn nằm ở inventory item (`shipToLocationAvailability.quantity`), offer có `availableQuantity` | App là nguồn sự thật cho tồn (N6): app đẩy số qua inventory item |
| Chính sách bán | Bắt buộc chính sách giao hàng, thanh toán, trả hàng theo từng thị trường | Không có khái niệm tương ứng; cấu hình theo gian hàng (§6.1) phải chứa ba mã chính sách |
| Danh mục, thuộc tính | Thuộc tính bắt buộc theo danh mục | Thông tin bắt buộc theo sàn (§5.2): khớp |
| Tiền | Finances API có giao dịch (`SALE`, phí) và payout | Sổ tiền ước tính rồi thay bằng số thực (§10.1, §10.3): có nguồn dữ liệu |

## 6. Lỗi hay gặp

| Lỗi | Nghĩa |
|---|---|
| `401` `errorId 1001 Invalid access token` | Token hết hạn (2 giờ), hoặc `.env` không bọc nháy nên token bị cắt ở dấu `#` |
| `error 14000` trên trang developer | Không lấy được token trong cửa sổ ẩn danh; dùng cửa sổ thường |
| `25709 Invalid value for header Accept-Language` | Thiếu header `Accept-Language` (Inventory API) |
| `20403 User is not eligible for Business Policy` | Chưa opt-in `SELLING_POLICY_MANAGEMENT` |
| `404` ở Finances API | Gọi nhầm host `api`, phải là `apiz` |
| Nút "Sign in to Sandbox for OAuth" xám | Chưa có RuName bật OAuth, hoặc chưa Save form |

## 7. API đã gọi được

Gọi bằng user `commerio_seller`, ngày 28/10/2026.

### 7.1 Tài khoản (C1 Gian hàng)

| API | Method | Ghi chú |
|---|---|---|
| `/sell/account/v1/privilege` | GET | `sellerRegistrationCompleted`, hạn mức bán |
| `/sell/account/v1/program/opt_in` | POST | `{"programType":"SELLING_POLICY_MANAGEMENT"}` |
| `/sell/account/v1/program/get_opted_in_programs` | GET | Các chương trình đã bật |
| `/sell/account/v1/fulfillment_policy` | POST, GET `?marketplace_id=EBAY_US` | Chính sách giao hàng: `handlingTime`, `shippingOptions[].shippingServices[]` |
| `/sell/account/v1/payment_policy` | POST | Chính sách thanh toán |
| `/sell/account/v1/return_policy` | POST | `returnsAccepted`, `returnPeriod`, `returnShippingCostPayer` |

Mọi chính sách cần `marketplaceId` và `categoryTypes: [{"name":"ALL_EXCLUDING_MOTORS_VEHICLES"}]`.

### 7.2 Danh mục (B1, C2)

| API | Method | Ghi chú |
|---|---|---|
| `/commerce/taxonomy/v1/category_tree/0/get_category_suggestions` | GET | `q`: từ khoá. Cây `0` là EBAY_US |
| `/commerce/taxonomy/v1/category_tree/0/get_item_aspects_for_category` | GET | `category_id`. `aspectConstraint.aspectRequired` cho biết thuộc tính bắt buộc |

### 7.3 Kho, sản phẩm, listing (B2, C2)

| API | Method | Ghi chú |
|---|---|---|
| `/sell/inventory/v1/location/{merchantLocationKey}` | POST | Tạo kho: địa chỉ, `locationTypes`, `merchantLocationStatus` |
| `/sell/inventory/v1/location` | GET | Danh sách kho |
| `/sell/inventory/v1/inventory_item/{sku}` | PUT | Tạo hoặc thay sản phẩm: `availability.shipToLocationAvailability.quantity`, `condition`, `product` (`title`, `description`, `aspects`, `imageUrls`) |
| `/sell/inventory/v1/inventory_item` | GET | `limit`, `offset` |
| `/sell/inventory/v1/offer` | POST | `sku`, `marketplaceId`, `format: FIXED_PRICE`, `availableQuantity`, `categoryId`, `listingPolicies` (ba mã chính sách), `pricingSummary.price`, `merchantLocationKey`. Trả `offerId` |
| `/sell/inventory/v1/offer/{offerId}` | GET | `status` (`UNPUBLISHED`, `PUBLISHED`), `listing.listingId` |
| `/sell/inventory/v1/offer/{offerId}/publish` | POST | Đăng bán, trả `listingId` |

### 7.4 Đơn (D1)

| API | Method | Ghi chú |
|---|---|---|
| `/sell/fulfillment/v1/order` | GET | `limit`, `offset`, `filter` (vd `creationdate:[2026-10-01T00:00:00.000Z..]`). User mới: `total: 0` |

### 7.5 Tài chính (D4)

Host `apiz.sandbox.ebay.com`. Sandbox trả sẵn dữ liệu mẫu (giao dịch `SALE` của buyer `op_cc1`), không phải của shop nhóm.

| API | Method | Ghi chú |
|---|---|---|
| `/sell/finances/v1/transaction` | GET | `limit`, `offset`, `filter`. Từng giao dịch: `transactionId`, `orderId`, `transactionType`, `amount`, buyer |
| `/sell/finances/v1/payout` | GET | Các lần eBay chuyển tiền cho người bán |

**Chưa gọi thử:** giao hàng cho đơn (`POST /sell/fulfillment/v1/order/{orderId}/shipping_fulfillment`), hoàn tiền (`/sell/fulfillment/v1/order/{orderId}/issue_refund`), trả hàng (Post-Order API), cập nhật giá và tồn hàng loạt (`/sell/inventory/v1/bulk_update_price_quantity`).

## Nguồn

Truy cập 28/10/2026:
- [eBay: Authorization guide](https://developer.ebay.com/develop/guides/sell/authorization)
- [eBay: Getting user consent](https://developer.ebay.com/api-docs/static/oauth-consent-request.html)
- [eBay: Create a test Sandbox user](https://developer.ebay.com/api-docs/static/gs_create-a-test-sandbox-user.html)
- [eBay: Using eBay RESTful APIs](https://developer.ebay.com/develop/guides/sell/using-ebay-restful-apis)
- [eBay Community: Fulfillment scope 403](https://community.ebay.com/forum/orders-resolutions-and-feedback-api-57965/topic/in-oauth-scopes-there-is-fulfillment-permissionwhen-i-request-orders-return-403-466822/)
