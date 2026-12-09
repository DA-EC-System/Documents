# Kế hoạch kiểm thử MVP và quy trình QA/QC

> Soạn 28/10/2026 (Bình, commerio-backend#119). Phạm vi MVP chốt 26/10/2026 (`24-flow-mvp-moi.md`, `25-vong-doi-ly-tuong.md`), 16 sơ đồ ở `so-do-vong-doi/`, hợp đồng API ở `21-hop-dong-api-fe-be.md`. Ca kiểm thử theo sơ đồ và ma trận quyền nằm ở `kiem-thu/`, sinh từ code nên không lệch code.

## 1. Kiểm thử những gì

| Phần | Nguồn | Tài liệu ca |
|---|---|---|
| 16 sơ đồ trạng thái: mỗi mũi tên, mỗi chuyển ngoài bảng | `so-do-vong-doi/`, FE `src/lib/machines` | `kiem-thu/ca-theo-so-do.md` (§3) |
| Phân quyền 4 vai trò, cô lập dữ liệu giữa công ty | BE `core/access/domain/catalog.ts`, `25` §11 | `kiem-thu/ma-tran-quyen.md` (§4) |
| Hợp đồng API: hình dạng response, mã lỗi | `21` §1.1 (R1–R12), §14–§22 | commerio-backend#120 |
| 7 luồng trọn vẹn trên staging | `trinh-bay-vong-doi.html`, issue test luồng | commerio-backend#122–#128 |
| E2E trọn vòng trong CI | `tron-vong-doi.html` | FE#69 |

Ngoài MVP, không kiểm: trợ lý AI hỏi số liệu, hoá đơn điện tử (Báo cáo tiến độ 28/10/2026 §4).

## 2. Quy trình

### 2.1 Khi nào test, ai làm

| Mức | Khi nào | Ai viết | Chạy ở đâu | Không đạt thì |
|---|---|---|---|---|
| Unit, integration BE (Vitest) | Mỗi PR backend | Người làm issue | CI backend: `npm run check` | PR không merge |
| Unit FE (Vitest), E2E Playwright trên mock | Mỗi PR FE | Khoa; spec theo luồng: Bình (FE#69) | CI FE | PR không merge (khi FE#69 xong) |
| Soát hợp đồng API, ca theo sơ đồ | Khi một issue backend merge vào `main` | Bình (#120) | Máy QA, staging | Mở issue lỗi hoặc issue lệch hợp đồng |
| Test trọn luồng | Khi mọi issue trong mục "Issue cần xong trước" của luồng đã merge | Bình (#122–#128) | Staging, shop thử Lazada; sàn giả lập (#115) cho tình huống khó | Luồng chưa đạt thì milestone chưa xong |
| Nghiệm thu milestone | Hạn milestone (§7) | Cả nhóm, Thành chốt | Staging | Dời sang milestone sau, ghi lý do |

- PR cần một người review khác người viết. QA không merge PR của người khác.
- Issue chỉ đóng khi đạt Definition of Done của chính nó; issue test luồng đóng khi chạy trọn kịch bản đạt và kết quả (ảnh, mã ca) đã ghi vào issue.

### 2.2 Vòng đời một lỗi

1. Gặp lỗi: kiểm lại trên `main` mới nhất, tìm issue trùng (lọc nhãn `bug`).
2. Mở issue bằng mẫu **Báo lỗi** (`.github/ISSUE_TEMPLATE/bao-loi.yml`) ở repo chứa lỗi: lỗi API, dữ liệu ở `commerio-backend`; lỗi màn hình ở `FE`; không chắc thì mở ở `commerio-backend`.
3. Gắn nhãn: `bug`, mức độ (§5), `module: …`, `luồng N: …` nếu tìm thấy khi test luồng. Gán chủ module (§2.3).
4. Chủ module sửa, PR ghi `Fixes #<số>`, thêm test tái hiện lỗi.
5. Người báo kiểm lại trên `main` (hoặc staging) rồi mới đóng issue. Người sửa không tự đóng lỗi của người khác báo.

Lệch hợp đồng API (response sai hình dạng, sai mã lỗi so với `21`) là một loại lỗi: ghi route, mục §, body thực tế, body đúng. Thấy `21` sai thì sửa `21` trước, không tự đổi một phía.

### 2.3 Chủ module

| Phần | Issue | Chủ |
|---|---|---|
| Nền chung, việc nền, sàn Lazada, đơn, kiện, trả hàng, realtime | #101–#107, #133, #134 | `ThanhNguyenNCT` |
| Nhập hàng, sản phẩm, kho, trả NCC, nhắc việc, nhập SP từ file | #108–#114, #121, #131 | `davidnguyen1802` |
| Tiền: sổ thu chi, trạng thái tiền, đối soát, cấu hình phí thuế | #116–#118 | `binhvu284` |
| Giao diện | FE#70–#81 | `khoaphunsonac` |

## 3. Kiểm thử theo sơ đồ trạng thái

### 3.1 Luật sinh ca

Với mỗi sơ đồ:
- **Mỗi mũi tên ít nhất một ca đúng.** Mũi tên đi ra từ nhiều trạng thái thì một ca cho mỗi trạng thái đi. Ca đúng kiểm: trạng thái mới, `version` tăng 1, `statusHistory` thêm đúng một dòng (ai, lúc nào, từ, sang, lý do), nút trên FE đổi theo `available`.
- **Mỗi chuyển ngoài bảng ít nhất một ca bị chặn**: ở một trạng thái, gọi thao tác không có mũi tên đi ra từ trạng thái đó thì nhận 409 `invalid_transition` kèm `current`, dữ liệu không đổi.
- **Mỗi ràng buộc trên mũi tên một ca bị chặn:**

| Hậu tố | Ràng buộc | Kết quả đúng |
|---|---|---|
| `q` | Vai trò không có quyền của bước | 403 `forbidden` |
| `p` | Người lập tự làm bước cần người duyệt khác | 409 `second_person_required` |
| `r` | Bước cần lý do mà không ghi | 422 `reason_required` |
| `g` | Vi phạm điều kiện dữ liệu (guard) | 409, mã của guard |
| `x` | Người dùng gọi bước chỉ hệ thống hoặc sàn được làm | 409 `invalid_transition` |
| `X` | Thao tác không có mũi tên từ trạng thái đó | 409 `invalid_transition` |

- **Hai ca chung cho mọi thao tác:** gửi `version` cũ thì 409 `version_conflict` kèm `current`; hai người bấm cùng lúc thì đúng một người thành công.
- **Ca `p` và ngoại lệ tự duyệt** (`25` §11): CEO, hoặc người duy nhất của công ty, được tự duyệt ở bước có cờ `allowSelfApproval` (khung máy trạng thái của #101), và lịch sử phải ghi đó là tự duyệt. Vì vậy ca `p` dùng người lập **không** phải CEO, trong công ty có ít nhất hai người. Bước mà chỉ CEO có quyền làm thì dựng một vai trò tuỳ biến có cả quyền lập lẫn quyền duyệt (helper `createCustomRole`). Thêm một ca CEO tự duyệt: qua được, và nhật ký có nhãn tự duyệt.

Mã ca (`A1-04`, `A1-04p`, `D2-X03`…) ghi vào tên `it(...)` của test tự động, tên spec Playwright và trường "Ca kiểm thử" của issue báo lỗi, để truy ngược ca nào đã có test.

### 3.2 Ca sinh từ bảng chuyển của FE

`kiem-thu/ca-theo-so-do.md` sinh bằng `kiem-thu/sinh-ca-kiem-thu.ts` từ bảng chuyển của FE (`src/lib/machines`, cùng hình với khung BE `core/platform/domain/state-machine.ts`) và vai trò có sẵn của BE. Bản 29/10/2026 (FE `develop` `62bac4c`, BE `develop` `bbda0dc`):

| Sơ đồ | Chứng từ | Mũi tên | Ca đúng | Ca bị chặn |
|---|---|---|---|---|
| A1 | Đề nghị nhập | 12 | 18 | 44 |
| A2 | Phiếu nhận hàng | 4 | 4 | 14 |
| B1 | Trạng thái kinh doanh sản phẩm | 6 | 8 | 13 |
| B3 | Phiếu kho; phiếu kiểm hàng hoàn | 4; 4 | 8 | 23 |
| B4 | Phiếu trả NCC | 7 | 8 | 23 |
| C1 | Gian hàng | 4 | 7 | 11 |
| C2 | Listing | 11 | 21 | 29 |
| D1 | Đơn bán | 6 | 9 | 31 |
| D2 | Kiện hàng | 18 | 30 | 77 |
| D3 | Yêu cầu trả hàng | 9 | 10 | 22 |
| | **Tổng** | **85** | **123** | **287** |

Khi BE dựng bảng chuyển của từng module (#105–#113), bảng BE phải trùng bảng FE. Lệch thì sửa một chỗ theo sơ đồ, rồi chạy lại script.

**Ca C2 không chạy như file sinh ghi** (commerio-backend#219, chốt 11/11/2026). `ca-theo-so-do.md` không sửa tay; ca #293 (bản sửa nội dung) khai trong `API_CASES` của `sinh-ca-kiem-thu.ts` và hiện ở bảng ca API cuối mục C2; người test áp các điều sau. Ca gỡ từ `not_listed` (C2-21, C2-21q cũ) đã bỏ khỏi file sinh từ khi FE bỏ `not_listed` khỏi dòng `delist` (DA-EC-System/FE#221).

| Ca | Cách xử lý | Lý do |
|---|---|---|
| C2-X05, C2-X06, C2-X09, thao tác `push` | Kiểm bằng mã theo dòng trong `PushResult` (HTTP 200), không phải 409: `pushing` → `push_in_progress`; `live` → `already_listed`; `delisted` → tạo listing mới (`21-hop-dong-api-fe-be.md` mục 18.5, 18.6.4). Các thao tác còn lại của ba ca giữ 409 `invalid_transition`, kiểm bằng unit test máy trạng thái | Route `push` trả kết quả theo từng SKU |
| C2-26, C2-26x | Chuyển sang commerio-backend#293 | Sửa nội dung listing đang bán thuộc #293, không thuộc #219. #293 kiểm thêm nhánh giữ `live` kèm `pendingRevision` (`21-hop-dong-api-fe-be.md` mục 18.3 dòng `update_content`) bằng ca C2-25, C2-25q và C2-R1 đến C2-R8; C2-26 chạy qua C2-R2 (`request_review` sau `update_content` khi sàn trả `PENDING`) |

**Ca tách kiện của D2** (commerio-backend#205, chốt 14/11/2026). Tách kiện (`POST /fulfillment/packages/:id/split`) không là mũi tên của máy kiện: kiện cũ giữ trạng thái, kiện mới sinh ra ở cùng trạng thái. Vì vậy bộ sinh không tạo ca và `ca-theo-so-do.md` không có mục này; ca API mang mã `D2-Snn` viết ở đây. Hai ca chung của §3.1 (`version` cũ, hai người bấm cùng lúc) vẫn áp dụng. Hợp đồng ở `21-hop-dong-api-fe-be.md` mục 19.2 (khối "Bổ sung ở commerio-backend#205").

| Mã ca | Cho | Khi | Kết quả đúng | US-DH-19 |
|---|---|---|---|---|
| D2-S01 | Kiện `backordered`: áo trắng, quần (đủ hàng), áo đỏ (hết hàng) | Kho tách áo đỏ | Kiện cũ sang `reserved` (mũi tên `hold` của lượt phân hàng), kiện mới `backordered`; hai mã kiện khác nhau; phát `allocation_done` | dòng 1 |
| D2-S01q | Kiện `reserved` | Admin, Sale tách | 403 `forbidden`, không hỏi sàn | dòng 6 |
| D2-S02 | Kiện `reserved` ba món | Tách một món | Hai kiện `reserved`, phần giữ đi theo dòng, kiện mới mang lúc giữ của kiện cũ; tổng đang giữ của SKU không đổi; không phát `allocation_done` | dòng 1 |
| D2-S03 | Gian hàng `splitLevel = unit` (Lazada), hoặc đơn tay | Tách | Không gọi tách trên sàn; kiện mới không có mã kiện sàn | dòng 2 |
| D2-S04 | Đơn Lazada đã tách trong app, chưa đóng gói | Lượt kéo đơn chạy | Không kiện nào đổi; đơn không bật Cần xử lý | dòng 2 |
| D2-S05 | Gian hàng `sku` (TikTok), kiện là kiện chưa huỷ duy nhất của đơn | Tách trọn một SKU | Sàn được gọi đúng một lần; kiện cũ và kiện mới mang mã kiện sàn của nhóm mình | dòng 2 |
| D2-S06 | Sau khi tách | Đọc chi tiết đơn | Với mỗi dòng đơn, tổng số lượng trên các kiện chưa huỷ bằng số lượng dòng | dòng 5 |
| D2-S07 | Kiện mới và kiện cũ sau khi tách | Xem lịch sử | Kiện mới có `create` kèm người tách, lý do "Tách từ <mã cũ>"; kiện cũ có `split` (`from = to`), lý do liệt kê mã kiện mới | |
| D2-S08 | Kiện có dòng chưa ghép SKU | Chuyển hết dòng đã ghép sang kiện mới | Thành công; dòng chưa ghép ở lại kiện cũ | |
| D2-S09 | Kiện `packed` hoặc `awaiting_pickup` | Tách | 409 `package_sealed` | dòng 3 |
| D2-S10 | Kiện đã rời kho (vd `in_transit`) | Tách | 409 `invalid_transition` | |
| D2-S11 | Kiện bất kỳ chưa đóng gói | Chia hết món sang kiện mới | 422 `validation_failed`, `errors.parts` | dòng 4 |
| D2-S12 | Gian hàng `splitLevel = none` | Tách | 422 `split_not_supported` | dòng 2 |
| D2-S13 | Gian hàng `sku` | Tách đôi cùng một SKU | 422 `split_not_supported`, không gọi sàn | dòng 2 |
| D2-S14 | Gian hàng `sku`, sàn từ chối | Tách | 422 `split_not_supported` kèm câu của sàn; không có kiện mới, không bật cờ | dòng 2 |
| D2-S15 | Gian hàng `sku`, đơn đã có hai kiện chưa huỷ | Tách | 422 `split_not_supported`, không gọi sàn | dòng 2 |
| D2-S16 | Gian hàng `sku`, sàn đã tách, bước ghi của app lỗi | Tách | Trả lỗi gốc (vd 409 `version_conflict`); kiện cũ bật Cần xử lý "Sàn đã tách kiện, app chưa ghi được: kiểm lại kiện trên sàn" | |
| D2-S17 | Dòng kiện chèn trùng làm tổng vượt số lượng dòng đơn | Commit | CSDL từ chối, `23514` `package_lines_line_total` | dòng 5 |

Test BE (commerio-backend#329): `test/integration/order/fulfillment/split.test.ts`, `split-sync.test.ts`, `constraints.test.ts` (D2-S17), `test/unit/modules/order/fulfillment/domain/split.test.ts`. D2-S04 và việc đóng gói từng kiện ra hai `package_id`, hai vận đơn đã thử thật trên shop thử Lazada qua staging ngày 18/11/2026 (đơn 530885642680318, `tich-hop-san/lazada.md` §11.2).

**Ca ghép SKU áp lên đơn đã về của D2** (commerio-backend#237 PR 1, spec `docs/superpowers/specs/2026-11-17-237-ghep-sku-dong-don-design.md` của backend). Ghép SKU có hiệu lực (`POST /channel/shops/:id/listings/match` 200, `mapping/approve`) áp lên dòng chưa ghép của đơn đã nhận; kiện không đổi trạng thái theo mũi tên mới, chỉ ghi lịch sử `remap` (`from = to`), nên bộ sinh không tạo ca; ca mang mã `D2-Gnn` viết ở đây. Hợp đồng ở `21-hop-dong-api-fe-be.md` mục 18.3, 19.1. Đổi ghép đã dùng (US-DH-05 dòng 3) là PR 2, ca D2-G10 trở đi ở bảng dưới.

| Mã ca | Cho | Khi | Kết quả đúng | US-DH-05 |
|---|---|---|---|---|
| D2-G01 | Hai đơn của một gian hàng có dòng chưa ghép cùng SKU sàn, kiện `backordered`, đủ tồn | Sale ghép với biến thể (200) | Dòng đơn, dòng kiện có biến thể; cờ `unmapped_sku` tắt; mỗi đơn một `sales.order_status_changed`; có việc `fulfillment.allocation` | dòng 1 |
| D2-G02 | Đơn của gian hàng khác cùng SKU người bán; dòng đã ghép khác của cùng đơn | Ghép | Không đổi | dòng 1 |
| D2-G03 | Kiện đã rời kho (kể cả bàn giao bắt buộc, đơn đã hoàn tất) có dòng chưa ghép | Ghép | Một phiếu `XK` mới chỉ gồm dòng đó, giá vốn bình quân lúc ghép; kiện `delivered` chưa báo giao thì báo đúng một lần, đã báo thì không báo lại | dòng 1 |
| D2-G04 | Kiện `returned`, kiện `before_cutoff`, kiện rời kho trước mốc kéo đơn, hoặc gian hàng chờ kiểm kê đầu kỳ | Ghép | Dòng có biến thể, không phiếu `XK`; chờ kiểm kê thì phiếu đầu kỳ ghi sổ mới trừ | dòng 1 |
| D2-G05 | Kiện `reserved` có dòng chưa ghép, biến thể mới hết hàng | Ghép | Nhả cả kiện về `backordered` (lịch sử `reclaim`), xếp lượt phân hàng; đủ hàng thì kiện vẫn `reserved`, giữ dòng mới | dòng 1 |
| D2-G06 | Dòng chưa ghép là quà tặng | Sale ghép "không quản tồn" (202), CEO duyệt | Trước duyệt đơn không đổi, cờ còn; sau duyệt dòng đơn, dòng kiện `stock_untracked`, cờ tắt; kiện chỉ còn dòng đó sang `reserved` không qua kho | dòng 2 |
| D2-G07 | Listing "không quản tồn" đã duyệt (hoặc chỉ đang chờ duyệt) | Đơn mới về | Đã duyệt: dòng `stock_untracked`, không cờ, kiện chỉ có dòng đó lập ở `reserved`, `package_delivered` mang `variantId: null`, `unitCost: null`; chờ duyệt: dòng chưa ghép, có cờ | dòng 2 |
| D2-G08 | Ghép đã đúng từ trước, đơn cũ còn dòng chưa ghép | Bấm ghép lại cùng biến thể | Đơn được áp; bấm lần nữa không phiếu, không sự kiện, không lịch sử mới | dòng 1 |
| D2-G09 | Cổng tồn lỗi giữa lúc áp | Ghép | 500; listing và đơn không đổi | dòng 1 |

Test BE (commerio-backend#237): `test/integration/order/sales/sku-mapping.test.ts`, `test/integration/channel/channel/listing-match-orders.test.ts`, `test/integration/order/fulfillment/remap.test.ts`, `platform-delivery.test.ts`, `test/integration/order/sales/ingest.test.ts`, `test/integration/channel/channel/order-pull.test.ts`, `test/unit/modules/order/fulfillment/domain/remap.test.ts`.

**Ca đổi ghép SKU đã có đơn dùng của D2** (commerio-backend#237 PR 2, cùng spec, mục 5.5 bảng 2, 3 và 5.6; US-DH-05 dòng 3). Đổi ghép có hiệu lực (CEO tự duyệt, CEO duyệt ghép chờ) áp lên dòng đã ghép của đơn còn mở. Kiện không đổi trạng thái theo mũi tên mới trừ `reclaim` và `open` có sẵn, nên ca viết ở đây. Hợp đồng ở `21` mục 18.3, 19.2 (mục bổ sung commerio-backend#237 PR 2).

| Mã ca | Cho | Khi | Kết quả đúng | US |
|---|---|---|---|---|
| D2-G10 | Kiện `reserved` giữ A (hay `backordered` giữ một phần A); B đủ hoặc thiếu | CEO đổi ghép A → B | Nhả A, giữ B, kiện vẫn `reserved`; B thiếu thì mọi dòng nhả, kiện `backordered` (`reclaim`); dòng đơn, dòng kiện là B; việc phân hàng gồm A | US-DH-05 dòng 3 |
| D2-G11 | Kiện `packed`/`awaiting_pickup` giữ A (kể cả đang Cần mở `stocktake`) | Đổi ghép A → B, bấm lại cùng B | Dòng giữ A, `remapPending`, `needs_open` + `remap` (`stocktake` thành `remap`); `ready` 409 `awaiting_open`, quét bàn giao `awaiting_open`; lượt phân hàng không lấy, không gỡ cờ; bấm lại không ghi gì | US-DH-05 dòng 3, US-DH-15 dòng 6 |
| D2-G12 | Kiện ở D2-G11 | Đổi về A; đổi một trong hai SKU về như cũ; kiện thay được lấy (`resplit` gỡ); sàn chia lại, sàn huỷ kiện | Hết dấu thì mục đích `stocktake`, lượt phân hàng gỡ cờ khi đủ (không gỡ khi còn dòng chờ bỏ, báo thất lạc chờ xác nhận); còn dấu thì giữ `remap`; `resplit` gỡ mà còn dấu thì thành `remap`; `resplit`, `cancel` thắng `remap`; `open_cancel` xoá dấu | US-DH-15 dòng 6 |
| D2-G13 | Kiện ở D2-G11, hoặc kiện đã đóng mà ghép đã đổi từ trước (không dấu), hoặc kiện chưa giữ A mà A hết hàng | Kho mở kiện | Kiện `reserved`, dòng đơn và dòng kiện là B, giữ B (thiếu thì `backordered`, mở vẫn 200), cờ gỡ, dấu xoá, lịch sử `open` rồi `remap`; ghép hiện hành là chưa ghép thì dòng giữ A; ghép đổi giữa lúc mở mà đổi dấu thì 409 `version_conflict` | US-DH-15 dòng 6 |
| D2-G14 | Kiện ở D2-G11 sàn báo rời kho; kiện `in_transit` đã trừ A; kiện huỷ cùng dòng đơn; đơn đã dừng | Đổi ghép / sàn báo | Trừ theo A, dòng giữ A, cờ gỡ, Cần xử lý "Sàn báo kiện rời kho khi còn chờ dỡ kiện về kệ"; kiện đã rời kho, đơn đã dừng không đổi; kiện huỷ không chặn dòng đơn đổi | US-DH-05 dòng 3 |
| D2-G15 | Kiện `reserved` giữ A; dòng "không quản tồn" ở kiện `backordered`, `packed`, `reserved` (cả gian hàng chờ kiểm kê) | CEO đổi sang "không quản tồn" / sang biến thể | Nhả A, dòng `stock_untracked`, kiện vẫn `reserved`; "không quản tồn" → B: dòng có B, kiện đã đóng không phải dỡ; chờ kiểm kê thì không gọi kho | US-DH-05 dòng 3 |
| D2-G16 | Cổng tồn lỗi giữa lúc đổi ghép | Đổi ghép | 500; listing, dòng đơn, dòng kiện, cờ không đổi | US-DH-05 dòng 3 |
| D2-G17 | Kiện ở D2-G11 | `GET /fulfillment/packages/:id` | `openPurpose = remap`, `lines[].remapPending` đúng (false khi kiện đã rời kho), `lines[].untracked` đúng | US-DH-15 dòng 6 |
| D2-G18 | Kiện thay (#238) có dòng chờ thay A | Đổi ghép; rồi kiện thay được lấy; kho mở kiện thay đã đóng | Dòng chờ thay giữ A, kiện thay không sang `reserved`; khi được lấy thì phần giữ A chuyển đúng dòng, trừ A một lần; mở kiện thay: dòng chờ thay giữ A, dòng khác áp ghép mới | US-DH-05 dòng 3 |

Test BE (commerio-backend#237 PR 2): `test/unit/modules/order/fulfillment/domain/remap.test.ts`, `open-purpose.test.ts`; `test/integration/order/fulfillment/remap.test.ts`, `open-remap.test.ts`, `resplit-sync.test.ts`, `line-cancel.test.ts`, `platform-handover.test.ts`, `packages-read.test.ts`, `packing-wiring.test.ts`; `test/integration/order/sales/sku-mapping.test.ts`; `test/integration/channel/channel/listing-match-orders.test.ts`.

### 3.3 Sơ đồ chưa có bảng chuyển trong code

**B2 Tồn kho (`ton-kho.html`).** Không phải máy trạng thái; kiểm bất biến của `25` §7.1 sau mỗi chứng từ:
- `tồn thực ≥ 0`, `0 ≤ đang giữ ≤ tồn thực`, `chờ xử lý ≥ 0`, `còn chờ ≥ 0`; `khả dụng = max(0, tồn thực − đang giữ − tạm khoá)`.
- Thao tác làm vỡ bất biến bị từ chối trong cùng giao dịch. Chỉ hai ngoại lệ được ghi: bàn giao bắt buộc theo sàn, và phiếu kiểm kê CEO đã duyệt. SKU đang vỡ mang cờ "Tồn âm"; thao tác cải thiện (nhập, kiểm kê tăng, hàng hoàn) vẫn được làm.
- Mỗi lần tồn đổi có đúng một dòng thẻ kho gắn chứng từ nguồn. Bàn giao kiện trừ tồn thực đúng một lần, kể cả khi sàn gửi trùng sự kiện.
- Giá vốn bình quân: phiếu nhận tính lại theo giá dòng; kiểm kê không đổi giá vốn; tồn trước khi tăng ≤ 0 thì giá vốn mới bằng giá lần tăng đó.
- Chỉ số có thể bán được đẩy lên sàn.

**D4.1 Sổ thu chi (`dong-tien.html`).** Kiểm bất biến của `25` §10:
- Dòng chỉ thêm, không sửa, không xoá. Số thực tế về thì dòng ước tính mang `replaced = true`; sai thì có dòng `adjustment`.
- Ghi gộp: doanh thu theo giá bán, mỗi loại phí một dòng. `cogs` không cộng vào thực nhận.
- Lãi theo đơn chỉ tính phần đã giao. Thiếu `inventory.cost.view` thì `cogs`, `gross` là `null`.
- Mỗi dòng ước tính lưu mã phiên bản cấu hình đã dùng. Kéo lại cùng kỳ quyết toán không ghi trùng (bỏ trùng theo `txnId`).

**D4.2 Trạng thái tiền của đơn, D4.3 Đối soát, D4.4 Phiên bản cấu hình.** Lấy từ `21` §21.2–§21.4 (đề xuất chốt 28/10/2026). Sinh lại bằng script khi FE#78, FE#79 có bảng chuyển.

| Mã ca | Sơ đồ | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|---|
| D42-01 | D4.2 | `none` | `first_delivered` | `pending` | Hệ thống | Kiện đầu tiên giao xong |
| D42-02 | D4.2 | `pending` | `settle` | `settled` | Hệ thống | Lô quyết toán khớp trong ngưỡng |
| D42-03 | D4.2 | `pending` | `mismatch` | `mismatch` | Hệ thống | Lệch quá ngưỡng; đơn có cờ `payment_mismatch` |
| D42-04 | D4.2 | `settled` | `late_adjust` | `mismatch` | Hệ thống | Lệch luỹ kế vượt ngưỡng |
| D42-05 | D4.2 | `none` | `cancelled_charged` | `mismatch` | Hệ thống | Sàn thu tiền đơn đã huỷ |
| D42-06 | D4.2 | `mismatch` | `resolve` | `resolved` | CEO, Admin | Bắt buộc lý do; khác người soạn cấu hình phí (409 `second_person_required`); vượt `resolveLimit` thì Admin cần CEO duyệt trước (409 `ceo_approval_required`), CEO tự chốt được. `D42-06s`: người soạn phí là CEO tự chốt, ghi `selfApproved` |
| D42-07 | D4.2 | `resolved` | `new_adjust` | `mismatch` | Hệ thống | |
| D42-08 | D4.2 | `mismatch` | `ceo-approve` | `mismatch` | CEO | Trạng thái không đổi; người duyệt khác người chốt sau đó |
| D43-01 | D4.3 | — | Chạy đối soát | `running` → `done` | CEO, Admin | 202; đang có lần chạy thì 409 `settlement_running`; mốc chỉ tiến khi cả lô ghi xong; chạy lại không ghi trùng, `duplicates` đếm đúng |
| D43-02 | D4.3 | — | Khớp dòng với sao kê | — | CEO, Admin | Dòng đã khớp: 409 `already_matched` |
| D43-Q | D4.3 | — | Xem đối soát (`/finance/settlements`) | — | CEO, Admin | Có ít nhất một quyền tiền (§21.0): Admin chỉ có `finance.settlement.resolve` vẫn 200; Sale 403 |
| D43-04 | D4.3 | `running` | Việc nền lỗi giữa lô (E142), chạy lại | `running` → `done` | Hệ thống | Lượt lỗi không ghi dòng nào, mốc không tiến; lượt sau ghi đủ, không trùng; việc nhận lại sau khi xong không ghi thêm |
| D43-05 | D4.3 | `running` | Mở lần mới khi lần cũ đứng quá 1 giờ (E142) | `running` → `failed` | CEO, Admin, hệ thống | Không 409; lần mới kéo từ mốc cũ |
| D43-06 | D4.3 | `failed` | Admin chạy lại việc lỗi (§14.5) | `failed` → `running` → `done` | Admin | Chỉ khi là lần mới nhất và gian hàng không có lần đang chạy |
| D43-07 | D4.3 | `none` | Quyết toán về trước khi kiện giao xong (E139), rồi kiện giao | `none` → `pending` → `settled`/`mismatch` | Hệ thống | Lô quyết toán ghi dòng thực tế, giữ `none` (không `cancelled_charged`); kiện giao xong xét khớp theo ngưỡng. Đơn đã huỷ thì vẫn `cancelled_charged` |
| D43-08 | D4.3 | — | Chạy đối soát, có khoản adapter chưa ánh xạ | `running` → `done` | Hệ thống | Dòng `adjustment`, lý do là tên kèm mã phí gốc; tính vào lệch của đơn |
| D43-09 | D4.3 | — | Điều chỉnh muộn sau `settled`; bồi thường thất lạc | — | Hệ thống | Lệch luỹ kế trong ngưỡng giữ `settled`; `lost_compensation` không vào lệch |
| D43-10 | D4.3 | — | Khoản phạt không gắn đơn; Sale, Kho kéo bảng kê | — | Hệ thống; Sale, Kho | Dòng của gian hàng, không gắn đơn; Sale, Kho 403 `forbidden` |
| D43-11 | D4.3 | — | Chạy đối soát, số dư sàn báo khác sổ; rồi chạy lại khi hết lệch | `running` → `done` | Hệ thống | Lần chạy có `walletDiff` khác 0; `GET /channel/shops` trả `walletMismatch: true` cho gian hàng đó. Lần `done` sau có `walletDiff = 0` thì `false`. Lần `failed` và lần `done` có `walletDiff = null` không đổi cờ |
| D43-03 | D4.3 | — | Chạy đối soát, có giao dịch của đơn không có trong app (E140) | `running` → `done` | Hệ thống | Ghi thành dòng của gian hàng, cờ Không rõ đơn; không lập đơn mới. Chạy lại không ghi trùng (khoá `(company_id, shop_id, external_transaction_id)`) |
| D44-01 | D4.4 | `draft` | `submit` | `pending_approval` | CEO, Admin | Chưa chạy thử thì 422 `dry_run_required` |
| D44-02 | D4.4 | `pending_approval` | `request_changes` | `draft` | CEO | Khác người soạn; bắt buộc lý do |
| D44-03 | D4.4 | `pending_approval` | `approve` | `scheduled` | CEO | Khác người soạn (409 `second_person_required`), CEO tự duyệt thì ghi `selfApproved`; ngày hiệu lực đã qua thì sang `active` và ghi điều chỉnh hồi tố |
| D44-04 | D4.4 | `pending_approval` | `reject` | `rejected` | CEO | Bắt buộc lý do |
| D44-05 | D4.4 | `draft`, `pending_approval`, `scheduled` | `cancel` | `cancelled` | CEO, Admin | Chỉ trước ngày hiệu lực |
| D44-06 | D4.4 | `scheduled` | `activate` (việc nền) | `active` | Hệ thống | Đúng ngày hiệu lực; phát `finance.fee_config_activated` |
| D44-07 | D4.4 | `active` | `expire` (việc nền) | `expired` | Hệ thống | Bản sau cùng ô có hiệu lực; `effectiveTo` là ngày trước đó |
| D44-08 | D4.4 | — | Tạo bản trùng ngày hiệu lực cùng ô | — | CEO, Admin | 409 `config_overlap`, trừ bản sửa lỗi (`isCorrection`) |

**Toàn vòng (`tron-vong-doi.html`).** Kiểm bằng spec trọn vòng của FE#69 và kịch bản trình bày `trinh-bay-vong-doi.html`.

## 4. Phân quyền và cô lập công ty

`kiem-thu/ma-tran-quyen.md`: 51 quyền × 4 vai trò có sẵn (CEO 51, Admin 36, Sale 14, Kho 10), sinh từ `BUILTIN_ROLES`.

Cách kiểm:
- Mỗi route có `authorize`: vai trò không có quyền nhận 403 `forbidden`. FE ẩn nút và menu tương ứng, không chỉ chặn ở API.
- Tắt phân hệ thì quyền thuộc phân hệ đó hết hiệu lực, kể cả với CEO.
- Vai trò tuỳ biến không được mang `platform.module.manage`, `platform.audit.view`, `platform.company.manage`.
- Cô lập công ty: dùng id bản ghi của công ty A khi đang ở công ty B thì nhận 404 `not_found`, không phải 403, để không lộ việc bản ghi tồn tại. Đã có test RLS ở `test/integration` và FE `e2e/mock/p2/cach-ly-cong-ty.spec.ts`; mỗi module mới thêm một ca.

**Lệch phát hiện khi soạn (28/10/2026), chủ module quyết:**

| # | Lệch | Ở đâu | Ai quyết |
|---|---|---|---|
| Q1 | `25` §11 ghi Nhân viên kho "gửi phiếu trả NCC", nhưng bước `submit` của B4 cần `purchasing.return.manage`, mà vai trò Kho không có | `catalog.ts`, FE `machines/purchasing.ts` | `davidnguyen1802` |
| Q2 | `25` §11 ghi Sale được "ghép SKU", nhưng `channel.listing.manage` chỉ CEO, Admin có | `catalog.ts` | `ThanhNguyenNCT`, **đã chốt 29/10/2026**, xem dưới |
| Q3 | Bản nháp `21` §21 dùng sáu quyền chưa có trong danh mục BE (`finance.ledger.view`, `finance.ledger.export`, `finance.config.view`, `finance.config.edit`, `finance.settlement.view`, `finance.settlement.run`). Bản đề xuất chốt 28/10/2026 bỏ cả sáu, dùng quyền đã có (§21.0) | `21` §21, `catalog.ts` | `binhvu284`, chờ Khoa xác nhận §21 |

**Q2 sửa 05/11/2026 (Thành):** thêm quyền `channel.listing.match` chỉ để ghép SKU (US-GH-04 và ghép từ dòng đơn US-DH-05), cấp CEO, Admin, Sale; `channel.listing.manage` giữ CEO, Admin. `ma-tran-quyen.md` sinh lại khi commerio-backend#220 thêm quyền vào `catalog.ts`. Sale gọi `listings/match` nhận 200 (hoặc 202 khi cần CEO duyệt), gọi `push`, `delist` vẫn nhận 403.

**Q2 đã chốt (29/10/2026, Thành), nay thay bằng dòng trên.** Giữ `channel.listing.manage` cho CEO, Admin, vì quyền này đẩy, gỡ, đổi giá trên sàn. "Ghép SKU: Admin, Sale" ở `25` §11 là ghép **dòng đơn** chưa nhận ra SKU (D1 §8.1), không phải ghép listing: commerio-backend#105 thêm một quyền riêng, cấp cho Admin và Sale, để người xử lý đơn ghép ngay trên đơn và đơn không bị treo. Đổi ánh xạ đã dùng, hoặc ghép sang "không quản tồn", thì CEO duyệt. Ca test theo hướng này:
- C2: giữ như `ca-theo-so-do.md`; Sale gọi thao tác listing nhận 403 `forbidden`.
- D1: thêm các ca dưới khi #105 có mã quyền. Lúc đó sinh lại `ma-tran-quyen.md`; mô tả "Ghép SKU" của `channel.listing.manage` trong `catalog.ts` đổi cùng lúc để khỏi hiểu nhầm.

| Mã ca | Ai làm | Thao tác | Kết quả đúng |
|---|---|---|---|
| D1-M01 | Sale, Admin | Ghép dòng đơn chưa nhận ra SKU với một SKU Commerio, ánh xạ mới | Thành công; đơn hết bị treo; đơn sau cùng SKU sàn tự nhận ra |
| D1-M01q | Kho | Như D1-M01 | 403 `forbidden` |
| D1-M02 | Sale, Admin | Đổi một ánh xạ đã dùng | Chờ CEO duyệt, chưa áp dụng |
| D1-M03 | Sale, Admin | Ghép dòng đơn sang "không quản tồn" | Chờ CEO duyệt, chưa áp dụng |
| D1-M04 | CEO | Duyệt yêu cầu ở D1-M02, D1-M03 | Áp dụng; lịch sử ghi người duyệt |

Mã quyền, mã lỗi và đường dẫn API của các ca này điền khi #105 chốt hợp đồng.

## 5. Mức độ lỗi và nhãn

| Mức | Khi nào | Ví dụ |
|---|---|---|
| S1 Nghiêm trọng | Lộ dữ liệu công ty khác, sai tiền hoặc sai tồn, mất hoặc hỏng dữ liệu, hệ thống không chạy | Công ty B đọc được đơn của A; bàn giao trừ tồn hai lần |
| S2 Cao | Chức năng chính không dùng được, không có cách vòng | Không ghi sổ được phiếu nhận |
| S3 Trung bình | Sai nhưng có cách vòng, hoặc chức năng phụ | Bộ lọc ngày lệch một ngày |
| S4 Thấp | Giao diện, chính tả, thông báo khó hiểu | Nút lệch, lỗi chính tả |

Tiêu đề issue: `[S2][Kho] Ghi sổ phiếu nhận vượt tồn không báo lỗi`. Nhãn mức độ: `mức: S1` … `mức: S4`, dùng chung cho cả `commerio-backend` và `FE`. S1 sửa trước mọi việc khác của chủ module; S2 sửa trong milestone đang chạy.

## 6. Gác cổng merge vào `main` và đóng milestone

Từ 29/10/2026 không còn nhánh `develop` ở `commerio-backend` và `FE`: PR vào thẳng `main`, merge vào `main` là deploy staging (tag image vẫn tên `:develop`).

PR vào `main` chỉ merge khi đủ:

1. CI xanh trên PR. Backend gồm lint, typecheck, depcruise, unit, integration, build image; FE gồm lint, typecheck, unit, E2E Playwright trên mock.
2. Migration chạy được trên PostgreSQL 17 như staging: `TEST_PG_IMAGE=pgvector/pgvector:pg17 npm test`.
3. Không lệch hợp đồng API ở `21-hop-dong-api-fe-be.md` cho route PR đụng tới; lệch thì sửa Documents trước hoặc trong cùng đợt.

Milestone chỉ đóng khi đủ:

1. Không còn issue `bug` mức S1, S2 đang mở thuộc milestone.
2. Mọi issue test luồng của milestone ghi kết quả đạt trên staging, có ảnh và mã ca.
3. QA (Bình) duyệt với checklist trên; Thành đóng milestone.

## 7. Lịch theo milestone

| Milestone | Hạn | Test trọn luồng | Việc QA khác |
|---|---|---|---|
| M1 | 06/11/2026 | #122 luồng 1 nhập hàng | Xong #119; E2E trên mock chạy trong CI FE (FE#69) |
| M2 | 13/11/2026 | #123 luồng 2 kho | |
| M3 | 20/11/2026 | #124 luồng 3 lên sàn | Sàn giả lập Lazada (#115) |
| M4 | 27/11/2026 | #125 bán và giao, #126 hàng hoàn | Nhánh giao thất bại, thất lạc, trả hàng trên sàn giả lập |
| M5 | 04/12/2026 | #127 tiền, #128 nhập SP từ file | Báo cáo kết quả kiểm thử (#120); spec trọn vòng xanh trên staging (FE#69) |

## 8. Môi trường và dữ liệu

| Môi trường | Dùng cho | Ghi chú |
|---|---|---|
| Máy dev, máy QA | Unit, integration, soát API, bộ hộp đen (`npm run test:blackbox`) | Integration dựng PostgreSQL bằng Testcontainers (cần Docker) |
| CI | Mọi PR | Ubuntu; PostgreSQL 18 trong container |
| Staging | Test luồng, nghiệm thu | Bản chính gọi backend thật; `/mock/` chạy MSW nên không chứng minh backend đã có. `NODE_ENV=production` nên không có route dev. `npm run db:seed` (chạy ở mỗi lần deploy) tạo hai công ty QA cho bộ test hộp đen; job `blackbox` chạy bộ đó sau deploy (#120) |
| Shop thử Lazada | Luồng 3–6 | Tình huống khó tạo (giao thất bại, thất lạc, lệch tiền) dùng sàn giả lập #115 |

- Dữ liệu demo dùng chung cho test, E2E và buổi trình bày: "Công ty Thời trang ABC bán áo thun trên Lazada".
- Chỉ dùng dữ liệu giả. Không dán mật khẩu, token, khoá cổng vào issue; xoá header `Authorization` trước khi dán request.

## 9. Ghi kết quả

- Mỗi issue test luồng: một bình luận kết quả theo bước (đạt hoặc lỗi, kèm mã ca, ảnh, số issue lỗi).
- `kiem-thu/ket-qua-mvp.md` ghi từng lượt chạy bộ hộp đen và độ phủ theo sơ đồ; bản cuối MVP tổng hợp ca đã chạy, tỉ lệ đạt, lỗi theo mức độ và module (#120).
