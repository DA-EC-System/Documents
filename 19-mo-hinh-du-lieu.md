# Mô hình dữ liệu MVP vòng đời hàng hoá

> Viết lại 28/10/2026 (Thành), thay bản ERD nháp 13/10/2026 (bản cũ: xem lịch sử git của file này).
> Cập nhật 31/10/2026: khớp snapshot drizzle `0010` của backend `main` (`cff7e6d`), 81 bảng.
> Cập nhật 02/11/2026: thêm `channel.api_usage` (migration `0013`) và schema `pgboss` của hàng việc nền (`0011`, `0012`), commerio-backend#102; 82 bảng của app.
> Nguồn: `24-flow-mvp-moi.md`, `25-vong-doi-ly-tuong.md`, `so-do-vong-doi/`, hợp đồng API `21` mục 14–20, báo cáo tiến độ gửi GVHD 28/10/2026, code backend nhánh `refactor/gom-6-module` (PR #97).
> Trạng thái: **Thành duyệt 28/10/2026**, đã dựng trên nhánh backend `feature/csdl-mvp` (tách từ `refactor/gom-6-module`). Chưa có dữ liệu thật trên DB nào nên migration được xoá hết, sinh lại từ đầu; DB staging cũng xoá làm lại.

## 0. Mục tiêu và tiêu chí xong

Dựng lại toàn bộ cơ sở dữ liệu để phục vụ đúng MVP (nhóm A–E và D4 theo báo cáo 28/10) và hợp đồng API `21` mục 14–20, theo 6 module lớn.

Xong khi:
1. `db/migrations/` chỉ còn bộ migration mới, sinh từ `schema.ts`, chạy được trên DB trống (PG17 và PG18).
2. Mọi bảng ở mục 3 có mặt; mọi CHECK, unique, RLS ở mục 2 và mục 3 có test integration chứng minh DB chặn được trường hợp sai.
3. `npm run check` xanh: code còn dùng bảng đã bỏ thì xoá cùng test của nó, code dùng bảng đổi hình thì sửa cho chạy.
4. Các tài liệu ở mục 6 không còn chia theo 19 module.

## 1. Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| D1 | **Mỗi module lớn một schema**: `core`, `product`, `order`, `finance`, `channel`, `insight`. Bỏ 18 schema cũ. Module con vẫn có `schema.ts` riêng, cùng khai báo `pgSchema('<module lớn>')` | Luật ranh giới đã cho repository join trong cùng module lớn; một schema cho một module lớn khớp với luật đó. RLS, quyền, tài liệu gọn hơn |
| D2 | **Xoá toàn bộ migration cũ**, sinh một bộ mới: `0000` extension (`vector`, `btree_gist`; `pg_trgm` thêm sau ở migration của commerio-backend#198 cho gợi ý ghép theo tên), `0001` bảng (drizzle sinh), `0002` RLS, quyền và ràng buộc viết tay, `0003` seed quyền và vai trò có sẵn (sinh từ `catalog.ts`) | Chưa có dữ liệu thật. Giữ migration cũ chỉ để rồi sửa chồng lên |
| D3 | **Chặn nghiệp vụ ở DB khi làm được trên một dòng**: CHECK cho số không âm, công thức số lượng, quy tắc người duyệt khác, trạng thái kéo theo cột bắt buộc | Service viết sai cũng không lọt. Quy tắc trải nhiều bảng thì để service |
| D4 | **Số tính được thì không lưu**: giữ lại chờ duyệt phiếu, đang về, còn thiếu cho đơn, số có thể bán, độ hoàn thiện, giai đoạn đơn, phần lớn cờ của đơn, lãi, việc cần làm (`GET /tasks`) | `25` §7.1: tính từ nguồn thì không lệch |
| D5 | **Chống bấm hai lần bằng `version`** (khoá lạc quan, hợp đồng `21` mục 14). Không làm bảng khoá idempotency cho thao tác người dùng. Webhook và dữ liệu sàn chống trùng bằng unique theo mã của sàn | Bấm lần hai mang `version` cũ thì nhận 409, đủ cho N5 |
| D6 | **Lịch sử trạng thái một bảng chung** `core.state_transitions` | N4, `statusHistory` của mọi thực thể (`21` mục 14.1) |
| D7 | **Bảng chỉ thêm**: thẻ kho, sổ thu chi, lịch sử trạng thái, nhật ký. `commerio_app` không có UPDATE, DELETE trên các bảng này | N2, N3, T1: sai thì thêm dòng điều chỉnh |
| D8 | Giữ nguyên hình các bảng ngoài vòng đời đã chạy tốt (tài khoản, vai trò, cổng thanh toán, hội thoại, trợ lý): chỉ đổi schema | Không có lý do sửa |
| D9 | Bỏ module con `pricing` (bảng giá chuẩn và bảng giá kênh). Giá chuẩn là cột của SKU; giá niêm yết theo sàn nằm ở listing và lần tính giá trong `channel`. **Phân hệ** `pricing` (mã bật/tắt, quyền `pricing.pricelist.*`) giữ nguyên vì là danh mục phân hệ của báo cáo | Bộ lọc giá theo sàn (`25` §6.2) thay bảng giá kênh |
| D10 | Schema `order` là từ khoá SQL: SQL viết tay ghi `"order".orders` | Giữ tên schema trùng tên module lớn; Drizzle tự thêm ngoặc kép |

## 2. Quy ước chung

- Mọi bảng thuộc công ty có `company_id uuid NOT NULL`, RLS `company_isolation` như cũ (`db/CLAUDE.md`).
- Bảng có thao tác ghi từ người dùng có `version integer`, `created_at`, `updated_at`. Bảng chỉ thêm có `created_at`.
- Tiền `numeric(18,2)`, VND. Số lượng `integer`.
- Trạng thái là enum PostgreSQL, tên và giá trị khớp máy trạng thái ở FE (`FE/src/lib/machines/*`).
- **Người duyệt khác**: bảng có bước duyệt mang `created_by`, `approved_by`, `self_approved boolean DEFAULT false` và `CHECK (approved_by IS NULL OR approved_by <> created_by OR self_approved)`. Service chỉ bật `self_approved` khi người làm là CEO hoặc công ty có một người dùng đang hoạt động (`25` §11, định nghĩa ở `21` mục 14.1). Áp cho **mọi** bước người duyệt khác của `25` §11, gồm cả `packages` (xác nhận thất lạc, xác nhận COD, huỷ bàn giao nhầm), `supplier_returns` (chốt kết quả), `order_settlements` (chấp nhận khoản lệch), `listings`/ghép SKU (đổi ánh xạ đã dùng): bảng nào có cặp cột người làm và người duyệt thì CHECK đổi theo cùng mẫu. `core.state_transitions` thêm `self_approved boolean NOT NULL DEFAULT false` để lịch sử và báo cáo CEO gắn nhãn.
- Số chứng từ (`number`) unique theo công ty, cấp từ `doc_counters` của module lớn.

## 3. Bảng theo module

Ký hiệu: **mới** là bảng chưa có; **đổi** là bảng cũ đổi hình; **giữ** là bảng cũ chỉ đổi schema. Chỉ ghi cột đáng nói; cột chung ở mục 2.

### 3.1 `core` (platform, identity, staff, access, audit, files, notification)

| Bảng | | Ghi chú |
|---|---|---|
| `companies` | đổi | Thêm `address` (địa chỉ đăng ký), `responsible_name`, `responsible_address` (tổ chức chịu trách nhiệm hàng hoá), kiểu `text`, null = theo công ty (commerio-backend#292; `21` mục 4, M7) |
| `company_modules` | giữ | |
| `accounts`, `memberships`, `invitations`, `refresh_tokens` | giữ | |
| `roles`, `permissions`, `role_permissions`, `member_roles` | giữ | Bốn vai trò có sẵn CEO, Admin, Sale, Kho; **không có vai trò Mua hàng** (chốt 02/11/2026: việc nhập hàng do Kho và CEO làm). Seed các quyền mới của `21` mục 15–20 (`inventory.document.approve`, `purchasing.request.manage/approve`, `purchasing.receipt.manage`, `purchasing.return.manage`, `fulfillment.handover.revert`, `fulfillment.delivery.update`, `sales.return.view/process`, `finance.config.manage/approve`, `finance.settlement.resolve/approve`); `platform.company.manage` (CEO, Admin; commerio-backend#292) |
| `audit_logs` | giữ | Chỉ thêm |
| `files` | giữ | |
| `attachments` | **mới** | `file_id`, `entity_type`, `entity_id`, `purpose`. Ảnh phiếu giao, video mở thùng, biên bản (`21` mục 14.3) |
| `outbox_messages`, `processed_events` | giữ | |
| `state_transitions` | **mới** | `entity_type`, `entity_id`, `from_state`, `to_state`, `action`, `actor_id` (null khi sàn, hệ thống), `source` (user/marketplace/system), `reason`, `self_approved boolean DEFAULT false` (bước người duyệt khác đi theo ngoại lệ tự duyệt, cho `statusHistory[].selfApproved` ở `21` mục 14.1; thêm 05/11/2026), `at`. Chỉ thêm. Index `(entity_type, entity_id, at)` |

### 3.2 `product` (catalog, inventory, purchasing)

**catalog**

| Bảng | | Ghi chú |
|---|---|---|
| `categories`, `attributes`, `attribute_values`, `product_images` | giữ | |
| `products` | đổi | Không mang trạng thái: nhãn cha suy từ SKU (`21` mục 17.1); bỏ `archived_at`. Thêm `code` (mã sản phẩm cha, unique theo công ty, khoá sau khi có listing, `25` §5.4; cách sinh ở `21` mục 17). Tên unique `(company_id, lower(name))` trên mọi sản phẩm, kể cả sản phẩm mọi SKU đã lưu trữ, thay index một phần chỉ xét sản phẩm chưa lưu trữ (commerio-backend#204 D4; migration đổi tên sản phẩm lưu trữ trùng tên bằng hậu tố ` (<code>)`). Thêm `size_chart_file_id uuid` (ảnh bảng kích cỡ, null được; một ảnh mỗi sản phẩm, dùng chung cho mọi SKU; tệp ở module files như ảnh sản phẩm, không khoá ngoại sang `core`; commerio-backend#347). Thêm `origin_country text` (null được; mã nước ISO 3166-1 alpha-2, vd `VN`; `CHECK (origin_country IS NULL OR origin_country ~ '^[A-Z]{2}$')`) và `brand text` (null được, tối đa 100 ký tự, `CHECK (brand IS NULL OR char_length(brand) <= 100)`; null hoặc rỗng là không thương hiệu): thông tin sản phẩm dùng chung mọi sàn, adapter từng sàn đổi sang giá trị của sàn (commerio-backend#340, chốt 18/11/2026; `21` mục 17.2). Thêm `image_attribute_id` (thuộc tính gắn ảnh, null là chưa chọn; khoá ngoại sang `attributes`; commerio-backend#340, chốt 18/11/2026): trục phân loại mà mỗi giá trị của nó mang một ảnh phân loại; service chỉ nhận thuộc tính là trục của sản phẩm. Unique `(id, image_attribute_id)` làm đích cho khoá ngoại của `product_attribute_value_images` |
| `product_attribute_value_images` | **mới** (commerio-backend#340) | Ảnh phân loại theo giá trị của thuộc tính gắn ảnh, không theo SKU: áo 3 màu × 4 size có 3 dòng. `product_id`, `attribute_id`, `attribute_value_id`, `file_id`. `file_id` ở module files, không khoá ngoại chéo schema, như `product_images.file_id` và `products.size_chart_file_id` (commerio-backend#347); điều kiện tệp như ảnh sản phẩm (`21` mục 5.3). Unique `(product_id, attribute_value_id)`: mỗi giá trị tối đa một ảnh. Khoá ngoại `(product_id, attribute_id)` → `products(id, image_attribute_id)` và `(attribute_value_id, attribute_id)` → `attribute_values(id, attribute_id)` (thêm unique `(id, attribute_id)` ở `attribute_values`): ảnh chỉ gắn vào giá trị của đúng thuộc tính gắn ảnh hiện tại, đổi `products.image_attribute_id` khi còn ảnh của thuộc tính cũ thì CSDL chặn, nên service xoá ảnh cũ rồi mới đổi trong cùng giao dịch. Bỏ trục đang là thuộc tính gắn ảnh cũng vậy: `image_attribute_id` về null và xoá mọi ảnh phân loại của sản phẩm trong cùng giao dịch. Gỡ ảnh xoá dòng, không xoá tệp (như commerio-backend#303). SKU không lưu ảnh: ảnh của SKU suy từ giá trị của SKU ở thuộc tính gắn ảnh (`21` mục 17.2) |
| `product_variants` | đổi | Thêm `business_status` (selling, paused, discontinued, archived; mặc định selling), `standard_price`, `target_net_price` (giá muốn thực nhận), `min_margin_pct` (null thì lấy cấu hình), `weight_g`, `length_mm`, `width_mm`, `height_mm`, `source_request_line_id`. `CHECK (business_status = 'archived') = (archived_at IS NOT NULL)` |
| `variant_attribute_values` | đổi | `CHECK position IN (1, 2)`: tối đa hai trục |
| `product_channel_specs` | **mới** | `(product_id, platform)` unique; `external_category_id`, `attributes jsonb`. Danh mục và thuộc tính bắt buộc theo sàn (`25` §5.2). Chưa dùng: #104 ghép theo danh mục ở `channel.category_maps`; dùng bảng này khi cần đặt danh mục riêng cho một sản phẩm |

**inventory**

| Bảng | | Ghi chú |
|---|---|---|
| `stock_levels` | đổi | Khoá `(company_id, variant_id)`. Cột `on_hand`, `reserved`, `quarantine`, `avg_cost`, `min_qty` (ngưỡng, gộp `reorder_rules` cũ), `invariant_broken` (cờ Tồn âm). `CHECK quarantine ≥ 0`, `CHECK reserved ≥ 0`, `CHECK ((on_hand ≥ 0 AND reserved ≤ on_hand) OR invariant_broken)`: hai ngoại lệ của `25` §7.1 ghi được, thao tác thường vẫn bị chặn |
| `stock_moves` | đổi | Thẻ kho. `variant_id`, `bucket` (on_hand / quarantine), `qty_change ≠ 0`, `balance_after`, `unit_cost`, `source_type` (goods_receipt, stock_document, package, supplier_return), `source_id`, `source_line_id`, `done_by`, `done_at`. Chỉ thêm |
| `stock_documents` | **mới**, thay `stock_receipts`, `stock_issues` | Một bảng cho mọi phiếu kho của `21` mục 15 và phiếu xuất theo kiện. `kind`: stocktake, write_off, to_quarantine, return_inspection, shipment, shipment_reversal. `status`: draft, pending, posted, rejected, cancelled. `area` (on_hand / quarantine), `counted_at`, `is_opening` (kiểm kê đầu kỳ của gian hàng), `source_type`/`source_id` (kiện, yêu cầu trả, kiện trả không khớp (thêm 11/11/2026), phiếu gốc), `source_number` (mã chứng từ nguồn do bên lập đưa, để hiện không đọc chéo module), `order_id`, `shop_id` (kiểm hàng về: cho `inventory.return_inspected`; thêm ở commerio-backend#208), `claim_flag`, `reject_decision` (restock / supplier_return), cột người duyệt khác. `CHECK kind IN ('shipment','shipment_reversal') → source_type = 'package'` |
| `stock_document_lines` | **mới** | `variant_id`, `quantity`, `book_qty`, `counted_qty` (kiểm kê), `expected_qty`, `scanned_qty`, `resell_qty`, `damaged_qty`, `to_supplier_qty`, `actual_variant_id` (sai mẫu), `unit_cost`, `reason`. `CHECK resell + damaged + to_supplier = scanned` khi là kiểm hàng hoàn; mọi số ≥ 0 |
| `doc_counters` | giữ | Dùng chung cho cả `product` |
| ~~`reservations`, `reorder_rules`, `stock_receipts(_lines)`, `stock_issues(_lines)`~~ | bỏ | Giữ hàng chuyển sang dòng kiện; ngưỡng vào `stock_levels` |

**pricing**: bỏ cả module con (`pricelists`, `pricelist_items`), xem D9.

**purchasing**

| Bảng | | Ghi chú |
|---|---|---|
| `suppliers` | đổi | Thêm `active`, `note` (#108, migration `0007`). Thiết kế giữ `archived_at` nhưng code chưa có cột này |
| `purchase_requests` | **mới**, thay `purchase_orders` | `supplier_id`, `status` (draft, pending_approval, changes_requested, rejected, approved, ordered, partially_received, received, closed_short, cancelled), `source` (manual, reorder, replacement), `source_return_id`, `expected_delivery_date` (bắt buộc khi `ordered`), `supplier_order_code`, `ordered_at/by`, `close_reason`, `status_reason`, cột người duyệt khác. `CHECK status IN ('draft','cancelled') OR supplier_id IS NOT NULL` |
| `purchase_request_lines` | **mới** | `variant_id` (null với dòng sản phẩm mới), `new_parent_product_id` (cha có sẵn), `new_parent_name` (cha mới), `new_category_id`, `new_option_values jsonb`, `ordered_qty > 0`, `received_qty`, `defective_qty`, `closed_short_qty`, `unit_price`, `excluded`, `excluded_reason`. `CHECK variant_id IS NOT NULL OR new_parent_product_id IS NOT NULL OR new_parent_name IS NOT NULL`; `CHECK NOT excluded OR excluded_reason IS NOT NULL`; `CHECK ordered − received − defective − closed_short ≥ 0` |
| `goods_receipts` | **mới** | `request_id`, `delivery_mode` (driver_waiting / driver_left), `box_count`, `status` (counting, matched, short, resolved, cancelled), `short_resolution` (follow_up, close_short, supplier_wrong), `follow_up_receipt_id`, `follows_up_receipt_id` (phiếu `short` mà phiếu này giao bù), `resolution_note`, `check_deadline`, `created_by`, `posted_by`, `self_approved` (người ghi sổ là người lập đề nghị, được tự làm vì là CEO hoặc khách thuê một người; thêm khi làm commerio-backend#109). `CHECK status = 'resolved' → short_resolution IS NOT NULL` |
| `goods_receipt_lines` | **mới** | `request_line_id`, `variant_id`, `declared_qty`, `accepted_qty`, `defective_qty`, `returned_on_spot_qty`, `shortage_qty` (GENERATED = báo giao − đạt − lỗi − trả tại chỗ), `reason`. `CHECK accepted + defective + returned_on_spot ≤ declared` |
| `supplier_returns` | **mới** | `supplier_id`, `status` (draft, pending_approval, sent, refunded, replaced, returned_to_us, cancelled), `source` (receipt_defect, quarantine, customer_return, write_off_rejected, manual), `source_id`, `refund_amount`, `replacement_request_id`, `cancel_decision` (restock / write_off), `sent_by`, `result_by`, `result_self_approved`, cột người duyệt khác (bước duyệt và gửi). `CHECK status = 'refunded' → refund_amount ≥ 1`; `CHECK result_by <> sent_by OR result_self_approved` (cột `result_self_approved` thêm ở commerio-backend#210); `CHECK status = 'cancelled' → cancel_decision IS NOT NULL` |
| `supplier_return_lines` | **mới** | `variant_id`, `quantity > 0`, `unit_cost`, `source_line_id` |

### 3.3 `channel` (channel, inbox)

**channel**

| Bảng | | Ghi chú |
|---|---|---|
| `shops` | đổi | `platform` (lazada, shopee, tiktok, mock; thêm sàn phải thêm giá trị enum, `tich-hop-san/README.md`), `status` (connecting, active, needs_reauth, disconnected), `order_cutoff_at` (thời điểm bắt đầu lấy đơn), `last_order_sync_at`, `settlement_cursor`, `access_expires_at`, `refresh_expires_at`, `auth_expires_at` (hạn uỷ quyền của sàn, null khi sàn không có; commerio-backend#171, chưa có trong code), `return_window_days` (int null, CHECK 1–60; bắt buộc khi adapter khai `returnWindow = 'days'`, `21` mục 18.4; thêm 04/11/2026; có trong code từ commerio-backend#200), token mã hoá, `last_error`. Thiết lập (commerio-backend#198, thêm 06/11/2026): `opening_stocktake_id`, `opening_stocktake_number` (phiếu kiểm kê đầu kỳ đang chờ ghi sổ; khác null là chế độ chờ kiểm kê), `opening_stock_mode` (push / stocktake, text + CHECK), `open_orders_pulled_at` (lượt kéo đơn còn mở xong; null thì chưa đẩy tồn), `open_orders_skipped` (int not null default 0, CHECK ≥ 0: số đơn còn mở cũ hơn không kéo về vì trần `OPEN_ORDER_PULL_MAX`), `stock_pushed_at` (lượt đẩy tồn đầu tiên xong), `allocation_stocktake_id` (phiếu đầu kỳ đã ghi sổ, đang chờ `allocation_done` có `cause` trùng do `settleOpeningStocktake` phát; 21 §11.3, §18.6.11; thêm 10/11/2026); nhận sự kiện xong thì đặt lại null, sự kiện nhận trùng tự bị bỏ qua vì `allocation_stocktake_id` đã null. `CHECK shops_allocation_pending`: `allocation_stocktake_id` chỉ khác null khi `opening_stocktake_id` null và có `order_cutoff_at`. `orders_pulled_ok_at` (timestamptz null, commerio-backend#223: giờ bắt đầu của lượt lấy đơn gần nhất chạy xong trọn; không lùi; xoá khi mất uỷ quyền và khi hoàn tất thiết lập). Gian hàng mất uỷ quyền, hoặc chưa có mốc này, hoặc mốc cũ hơn 15 phút là **đơn chưa cập nhật**: không đẩy **tăng** tồn lên **mọi** gian hàng của công ty cho các SKU có listing trên gian hàng đó; chỉ đẩy trong lượt đối chiếu có đọc sàn, khi số mới không lớn hơn số vừa đọc; không so với `listings.platform_stock` (`21` mục 18.6.6). Lượt kéo đơn định kỳ lỗi thì `last_error` ghi `Kéo đơn lỗi: …`, lượt chạy trọn thì xoá. `CHECK shops_orders_pulled_ok_at`: có mốc này thì có `order_cutoff_at`. `CHECK shops_reauth_orders_pulled`: `needs_reauth` thì mốc này null. Unique `(company_id, platform, external_shop_id)`. `CHECK shops_opening_stocktake`: hai cột phiếu cùng null hoặc cùng có, có phiếu thì có `order_cutoff_at`; `CHECK shops_setup_mode`: `opening_stock_mode` null hoặc push / stocktake (bỏ `unmatched_sku_count` 12/11/2026, commerio-backend#220 đợt 2: số SKU chưa ghép đếm lúc đọc từ `remote_skus`). Bản sao SKU sàn: `remote_skus_synced_at` (lần đọc trọn gần nhất), `remote_skus_changed_since` (mốc đọc theo giờ sửa lần sau), `remote_skus_full_failures` (int not null default 0: số lần đọc trọn định kỳ lỗi liền), `remote_skus_full_retry_at` (mốc sớm nhất thử đọc trọn lại: 1, 2, 4, … tối đa 24 giờ). `CHECK shops_remote_skus_retry`: số lần lỗi ≥ 0, bằng 0 khi và chỉ khi không có mốc. `remote_skus_full_failed_at` (lần đọc trọn lỗi gần nhất, định kỳ hay Tải lại; Tải lại trong 10 phút sau đó trả 429), `CHECK shops_remote_skus_failed_at`: có lần lỗi định kỳ thì có giờ lỗi. `remote_skus_refresh_requested_at` (timestamptz null: lượt Tải lại đang chờ hoặc chạy, xoá khi xong hay lỗi; quá 15 phút là kẹt), `remote_skus_full_error` (jsonb null: `{ code, platformCode, message }` của lần đọc trọn lỗi gần nhất, xoá khi đọc trọn được). `CHECK shops_remote_skus_full_error`: có lỗi thì có `remote_skus_full_failed_at` (commerio-backend#361, thêm 17/11/2026). Unique một phần `(company_id) WHERE opening_stocktake_id IS NOT NULL`: mỗi công ty một phiếu đầu kỳ chờ |
| `listings` | **mới**, thay `channel_listings` | Một SKU trên một gian hàng, đồng thời là bảng ghép SKU. `variant_id` (null khi `mode = 'unmanaged'`), `mode` (mapped / unmanaged), `external_product_id`, `external_sku_id` (null khi chưa đẩy), `status` (pushing, push_failed, under_review, rejected, live, hidden, platform_hold, delisted), `reject_reason`, `push_error`, `push_attempts`, `push_started_at`, `hidden_by` (platform / zero_stock), `stock_sync`, `price_sync` (synced / pending / error), `platform_stock`, `listed_price`, `manual_price`, `price_calc_id`, `delisted_by_disconnect`, `stock_sync_error`, `price_sync_error` (`{ code, message, at }` jsonb, lỗi của riêng SKU), `last_pushed_at`, `external_image_urls` (ảnh đã đưa lên sàn) (#104). Unique `(shop_id, variant_id)` khi mapped **và `status <> 'delisted'`**; unique `(shop_id, external_sku_id)` khi khác null và `status <> 'delisted'` (`25` §6.4: `delisted` là kết thúc, đẩy lại tạo dòng mới). Thêm `replaces_listing_id` (dòng `delisted` mà dòng này thay), `pending_variant_id`, `pending_mode`, `pending_requested_by`, `pending_requested_at` (đổi ghép chờ CEO duyệt, `21` mục 18.3), `pending_external_sku_id`, `pending_external_product_id`, `pending_seller_sku` (SKU sàn chờ ghép vào listing `push_failed` chưa có mã sàn, commerio-backend#346; `CHECK`: ba cột cùng có hoặc cùng trống, chỉ có khi đang chờ duyệt, listing `push_failed` và chưa có `external_sku_id`; unique `(shop_id, pending_external_sku_id)` khi khác null), `mapping_requested_by` (người xin ghép hiện hành, giữ lại sau khi duyệt), `mapping_self_approved`. Bản sửa nội dung chờ sàn duyệt (`pendingRevision`, `21` mục 18.3, commerio-backend#293): `revision_status` (auditing / failed, null được), `revision_reject_reason` text, `revision_at` timestamptz; `CHECK listings_revision`: `(revision_status IS NULL) = (revision_at IS NULL)`; `revision_reject_reason` khác null thì `revision_status = 'failed'`; `revision_status` khác null thì `status IN ('live', 'hidden', 'platform_hold')` (sang `delisted` thì xoá ba cột). Sàn đổi listing ngoài app (`outsideChange`, `21` mục 18.3, commerio-backend#360): `outside_change_kind` (disabled / price_changed, null được), `outside_change_price` numeric(18,2), `outside_change_at` timestamptz; `CHECK listings_outside_change`: `outside_change_kind` khác null thì `status = 'hidden'` và `outside_change_at` khác null; `outside_change_price` khác null đúng khi `kind = 'price_changed'`. `CHECK (approved_by IS NULL OR mapping_requested_by IS NULL OR approved_by <> mapping_requested_by OR mapping_self_approved)` theo mục 2 "Người duyệt khác". `CHECK (mode = 'mapped') = (variant_id IS NOT NULL)`. `CHECK listings_delisted_no_pending`: dòng `delisted` không giữ ghép chờ duyệt; `CHECK listings_self_approved_has_approver`: `mapping_self_approved` thì có `approved_by` (commerio-backend#220 đợt 2). Không có dòng = `not_listed` |
| `remote_skus` | **mới** (commerio-backend#220 đợt 2) | Bản sao danh sách SKU của gian hàng trên sàn, nguồn của `21` mục 18.3 `remote-skus`: `shop_id` (FK `shops`), `external_product_id`, `external_sku_id`, `seller_sku`, `title`, `state` (review / live / rejected / hold / inactive; SKU sàn đã xoá thì xoá dòng), `quantity` (CHECK ≥ 0), `seen_at`. Unique `(shop_id, external_sku_id)`. RLS `company_isolation` |
| `category_maps` | **mới** (#104) | Ghép danh mục Commerio → danh mục lá của sàn: `(company_id, platform, category_id)` unique, `external_category_id`, `attributes jsonb` (thuộc tính bắt buộc của danh mục sàn), `version`. RLS `company_isolation` |
| `price_calculations` | **mới** | Một lần chạy bộ lọc giá cho một SKU trên một gian hàng: `fee_version_id`, `tax_version_id`, `cost`, `target_net`, `raw_price`, `rounded_price`, `net_received`, `margin_pct`, `below_floor`, `status` (pending_confirm, confirmed, pushed, superseded), `confirmed_by`. `25` §6.2: giá niêm yết lưu kèm phiên bản cấu hình. Thêm 17/11/2026 (commerio-backend#225): `per_item_fee`, `fee_pct`, `tax_pct`, `min_margin_pct` (đầu vào đã dùng), `tax_regime_version_id`, `min_margin_version_id` (`tax_version_id` là bản `tax_rules`), `trigger` (push / target_changed / config_activated: vì sao có lần tính; đổi giá vốn không tạo lần tính, cờ Dưới giá thấp nhất của giá đang bán tính lúc đọc); `cost`, `below_floor`, `margin_pct` null được khi chưa có giá vốn, `CHECK (cost IS NULL) = (below_floor IS NULL)`; unique một phần `(shop_id, variant_id) WHERE status = 'pending_confirm'`; `listings.price_calc_id` có FK sang bảng này |
| `raw_orders` | giữ | Dữ liệu gốc của sàn mỗi lần cập nhật. Index GIN `raw_orders_lines_gin` trên `(payload -> 'lines') jsonb_path_ops` cho câu "gian hàng đã có đơn mang SKU người bán này" khi đổi ghép (commerio-backend#220 đợt 2) |
| `webhook_events` | giữ | Unique theo mã thông báo của sàn. Không dùng từ 31/10/2026 (không nhận push của sàn), xoá ở migration sau |
| `api_usage` | **mới** (#102) | Số lời gọi sàn trong một ngày (giờ Việt Nam): `platform`, `day`, `company_id` (trống là tổng của app), `calls`; unique `(platform, day, company_id)` NULLS NOT DISTINCT, RLS `company_isolation`. Mỗi request cộng dòng công ty (dưới phần của công ty, `21` mục 18.6.8) rồi dòng tổng (dưới trần chung) trong một giao dịch; làm mới token chỉ cộng dòng tổng (thêm 15/11/2026, commerio-backend#215) |
| `shop_reauth_mails` | **mới** (commerio-backend#312, 12/11/2026) | Thư báo CEO, Admin khi gian hàng sắp hết hoặc đã mất uỷ quyền đã xếp (`21` mục 14.2): `shop_id` (FK `shops`), `stage` (expiring_3d / expiring_1d / lost, text + CHECK), `deadline` (hạn đang tính: hạn uỷ quyền với hai thư trước hạn, lúc chuyển sang `needs_reauth` với `lost`), `seq` (nhịp 6 giờ thứ mấy của `lost`; CHECK `seq >= 0` và chỉ `lost` có `seq > 0`), `outcome` (null = chưa xong; sent / stale / failed, text + CHECK), `finished_at` (CHECK cùng null với `outcome`), `attempts` (số lần phát sự kiện, CHECK 1–8), `queued_at` (lần phát gần nhất), `created_at`. Unique `(shop_id, deadline, stage, seq)` và EXCLUDE `shop_reauth_mails_deadline_drift` (thư trước hạn cùng gian hàng, cùng mốc mà hạn cách nhau dưới 1 giờ là một mốc: hạn tính lại từ số giây còn lại lệch vài giây sau mỗi lần làm mới token): mỗi mốc một thư dù việc nền chạy lại hay chạy trùng. `commerio_app` không DELETE, chỉ UPDATE được `outcome`, `finished_at`, `attempts`, `queued_at`. RLS `company_isolation` |

**inbox**: `message_channels`, `conversations`, `messages`, `tags`, `conversation_tags`, `conversation_notes` giữ.

### 3.4 `order` (sales, fulfillment)

**sales**

| Bảng | | Ghi chú |
|---|---|---|
| `customers`, `customer_identities` | giữ | |
| `orders` | đổi | `status` (unpaid, processing, completed, cancelled), `outcome` (full, partial, none), `source` (marketplace, inbox, manual), `shop_id`, `external_order_id`, `payment_method`, `is_cod` (chỉ đơn sàn COD; đơn tự bán dùng `payment_method`), `paid_at`, `ship_by`, `return_window_ends_at` (hạn trả hàng theo sàn, không viết cứng), `raw_marketplace_status`, cờ lưu: `needs_attention`, `attention_note`, `cancel_requested`, `cancelling`, `platform_cancelled` (bỏ `shop_disconnected`, chốt 02/11/2026: không cho ngắt gian hàng còn đơn mở); `cancel_reason`, `invoice_number` (số hoá đơn, migration `0010`), tiền (`subtotal`, `seller_discount`, `platform_discount`, `shipping_fee`, `total`). Thông tin đơn sàn (commerio-backend#260, null với đơn tạo tay): `platform_payment_method` (giá trị gốc của sàn; `payment_method` vẫn null với đơn sàn), `buyer_note`, `shipping_fee_original`, `shipping_fee_discount_seller`, `shipping_fee_discount_platform` (kéo lại thì cập nhật, sàn trả null thì giữ giá trị đã lưu); `shipping_address` (jsonb) có dạng `{ name, phone, address, ward, postCode, raw }`: `ward` (phường, Lazada `city`), `postCode` ở cấp trên; khoá thô của sàn (`address1`…`address5`, `city`, `addressDistrict`, `postCode`, `country`) nằm trong `raw`. Cờ suy ra không lưu: `unmapped_sku`, `due_soon`, `return_requested`, `cod_mismatch`. `CHECK (status = 'completed') = (outcome IS NOT NULL)` |
| `order_lines` | đổi | `variant_id` null khi chưa ghép hoặc "không quản tồn"; `stock_untracked` (commerio-backend#237, mặc định false, CHECK `order_lines_untracked`: `not stock_untracked or variant_id is null`): ghép "không quản tồn", chưa ghép là `variant_id is null and not stock_untracked`; `external_sku`, `external_line_id`, `quantity`, `unit_price`, `seller_discount`, `platform_discount`, `line_total`. Thông tin dòng sàn (#260, null được): `thumbnail_url`, `attributes_label`, `external_sku_id`, `external_shop_sku`, `external_product_id`, `paid_price`, `tax_amount`, `shipping_amount`, `wallet_credits`, `cancel_reason`, `cancel_reason_detail`, `cancel_initiator` (buyer, seller, platform), `cancel_kind` (cancellation, return, refund, failed_delivery), `reverse_order_id`, `return_status`; kéo lại đơn thì cập nhật, sàn trả null thì giữ giá trị đã lưu, không đụng `variant_id` và tiền gốc. `cancelled_qty` (commerio-backend#205, `CHECK 0..quantity`): số món sàn đã huỷ mà kiện chứa món chưa rời kho (gỡ khỏi kiện, chờ bỏ, huỷ cùng kiện, hoặc đơn lần đầu thấy đã huỷ món); **chỉ** luồng nhận đơn sàn ghi, không suy ngược từ dòng kiện (`25` §8.3). Unique `(order_id, external_line_id)` |
| `return_requests` | **mới** | `order_id`, `shop_id`, `external_return_id` (unique theo gian hàng), `source`, `status` (requested, rejected, refund_only, awaiting_return, received, closed), `close_result` (inspected, no_show, buyer_cancelled), `reason`, `refund_amount`, `refunded`, `resell_cost`, `inspection_id`, `needs_attention` |
| `return_request_lines` | **mới** | `order_line_id`, `package_id`, `variant_id`, `quantity > 0`, `unit_price`, `unit_cost` |
| `doc_counters` | giữ | |

**fulfillment**

| Bảng | | Ghi chú |
|---|---|---|
| `packages` | **mới**, thay lô nhặt | `code`, `order_id`, `shop_id`, `platform_package_code` (null với kiện tạm), `tracking_code`, `self_delivery`, `status` (backordered, reserved, packed, awaiting_pickup, self_delivering, in_transit, delivered, delivery_failed, returning, returned, lost, cancelled), `needs_open`, `open_purpose` (cancel, edit, resplit, stocktake; `stocktake` thêm ở commerio-backend#238), `needs_attention`, `flag_note`, `ship_by`, `packed_by/at`, `handed_over_at`, `pickup_confirmed_at` (lần đầu sàn xác nhận lấy kiện sau khi kho quét; kiện do sàn báo bàn giao thì bằng `handed_over_at`; cờ `pickup_unconfirmed` suy từ cột này), `delivered_at`, `delivered_by`, `delivery_posted_at` (lúc đã phát `fulfillment.package_delivered`; phát một lần mỗi kiện, kiện đầu tiên phát `package_delivered` của đơn mang ship cấp đơn; không bao giờ đặt lại null; commerio-backend#199 phần c), `cod_expected`, `cod_collected`, `cod_confirmed_by`, `cod_self_approved`, `lost_reported_by/at`, `lost_claim_code`, `lost_confirmed_by`, `lost_self_approved`, `lost_source` (user / marketplace), `handover_source` (scan / marketplace / forced / before_cutoff: rời kho trước mốc bắt đầu lấy đơn, chỉ lưu), `handover_reverted_by`, `reserved_at` (lần gần nhất kiện giữ hàng; lấy lại phần giữ xét kiện giữ sau cùng trước, `25` §7.4; commerio-backend#199 phần b), `label_error`, `carrier_code`, `carrier_name` (null được, CHECK cùng null; commerio-backend#239), `replaces_package_id` (kiện cũ mà kiện này thay khi sàn chia lại, `25` §8.1; khoá ngoại tới `packages`, index một phần khi khác null; chỉ để truy vết, "kiện chờ thay" suy từ dòng chờ bỏ, không lưu cờ; commerio-backend#238), `waybill_kept` (boolean, mặc định false: mở kiện `awaiting_pickup` còn món thì giữ mã kiện sàn, vận đơn, nhà vận chuyển; đóng gói và báo sẵn sàng lại không gọi sàn; tự tắt khi kiện sang trạng thái ngoài `backordered`, `reserved`, `packed`, hay khi sàn đổi mã kiện; `CHECK packages_waybill_kept`: bật thì có `platform_package_code` và `tracking_code`; `25` §8.3, commerio-backend#238), `notices` (jsonb, mặc định `[]`: việc chạy ngầm chưa làm được vì chờ issue khác, `{ code: 'not_implemented', issue, owner, message }`, `21` §18.7.9; commerio-backend#198), vận chuyển do sàn trả (#260, null được; sàn trả null thì giữ giá trị đã lưu): `shipment_provider`, `shipping_provider_type`, `shipping_type`, `promised_shipping_at`. Cờ suy ra không lưu: `cod_unconfirmed`, `pickup_unconfirmed`. Unique `(shop_id, platform_package_code, order_id)`. `CHECK cod_confirmed_by <> delivered_by OR cod_self_approved`; `CHECK lost_confirmed_by <> lost_reported_by OR lost_self_approved`; `CHECK status = 'lost' → (lost_source = 'marketplace' OR lost_confirmed_by IS NOT NULL)` (`25` §8.3: sàn xác nhận thất lạc không cần người duyệt khác); `CHECK status IN ('backordered','reserved','packed','awaiting_pickup','cancelled') OR handover_source IS NOT NULL` (kiện đã rời kho phải có `handover_source`) |
| `package_lines` | **mới** | `order_line_id`, `variant_id` (null khi chưa ghép hoặc "không quản tồn"), `stock_untracked` (commerio-backend#237, mặc định false, CHECK `package_lines_untracked`: `not stock_untracked or (variant_id is null and reserved_qty = 0 and not stock_deducted)`: không giữ, không trừ), `quantity > 0`, `reserved_qty` (`CHECK IN (0, quantity)`: giữ nguyên dòng), `packed_qty`, `unit_cost` (chốt lúc bàn giao), `stock_deducted` (trừ tồn đúng một lần), `pending_drop_qty` (`CHECK 0..quantity`; phần chờ bỏ khi mở kiện: sàn chia lại kiện đã đóng, `25` §8.1, và món sàn huỷ ở kiện đã đóng gói, `25` §8.3). Index `order_line_id`. **Bất biến kiểm bằng** (commerio-backend#205): với một dòng đơn, tổng `quantity − pending_drop_qty` trên các kiện chưa huỷ = `order_lines.quantity − cancelled_qty`. Hàm `"order".assert_package_line_total`, ba constraint trigger `DEFERRABLE INITIALLY DEFERRED` (kiểm lúc commit), cùng tên ràng buộc `package_lines_line_total`: trên `package_lines` (chèn, xoá, đổi `quantity`, `package_id`, `order_line_id`, `pending_drop_qty`), trên `packages` khi trạng thái qua lại ranh giới `cancelled`, trên `order_lines` khi `quantity` hay `cancelled_qty` đổi (bỏ qua dòng đơn chưa có dòng kiện nào). Không khoá dòng đơn nên đường ghi dòng kiện, đổi chờ bỏ, huỷ kiện phải khoá kiện trước |
| `unmatched_return_parcels` | **mới** | Kiện hàng trả quét được mà không khớp yêu cầu nào (`21` mục 20): `scanned_code`, `status` (open, attached, dismissed), `return_request_id`, `note`, `received_by` |
| `unmatched_return_parcel_lines` | **mới** (thêm 11/11/2026, Documents#102) | Dòng hàng của kiện trả không khớp: `id`, `parcel_id`, `variant_id`, `quantity > 0` (số kho quét lúc nhận; chỉ món đã rõ SKU). Chờ xử lý cộng theo dòng này lúc nhận (`21` mục 20); gắn kiện vào yêu cầu không cộng lần hai |
| ~~`pick_batches`, `pick_batch_orders`, `order_status_history`~~ | bỏ | Lịch sử chuyển vào `core.state_transitions` |

### 3.5 `finance` (finance, payment)

**finance**

| Bảng | | Ghi chú |
|---|---|---|
| `ledger_entries` | **mới** | Sổ thu chi (`25` §10.1, T1, T2). `order_id`, `package_id`, `return_request_id`, `shop_id` (đều null được; `CHECK ledger_entries_shop_by_kind`: `shop_id` null chỉ với khoản ngoài sàn `supplier_payment`, `supplier_refund`, `cod_collected`, `opex`, và `supplier_payment`, `supplier_refund`, `opex` luôn null, `25` §10.1; commerio-backend#308), `kind` (revenue, platform_subsidy, shipping_income, shipping_cost, fee_fixed, fee_transaction, fee_service, fee_optional, withholding_tax, customer_refund, return_fee, lost_compensation, penalty, cogs, cogs_reversal, ads, opex, supplier_payment, supplier_refund, cod_collected, withdrawal, adjustment), `amount` có dấu, `is_estimate`, `replaces_entry_id` (cũ, không ghi từ #231; cặp thay ở `ledger_replacements`), `config_version_id`, `settlement_line_id`, `external_transaction_id` (mã giao dịch của sàn; unique `(company_id, shop_id, external_transaction_id)` khi khác null: khoá chống trùng theo gian hàng và mã giao dịch, `25` §10.3; #117, đổi ở #250), `external_order_id` (mã đơn sàn của khoản quyết toán; có mà `order_id` null là cờ Không rõ đơn, E140; #250), `occurred_on`, `reason`. Index `(source_type, source_id)` (thêm 15/11/2026, commerio-backend#231). Chỉ thêm |
| `order_settlements` | **mới** | Trạng thái tiền của đơn (Hình 14 báo cáo). Khoá `order_id`. `status` (none, pending, settled, mismatch, resolved), `estimated_total`, `settled_total`, `diff`, `resolved_diff_base`, `resolved_by`, `resolved_reason`, `self_approved` (người chốt là người soạn cấu hình phí, chốt nhờ ngoại lệ tự duyệt; thêm ở commerio-backend#249), `approved_by`, `cost_missing` (boolean not null default false: có kiện của đơn giao xong với dòng không có giá vốn; chỉ bật, không tắt; `GET /finance/orders/:orderId/profit` trả `costMissing`; thêm ở commerio-backend#229, PR #308). `CHECK status = 'resolved' → resolved_by IS NOT NULL`; `CHECK approved_by IS NULL OR approved_by IS DISTINCT FROM resolved_by` (`order_settlements_approver`: CEO duyệt rồi tự chốt thì bỏ dấu duyệt) |
| `settlement_batches` | **mới** | Một lần kéo quyết toán: `shop_id`, `source` (api / file), `file_id`, `period_from/to`, `status`, `line_count`, `duplicates` (số dòng trùng đã bỏ qua), `wallet_diff` (lệch giữa số dư ví sàn và tổng dòng; #117). Mốc của gian hàng chỉ tiến khi lô ghi xong |
| `bank_matches` | **mới** (#117) | Khớp một lần rút tiền với một dòng sao kê ngân hàng (`25` §10, epic TI): `entry_id` → `ledger_entries.id` (unique: mỗi dòng rút tiền khớp một lần), `bank_ref` (`CHECK` không rỗng), `matched_by`, `matched_at`. Tách bảng vì `ledger_entries` chỉ thêm, không UPDATE. RLS `company_isolation` (migration `0009`) |
| `ledger_replacements` | **mới** (#231) | Cặp dòng thực tế thay dòng ước tính: `actual_id`, `estimate_id` → `ledger_entries.id`, mỗi cột unique, `CHECK` khác nhau; cột cờ `actual_is_estimate` (luôn false), `estimate_is_estimate` (luôn true), khoá ngoại ghép tới unique `ledger_entries (id, is_estimate)` ép chiều cặp (thêm 15/11/2026, commerio-backend#231). Nối lúc quyết toán và lúc ghi dòng ước tính sau khi số thực tế đã về (E139). Chỉ thêm, RLS `company_isolation` (thêm 13/11/2026, commerio-backend#231) |
| `ledger_package_lines` | **mới** (#231) | Dòng hàng của kiện đã giao, chép từ `fulfillment.package_delivered` cho lãi theo SKU: `package_id`, `line_no` (unique cặp), `order_id`, `shop_id`, `variant_id` (null khi chưa ghép), `quantity > 0`, `unit_price`, `unit_cost` (null được), `occurred_on`. Chỉ thêm, RLS (thêm 13/11/2026, commerio-backend#231) |
| `settlement_statements`, `settlement_lines` | đổi | Thêm `batch_id`, `external_order_id` (mã đơn sàn của dòng, null khi khoản không gắn đơn). Unique `(company_id, shop_id, external_transaction_id)` (`25` §10.3: khoá chống trùng theo gian hàng và mã giao dịch sàn) |
| `config_versions` | **mới** | `kind` (fee, tax_regime, tax_rules, mismatch_threshold, min_margin), `shop_id` (với `fee`), `payload jsonb` (Zod kiểm theo `kind`), `status` (draft, pending_approval, rejected, scheduled, active, superseded, cancelled; đổi `expired` → `superseded` ngày 02/11/2026 theo `25` §10.4), `effective_from`, `effective_to`, `supersedes_id`, `is_correction`, `retroactive_from`, `dry_run_result jsonb`, cột người duyệt khác. `EXCLUDE` không cho hai bản `active` chồng ngày cùng `(company_id, kind, shop_id)` |
| `sales_invoices(_lines)`, `receipts`, `payment_vouchers`, `unmatched_receipts`, `supplier_invoices`, `doc_counters` | giữ | Chứng từ thu chi theo đề bài |

**payment**: `gateway_configs`, `payment_links`, `payment_transactions`, `order_payments`, `webhook_events` giữ (không trùng `channel.webhook_events` vì khác schema). `order_payments` là trạng thái thanh toán đơn tự bán qua cổng và COD; `order_settlements` là tiền sàn quyết toán. Hai máy trạng thái khác nhau (N1).

### 3.6 `insight` (assistant, report)

`documents`, `document_roles`, `document_chunks` (vector), `daily_channel_summary` giữ. `daily_channel_summary` dựng lại từ `finance.ledger_entries` (việc của code, DB không đổi).

### 3.7 Tổng

| Module | Bảng |
|---|---|
| core | 16 |
| product | 21 |
| channel | 15 |
| order | 10 |
| finance | 21 |
| insight | 4 |
| **Tổng** | **87** (cũ 71; mới 22, đổi hình 11, bỏ 14 ra 79 lúc dựng lại 28/10/2026; sau đó thêm `channel.category_maps` (#104), `finance.bank_matches` (#117), `channel.api_usage` (#102), `channel.remote_skus` (#220), `channel.shop_reauth_mails` (#312), `finance.ledger_replacements`, `finance.ledger_package_lines` (#231), `product.product_attribute_value_images` (#340)) |

### 3.8 Schema `pgboss` (hàng việc nền, #102)

Không tính vào tổng trên. Bảng của thư viện pg-boss 12.38.0 (ghim bản), tạo bằng migration `0011` sinh từ `getConstructionPlans` của đúng bản đó; app chạy `migrate: false`, không DDL lúc chạy. Tiến trình worker (role chủ bảng) đọc ghi mọi bảng; `commerio_app` chỉ có `INSERT` trên `pgboss.job_common` và `SELECT` trên `pgboss.queue` để gửi việc trong giao dịch của request. Không RLS: mỗi việc mang `companyId` trong `data`, handler chạy trong `withCompany` của việc đó. Lên bản pg-boss mới thì thêm migration sinh bằng `getMigrationPlans`.

## 4. Tác động lên code backend

| Chỗ | Việc |
|---|---|
| 19 file `schema.ts` | Đổi `pgSchema` sang 6 tên mới; khai báo bảng theo mục 3 |
| `pricing` | Xoá module con, route `/pricing/*` và test |
| `inventory` | Bỏ `reserve/release/issueForOrder/receiveReturn` theo đơn, phiếu nhập xuất tay, nhập hoàn; giữ đọc tồn, thẻ kho cho chạy |
| `fulfillment` | Xoá route `/fulfillment/orders`, `/fulfillment/batches*`, lô nhặt (`21` mục 19 đã bỏ) |
| `sales` | Đơn đổi sang 4 trạng thái; route cũ phụ thuộc enum 9 trạng thái sửa hoặc xoá |
| `purchasing` | Bảng đổi tên; code cũ còn ít, viết lại theo `21` mục 16 ở issue riêng |
| `finance`, `payment`, `report` | Sửa chỗ đọc `sales.orders.status` cũ. Đối soát TikTok cũ bỏ (`21` mục 12 bỏ, chốt 02/11/2026); đối soát theo `21` mục 21.3; báo cáo tính lại từ sổ thu chi `21` mục 21.1 |
| Test integration | `rls-coverage`, `schema.test`, `journal.test` cập nhật theo bộ bảng mới |

PR dựng DB chỉ làm schema, migration và sửa cho `npm run check` xanh. Nghiệp vụ mới (máy trạng thái, route mục 14–20) làm ở các issue theo thứ tự A → B → C → D → E đã chốt.

## 5. Kế hoạch

Làm trên nhánh `feature/csdl-mvp` tách từ `refactor/gom-6-module` (PR #97 phải merge vào `develop` trước, hoặc rebase sau khi merge).

| # | Việc | Kiểm |
|---|---|---|
| T1 | Khai báo bảng `core` và `insight`, đổi schema | Xong |
| T2 | Bảng `product` | Xong: `test/integration/product/{inventory,purchasing}/constraints.test.ts` |
| T3 | Bảng `channel` | Xong: `test/integration/channel/channel/constraints.test.ts` |
| T4 | Bảng `order` | Xong: `test/integration/order/*/constraints.test.ts` |
| T5 | Bảng `finance` | Xong: `test/integration/finance/finance/ledger-config.test.ts` |
| T6 | Xoá migration cũ, sinh bộ 4 file | Xong: `rls-coverage`, `schema.test` xanh trên PG17 và PG18 |
| T7 | Xoá code của bảng đã bỏ, sửa code của bảng đổi | Xong: `npm run check` xanh (lint, typecheck, depcruise, 1116 test). `getOrderCogs` chuyển sang `order` (dòng kiện) |
| T8 | Sửa tài liệu ở mục 6 | Xong, trừ ERD (`erd/`, Report) chờ sinh lại |
| T9 | Xoá DB staging, chạy migration mới | Thành đã cho phép xoá (28/10/2026); làm khi PR merge vào `develop` |

## 6. Tài liệu phải sửa theo 6 module

| Tài liệu | Sửa |
|---|---|
| `Documents/17-modular-monolith.md` mục 1, 2, 5 | Bảng 19 module thành 6 module lớn gồm module con; mỗi module lớn một schema; luật ranh giới 2 cho join trong module lớn |
| `Documents/19-mo-hinh-du-lieu.md` | Chính file này |
| `Documents/21` mục 11 | Bảng hàm giữa module ghi theo module lớn; bỏ các hàm của `inventory` theo đơn |
| `Documents/erd/` | Sinh lại DBML và SQL từ schema mới (sau T6) |
| Report `report/assets/erd/` | Vẽ lại ERD theo 6 module (sau T6, việc riêng) |
| backend `CLAUDE.md`, `db/CLAUDE.md`, `src/modules/CLAUDE.md`, `CLAUDE.md` của từng module con | Một schema mỗi module lớn; mô tả lại `db/` theo bộ migration mới |
| `ĐACN/CLAUDE.md` mục Stack | Bỏ "19 module trên develop", ghi 6 module, mỗi module một schema |

Bản cũ `18`, `20`, `22`, `23` đã xoá 30/10/2026; xem lịch sử git.

## 7. Câu hỏi mở

1. Cấu trúc nội dung `payload` của `tax_regime`, `tax_rules`: chờ GVHD trả lời bốn câu hỏi thuế ở báo cáo 28/10.
2. Sổ thu chi chưa có hợp đồng API (FE#61). Danh sách `kind` ở 3.5 có thể đổi khi chốt mục đó.
