# Ghép SKU sàn hàng loạt

Ghi ngày 24/11/2026, từ lần xem tab "SKU sàn chưa liên kết" của gian hàng Lazada "Ngô gia phát 111" trên staging. Chưa tách issue, để xử lý sau.

## Bối cảnh

Gian hàng có 1042 SKU sàn chưa liên kết, trong khi kho chỉ có 9 SKU. Bắt người dùng xử lý từng dòng là không thực tế.

Việc người dùng cần làm thật ra là **nhập sản phẩm từ sàn vào kho**, chưa phải ghép SKU. Giao diện hiện tại lại coi đó là 1042 lần ghép riêng lẻ.

## Hiện trạng

**FE** (`src/features/channel/ShopListingsPage.tsx`, `remoteLinking.ts`, `matchOptions.ts`)
- Mỗi dòng có hai nút "Chọn SKU kho" và "Tạo SKU kho mới", mỗi lần mở một hộp thoại cho một SKU.
- Mỗi trang 25 dòng, tức khoảng 42 trang. API trả đủ danh sách trong một lần, FE tự chia trang.
- Không có ô chọn nhiều dòng, cũng không có "Chọn tất cả theo bộ lọc".
- Cột "Gợi ý SKU kho" dòng nào cũng ghi "Không có gợi ý", vì kho gần như rỗng.
- Nút "Liên kết N cặp trùng mã SKU" (`bulkPairs`) chỉ gom gợi ý `match: 'sku'`, nên với kho rỗng thì không làm được gì.
- Danh sách lẫn nhiều dữ liệu thử ("[MAP TEST SOSC] … - xoá sau", "[SIM TEST]", "1203-1 Name") mà chưa có cách gạt hàng loạt.

**BE** (`src/modules/channel/channel/`)
- `POST /shops/:id/listings/match-bulk`: tối đa 100 cặp mỗi lần, `variantId` bắt buộc (không gửi được "Không quản tồn").
- `POST /shops/:id/remote-skus/:externalSkuId/create-variant` (`createVariantFromRemote`): tạo SKU kho từ một SKU sàn rồi liên kết. Nếu SKU người bán trùng SKU kho thì liên kết vào SKU kho đó.
- `POST /shops/:id/setup` có `decisions[].create: true`, nhận tới 10.000 dòng. Đây là logic tạo hàng loạt có sẵn, nhưng chỉ chạy trong bước thiết lập gian hàng lần đầu (`assertTransition(..., 'finish_setup')`). Gian hàng đã `active` thì không gọi lại được.

**Lỗi khi tạo từng dòng với sản phẩm nhiều phân loại**
- `parentOfSiblings` chỉ gom SKU anh em vào sản phẩm kho có đúng một trục biến thể.
- SKU đầu tiên tạo ra sản phẩm chưa có trục, nên SKU anh em sau thành sản phẩm riêng.
- Ví dụ "Áo sơ mi caro" có 2 SKU sẽ thành 2 sản phẩm kho, thay vì 1 sản phẩm có 2 biến thể.

## Hướng giải quyết

1. **Nhập từ sàn hàng loạt.** Chọn nhiều dòng, hoặc chọn tất cả theo bộ lọc, rồi tạo SKU kho. SKU anh em gom thành một sản phẩm có nhiều biến thể. Có xem trước, chạy nền, báo lỗi theo dòng.
2. **Thao tác hàng loạt trên các dòng đã chọn:** Tạo SKU kho, Không quản tồn, Ẩn khỏi danh sách.
3. **Tự ghép theo mã SKU trên toàn bộ danh sách.** Tự chạy lại mỗi khi có SKU kho mới.
4. **Ghép bằng file Excel**, cho cửa hàng đã có bảng đối chiếu mã.
5. **Gợi ý theo tên.** Chỉ để gợi ý. Không cho liên kết hàng loạt theo tên khi chưa xem lại, vì dễ nhầm size hoặc màu.

FE làm được ngay phần lớn mục 1–3 bằng API có sẵn. Riêng việc gom sản phẩm nhiều phân loại đúng cấu trúc và việc chạy nền ở server thì cần BE.

## Việc cần làm

### Đợt 1: FE làm ngay, không cần BE (gom 1 PR)

