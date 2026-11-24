# Gọi thử sàn: gom biến thể, sale prop bắt buộc, gợi ý category

Gọi thật ngày 21/11/2026 (khoảng 09:40–10:10 giờ VN) để làm đầu vào cho việc "thông số sản phẩm theo nhóm hàng, trục chuẩn, đẩy sàn gom biến thể" (commerio-backend#295, #448). Chỉ ghi lên shop thử; mọi sản phẩm thử đã xoá và đọc lại thấy đã xoá.

- **TikTok:** shop SANDBOX `7495013067939481105` (VN, cây category v2). Ký bằng `createTiktokClient` của app (`BE src/modules/channel/channel/service/marketplaces/tiktok-client.ts`), token ở `backend/.smoke-tokens.json`. Tra schema bằng OAS cục bộ của skill `tts-openapi-guide` (bản 202309).
- **Lazada:** tài khoản mượn ở App Console, region VN (seller "Ngô gia phát 111"). Gọi qua `npm run smoke:lazada -- call` (`BE scripts/smoke/lazada.ts`).

Ảnh thử là ảnh sản phẩm GD-0007 trên R2 staging (`https://files.letsrides.app/staging/a2026bf7-….jpg`, 16284 B).

## 1. TikTok

### 1.1 Gom biến thể (Create Product 202309 `skus[].sales_attributes`)

Leaf thử: `601226` "Trang phục nam & đồ lót > Áo nam > Áo thun" (Recommend Category trả, quyền AVAILABLE).

Get Attributes của leaf này (`GET /product/202309/categories/601226/attributes`, request_id `2026112102430480697A9DFBEF911B4CA2`) có 2 sales property, đều `is_requried: false` và **không có giá trị sẵn** (`values: []`):

| id | name | Ghi chú |
|---|---|---|
| `100000` | Màu sắc | |
| `100007` | Kích cỡ | |

Thuộc tính sản phẩm bắt buộc của leaf: `101489` Tên tổ chức chịu trách nhiệm hàng hoá, `101490` Địa chỉ tổ chức chịu trách nhiệm hàng hoá (chữ tự nhập), `100149` Quốc gia xuất xứ (chọn trong 203 giá trị). Get Category Rules trả `size_chart.is_required: true`, nên mọi lần tạo đều gửi `size_chart.image`.

Payload gốc, ca A (rút gọn, 4 SKU = 2 màu × 2 cỡ):

```json
{
  "title": "CM-TEST áo thun thử gom biến thể A không bán",
  "category_id": "601226", "category_version": "v2",
  "main_images": [{"uri": "tos-alisg-…"}], "size_chart": {"image": {"uri": "tos-alisg-…"}},
  "package_weight": {"value": "0.3", "unit": "KILOGRAM"},
  "package_dimensions": {"length": "20", "width": "15", "height": "3", "unit": "CENTIMETER"},
  "product_attributes": [
    {"id": "101489", "values": [{"name": "Commerio Test"}]},
    {"id": "101490", "values": [{"name": "268 Lý Thường Kiệt, TP.HCM"}]},
    {"id": "100149", "values": [{"id": "1000860"}]}
  ],
  "skus": [
    {"seller_sku": "CM-TEST-PA-DEN-S", "price": {"amount": "100000", "currency": "VND"},
     "inventory": [{"warehouse_id": "7703534865342793490", "quantity": 6}],
     "sales_attributes": [
       {"id": "100000", "value_name": "Đen", "sku_img": {"uri": "tos-alisg-…"}},
       {"id": "100007", "value_name": "S"}
     ]},
    "… DEN-M, TRANG-S, TRANG-M cùng khuôn"
  ]
}
```

Shop all-region bắt buộc cây v2: thiếu `category_version: "v2"` thì sàn trả `12052217` "all-region shops must use V2 categories" (request_id `2026112102434581AB9332E6E20C1A363E`). Recommend Category cũng phải gửi `category_version: "v2"` để id trả về khớp cây dùng khi tạo.

Kết quả từng ca:

| Ca | Thay đổi so với A | Kết quả | request_id |
|---|---|---|---|
| A | id có sẵn `100000`/`100007`, giá trị tự đặt | Nhận, `product_id` 1738675270199707153 | `20261121024409B4AC60CDA64F8F1A4AA5` |
| B | trục tự đặt `name: "Màu áo"`, `"Cỡ áo"` | Nhận, `product_id` 1738675295299470865 | `20261121024450BF85C3590DD2F01AE77F` |
| C | SKU thứ 4 chỉ có trục Màu | Từ chối `12052550`: mọi SKU phải cùng số và loại trục | `20261121024508DE2BE2DD6809E91A3328` |
| D | thiếu `101489`, `101490` | Từ chối `12052104` "missing product attribute ID `101489`" | `202611210245097F711E1038338519FA10` |
| E | 4 trục (thêm 2 trục tự đặt) | Từ chối `12052525`: tối đa 3 loại trục | `202611210245113A761359CBC26B1A2C5E` |
| F | 3 trục (thêm 1 trục tự đặt) | Nhận | `20261121024512E608A1E433F69A1A1902` |
| G | 2 SKU, chỉ trục Màu | Nhận | `20261121024513B67F633EBB2EA719BD62` |
| H | 4 SKU, bỏ `sales_attributes` | Từ chối `12052241`: nhiều SKU thì mỗi SKU phải có trục | `20261121024514B67F633EBB2EA719BD84` |
| I | chỉ màu Đen có `sku_img` | Từ chối `12052522` "variants missing a main image: Trắng" | `20261121024515F50F3D4AEFCD5D1A4C0E` |
| J | `sku_img` trên cả 2 trục | Từ chối `12052528`: ảnh chỉ gắn được 1 trục | `20261121024517F50F3D4AEFCD5D1A4C25` |
| K | không trục nào có `sku_img` | Nhận | `202611210245183FBEEE44B253A31A5694` |
| L | 2 SKU, chỉ trục Kích cỡ, ảnh trên Kích cỡ | Nhận | `20261121024534612E967EBECD0A19A837` |

**Sàn trả `sku_id` thế nào.** Create Product trả `data.product_id` và `data.skus[]`, mỗi phần tử có `id` (sku_id), `seller_sku`, `sales_attributes[] { id, value_id }`. Không có tên trục, tên giá trị trong phản hồi tạo; Get Product trả đủ `id`, `name`, `value_id`, `value_name`, `sku_img`.

Ca A (Get Product, request_id `202611210244489C691E5715F69B1ADCB5`): `status: ACTIVATE` ngay trên shop thử, mỗi SKU một `sku_id` riêng (`1738675282766169617` … `…366225`) trong cùng một `product_id`.

**Id trục và id giá trị:**
- Trục dùng id có sẵn: Get Product trả lại đúng `100000` "Màu sắc", `100007` "Kích cỡ".
- Trục tự đặt: sàn sinh id riêng, ví dụ "Màu áo" → `7075187091025544966`, "Cỡ áo" → `7115592257343915782` (request_id `20261121024549FE7AAC74839B391AAC45`). Các id này **không có** trong Get Attributes của leaf.
- `value_id` theo **chữ của giá trị**, không theo trục: "Đen" là `7707619539866027797` ở cả trục `100000` (ca A) lẫn trục tự đặt "Màu áo" (ca B); "S" là `7707871928015734541` ở cả hai.

**Ảnh theo trục.** `sku_img` chỉ gắn được trên **một** trục, gọi là trục chính. Đã gắn thì mọi giá trị của trục đó phải có ảnh. Không gắn ảnh trục nào cũng được. Trục chính không nhất thiết là Màu: ca L gắn ảnh trên Kích cỡ vẫn nhận. Ảnh trục tải bằng Upload Product Image với `use_case=ATTRIBUTE_IMAGE`. Tải cùng một tệp nhiều lần thì sàn trả cùng `uri`, kể cả khác `use_case`.

**Sửa giá, tồn từng SKU** (ca A, theo `sku_id`):
- Update Price `POST /product/202309/products/{product_id}/prices/update`, body `{"skus":[{"id":"1738675282766235153","price":{"amount":"123000","currency":"VND"}}]}`: code 0, request_id `20261121024535A013D204670085103224`.
- Update Inventory `POST /product/202309/products/{product_id}/inventory/update`, body `{"skus":[{"id":"1738675282766300689","inventory":[{"warehouse_id":"7703534865342793490","quantity":42}]}]}`: code 0, request_id `20261121024535FE7AAC74839B391AAA83`.
- Đọc lại (request_id `20261121024536FE7AAC74839B391AAA90`): chỉ DEN-M đổi giá (101000 → 123000), chỉ TRANG-S đổi tồn (8 → 42); hai SKU còn lại giữ nguyên.

**Dọn:** Delete Products `DELETE /product/202309/products` với 6 `product_ids` (A, B, F, G, K, L): code 0, request_id `20261121024550A013D204670085103363`. Get Product đọc lại A và L trả `status: DELETED` (request_id `20261121024551CF31779A2626FE1ADEB9`, `20261121024552CF31779A2626FE1ADED1`).

### 1.2 Sales property bắt buộc

OAS Get Attributes 202309 ghi `is_requried` "Applicable only if `type=PRODUCT_PROPERTY`". Đo thật trên 5 leaf, mọi sales property đều `is_requried: false` và `values: []`:

| Leaf | Sales property | request_id |
|---|---|---|
| `601226` Áo thun | 100000 Màu sắc, 100007 Kích cỡ | `2026112102430480697A9DFBEF911B4CA2` |
| `601357` Giày thể thao | 100007 Kích cỡ, 100000 Màu sắc | `2026112102460874FBB94EDAA5081B30AA` |
| `957320` Nhẫn | 100007 Kích cỡ, 100079 Trọng lượng | `2026112102461350E1A6ABE305981A2728` |
| `601202` Quần jean | 100007 Kích cỡ, 100000 Màu sắc | `2026112102461650E1A6ABE305981A27A8` |
| `601609` Sữa rửa mặt | 100089 Thông số, 100094 Loại da | `20261121024618B3BA65D4C9273D1A558F` |

Tạo sản phẩm bỏ một trục gợi ý vẫn nhận: ca G chỉ có Màu, ca L chỉ có Kích cỡ, ca B không dùng trục có sẵn nào. Ràng buộc thật của TikTok nằm ở **hình dạng** chứ không nằm ở trục nào:
- nhiều SKU thì phải có trục;
- mọi SKU cùng bộ trục;
- tối đa 3 trục;
- ảnh trên tối đa 1 trục.

Thiếu **thuộc tính sản phẩm** bắt buộc thì bị từ chối (ca D).

### 1.3 Recommend Category 202309

OAS (`POST /product/202309/categories/recommend`) nhận: `product_title` (bắt buộc; VN dài 25–255 ký tự), `description` (HTML), `images[] { uri }` (URI từ Upload Product Image), `category_version` (`v1` mặc định, shop all-region phải `v2`), `include_prohibited_categories` (chỉ BR, MX), `listing_platform` (TIKTOK_SHOP | TOKOPEDIA). Phản hồi: `leaf_category_id` và `categories[]` (đường dẫn từ gốc tới lá: `id`, `name`, `level`, `is_leaf`, `permission_statuses`). OAS cục bộ chỉ có bản 202309 cho API này.

| Ca | Đầu vào | Kết quả | request_id |
|---|---|---|---|
| 1 | tên "Áo thun" (7 ký tự) | `12052051` tên phải 25–255 ký tự | `20261121024112E4220A34EED9A319BF00` |
| 2 | tên "Áo thun" + mô tả áo thun | vẫn `12052051`: mô tả không thay được tên ngắn | `202611210241126A0E4017BEE20B1A0DC4` |
| 3 | chỉ mô tả, không tên | `36009004` ProductTitle bắt buộc | `20261121024113A3C986D1BC6AF51A1237` |
| 4 | tên 23 ký tự (30 byte UTF-8) | `12052051`: **đếm ký tự, không đếm byte** | `20261121024128B4142FE4A553EB1A0FF3` |
| 5 | tên 25 ký tự "Áo thun nam cổ tròn đẹp x" | Áo thun `601226` | `20261121024129AE5439749B4A6D1A1653` |
| 6 | tên chung chung "Sản phẩm mới về hàng đẹp lắm" | `12019064` tên không khớp category nào | `20261121024115A78CEF35E8BFC019D5D5` |
| 7 | tên chung chung + mô tả khay đá | Thiết bị nhà bếp chuyên dụng `983304` | `202611210241136A0E4017BEE20B1A0DE4` |
| 8 | tên chung chung + mô tả áo thun | Áo thun `601226` | `20261121024148E32DF68A39318D1A9434` |
| 9 | tên chung chung + ảnh (hộp gỗ đựng bút) | Váy thường mặc `601281` (sai) | `2026112102414308744256BBAF28199C13` |
| 10 | tên áo thun + ảnh hộp gỗ | Áo thun (ảnh không lấn tên) | `20261121024146124BDB23731E4419E0EB` |
| 11 | tên "Khay đá silicon 15 viên có nắp" + mô tả áo thun | Công cụ làm đá `880400` (tên thắng mô tả) | `20261121024149124BDB23731E4419E17F` |

Kết luận TikTok:
- `description` có tác dụng khi tên chung chung (ca 7, 8), nhưng **không gỡ được luật 25 ký tự** (ca 2).
- `images` được nhận, nhưng một ảnh lệch không cứu được tên chung chung (ca 9).
- Thứ tự tín hiệu: tên > mô tả > ảnh.

## 2. Lazada

Gọi qua script ký riêng, cách ký giống `BE scripts/smoke/lazada.ts`, gửi POST dạng form-urlencoded vì payload dài.

### 2.1 Gom biến thể (CreateProduct `Variation` + `saleProp`)

Leaf thử: `7930` "Men's Clothing > Tops > T-Shirts & Tanks". GetCategoryAttributes (`primary_category_id=7930`, `language_code=vi_VN`, request_id `0b15684e17952003253962168`) trả 51 attribute, trong đó 2 sale prop:

| name | label | is_sale_prop | is_mandatory | input_type | Option có sẵn |
|---|---|---|---|---|---|
| `color_family` | Màu sắc | 1 | 0 | enumInput | 107 (Đen 63859, Trắng 35520, …) |
| `size` | Kích cỡ | 1 | 0 | enumInput | 115 (Int:S 43276, Int:M 43261, EU:40, …) |

Thuộc tính thường bắt buộc: `brand`, `clothing_material`, `fa_pattern`, `Fit_Type`. Ảnh phải là ảnh Lazada: MigrateImage `POST /image/migrate` (request_id `0baf8cf917952003418324957`) trả URL `sg-test-11.slatic.net`.

CreateProduct `POST /product/create` (request_id `214ee32317952003710006265`), payload rút gọn:

```json
{"Request":{"Product":{
  "PrimaryCategory":"7930","Images":{"Image":["<ảnh>"]},
  "Attributes":{"brand":"No Brand","name":"CM-TEST Áo thun 2 trục không bán","description":"…",
                "clothing_material":"100% Cotton","fa_pattern":"Biểu trưng","Fit_Type":"Thường xuyên"},
  "Variation":{
    "Variation1":{"name":"color_family","hasImage":true,"customize":false,"options":{"option":["Đen","Trắng"]}},
    "Variation2":{"name":"size","hasImage":false,"customize":false,"options":{"option":["Int:S","Int:M"]}}},
  "Skus":{"Sku":[
    {"SellerSku":"CM-TEST-LZ-DEN-S","saleProp":{"color_family":"Đen","size":"Int:S"},
     "quantity":"5","price":"199000","package_weight":"0.2","package_length":"20","package_width":"15","package_height":"3",
     "Images":{"Image":["<ảnh>"]}},
    "… TRANG-S, DEN-M, TRANG-M cùng khuôn"]}}}}
```

**Sàn trả `sku_id` thế nào.** Phản hồi có `item_id` 13520520184 (một item cho cả 4 SKU, `item_status: Active`). `sku_list` có 4 dòng `{ sku_id, shop_sku, seller_sku }`, với `shop_sku` = `<item_id>_VNAMZ-<sku_id>`. Thứ tự `sku_list` **khác thứ tự gửi** (DEN-S, TRANG-S, DEN-M, TRANG-M), nên phải ghép theo `seller_sku`.

GetProductItem đọc lại (request_id `2102e04417952004270691806`):
- `data.variation` giữ đủ 2 trục (`label` "Color Family", "Size"; trục màu `hasImage: true`);
- mỗi SKU có `saleProp` và cả trường phẳng `color_family`, `size`.

| Ca | Thay đổi | Kết quả | request_id |
|---|---|---|---|
| Giá trị tự đặt | màu "Xanh rêu CM", "Hồng đất CM" (ngoài 107 option), `customize: true` | Nhận (item 13520536030). Đọc lại giá trị giữ nguyên, sàn trả `customize: false` | `0b803a6517952003867252864`, `0baf58d017952004384331001` |
| Thuộc tính biến thể thứ ba tự đặt | thêm thuộc tính biến thể "Kiểu cổ" | Từ chối `E500` `BIZ_CHECK_SALEPROP_ATTRIBUTE_INVALID` "Kiểu cổ is not found in the variation label". Nguyên nhân (đo lại 24/11/2026, commerio-backend#572): khoá viết hoa `Variation`, và Lazada nhận tối đa 2 thuộc tính biến thể | `0bb4a58b17952003850373898` |
| Thuộc tính biến thể thứ ba tên ASCII | thêm thuộc tính biến thể "Style" | Cùng lỗi | `214126fa17952004084253615` |
| Thay thuộc tính biến thể `size` bằng "Style" | 2 thuộc tính biến thể, 1 tự đặt | Cùng lỗi | `2102e04417952004102086679` |
| 1 SKU không sale prop | leaf 7930, không `Variation` | Nhận (item 13517911879), đọc lại `variation: {}` | `212a7eaa17952003818157546` |

~~Như vậy **tên trục phải là sale prop leaf khai báo**: leaf 7930 có 2 sale prop thì tối đa 2 trục. Lỗi trên do tên trục chưa khai, không phải do quá số trục. Chưa thử leaf có từ 3 sale prop trở lên.~~ **Đo lại 24/11/2026 (commerio-backend#572):** ba lỗi trên do payload gửi khoá viết hoa `Variation`, `Variation1`. Sàn nhận tên thuộc tính biến thể tự đặt khi khai báo bằng khoá chữ thường `variation.variationN` với `customize: true` (leaf 9145, "Phần", request_id `21412a8b17955171484212824`). Tối đa 2 thuộc tính biến thể kể cả leaf có 3 sale prop (leaf 10100415, `VARIATION_SIZE_LIMIT`, request_id `0babf4c817955174720854441`); tên tối đa 50 ký tự. Chi tiết và mọi request_id: `21-hop-dong-api-fe-be.md` mục 18.8.3. Giá trị của thuộc tính biến thể `enumInput` thì tự đặt được.

**Ảnh theo trục.** Bật `hasImage: true` ở một trục, rồi gắn ảnh vào `Sku.Images` của **từng SKU**. Lazada không có trường ảnh cho từng giá trị trục.

**Sửa giá, tồn từng SKU.** UpdatePriceQuantity `POST /product/price_quantity/update` (request_id `0b5f817717952004242987483`), payload XML:

```xml
<Request><Product><Skus><Sku><ItemId>13520520184</ItemId><SkuId>117616868749</SkuId>
<SellerSku>CM-TEST-LZ-DEN-S</SellerSku><Price>149000</Price><Quantity>9</Quantity></Sku></Skus></Product></Request>
```

Đọc lại: DEN-S thành 149000 và tồn 9; ba SKU còn lại vẫn 199000 và tồn 5.

### 2.2 Sale prop bắt buộc

Quét 97 leaf rải đều trong 2.895 leaf, chỉ 3 leaf có sale prop `is_mandatory=1`:
- `7933` Quần áo nữ > Áo nữ > Áo hai dây nữ: `color_family`, `size`, request_id `0baf8cf917952005106508034`;
- `14712` Chất đánh bóng: `Net_Content`;
- `13498` Phát hiện radar: `power_consumption`.

Thử trên leaf 7933 (attribute request_id `0b14cd0417952005224518799`; leaf này còn bắt buộc `size_chart` dạng chữ):

| Ca | Kết quả | request_id |
|---|---|---|
| Thiếu cả màu và cỡ | **Từ chối** `code 500 E500`, detail `field: customSaleProp`, `code: BIZ_CHECK_PROP_REQUIRED` "…color_family This sales property is required." | `212a7eaa17952005355345828` |
| Có màu, thiếu cỡ | Từ chối, cùng mã, "…size This sales property is required." | `21412a8b17952005372231312` |
| Đủ màu và cỡ, đặt phẳng trong Sku, không gửi `Variation` | Nhận (item 13517941371) | `214ee32317952005388537877` |

`is_mandatory` của sale prop có hiệu lực thật. Mỗi lần sàn chỉ báo **một** prop thiếu, nên app phải tự kiểm đủ trước khi gửi, không trông vào lỗi sàn.

### 2.3 GetCategorySuggestion (`GET /product/category/suggestion/get`)

| Ca | Tham số | Kết quả | request_id |
|---|---|---|---|
| 1 | chỉ `product_name` | `MissingParameter` "image_url … mandatory" | `21012a9617952001241597000` |
| 2 | "Áo thun nam cotton cổ tròn tay ngắn" + ảnh R2 | T-Shirts & Tanks `7930`, T-Shirts & Tops `7545`, T-Shirts `7932`, Polo `14275`, … | `0bb4a6bf17952007186727058` (gọi lại) |
| 3 | "Áo thun" (7 ký tự) + ảnh | Vẫn gợi ý áo thun: **không có độ dài tối thiểu** | `2141336017952007219063274` (gọi lại) |
| 4 | "Áo thun nam …" + `image_url` là URL không tồn tại | Giống hệt ca 2 | `0b803a6517952007240544862` (gọi lại) |
| 5 | tên chung chung "Sản phẩm mới về hàng đẹp lắm" + ảnh thật | Holiday & Celebration Gifts, Blind Boxes, … | `2101559517952001731408314` |
| 6 | tên chung chung + URL ảnh giả | Giống hệt ca 5 | `0babf4c817952001713494467` |
| 7 | "Khay đá silicon 15 viên có nắp" + ảnh + `description`, `brand` | Ice Trays & Moulds `10100167`, …: tham số thừa bị bỏ qua | `214ee32317952007268834792` (gọi lại) |

Tham số nhận: `product_name`, `image_url` (đều bắt buộc, cần `access_token`). Không có tham số mô tả.
- `image_url` phải có mặt, nhưng **kết quả không đổi theo ảnh**: URL không tồn tại cho cùng gợi ý (ca 4, ca 6).
- Gửi `image_url` rỗng thì smoke script báo sai chữ ký; có thể do script bỏ tham số rỗng, chưa kết luận được.
- Đường dẫn category trả bằng tiếng Anh.
- Ca 2, 3, 4, 7 được gọi lại lúc 10:12 để lấy request_id; kết quả trùng lần đầu.

### 2.4 Xoá sản phẩm (RemoveProduct `POST /product/remove`)

- Theo `seller_sku_list`: lỗi `code 6 E006: Unexpected internal error` cả ba lần, request_id `0b803a6517952005527693506`, `2101559517952005745234791`, `210176f717952005772531872`.
- Theo `sku_id_list=["SkuId_<item_id>_<sku_id>"]`: được, request_id `2101559517952005859235683`, `0be7128717952005958549000`.
- Kiểm lại: GetProductItem 4 item trả `E207 SKU not exist`; `/products/get filter=deleted` (request_id `2140eb3617952006038558910`) có cả 4 item (13520520184, 13520536030, 13517911879, 13517941371) ở trạng thái `Deleted`, đủ 8 SellerSku.

## 2b. Đo thêm (21/11/2026, khoảng 09:55–10:25)

**TikTok, trục tự đặt trên leaf thiếu `100007`.** Leaf túi `601439` chỉ có sales property `100000` (request_id `2026112102551748493245319AE71A270B`). Tạo 4 SKU với `100000` + trục tự đặt "Kích cỡ túi": **nhận**, sàn sinh id trục `7201050920472430341` (request_id `20261121025542FD8C9F4CAA3FB619ECF6`).

**TikTok, `103000` Ngày cấp** (leaf mỹ phẩm `601615`). Leaf này bắt buộc thêm `102872`, `102999`, `103000`, `103001` và `101734`. `103000` là chữ tự do (`values: []`). Shop thử nhận mọi chuỗi và lưu nguyên chuỗi đã gửi:

| Chuỗi gửi | request_id |
|---|---|
| `2025-01-15` | `20261121025543A923EC71DA98961B57FF` |
| `15/01/2025` | `2026112102554432E0336884491F10E649` |
| `1736899200` | `20261121025545A923EC71DA98961B5824` |
| `15-01-2025` | `2026112102554781CD8A4F8671651B1606` |
| `abc` | `2026112102554898BD530CD0579C1B27F2` |

Get Product đọc lại `"values":[{"name":"2025-01-15"}]` (request_id `20261121025603ADDA3E4E8D9F9E1AC896`). Shop thử không duyệt nội dung (`audit.status: NONE`), nên chưa biết khâu duyệt thật nhận định dạng nào. Đã xoá 6 sản phẩm (request_id `202611210256064AFAF98E8C0FC81BD833`).

**Lazada, giá trị `singleSelect`** (leaf 7930, `clothing_material`, option id 8544: tên `vi_VN` là "Nhung", `en_name` là "Velvet"). Mỗi ca tạo 1 SKU, sàn đều nhận và lưu nguyên chuỗi đã gửi, không quy về option:

| Gửi | Sàn lưu | request_id |
|---|---|---|
| "Nhung" | "Nhung" | `21412a8b17952009438355510` |
| "Velvet" | "Velvet" | `21541e4017952009473038511` |
| `8544` | "8544" | `2151f12817952009515475585` |
| "Vải CM-TEST lạ" | "Vải CM-TEST lạ" | `21541e4017952009549861675` |

Đọc lại bằng `language_code=en_US` vẫn trả "Nhung".

Multi-select `occasion`:
- chuỗi phân cách bằng dấu phẩy `"Thể thao,Bình thường"`: nhận (request_id `0b5f81c417952009583346656`), đọc lại đúng nguyên chuỗi; chưa chắc sàn tách thành hai lựa chọn;
- mảng JSON: từ chối `E500 SYSTEM_EXCEPTION` (request_id `0baf8cf917952009613684120`).

Đã xoá 5 item theo `sku_id_list` (request_id `0b803a6517952009996225632`).

→ Lazada không kiểm giá trị `singleSelect`, nên app phải tự ép chọn trong option và gửi `name` theo đúng `language_code` đã dùng khi đọc attribute.

## 2c. Thêm và bớt SKU trên sản phẩm đã có (21/11/2026, khoảng 12:00–12:06, commerio-backend#295)

Shop thử TikTok VN (sandbox) và shop thử Lazada VN, gọi bằng client của `commerio-backend`. Mọi sản phẩm tạo trong lần này có seller SKU bắt đầu `CM-T295-`; không đụng sản phẩm có sẵn của shop. Mọi sản phẩm đã xoá và đọc lại xác nhận (mục 4 dưới).

### 2c.1 TikTok (leaf 601226 Áo thun, trục 100000 màu, 100007 cỡ)

Product `1738676009696855569`.

| Ca | Gọi | Body rút gọn | Kết quả | request_id |
|---|---|---|---|---|
| T1 | `POST /product/202309/products` | 2 SKU: `CM-T295-DEN-S` (Đen/S), `CM-T295-TRANG-S` (Trắng/S), mỗi SKU `sku_img` ở trục màu | code 0. SKU `…179025` (DEN-S), `…244561` (TRANG-S). Đọc lại: `ACTIVATE` | tạo `20261121050039FC1D827354E1681DF685`; đọc `20261121050047D4DBC1CE4600711DED5F` |
| T2 | `POST /product/202509/products/{id}/partial_edit` | `skus`: 2 SKU cũ gửi `id` + `sales_attributes [{id, value_id, sku_img}]` + giá + tồn; SKU mới không có `id`: `seller_sku CM-T295-DO-S`, `sales_attributes [{id:'100000', value_name:'Đỏ', sku_img}, {id:'100007', value_name:'S'}]` | code 0. Trả 3 SKU, 2 id cũ giữ nguyên, SKU mới `1738676006559188497`. Đọc lại: 3 SKU, audit `APPROVED`. "Đỏ" nhận `value_id 7677216742334023431` (id dùng chung toàn sàn, không phải id mới của shop) | sửa `20261121050057D4DBC1CE4600711DEF22`; đọc `2026112105010685DCCBB79733D91D8322` |
| T3 | partial_edit 202509 | 3 SKU cũ theo `id` + SKU mới `CM-T295-DEN-M` (Đen/M, giá trị cỡ **mới** "M"), **không gửi `sku_img`** | code 0, SKU mới `1738676002740733457`. Ngay sau đó GET trả bản live cũ (3 SKU, audit `AUDITING`); khoảng 10 giây sau `APPROVED`, 4 SKU. DEN-M tự mang ảnh của giá trị Đen | sửa `20261121050117E69191015205F7147CBB`; đọc khi đang duyệt `20261121050119D4DBC1CE4600711DF197`; đọc sau duyệt `202611210501288D4890F88156971CAE78` |
| T3b | partial_edit 202509 | 4 SKU cũ + SKU mới màu **mới** "Xanh lá" **không có `sku_img`** | Bị từ chối: `12052522 … variants missing a main image: "Xanh lá" … Upload an image with use_case=ATTRIBUTE_IMAGE` | `20261121050137430481F68444B11D469B` |
| T4 | partial_edit 202509 | Chỉ gửi DEN-S, DEN-M, DO-S (bỏ TRANG-S) | code 0, trả 3 SKU. Lúc `AUDITING` bản live vẫn còn TRANG-S; sau duyệt TRANG-S biến mất, 3 id còn lại không đổi | sửa `202611210501468D4890F88156971CAFBA`; đọc khi đang duyệt `20261121050147A60898AFE08D331C60BA`; đọc sau duyệt `2026112105015418BD51D852A86D1DA0B7` |
| T3c | `PUT /product/202509/products/{id}` (Edit Product đầy đủ) | Toàn bộ body như lúc tạo + `skus`: 3 SKU cũ theo `id` + SKU mới `CM-T295-TRANG-M` (Trắng/M, có `sku_img`) | code 0, SKU mới `1738676016459908625`, 3 id cũ giữ nguyên. Đọc lại `APPROVED`, 4 SKU. "Trắng" nhận lại đúng `value_id` cũ `7707619539866011413` dù đã bị bỏ ở T4 | sửa `20261121050204705E5DF5C101321E27BD`; đọc `202611210502132B0B1C8833E61A1E38C9` |
| T5 | `DELETE /product/202309/products` | `{"product_ids":["1738676009696855569"]}` | code 0. Đọc lại `status: DELETED` | xoá `20261121050220523E6FCB907FA01CF3E2`; đọc `20261121050221705E5DF5C101321E2A82` |

#### Kết luận TikTok

- **addVariant: làm được, không cần tạo lại sản phẩm.** Dùng `POST /product/202509/products/{product_id}/partial_edit` chỉ với `skus` (Edit Product đầy đủ `PUT /product/202509/products/{product_id}` cũng làm được nhưng phải gửi lại toàn bộ sản phẩm).
- **Phải gửi lại mọi SKU cũ** kèm `id`. OAS ghi và đã thấy thật: SKU nào không có trong mảng sẽ bị xoá ("Any existing SKU IDs not listed here will result in the deletion of those SKUs"). partial_edit thay cả `skus` vì sửa theo từng thuộc tính cấp cao nhất.
- SKU cũ gửi `id`, `seller_sku`, `price`, `inventory`, `sales_attributes` dạng `{id, value_id}` (giữ `sku_img` ở trục ảnh). SKU mới không có `id`, giá trị trục gửi `value_name`; sàn tự cấp `value_id`.
- **Thêm giá trị trục mới** (màu mới, cỡ mới) làm được. Id SKU cũ giữ nguyên ở mọi lần sửa.
- **Ảnh:** giá trị **mới** của trục có ảnh (trục màu) bắt buộc `sku_img`, thiếu thì lỗi `12052522`. Giá trị đã có ảnh (SKU mới Đen/M) thì không cần gửi lại.
- **Bớt SKU:** gửi lại `skus` không có SKU đó (partial_edit hoặc edit). Không có endpoint xoá riêng một SKU.
- **Bẫy:**
  - Sửa SKU bị đưa đi duyệt lại (`audit.status AUDITING`). Trong lúc duyệt, Get Product trả bản live cũ: SKU mới chưa có, SKU vừa bỏ vẫn còn và vẫn bán được. Trên sandbox duyệt khoảng 10 giây; trên shop thật có thể lâu hơn. Adapter phải theo dõi webhook Product status change (hoặc đọc lại) rồi mới ghi nhận SKU mới, SKU bị bỏ. Phản hồi của partial_edit đã có `id` cho SKU mới nên ghép được ngay theo `seller_sku`.
  - Giá và tồn không phải duyệt lại, nhưng gửi cả mảng `skus` thì bản sửa vẫn đi duyệt.
  - Phải lấy giá trị thật từ Get Product (giá, tồn theo kho) trước khi gửi để không ghi đè.

### 2c.2 Lazada (leaf 7930, `color_family` có ảnh, `size`)

Item `13517941999`.

| Ca | Gọi | Payload rút gọn | Kết quả | request_id |
|---|---|---|---|---|
| L1 | `POST /product/create` | `Variation1 color_family [Đen, Trắng]`, `Variation2 size [Int:S]`; 2 SKU `CM-T295-LZ-DEN-S`, `CM-T295-LZ-TRANG-S` (mỗi SKU 1 ảnh) | code 0, item `13517941999`, sku_id `117597811498` (DEN-S), `117597811499` (TRANG-S). Đọc lại Active | tạo `2141336017952085765394071`; đọc `212a7eaa17952085892366432` |
| L2a | `POST /product/update` | `ItemId`, không có `Attributes`, Skus = 2 SKU cũ theo `SkuId` + SKU mới không `SkuId`, Variation thêm Đỏ | `E001: Parameter Attributes is mandatory` | `0bb4a58b17952085972834157` |
| L2b | `POST /product/update` | như trên + `Attributes {name}` | `4216 E501: Update product failed`, detail "skuId is a mandatory field and must be filled in." | `0baf58d017952086064468926`, `0baf8cf917952086189972895` |
| L2c | thử đường dẫn `/product/sku/add`, `/product/variation/add`, `/product/sku/create`, `/product/variation/update` | | đều `InvalidApiPath` | `0b803a6517952086283311352`, `0b14cd0417952086287573491`, `21541e4017952086291505368`, `2141336017952086295588561` |
| L2d | `POST /product/create` + `AssociatedSku` | `AssociatedSku: "CM-T295-LZ-DEN-S"` (seller sku) | `4217`, "The format of the AssociatedSku parameter is incorrect." | `2151f12817952086486565879` |
| L2e | như trên | `AssociatedSku: "13517941999_VNAMZ-117597811498"` (shop_sku) | cùng lỗi format | `21412a8b17952086580227331` |
| **L2f** | `POST /product/create` + `AssociatedSku` | `AssociatedSku: "117597811498"` (**sku_id** của một SKU có sẵn), toàn bộ Product như lúc tạo, Variation 3 màu, Skus chỉ có SKU mới `CM-T295-LZ-DO-S` (Đỏ/Int:S, có ảnh) | **code 0, vẫn item `13517941999`**, trả 3 SKU, 2 sku_id cũ giữ nguyên, SKU mới `117617144674`. Đọc lại: 3 SKU Active, variation màu `[Đỏ, Trắng, Đen]` | thêm `214ee32317952086585805747`; đọc `21412a8b17952086680211643` |
| L2g | như trên | `AssociatedSku: "13517941999"` (**item_id**) | **code 0 nhưng tạo một item mới khác** `13518063037` chứa `CM-T295-LZ-DO-S` (trùng seller sku với SKU vừa thêm). Đã xoá ngay | tạo nhầm `2151f12817952086596888423`; đọc `21412a8b17952086747703260`; xoá `0b5f817717952086833833017`; đọc lại `E207 SKU not exist` `0bb4a98017952086838556012` |
| L2h | create + `AssociatedSku "117597811498"`, **không gửi Variation**, SKU mới Đen/Int:M **không ảnh** | `FC_IC_SKU_IMAGE_001: If you upload a sku picture, then all sku must be uploaded` | `2102e04417952086927806837` |
| L2i | như L2h, SKU mới có ảnh, vẫn không gửi Variation | code 0, SKU mới `117617152860` (`CM-T295-LZ-DEN-M`, giá trị cỡ mới Int:M). Đọc lại: 4 SKU, variation cỡ tự thành `[Int:M, Int:S]` | thêm `0baf58d017952087029995633`; đọc `0b5f817717952087039987072` |
| Đối chứng | `POST /product/update` gửi đủ 4 SKU theo `SkuId` | code 0 (payload update đúng; L2b lỗi chỉ vì SKU không có SkuId) | `0b14cd0417952087152205798` |
| Đối chứng | `POST /product/update` gửi 3 SKU, bỏ DEN-M | code 0, đọc lại **vẫn 4 SKU**: update bỏ sót SKU không xoá SKU đó | `0b15684e17952087258402019`; đọc `21541e4017952087270351370` |
| L3 | `POST /product/remove` | `sku_id_list=["SkuId_13517941999_117597811499"]` (TRANG-S) | code 0. Đọc lại: còn 3 SKU, id không đổi; variation màu tự còn `[Đen, Đỏ]` | `0b14cd0417952087353908971`; đọc `0baf58d017952087362133050` |
| L4 | `POST /product/remove` | `sku_id_list` gồm 3 SKU còn lại | code 0. Đọc item: `E207 SKU not exist` | `212a7eaa17952087447516151`; đọc `2151f12817952087452628694` |

#### Kết luận Lazada

- **addVariant: làm được, không cần tạo lại item**, nhưng **không qua UpdateProduct**. UpdateProduct bắt mọi SKU có `SkuId`, nên không thêm được SKU mới.
- Đường làm được: **CreateProduct `POST /product/create` có `Product.AssociatedSku` = `sku_id` (số) của một SKU có sẵn trong item**. Body giống lúc tạo (`PrimaryCategory`, `Images`, `Attributes` gồm các attribute bắt buộc), `Skus` **chỉ chứa SKU mới** (không gửi lại SKU cũ). Sàn trả cùng `item_id` cùng toàn bộ `sku_list`, id SKU cũ giữ nguyên.
- **Variation không bắt buộc** khi thêm theo AssociatedSku. Giá trị trục mới (màu mới Đỏ, cỡ mới Int:M) sàn tự thêm vào variation của item.
- **Ảnh:** item đã có ảnh theo SKU thì SKU mới phải có `Images`, thiếu thì lỗi `FC_IC_SKU_IMAGE_001`.
- **Bớt SKU:** `POST /product/remove` với `sku_id_list=["SkuId_<item_id>_<sku_id>"]`. Các SKU khác giữ nguyên, giá trị trục không còn SKU nào dùng thì sàn tự bỏ khỏi variation. UpdateProduct bỏ sót SKU **không** xoá SKU đó. Xoá hết SKU thì item mất (`E207`).
- **Bẫy:**
  - `AssociatedSku` phải là **sku_id**. Seller sku hay shop_sku lỗi format. **item_id thì sàn không báo lỗi mà tạo item mới**, còn để trùng seller sku. Adapter phải chặn bằng kiểu dữ liệu và kiểm `item_id` trả về đúng là item gốc; khác thì xoá item lạ và báo lỗi.
  - `sku_list` trả về không theo thứ tự gửi: ghép theo `seller_sku`.
  - Lazada sandbox không có bước duyệt lại khi thêm hay bớt SKU: đọc lại thấy ngay, Active.

### 2c.3 Hệ quả cho cổng adapter (#295)

| | TikTok | Lazada |
|---|---|---|
| Thêm SKU | `POST /product/202509/products/{id}/partial_edit`, gửi **mọi** SKU cũ (`id`) + SKU mới | `POST /product/create` + `AssociatedSku=<sku_id có sẵn>`, chỉ gửi SKU mới cùng phần Product bắt buộc |
| Giá trị trục mới | được; giá trị mới ở trục ảnh phải có `sku_img` | được; SKU mới phải có ảnh nếu item dùng ảnh theo SKU |
| Bớt SKU | gửi lại `skus` không có SKU đó (cùng endpoint) | `POST /product/remove sku_id_list=["SkuId_<item>_<sku>"]` |
| Id SKU cũ | giữ nguyên | giữ nguyên |
| Duyệt lại | có (`AUDITING`); trong lúc chờ, bản live vẫn là bản cũ | không thấy |

Một hàm cổng chung kiểu `addVariant(listing, newSkus)` / `removeVariant(listing, skuIds)` đứng được. Mỗi adapter tự quyết có gửi lại SKU cũ hay không. TikTok cần thêm trạng thái "đang chờ sàn duyệt" cho SKU mới và SKU đang bỏ.

### 2c.4 Dọn dẹp

| Sàn | Sản phẩm | Xoá | Đọc lại |
|---|---|---|---|
| TikTok | `1738676009696855569` | `20261121050220523E6FCB907FA01CF3E2` | `20261121050221705E5DF5C101321E2A82` (`DELETED`); Search theo 5 seller sku `CM-T295-*` ra đúng 1 sản phẩm, `DELETED`: `2026112105060335586089C036FA14800B` |
| Lazada | `13517941999` | `0b14cd0417952087353908971` (1 SKU), `212a7eaa17952087447516151` (3 SKU còn lại) | `2151f12817952087452628694` (`E207 SKU not exist`) |
| Lazada | `13518063037` (tạo nhầm ở L2g) | `0b5f817717952086833833017` | `0bb4a98017952086838556012` (`E207`) |
| Lazada | GetProducts `sku_seller_list` 4 seller sku `CM-T295-LZ-*` | | `data: {}`: `2102e04417952087555241286` |

## 3. Kết luận cho thiết kế dùng chung nhiều sàn

### 3.1 Phần chung: mô hình trong app

| Khái niệm | Cả hai sàn | Gợi ý cho app |
|---|---|---|
| Sản phẩm gom biến thể | Một sản phẩm sàn (TikTok `product_id`, Lazada `item_id`) chứa nhiều SKU | Một sản phẩm cha trong app = một sản phẩm sàn; mỗi variant = một SKU sàn |
| Định danh SKU | Sàn sinh `sku_id`, trả kèm `seller_sku` | Lưu `external_sku_id` cho từng variant; **ghép theo `seller_sku`**, không theo vị trí (Lazada đổi thứ tự `sku_list`) |
| Trục | Mỗi SKU mang cặp (trục, giá trị); mọi SKU cùng bộ trục | Trục chuẩn của nhóm hàng (tối đa 2, README thong-so-san-pham mục 1) nằm trong giới hạn của cả hai sàn |
| Ảnh theo trục | Ảnh chỉ đi theo **một** trục | App chọn một trục ảnh (thường là Màu), mỗi giá trị của trục đó một ảnh. Adapter tự chuyển: TikTok `sku_img` theo giá trị, Lazada `Sku.Images` từng SKU cộng `hasImage` |
| Sửa giá, tồn | Theo `sku_id`, chỉ đổi đúng SKU gửi lên | Đường đẩy giá, tồn hiện tại theo từng SKU vẫn đúng sau khi gom |
| Giá trị trục | Tự đặt được (TikTok `value_name`; Lazada enumInput nhận chữ ngoài option). Lazada không kiểm giá trị cả ở `singleSelect` (mục 2b) | Giá trị trục trong app là chữ của công ty; adapter ánh xạ sang option sàn khi khớp, không khớp thì gửi chữ nguyên |
| Gợi ý category | Tên sản phẩm là tín hiệu chính, ảnh gần như không ảnh hưởng | Gửi tên (và mô tả nếu sàn nhận); luật đầu vào của từng sàn khai trong `suggestionRules` của adapter |

### 3.2 Luật riêng từng sàn (đi qua adapter hoặc dữ liệu ánh xạ)

| Luật | TikTok | Lazada |
|---|---|---|
| Tên thuộc tính biến thể | id có sẵn **hoặc tên tự đặt** (sàn sinh id mới, không có trong Get Attributes; tên tối đa 20 ký tự) | Sale prop leaf khai **hoặc tên tự đặt** (khoá chữ thường `variation`, `customize: true`, tên tối đa 50 ký tự); ~~chỉ sale prop leaf khai, tên tự đặt bị từ chối~~ (sửa 24/11/2026, commerio-backend#572) |
| Số thuộc tính biến thể tối đa | 3, cố định | 2, cố định (leaf có 3 sale prop vẫn chỉ 2; `Variation3`, `Variation4` chỉ có ở "rất ít" category, Commerio không hỗ trợ); ~~bằng số sale prop của leaf~~ (sửa 24/11/2026, commerio-backend#572) |
| Thuộc tính biến thể bắt buộc | Không có: `is_requried` chỉ áp cho PRODUCT_PROPERTY, mọi sales property đo được đều `false` | Có ở một số leaf (`is_mandatory=1`, 3/97 leaf quét được); thiếu bị từ chối `BIZ_CHECK_PROP_REQUIRED`, mỗi lần báo một prop |
| Giá trị có sẵn | Không có sẵn (`values: []`) | Có sẵn hàng trăm option (`Int:S`, `Đen`, …) |
| `value_id` | Theo chữ giá trị, dùng chung giữa các trục ("Đen" cùng id ở trục có sẵn và trục tự đặt) | Không có `value_id`; giá trị là chữ trong `saleProp` |
| Định danh trên phản hồi | `skus[] { id, seller_sku, sales_attributes[{ id, value_id }] }` | `sku_list[] { sku_id, shop_sku, seller_sku }` |
| Ảnh theo thuộc tính biến thể | `sku_img` trên 1 thuộc tính biến thể, bắt buộc đủ mọi giá trị của thuộc tính đó nếu đã gắn; thuộc tính nào cũng được | `hasImage` chỉ ở thuộc tính biến thể thứ nhất (adapter tự đưa thuộc tính gắn ảnh lên thứ nhất); ảnh trong `Sku.Images` từng SKU; sale prop `size` chuẩn không gắn ảnh |
| Cây category | Shop all-region bắt buộc `category_version: v2` (cả Create Product và Recommend) | Một cây |
| Gợi ý category | `product_title` 25–255 **ký tự**, nhận thêm `description`, `images` | `product_name` không giới hạn độ dài, `image_url` bắt buộc nhưng không ảnh hưởng kết quả, không nhận mô tả |
| Xoá sản phẩm | Delete Products theo `product_ids` (tối đa 20) | RemoveProduct theo `sku_id_list` (`SkuId_<item_id>_<sku_id>`); `seller_sku_list` lỗi E006 trên shop thử |

### 3.3 Hệ quả cho #295, #448 và thông số sản phẩm

1. **Ánh xạ trục phải có ánh xạ theo sàn**, không suy ra từ tên:
   - Trục chuẩn của nhóm hàng (Màu, Kích cỡ) cần ánh xạ (trục, platform) → mã trục sàn: TikTok `100000`/`100007`, Lazada `color_family`/`size`. Bảng có cùng hình dạng với ánh xạ thông số (trường, platform, mã attribute sàn) ở README thong-so-san-pham mục 6, nên dùng chung được.
   - Với Lazada, mã trục còn phải nằm trong danh sách sale prop của leaf đã chọn. Không có thì chưa đẩy được: chặn ở bước kiểm sẵn sàng, không đợi sàn từ chối.
   - TikTok không có ánh xạ thì gửi tên trục tự đặt. Sàn vẫn nhận, nhưng mất ích lợi của trục có sẵn: lọc trên sàn, gợi ý của sàn.
2. **Ghép chiều ngược (#497, `spec-from-match.ts:126`):**
   - TikTok trả id trục tự sinh cho trục tự đặt, nên không ghép được bằng cách so id với Get Attributes. Phải ghép theo ánh xạ (id có sẵn), rồi mới đến tên trục (`name`).
   - Lazada ghép theo `name` của sale prop.
3. **Mức sẵn sàng bán theo sàn:**
   - Lazada: thiếu giá trị cho sale prop `is_mandatory=1` của leaf là "chưa sẵn sàng".
   - TikTok: chỉ kiểm hình dạng (mọi SKU cùng bộ trục, tối đa 3 trục, ảnh trục đủ nếu có gắn).
   - Thuộc tính sản phẩm bắt buộc kiểm như hiện nay cho cả hai sàn.
   - App phải tự kiểm đủ trước khi đẩy, vì Lazada mỗi lần chỉ báo một lỗi.
4. **Giới hạn số trục nên là năng lực của adapter**, không ghi cứng:
   - TikTok: hằng số 3.
   - Lazada: số sale prop của leaf.
   - Trục chuẩn của app tối đa 2 nên không vượt sàn nào hiện có.
5. **Gợi ý category (#448):**
   - Gửi tên và mô tả; mô tả chỉ có tác dụng ở TikTok.
   - Tên dưới 25 ký tự thì TikTok không gọi được, kể cả khi có mô tả. Màn category dựa vào nguồn khác: category mà sản phẩm cùng nhóm hàng đã dùng trên sàn đó, và tìm trong cây.
   - Lazada luôn cần một `image_url` khác rỗng (ảnh đầu của sản phẩm). Không có ảnh thì không gọi được, đúng như `suggestionRules.needsImage` hiện có.
6. **Ảnh theo trục:**
   - App lưu ảnh theo giá trị của trục ảnh: một ảnh mỗi màu.
   - Adapter Lazada nhân ảnh đó ra từng SKU cùng màu.
   - TikTok bắt mọi giá trị của trục ảnh phải có ảnh, nên app chỉ bật "ảnh theo màu" khi đủ ảnh. Không đủ thì không gửi ảnh trục; sàn vẫn nhận (ca K).
7. **Định danh:** sau khi tạo, adapter trả danh sách (seller_sku → sku_id), app ghép theo `seller_sku`. Một sản phẩm cha một `external_product_id`, mỗi variant một `external_sku_id`. Mô hình này đúng cả hai sàn.

8. **Giá trị thuộc tính chọn một:** Lazada `singleSelect` nhận mọi chuỗi và lưu nguyên, nên app tự ép chọn trong option và gửi `name` theo `language_code` đã đọc. Ngày cấp giấy phép TikTok (`103000`) là chữ tự do: app lưu `YYYY-MM-DD`, adapter đổi định dạng khi gửi (đề xuất, sàn chưa có tài liệu xác nhận).

Những điểm chưa kiểm:
- leaf Lazada có từ 3 sale prop trở lên;
- ~~thêm SKU hoặc thêm giá trị trục vào sản phẩm đã có trên sàn~~: đã đo ở mục 2c;
- Lazada GetCategorySuggestion với `image_url` rỗng gửi đúng cách.
