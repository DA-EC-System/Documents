# Lazada

Lazada Open Platform: [open.lazada.com](https://open.lazada.com). Gọi được API từ 27/10/2026. Lazada không có sandbox tách riêng: cho **mượn shop thử** có sẵn sản phẩm và đơn, và cấp token thẳng trên console. Danh sách API đã gọi được ở mục 7; push, huỷ đơn và chứng chỉ ở mục 8–10.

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
| Tiền | Có giao dịch phí theo đơn và payout theo kỳ (mục 7.6) | Sổ tiền ước tính, thay bằng số quyết toán (10.1, 10.3): có nguồn dữ liệu |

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
| `/rc/warehouse/get` | GET | | Danh sách kho, địa chỉ lấy hàng và trả hàng: `code` (vd `dropshipping`, `customerreturn`), `name`, `detailAddress`, `defaultAddress`, `status` |

```powershell
npm run smoke:lazada -- call GET /seller/get
```

### 7.2 Sản phẩm và danh mục (C2 Listing, B1)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/products/get` | GET | `filter` (`all`, `live`, `inactive`…), `limit` (≤ 50), `offset` | `total_products`, `products[]`: `item_id`, `primary_category`, `attributes` (tên, mô tả, thương hiệu…), `skus[]` |
| `/product/item/get` | GET | `item_id` | Một sản phẩm, cùng cấu trúc như trên. `item_id` sai trả `E207 SKU not exist` |
| `/category/tree/get` | GET | `language_code=vi_VN` | Cây danh mục: `category_id`, `name`, `leaf`, `children` |
| `/category/attributes/get` | GET | `primary_category_id`, `language_code` | Thuộc tính của danh mục: `name`, `label`, `input_type`, `is_mandatory`, `is_sale_prop` (thuộc tính phân loại) |
| `/category/brands/query` | GET | `startRow`, `pageSize` | Thương hiệu: `brand_id`, `name`, `global_identifier` |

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

`status` của đơn gặp trong shop thử: `pending`, `confirmed`, `packed`, `ready_to_ship`, `delivered`, `canceled`, `shipped_back_success`.

```powershell
npm run smoke:lazada -- call GET /orders/get created_after=2026-10-01T00:00:00+07:00 status=pending limit=20
npm run smoke:lazada -- call GET /order/items/get order_id=533667506980318
```

### 7.4 Kiện và vận chuyển (D2 Kiện)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/order/shipment/providers/get` | GET | `getShipmentProvidersReq`: `{"orders":[{"order_id":"...","order_item_ids":["..."]}]}` | `shipping_allocate_type` (`TFS`: sàn tự chọn đơn vị vận chuyển), `shipment_providers[]` (rỗng với shop thử), `platform_default` |
| `/logistic/order/trace` | GET | `order_id` | Hành trình theo kiện: `ofc_package_id`, `tracking_number`, `logistic_detail_info_list[]` (`status_code`, `detail_type`, `description`) |

```powershell
npm run smoke:lazada -- call GET /logistic/order/trace order_id=520211210580318
```

**Chưa gọi thử** (đã đọc tài liệu, đổi trạng thái đơn):

| API | Method | Tham số |
|---|---|---|
| `/order/fulfill/pack` | POST | `packReq`: `{"pack_order_list":[{"order_id":"...","order_item_list":["..."]}],"delivery_type":"dropship","shipping_allocate_type":"TFS"}`. Trả `package_id`, `tracking_number`, `shipment_provider` cho từng món |
| `/order/package/rts` | POST | `readyToShipReq`: `{"packages":[{"package_id":"FP..."}]}` |
| `/order/document/get` | GET | `doc_type=shippingLabel`, `order_item_ids=[...]`. Đơn chưa RTS trả `30012 rts package not found` |
| `/order/package/sof/delivered` | POST | Chỉ cho hàng shop tự giao |

### 7.5 Trả hàng (D3 Yêu cầu trả)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/reverse/getreverseordersforseller` | GET | `page_size`, `page_no` | `total`, `items[]`: `reverse_order_lines[]` gồm sản phẩm, `is_need_refund`, lý do trả, thời điểm tạo |

Shop thử có 1.031 yêu cầu trả. Chưa thử API xử lý yêu cầu (`/order/reverse/return/update`).

### 7.6 Tài chính (D4 Đối soát)

| API | Method | Tham số | Trả về |
|---|---|---|---|
| `/finance/transaction/details/get` | GET | `start_time`, `end_time` (dạng `2026-10-01`), `limit` | Từng khoản phí, thu: `transaction_date`, `amount`, `fee_name`, `fee_type`, `transaction_type`, `paid_status`, `WHT_amount` (thuế khấu trừ), `transaction_number` |
| `/finance/payout/status/get` | GET | `created_after` (dạng `2026-09-01`) | Kỳ quyết toán: `item_revenue`, `fees_total`, `refunds`, `subtotal1`, `subtotal2`, `payout`, `created_at` |

Hai API này là nguồn số thực cho sổ tiền và đối soát (`25` §10.1, §10.3).

```powershell
npm run smoke:lazada -- call GET /finance/transaction/details/get start_time=2026-10-01 end_time=2026-10-27 limit=20
```

## 8. Push (Message Service)

Lazada đẩy tin về app khi đơn hoặc đơn ngược đổi trạng thái. App dùng push làm nguồn chính và vẫn kéo định kỳ để bù (commerio-backend#133). **Chưa thử**: cần URL có chứng chỉ OV/EV (mục 10).

Cấu hình: App Console → **Message Service** → khai URL, chọn loại tin Order và Reverse Order → **Verify**. URL của app: `https://api.<domain>/api/v1/channel/webhooks/lazada`.

Body một tin:

```json
{
  "seller_id": "200185074242",
  "message_type": 0,
  "data": {
    "order_status": "packed",
    "status_update_time": 1761634800,
    "trade_order_id": "533667506980318",
    "trade_order_line_id": "533667507080318"
  },
  "timestamp": 1761634801,
  "site": "lazada_vn"
}
```

Tin đơn ngược có thêm `reverse_order_id`, `reverse_order_line_id`. Giá trị `message_type` của từng loại tin xem ở trang Push Mechanism; ví dụ trên chỉ minh hoạ cấu trúc.

| Điểm | Lazada | App xử lý |
|---|---|---|
| Chữ ký | Header `Authorization` = `hex( HMAC_SHA256( app_secret, app_key + rawBody ) )` | Ký trên raw body, so bằng `crypto.timingSafeEqual`; sai thì 401 |
| Nhận diện shop | Chỉ có `seller_id` | Tìm `channel.shops.external_shop_id`; không thấy thì log, trả 200 |
| Ack | Phải trả 200 trong 500 ms | Chỉ ghi `channel.webhook_events` rồi trả; không gọi Lazada trong request |
| Gửi lại | Không ack thì gửi lại 30 phút một lần, tối đa 12 lần | |
| Trùng | Giao ít nhất một lần; tin không có `notification_id` | Khoá `message_type:trade_order_line_id\|reverse_order_line_id:order_status:status_update_time`, trùng thì bỏ |
| Thứ tự | Không bảo đảm | Tin có `status_update_time` cũ hơn lần cập nhật cuối của dòng đơn thì bỏ |
| Nội dung | Chỉ báo có thay đổi | Việc nền gọi `/order/get`, `/order/items/get` (đơn ngược: `GetReverseOrderDetail`) lấy bản đầy đủ |
| Loại tin | Đơn và đơn ngược; chưa có tin sản phẩm, tồn | Sản phẩm và tồn vẫn kéo |

Kéo bù: `/orders/get` với `update_after` = mốc lần trước, `sort_by=updated_at`, `limit=100`, phân trang `offset`. 2 phút một lần khi `LAZADA_PUSH_ENABLED=false`, 15 phút khi bật. Mốc chỉ tiến khi cả lô đã ghi xong.

Thử khi chưa có OV: lệnh gửi tin có ký vào webhook ở WireMock (commerio-backend#115).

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

## 10. Chứng chỉ OV cho push

Lazada chỉ đẩy tới HTTPS dùng chứng chỉ **OV hoặc EV**. Không nhận DV (Let's Encrypt, ZeroSSL, Cloudflare Universal, AWS ACM) và không nhận tự ký. Staging `116-118-6-7.sslip.io` không dùng được: nhóm không sở hữu `sslip.io`. Việc theo dõi ở commerio-backend#135.

1. Mua domain riêng, trỏ `api.<domain>` về IP staging.
2. Tìm tổ chức đứng tên. OV xác minh một tổ chức có đăng ký kinh doanh; cá nhân hay nhóm sinh viên không xin được. Nhờ một công ty đứng tên (giấy phép kinh doanh, số điện thoại tra được công khai), hoặc hỏi khoa xem trường có subdomain đã có OV không.
3. Mua OV SSL (Sectigo, GlobalSign, DigiCert), trực tiếp hoặc qua nhà bán lại ở VN (PA Vietnam, Mắt Bão, iNET). Thường vài triệu đồng một năm; kiểm giá lúc mua.
4. Tạo CSR trên staging, khoá riêng không commit:
   ```
   openssl req -new -newkey rsa:2048 -nodes -keyout api.key -out api.csr
   ```
5. Xác minh domain bằng DNS TXT hoặc email `admin@<domain>`. CA gọi điện xác minh tổ chức, mất khoảng 1–5 ngày làm việc.
6. Cài chứng chỉ kèm chuỗi trung gian vào Caddy của staging, tắt cấp chứng chỉ tự động cho host này. Kiểm:
   ```
   openssl s_client -connect api.<domain>:443 -showcerts
   ```
   Subject phải có `O=<tên tổ chức>`.
7. Khai URL ở Message Service (mục 8), bấm **Verify**, đặt `LAZADA_PUSH_ENABLED=true`.

Chưa có OV thì giữ push tắt; kéo bù 2 phút một lần đủ cho demo.

## Nguồn

Truy cập 27/10/2026:
- [Seller authorization introduction](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=108260)
- [Test your application](https://open.lazada.com/apps/doc/doc?nodeId=10432&docId=108444)
- [The Process of Creating Test Order](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=121061)
- [API Reference](https://open.lazada.com/apps/doc/api)

Truy cập 28/10/2026:
- [Lazada Push Mechanism](https://open.lazada.com/apps/doc/doc?nodeId=29524&docId=120168)
- [OrderCancelValidate](https://open.lazada.com/apps/doc/api?path=%2Forder%2Freverse%2Fcancel%2Fvalidate), [InitReverseOrderCancel](https://open.lazada.com/apps/doc/api?path=%2Forder%2Freverse%2Fcancel%2Fcreate)