**FE-1. Chọn nhiều và lọc ở tab "SKU sàn chưa liên kết"** (cỡ M)
- [ ] Ô chọn ở mỗi dòng. Dòng cha "Sản phẩm sàn (N SKU)" có ô chọn cả nhóm.
- [ ] "Chọn tất cả N dòng đang lọc", không chỉ 25 dòng của trang đang xem.
- [ ] Bộ lọc:
  - tên chứa / không chứa
  - có / không có SKU người bán
  - sản phẩm sàn 1 SKU / nhiều SKU
  - có / không có gợi ý trùng mã
- [ ] Có dòng được chọn thì hiện thanh thao tác hàng loạt, ghi số dòng đã chọn và có nút bỏ chọn.
- [ ] Giữ lựa chọn khi chuyển trang. Dòng đã liên kết sau lần tải lại thì tự rời khỏi lựa chọn.

**FE-2. Bộ chạy hàng loạt dùng chung** (cỡ M)
- [ ] Hàng đợi chạy song song 3–4 việc, có nút Dừng, chạy lại được các dòng lỗi.
- [ ] Hộp tiến độ "Đã xong X/N · lỗi Y", không đóng được khi đang chạy. Cảnh báo khi rời trang giữa chừng.
- [ ] Bảng kết quả: thành công, chờ CEO duyệt, lỗi kèm lý do và SKU sàn. Có nút "Chọn lại các dòng lỗi".
- [ ] Gặp 429 hoặc hết hạn mức gọi sàn thì tự dừng và báo, không chạy tiếp.
- [ ] Xong lượt thì tải lại danh sách SKU sàn và listing một lần, không tải lại sau từng dòng.

**FE-3. Thao tác hàng loạt** (cỡ M, sau FE-1 và FE-2)
- [ ] **Tạo SKU kho:** gọi `create-variant` cho từng dòng, chọn nhóm hàng một lần cho cả lượt.
  - Chỉ áp cho sản phẩm sàn có 1 SKU.
  - Sản phẩm nhiều SKU thì bỏ qua và ghi "Cần làm tay, sản phẩm nhiều phân loại", cho tới khi có BE-1.
- [ ] **Không quản tồn:** gọi API ghép từng dòng với lựa chọn này.
  - CEO áp ngay, vai trò khác vào hàng chờ duyệt.
  - Hộp xác nhận ghi rõ số dòng.
- [ ] **Liên kết trùng mã:** chia mỗi lần tối đa 100 cặp khi gọi `match-bulk`. Gợi ý chạy lại sau lượt Tạo SKU kho.
- [ ] Mỗi thao tác có hộp xem trước trước khi chạy, ví dụ: "Sẽ tạo 412 SKU kho, bỏ qua 38 dòng nhiều phân loại, 6 dòng thiếu SKU người bán".

**FE-4. Kiểm thử** (cỡ S)
- [ ] E2E: seed khoảng 50 SKU sàn trên sàn giả, chạy cả 3 thao tác hàng loạt. Kiểm bộ đếm của tab và bảng kết quả.
- [ ] Dừng giữa chừng rồi chạy lại: không trùng, không lỗi.
- [ ] Unit test cho bộ lọc và luật bỏ qua sản phẩm nhiều SKU.

### Đợt 1–2: BE

**BE-1. Tạo SKU kho theo cả sản phẩm sàn** (cỡ M, quan trọng nhất)
- [ ] Route `POST /shops/:id/remote-products/:externalProductId/create-product`: tạo một sản phẩm kho có trục biến thể lấy theo phân loại của sàn, rồi liên kết mọi SKU anh em trong một giao dịch.
- [ ] Sàn có 2 trục thì tạo 2 trục. Không đọc được phân loại thì tách nhãn từ tên, như `labelFromTitle`.
- [ ] SKU anh em đã có SKU kho trùng mã thì liên kết vào đó, không tạo mới. Có SKU anh em lỗi thì không tạo gì.
- [ ] Sửa lỗi hiện tại: sản phẩm tạo từ SKU đầu tiên không có trục, nên SKU anh em sau không gom vào được.

