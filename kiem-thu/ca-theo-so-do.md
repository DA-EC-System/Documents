# Ca kiểm thử theo sơ đồ trạng thái

> File sinh tự động bằng `sinh-ca-kiem-thu.ts` từ bảng chuyển của FE (`src/lib/machines`) và vai trò có sẵn của backend. Không sửa tay; sửa bảng chuyển rồi chạy lại. Cách dùng ở `26-ke-hoach-kiem-thu.md` §3.

| Sơ đồ | Chứng từ | Trạng thái | Mũi tên | Ca đúng | Ca bị chặn |
|---|---|---|---|---|---|
| [A1](#a1) | Đề nghị nhập | 10 | 12 | 17 | 44 |
| [A2](#a2) | Phiếu nhận hàng | 5 | 5 | 5 | 18 |
| [B1](#b1) | Trạng thái kinh doanh sản phẩm | 4 | 6 | 8 | 13 |
| [B3a](#b3a) | Phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý) | 5 | 4 | 4 | 15 |
| [B3b](#b3b) | Phiếu kiểm hàng về | 3 | 4 | 4 | 14 |
| [B4](#b4) | Phiếu trả NCC | 7 | 7 | 8 | 26 |
| [C1](#c1) | Gian hàng | 4 | 5 | 10 | 14 |
| [C2](#c2) | Listing | 9 | 14 | 30 | 34 |
| [D1](#d1) | Đơn bán | 4 | 7 | 10 | 32 |
| [D2](#d2) | Kiện hàng | 12 | 22 | 36 | 92 |
| [D3](#d3) | Yêu cầu trả hàng | 6 | 9 | 10 | 22 |
| [D42](#d42) | Trạng thái thanh toán của đơn (BE) | 5 | 7 | 7 | 15 |
| [D44](#d44) | Phiên bản cấu hình phí, thuế, ngưỡng lệch (BE) | 7 | 7 | 9 | 25 |
| | **Tổng** | | | **158** | **364** |

Hậu tố mã ca bị chặn: `q` thiếu quyền, `p` người lập tự làm bước cần người thứ hai, `s` CEO tự làm bước có ngoại lệ tự duyệt (được làm, ghi `selfApproved`), `r` thiếu lý do, `g` vi phạm điều kiện dữ liệu, `x` người dùng gọi bước của hệ thống, `X` thao tác không có mũi tên từ trạng thái đó.

D4.1 (sổ tiền) và D4.3 (đối soát) không có máy trạng thái nên không có mục ở đây. Ca API của chúng đặt mã `D41-nn`, `D43-nn` thẳng trong test BE (`test/blackbox/d4-tien.test.ts`); ca API không gắn mũi tên của D1, D4.2, D4.4 dùng hậu tố chữ (`D1-R`, `D1-W`, `D42-L`, `D44-V`, `D44-Q`, `D44-O`); của D1 liệt kê cuối mục D1 (`API_CASES` trong `sinh-ca-kiem-thu.ts`).

## A1

**Đề nghị nhập.** Sơ đồ `so-do-vong-doi/de-nghi-nhap.html`: 10 trạng thái, 12 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| A1-01 | `draft` | Gửi duyệt (`submit`) | `pending_approval` | CEO, Kho | quyền `purchasing.request.manage`; điều kiện: `empty_document` |
| A1-02 | `pending_approval` | Rút lại (`withdraw`) | `draft` | CEO, Kho | quyền `purchasing.request.manage` |
| A1-03 | `changes_requested` | Gửi lại (`resubmit`) | `pending_approval` | CEO, Kho | quyền `purchasing.request.manage`; điều kiện: `empty_document` |
| A1-04 | `pending_approval` | Duyệt (`approve`) | `approved` | CEO | quyền `purchasing.request.approve`; khác người lập; điều kiện: `all_lines_excluded` |
| A1-05 | `pending_approval` | Trả về (`request_changes`) | `changes_requested` | CEO | quyền `purchasing.request.approve`; khác người lập; bắt buộc lý do |
| A1-06 | `pending_approval` | Từ chối (`reject`) | `rejected` | CEO | quyền `purchasing.request.approve`; khác người lập; bắt buộc lý do |
| A1-07 | `approved` | Đã đặt nhà cung cấp (`order`) | `ordered` | CEO, Kho | quyền `purchasing.request.manage` |
| A1-08 | `ordered` | Nhận một phần (`receive_partial`) | `partially_received` | Hệ thống / sàn | — |
| A1-09 | `partially_received` | Nhận một phần (`receive_partial`) | `partially_received` | Hệ thống / sàn | — |
| A1-10 | `ordered` | Nhận xong (`receive_all`) | `received` | Hệ thống / sàn | — |
| A1-11 | `partially_received` | Nhận xong (`receive_all`) | `received` | Hệ thống / sàn | — |
| A1-12 | `partially_received` | Đóng thiếu (`close_short`) | `closed_short` | CEO | quyền `purchasing.request.approve`; bắt buộc lý do; điều kiện: `receipt_counting` |
| A1-13 | `draft` | Huỷ đề nghị (`cancel`) | `cancelled` | CEO, Kho | quyền `purchasing.request.manage` |
| A1-14 | `changes_requested` | Huỷ đề nghị (`cancel`) | `cancelled` | CEO, Kho | quyền `purchasing.request.manage` |
| A1-15 | `pending_approval` | Huỷ đề nghị (`cancel`) | `cancelled` | CEO, Kho | quyền `purchasing.request.manage` |
| A1-16 | `approved` | Huỷ đề nghị (`cancel`) | `cancelled` | CEO | quyền `purchasing.request.approve`; bắt buộc lý do; điều kiện: `has_receipts` |
| A1-17 | `ordered` | Huỷ đề nghị (`cancel`) | `cancelled` | CEO | quyền `purchasing.request.approve`; bắt buộc lý do; điều kiện: `has_receipts` |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| A1-01q | `draft` | Admin, Sale gọi `submit` | 403 `forbidden` |
| A1-01g | `draft` | Gửi duyệt khi vi phạm điều kiện | 409 `empty_document` |
| A1-02q | `pending_approval` | Admin, Sale gọi `withdraw` | 403 `forbidden` |
| A1-03q | `changes_requested` | Admin, Sale gọi `resubmit` | 403 `forbidden` |
| A1-03g | `changes_requested` | Gửi lại khi vi phạm điều kiện | 409 `empty_document` |
| A1-04q | `pending_approval` | Admin, Sale, Kho gọi `approve` | 403 `forbidden` |
| A1-04p | `pending_approval` | Người lập (không phải CEO, công ty nhiều người) tự làm "Duyệt" | 409 `second_person_required` |
| A1-04s | `pending_approval` | CEO tự soạn rồi tự làm "Duyệt" | Được, `approved`, ghi `selfApproved` |
| A1-04g | `pending_approval` | Duyệt khi vi phạm điều kiện | 409 `all_lines_excluded` |
| A1-05q | `pending_approval` | Admin, Sale, Kho gọi `request_changes` | 403 `forbidden` |
| A1-05p | `pending_approval` | Người lập (không phải CEO, công ty nhiều người) tự làm "Trả về" | 409 `second_person_required` |
| A1-05s | `pending_approval` | CEO tự soạn rồi tự làm "Trả về" | Được, `changes_requested`, ghi `selfApproved` |
| A1-05r | `pending_approval` | Trả về không ghi lý do | 422 `reason_required` |
| A1-06q | `pending_approval` | Admin, Sale, Kho gọi `reject` | 403 `forbidden` |
| A1-06p | `pending_approval` | Người lập (không phải CEO, công ty nhiều người) tự làm "Từ chối" | 409 `second_person_required` |
| A1-06s | `pending_approval` | CEO tự soạn rồi tự làm "Từ chối" | Được, `rejected`, ghi `selfApproved` |
| A1-06r | `pending_approval` | Từ chối không ghi lý do | 422 `reason_required` |
| A1-07q | `approved` | Admin, Sale gọi `order` | 403 `forbidden` |
| A1-08x | `ordered` | Người dùng gọi `receive_partial` (bước của hệ thống) | 409 `invalid_transition` |
| A1-09x | `partially_received` | Người dùng gọi `receive_partial` (bước của hệ thống) | 409 `invalid_transition` |
| A1-10x | `ordered` | Người dùng gọi `receive_all` (bước của hệ thống) | 409 `invalid_transition` |
| A1-11x | `partially_received` | Người dùng gọi `receive_all` (bước của hệ thống) | 409 `invalid_transition` |
| A1-12q | `partially_received` | Admin, Sale, Kho gọi `close_short` | 403 `forbidden` |
| A1-12r | `partially_received` | Đóng thiếu không ghi lý do | 422 `reason_required` |
| A1-12g | `partially_received` | Đóng thiếu khi vi phạm điều kiện | 409 `receipt_counting` |
| A1-13q | `draft` | Admin, Sale gọi `cancel` | 403 `forbidden` |
| A1-14q | `changes_requested` | Admin, Sale gọi `cancel` | 403 `forbidden` |
| A1-15q | `pending_approval` | Admin, Sale gọi `cancel` | 403 `forbidden` |
| A1-16q | `approved` | Admin, Sale, Kho gọi `cancel` | 403 `forbidden` |
| A1-16r | `approved` | Huỷ đề nghị không ghi lý do | 422 `reason_required` |
| A1-16g | `approved` | Huỷ đề nghị khi vi phạm điều kiện | 409 `has_receipts` |
| A1-17q | `ordered` | Admin, Sale, Kho gọi `cancel` | 403 `forbidden` |
| A1-17r | `ordered` | Huỷ đề nghị không ghi lý do | 422 `reason_required` |
| A1-17g | `ordered` | Huỷ đề nghị khi vi phạm điều kiện | 409 `has_receipts` |
| A1-X01 | `draft` | Gọi `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `order`, `receive_partial`, `receive_all`, `close_short` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X02 | `pending_approval` | Gọi `submit`, `resubmit`, `order`, `receive_partial`, `receive_all`, `close_short` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X03 | `changes_requested` | Gọi `submit`, `withdraw`, `approve`, `request_changes`, `reject`, `order`, `receive_partial`, `receive_all`, `close_short` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X04 | `approved` | Gọi `submit`, `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `receive_partial`, `receive_all`, `close_short` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X05 | `rejected` (cuối) | Gọi `submit`, `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `order`, `receive_partial`, `receive_all`, `close_short`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X06 | `ordered` | Gọi `submit`, `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `order`, `close_short` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X07 | `partially_received` | Gọi `submit`, `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `order`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X08 | `received` (cuối) | Gọi `submit`, `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `order`, `receive_partial`, `receive_all`, `close_short`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X09 | `closed_short` (cuối) | Gọi `submit`, `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `order`, `receive_partial`, `receive_all`, `close_short`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| A1-X10 | `cancelled` (cuối) | Gọi `submit`, `withdraw`, `resubmit`, `approve`, `request_changes`, `reject`, `order`, `receive_partial`, `receive_all`, `close_short`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |

## A2

**Phiếu nhận hàng.** Sơ đồ `so-do-vong-doi/phieu-nhan.html`: 5 trạng thái, 5 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| A2-01 | `counting` | Ghi sổ (`post`) | `matched` | CEO, Kho | quyền `purchasing.receipt.manage`; khác người lập; điều kiện: `has_shortage` |
| A2-02 | `counting` | Ghi sổ, báo giao thiếu (`post_short`) | `short` | CEO, Kho | quyền `purchasing.receipt.manage`; khác người lập; điều kiện: `no_shortage` |
| A2-03 | `counting` | Huỷ phiếu (`cancel`) | `cancelled` | CEO, Kho | quyền `purchasing.receipt.manage`; bắt buộc lý do |
| A2-04 | `short` | Đã xử lý (`auto_resolve`) | `resolved` | Hệ thống / sàn | — |
| A2-05 | `short` | Ghi kết quả giao thiếu (`resolve`) | `resolved` | CEO, Kho | quyền `purchasing.receipt.manage`; bắt buộc lý do |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| A2-01q | `counting` | Admin, Sale gọi `post` | 403 `forbidden` |
| A2-01p | `counting` | Người lập (không phải CEO, công ty nhiều người) tự làm "Ghi sổ" | 409 `second_person_required` |
| A2-01s | `counting` | CEO tự soạn rồi tự làm "Ghi sổ" | Được, `matched`, ghi `selfApproved` |
| A2-01g | `counting` | Ghi sổ khi vi phạm điều kiện | 409 `has_shortage` |
| A2-02q | `counting` | Admin, Sale gọi `post_short` | 403 `forbidden` |
| A2-02p | `counting` | Người lập (không phải CEO, công ty nhiều người) tự làm "Ghi sổ, báo giao thiếu" | 409 `second_person_required` |
| A2-02s | `counting` | CEO tự soạn rồi tự làm "Ghi sổ, báo giao thiếu" | Được, `short`, ghi `selfApproved` |
| A2-02g | `counting` | Ghi sổ, báo giao thiếu khi vi phạm điều kiện | 409 `no_shortage` |
| A2-03q | `counting` | Admin, Sale gọi `cancel` | 403 `forbidden` |
| A2-03r | `counting` | Huỷ phiếu không ghi lý do | 422 `reason_required` |
| A2-04x | `short` | Người dùng gọi `auto_resolve` (bước của hệ thống) | 409 `invalid_transition` |
| A2-05q | `short` | Admin, Sale gọi `resolve` | 403 `forbidden` |
| A2-05r | `short` | Ghi kết quả giao thiếu không ghi lý do | 422 `reason_required` |
| A2-X01 | `counting` | Gọi `auto_resolve`, `resolve` | 409 `invalid_transition`, trạng thái không đổi |
| A2-X02 | `matched` (cuối) | Gọi `post`, `post_short`, `cancel`, `auto_resolve`, `resolve` | 409 `invalid_transition`, trạng thái không đổi |
| A2-X03 | `short` | Gọi `post`, `post_short`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| A2-X04 | `cancelled` (cuối) | Gọi `post`, `post_short`, `cancel`, `auto_resolve`, `resolve` | 409 `invalid_transition`, trạng thái không đổi |
| A2-X05 | `resolved` (cuối) | Gọi `post`, `post_short`, `cancel`, `auto_resolve`, `resolve` | 409 `invalid_transition`, trạng thái không đổi |

## B1

**Trạng thái kinh doanh sản phẩm.** Sơ đồ `so-do-vong-doi/san-pham.html`: 4 trạng thái, 6 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| B1-01 | `selling` | Tạm ngừng (`pause`) | `paused` | CEO, Admin | quyền `catalog.product.manage` |
| B1-02 | `discontinued` | Tạm ngừng (`pause`) | `paused` | CEO, Admin | quyền `catalog.product.manage` |
| B1-03 | `paused` | Bỏ tạm ngừng (`unpause`) | `selling` | CEO, Admin | quyền `catalog.product.manage` |
| B1-04 | `selling` | Ngừng nhập (`discontinue`) | `discontinued` | CEO, Admin | quyền `catalog.product.manage` |
| B1-05 | `paused` | Ngừng nhập (`discontinue`) | `discontinued` | CEO, Admin | quyền `catalog.product.manage` |
| B1-06 | `discontinued` | Nhập lại (`reactivate`) | `selling` | CEO, Admin | quyền `catalog.product.manage` |
| B1-07 | `discontinued` | Lưu trữ (`archive`) | `archived` | CEO, Admin | quyền `catalog.product.manage`; điều kiện: `archive_blocked` |
| B1-08 | `archived` | Khôi phục (`restore`) | `discontinued` | CEO, Admin | quyền `catalog.product.manage` |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| B1-01q | `selling` | Sale, Kho gọi `pause` | 403 `forbidden` |
| B1-02q | `discontinued` | Sale, Kho gọi `pause` | 403 `forbidden` |
| B1-03q | `paused` | Sale, Kho gọi `unpause` | 403 `forbidden` |
| B1-04q | `selling` | Sale, Kho gọi `discontinue` | 403 `forbidden` |
| B1-05q | `paused` | Sale, Kho gọi `discontinue` | 403 `forbidden` |
| B1-06q | `discontinued` | Sale, Kho gọi `reactivate` | 403 `forbidden` |
| B1-07q | `discontinued` | Sale, Kho gọi `archive` | 403 `forbidden` |
| B1-07g | `discontinued` | Lưu trữ khi vi phạm điều kiện | 409 `archive_blocked` |
| B1-08q | `archived` | Sale, Kho gọi `restore` | 403 `forbidden` |
| B1-X01 | `selling` | Gọi `unpause`, `reactivate`, `archive`, `restore` | 409 `invalid_transition`, trạng thái không đổi |
| B1-X02 | `discontinued` | Gọi `unpause`, `discontinue`, `restore` | 409 `invalid_transition`, trạng thái không đổi |
| B1-X03 | `paused` | Gọi `pause`, `reactivate`, `archive`, `restore` | 409 `invalid_transition`, trạng thái không đổi |
| B1-X04 | `archived` | Gọi `pause`, `unpause`, `discontinue`, `reactivate`, `archive` | 409 `invalid_transition`, trạng thái không đổi |

## B3a

**Phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý).** Sơ đồ `so-do-vong-doi/phieu-kho.html`: 5 trạng thái, 4 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| B3a-01 | `draft` | Gửi duyệt (`submit`) | `pending` | CEO, Kho | quyền `inventory.receipt.create`; điều kiện: `empty_document` |
| B3a-02 | `pending` | Duyệt và ghi sổ (`approve`) | `posted` | CEO | quyền `inventory.document.approve`; khác người lập |
| B3a-03 | `pending` | Từ chối (`reject`) | `rejected` | CEO | quyền `inventory.document.approve`; khác người lập; bắt buộc lý do |
| B3a-04 | `draft` | Huỷ phiếu (`cancel`) | `cancelled` | CEO, Kho | quyền `inventory.receipt.create` |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| B3a-01q | `draft` | Admin, Sale gọi `submit` | 403 `forbidden` |
| B3a-01g | `draft` | Gửi duyệt khi vi phạm điều kiện | 409 `empty_document` |
| B3a-02q | `pending` | Admin, Sale, Kho gọi `approve` | 403 `forbidden` |
| B3a-02p | `pending` | Người lập (không phải CEO, công ty nhiều người) tự làm "Duyệt và ghi sổ" | 409 `second_person_required` |
| B3a-02s | `pending` | CEO tự soạn rồi tự làm "Duyệt và ghi sổ" | Được, `posted`, ghi `selfApproved` |
| B3a-03q | `pending` | Admin, Sale, Kho gọi `reject` | 403 `forbidden` |
| B3a-03p | `pending` | Người lập (không phải CEO, công ty nhiều người) tự làm "Từ chối" | 409 `second_person_required` |
| B3a-03s | `pending` | CEO tự soạn rồi tự làm "Từ chối" | Được, `rejected`, ghi `selfApproved` |
| B3a-03r | `pending` | Từ chối không ghi lý do | 422 `reason_required` |
| B3a-04q | `draft` | Admin, Sale gọi `cancel` | 403 `forbidden` |
| B3a-X01 | `draft` | Gọi `approve`, `reject` | 409 `invalid_transition`, trạng thái không đổi |
| B3a-X02 | `pending` | Gọi `submit`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| B3a-X03 | `posted` (cuối) | Gọi `submit`, `approve`, `reject`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| B3a-X04 | `rejected` (cuối) | Gọi `submit`, `approve`, `reject`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| B3a-X05 | `cancelled` (cuối) | Gọi `submit`, `approve`, `reject`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |

## B3b

**Phiếu kiểm hàng về.** Sơ đồ `so-do-vong-doi/phieu-kho.html`: 3 trạng thái, 4 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| B3b-01 | `draft` | Ghi sổ (`post`) | `posted` | CEO, Kho | quyền `inventory.receipt.create`; điều kiện: `shortage_needs_review` |
| B3b-02 | `draft` | Gửi duyệt phần thiếu (`submit`) | `pending` | CEO, Kho | quyền `inventory.receipt.create`; điều kiện: `no_shortage` |
| B3b-03 | `pending` | Duyệt và ghi sổ (`approve`) | `posted` | CEO, Kho | quyền `inventory.receipt.create`; khác người lập |
| B3b-04 | `pending` | Yêu cầu kiểm lại (`reject`) | `draft` | CEO, Kho | quyền `inventory.receipt.create`; khác người lập; bắt buộc lý do |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| B3b-01q | `draft` | Admin, Sale gọi `post` | 403 `forbidden` |
| B3b-01g | `draft` | Ghi sổ khi vi phạm điều kiện | 409 `shortage_needs_review` |
| B3b-02q | `draft` | Admin, Sale gọi `submit` | 403 `forbidden` |
| B3b-02g | `draft` | Gửi duyệt phần thiếu khi vi phạm điều kiện | 409 `no_shortage` |
| B3b-03q | `pending` | Admin, Sale gọi `approve` | 403 `forbidden` |
| B3b-03p | `pending` | Người lập (không phải CEO, công ty nhiều người) tự làm "Duyệt và ghi sổ" | 409 `second_person_required` |
| B3b-03s | `pending` | CEO tự soạn rồi tự làm "Duyệt và ghi sổ" | Được, `posted`, ghi `selfApproved` |
| B3b-04q | `pending` | Admin, Sale gọi `reject` | 403 `forbidden` |
| B3b-04p | `pending` | Người lập (không phải CEO, công ty nhiều người) tự làm "Yêu cầu kiểm lại" | 409 `second_person_required` |
| B3b-04s | `pending` | CEO tự soạn rồi tự làm "Yêu cầu kiểm lại" | Được, `draft`, ghi `selfApproved` |
| B3b-04r | `pending` | Yêu cầu kiểm lại không ghi lý do | 422 `reason_required` |
| B3b-X01 | `draft` | Gọi `approve`, `reject` | 409 `invalid_transition`, trạng thái không đổi |
| B3b-X02 | `posted` (cuối) | Gọi `post`, `submit`, `approve`, `reject` | 409 `invalid_transition`, trạng thái không đổi |
| B3b-X03 | `pending` | Gọi `post`, `submit` | 409 `invalid_transition`, trạng thái không đổi |

## B4

**Phiếu trả NCC.** Sơ đồ `so-do-vong-doi/phieu-tra-ncc.html`: 7 trạng thái, 7 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| B4-01 | `draft` | Gửi duyệt (`submit`) | `pending_approval` | CEO, Kho | quyền `purchasing.return.manage`; điều kiện: `empty_document`, `supplier_required` |
| B4-02 | `pending_approval` | Trả về (`send_back`) | `draft` | CEO | quyền `purchasing.request.approve`; bắt buộc lý do |
| B4-03 | `pending_approval` | Duyệt và gửi (`approve_send`) | `sent` | CEO | quyền `purchasing.request.approve` |
| B4-04 | `sent` | Nhà cung cấp hoàn tiền (`record_refund`) | `refunded` | CEO, Kho | quyền `purchasing.return.manage`; khác người lập |
| B4-05 | `sent` | Nhà cung cấp bù hàng (`record_replaced`) | `replaced` | CEO, Kho | quyền `purchasing.return.manage`; khác người lập |
| B4-06 | `sent` | Nhà cung cấp không nhận (`record_rejected`) | `returned_to_us` | CEO, Kho | quyền `purchasing.return.manage`; khác người lập |
| B4-07 | `draft` | Huỷ phiếu (`cancel`) | `cancelled` | CEO | quyền `purchasing.request.approve`; bắt buộc lý do |
| B4-08 | `pending_approval` | Huỷ phiếu (`cancel`) | `cancelled` | CEO | quyền `purchasing.request.approve`; bắt buộc lý do |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| B4-01q | `draft` | Admin, Sale gọi `submit` | 403 `forbidden` |
| B4-01g | `draft` | Gửi duyệt khi vi phạm điều kiện | 409 `empty_document` |
| B4-01g | `draft` | Gửi duyệt khi vi phạm điều kiện | 409 `supplier_required` |
| B4-02q | `pending_approval` | Admin, Sale, Kho gọi `send_back` | 403 `forbidden` |
| B4-02r | `pending_approval` | Trả về không ghi lý do | 422 `reason_required` |
| B4-03q | `pending_approval` | Admin, Sale, Kho gọi `approve_send` | 403 `forbidden` |
| B4-04q | `sent` | Admin, Sale gọi `record_refund` | 403 `forbidden` |
| B4-04p | `sent` | Người lập (không phải CEO, công ty nhiều người) tự làm "Nhà cung cấp hoàn tiền" | 409 `second_person_required` |
| B4-04s | `sent` | CEO tự soạn rồi tự làm "Nhà cung cấp hoàn tiền" | Được, `refunded`, ghi `selfApproved` |
| B4-05q | `sent` | Admin, Sale gọi `record_replaced` | 403 `forbidden` |
| B4-05p | `sent` | Người lập (không phải CEO, công ty nhiều người) tự làm "Nhà cung cấp bù hàng" | 409 `second_person_required` |
| B4-05s | `sent` | CEO tự soạn rồi tự làm "Nhà cung cấp bù hàng" | Được, `replaced`, ghi `selfApproved` |
| B4-06q | `sent` | Admin, Sale gọi `record_rejected` | 403 `forbidden` |
| B4-06p | `sent` | Người lập (không phải CEO, công ty nhiều người) tự làm "Nhà cung cấp không nhận" | 409 `second_person_required` |
| B4-06s | `sent` | CEO tự soạn rồi tự làm "Nhà cung cấp không nhận" | Được, `returned_to_us`, ghi `selfApproved` |
| B4-07q | `draft` | Admin, Sale, Kho gọi `cancel` | 403 `forbidden` |
| B4-07r | `draft` | Huỷ phiếu không ghi lý do | 422 `reason_required` |
| B4-08q | `pending_approval` | Admin, Sale, Kho gọi `cancel` | 403 `forbidden` |
| B4-08r | `pending_approval` | Huỷ phiếu không ghi lý do | 422 `reason_required` |
| B4-X01 | `draft` | Gọi `send_back`, `approve_send`, `record_refund`, `record_replaced`, `record_rejected` | 409 `invalid_transition`, trạng thái không đổi |
| B4-X02 | `pending_approval` | Gọi `submit`, `record_refund`, `record_replaced`, `record_rejected` | 409 `invalid_transition`, trạng thái không đổi |
| B4-X03 | `sent` | Gọi `submit`, `send_back`, `approve_send`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| B4-X04 | `refunded` (cuối) | Gọi `submit`, `send_back`, `approve_send`, `record_refund`, `record_replaced`, `record_rejected`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| B4-X05 | `replaced` (cuối) | Gọi `submit`, `send_back`, `approve_send`, `record_refund`, `record_replaced`, `record_rejected`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| B4-X06 | `returned_to_us` (cuối) | Gọi `submit`, `send_back`, `approve_send`, `record_refund`, `record_replaced`, `record_rejected`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |
| B4-X07 | `cancelled` (cuối) | Gọi `submit`, `send_back`, `approve_send`, `record_refund`, `record_replaced`, `record_rejected`, `cancel` | 409 `invalid_transition`, trạng thái không đổi |

## C1

**Gian hàng.** Sơ đồ `so-do-vong-doi/gian-hang.html`: 4 trạng thái, 5 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| C1-01 | `connecting` | Hoàn tất thiết lập (`finish_setup`) | `active` | CEO, Admin | quyền `channel.shop.connect` |
| C1-02 | `connecting` | Mất uỷ quyền (`lose_auth`) | `needs_reauth` | Hệ thống / sàn | — |
| C1-03 | `active` | Mất uỷ quyền (`lose_auth`) | `needs_reauth` | Hệ thống / sàn | — |
| C1-04 | `needs_reauth` | Kết nối lại (`reconnect`) | `active` | CEO, Admin | quyền `channel.shop.connect` |
| C1-05 | `disconnected` | Kết nối lại (`reconnect`) | `active` | CEO, Admin | quyền `channel.shop.connect` |
| C1-06 | `connecting` | Ngắt kết nối (`disconnect`) | `disconnected` | CEO, Admin | quyền `channel.shop.disconnect` |
| C1-07 | `active` | Ngắt kết nối (`disconnect`) | `disconnected` | CEO, Admin | quyền `channel.shop.disconnect` |
| C1-08 | `needs_reauth` | Ngắt kết nối (`disconnect`) | `disconnected` | CEO, Admin | quyền `channel.shop.disconnect` |
| C1-09 | `needs_reauth` | Tiếp tục thiết lập (`resume_setup`) | `connecting` | CEO, Admin | quyền `channel.shop.connect` |
| C1-10 | `disconnected` | Tiếp tục thiết lập (`resume_setup`) | `connecting` | CEO, Admin | quyền `channel.shop.connect` |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| C1-01q | `connecting` | Sale, Kho gọi `finish_setup` | 403 `forbidden` |
| C1-02x | `connecting` | Người dùng gọi `lose_auth` (bước của hệ thống) | 409 `invalid_transition` |
| C1-03x | `active` | Người dùng gọi `lose_auth` (bước của hệ thống) | 409 `invalid_transition` |
| C1-04q | `needs_reauth` | Sale, Kho gọi `reconnect` | 403 `forbidden` |
| C1-05q | `disconnected` | Sale, Kho gọi `reconnect` | 403 `forbidden` |
| C1-06q | `connecting` | Sale, Kho gọi `disconnect` | 403 `forbidden` |
| C1-07q | `active` | Sale, Kho gọi `disconnect` | 403 `forbidden` |
| C1-08q | `needs_reauth` | Sale, Kho gọi `disconnect` | 403 `forbidden` |
| C1-09q | `needs_reauth` | Sale, Kho gọi `resume_setup` | 403 `forbidden` |
| C1-10q | `disconnected` | Sale, Kho gọi `resume_setup` | 403 `forbidden` |
| C1-X01 | `connecting` | Gọi `reconnect`, `resume_setup` | 409 `invalid_transition`, trạng thái không đổi |
| C1-X02 | `active` | Gọi `finish_setup`, `reconnect`, `resume_setup` | 409 `invalid_transition`, trạng thái không đổi |
| C1-X03 | `needs_reauth` | Gọi `finish_setup`, `lose_auth` | 409 `invalid_transition`, trạng thái không đổi |
| C1-X04 | `disconnected` | Gọi `finish_setup`, `lose_auth`, `disconnect` | 409 `invalid_transition`, trạng thái không đổi |

## C2

**Listing.** Sơ đồ `so-do-vong-doi/listing.html`: 9 trạng thái, 14 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| C2-01 | `not_listed` | Đẩy lên sàn (`push`) | `pushing` | CEO, Admin | quyền `channel.listing.manage` |
| C2-02 | `push_failed` | Đẩy lên sàn (`push`) | `pushing` | CEO, Admin | quyền `channel.listing.manage` |
| C2-03 | `rejected` | Đẩy lên sàn (`push`) | `pushing` | CEO, Admin | quyền `channel.listing.manage` |
| C2-04 | `platform_hold` | Đẩy lên sàn (`push`) | `pushing` | CEO, Admin | quyền `channel.listing.manage` |
| C2-05 | `pushing` | Sàn nhận, bán ngay (`go_live`) | `live` | Hệ thống / sàn | — |
| C2-06 | `pushing` | Sàn nhận, chờ duyệt (`send_review`) | `under_review` | Hệ thống / sàn | — |
| C2-07 | `pushing` | Lỗi đẩy (`fail`) | `push_failed` | Hệ thống / sàn | — |
| C2-08 | `under_review` | Sàn duyệt (`approve`) | `live` | Hệ thống / sàn | — |
| C2-09 | `under_review` | Sàn từ chối (`reject`) | `rejected` | Hệ thống / sàn | — |
| C2-10 | `live` | Sàn khoá (`hold`) | `platform_hold` | Hệ thống / sàn | — |
| C2-11 | `hidden` | Sàn khoá (`hold`) | `platform_hold` | Hệ thống / sàn | — |
| C2-12 | `platform_hold` | Sàn gỡ khoá (`release`) | `live` | Hệ thống / sàn | — |
| C2-13 | `live` | Ẩn (`hide`) | `hidden` | Hệ thống / sàn | — |
| C2-14 | `hidden` | Hiện lại (`unhide`) | `live` | Hệ thống / sàn | — |
| C2-15 | `live` | Sàn đổi ngoài app (`outside_hold`) | `hidden` | Hệ thống / sàn | — |
| C2-16 | `hidden` | CEO quyết thay đổi ngoài app (`outside_resolve`) | `live` | CEO, Admin | quyền `channel.listing.manage` |
| C2-17 | `live` | Gỡ khỏi sàn (`delist`) | `delisted` | CEO, Admin | quyền `channel.listing.manage` |
| C2-18 | `hidden` | Gỡ khỏi sàn (`delist`) | `delisted` | CEO, Admin | quyền `channel.listing.manage` |
| C2-19 | `under_review` | Gỡ khỏi sàn (`delist`) | `delisted` | CEO, Admin | quyền `channel.listing.manage` |
| C2-20 | `platform_hold` | Gỡ khỏi sàn (`delist`) | `delisted` | CEO, Admin | quyền `channel.listing.manage` |
| C2-21 | `rejected` | Gỡ khỏi sàn (`delist`) | `delisted` | CEO, Admin | quyền `channel.listing.manage` |
| C2-22 | `push_failed` | Gỡ khỏi sàn (`delist`) | `delisted` | CEO, Admin | quyền `channel.listing.manage` |
| C2-23 | `live` | Sàn duyệt lại nội dung (`request_review`) | `under_review` | Hệ thống / sàn | — |
| C2-24 | `live` | Sửa nội dung (`update_content`), sàn vẫn bán bản cũ | `live`, `pendingRevision.status = 'auditing'` | CEO, Admin | quyền `channel.listing.manage`; lịch sử `live → live` `update_content` |
| C2-25 | `live` | Sửa nội dung (`update_content`), sàn trả `PENDING` | `under_review`, không có `pendingRevision` | CEO, Admin rồi Hệ thống / sàn | lịch sử `update_content` rồi `request_review` |
| C2-26 | `live`, bản sửa `auditing` | Đồng bộ thấy sàn qua duyệt, hoặc sàn báo không còn bản đang duyệt | `live`, `pendingRevision = null` | Hệ thống / sàn | — |
| C2-27 | `live`, bản sửa `auditing` | Đồng bộ thấy sàn trượt | `live`, `pendingRevision.status = 'failed'` kèm `rejectReason` | Hệ thống / sàn | sàn không nêu lý do thì câu mặc định như `reject` |
| C2-28 | `live`, bản sửa `auditing` hoặc `failed` | Sửa lại nội dung (`update_content`) | `live`, `pendingRevision.status = 'auditing'`, `at` mới, `rejectReason` null | CEO, Admin | quyền `channel.listing.manage` |
| C2-29 | `live`, bản sửa `auditing` | Ẩn (`hide`) hoặc sàn khoá (`hold`) | `hidden` hoặc `platform_hold`, giữ `pendingRevision` | Hệ thống / sàn | — |
| C2-30 | `live`, `hidden` hoặc `platform_hold`, bản sửa `auditing` | Gỡ khỏi sàn (`delist`: tay, sàn xoá, ngắt gian hàng) | `delisted`, `pendingRevision = null` | CEO, Admin / Hệ thống | ba cột bản sửa null |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| C2-01q | `not_listed` | Sale, Kho gọi `push` | 403 `forbidden` |
| C2-02q | `push_failed` | Sale, Kho gọi `push` | 403 `forbidden` |
| C2-03q | `rejected` | Sale, Kho gọi `push` | 403 `forbidden` |
| C2-04q | `platform_hold` | Sale, Kho gọi `push` | 403 `forbidden` |
| C2-05x | `pushing` | Người dùng gọi `go_live` (bước của hệ thống) | 409 `invalid_transition` |
| C2-06x | `pushing` | Người dùng gọi `send_review` (bước của hệ thống) | 409 `invalid_transition` |
| C2-07x | `pushing` | Người dùng gọi `fail` (bước của hệ thống) | 409 `invalid_transition` |
| C2-08x | `under_review` | Người dùng gọi `approve` (bước của hệ thống) | 409 `invalid_transition` |
| C2-09x | `under_review` | Người dùng gọi `reject` (bước của hệ thống) | 409 `invalid_transition` |
| C2-10x | `live` | Người dùng gọi `hold` (bước của hệ thống) | 409 `invalid_transition` |
| C2-11x | `hidden` | Người dùng gọi `hold` (bước của hệ thống) | 409 `invalid_transition` |
| C2-12x | `platform_hold` | Người dùng gọi `release` (bước của hệ thống) | 409 `invalid_transition` |
| C2-13x | `live` | Người dùng gọi `hide` (bước của hệ thống) | 409 `invalid_transition` |
| C2-14x | `hidden` | Người dùng gọi `unhide` (bước của hệ thống) | 409 `invalid_transition` |
| C2-15x | `live` | Người dùng gọi `outside_hold` (bước của hệ thống) | 409 `invalid_transition` |
| C2-16q | `hidden` | Sale, Kho gọi `outside_resolve` | 403 `forbidden` |
| C2-17q | `live` | Sale, Kho gọi `delist` | 403 `forbidden` |
| C2-18q | `hidden` | Sale, Kho gọi `delist` | 403 `forbidden` |
| C2-19q | `under_review` | Sale, Kho gọi `delist` | 403 `forbidden` |
| C2-20q | `platform_hold` | Sale, Kho gọi `delist` | 403 `forbidden` |
| C2-21q | `rejected` | Sale, Kho gọi `delist` | 403 `forbidden` |
| C2-22q | `push_failed` | Sale, Kho gọi `delist` | 403 `forbidden` |
| C2-23x | `live` | Người dùng gọi `request_review` (bước của hệ thống) | 409 `invalid_transition` |
| C2-24q | `live` | Sale, Kho gọi `update_content` | 403 `forbidden` |
| C2-24g | `live` | Gọi `update_content` khi vi phạm điều kiện: listing không gắn sản phẩm Commerio; sản phẩm trên sàn có nhiều SKU | 409 `listing_unmanaged`; 409 `shared_remote_product`; listing không đổi |
| C2-X01 | `not_listed` | Gọi `go_live`, `send_review`, `fail`, `approve`, `reject`, `hold`, `release`, `hide`, `unhide`, `outside_hold`, `outside_resolve`, `delist`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X02 | `push_failed` | Gọi `go_live`, `send_review`, `fail`, `approve`, `reject`, `hold`, `release`, `hide`, `unhide`, `outside_hold`, `outside_resolve`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X03 | `rejected` | Gọi `go_live`, `send_review`, `fail`, `approve`, `reject`, `hold`, `release`, `hide`, `unhide`, `outside_hold`, `outside_resolve`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X04 | `platform_hold` | Gọi `go_live`, `send_review`, `fail`, `approve`, `reject`, `hold`, `hide`, `unhide`, `outside_hold`, `outside_resolve`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X05 | `pushing` | Gọi `push`, `approve`, `reject`, `hold`, `release`, `hide`, `unhide`, `outside_hold`, `outside_resolve`, `delist`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X06 | `live` | Gọi `push`, `go_live`, `send_review`, `fail`, `approve`, `reject`, `release`, `unhide`, `outside_resolve` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X07 | `under_review` | Gọi `push`, `go_live`, `send_review`, `fail`, `hold`, `release`, `hide`, `unhide`, `outside_hold`, `outside_resolve`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X08 | `hidden` | Gọi `push`, `go_live`, `send_review`, `fail`, `approve`, `reject`, `release`, `hide`, `outside_hold`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |
| C2-X09 | `delisted` (cuối) | Gọi `push`, `go_live`, `send_review`, `fail`, `approve`, `reject`, `hold`, `release`, `hide`, `unhide`, `outside_hold`, `outside_resolve`, `delist`, `request_review`, `update_content` | 409 `invalid_transition`, trạng thái không đổi |

C2-24 đến C2-30, C2-24q, C2-24g và `update_content` trong các dòng `C2-X` thêm tay theo commerio-backend#293 (bản sửa nội dung, `21-hop-dong-api-fe-be.md` mục 18.3), chưa có trong bảng chuyển của FE. Sinh lại file thì giữ các dòng này.

## D1

**Đơn bán.** Sơ đồ `so-do-vong-doi/don-ban-full.html`: 4 trạng thái, 7 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| D1-01 | `unpaid` | Xác nhận đơn (`confirm`) | `processing` | CEO, Admin, Sale | quyền `sales.order.create`; điều kiện: `marketplace`, `not_allowed_for_source`, `cod`, `payment_required` |
| D1-02 | `unpaid` | Đã trả (`pay`) | `processing` | Hệ thống / sàn | — |
| D1-03 | `processing` | Hoàn tất (`complete`) | `completed` | Hệ thống / sàn | điều kiện: `all_packages_cancelled` |
| D1-04 | `unpaid` | Huỷ đơn (`cancel`) | `cancelled` | CEO, Admin, Sale | quyền `sales.order.cancel`; bắt buộc lý do; điều kiện: `marketplace`, `not_allowed_for_source`, `already_handed_over` |
| D1-05 | `processing` | Huỷ đơn (`cancel`) | `cancelled` | CEO, Admin, Sale | quyền `sales.order.cancel`; bắt buộc lý do; điều kiện: `marketplace`, `not_allowed_for_source`, `already_handed_over` |
| D1-06 | `unpaid` | Sàn huỷ (`platform_cancel`) | `cancelled` | Hệ thống / sàn | — |
| D1-07 | `processing` | Sàn huỷ (`platform_cancel`) | `cancelled` | Hệ thống / sàn | — |
| D1-08 | `unpaid` | Huỷ đơn sàn (`cancel_on_platform`) | `cancelled` | CEO, Admin, Sale | quyền `sales.order.cancel`; điều kiện: `marketplace`, `not_allowed_for_source`, `already_handed_over` |
| D1-09 | `processing` | Huỷ đơn sàn (`cancel_on_platform`) | `cancelled` | CEO, Admin, Sale | quyền `sales.order.cancel`; điều kiện: `marketplace`, `not_allowed_for_source`, `already_handed_over` |
| D1-10 | `processing` | Mọi kiện đã huỷ (`auto_cancel`) | `cancelled` | Hệ thống / sàn | điều kiện: `packages_not_cancelled` |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| D1-01q | `unpaid` | Kho gọi `confirm` | 403 `forbidden` |
| D1-01g | `unpaid` | Xác nhận đơn khi vi phạm điều kiện | 409 `marketplace` |
| D1-01g | `unpaid` | Xác nhận đơn khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D1-01g | `unpaid` | Xác nhận đơn khi vi phạm điều kiện | 409 `cod` |
| D1-01g | `unpaid` | Xác nhận đơn khi vi phạm điều kiện | 409 `payment_required` |
| D1-02x | `unpaid` | Người dùng gọi `pay` (bước của hệ thống) | 409 `invalid_transition` |
| D1-03x | `processing` | Người dùng gọi `complete` (bước của hệ thống) | 409 `invalid_transition` |
| D1-04q | `unpaid` | Kho gọi `cancel` | 403 `forbidden` |
| D1-04r | `unpaid` | Huỷ đơn không ghi lý do | 422 `reason_required` |
| D1-04g | `unpaid` | Huỷ đơn khi vi phạm điều kiện | 409 `marketplace` |
| D1-04g | `unpaid` | Huỷ đơn khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D1-04g | `unpaid` | Huỷ đơn khi vi phạm điều kiện | 409 `already_handed_over` |
| D1-05q | `processing` | Kho gọi `cancel` | 403 `forbidden` |
| D1-05r | `processing` | Huỷ đơn không ghi lý do | 422 `reason_required` |
| D1-05g | `processing` | Huỷ đơn khi vi phạm điều kiện | 409 `marketplace` |
| D1-05g | `processing` | Huỷ đơn khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D1-05g | `processing` | Huỷ đơn khi vi phạm điều kiện | 409 `already_handed_over` |
| D1-06x | `unpaid` | Người dùng gọi `platform_cancel` (bước của hệ thống) | 409 `invalid_transition` |
| D1-07x | `processing` | Người dùng gọi `platform_cancel` (bước của hệ thống) | 409 `invalid_transition` |
| D1-08q | `unpaid` | Kho gọi `cancel_on_platform` | 403 `forbidden` |
| D1-08g | `unpaid` | Huỷ đơn sàn khi vi phạm điều kiện | 409 `marketplace` |
| D1-08g | `unpaid` | Huỷ đơn sàn khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D1-08g | `unpaid` | Huỷ đơn sàn khi vi phạm điều kiện | 409 `already_handed_over` |
| D1-09q | `processing` | Kho gọi `cancel_on_platform` | 403 `forbidden` |
| D1-09g | `processing` | Huỷ đơn sàn khi vi phạm điều kiện | 409 `marketplace` |
| D1-09g | `processing` | Huỷ đơn sàn khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D1-09g | `processing` | Huỷ đơn sàn khi vi phạm điều kiện | 409 `already_handed_over` |
| D1-10x | `processing` | Người dùng gọi `auto_cancel` (bước của hệ thống) | 409 `invalid_transition` |
| D1-X01 | `unpaid` | Gọi `complete`, `auto_cancel` | 409 `invalid_transition`, trạng thái không đổi |
| D1-X02 | `processing` | Gọi `confirm`, `pay` | 409 `invalid_transition`, trạng thái không đổi |
| D1-X03 | `completed` (cuối) | Gọi `confirm`, `pay`, `complete`, `cancel`, `platform_cancel`, `cancel_on_platform`, `auto_cancel` | 409 `invalid_transition`, trạng thái không đổi |
| D1-X04 | `cancelled` (cuối) | Gọi `confirm`, `pay`, `complete`, `cancel`, `platform_cancel`, `cancel_on_platform`, `auto_cancel` | 409 `invalid_transition`, trạng thái không đổi |

**Ca API không gắn mũi tên**

| Mã ca | Cho | Kết quả đúng | Căn cứ |
|---|---|---|---|
| D1-R | Đơn `processing`, mọi kiện không huỷ `returned` hoặc `lost`, không còn yêu cầu trả mở | Việc hoàn tất chạy: `completed` ngay, không chờ hạn trả; `outcome = none`, `returnWindowEndsAt` null | US-DH-16 dòng 1b |
| D1-W | Đơn `processing`, mọi kiện dừng, đã qua hạn trả mà còn yêu cầu trả `requested` | Việc hoàn tất chạy: đơn chưa hoàn tất; chi tiết đơn `completionBlocker = return_requested` | US-DH-16 dòng 2 |

## D2

**Kiện hàng.** Sơ đồ `so-do-vong-doi/kien-full.html`: 12 trạng thái, 22 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| D2-01 | `backordered` | Giữ đủ hàng (`hold`) | `reserved` | Hệ thống / sàn | — |
| D2-02 | `reserved` | Bị lấy lại hàng (`reclaim`) | `backordered` | Hệ thống / sàn | — |
| D2-03 | `reserved` | Đóng gói (`pack`) | `packed` | CEO, Kho | quyền `fulfillment.order.process`; điều kiện: `processing`, `order_not_processing` |
| D2-04 | `packed` | Báo sàn sẵn sàng (`mark_ready`) | `awaiting_pickup` | CEO, Kho | quyền `fulfillment.order.process`; điều kiện: `self_delivery` |
| D2-05 | `awaiting_pickup` | Bàn giao (`hand_over`) | `in_transit` | CEO, Kho | quyền `fulfillment.order.process` |
| D2-06 | `in_transit` | Đảo bàn giao (`undo_handover`) | `awaiting_pickup` | CEO | quyền `fulfillment.handover.revert`; bắt buộc lý do; điều kiện: `handover_confirmed_by_platform` |
| D2-07 | `packed` | Mở kiện (`open`) | `reserved` | CEO, Kho | quyền `fulfillment.order.process` |
| D2-08 | `awaiting_pickup` | Mở kiện (`open`) | `reserved` | CEO, Kho | quyền `fulfillment.order.process` |
| D2-09 | `packed` | Mở kiện, huỷ (`open_cancel`) | `cancelled` | CEO, Kho | quyền `fulfillment.order.process` |
| D2-10 | `awaiting_pickup` | Mở kiện, huỷ (`open_cancel`) | `cancelled` | CEO, Kho | quyền `fulfillment.order.process` |
| D2-11 | `backordered` | Huỷ kiện (`cancel`) | `cancelled` | Hệ thống / sàn | — |
| D2-12 | `reserved` | Huỷ kiện (`cancel`) | `cancelled` | Hệ thống / sàn | — |
| D2-13 | `packed` | Tự giao (`self_deliver`) | `self_delivering` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `carrier_delivery` |
| D2-14 | `in_transit` | Đã giao (`deliver`) | `delivered` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-15 | `self_delivering` | Đã giao (`deliver`) | `delivered` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-16 | `delivery_failed` | Đã giao (`deliver`) | `delivered` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-17 | `in_transit` | Giao thất bại (`fail`) | `delivery_failed` | CEO, Kho | quyền `fulfillment.delivery.update`; bắt buộc lý do; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-18 | `self_delivering` | Giao thất bại (`fail`) | `delivery_failed` | CEO, Kho | quyền `fulfillment.delivery.update`; bắt buộc lý do; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-19 | `delivery_failed` | Giao lại (`redeliver`) | `in_transit` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `self_delivery` |
| D2-20 | `delivery_failed` | Giao lại (`redeliver_self`) | `self_delivering` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `carrier_delivery` |
| D2-21 | `in_transit` | Hoàn về (`return`) | `returning` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-22 | `delivery_failed` | Hoàn về (`return`) | `returning` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-23 | `self_delivering` | Hoàn về (`return`) | `returning` | CEO, Kho | quyền `fulfillment.delivery.update`; điều kiện: `marketplace`, `not_allowed_for_source` |
| D2-24 | `returning` | Quét nhận hàng hoàn (`receive_return`) | `returned` | CEO, Kho | quyền `fulfillment.order.process` |
| D2-25 | `awaiting_pickup` | Xác nhận thất lạc (`lose`) | `lost` | CEO, Kho | quyền `fulfillment.order.process`; khác người lập; bắt buộc lý do |
| D2-26 | `in_transit` | Xác nhận thất lạc (`lose`) | `lost` | CEO, Kho | quyền `fulfillment.order.process`; khác người lập; bắt buộc lý do |
| D2-27 | `delivery_failed` | Xác nhận thất lạc (`lose`) | `lost` | CEO, Kho | quyền `fulfillment.order.process`; khác người lập; bắt buộc lý do |
| D2-28 | `returning` | Xác nhận thất lạc (`lose`) | `lost` | CEO, Kho | quyền `fulfillment.order.process`; khác người lập; bắt buộc lý do |
| D2-29 | `self_delivering` | Xác nhận thất lạc (`lose`) | `lost` | CEO, Kho | quyền `fulfillment.order.process`; khác người lập; bắt buộc lý do |
| D2-30 | `lost` | Tìm thấy (`found`) | `returned` | CEO, Kho | quyền `fulfillment.order.process` |
| D2-31 | `backordered` | Sàn báo đã lấy (`forced_handover`) | `in_transit` | Hệ thống / sàn | — |
| D2-32 | `packed` | Dỡ kiện không thấy (`lose_on_unload`) | `lost` | CEO, Kho | quyền `fulfillment.order.process`; khác người lập; bắt buộc lý do |
| D2-33 | `lost` | Sàn báo đang giao (`platform_in_transit`) | `in_transit` | Hệ thống / sàn | điều kiện: `status_from_platform` |
| D2-34 | `returning` | Sàn báo đang giao (`platform_in_transit`) | `in_transit` | Hệ thống / sàn | điều kiện: `status_from_platform` |
| D2-35 | `lost` | Sàn báo đã giao (`platform_deliver`) | `delivered` | Hệ thống / sàn | điều kiện: `status_from_platform` |
| D2-36 | `returning` | Sàn báo đã giao (`platform_deliver`) | `delivered` | Hệ thống / sàn | điều kiện: `status_from_platform` |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| D2-01x | `backordered` | Người dùng gọi `hold` (bước của hệ thống) | 409 `invalid_transition` |
| D2-02x | `reserved` | Người dùng gọi `reclaim` (bước của hệ thống) | 409 `invalid_transition` |
| D2-03q | `reserved` | Admin, Sale gọi `pack` | 403 `forbidden` |
| D2-03g | `reserved` | Đóng gói khi vi phạm điều kiện | 409 `processing` |
| D2-03g | `reserved` | Đóng gói khi vi phạm điều kiện | 409 `order_not_processing` |
| D2-04q | `packed` | Admin, Sale gọi `mark_ready` | 403 `forbidden` |
| D2-04g | `packed` | Báo sàn sẵn sàng khi vi phạm điều kiện | 409 `self_delivery` |
| D2-05q | `awaiting_pickup` | Admin, Sale gọi `hand_over` | 403 `forbidden` |
| D2-06q | `in_transit` | Admin, Sale, Kho gọi `undo_handover` | 403 `forbidden` |
| D2-06r | `in_transit` | Đảo bàn giao không ghi lý do | 422 `reason_required` |
| D2-06g | `in_transit` | Đảo bàn giao khi vi phạm điều kiện | 409 `handover_confirmed_by_platform` |
| D2-07q | `packed` | Admin, Sale gọi `open` | 403 `forbidden` |
| D2-08q | `awaiting_pickup` | Admin, Sale gọi `open` | 403 `forbidden` |
| D2-09q | `packed` | Admin, Sale gọi `open_cancel` | 403 `forbidden` |
| D2-10q | `awaiting_pickup` | Admin, Sale gọi `open_cancel` | 403 `forbidden` |
| D2-11x | `backordered` | Người dùng gọi `cancel` (bước của hệ thống) | 409 `invalid_transition` |
| D2-12x | `reserved` | Người dùng gọi `cancel` (bước của hệ thống) | 409 `invalid_transition` |
| D2-13q | `packed` | Admin, Sale gọi `self_deliver` | 403 `forbidden` |
| D2-13g | `packed` | Tự giao khi vi phạm điều kiện | 409 `carrier_delivery` |
| D2-14q | `in_transit` | Admin, Sale gọi `deliver` | 403 `forbidden` |
| D2-14g | `in_transit` | Đã giao khi vi phạm điều kiện | 409 `marketplace` |
| D2-14g | `in_transit` | Đã giao khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-15q | `self_delivering` | Admin, Sale gọi `deliver` | 403 `forbidden` |
| D2-15g | `self_delivering` | Đã giao khi vi phạm điều kiện | 409 `marketplace` |
| D2-15g | `self_delivering` | Đã giao khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-16q | `delivery_failed` | Admin, Sale gọi `deliver` | 403 `forbidden` |
| D2-16g | `delivery_failed` | Đã giao khi vi phạm điều kiện | 409 `marketplace` |
| D2-16g | `delivery_failed` | Đã giao khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-17q | `in_transit` | Admin, Sale gọi `fail` | 403 `forbidden` |
| D2-17r | `in_transit` | Giao thất bại không ghi lý do | 422 `reason_required` |
| D2-17g | `in_transit` | Giao thất bại khi vi phạm điều kiện | 409 `marketplace` |
| D2-17g | `in_transit` | Giao thất bại khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-18q | `self_delivering` | Admin, Sale gọi `fail` | 403 `forbidden` |
| D2-18r | `self_delivering` | Giao thất bại không ghi lý do | 422 `reason_required` |
| D2-18g | `self_delivering` | Giao thất bại khi vi phạm điều kiện | 409 `marketplace` |
| D2-18g | `self_delivering` | Giao thất bại khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-19q | `delivery_failed` | Admin, Sale gọi `redeliver` | 403 `forbidden` |
| D2-19g | `delivery_failed` | Giao lại khi vi phạm điều kiện | 409 `self_delivery` |
| D2-20q | `delivery_failed` | Admin, Sale gọi `redeliver_self` | 403 `forbidden` |
| D2-20g | `delivery_failed` | Giao lại khi vi phạm điều kiện | 409 `carrier_delivery` |
| D2-21q | `in_transit` | Admin, Sale gọi `return` | 403 `forbidden` |
| D2-21g | `in_transit` | Hoàn về khi vi phạm điều kiện | 409 `marketplace` |
| D2-21g | `in_transit` | Hoàn về khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-22q | `delivery_failed` | Admin, Sale gọi `return` | 403 `forbidden` |
| D2-22g | `delivery_failed` | Hoàn về khi vi phạm điều kiện | 409 `marketplace` |
| D2-22g | `delivery_failed` | Hoàn về khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-23q | `self_delivering` | Admin, Sale gọi `return` | 403 `forbidden` |
| D2-23g | `self_delivering` | Hoàn về khi vi phạm điều kiện | 409 `marketplace` |
| D2-23g | `self_delivering` | Hoàn về khi vi phạm điều kiện | 409 `not_allowed_for_source` |
| D2-24q | `returning` | Admin, Sale gọi `receive_return` | 403 `forbidden` |
| D2-25q | `awaiting_pickup` | Admin, Sale gọi `lose` | 403 `forbidden` |
| D2-25p | `awaiting_pickup` | Người lập (không phải CEO, công ty nhiều người) tự làm "Xác nhận thất lạc" | 409 `second_person_required` |
| D2-25s | `awaiting_pickup` | CEO tự soạn rồi tự làm "Xác nhận thất lạc" | Được, `lost`, ghi `selfApproved` |
| D2-25r | `awaiting_pickup` | Xác nhận thất lạc không ghi lý do | 422 `reason_required` |
| D2-26q | `in_transit` | Admin, Sale gọi `lose` | 403 `forbidden` |
| D2-26p | `in_transit` | Người lập (không phải CEO, công ty nhiều người) tự làm "Xác nhận thất lạc" | 409 `second_person_required` |
| D2-26s | `in_transit` | CEO tự soạn rồi tự làm "Xác nhận thất lạc" | Được, `lost`, ghi `selfApproved` |
| D2-26r | `in_transit` | Xác nhận thất lạc không ghi lý do | 422 `reason_required` |
| D2-27q | `delivery_failed` | Admin, Sale gọi `lose` | 403 `forbidden` |
| D2-27p | `delivery_failed` | Người lập (không phải CEO, công ty nhiều người) tự làm "Xác nhận thất lạc" | 409 `second_person_required` |
| D2-27s | `delivery_failed` | CEO tự soạn rồi tự làm "Xác nhận thất lạc" | Được, `lost`, ghi `selfApproved` |
| D2-27r | `delivery_failed` | Xác nhận thất lạc không ghi lý do | 422 `reason_required` |
| D2-28q | `returning` | Admin, Sale gọi `lose` | 403 `forbidden` |
| D2-28p | `returning` | Người lập (không phải CEO, công ty nhiều người) tự làm "Xác nhận thất lạc" | 409 `second_person_required` |
| D2-28s | `returning` | CEO tự soạn rồi tự làm "Xác nhận thất lạc" | Được, `lost`, ghi `selfApproved` |
| D2-28r | `returning` | Xác nhận thất lạc không ghi lý do | 422 `reason_required` |
| D2-29q | `self_delivering` | Admin, Sale gọi `lose` | 403 `forbidden` |
| D2-29p | `self_delivering` | Người lập (không phải CEO, công ty nhiều người) tự làm "Xác nhận thất lạc" | 409 `second_person_required` |
| D2-29s | `self_delivering` | CEO tự soạn rồi tự làm "Xác nhận thất lạc" | Được, `lost`, ghi `selfApproved` |
| D2-29r | `self_delivering` | Xác nhận thất lạc không ghi lý do | 422 `reason_required` |
| D2-30q | `lost` | Admin, Sale gọi `found` | 403 `forbidden` |
| D2-31x | `backordered` | Người dùng gọi `forced_handover` (bước của hệ thống) | 409 `invalid_transition` |
| D2-32q | `packed` | Admin, Sale gọi `lose_on_unload` | 403 `forbidden` |
| D2-32p | `packed` | Người lập (không phải CEO, công ty nhiều người) tự làm "Dỡ kiện không thấy" | 409 `second_person_required` |
| D2-32s | `packed` | CEO tự soạn rồi tự làm "Dỡ kiện không thấy" | Được, `lost`, ghi `selfApproved` |
| D2-32r | `packed` | Dỡ kiện không thấy không ghi lý do | 422 `reason_required` |
| D2-33x | `lost` | Người dùng gọi `platform_in_transit` (bước của hệ thống) | 409 `invalid_transition` |
| D2-34x | `returning` | Người dùng gọi `platform_in_transit` (bước của hệ thống) | 409 `invalid_transition` |
| D2-35x | `lost` | Người dùng gọi `platform_deliver` (bước của hệ thống) | 409 `invalid_transition` |
| D2-36x | `returning` | Người dùng gọi `platform_deliver` (bước của hệ thống) | 409 `invalid_transition` |
| D2-X01 | `backordered` | Gọi `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `lose`, `found`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X02 | `reserved` | Gọi `hold`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `lose`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X03 | `packed` | Gọi `hold`, `reclaim`, `pack`, `hand_over`, `undo_handover`, `cancel`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `lose`, `found`, `forced_handover`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X04 | `awaiting_pickup` | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `undo_handover`, `cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X05 | `in_transit` | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `open`, `open_cancel`, `cancel`, `self_deliver`, `redeliver`, `redeliver_self`, `receive_return`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X06 | `cancelled` (cuối) | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `lose`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X07 | `self_delivering` | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `cancel`, `self_deliver`, `redeliver`, `redeliver_self`, `receive_return`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X08 | `delivery_failed` | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `cancel`, `self_deliver`, `fail`, `receive_return`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X09 | `delivered` (cuối) | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `lose`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X10 | `returning` | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `found`, `forced_handover`, `lose_on_unload` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X11 | `returned` (cuối) | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `lose`, `found`, `forced_handover`, `lose_on_unload`, `platform_in_transit`, `platform_deliver` | 409 `invalid_transition`, trạng thái không đổi |
| D2-X12 | `lost` | Gọi `hold`, `reclaim`, `pack`, `mark_ready`, `hand_over`, `undo_handover`, `open`, `open_cancel`, `cancel`, `self_deliver`, `deliver`, `fail`, `redeliver`, `redeliver_self`, `return`, `receive_return`, `lose`, `forced_handover`, `lose_on_unload` | 409 `invalid_transition`, trạng thái không đổi |

## D3

**Yêu cầu trả hàng.** Sơ đồ `so-do-vong-doi/yeu-cau-tra.html`: 6 trạng thái, 9 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| D3-01 | `requested` | Chấp nhận trả hàng (`accept`) | `awaiting_return` | CEO, Admin, Sale | quyền `sales.return.process` |
| D3-02 | `requested` | Từ chối (`reject`) | `rejected` | CEO, Admin, Sale | quyền `sales.return.process`; bắt buộc lý do |
| D3-03 | `requested` | Hoàn tiền, khách giữ hàng (`refund_only`) | `refund_only` | CEO, Admin, Sale | quyền `sales.return.process` |
| D3-04 | `rejected` | Sàn xử cho khách: trả hàng (`platform_reopen`) | `awaiting_return` | CEO, Admin, Sale | quyền `sales.return.process`; điều kiện: `marketplace`, `not_marketplace` |
| D3-05 | `rejected` | Sàn xử cho khách: hoàn tiền (`platform_refund`) | `refund_only` | CEO, Admin, Sale | quyền `sales.return.process`; điều kiện: `marketplace`, `not_marketplace` |
| D3-06 | `awaiting_return` | Nhận hàng trả (`receive`) | `received` | CEO, Kho | quyền `fulfillment.order.process` |
| D3-07 | `awaiting_return` | Khách không gửi hàng (`no_show`) | `closed` | CEO, Admin, Sale | quyền `sales.return.process`; bắt buộc lý do |
| D3-08 | `received` | Đóng (`close`) | `closed` | Hệ thống / sàn | — |
| D3-09 | `requested` | Khách rút yêu cầu (`buyer_cancel`) | `closed` | Hệ thống / sàn | — |
| D3-10 | `awaiting_return` | Khách rút yêu cầu (`buyer_cancel`) | `closed` | Hệ thống / sàn | — |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| D3-01q | `requested` | Kho gọi `accept` | 403 `forbidden` |
| D3-02q | `requested` | Kho gọi `reject` | 403 `forbidden` |
| D3-02r | `requested` | Từ chối không ghi lý do | 422 `reason_required` |
| D3-03q | `requested` | Kho gọi `refund_only` | 403 `forbidden` |
| D3-04q | `rejected` | Kho gọi `platform_reopen` | 403 `forbidden` |
| D3-04g | `rejected` | Sàn xử cho khách: trả hàng khi vi phạm điều kiện | 409 `marketplace` |
| D3-04g | `rejected` | Sàn xử cho khách: trả hàng khi vi phạm điều kiện | 409 `not_marketplace` |
| D3-05q | `rejected` | Kho gọi `platform_refund` | 403 `forbidden` |
| D3-05g | `rejected` | Sàn xử cho khách: hoàn tiền khi vi phạm điều kiện | 409 `marketplace` |
| D3-05g | `rejected` | Sàn xử cho khách: hoàn tiền khi vi phạm điều kiện | 409 `not_marketplace` |
| D3-06q | `awaiting_return` | Admin, Sale gọi `receive` | 403 `forbidden` |
| D3-07q | `awaiting_return` | Kho gọi `no_show` | 403 `forbidden` |
| D3-07r | `awaiting_return` | Khách không gửi hàng không ghi lý do | 422 `reason_required` |
| D3-08x | `received` | Người dùng gọi `close` (bước của hệ thống) | 409 `invalid_transition` |
| D3-09x | `requested` | Người dùng gọi `buyer_cancel` (bước của hệ thống) | 409 `invalid_transition` |
| D3-10x | `awaiting_return` | Người dùng gọi `buyer_cancel` (bước của hệ thống) | 409 `invalid_transition` |
| D3-X01 | `requested` | Gọi `platform_reopen`, `platform_refund`, `receive`, `no_show`, `close` | 409 `invalid_transition`, trạng thái không đổi |
| D3-X02 | `awaiting_return` | Gọi `accept`, `reject`, `refund_only`, `platform_reopen`, `platform_refund`, `close` | 409 `invalid_transition`, trạng thái không đổi |
| D3-X03 | `rejected` | Gọi `accept`, `reject`, `refund_only`, `receive`, `no_show`, `close`, `buyer_cancel` | 409 `invalid_transition`, trạng thái không đổi |
| D3-X04 | `refund_only` (cuối) | Gọi `accept`, `reject`, `refund_only`, `platform_reopen`, `platform_refund`, `receive`, `no_show`, `close`, `buyer_cancel` | 409 `invalid_transition`, trạng thái không đổi |
| D3-X05 | `received` | Gọi `accept`, `reject`, `refund_only`, `platform_reopen`, `platform_refund`, `receive`, `no_show`, `buyer_cancel` | 409 `invalid_transition`, trạng thái không đổi |
| D3-X06 | `closed` (cuối) | Gọi `accept`, `reject`, `refund_only`, `platform_reopen`, `platform_refund`, `receive`, `no_show`, `close`, `buyer_cancel` | 409 `invalid_transition`, trạng thái không đổi |

## D42

**Trạng thái thanh toán của đơn (BE).** Sơ đồ `so-do-vong-doi/thanh-toan.html`: 5 trạng thái, 7 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| D42-01 | `none` | Kiện đầu tiên giao xong (`first_delivered`) | `pending` | Hệ thống / sàn | — |
| D42-02 | `pending` | Quyết toán khớp (`settle`) | `settled` | Hệ thống / sàn | — |
| D42-03 | `pending` | Quyết toán lệch (`mismatch`) | `mismatch` | Hệ thống / sàn | — |
| D42-04 | `settled` | Điều chỉnh muộn (`late_adjust`) | `mismatch` | Hệ thống / sàn | — |
| D42-05 | `none` | Sàn thu tiền đơn chưa giao (`cancelled_charged`) | `mismatch` | Hệ thống / sàn | — |
| D42-06 | `mismatch` | Chốt lệch (`resolve`) | `resolved` | CEO, Admin | quyền `finance.settlement.resolve`; khác người lập; bắt buộc lý do |
| D42-07 | `resolved` | Lệch mới sau khi chốt (`new_adjust`) | `mismatch` | Hệ thống / sàn | — |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| D42-01x | `none` | Người dùng gọi `first_delivered` (bước của hệ thống) | 409 `invalid_transition` |
| D42-02x | `pending` | Người dùng gọi `settle` (bước của hệ thống) | 409 `invalid_transition` |
| D42-03x | `pending` | Người dùng gọi `mismatch` (bước của hệ thống) | 409 `invalid_transition` |
| D42-04x | `settled` | Người dùng gọi `late_adjust` (bước của hệ thống) | 409 `invalid_transition` |
| D42-05x | `none` | Người dùng gọi `cancelled_charged` (bước của hệ thống) | 409 `invalid_transition` |
| D42-06q | `mismatch` | Sale, Kho gọi `resolve` | 403 `forbidden` |
| D42-06p | `mismatch` | Người lập (không phải CEO, công ty nhiều người) tự làm "Chốt lệch" | 409 `second_person_required` |
| D42-06s | `mismatch` | CEO tự soạn rồi tự làm "Chốt lệch" | Được, `resolved`, ghi `selfApproved` |
| D42-06r | `mismatch` | Chốt lệch không ghi lý do | 422 `reason_required` |
| D42-07x | `resolved` | Người dùng gọi `new_adjust` (bước của hệ thống) | 409 `invalid_transition` |
| D42-X01 | `none` | Gọi `settle`, `mismatch`, `late_adjust`, `resolve`, `new_adjust` | 409 `invalid_transition`, trạng thái không đổi |
| D42-X02 | `pending` | Gọi `first_delivered`, `late_adjust`, `cancelled_charged`, `resolve`, `new_adjust` | 409 `invalid_transition`, trạng thái không đổi |
| D42-X03 | `settled` | Gọi `first_delivered`, `settle`, `mismatch`, `cancelled_charged`, `resolve`, `new_adjust` | 409 `invalid_transition`, trạng thái không đổi |
| D42-X04 | `mismatch` | Gọi `first_delivered`, `settle`, `mismatch`, `late_adjust`, `cancelled_charged`, `new_adjust` | 409 `invalid_transition`, trạng thái không đổi |
| D42-X05 | `resolved` | Gọi `first_delivered`, `settle`, `mismatch`, `late_adjust`, `cancelled_charged`, `resolve` | 409 `invalid_transition`, trạng thái không đổi |

## D44

**Phiên bản cấu hình phí, thuế, ngưỡng lệch (BE).** Sơ đồ `so-do-vong-doi/phien-ban-cau-hinh.html`: 7 trạng thái, 7 mũi tên.

**Ca đúng**

| Mã ca | Từ | Thao tác | Đến | Ai làm | Kiểm kèm |
|---|---|---|---|---|---|
| D44-01 | `draft` | Gửi duyệt (`submit`) | `pending_approval` | CEO, Admin | quyền `finance.config.manage` |
| D44-02 | `pending_approval` | Trả về (`request_changes`) | `draft` | CEO | quyền `finance.config.approve`; khác người lập; bắt buộc lý do |
| D44-03 | `pending_approval` | Duyệt (`approve`) | `scheduled` | CEO | quyền `finance.config.approve`; khác người lập |
| D44-04 | `pending_approval` | Từ chối (`reject`) | `rejected` | CEO | quyền `finance.config.approve`; khác người lập; bắt buộc lý do |
| D44-05 | `draft` | Huỷ (`cancel`) | `cancelled` | CEO, Admin | quyền `finance.config.manage`; điều kiện: `config_already_effective` |
| D44-06 | `pending_approval` | Huỷ (`cancel`) | `cancelled` | CEO, Admin | quyền `finance.config.manage`; điều kiện: `config_already_effective` |
| D44-07 | `scheduled` | Huỷ (`cancel`) | `cancelled` | CEO, Admin | quyền `finance.config.manage`; điều kiện: `config_already_effective` |
| D44-08 | `scheduled` | Áp dụng (`activate`) | `active` | Hệ thống / sàn | — |
| D44-09 | `active` | Hết hiệu lực (`supersede`) | `superseded` | Hệ thống / sàn | — |

**Ca bị chặn**

| Mã ca | Ở trạng thái | Làm gì | Kết quả đúng |
|---|---|---|---|
| D44-01q | `draft` | Sale, Kho gọi `submit` | 403 `forbidden` |
| D44-02q | `pending_approval` | Admin, Sale, Kho gọi `request_changes` | 403 `forbidden` |
| D44-02p | `pending_approval` | Người lập tự làm "Trả về" | 409 `second_person_required` |
| D44-02r | `pending_approval` | Trả về không ghi lý do | 422 `reason_required` |
| D44-03q | `pending_approval` | Admin, Sale, Kho gọi `approve` | 403 `forbidden` |
| D44-03p | `pending_approval` | Người lập (không phải CEO, công ty nhiều người) tự làm "Duyệt" | 409 `second_person_required` |
| D44-03s | `pending_approval` | CEO tự soạn rồi tự làm "Duyệt" | Được, `scheduled`, ghi `selfApproved` |
| D44-04q | `pending_approval` | Admin, Sale, Kho gọi `reject` | 403 `forbidden` |
| D44-04p | `pending_approval` | Người lập tự làm "Từ chối" | 409 `second_person_required` |
| D44-04r | `pending_approval` | Từ chối không ghi lý do | 422 `reason_required` |
| D44-05q | `draft` | Sale, Kho gọi `cancel` | 403 `forbidden` |
| D44-05g | `draft` | Huỷ khi vi phạm điều kiện | 409 `config_already_effective` |
| D44-06q | `pending_approval` | Sale, Kho gọi `cancel` | 403 `forbidden` |
| D44-06g | `pending_approval` | Huỷ khi vi phạm điều kiện | 409 `config_already_effective` |
| D44-07q | `scheduled` | Sale, Kho gọi `cancel` | 403 `forbidden` |
| D44-07g | `scheduled` | Huỷ khi vi phạm điều kiện | 409 `config_already_effective` |
| D44-08x | `scheduled` | Người dùng gọi `activate` (bước của hệ thống) | 409 `invalid_transition` |
| D44-09x | `active` | Người dùng gọi `supersede` (bước của hệ thống) | 409 `invalid_transition` |
| D44-X01 | `draft` | Gọi `request_changes`, `approve`, `reject`, `activate`, `supersede` | 409 `invalid_transition`, trạng thái không đổi |
| D44-X02 | `pending_approval` | Gọi `submit`, `activate`, `supersede` | 409 `invalid_transition`, trạng thái không đổi |
| D44-X03 | `scheduled` | Gọi `submit`, `request_changes`, `approve`, `reject`, `supersede` | 409 `invalid_transition`, trạng thái không đổi |
| D44-X04 | `rejected` (cuối) | Gọi `submit`, `request_changes`, `approve`, `reject`, `cancel`, `activate`, `supersede` | 409 `invalid_transition`, trạng thái không đổi |
| D44-X05 | `cancelled` (cuối) | Gọi `submit`, `request_changes`, `approve`, `reject`, `cancel`, `activate`, `supersede` | 409 `invalid_transition`, trạng thái không đổi |
| D44-X06 | `active` | Gọi `submit`, `request_changes`, `approve`, `reject`, `cancel`, `activate` | 409 `invalid_transition`, trạng thái không đổi |
| D44-X07 | `superseded` (cuối) | Gọi `submit`, `request_changes`, `approve`, `reject`, `cancel`, `activate`, `supersede` | 409 `invalid_transition`, trạng thái không đổi |
