# Lazada

Lazada Open Platform: [open.lazada.com](https://open.lazada.com). Gọi được API từ 27/10/2026. Lazada không có sandbox tách riêng: cho **mượn shop thử** có sẵn sản phẩm và đơn, và cấp token thẳng trên console. Danh sách API đã gọi được ở mục 7; huỷ đơn ở mục 9. App không nhận push vì không có chứng chỉ OV (mục 8, 10).

## 1. App của nhóm

App Console (`isvconsole.lazada.com`) → Development → App Management.

| | |
|---|---|
| Tên | `Commerio` |
| App Key | `143465` |
| Category | **Seller In-house APP** |
| Trạng thái | Testing |
| Callback URL | `https://116-118-6-7.sslip.io/` (staging) |
| Giới hạn | 10.000 lần gọi/ngày; access token 7 ngày, refresh token 30 ngày; tối đa 5 shop uỷ quyền (App Console, app đang Testing; tài liệu "Seller authorization" ghi chính sách ABA tối đa 60 shop) |
| Chính sách uỷ quyền | *Allow binding users to authorize*: chỉ seller có trong Authorized Seller Whitelist (cuối trang Manage) |

- Chính sách ABA (app tự phát triển) bắt chủ app điền email và mật khẩu Seller Center khi thêm shop vào whitelist trên App Console của Lazada; Commerio không bao giờ nhận mật khẩu. Bán cho doanh nghiệp khác thì đổi sang tài khoản developer Enterprise Commercial, chính sách ALA: seller tự đăng nhập trên trang Lazada và uỷ quyền, không cần whitelist (tra 28/10/2026).
- App Secret: trang Manage → **View**. Chỉ để trong `backend/.env`, không commit, không gửi qua chat.
- Chọn category **Seller In-house APP**. Các loại LazPay, Loyalty, IM Chat, Logistics không có quyền sản phẩm và đơn. App `Commerio_test` (loại LazPay) tạo nhầm, bỏ không dùng.

## 2. Shop thử và token

### 2.1 Mượn shop thử

Testing Tools → **Loan Test Account** → **Loan New Account** → chọn **Vietnam**.

| | Đang mượn (27/10/2026) |
|---|---|
| Seller | `VN33WH4M4S`, `seller_id` 200185074242, shop "Ngô gia phát 111" |
| Tài khoản seller | `LzdOp_VN_test@163.com` |
| Tài khoản buyer | `lzd.vn.a141e89d74@alitest.xyz`, buyer ID 200493680318 |
| Hết hạn | 01/11/2026 11:22 |

- Hết hạn thì mượn lại, lấy token mới. Shop mượn lần sau có thể khác mã.
- Shop thử **dùng chung** với developer khác: có sẵn hàng trăm sản phẩm và hàng nghìn đơn; thông tin khách bị Lazada che. Đừng sửa hay xoá sản phẩm của người khác.
- Không có mật khẩu. Nút **Login** cạnh tài khoản mở thẳng Seller Center của shop thử (đã vào được 28/10/2026). Đơn thử đổi trạng thái trong Seller Center: pending → packed ("print only" ở To Pack) → ready to ship → delivered; bước delivered chỉ đặt tay được với sản phẩm giao bằng "Shipped by Seller" (tài liệu chính thức "The Process of Creating Test Order", docId 121061, mục 2.2.2, 2.4). Mỗi app tạo tối đa 10 đơn thử/ngày; hết lượt thì trả tài khoản và mượn lại. Shop dùng chung: chỉ thao tác đơn thử của mình.

### 2.2 Lấy token

Testing Tools → **API Explorer**: Region Vietnam, App Key `Commerio`, API Path `/seller/get`, Method GET → **Get Token** → **Submit**. Response `"code": "0"` là token dùng được. Chép token vào `backend/.env`:

```
LAZADA_APP_KEY=143465
LAZADA_APP_SECRET=...
LAZADA_ACCESS_TOKEN=...
```

Luồng uỷ quyền chuẩn (`https://auth.lazada.com/oauth/authorize?...`) chỉ dùng cho **shop thật**: thêm seller vào whitelist (Seller ID, email, mật khẩu), seller mở link, đăng nhập, bấm Authorize, nhận `code` ở callback, đổi lấy token trong 30 phút bằng `/auth/token/create`. Script có sẵn lệnh `auth-url` và `token <code>` cho luồng này.

## 3. Cách gọi API

Endpoint Việt Nam: `https://api.lazada.vn/rest`. Mỗi request mang tham số chung:

| Tham số | Giá trị |
|---|---|
| `app_key` | `143465` |
| `timestamp` | Mili giây, lệch giờ UTC dưới 7.200 giây |
| `sign_method` | `sha256` |
| `access_token` | Token ở 2.2 |
| `sign` | Chữ ký, cách tính dưới đây |

```
sign = HEX_UPPER( HMAC_SHA256( app_secret, apiPath + k1 + v1 + k2 + v2 + ... ) )
```

`k, v` là mọi tham số trừ `sign`, xếp theo tên tăng dần; `apiPath` dạng `/order/get`. Tham số kiểu object (`packReq`, `readyToShipReq`…) truyền dạng chuỗi JSON. Thành công khi `code` là `"0"`.

### 3.1 API Explorer

Testing Tools → API Explorer: nhập API Path → **Get Parameters** → chọn Method → điền tham số → **Submit**. Explorer tự ký. Dùng để xem nhanh một API trả về gì.

### 3.2 Script của nhóm

Repo backend, thư mục `backend`, PowerShell:

```powershell
npm run smoke:lazada -- check
npm run smoke:lazada -- call GET /order/get order_id=533667506980318
npm run smoke:lazada -- call POST /order/package/rts 'readyToShipReq={"packages":[{"package_id":"FP..."}]}'
```

Chạy trong Git Bash phải đặt `MSYS_NO_PATHCONV=1` trước lệnh `call`, nếu không Git Bash đổi `/order/get` thành đường dẫn Windows và Lazada trả `InvalidApiPath`.

### 3.3 Postman

Environment có `app_key`, `app_secret`, `access_token`. URL dạng `https://api.lazada.vn/rest/order/get?order_id=...`. Dán vào **Scripts → Pre-request** của collection:

```js
const q = pm.request.url.query;
['app_key', 'timestamp', 'sign_method', 'access_token', 'sign'].forEach(k => q.remove(k));
q.add({ key: 'app_key', value: pm.environment.get('app_key') });
q.add({ key: 'timestamp', value: String(Date.now()) });
q.add({ key: 'sign_method', value: 'sha256' });
q.add({ key: 'access_token', value: pm.environment.get('access_token') });
const apiPath = '/' + pm.request.url.path.filter(p => p && p !== 'rest').join('/');
const params = {};
q.each(p => { if (!p.disabled) params[p.key] = pm.variables.replaceIn(p.value); });
const base = Object.keys(params).sort().reduce((s, k) => s + k + params[k], apiPath);
const sign = CryptoJS.HmacSHA256(base, pm.environment.get('app_secret')).toString(CryptoJS.enc.Hex).toUpperCase();
q.add({ key: 'sign', value: sign });
```

Request POST cũng để tham số ở tab Params; để trong body thì script không ký phần đó.

## 4. Đơn thử

Testing Tools → **Create Test Case** → Domain **ORDER** → Test Case Name → **Item** là `item_id` của một sản phẩm trong shop thử → số lượng. Tối đa 10 đơn/ngày mỗi app. Đơn thử thanh toán COD; sau khi tạo, bảng hiện `orderNo` và buyer.

Không phải `item_id` nào cũng đặt được:

| `item_id` | Kết quả |
|---|---|
| `13470282749` Kênh bán lazada hàng thường | **Đặt được** |
| `13353384825` Áo Polo Nam | "This product is currently sold out", dù API báo còn hàng |
| `1894252774` | `F_IC_SERVICE_QUERY_002`, không thuộc shop |

Lấy danh sách sản phẩm đang bán: `GET /products/get filter=live`.

Đơn đã tạo: `533667506980318` (27/10/2026 12:04), 1 món `533667507080318`, 110.000đ, COD, `pending`, chưa có kiện.

Theo [tài liệu đơn thử](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=121061), đơn đi được pending → packed → ready to ship → delivered, và nhánh ngược chỉ hoàn tiền hoặc trả hàng rồi hoàn tiền (thao tác ở tài khoản buyer và Seller Center). Bước pack và RTS làm bằng API, xem mục 7.4.

## 5. Đối chiếu với thiết kế `25`

| Điểm | Lazada | `25` |
|---|---|---|
| Đơn và kiện | Kiện (`package_id`, dạng `FP...`) chỉ sinh lúc pack, gắn với từng món | Đơn và kiện tách riêng: khớp |
| Một đơn nhiều kiện | Mỗi món mang `package_id` riêng | MVP nhận cách chia của sàn: khớp |
| Vận chuyển | Sàn chỉ định (`shipping_allocate_type: TFS`), gán LEX VN hoặc J&T VN | N6, sàn là nguồn sự thật cho giao vận: khớp |
| Trạng thái đơn | Mảng `statuses` gom trạng thái của các món | Đơn 4 trạng thái kèm cờ, trạng thái hiển thị suy từ kiện: adapter phải ánh xạ |
| Tiền | Có giao dịch phí theo đơn và payout theo kỳ (mục 7.6) | Sổ thu chi ước tính, thay bằng số quyết toán (10.1, 10.3): có nguồn dữ liệu |

## 6. Lỗi hay gặp

| Lỗi | Nghĩa |
|---|---|
| `IncompleteSignature` | Sai App Secret hoặc ký thiếu tham số |
| `InvalidApiPath` | Gõ sai path, hoặc Git Bash đổi path (3.2) |
| `InsufficientPermission` | App sai category hoặc nhóm API chưa Active |
| `IllegalAccessToken` | Token hết hạn hoặc của app khác: lấy lại ở API Explorer |
| `E207 SKU not exist` | `item_id` không thuộc shop |
| `30012 rts package not found` | Gọi API kiện khi đơn chưa pack hoặc chưa RTS |

## 7. API đã gọi được

Gọi bằng shop thử `VN33WH4M4S`, ngày 27/10/2026, tất cả trả `code: "0"`. Cột "Lệnh" dùng script ở 3.2; trên API Explorer thì điền đúng các tham số đó. Tham số chung (mục 3) không ghi lại.

### 7.1 Shop (C1 Gian hàng)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/seller/get` | GET | | `seller_id`, `short_code`, `name`, `email`, `location`, `status`, `verified`, `cb` (bán xuyên biên giới) |
| `/seller/metrics/get` | GET | | `main_category_id`, `main_category_name`, `response_rate` |
| `/rc/warehouse/get` | GET | | Danh sách kho, địa chỉ lấy hàng và trả hàng: `code` (vd `dropshipping`, `customerreturn`), `name`, `detailAddress`, `defaultAddress`, `status` (nằm trong `result.module[]`) |

App chỉ quản kho bán có `defaultAddress` (kho `customerreturn` không tính), không có thì `dropshipping` (commerio-backend#430): đọc tồn theo `multiWarehouseInventories` của đúng kho đó, đẩy tồn bằng `MultiWarehouseInventories` chỉ kho đó, bỏ món đơn có `warehouse_code` khác. Gọi thật 19/11/2026 trên shop thử (request_id 0be7128717950864111474526): 27 kho `ACTIVE`, `customerreturn` và `dropshipping` cùng `defaultAddress: true`, 25 kho khác `false`.

```powershell
npm run smoke:lazada -- call GET /seller/get
```

### 7.2 Sản phẩm và danh mục (C2 Listing, B1)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/products/get` | GET | `filter` (`all`, `live`, `inactive`, `deleted`, `pending`, `rejected`, `sold-out`), `limit` (≤ 50), `offset` | `total_products` (số **sản phẩm** khớp `filter`, không phải số SKU; `all` không gồm sản phẩm đã xoá; tài liệu chỉ có ở response mẫu, dạng chuỗi, gọi thật trả số; không có sản phẩm thì sàn bỏ trường; gọi thật 10/11/2026: `all` 305 = live 7 + inactive 236 + rejected 59 + sold-out 3, deleted 96), `products[]`: `item_id`, `primary_category`, `attributes` (tên, mô tả, thương hiệu…), `images` (mảng URL; gọi thật 09/11/2026, request_id 2141336017942314784832689; ví dụ trên open.lazada.com ghi chuỗi JSON của mảng), `status`, `skus[]` (có `Images`, thường rỗng) |
| `/product/item/get` | GET | `item_id` | Một sản phẩm, cùng cấu trúc như trên. `item_id` sai trả `E207 SKU not exist` |
| `/category/tree/get` | GET | `language_code=vi_VN` | Cây danh mục: `category_id`, `name`, `leaf`, `children` |
| `/category/attributes/get` | GET | `primary_category_id`, `language_code` | Thuộc tính của danh mục: `name`, `label`, `input_type`, `is_mandatory`, `is_sale_prop` (thuộc tính phân loại) |
| `/category/brands/query` | GET | `startRow`, `pageSize` | Thương hiệu: `brand_id`, `name`, `global_identifier` |
| `/product/category/suggestion/get` (`GetCategorySuggestion`) | GET | `product_name`, `image_url` (cả hai bắt buộc) | `categorySuggestions[]` tối đa 5: `categoryId`, `categoryName`, `categoryPath` (tiếng Anh, nối bằng `>`). Không đoán được: lỗi `701` |

Lazada không trả tổng số SKU của gian hàng: SKU chỉ có trong `products[].skus[]`, muốn đếm phải đọc hết các trang (50 sản phẩm mỗi trang; 50 sản phẩm đầu của shop thử có 125 SKU). Vì vậy lúc nối BE trả `remoteProductCount` = `total_products` (một lời gọi, `limit=1`) và `remoteSkuCount: null` (`21` mục 18.7.4).

Trường của một SKU trong `skus[]`, dùng để ghép SKU và đồng bộ tồn, giá:

| Trường | Nghĩa |
|---|---|
| `SkuId`, `SellerSku`, `ShopSku` | Mã SKU trên sàn, mã do shop đặt, mã hiển thị |
| `Status` | `active`, `inactive` |
| `price` | Giá bán |
| `quantity`, `Available` | Tồn và số bán được |
| `multiWarehouseInventories[]` | Tồn theo kho: `sellableQuantity`, `occupyQuantity`, `withholdQuantity`, `warehouseCode` |
| `package_weight`, `package_length`, `package_width`, `package_height` | Cân nặng, kích thước gói (sàn tính phí ship) |
| `saleProp` | Giá trị phân loại, vd `color_family`, `size` |

**Gợi ý category** (gọi thật trên shop thử 18/11/2026): 8/8 ca đề xuất đầu đúng, kể cả tên không dấu và tên ngắn.

| Tên sản phẩm | Đề xuất đầu |
|---|---|
| Áo thun nam cotton cổ tròn tay ngắn Basic | `7930` Men's Clothing>Tops>T-Shirts & Tanks |
| Giày sneaker nam vải canvas đế cao su Classic | `6371` Men's Shoes>Sneakers |
| Son thỏi lì mịn môi Velvet màu đỏ cam đất | `4640` Beauty>Makeup>Lips>Lipsticks |
| Cốc sứ men lam vẽ tay 350ml có quai cầm | `12787` Kitchenware & Tableware>Tableware>Drinkware>Cups, Mugs & Saucers |
| Ốp lưng iPhone 15 silicon chống sốc trong suốt | `15182` Electronics Parts & Accessories>Mobile & Tablet Accessories>Cases & Covers |
| Ví vải canvas nữ cầm tay mini nhiều ngăn | `14295` Bags and Travel>Women Bags>Wallets |
| Ao thun nu form rong oversize in hinh cute (không dấu) | `7932` Women's Clothing>Tops>T-Shirts |
| Áo thun Oversize (16 ký tự) | `7932` Women's Clothing>Tops>T-Shirts |

Đường dẫn trả về bằng tiếng Anh, khác tên tiếng Việt của `/category/tree/get` với `language_code=vi_VN`: app hiện đường dẫn theo cây đã đồng bộ, ghép bằng `categoryId`.

```powershell
npm run smoke:lazada -- call GET /products/get filter=live limit=50 offset=0
npm run smoke:lazada -- call GET /category/attributes/get primary_category_id=11920 language_code=vi_VN
```

### 7.3 Đơn (D1 Đơn bán)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/orders/get` | GET | `created_after` **bắt buộc** (hoặc `update_after`), dạng `2026-10-01T00:00:00+07:00`; `status`; `limit` (≤ 100); `offset` | `countTotal`, `orders[]`: `order_id`, `statuses[]`, `price`, `payment_method`, `items_count`, `created_at`, `updated_at`, `warehouse_code`, `address_shipping` (bị che) |
| `/order/get` | GET | `order_id` | Một đơn, cùng trường như trên |
| `/order/items/get` | GET | `order_id` | Món trong đơn: `order_item_id`, `sku`, `name`, `status`, `item_price`, `shipping_type`, `shipment_provider`, `package_id`, `tracking_code` |
| `/orders/items/get` | GET | `order_ids` dạng `[id1,id2]`, **tối đa 50 đơn** mỗi lần ([GetMultipleOrderItems](https://open.lazada.com/apps/doc/api?path=%2Forders%2Fitems%2Fget): "No more than 50 at a time"; quá thì lỗi `E038`) | `data[]`: `{ order_id, order_number, order_items[] }`, món cùng trường như `/order/items/get` **trừ `product_id`** |

**Kéo đơn theo lô** (commerio-backend#267, đo trên shop thử 06/11/2026). Thông tin đơn lấy luôn từ phần tử `orders[]` của `/orders/get`, món lấy bằng `/orders/items/get`. Với 120 đơn còn mở: gọi từng đơn hết 278 lần (`/order/get` + `/order/items/get`, cộng các lần thử lại do `SellerCallLimit`), mất 70 giây; theo lô hết 3–4 lần, mất 2–4 giây. Cả hai cách đều cần 3 lần gọi `/orders/get` để liệt kê. So hai cách trên cùng 118 đơn (2 đơn đổi giữa hai lần gọi), chỗ khác nhau:
- `/orders/items/get` không có `product_id`. Phần trước dấu `_` của `shop_sku` bằng `product_id` ở cả 204/204 món, nên adapter lấy mã sản phẩm từ đó.
- `/orders/get` có lọc `status` thì `statuses` chỉ còn đúng trạng thái đã lọc. Ví dụ đơn `511502000380318`: `/order/get` trả `["canceled","pending"]`, `/orders/get?status=pending` trả `["pending"]`, không lọc thì trả đủ. Lượt đơn còn mở (luôn lọc `status`) vì vậy lấy trạng thái đơn từ trạng thái các món, bỏ trùng. 118/120 đơn ra đúng tập trạng thái của `/order/get`. Thứ tự có thể khác: 2 đơn `/order/get` trả `pending,packed` trong khi món theo thứ tự `packed, pending`.
- Địa chỉ, tên, số điện thoại bị che theo cách khác nhau ở 17/118 đơn. Ví dụ `/order/get` trả `V**v`, `/orders/get` trả `V***v`; điện thoại `84********88` so với `8**8`. Cả hai đều đã che, không cách nào lộ thêm dữ liệu.
- Mọi trường khác giống hệt, gồm số món: 204 món ở cả hai cách.
- Tài liệu không nêu giới hạn tần suất riêng của hai API này; chỉ có hạn mức theo ngày của app (mục 11.6).

`status` của đơn gặp trong shop thử: `pending`, `confirmed`, `packed`, `ready_to_ship`, `delivered`, `canceled`, `shipped_back_success`.

```powershell
npm run smoke:lazada -- call GET /orders/get created_after=2026-10-01T00:00:00+07:00 status=pending limit=20
npm run smoke:lazada -- call GET /order/items/get order_id=533667506980318
```

### 7.4 Kiện và vận chuyển (D2 Kiện)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/order/shipment/providers/get` | GET | `getShipmentProvidersReq`: `{"orders":[{"order_id":"...","order_item_ids":["..."]}]}` | `shipping_allocate_type` (`TFS`: sàn tự chọn đơn vị vận chuyển), `shipment_providers[]` (rỗng với shop thử), `platform_default` |
| `/logistic/order/trace` | GET | `order_id` | Hành trình theo kiện: `ofc_package_id`, `tracking_number`, `logistic_detail_info_list[]` (`status_code`, `detail_type`, `description`, `event_time` mili giây). App dùng để lấy mốc (rời kho, giao xong) và lý do giao không thành (`description`), không lấy trạng thái (`status_code` chưa có tài liệu); `detail_type` đọc theo bảng trạng thái món. Khớp kiện theo `ofc_package_id` rồi `tracking_number`. Kéo đơn gọi ngoài giao dịch, chỉ cho đơn có món sau bàn giao; lỗi chỉ ghi log (commerio-backend#199 phần c) |

```powershell
npm run smoke:lazada -- call GET /logistic/order/trace order_id=520211210580318
```

Ngày 13/11/2026, gọi `GET /order/package/document/get` với `getDocumentReq` gồm `doc_type: PDF` và `packages` chứa `package_id` của kiện đã báo sẵn sàng. `result.data.pdf_url` là URL ký OSS có hạn khoảng 14 ngày. Tải không cần đăng nhập, HTTP 200 `application/pdf`, 156 855 byte, mở đầu `%PDF-1.4` (request_id `0b803a6517945323507881094`). API cũ `/order/document/get` với `doc_type=shippingLabel` trả `text/html` (request_id `0baf58d017945323488813116`).

**Chưa gọi thử** (đã đọc tài liệu, đổi trạng thái đơn):

| API | Method | Tham số |
|---|---|---|
| `/order/fulfill/pack` | POST | `packReq`: `{"pack_order_list":[{"order_id":"...","order_item_list":["..."]}],"delivery_type":"dropship","shipping_allocate_type":"TFS"}`. Trả `package_id`, `tracking_number`, `shipment_provider` cho từng món |
| `/order/package/rts` | POST | `readyToShipReq`: `{"packages":[{"package_id":"FP..."}]}` |
| `/order/package/sof/delivered` | POST | Chỉ cho hàng shop tự giao |

### 7.5 Trả hàng (D3 Yêu cầu trả)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/reverse/getreverseordersforseller` | GET | `page_size`, `page_no` | `total`, `items[]`: `reverse_order_lines[]` gồm sản phẩm, `is_need_refund`, lý do trả, thời điểm tạo |

Shop thử có 1.031 yêu cầu trả. Chưa gọi thật API xử lý yêu cầu (`/order/reverse/return/update`). Theo tài liệu ReverseOrderReturnUpdate (đọc 24/11/2026), người bán quyết sau khi hàng về: `confirmDelivery` → kiểm hàng → `agreeRefund` hoặc `refuseRefund`, rồi Lazada hoàn tiền (dòng sang `REFUND_PENDING`, sau đó `REFUND_SUCCESS`). App gửi `agreeRefund` cho mọi dòng sau khi phiếu kiểm hàng hoàn đã ghi sổ và không dòng nào thiếu, sai mẫu hay hỏng; có thì yêu cầu bật Cần xử lý, người bán quyết trên Seller Center (commerio-backend#437). App không gửi `refuseRefund`: hàng về thiếu hay sai thì người bán từ chối trên Seller Center. Lỗi E0114 là yêu cầu đã được xử lý.

**Ảnh minh chứng khi từ chối** (commerio-backend#437, tài liệu ReverseOrderReturnUpdate và ReverseOrderOnlyRefundDecide đọc 20/11/2026):

- `/order/reverse/return/update` nhận `image_info` là chuỗi JSON `[{"name":"…","url":"…"}]`. Ảnh bắt buộc khi `refuseRefund` (E0110). Tài liệu ghi ảnh là tuỳ chọn khi `refuseReturn`, nhưng app vẫn bắt ít nhất một ảnh: lệnh từ chối không ảnh bị trả mã 6, mã này không có trong danh sách lỗi của tài liệu (commerio-backend#437).
- `/order/reverse/onlyrefund/seller/decide` nhận `image_info_list` là chuỗi JSON `[{"file_url":"…","file_name":"…"}]`, bắt buộc khi `startDispute`.
- Hai trường đều là URL, không phải tệp tải lên. App đưa ảnh của người dùng (bucket riêng, link ký 15 phút) lên Lazada bằng `/image/migrate` (chỉ nhận JPG, PNG) rồi gửi URL Lazada trả về. Chưa gọi thật: shop thử chưa có yêu cầu đang chờ người bán.

**Trạng thái dòng đơn ngược (quan sát, commerio-backend#436)**

Tài liệu GetReverseOrdersForSeller, GetReverseOrderDetail (đọc 20/11/2026) không liệt kê giá trị hai trường này; bảng theo các cặp gặp ở shop thử VN33WH4M4S ngày 18/11/2026. Dòng đơn ngược có `sla` (mili giây), app đọc làm hạn người bán trả lời khi yêu cầu còn chờ người bán; chưa đối chiếu với Seller Center.

| `reverse_status` | `ofc_status` gặp | App ánh xạ |
|---|---|---|
| `REQUEST_INITIATE` | (trống) | `requested` |
| `SELLER_AGREE_RETURN` | (trống) | `awaiting_return` |
| `BUYER_RETURN_ITEM` | (trống), `INFO_ST_DRIVER_ASSIGNED` | `awaiting_return` |
| `BUYER_RETURN_ITEM` | `INFO_ST_RETURN_RTM_DELIVERED` | `received` (vẫn chờ kho quét) |
| `BUYER_RETURN_ITEM` | `RETURN_CANCELED` | chưa ánh xạ, Cần xử lý (chưa rõ ai huỷ chiều về; người mua huỷ thì sẽ là `closed`) |
| `SELLER_REJECT_RETURN`, `REQUEST_REJECT`, `REFUND_REJECT` | (trống), `RETURN_CANCELED` | `rejected` |
| `REQUEST_CANCEL`, `CANCEL_SUCCESS` | (trống), `RETURN_CANCELED` | `closed` (khách huỷ) |
| `REFUND_PENDING` | (trống), `INFO_ST_DRIVER_ASSIGNED` | `awaiting_return`; chỉ hoàn tiền (`ONLY_REFUND`) thì `requested` |
| `REFUND_PENDING` | `INFO_ST_RETURN_RTM_DELIVERED` | `received` |
| `REFUND_SUCCESS` | (trống), `RETURN_CANCELED` | `refund_only` |
| `REFUND_SUCCESS` | `INFO_ST_RETURN_RTM_DELIVERED` | `received` (trả hàng) |

### 7.6 Tài chính (D4 Đối soát)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/finance/transaction/details/get` | GET | `start_time`, `end_time` (dạng `2026-10-01`), `limit` | Từng khoản phí, thu: `transaction_date`, `amount`, `fee_name`, `fee_type`, `transaction_type`, `paid_status`, `WHT_amount` (thuế khấu trừ), `transaction_number` |
| `/finance/payout/status/get` | GET | `created_after` (dạng `2026-09-01`) | Kỳ quyết toán: `item_revenue`, `fees_total`, `refunds`, `subtotal1`, `subtotal2`, `payout`, `created_at` |

Hai API này là nguồn số thực cho sổ thu chi và đối soát (`25` §10.1, §10.3).

```powershell
npm run smoke:lazada -- call GET /finance/transaction/details/get start_time=2026-10-01 end_time=2026-10-27 limit=20
```

## 8. Push (Message Service): không dùng

Chốt 31/10/2026: app **không nhận push** của Lazada. Lazada chỉ đẩy tới HTTPS dùng chứng chỉ OV hoặc EV; chứng chỉ này cấp cho tổ chức có đăng ký kinh doanh, nhóm không xin được (mục 10). commerio-backend#133 (push) và #135 (chứng chỉ) đã đóng.

Đơn và trạng thái về bằng **kéo định kỳ** (commerio-backend#105): mỗi 5 phút cho mọi gian hàng `active`, lấy đơn cập nhật sau mốc lần trước lùi 2 phút, cũ trước, trang 100; đơn không mới hơn bản đã lưu thì bỏ qua; sàn lỗi giữa chừng thì mốc dừng ở đơn cuối đã xong. Mất uỷ quyền phát hiện khi làm mới token hoặc gọi API bị từ chối, không chờ tin push.

Để tham khảo nếu sau này có chứng chỉ, tài liệu "Lazada Push Mechanism" (truy cập 30/10/2026) ghi:
- Header `Authorization` = `hex( HMAC_SHA256( app_secret, app_key + rawBody ) )`.
- Phải trả 200 trong 500 ms; không ack thì gửi lại 30 phút một lần, tối đa 12 lần.
- Giao ít nhất một lần, có thể trùng, không bảo đảm thứ tự; tin chỉ báo có thay đổi, phải gọi `/order/get` lấy chi tiết.
- Chỉ có tin đơn và đơn ngược, chưa có tin sản phẩm, tồn.
- Khuyến nghị nhận push và vẫn kéo tần suất thấp để bù.

## 9. Huỷ đơn và duyệt huỷ

**Chưa gọi thử.** Lấy từ API Reference.

### 9.1 Shop huỷ

| Bước | API | Method | Tham số | Ghi chú |
|---|---|---|---|---|
| 1 | `/order/reverse/cancel/validate` | GET | `order_id`, `order_item_id_list` | Trả các lý do được phép (`reason_id`, tên). Đơn không còn huỷ được thì trả lỗi |
| 2 | `/order/reverse/cancel/create` | GET | `order_id`, `order_item_id_list`, `reason_id` | Tạo đơn ngược loại CANCEL. Đơn sang `canceled` khi sàn xác nhận |

Trong app: `GET /sales/orders/:id/cancel-reasons` gọi bước 1, `POST /sales/orders/:id/platform-cancel` gọi bước 2 (`21` §19.3). Đơn mang cờ `cancelling` tới khi sàn xác nhận.

### 9.2 Khách xin huỷ

Dòng đơn có `is_cancel_pending` hoặc `need_cancel_confirm`, hoặc có đơn ngược loại CANCEL do khách tạo. App bật cờ `cancel_requested`; shop chọn đồng ý hoặc từ chối, BE gọi `InitReverseOrderCancelDecide`. Route: `POST /sales/orders/:id/cancel-request` (`21` §19.3).

Đơn ngược loại CANCEL thuộc đơn bán (D1), không vào bảng yêu cầu trả (D3).

### 9.3 Trạng thái đơn

`status` của `/orders/get` có 20 giá trị. App lưu giá trị gốc vào `raw_marketplace_status`, ánh xạ trong `marketplaces/lazada.ts` (commerio-backend#105):

| Nhóm | Giá trị |
|---|---|
| Chờ, đang xử lý | `unpaid`, `pending`, `topack`, `toship`, `packed`, `ready_to_ship` |
| Đang giao, đã giao | `shipping`, `shipped`, `delivered` |
| Huỷ, trả | `canceled`, `returned`, `failed`, `failed_delivery` |
| Mất, hỏng | `lost`, `lost_by_3pl`, `damaged_by_3pl`, `package_scrapped` |
| Hoàn về | `shipped_back`, `shipped_back_success`, `shipped_back_failed` |

## 10. Chứng chỉ OV cho push: không làm

Lazada không nhận chứng chỉ DV (Let's Encrypt, ZeroSSL, Cloudflare Universal, AWS ACM) và không nhận chứng chỉ tự ký. OV phải xác minh một tổ chức có đăng ký kinh doanh; cá nhân hay nhóm sinh viên không xin được. Nhóm không có tổ chức đứng tên nên bỏ (commerio-backend#135, đóng 31/10/2026).

## 11. Kết quả thử trên shop thử VN (03/11/2026)

App Commerio (143465), shop thử mượn ở App Console. Gọi qua API Explorer. Token không ghi ở đây.

### 11.1 Hạn trả hàng

Đơn 530326804480318 (1 áo thun, SOF): đóng gói, `/order/package/rts`, `/order/package/sof/delivered`.
- `/order/get` sau khi giao: `statuses: ["delivered"]`, không có trường hạn trả hay ngày giao. `updated_at` đổi theo mọi cập nhật nên không dùng làm mốc giao.
- `/order/items/get`: `status: delivered`, `return_status` rỗng, `sla_time_stamp` rỗng.
- Mốc giao lấy ở `/logistic/order/trace`: dòng `detail_type: "delivered"`, `status_code: "1400"`, `event_time` (mili giây). API này "only available in the state after ready to ship".
- Yêu cầu trả lấy ở `/reverse/getreverseordersforseller`: mỗi dòng có `trade_order_line_id`, `reverse_status` (bảng ở §7.5), `ofc_status`, `is_dispute`, `return_order_line_gmt_create`, `sla`. Không có trường hạn trả của khách (`sla` là hạn người bán trả lời yêu cầu).

Kết luận: adapter khai `returnWindow: 'days'`; hạn trả = `event_time` của dòng delivered + `Shop.returnWindowDays` (`21` §18.4, §19).

### 11.2 Tách kiện

- Mỗi đơn vị hàng là một dòng có `order_item_id` riêng. Đơn 2 hộp cùng SKU cho ra 2 dòng, không phải 1 dòng số lượng 2.
- `/order/fulfill/pack` với một dòng thì đóng gói được dòng đó: ra `package_id` và vận đơn riêng; dòng còn lại vẫn `pending`. Đóng gói tiếp dòng thứ hai ra kiện thứ hai (đơn thử 533770542880318, 530304044880318).
- Vậy người bán tách được đến từng đơn vị, kể cả cùng SKU, bằng cách chọn dòng khi đóng gói. Không có API "split" riêng. Adapter khai `splitLevel: 'unit'`.
- Sàn chia lại kiện: phát hiện qua `package_id` theo dòng ở `/order/items/get`.
- **Thử trọn luồng app trên staging (18/11/2026, commerio-backend#205):** đơn thử 530885642680318 (Create Test Case, 2 món: DEMO-0004-DEN, DEMO-0005-DEN, gói `standard`, COD) về app thành một kiện KH-000224 đã giữ hàng. Tách DEMO-0005-DEN sang KH-000225 trong app (không gọi sàn). Đóng gói KH-000224: `/order/items/get` thấy món DEMO-0004-DEN `packed`, `package_id` FP070211667900517, vận đơn JNTMP0043826585VNA; món còn lại vẫn `pending`, chưa có kiện (request_id 2140eb3e17950128297566171). Lượt kéo đơn sau đó (đơn đã đổi `updated_at`) giữ nguyên hai kiện, không bật Cần xử lý (D2-S04). Đóng gói KH-000225 ra FP070211667894485, vận đơn JNTMP0043826738VNA (214ee32317950129844055781). Báo sẵn sàng giao từng kiện: hai món `ready_to_ship`; `/order/package/document/get` cho hai kiện trả `pdf_url` (d742e42a17950130968936273).

### 11.3 Huỷ một phần

- Huỷ một dòng trong Seller Center tạo một yêu cầu sau bán. Khi yêu cầu đó còn mở thì huỷ dòng còn lại bị chặn ("This order already has an active or completed after-sales request").
- Huỷ nhiều dòng phải gửi một lần: `/order/reverse/cancel/create` nhận `order_item_id_list`, `reason_id` lấy từ `/order/reverse/cancel/validate`.

### 11.4 Ẩn, hiện listing

Sản phẩm 13501614866, SKU 117545122341:
- `/product/deactivate` đưa SKU sang `inactive`, SKU còn lại của sản phẩm vẫn `active`.
- `/product/update` với `Status: active` của SKU trả `item_status: Active`, không qua Pending QC; giá và tồn giữ nguyên ([UpdateProduct](https://open.lazada.com/apps/doc/doc?nodeId=30715&docId=121228): "Status … One of the following values: 'active','inactive' or 'deleted'").
- Tác dụng phụ: sau update, thuộc tính sản phẩm có thêm `delivery_option_standard: "Yes"` và `Delivery_Option_Instant: "Yes"`. Adapter phải đọc thuộc tính giao hàng hiện có và gửi kèm khi update.

### 11.5 Đơn còn mở, giao không thành công

- Đơn còn mở cho `listOpenOrders` (`21` §18.2): theo enum trạng thái của `/orders/get` (`unpaid`, `pending`, `packed`, `topack`, `toship`, `ready_to_ship`, `shipped`). Lazada không có tín hiệu "hết thời gian khách được huỷ"; `cancel_trigger_time` là hạn người bán trả lời yêu cầu huỷ.
- Giao không thành công: không có mã lý do riêng. App nhận biết theo trạng thái món (`failed_delivery`/`failed` → `delivery_failed`, `shipped_back` → `returning`, `shipped_back_success`/`returned` → kiện vẫn `returning` chờ kho quét) và `cancel_return_initiator = cancellation-failed Delivery` của món huỷ (→ `returning`; commerio-backend#199 phần c). Chưa thử trên shop thử.
- `ofc_package_id` của trace trùng `package_id` (`FP…`) của món, `tracking_number` trùng `tracking_code`; `detail_type` gặp được trên shop thử và phí ship: mục 11.7 (thử 13/11/2026). Ca giao không thành công vẫn chưa thử được (shop thử chỉ đi tới delivered, mục 2.1).

### 11.6 Token và hạn mức

- Refresh token hết hạn sau 50 ngày, "cannot be refreshed using the RefreshAccessToken API" ([Seller authorization introduction](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=108260)).
- App ở trạng thái Testing: "shorter access token validity period" và "limited to 10,000 API calls per day" ([Test your application](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=108055)). Hạn mức gắn với app, mọi công ty cộng chung (`21` §14.5). Kéo đơn 5 phút là 288 lượt một ngày cho mỗi gian hàng; đối chiếu tồn 15 phút cũng tính vào hạn mức này.

### 11.7 Hành trình kiện và phí ship (13/11/2026, commerio-backend#300)

Gọi bằng `npm run smoke:lazada -- call`, shop thử `VN33WH4M4S`, chỉ đọc.

**Trace khớp kiện theo `ofc_package_id`.** Đơn 530326804480318 (1 món, SOF, đã giao ở mục 11.1):

| API | Mã kiện | Mã vận đơn | request_id |
|---|---|---|---|
| `/logistic/order/trace` | `ofc_package_id: FP070211659297364` | `tracking_number: SOF_FP070211659297364` | 2140eb3617945288367065696 |
| `/order/items/get` | `package_id: FP070211659297364` | `tracking_code: SOF_FP070211659297364` | 2140eb3e17945288382193746 |

Mẫu `result.module[0].package_detail_info_list[0].logistic_detail_info_list` (bỏ `proof_images`, `receive_time`):

```json
[
  { "status_code": "1200", "detail_type": "ready_to", "title": "Hoàn tất đóng gói", "description": "Kiện hàng của bạn đã hoàn tất đóng gói và sẵn sàng bàn giao cho đơn vị vận chuyển ", "event_time": 1793695244316 },
  { "status_code": "1400", "detail_type": "delivered", "title": "Giao hàng thành công", "description": "Kiện hàng của bạn đã được giao thành công", "event_time": 1793695248534 }
]
```

- `detail_type` gặp được: `ready_to` (`1200`) và `delivered` (`1400`). `ready_to` không có trong bảng trạng thái món nên app bỏ dòng đó; mốc trước bàn giao không dùng. Đơn SOF không có mốc rời kho riêng: giờ bàn giao lấy sự kiện sau bàn giao sớm nhất, ở đây là `delivered`.
- Chưa gặp `shipped`, `failed_delivery`, `shipped_back*` trong trace: shop thử không dựng được đơn đi qua đơn vị vận chuyển hay giao không thành công. App đọc các mốc đó theo bảng trạng thái món như dự đoán; ca này kiểm bằng fixture.

**`shipping_fee` là số khách trả, sau giảm.** Quét 23 trang đầu `/orders/get` của shop thử (2.300 đơn mới nhất trên 8.877, `sort_by=created_at`, request_id trang đầu 2101563f17945288681183890), xem 227 đơn: 34 đơn shop trợ ship (trang đầu), 13 đơn sàn trợ ship, 180 đơn khách trả đủ. **Cả 227** đúng `shipping_fee = shipping_fee_original − shipping_fee_discount_platform − shipping_fee_discount_seller`; mọi đơn có trợ đều trợ trọn phí.

| Đơn | `shipping_fee_original` | `…_discount_platform` | `…_discount_seller` | `shipping_fee` |
|---|---|---|---|---|
| 523495858410175 | 32800 | 32800 | 0 | 0 |
| 533858527080318 (`/order/get`, request_id 212a7eaa17945289394906628) | 32700 | 0 | 32700 | 0 |
| 530295738880318 | 16500 | 0 | 0 | 16500 |

Kết luận: công thức tiền ship của `package_delivered` (`21` §11.2) đúng với Lazada: `shippingIncome = shipping_fee` (khách trả), `shippingCost = shipping_fee_original`, trợ ship sàn vào `platformSubsidy`. Shop trợ ship thì `shipping_fee_discount_seller` là phần shop chịu, không cộng vào `platformSubsidy`. Chưa gặp đơn trợ ship một phần; đẳng thức trên đúng cho mọi đơn đã xem.

### 11.8 Đóng gói, RTS, vận đơn và đơn SOF (19/11/2026, commerio-backend#239)

Gọi bằng `npm run smoke:lazada -- call`, shop thử `VN33WH4M4S`, hai đơn tạo bằng Create Test Case (ô Item nhận **mã sản phẩm**; nhập mã SKU thì `F_IC_SERVICE_QUERY_002`). Gọi thẳng API, không qua app; staging kéo hai đơn về ở lượt sau.

**Đơn thường** 534360999580318 (DEMO-0004-DEN, món 534360999680318, `shipping_provider_type: standard`, `delivery_option_sof: 0`):

| Bước | Kết quả | request_id |
|---|---|---|
| `/order/shipment/providers/get` | `shipping_allocate_type: TFS`, `shipment_providers: []` | d742e42a17950931074446797 |
| `/order/fulfill/pack` (TFS, `dropship`) | kiện FP070211667966964, vận đơn JNTMP0043843683VNA, J&T VN | 2101559517950931202192027 |
| `/order/package/document/get` **trước RTS** | `success: true`, có `pdf_url` | 0babf4c817950931301642182 |
| `/order/package/rts` | `packages[].item_err_code: "0"` | 0b803a6517950931598665643 |
| `/order/package/document/get` sau RTS | `success: true`, có `pdf_url` | 0bb4a98017950931630596360 |

Mẫu `result` của pack (một món):

```json
{
  "data": {
    "pack_order_list": [{
      "order_id": 534360999580318,
      "order_item_list": [{
        "order_item_id": 534360999680318, "msg": "success", "item_err_code": "0",
        "tracking_number": "JNTMP0043843683VNA", "shipment_provider": "J&T VN",
        "package_id": "FP070211667966964", "retry": false
      }]
    }]
  },
  "success": true
}
```

Mẫu `result` của RTS: `{ "data": { "packages": [{ "msg": "success", "item_err_code": "0", "package_id": "FP070211667966964", "retry": false }] }, "success": true }`. Vận đơn: `{ "data": { "file": "<base64 của một iframe trỏ tới PDF>", "pdf_url": "https://sellercenter.lazada.vn/oss/galaxy/proxy/…/PDF/<uuid>?<ký>", "doc_type": "PDF" }, "success": true }`. `order_id`, `order_item_id` là số (tài liệu ghi chuỗi).

Kết luận: vận đơn có ngay khi đóng gói, in được trước RTS; app in theo "kiện có mã kiện sàn và mã vận đơn" (`21` §19.3), không bắt báo sẵn sàng giao trước.

**Đơn SOF** 534378300880318 (TT-0021-TRA-VAI, sản phẩm 13517112185, `shipping_provider_type: seller_own_fleet`, `delivery_option_sof: 1`): nhà vận chuyển TFS; pack ra kiện FP070211668018387 với vận đơn `SOF_FP070211668018387`, `shipment_provider: "Delivered by Seller"` (0baf8cf917950932593821906); RTS thành công (0b803a6517950932751354758). `/order/package/document/get` bị từ chối ở mọi bước:

```json
{ "result": { "error_msg": "not support operation for  sof order", "data": {}, "success": false, "error_code": "50008" }, "code": "0" }
```

Trước RTS 0bb4a98017950932714583794, sau RTS 0bafca0117950932788822131, đơn SOF đã giao 530326804480318 (§11.1) 0bb4a58b17950929694468551. Lazada không cấp vận đơn cho đơn SOF (người bán tự giao, in phiếu giao của shop); app đổi 50008 sang 409 `document_not_supported`, chỉ ở in vận đơn (`21` §19.3). Đây là lỗi kho gặp ở KH-000123 (test đêm 18/11/2026, KH-B03).

## Nguồn

Truy cập 27/10/2026:
- [Seller authorization introduction](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=108260)
- [Test your application](https://open.lazada.com/apps/doc/doc?nodeId=10432&docId=108444)
- [The Process of Creating Test Order](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=121061)
- [API Reference](https://open.lazada.com/apps/doc/api)

Truy cập 28/10/2026:
- [Lazada Push Mechanism](https://open.lazada.com/apps/doc/doc?nodeId=29524&docId=120168)
- [OrderCancelValidate](https://open.lazada.com/apps/doc/api?path=%2Forder%2Freverse%2Fcancel%2Fvalidate), [InitReverseOrderCancel](https://open.lazada.com/apps/doc/api?path=%2Forder%2Freverse%2Fcancel%2Fcreate)

Truy cập 06/11/2026:
- [GetOrders](https://open.lazada.com/apps/doc/api?path=%2Forders%2Fget), [GetMultipleOrderItems](https://open.lazada.com/apps/doc/api?path=%2Forders%2Fitems%2Fget)

Truy cập 10/11/2026 và 11/11/2026:
- [GetProducts](https://open.lazada.com/apps/doc/api?path=%2Fproducts%2Fget)