**BE-2. Job nhập hàng loạt chạy ở server** (cỡ L, sau BE-1)
- [ ] `POST /shops/:id/remote-skus/import`:
  - Nhận danh sách `externalSkuId`, hoặc bộ lọc kèm `all: true`.
  - Nhận thêm `groupId` và thao tác (`create` / `unmanaged` / `match_by_sku`).
  - Trả `jobId`.
- [ ] Chạy nền theo từng sản phẩm sàn, dùng lại BE-1. Chạy lại không tạo trùng.
- [ ] `GET /shops/:id/remote-skus/import/:jobId`: tiến độ, số đã xong, danh sách lỗi theo dòng.
- [ ] Chế độ xem trước (`dryRun`): số sản phẩm và số SKU sẽ tạo, số SKU trùng mã, số dòng thiếu SKU người bán, số dòng không tạo được.
- [ ] Theo hạn mức gọi sàn trong ngày. Hết hạn mức thì tạm dừng job, không báo lỗi.

**BE-3. Mở rộng `match-bulk`** (cỡ S)
- [ ] Cho `variantId: null` (Không quản tồn) trong cặp, để FE không phải gọi từng dòng.
- [ ] Nếu chưa làm BE-2 sớm thì nâng giới hạn 100 cặp.

### Đợt 2: FE khi BE xong

**FE-5. Dùng BE-1** (cỡ S)
- [ ] Bỏ luật bỏ qua sản phẩm nhiều SKU. FE gom các dòng đã chọn theo sản phẩm sàn rồi gọi route mới.

**FE-6. Chuyển bộ chạy sang job của BE-2** (cỡ M)
- [ ] "Nhập N SKU vào kho": xem trước (`dryRun`) → xác nhận → tạo job.
- [ ] Hiện tiến độ bằng cách hỏi trạng thái định kỳ. Đóng tab rồi mở lại vẫn thấy job đang chạy, có banner trên trang gian hàng.
- [ ] Bỏ hàng đợi ở trình duyệt của FE-2, chỉ giữ cho thao tác nhỏ.

### Đợt 3

- **FE-8. Ghép bằng file Excel:** xuất danh sách, người dùng điền cột SKU kho, "TẠO MỚI" hoặc "BỎ QUA", rồi nhập lại. FE chia nhỏ để gọi API, hoặc gọi job của BE-2.
- **BE-5. Gợi ý theo tên trên toàn bộ danh sách**, có độ tin cậy. Chỉ để gợi ý, không cho liên kết hàng loạt khi chưa xem lại.

## Thứ tự

| Đợt | FE | BE |
|---|---|---|
| 1 | FE-1 + FE-2 + FE-3 + FE-4 (1 PR) | BE-1, BE-3 (song song) |
| 2 | FE-5 → FE-6 | BE-2 |
| 3 | FE-8 | BE-5 |

Xong đợt 1 thì phần lớn dòng đang chờ xử lý được trong vài lần bấm: sản phẩm 1 SKU, dữ liệu thử, các dòng trùng mã. Đợt 2 lo phần sản phẩm nhiều phân loại và việc chạy nền.

## Để sau

**Tên sản phẩm tối thiểu 25 ký tự với sản phẩm tạo từ sàn**
- FE PR #470 (24/11/2026) bắt tên sản phẩm có ít nhất 25 ký tự ở form tạo và sửa, và ở tên sản phẩm mới trong đề nghị nhập.
- BE chưa kiểm độ dài tối thiểu. Sản phẩm tạo từ SKU sàn lấy tên theo tiêu đề trên sàn, có nhiều tên ngắn ("1203-1 Name", "[DEMO] Áo polo - Đen").
- Có hai hướng:
  - (a) Sản phẩm tạo từ sàn được miễn luật, vì tên đó đang dùng trên sàn.
  - (b) Vẫn tạo, nhưng gắn cờ "Tên cần sửa". FE thêm bộ lọc và nhãn ở danh sách sản phẩm, kèm gợi ý ở ô tên.
- Chọn hướng nào thì thêm việc BE kiểm tối thiểu ở `POST/PUT /catalog/products`, và việc FE tương ứng nếu chọn (b).

Liên quan: FE#460 (liên kết SKU sàn), commerio-backend#565 (hàng chờ liên kết SKU), `21` §18.7, §18.9.
