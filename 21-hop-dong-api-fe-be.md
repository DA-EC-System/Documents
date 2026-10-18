# Hợp đồng API giữa FE và BE

> Nguồn: Khoa soạn 15/10/2026 (`can-chot-voi-be.md`), Thành chốt 16/10/2026. Phạm vi: các phần FE đã làm từ FE PR #24 đến #32. Từ nay đây là đặc tả API cho BE; mock của FE (`src/mocks/handlers.ts`) phải khớp với file này. Đổi hợp đồng thì sửa file này trước.

## 0. Kết luận chốt 16/10/2026

Mọi đường dẫn trong file tính từ **`/api/v1`**. Đồng ý toàn bộ đề xuất của FE, trừ các chỗ ghi "Đồng ý một phần" hoặc ghi rõ cách chốt khác: C1, C2, C4, A1, A2, A3, A6, M1, G1, K8.

**FE (Khoa) sửa:**
- [ ] `VITE_API_BASE_URL=/api/v1`; đổi `/auth/*` thành `/identity/*` (A3), `/company/modules` thành `/platform/modules` (M1)
- [x] Mã lỗi viết gạch dưới, đọc từ trường `code` (C2): FE đã đúng, không phải sửa
- [ ] Access token chỉ giữ trong bộ nhớ, bỏ localStorage; tải lại trang thì gọi `POST /identity/refresh`; gửi kèm cookie (`withCredentials: true`) (A1, A2)
- [ ] Nút Google dùng Google Identity Services, gửi ID token (A6)
- [ ] Test `src/utils/sku.ts` theo bộ ví dụ ở mục 9 (P1)
- [ ] Lấy danh mục quyền từ `GET /identity/permissions`, đổi mã trong `src/utils/permissions.ts` theo mục 8 (I4)
- [ ] Mock đổi theo mục 10: bản ghi công ty khác trả 404 `not_found` (V1, V6); thêm `invalid_credentials`, `account_locked`, `forbidden`, `company_not_selected` (V2–V5); 422 kiểm dữ liệu có `code: validation_failed` (V45); API quản trị nền tảng dùng `version_conflict` (V18)
- [ ] Thuộc tính có ô `code` cho từng giá trị, `sku.ts` sinh SKU từ `code` (V21)
- [ ] Ẩn tab Nhập hoàn khi `VITE_USE_MOCKS=false` tới P4 (V34)
- [ ] Ghi quyết định dùng Vite + React 18 + MUI (khác CLAUDE.md) và lý do vào `docs/` (V44)

**BE sửa:**
- [x] Lỗi kiểm dữ liệu trả 422, `errors` dạng `{ "ceo.email": "…" }`; thêm trường `code`; mã lỗi viết gạch dưới (C1, C2): commerio-backend#41
- [x] ERD: `attribute_values.code`, `stock_issues.kind`, `note` và `created_by` cho phiếu, `pricelists.shop_id` unique (D27–D29 trong `docs/19`): Report#31
- [x] Báo cáo Phần 3: sửa đoạn lưu token và đăng nhập Google theo A1, A6: Report#32
- [x] Danh mục mã quyền đầy đủ và quyền vai trò có sẵn (I4): mục 8
- [x] Bộ ví dụ SKU (P1): mục 9
- [ ] Làm API theo hợp đồng: mỗi issue backend đã ghi mục cần theo

---

Cập nhật: 15/10/2026. Phạm vi: các phần FE đã làm từ PR #24 đến #32. Hiện FE chạy bằng mock MSW (`src/mocks/handlers.ts`). Khi chưa chốt, hợp đồng trong mock là đề xuất của FE.

Cột **Trạng thái**: kết luận đã chốt. Điểm mới phát sinh thì thêm dòng với trạng thái `Chờ BE`.

---

## 1. Quy ước chung

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| C1 | Lỗi theo ô trong Problem Details | 422 có `errors: { [field]: string }`, field lồng viết dạng `ceo.email` | Đồng ý. BE đổi lỗi kiểm dữ liệu từ 400 sang 422 và `errors` từ mảng sang object |
| C2 | Trường mở rộng trong Problem Details | `code` (mã lỗi máy đọc), `current` (bản mới nhất khi 409 `version_conflict`), `member` (khi 409 `already_member`) | Đồng ý. Mã lỗi viết gạch dưới (`validation_failed`, `not_found`); BE giữ thêm `type: /problems/<code>` theo RFC 9457 |
| C3 | Khoá lạc quan | Mọi bản ghi sửa được có `version`; PUT gửi `version` trong body, DELETE gửi `?version=`; lệch thì 409 `version_conflict` kèm `current` | Đồng ý. ERD đã có `version` ở mọi bảng sửa được theo quy ước (D30) |
| C4 | Công ty đang làm việc | Lấy từ token sau `/auth/select-company`, không truyền `companyId` trong URL hay body; đụng dữ liệu công ty khác trả 403 | Đồng ý một phần: công ty lấy từ token như đề xuất; bản ghi của công ty khác trả **404** vì RLS không thấy bản ghi đó, tránh lộ bản ghi có tồn tại. 403 dùng cho thiếu quyền |
| C5 | Phân trang | Query `page` (từ 1), `pageSize`; response `{ items, total, page, pageSize }` | Đồng ý |
| C6 | Múi giờ của bộ lọc ngày | `from`/`to` dạng `yyyy-mm-dd`, tính trọn ngày theo giờ Việt Nam (UTC+7) | Đồng ý |

## 2. Xác thực — UC-PI-01, 03, 04 (FE PR #24, #26)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| A1 | Lưu token | UC-PI-03 yêu cầu cookie HttpOnly. FE hiện giữ access token trong localStorage, chờ BE có refresh token | Đồng ý một phần: refresh token trong cookie `HttpOnly; Secure; SameSite=Strict`; access token trả trong body và FE **chỉ giữ trong bộ nhớ, không lưu localStorage**. Tải lại trang thì gọi `/identity/refresh` |
| A2 | Refresh token | `POST /auth/refresh` bằng cookie HttpOnly; access token trả trong body, thời hạn ngắn | Đồng ý, đường dẫn là `POST /identity/refresh` (xem A3). Access token sống 15 phút |
| A3 | Hợp đồng `/auth/*` | `login`, `select-company`, `register`, `google`, `change-password` (xem `src/types/auth.ts`) | Đồng ý một phần: giữ nội dung, đổi tiền tố `/auth/*` thành `/identity/*` (`/identity/login`, `/identity/register`, `/identity/google`, `/identity/select-company`, `/identity/change-password`, `/identity/me`, `/identity/refresh`, `/identity/logout`). Lý do: đường dẫn BE là `/api/v1/<module>/…` |
| A4 | Mã lỗi | `email_taken`, `password_change_required` (403), `google_account_not_found`, `company_locked` (403) | Đồng ý |
| A5 | Quy tắc mật khẩu | 8–72 ký tự, có chữ và số | Đồng ý. BE băm bằng argon2id |
| A6 | Google (commerio-backend#7) | FE lấy ID token bằng Google Identity Services rồi gửi `POST /auth/google`, hay BE làm luồng chuyển hướng OAuth2? Nút Google đang tạm khoá khi chạy với BE thật | Chốt cách thứ nhất: FE lấy ID token bằng Google Identity Services, gửi `POST /identity/google`; BE kiểm chữ ký ID token. Không làm luồng chuyển hướng OAuth2 (commerio-backend#7) |
| A7 | Quên mật khẩu | Không làm (D26 bỏ `password_reset_tokens`) | Đã thống nhất theo D26 |

## 3. Nhân viên và vai trò — UC-PI-05, 06 (FE PR #27, commerio-backend#7 nhân viên, #8 vai trò)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| I1 | Hợp đồng `/identity/*` | `permissions`, `roles` (CRUD), `staff` (danh sách, thêm, đổi vai trò, `lock`/`unlock`); bảng chi tiết ở mô tả PR #27 | Đồng ý |
| I2 | Thêm nhân viên | 201 `{ outcome: 'invited' \| 'added', member }`. Email đã có trong công ty: 409 `already_member` kèm `member`. Email có tài khoản ở công ty khác: thêm vào, không lộ công ty kia | Đồng ý |
| I3 | Mã lỗi | `role_name_taken`, `permission_not_held`, `builtin_role`, `role_in_use`, `protected_account` | Đồng ý |
| I4 | Danh mục mã quyền | `identity.account.view\|manage`, `identity.role.view\|manage`; docs/19 mới có hai ví dụ, cần danh mục đầy đủ | Đồng ý. Danh mục đầy đủ và quyền của vai trò có sẵn chốt ở mục 8; BE seed theo mục 8 (commerio-backend#4) |
| I5 | Giới hạn gán quyền | Không gán vai trò CEO qua màn này; không thêm hay gỡ vai trò có quyền mình không có | Đồng ý |

## 4. Phân hệ và nhật ký — UC-PI-02, 07 (FE PR #29, commerio-backend#10)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| M1 | Hợp đồng | `GET /company/modules`, `PUT /company/modules/:code`, `GET /audit/logs`, `GET /audit/logs/:id` | Đồng ý một phần: `/company/modules` đổi thành `/platform/modules` (bảng `platform.company_modules`); `/audit/logs` giữ nguyên |
| M2 | Mã lỗi | `module_state_changed` (409 kèm `current`), `module_has_data`, `ai_consent_required` | Đồng ý |
| M3 | Quyền `platform.module.manage` (CEO), `platform.audit.view` (CEO, Admin) | Không nằm trong danh mục quyền nên không cấp được cho vai trò tuỳ biến; BE vẫn tự kiểm | Đồng ý |
| M4 | Phân hệ vừa tắt ở phiên nhân viên khác | Menu của nhân viên đang đăng nhập chỉ cập nhật khi tải lại trang hoặc chọn lại công ty. BE phải chặn API của phân hệ đã tắt. Mock đang trả 403 `module_disabled` | Đồng ý |
| M5 | Dạng bản ghi nhật ký | Theo ERD `audit.audit_logs`: `action` create/update/delete, `entity_type`, `entity_id`, `before`, `after` | Đồng ý |

## 5. Sản phẩm, danh mục, thuộc tính — UC-CP-01, 02 (FE PR #30, commerio-backend#12, #14 ảnh)

### 5.1 Quy tắc SKU (QT-11, D14, D25)

FE tự sinh SKU để xem trước (`src/utils/sku.ts`). **BE phải sinh SKU giống hệt** thì bản xem trước mới khớp với SKU thật.

- Ký tự cho phép ở phần chữ cố định: A-Z, 0-9, `-`, `_`. Tổng độ dài quy tắc tối đa 40.
- `{SEQ}` hoặc `{SEQ:n}`: bắt buộc, đúng một lần. Là số thứ tự của danh mục, đệm 0 đủ n chữ số (n từ 1 đến 9, mặc định 4).
- `{VAL}`: tuỳ chọn, tối đa một lần. Là mã các giá trị thuộc tính của biến thể, nối bằng `-` theo thứ tự thuộc tính.
- Mã giá trị: bỏ dấu (`đ` → `D`), viết hoa, chỉ giữ A-Z0-9, cắt còn tối đa 6 ký tự. Ví dụ `Xanh navy` → `XANHNA`.
- Biến thể không có thuộc tính: `{VAL}` rỗng và bỏ luôn dấu nối thừa (`AO-{SEQ}-{VAL}` → `AO-0003`).
- Mỗi biến thể dùng một số thứ tự, sinh lần lượt theo thứ tự biến thể trong request.

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| P1 | Cú pháp quy tắc và cách sinh mã giá trị | Như trên | Đồng ý. Bộ ví dụ dùng chung ở mục 9, FE và BE đều viết test theo bảng này |
| P2 | Mã giá trị trùng nhau sau khi cắt 6 ký tự (vd `Xanh navy` và `Xanh nhạt`) | Chưa xử lý. Đề xuất: cho mỗi giá trị trường `code` sửa được, mặc định sinh như trên | Đồng ý: thêm `catalog.attribute_values.code` (D27) |
| P3 | Đổi quy tắc SKU của danh mục | Chỉ áp dụng cho SKU sinh sau, SKU đã cấp giữ nguyên | Đồng ý |
| P4 | Danh mục có `skuNextSeq` | Trả trong `GET /catalog/categories` để FE xem trước | Đồng ý: `catalog.categories.sku_next_seq` đã có trong ERD |

### 5.2 Hợp đồng API

| Method | Path | Ghi chú |
|---|---|---|
| GET | `/catalog/categories` | Kèm `skuPattern`, `skuNextSeq`, `productCount`, `version` |
| POST, PUT, DELETE | `/catalog/categories[/:id]` | Quyền `catalog.category.manage` |
| GET | `/catalog/attributes` | Mỗi giá trị có `inUse`; thuộc tính có `productCount` |
| POST, PUT, DELETE | `/catalog/attributes[/:id]` | PUT gửi `values: [{ id?, value }]`; giá trị cũ không có trong danh sách là bị xoá |
| GET | `/catalog/products?search&categoryId&status&page&pageSize` | `search` khớp tên hoặc SKU; `status` = `active` (mặc định) hoặc `archived`; dòng có `category`, `variantCount`, `thumbnailUrl` |
| GET | `/catalog/products/:id` | Kèm `images[]` theo thứ tự, `variants[]` (kể cả đã ngừng bán, có `archivedAt`) |
| POST | `/catalog/products` | `{ name, categoryId, description, imageFileIds, variants: [{ attributeValueIds }] }` |
| PUT | `/catalog/products/:id` | `{ name, description, imageFileIds, version }`, không gửi danh mục và biến thể |
| DELETE | `/catalog/products/:id?version=` | Lưu trữ |
| POST | `/catalog/products/:id/variants` | `{ attributeValueIds }`. 201 nếu tạo mới; 200 nếu tổ hợp từng ngừng bán, bán lại với SKU cũ |
| DELETE | `/catalog/products/:id/variants/:variantId` | Ngừng bán |
| POST | `/files/uploads` | `{ fileName, contentType, sizeBytes, purpose: 'product_image' }` → `{ fileId, uploadUrl, headers }` |
| PUT | `uploadUrl` | FE gửi thẳng file kèm `headers`, không gắn token Commerio |

### 5.3 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `in_use` | 409 | Xoá danh mục, thuộc tính hoặc giá trị thuộc tính đang có sản phẩm dùng |
| `variant_exists` | 409 | Thêm biến thể có tổ hợp đã có và đang bán |
| `last_variant` | 409 | Ngừng bán biến thể cuối cùng còn bán |
| `product_has_active_orders` | 409 | Xoá sản phẩm còn đơn hàng đang xử lý |
| `product_archived` | 409 | Sửa sản phẩm đã xoá |
| `version_conflict` | 409 | Như C3 |
| `file_type_not_allowed` | 422 | Ảnh không phải JPG, PNG, WebP |
| `file_too_large` | 422 | Ảnh lớn hơn 5 MB |
| (lỗi theo ô) | 422 | `errors.name`, `errors.categoryId`, `errors.images`, `errors.variants`, `errors.skuPattern`, `errors.values` |

### 5.4 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| P5 | Xoá sản phẩm, biến thể | Là lưu trữ (`archived_at`); SKU không bao giờ cấp lại | Đồng ý |
| P6 | Đổi danh mục sau khi tạo | Không cho, vì SKU đã sinh theo danh mục | Đồng ý |
| P7 | Thêm hoặc ngừng bán biến thể | Không tăng `version` của sản phẩm, để người đang mở form sửa không bị 409 oan. Tạo sản phẩm cũng không tăng `version` của danh mục | Đồng ý |
| P8 | Giới hạn | Tối đa 100 biến thể mỗi lần tạo, 9 ảnh mỗi sản phẩm; mọi biến thể của một sản phẩm cùng bộ thuộc tính | Đồng ý |
| P9 | Ảnh đã tải nhưng không gắn vào sản phẩm | BE tự dọn sau một thời gian (đề xuất 24 giờ) | Đồng ý: worker dọn ảnh không gắn sau 24 giờ |
| P10 | Ảnh chưa PUT xong mà đã gửi `fileId` | 422 `errors.images` | Đồng ý |
| P11 | Quyền mới | `catalog.product.view`, `catalog.product.manage`, `catalog.category.manage`; CEO và Admin có cả ba, Sale chỉ có view | Đồng ý |

## 6. Bảng giá — UC-CP-03 (FE PR #31, commerio-backend#14)

### 6.1 Hợp đồng API

| Method | Đường dẫn | Ghi chú |
|---|---|---|
| GET | `/pricing/pricelists` | Mảng `Pricelist`, bảng chuẩn đứng đầu. Mỗi dòng có `type`, `shop {id, shopName, platform} \| null`, `pricedCount`, `variantCount`, `version`, `updatedAt` |
| GET | `/pricing/pricelists/:id` | Một `Pricelist` |
| GET | `/pricing/pricelists/:id/items` | Mọi biến thể đang bán: `variantId, productId, productName, sku, attributesLabel, categoryId, thumbnailUrl, price, standardPrice`. Không phân trang, FE lọc và phân trang tại chỗ |
| POST | `/pricing/pricelists` | `{ name, shopId, copyFromStandard }` → 201. Chỉ tạo bảng theo gian hàng |
| PUT | `/pricing/pricelists/:id` | `{ name, version }`: đổi tên |
| DELETE | `/pricing/pricelists/:id?version=` | 204 |
| PUT | `/pricing/pricelists/:id/items` | `{ version, items: [{ variantId, price \| null }] }`: chỉ gửi dòng đã đổi; `null` là bỏ giá. Trả `Pricelist` mới |

### 6.2 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `in_use` | 409 | Xoá bảng giá chuẩn; xoá bảng của gian hàng chưa ngắt kết nối |
| `version_conflict` | 409 | Như C3, kèm `current` là `Pricelist` mới nhất |
| (lỗi theo ô) | 422 | `errors.name`, `errors.shopId` khi tạo hoặc đổi tên |
| (lỗi theo dòng) | 422 | `errors["items.<variantId>"]`: giá âm, không nguyên, quá 10 tỷ, biến thể không còn bán, gửi trùng. `errors.items` khi danh sách rỗng hoặc quá 2000 dòng |

### 6.3 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| G1 | Kiểu giá | Số nguyên đồng (JSON number), 0 ≤ giá ≤ 10 tỷ. ERD để `numeric(18,2)`; FE không cho nhập lẻ | Đồng ý một phần: API dùng số nguyên đồng như đề xuất; DB giữ `numeric(18,2)`, BE tính bằng `decimal.js` |
| G2 | Bảng giá chuẩn | Mỗi công ty đúng một bảng, BE tạo sẵn khi tạo công ty, không xoá được; đổi tên được | Đồng ý |
| G3 | Bảng theo gian hàng | Tối đa một bảng mỗi gian hàng (`unique(shop_id)`); không tạo cho gian hàng đã ngắt | Đồng ý: `pricing.pricelists.shop_id` unique (D29) |
| G4 | "Đang được sử dụng" (UC-CP-03 ngoại lệ xoá) | Bảng chuẩn luôn đang dùng; bảng gian hàng đang dùng khi gian hàng chưa ở trạng thái `disconnected`. Khi có phân hệ Đơn hàng, cần thêm điều kiện "còn đơn đang xử lý lấy giá từ bảng này"? | Đồng ý. Điều kiện "còn đơn đang xử lý lấy giá từ bảng này" thêm ở P4 khi có phân hệ Đơn hàng |
| G5 | Biến thể chưa có giá trong bảng gian hàng | Lấy giá chuẩn; trong bảng chuẩn cũng chưa có thì đơn không lấy được giá (Đơn hàng xử lý sau) | Đồng ý |
| G6 | Lưu giá | Một lần `PUT items` là một giao dịch: lỗi một dòng thì không lưu dòng nào. Chỉ tăng `version` và ghi nhật ký khi có giá thật sự đổi; nhật ký chỉ ghi các dòng đổi | Đồng ý |
| G7 | `copyFromStandard` | Chép giá tại lúc tạo; sau đó hai bảng độc lập | Đồng ý |
| G8 | Biến thể hoặc sản phẩm bị ngừng bán | Giá vẫn giữ trong DB nhưng không hiện trên lưới và không tính vào `pricedCount`; bán lại thì giá cũ hiện lại | Đồng ý |
| G9 | Số dòng | `GET items` trả toàn bộ, ổn tới vài nghìn biến thể. Nếu công ty lớn hơn, cần phân trang phía BE và FE đổi lưới sang chế độ server | Đồng ý. Xem lại khi một công ty quá 2000 biến thể |
| G10 | Quyền mới | `pricing.pricelist.view` (CEO, Admin, Sale), `pricing.pricelist.manage` (CEO, Admin). Tạo bảng gian hàng cần thêm phân hệ Kênh bán bật và quyền xem gian hàng | Đồng ý |

## 7. Kho — UC-IN-01, 02, 03 (FE PR #32, commerio-backend#16)

### 7.1 Hợp đồng API

| Method | Đường dẫn | Ghi chú |
|---|---|---|
| GET | `/inventory/stock?page=&pageSize=&search=&categoryId=&belowMin=` | `{ items: StockLevel[], total, page, pageSize, summary: { variantCount, belowMinCount, totalValue \| null } }`. `StockLevel`: `variantId, productId, productName, sku, attributesLabel, category {id, name}, onHand, reserved, available, minQty \| null, belowMin, reorderVersion, avgCost \| null, stockValue \| null` |
| GET | `/inventory/stock/:variantId` | `{ level, moves }`; `moves` tối đa 100 dòng mới nhất: `qtyChange, onHandAfter, document {id, number, type, kind}, unitCost \| null, doneAt, doneBy` |
| PUT | `/inventory/stock/:variantId/reorder-rule` | `{ minQty: number \| null, version }`; `null` là bỏ ngưỡng. Trả `StockLevel` mới |
| GET | `/inventory/documents?page=&pageSize=&type=&status=&search=` | Danh sách `StockDocSummary`: `number, type, kind, status, note, reference, lineCount, totalQty, createdBy, createdAt, postedBy, postedAt, version` |
| GET | `/inventory/documents/:id` | `StockDoc` = summary + `lines [{variantId, sku, productName, attributesLabel, quantity, unitCost \| null}]` |
| POST | `/inventory/documents` | `{ type: 'receipt' \| 'issue', note, lines: [{variantId, quantity, unitCost?}] }` → 201, phiếu nháp lập tay |
| PUT | `/inventory/documents/:id` | `{ note, lines, version }`: chỉ sửa phiếu nháp lập tay |
| POST | `/inventory/documents/:id/post` | `{ version }`: ghi sổ, tồn đổi ngay |
| POST | `/inventory/documents/:id/cancel` | `{ version }`: chỉ huỷ được phiếu nháp |
| GET | `/inventory/returns` | Đơn giao không thành công: `orderId, orderCode, customerName, customerPhone, shipmentCode, failedReason, failedAt, lines [{variantId, sku, productName, attributesLabel, quantity}], receipt {id, number} \| null`. Đơn chưa xử lý đứng đầu |
| POST | `/inventory/returns` | `{ orderId, lines: [{variantId, quantity}], note }` → 201, phiếu nhập hoàn đã ghi sổ |

Số phiếu FE đề xuất: `PN-000001` (nhập), `PX-000001` (xuất), đánh số riêng theo công ty.

### 7.2 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `version_conflict` | 409 | Đặt ngưỡng, sửa, ghi sổ, huỷ phiếu khi `version` cũ; kèm `current` mới nhất (`StockLevel` hoặc `StockDoc`) |
| `not_draft` | 409 | Sửa, ghi sổ, huỷ phiếu không còn ở trạng thái nháp, hoặc sửa phiếu không phải lập tay |
| `already_processed` | 409 | Nhập hoàn đơn đã có phiếu; `detail` nêu số phiếu đã lập |
| `insufficient_stock` | 422 | Ghi sổ phiếu xuất vượt khả dụng; kèm `errors["lines.<i>.quantity"]` = "Chỉ còn X khả dụng" |
| (lỗi theo ô) | 422 | `errors.minQty`; `errors.note`; `errors["lines.<i>.variantId \| quantity \| unitCost"]` theo chỉ số dòng; `errors.lines` khi phiếu rỗng hoặc nhập hoàn toàn số 0 |

### 7.3 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| K1 | Số tồn | `available = onHand − reserved`; `reserved` là tổng giữ chỗ `active` của đơn. Phiếu xuất tay chỉ lấy phần khả dụng | Đồng ý |
| K2 | Giá vốn | Bình quân gia quyền, tính lại khi ghi sổ phiếu nhập mua/lập tay. Nhập hoàn lấy giá vốn hiện tại, không đổi bình quân. Phiếu xuất ghi nhận giá vốn lúc xuất | Đồng ý |
| K3 | Ai thấy giá | Giá vốn, giá trị tồn chỉ trả về cho người có `inventory.cost.view` (CEO), người khác nhận `null`. FE đề xuất thêm: người lập phiếu (`inventory.receipt.create`) thấy và nhập được giá nhập trên phiếu nhập lập tay, nhưng không thấy giá vốn bình quân | Đồng ý |
| K4 | Phiếu xuất tay | ERD chỉ có `receipt_kind`; FE thêm phiếu xuất lập tay (`kind: 'manual'`, bắt buộc ghi lý do) cho hàng hỏng, mất, kiểm kê lệch. Phiếu xuất theo đơn (`kind: 'order'`) do phân hệ Đơn hàng sinh, kho chỉ xem | Đồng ý: `inventory.stock_issues.kind` (`manual`, `order`), thêm `note`, `created_by` cho phiếu nhập và xuất (D28) |
| K5 | Quyền Admin | UC-IN-01, 02 cho Admin xem tồn và đặt ngưỡng, nên mock gán Admin `inventory.stock.view` và `inventory.reorder.manage` (trái với ghi chú cũ "Admin không có quyền kho"). Admin không lập phiếu, không thấy giá vốn | Đồng ý |
| K6 | Quyền mới | `inventory.receipt.create` (lập, ghi sổ, huỷ phiếu và nhập hoàn), `inventory.reorder.manage`, `inventory.cost.view`; `inventory.stock.view` đã có | Đồng ý |
| K7 | Ngưỡng tồn | Số nguyên ≥ 0 so với số khả dụng; `belowMin = available < minQty`. Thông báo dưới ngưỡng (QT-16) và sinh đơn mua nháp do BE làm, FE chỉ hiện cảnh báo trên lưới | Đồng ý |
| K8 | Nhập hoàn | Mỗi đơn nhập hoàn một lần; số thực nhận từ 0 tới số đã xuất, khác số đã xuất thì bắt buộc ghi chú. Phiếu ghi sổ ngay, dòng số 0 bị bỏ. Danh sách đơn hiện là dữ liệu mock thay cho phân hệ Đơn hàng/Giao vận | Đồng ý một phần: luật nhập hoàn giữ như đề xuất, nhưng `/inventory/returns` cần đơn hàng nên BE làm ở P4 (commerio-backend#25); tới đó FE giữ mock |
| K9 | Đẩy tồn lên sàn (QT-46) | Sau mỗi lần ghi sổ BE đẩy số khả dụng lên các gian hàng; FE chưa hiện trạng thái đồng bộ | Đồng ý |
| K10 | Ghi sổ | Một lần ghi sổ là một giao dịch, khoá dòng tồn để tránh hai phiếu xuất cùng lấy một số khả dụng. Phiếu đã ghi sổ không sửa, không huỷ; sai thì lập phiếu ngược | Đồng ý |

## 8. Danh mục quyền (I4, chốt 16/10/2026)

Mã dạng `<module>.<đối tượng>.<hành động>`. Giữ nguyên mọi mã FE đang dùng; thêm mã cho P3–P6 theo danh sách UC (`Documents/14`). Quyền của phân hệ chưa bật không có hiệu lực. CEO có mọi quyền. Hai quyền `platform.*` không nằm trong danh mục cấp được cho vai trò tuỳ biến.

| Mã | Ý nghĩa | UC | CEO | Admin | Sale | Kho |
|---|---|---|---|---|---|---|
| `platform.module.manage` | Bật, tắt phân hệ (không cấp cho vai trò tuỳ biến) | PI-02 | ✓ | | | |
| `platform.audit.view` | Xem nhật ký thao tác (không cấp cho vai trò tuỳ biến) | PI-07 | ✓ | ✓ | | |
| `identity.account.view` | Xem tài khoản nhân viên | PI-05 | ✓ | ✓ | | |
| `identity.account.manage` | Thêm nhân viên, gán vai trò, khoá tài khoản | PI-05 | ✓ | ✓ | | |
| `identity.role.view` | Xem vai trò | PI-06 | ✓ | ✓ | | |
| `identity.role.manage` | Tạo, sửa, xoá vai trò tuỳ biến | PI-06 | ✓ | ✓ | | |
| `catalog.product.view` | Xem, tra cứu sản phẩm | CP-02, CP-04 | ✓ | ✓ | ✓ | ✓ |
| `catalog.product.manage` | Thêm, sửa sản phẩm và biến thể | CP-02 | ✓ | ✓ | | |
| `catalog.category.manage` | Danh mục, thuộc tính, quy tắc SKU | CP-01 | ✓ | ✓ | | |
| `pricing.pricelist.view` | Xem bảng giá | CP-03 | ✓ | ✓ | ✓ | |
| `pricing.pricelist.manage` | Tạo bảng giá, sửa giá | CP-03 | ✓ | ✓ | | |
| `inventory.stock.view` | Xem tồn kho | IN-01 | ✓ | ✓ | | ✓ |
| `inventory.receipt.create` | Lập, ghi sổ, huỷ phiếu nhập/xuất; nhập hoàn | IN-03 | ✓ | | | ✓ |
| `inventory.reorder.manage` | Đặt ngưỡng tồn | IN-02 | ✓ | ✓ | | |
| `inventory.cost.view` | Xem giá vốn, giá trị tồn | IN-01 | ✓ | | | |
| `purchasing.supplier.manage` | Quản lý nhà cung cấp | PU-01 | ✓ | ✓ | | |
| `purchasing.order.manage` | Lập, gửi duyệt, huỷ đơn mua; nhận hàng | PU-02, 04, 05 | ✓ | | | ✓ |
| `purchasing.order.approve` | Duyệt, từ chối đơn mua | PU-03 | ✓ | | | |
| `sales.customer.view` | Xem hồ sơ khách hàng | SF-02 | ✓ | ✓ | ✓ | |
| `sales.order.view` | Xem, theo dõi đơn, xem đơn theo kênh | SF-10, CH-03 | ✓ | ✓ | ✓ | |
| `sales.order.create` | Tạo, xác nhận đơn; xử lý đơn không đủ hàng | SF-01, 04, 05 | ✓ | ✓ | ✓ | |
| `sales.order.cancel` | Huỷ đơn | SF-06 | ✓ | ✓ | ✓ | |
| `fulfillment.order.process` | Nhặt, đóng gói theo lô, xuất kho | SF-07, 08 | ✓ | | | ✓ |
| `fulfillment.delivery.update` | Cập nhật trạng thái giao | SF-09 | ✓ | | ✓ | |
| `payment.link.create` | Tạo, gửi mã QR hoặc link thanh toán | PF-01 | ✓ | ✓ | ✓ | |
| `payment.transaction.view` | Xem giao dịch thanh toán | PF-03 | ✓ | | | |
| `payment.gateway.manage` | Cấu hình khoá cổng thanh toán | PF-11 | ✓ | ✓ | | |
| `finance.invoice.view` | Xem hoá đơn, phiếu thu, phiếu chi, sổ quỹ, kết quả đối soát | PF-04..10 | ✓ | | | |
| `finance.voucher.create` | Xác nhận COD, lập phiếu chi, hoàn tiền, xử lý khoản thu chưa khớp, ghi hoá đơn nhà cung cấp | PF-04..08 | ✓ | | | |
| `finance.reversal.create` | Lập chứng từ đảo | PF-09 | ✓ | | | |
| `channel.shop.view` | Xem gian hàng | CH-01 | ✓ | ✓ | ✓ | |
| `channel.shop.connect` | Kết nối gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.shop.update` | Sửa gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.shop.disconnect` | Ngắt gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.shop.sync` | Đồng bộ gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.listing.manage` | Ghép SKU, đẩy sản phẩm và giá lên sàn | CH-02 | ✓ | ✓ | | |
| `inbox.conversation.view` | Xem hội thoại | IB-01 | ✓ | ✓ | ✓ | |
| `inbox.conversation.reply` | Trả lời khách, tạo đơn từ hội thoại | IB-03, 04 | ✓ | ✓ | ✓ | |
| `inbox.conversation.assign` | Phân công hội thoại | IB-02 | ✓ | ✓ | | |
| `assistant.chat.use` | Hỏi trợ lý AI (chỉ trả số liệu người hỏi có quyền xem) | AI-01 | ✓ | ✓ | ✓ | ✓ |
| `assistant.document.manage` | Quản lý tài liệu nội bộ | AI-02 | ✓ | ✓ | | |
| `report.dashboard.view` | Xem báo cáo | RP-01 | ✓ | ✓ | | |
| `report.dashboard.export` | Xuất báo cáo ra tệp | RP-02 | ✓ | ✓ | | |

Ghi chú:
- Đổi so với mock FE: `fulfillment.order.approve` tách thành `fulfillment.order.process` và `fulfillment.delivery.update` (FE chưa làm màn P4 nên chưa ảnh hưởng). Thêm mới các mã P3–P6 chưa có trong mock.
- Admin không có quyền tài chính, giá vốn, lập phiếu kho (UC-PI-05, K5), nhưng có `purchasing.supplier.manage` vì UC-PU-01 giao Admin.
- "Người có quyền tài chính" ở UC-PF-04..09 là CEO hoặc vai trò tuỳ biến được cấp `finance.*`; không có vai trò Kế toán dựng sẵn.
- Vai trò "Chăm sóc khách hàng" trong mock là vai trò tuỳ biến ví dụ, không phải vai trò có sẵn.

## 9. Bộ ví dụ SKU dùng chung (P1, chốt 16/10/2026)

Sinh bằng `src/utils/sku.ts` của FE. BE viết test cho đúng các dòng này, FE giữ test tương ứng. Từ D27, `{VAL}` lấy `attribute_values.code` (mặc định bằng mã sinh từ giá trị theo bảng 9.2).

**9.1 Sinh SKU**

| Quy tắc | Số thứ tự | Giá trị thuộc tính | SKU |
|---|---|---|---|
| `AO-{SEQ:4}-{VAL}` | 12 | `Đen`, `XL` | `AO-0012-DEN-XL` |
| `AO-{SEQ}-{VAL}` | 3 | (không có) | `AO-0003` |
| `{VAL}-{SEQ:6}` | 1 | `Xanh navy`, `M` | `XANHNA-M-000001` |
| `QUAN_{SEQ:3}` | 7 | `Trắng` | `QUAN_007` |
| `GIAY-{SEQ:2}-{VAL}` | 123 | `Size 42` | `GIAY-123-SIZE42` (số vượt độ rộng thì giữ nguyên, không cắt) |
| `MP-{VAL}-{SEQ:5}` | 45 | `Hồng đất`, `50ml` | `MP-HONGDA-50ML-00045` |
| `DC{SEQ:1}{VAL}` | 9 | `Đỏ` | `DC9DO` |

**9.2 Mã giá trị**

| Giá trị | Mã |
|---|---|
| `Xanh navy` | `XANHNA` |
| `Xanh nhạt` | `XANHNH` |
| `Đỏ đô` | `DODO` |
| `Size 42` | `SIZE42` |
| `50ml` | `50ML` |
| `Ấm áp` | `AMAP` |

**9.3 Quy tắc sai (422, `errors.skuPattern`)**

| Quy tắc | Lỗi |
|---|---|
| `AO-{VAL}` | Quy tắc phải có đúng một {SEQ} để SKU không trùng |
| `AO-{SEQ}-{SEQ}` | Quy tắc phải có đúng một {SEQ} để SKU không trùng |
| `ao-{SEQ}` | Phần chữ cố định chỉ gồm A-Z, 0-9, "-" và "_" |
| `AO {SEQ}` | Phần chữ cố định chỉ gồm A-Z, 0-9, "-" và "_" |
| `AO-{SEQ:0}` | Số chữ số của {SEQ} từ 1 đến 9 |
| `AO-{VAL}-{VAL}-{SEQ}` | Chỉ dùng {VAL} một lần |

## 10. Điểm vênh phát hiện khi viết acceptance criteria (16/10/2026)

Gom từ lúc viết AC cho các issue P1–P2. **Đã chốt toàn bộ theo cột Đề xuất (Thành, 16/10/2026)**; các AC tương ứng đã thêm vào issue (dòng ghi `docs/21 V…`). Cột "Kéo theo" là chỗ phải sửa theo.

### 10.1 Mã lỗi và HTTP status

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V1 | Bản ghi công ty khác: UC-PI-02, 05, 06, 07, UC-CP-01..04, UC-IN-01, 02 ghi 403, C4 chốt 404 | Giữ 404 (C4) | Sửa đặc tả UC trong báo cáo; mock FE (`findOwned`, `ownedVariant`) đổi sang 404 |
| V2 | Sai email hoặc mật khẩu chưa có mã | 401 `invalid_credentials`, cùng một câu cho hai trường hợp | #4, FE#2 |
| V3 | Tài khoản bị khoá ở một công ty dùng chung `company_locked` | Thêm 403 `account_locked`; `company_locked` chỉ cho công ty bị khoá | #4, #7, FE#2 hiện hai thông báo khác nhau |
| V4 | Status chưa ghi | `email_taken` 409 kèm `errors["ceo.email"]`; `google_account_not_found` 401; ID token Google sai 401 `google_token_invalid`; `ai_consent_required` 422; `module_has_data` 409; `role_name_taken` 409 kèm `errors.name` | #4, #7, #8, #10 |
| V5 | Thiếu quyền và chưa chọn công ty chưa có `code` | 403 `forbidden`; 403 `company_not_selected` | #8 |
| V6 | Không tìm thấy dùng mã riêng (`role_not_found`) hay chung | Dùng chung 404 `not_found` | mock FE |
| V7 | Status thành công chưa ghi | Tạo 201 trả bản ghi; sửa 200 trả bản ghi mới; xoá 204; `POST /files/uploads` 201; đổi mật khẩu 204 | Mọi issue |
| V8 | `DELETE` thiếu `?version=` | 422 `errors.version` | Mọi API xoá |

### 10.2 Xác thực và tài khoản

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V9 | `login` khi mọi công ty hoặc membership đều bị khoá | `login` vẫn 200 kèm `memberships` có trạng thái; chỉ `select-company` chặn; FE hiện mờ | #4, FE#2 |
| V10 | API còn gọi được khi `password_change_required` | `/identity/me`, `/identity/change-password`, `/identity/refresh`, `/identity/logout` | #4 |
| V11 | Đăng nhập Google khi `google_sub` đã lưu khác `sub` mới | Từ chối 401 `google_account_not_found`; tài khoản còn mật khẩu thư mời thì vẫn phải đổi mật khẩu | #7 |
| V12 | Nhật ký đổi mật khẩu mang `company_id` nào | Để trống, như nhật ký cấp nền tảng (D4) | #4 |
| V13 | Đăng ký: giao dịch, bảng giá chuẩn | Tạo công ty, tài khoản, phân hệ, nhật ký trong một giao dịch, lỗi thì không còn gì. Bảng giá chuẩn: #14 thêm hàm trong `pricing/index.ts`, luồng đăng ký gọi khi pricing đã có; migration tạo cho công ty có sẵn | #4, #14 |
| V14 | Quy tắc mã số thuế, độ dài tên | Theo `FE/src/**/schemas.ts` | #4 |
| V15 | Mời email của tài khoản quản trị nền tảng | 422 `errors.email` | #7 |

### 10.3 Vai trò, phân hệ, quản trị nền tảng

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V16 | Vai trò có sẵn: QT-05 ghi CEO, Admin, Sale; mục 8 có thêm Kho | 4 vai trò có sẵn: CEO, Admin, Sale, Nhân viên kho | Sửa QT-05, UC-PI-06 |
| V17 | Quyền Admin: QT-08 ghi không có quyền kho, mua hàng | Theo mục 8: Admin xem tồn, đặt ngưỡng, quản lý nhà cung cấp; không lập phiếu, không giá vốn, không tài chính | Sửa QT-08 |
| V18 | API quản trị nền tảng (UC-PI-08) chưa có trong hợp đồng | Theo mock: `GET /platform/companies`, `POST /platform/companies/:id/lock` `{ reason, version }`, `POST /platform/companies/:id/unlock` `{ version }`, `GET /platform/audit-logs`; xung đột trả 409 `version_conflict` kèm `current` (không dùng `state_conflict`) | #10, mock FE |
| V19 | Bật/tắt phân hệ không gửi `version` | Ngoại lệ của C3: dùng `module_state_changed` như M2. Body `{ enabled, aiConsent? }`; trả `{ module, enabledModules }` | #10 |
| V20 | UC-PI-08 bước 6 (công ty bị khoá vẫn nhận thanh toán, đơn; dừng đẩy sàn) | Kiểm ở issue của P3, P4 (#21, #23), không ở #10 | — |

### 10.4 Sản phẩm, bảng giá

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V21 | D27 `attribute_values.code` chưa có trong API | `values: [{ id?, value, code? }]`; bỏ trống thì sinh từ `value` (bảng 9.2); trùng `code` trong một thuộc tính thì 422 `errors["values.<i>.code"]`; SKU dùng `code` | #12, FE#5, `sku.ts` |
| V22 | UC-CP-04 lọc theo kênh, xem giá chuẩn | Lọc theo gian hàng làm ở P3 (#19). Chi tiết sản phẩm: mỗi biến thể có `standardPrice`, catalog lấy qua `pricing/index.ts`, làm trong #14 | #14, #19 |
| V23 | Thêm biến thể thiếu hoặc thừa thuộc tính | 422 `errors.attributeValueIds` | #12 |
| V24 | Giới hạn độ dài và tên trùng chỉ có trong mock | Nhận các giới hạn trong mock làm hợp đồng; tên trùng trong công ty trả 409 `name_taken` kèm `errors.name` | #12, #14, #16 |
| V25 | Xoá danh mục chỉ còn sản phẩm đã lưu trữ | Vẫn `in_use`, vì SKU đã cấp theo danh mục | #12 |
| V26 | Ảnh lớn hơn khai báo khi PUT lên `uploadUrl` | BE kiểm kích thước thật khi gắn ảnh vào sản phẩm, quá 5 MB trả 422 `errors.images` | #14 |
| V27 | Một `version` cho cả bảng giá (đổi tên làm người sửa lưới bị 409) | Chủ ý, giữ | — |
| V28 | "Theo kênh" và "theo gian hàng" | Báo cáo dùng "theo gian hàng" | Sửa UC-CP-03, QT-12 |

### 10.5 Kho

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V29 | Làm tròn giá vốn | DB `numeric(18,2)` làm tròn nửa lên; API trả số nguyên đồng | #16 |
| V30 | `stockValue` | `onHand × avgCost`, làm tròn đồng | #16 |
| V31 | Sự kiện dưới ngưỡng | `inventory.stock_changed` mỗi lần ghi sổ đổi `available`; `inventory.below_threshold` phát một lần khi xuống dưới ngưỡng (`alert_active` bật), lên lại ≥ ngưỡng thì reset; đặt ngưỡng khi đã dưới ngưỡng thì phát ngay | #16, #38 |
| V32 | Số phiếu unique | Unique theo `(company_id, number)` | ERD đã sinh như vậy, ghi rõ |
| V33 | Chưa có ngưỡng | `reorderVersion = 0`; `minQty: null` thì xoá dòng `reorder_rules` | #16 |
| V34 | Tab Nhập hoàn khi chạy API thật | Ẩn khi `VITE_USE_MOCKS=false` tới P4 | FE#6 |

### 10.6 Hạ tầng

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V35 | Kafka, Redis ở staging | Chạy bằng `deploy/compose.yaml` trên máy Oracle | #37 |
| V36 | Chạy migration ở đâu | Runner CI chạy `drizzle-kit migrate` lên Supabase trước khi deploy | #37 |
| V37 | Dữ liệu demo | `npm run db:seed`, chạy lại không sinh trùng | #37 |
| V38 | Cookie refresh khi FE và API khác domain | Cùng domain: Caddy trên máy staging phục vụ FE ở `/` và API ở `/api`, HTTPS, giữ `SameSite=Strict` | #37 |
| V39 | Retry và dead-letter | 3 lần, chờ 1 s, 5 s, 30 s; topic `<topic>.dlq`; script đẩy lại từ dlq | #38 |
| V40 | Relay và RLS; giữ dòng outbox | ~~Relay dùng role DB riêng có `BYPASSRLS`~~ Đổi 18/10 (D5): relay chạy bằng role chủ bảng (đã bỏ qua RLS, Supabase có thể không cho tạo role `BYPASSRLS`); bộ xử lý sự kiện chạy dưới `withCompany`. Dòng đã gửi giữ 7 ngày rồi xoá | #38 |

### 10.7 Tài liệu và quy trình

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V41 | Đặc tả UC còn câu cũ | Sửa: UC-PI-04 bỏ nhánh quên mật khẩu (A7); UC-PI-03 lưu token theo A1, Google theo A6; UC-PI-02 bỏ chữ "Gateway"; UC-CP-02 SKU thuộc biến thể; 403 thành 404 (V1) | Báo cáo |
| V42 | #4, FE#2 làm cả UC-PI-04 nhưng tiêu đề không ghi | Thêm UC-PI-04 vào tiêu đề | Đã sửa |
| V43 | FE#1 đã đóng nhưng các việc A1, A2, A3 của FE chưa làm | Mở lại FE#1 đến khi đạt AC-3, 4, 5, 13 | FE#1 |
| V44 | FE dùng Vite + React 18 + MUI, khác stack trong CLAUDE.md (Next.js 16, React 19, Tailwind v4) | Ghi quyết định và lý do vào `docs/` như CLAUDE.md yêu cầu | Khoa |
| V45 | Mock trả 422 kiểm dữ liệu không có `code` | Mock thêm `code: validation_failed` | mock FE |

### 10.8 Quyết định khi soát P0–P2 11 issue của Thành (D1–D20, Thành chốt 18/10/2026)

Nguồn: bản soát `lam-issue` từng issue. Cột "Kéo theo" là issue phải làm theo.

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| D1 | `authorize` lấy quyền từ đâu | Đọc từ DB mỗi request: trạng thái công ty, membership, phân hệ bật, quyền. `perms` trong JWT chỉ để FE hiển thị | #8 |
| D2 | Cấp quyền của phân hệ đang tắt | Tạo/sửa vai trò gửi quyền phân hệ tắt: 422 `errors.permissions`. `PUT` giữ nguyên quyền phân hệ tắt mà vai trò đang có | #8, mock FE `lacking()` |
| D3 | Vai trò có sẵn, tên, khoá | 4 vai trò có sẵn (V16; AC-14 của #8 ghi 3 là cũ). Tên vai trò không phân biệt hoa thường, không trùng tên vai trò có sẵn. Membership khoá: 403 `account_locked`; công ty khoá: 403 `company_locked` | #8 |
| D4 | Topic và khung sự kiện | Mỗi module một topic `commerio.<module>`, key là mã đối tượng. Khung: `eventId` (uuid), `type`, `companyId`, `aggregateId`, `occurredAt`, `payload` | #38 |
| D5 | Ngữ cảnh công ty ở worker | Xem V40 | #38 |
| D6 | Thứ tự relay, chia tải | Mỗi lúc một relay (`pg_try_advisory_xact_lock`). Kafka dev 3 partition | #38 |
| D7 | Phát lại để dựng báo cáo | Bỏ lời hứa phát lại Kafka (`Documents/17` mục 4). Dựng lại báo cáo bằng tính lại từ dữ liệu gốc | #38, #29 |
| D8 | Cột ERD còn thiếu | Thêm `stock_moves.on_hand_after`, `done_by`, bảng `inventory.doc_counters`, `variant_attribute_values.position` | PR chuẩn bị |
| D9 | Ảnh, xoá sản phẩm, SKU trùng | Gửi ảnh trước khi #14 xong: 422. `product_has_active_orders` N/A tới khi #24 xong. Hai danh mục sinh trùng SKU: nhảy số kế tiếp. `renderSku` theo đúng hành vi FE | #12 |
| D10 | Danh sách tồn, nhập hoàn | Gọi `catalog.getVariants` qua `index.ts`, lọc và phân trang trong bộ nhớ. Phiếu nhập hàng hoàn thuộc #16. Đơn mua nháp khi dưới ngưỡng để #35 | #16 |
| D11 | Xác thực SSE | Bearer qua `fetch` (không dùng `EventSource`); stream đóng khi token hết hạn, FE nối lại bằng token mới. Sự kiện → quyền: đơn và thanh toán `sales.order.view` (thanh toán thêm `finance.invoice.view`), tồn `inventory.stock.view`, đơn mua `purchasing.order.approve`. Không lưu lịch sử thông báo | #33, FE#15 |
| D12 | Staging | `deploy/staging/compose.yaml` (api, worker, realtime, Redis, Kafka, Caddy); FE và `/api` chung domain qua Caddy, không bật CORS (V38); `trust proxy`. Chạy local trước, DB staging Supabase; image build amd64 + arm64 đẩy GHCR; deploy SSH chờ VPS. Seed chỉ dữ liệu P1 | #37 |
| D13 | Kubernetes, giám sát | Kustomize, thử trên Kubernetes của Docker Desktop, lên VPS dùng k3s. Prometheus + Grafana có dashboard. Migration chạy từ runner CI (V36), sửa `deploy/CLAUDE.md` | #36 |
| D14 | Schema chung, lỗi ERD tài chính | PR chuẩn bị tạo toàn bộ schema còn lại theo ERD (sales, fulfillment, channel, payment, finance, report…). `sales_invoices` bỏ unique `order_id`; `payment_vouchers` cho số âm; `payment_code` unique toàn hệ thống. #17, #24 bỏ phần schema | PR chuẩn bị, #17, #24 |
| D15 | Hàm ranh giới tiền của đơn | ~~trong module sales~~ Đổi 18/10 (A8 PR chuẩn bị): trạng thái tiền nằm ở `payment.order_payments` theo ERD, nên Thành viết ở **payment**: `initOrderPayment`, `cancelActiveLink`, `markRefundPending`, `markCodNotCollected`, `markDelivered` (fulfillment #25 gọi) và `markPaid`… (chỉ finance gọi). Sales chỉ export `getOrderForPayment`. Sales không gọi payment; link/QR do FE gọi API payment. Chiều gọi một chiều: fulfillment → finance → payment → sales; pricing → catalog; staff → access | #23, #27, #24, #25 |
| D16 | Webhook và công ty | Tìm `payment_code` toàn hệ thống bằng role chủ bảng, kiểm chữ ký bằng khoá cổng của đúng công ty, ghi dưới `withCompany`. SePay: URL webhook riêng mỗi công ty. Local dùng tunnel `cloudflared` | #27 |
| D17 | Link/QR không chờ #24 | Test trên đơn tạo bằng helper (repository của sales) | #23 |
| D18 | Báo cáo CEO | Tổng quan, lãi theo gian hàng (V28), chuỗi theo ngày, CSV. Cần `report.dashboard.view` + `finance.invoice.view`; giá vốn, lãi cần thêm `inventory.cost.view`. Bảng dựng sẵn, sự kiện chỉ là tín hiệu tính lại từ hàm tổng hợp của module nguồn | #29 |
| D19 | Đối soát sàn | Dòng khớp khi tìm được đơn, doanh thu sàn = `orders.total`, và `doanh thu − phí − vận chuyển ± điều chỉnh = tiền về`. Phiếu thu theo dòng khi bảng kê PAID, dòng âm không sinh phiếu. API tài chính của sàn giả lập do #30 thêm | #30 |
| D20 | API thanh toán, tài chính cho FE | Viết thành mục 12 trước khi code P4 | Khoa FE#9, FE#12 |

## 11. Hợp đồng giữa module (đề xuất 18/10/2026, chốt với Khang)

Module gọi nhau qua hàm export ở `src/modules/<tên>/index.ts` (luật ranh giới, `backend/CLAUDE.md`). Chốt chữ ký ở đây **trước khi** bên gọi bắt đầu code, để hai người làm song song: bên cung cấp export đúng chữ ký (có thể là bản tạm ném lỗi `not_implemented`), bên gọi code và test theo đó. Đổi chữ ký sau khi chốt thì sửa mục này trong cùng PR.

Mọi hàm ghi nhận `tx` của giao dịch hiện tại qua `inTransaction()` (`AsyncLocalStorage`), không truyền tham số. Hàm của luồng trong công ty chạy dưới role `commerio_app` với `app.company_id` đã đặt.

| Module cung cấp | Hàm (đề xuất) | Ai gọi | Issue cung cấp | Trạng thái |
|---|---|---|---|---|
| shared/auth, access | `authorize(permission)` (middleware) · `withCompany(companyId, fn)` (đặt role và `app.company_id` cho giao dịch) | mọi module, worker (#38) | #8 PR1 | đề xuất |
| platform | `publishEvent({ type, aggregateId, payload })` ghi outbox trong giao dịch hiện tại · `registerConsumer(type, handler)` chống trùng theo `event_id` | #16, #21, #25, #27, #29, #33 | #38 | chốt khung (D4–D7) |
| catalog | `getVariants(ids)` → tên, SKU, danh mục, thuộc tính | inventory, pricing, sales, channel | #12 PR2 | đề xuất |
| inventory | `reserve(orderId, lines)` · `release(orderId)` · `issueForOrder(orderId)` · `receiveReturn(orderId, lines)` | sales (#24, #25), channel (#21) | #16 | đề xuất |
| sales | `getOrderForPayment(orderId)` → tổng tiền, phương thức, trạng thái, khách | payment | Thành viết khung ở PR chuẩn bị; #24 giữ | chốt (D15 đổi) |
| payment | `initOrderPayment`, `cancelActiveLink`, `markRefundPending`, `markCodNotCollected`, `markDelivered` (fulfillment gọi) · `markPaid`, `markCodCollected`, `markRefunded`… (chỉ finance gọi) · `getOrderPayments`. Không export `createPaymentLink`: FE gọi `POST /payment/orders/:orderId/links` | fulfillment (#25), finance (#27) | #23, #27 (Thành) | chốt (D15 đổi) |
| finance | `issueInvoiceForOrder(orderId)` (gọi trong cùng giao dịch xuất kho) · `recordCodCollected(orderId, amount)` | fulfillment (#25) | #27 | đề xuất |

**Còn phải chốt cùng mục này** (từ bản soát P0–P2 ngày 18/10/2026):
- ~~#38: topic, ngữ cảnh công ty ở worker, V40, cột outbox~~ đã chốt ở mục 10.8 (D4–D7).
- ~~ERD tài chính~~ đã chốt D14, sửa trong PR chuẩn bị (không còn ở #23 PR1): `sales_invoices` bỏ unique `order_id` (chứng từ đảo cùng đơn); `payment_vouchers` cho phép số tiền âm của chứng từ đảo; `payment_code` unique toàn hệ thống (webhook đến không mang công ty).
- API thanh toán và tài chính cho FE#9, FE#12: mục 12 (D20), đang soạn.
