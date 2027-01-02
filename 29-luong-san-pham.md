# Luồng sản phẩm: nhập hàng → đăng sản phẩm, liên kết SKU

> Soạn 22/11/2026 (acn-a3), theo các chốt của Thành ngày 22/11/2026. Viết từ việc người bán làm, không từ bảng.
>
> - Bước nào nằm ở đâu: [24-flow-mvp-moi.md](24-flow-mvp-moi.md) mục 1–2.
> - Quy tắc từng đối tượng: [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 3–6.
> - Bảng: [19-mo-hinh-du-lieu.md](19-mo-hinh-du-lieu.md) mục 3.
> - API: [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 5, 16–18.
> - Sàn: [tich-hop-san/](tich-hop-san/).
>
> File này không thay các file trên; chỗ lệch thì theo 25.

**Cách đánh dấu.** Mỗi ý có một trong hai nhãn:

- **[Có]**: trích từ Documents có sẵn, kèm mục nguồn.
- **[Mới]**: đề xuất mới trong file này, chưa có ở Documents nào khác, chờ duyệt khi làm issue.

Đổi theo chốt của Thành đã sửa vào 25, 21, 19, 27 trong cùng PR; nhãn của những ý đó ghi **[Có, đổi 22/11]**.

## 1. Ba chốt của Thành (22/11/2026)

1. **[Có, đổi 22/11]** Hàng mới thành sản phẩm (sản phẩm cha + SKU "Chờ hoàn thiện") khi **nhận hàng nhập kho**, tức là khi ghi sổ phiếu nhập kho. Không tạo lúc CEO duyệt đề nghị nhập hàng. Đã sửa: `25` mục 1 ([C]), 3.1, 3.2, 4.2, 5.1, E4; `21` mục 16.3; `19` `purchase_request_lines`, `goods_receipt_lines`; `27` US-NH-03, US-NH-05, US-NH-07.
2. **[Có]** Hoàn thiện sản phẩm và đăng sản phẩm là **hai bước riêng**.
   - Hoàn thiện là việc trong app: `25` mục 5.1 "Độ hoàn thiện".
   - Đăng là việc theo từng gian hàng: `25` mục 6.3.
   - Màn hình phải tách theo đúng hai bước này.
3. **[Mới]** Chữ trên màn hình dùng **từ chuyên môn thương mại điện tử** (mục 2). Không dùng tên cột, tên bảng.

**Vì sao chốt 1.** Lúc duyệt, hàng chưa về, có thể không bao giờ về: NCC không giao được (`25` E4), CEO đóng do giao thiếu. Tạo sản phẩm sớm để lại sản phẩm mồ côi, phải gợi ý lưu trữ. Ý đầu của Thành ở `24` mục 1 bước 2 cũng là "hàng tới … Ready: đã có sẵn thông tin từ yêu cầu".

**Mất gì, bù bằng gì.** Sản phẩm chưa có trong lúc chờ hàng về. Để hàng về bán được sớm, Thành chọn (22/11/2026) cho **soạn trước** nội dung sản phẩm mới trên đề nghị nhập (bước 1), ghi sổ thì chép sang. ~~Không điền thông tin sản phẩm mới trong lúc chờ hàng về được nữa.~~ Trang tổng quan vẫn cảnh báo "có tồn mà chưa bán" (`25` mục 4.2 bước 3).

## 2. Bảng thuật ngữ

Cột "Trên màn hình" là chữ người bán thấy. Cột "Trong code, tài liệu" giữ để lập trình viên tra.

| Trên màn hình | Nghĩa | Trong code, tài liệu (tên cũ) |
|---|---|---|
| Đề nghị nhập hàng | Phiếu Kho lập xin nhập hàng của một NCC, CEO duyệt | `purchase_requests`; "đề nghị nhập" |
| Phiếu nhập kho | Mỗi đợt NCC giao, kho kiểm đếm rồi ghi sổ | `goods_receipts`; "phiếu nhận" |
| Nhập kho (ghi sổ) | Bấm xong thì tồn tăng, sản phẩm mới được tạo | `post`, `post_short` |
| Sản phẩm | Một mặt hàng, gồm các biến thể; trên sàn là một sản phẩm nhiều phân loại | `products`; "sản phẩm cha" |
| Biến thể (SKU) | Một phân loại cụ thể, có mã SKU, tồn, giá riêng | `product_variants`; "SKU" |
| Thuộc tính biến thể | Thứ phân biệt các biến thể. Màn hình ghi "Biến thể theo: Màu sắc, Kích cỡ" | `attributes`, `variant_attribute_values`; "trục 1, trục 2", "thuộc tính phân loại", "trục phân loại chuẩn" |
| Giá trị thuộc tính biến thể | Ví dụ Đỏ, XL, 128 GB | `attribute_values` |
| Danh mục sản phẩm | Phân loại trong app để quản lý, lọc, gợi ý giá, gợi ý ngưỡng tồn | `product_groups`; "nhóm hàng" |
| Thuộc tính sản phẩm | Thông tin mô tả sản phẩm theo danh mục, ví dụ Chất liệu, Xuất xứ | `spec_fields`, `group_spec_fields`, `product_spec_values`; "thông số", "mẫu thông số", "thư viện thông số" |
| Mặc định của hệ thống / Tự tạo | Dữ liệu chuẩn nền tảng soạn sẵn, so với dữ liệu công ty tự thêm | "dòng nền tảng / dòng công ty", `scope: platform \| company` |
| Category | Danh mục của sàn (category lá) | `platform_categories`, `product_specs.external_category_id`; "category sàn" |
| Attribute của category | Ô sàn đòi theo category | `platform_category_attributes`; "attribute sàn" |
| Gian hàng | Shop của công ty trên một sàn | `shops` |
| Listing | Một biến thể trên một gian hàng | `listings` |
| Đăng sản phẩm | Đưa sản phẩm lên gian hàng lần đầu hoặc đăng lại | `listings/push`; "đẩy lên sàn" |
| Liên kết SKU (SKU mapping) | Nối SKU đang có trên sàn với biến thể trong app | `listings/match`; "ghép SKU" |
| SKU người bán (Seller SKU) | Mã người bán đặt, gửi kèm biến thể lên sàn; dùng để liên kết | `seller_sku` |
| Giá muốn thực nhận | Số tiền muốn nhận về mỗi món sau phí | `target_net_price`; "giá muốn bán" (`25` mục 6.2) |
| Giá niêm yết | Giá hiện trên sàn, tính từ giá muốn thực nhận qua phí của gian hàng | `listed_price` |
| Giá chuẩn | **Không còn trên màn hình** (Thành chốt 02/01/2027: trùng vai với giá muốn thực nhận nên người dùng nhầm). Cột vẫn giữ trong DB và API để nhớ giá đang bán của SKU ghép từ sàn; màn hình gọi nguồn giá này là "Giá đang bán". Trước 02/01/2027: Giá bán gốc của biến thể trong app; biến thể chưa có giá muốn thực nhận thì đăng giá này (`21` mục 18.6.7). ~~gian hàng chưa có giá theo phí (chưa cấu hình phí …)~~ Gian hàng chưa có cấu hình phí thì **không đăng được** (`21` mục 18.9 R5; Thành chốt 22/11/2026) | `standard_price`, `standardPrice`, `priceSource: 'standard'` |
| Ngưỡng tồn | Tồn chạm mức này thì gợi ý nhập lại | `stock_levels.min_qty` (`25` mục 7.5) |
| Chờ hoàn thiện / Sẵn sàng | Độ hoàn thiện của biến thể | `incomplete` / `ready` |

[Mới] Cột "Trên màn hình" theo bảng Thành đã duyệt ở `.claude/issues/luong-san-pham/README.md` (ngoài repo). Ba dòng thêm vì luồng cần: Seller SKU, Giá muốn thực nhận, Giá niêm yết. Dòng "Giá chuẩn" thêm 21/11/2026 (Thành chốt giữ chữ này, câu 5 của bản phác soạn trước và phiếu nhập kho). Báo cáo vẫn theo thuật ngữ đề bài ("biến thể", "phiếu nhập") theo `CLAUDE.md`.

## 3. Luồng tổng

| Bước | Ai | Việc | Kết quả |
|---|---|---|---|
| 0 | CEO | Chuẩn bị: hồ sơ công ty, kết nối gian hàng | Có gian hàng `active` |
| 1 | Kho lập, CEO duyệt | Đề nghị nhập hàng | Đề nghị Đã duyệt → Đã đặt hàng |
| 2 | Kho | Nhập kho | Tồn tăng; **hàng mới thành sản phẩm** |
| 3 | Admin | Hoàn thiện sản phẩm | Biến thể Sẵn sàng |
| 4 | Admin | Đăng sản phẩm lên gian hàng | Listing Chờ sàn duyệt → Đang hoạt động |
| 5 | Admin, Sale | Liên kết SKU (hàng đã có trên sàn trước khi dùng app) | Listing Đang hoạt động, không đăng lại |

- [Có] Thứ tự 1 → 2 → 3 → 4 theo `24` mục 1 và `25` mục 1.
- Bước 5 đi song song: thường làm ngay sau bước 0 khi shop đã bán trên sàn (`25` mục 6.1 "Kết nối lần đầu" bước 1).
- [Mới] Hàng **nhập thêm** cho biến thể đã có thì bỏ qua bước 3, 4: nhập kho xong là tồn mới tự cập nhật lên sàn (`25` mục 4.2 bước 2).

## 4. Từng bước

Mỗi bước gồm năm mục: ai làm, điền gì, màn hình hiện gì, app lưu gì (bảng theo `19`), sàn lưu gì.

### Bước 0. Chuẩn bị

- **Ai:** CEO. [Có] `24` mục 6.1.
- **Điền:**
  - Hồ sơ công ty: tên, mã số thuế, địa chỉ.
  - Kết nối gian hàng: chọn sàn, đăng nhập sàn để uỷ quyền.
  - Gian hàng đầu tiên thì làm thêm phiếu kiểm kê đầu kỳ.
  - Danh mục sản phẩm cho từng sản phẩm tạo từ SKU sàn (có gợi ý theo category sàn).
  - [Có] `24` mục 6.1 bước 4, `25` mục 6.1.
- **Hiện:** `/c/:companyId/welcome`, wizard bắt buộc 8 bước: Hồ sơ công ty và thuế, Kết nối gian hàng, Liên kết SKU sàn, Danh mục sản phẩm, Đồng bộ tồn lần đầu, Phí sàn, Đồng bộ đơn từ thời điểm nào, Tồn đầu kỳ (thêm thuế, Phí sàn 09/12/2026). [Có] `27` US-CT-12.
- **App lưu:**
  - `core.companies`;
  - `channel.shops`: token mã hoá, `status`, `order_cutoff_at`;
  - `channel.remote_skus`: bản sao SKU trên sàn;
  - phiếu kiểm kê đầu kỳ: `product.stock_documents`.
- **Sàn lưu:** uỷ quyền của app trên shop (token, hạn). Adapter tự định dạng token (`tich-hop-san/README.md` mục Checklist).

### Bước 1. Đề nghị nhập hàng

- **Ai:** Nhân viên kho lập, CEO duyệt. Người duyệt khác người lập, trừ CEO và công ty một người. [Có] `25` mục 3.2, 11; `24` mục 6.6.
- **Điền** (mỗi đề nghị một NCC, nhiều dòng):
  - [Có] Dòng hàng có sẵn: biến thể, số lượng, giá nhập (`25` mục 3.2).
  - [Có] Dòng hàng mới:
    - tên sản phẩm (mới, hoặc chọn sản phẩm có sẵn để thêm biến thể);
    - danh mục sản phẩm;
    - giá trị thuộc tính biến thể dự kiến, ví dụ Màu sắc = Trắng, Kích cỡ = M;
    - số lượng, giá nhập.
    - Nguồn: `21` mục 16.3 `newProduct`.
  - [Mới] Chọn danh mục thì gợi ý sẵn thuộc tính biến thể của danh mục (mẫu danh mục, `25` mục 5.1 "Mẫu nhóm"). Dòng đầu chọn Màu sắc × Kích cỡ thì dòng sau cùng sản phẩm hiện sẵn hai ô đó.
  - [Có] Duyệt: CEO loại dòng kèm lý do, trả về, từ chối.
- **Hiện:**
  - [Có] `/purchasing/requests/:id`.
  - [Mới] Dòng hàng mới có nhãn "Hàng mới, tạo sản phẩm khi nhập kho".
  - [Có, đổi 22/11] **Soạn trước nội dung sản phẩm** (không bắt buộc), mỗi sản phẩm mới một bản, đủ mọi thứ của bước 3: mô tả, thương hiệu, xuất xứ, ảnh, bảng kích cỡ, thuộc tính sản phẩm, ảnh theo giá trị thuộc tính biến thể (ảnh theo màu), và theo từng biến thể: ~~giá chuẩn,~~ giá muốn bán, cân nặng và kích thước gói, ngưỡng tồn (nhập một số chung cho cả sản phẩm, sửa riêng từng biến thể được). Thuộc tính sản phẩm theo mẫu danh mục. Sửa được cả sau khi duyệt, tới lúc nhập kho. Kho soạn ngay trên đề nghị; Admin soạn ở danh sách "Hàng sắp về cần soạn" (không thấy giá nhập). Soạn đủ thì nhập kho xong là sản phẩm "Sẵn sàng", sang thẳng bước 4 (`21` mục 16.3 "Bản soạn trước").
  - [Có, đổi 22/11] Duyệt **không** tạo sản phẩm. Hệ thống chỉ kiểm trước: tên chưa bị dùng, biến thể không trùng, mã SKU sinh ra không quá 50 ký tự (`25` mục 3.2; `21` mục 16.3).
- **App lưu:**
  - [Có] `product.purchase_requests`: `status` theo máy trạng thái `25` mục 3.1.
  - [Có] `product.purchase_request_lines`: `variant_id` null với dòng hàng mới, `new_parent_name`, `new_parent_product_id`, `new_group_id`, `new_option_values`, `ordered_qty`, `unit_price`.
  - [Có] Lịch sử chuyển: `core.state_transitions`; nhật ký: `core.audit_logs`.
  - [Có, đổi 22/11] Bản soạn trước: `product.purchase_product_drafts`, một dòng mỗi sản phẩm mới của đề nghị.
  - [Có, đổi 22/11] "Đang về" của biến thể có sẵn tính từ dòng đề nghị. Dòng hàng mới chưa có biến thể nên đang về chỉ hiện theo dòng (`25` mục 3.1).
- **Sàn lưu:** không có.

### Bước 2. Nhập kho

- **Ai:** Nhân viên kho. Người ghi sổ khác người lập đề nghị, trừ CEO và công ty một người. [Có] `25` mục 4.1, 11.
- **Điền** mỗi dòng [Có, đổi 02/01/2027] `25` mục 4.1, bảng kiểu Excel:
  - SL NCC giao, theo phiếu giao;
  - Hàng lỗi (tổng) và Trong đó trả ngay; Giữ lại tự tính. Kiểm sau thì không trả ngay được;
  - SL đạt tự tính = SL NCC giao − Hàng lỗi, sửa tay khi đếm thiếu;
  - lý do khi có hàng lỗi hoặc thiếu;
  - ảnh mở thùng khi người giao đã đi mà có lỗi hoặc thiếu.
- **Hiện:**
  - [Có] `/purchasing/receipts/:id`.
  - Thiếu tự tính, so với phiếu giao. Số NCC còn giao sau chỉ hiện để xem.
  - Hai nút "Nhập kho", "Nhập kho, báo thiếu".
- **Khi bấm nhập kho** [Có, đổi 22/11] (`25` mục 4.2; `21` mục 16.3), các việc dưới chạy trong một giao dịch:
  1. Dòng hàng mới có số nhận hoặc lỗi giữ lại > 0 sinh biến thể "Chờ hoàn thiện".
     - Các dòng cùng tên sản phẩm mới trong một đề nghị gộp thành **một** sản phẩm.
     - Dòng chưa nhận gì thì chưa sinh; phiếu sau có hàng mới sinh, vào đúng sản phẩm đó.
  2. Tồn thực tăng theo số nhận; giá vốn bình quân tính lại theo giá trên dòng đề nghị.
  3. Lỗi giữ lại vào chờ xử lý và sinh phiếu trả NCC nháp.
  4. Phân hàng cho kiện thiếu hàng trước.
  5. Biến thể đã có listing thì cập nhật tồn lên sàn (`25` mục 4.2 bước 1–2).
  - [Có, đổi 22/11] Sản phẩm mới có bản soạn trước thì chép sang cùng lúc tạo (phần sản phẩm khi tạo cha, phần biến thể khi tạo từng SKU, kể cả SKU tạo ở phiếu sau); phần không còn hợp lệ (ảnh hỏng, thuộc tính không còn trong mẫu danh mục) thì bỏ và ghi nhật ký, không chặn nhập kho.
  - Chỉ có hàng lỗi giữ lại vẫn sinh biến thể, vì chờ xử lý và phiếu trả NCC cần SKU. Biến thể đã sinh không gỡ.
  - Sau lúc duyệt mà sản phẩm có sẵn vừa có biến thể đúng tổ hợp: dùng biến thể đó, ghi nhật ký. Tên sản phẩm mới vừa bị sản phẩm khác dùng: chặn ghi sổ, 409 `new_product_name_taken`, đổi tên sản phẩm kia rồi ghi sổ lại (`21` mục 16.3).
- **Hiện sau khi nhập:**
  - [Mới] Thông báo "Đã tạo 2 sản phẩm mới, 5 biến thể chờ hoàn thiện" kèm nút "Hoàn thiện ngay" mở bước 3.
  - [Có] Trang tổng quan báo "có tồn mà chưa bán" (`25` mục 4.2 bước 3).
- **App lưu:**
  - `product.goods_receipts`, `product.goods_receipt_lines`: `variant_id` điền khi ghi sổ.
  - `product.purchase_request_lines`: `variant_id`, `received_qty`, `defective_qty`.
  - `product.products`: `code`, `name`, `group_id`.
  - `product.product_variants`: `sku`, `business_status = selling`, `source_request_line_id`.
  - `product.variant_attribute_values`.
  - Thẻ kho `product.stock_moves`; tồn `product.stock_levels`.
  - `product.supplier_returns` nếu có lỗi.
  - Ảnh chứng từ: `core.attachments`.
- **Sàn lưu:** chỉ khi biến thể đã có listing: số tồn mới của SKU sàn (`25` mục 6.5).

### Bước 3. Hoàn thiện sản phẩm

- **Ai:** Admin (CEO cũng làm được). [Có] `25` mục 11.
- **Điền** [Có] `25` mục 5.2, 5.3, 5.4:
  1. **Danh mục sản phẩm.**
     - Đã có từ đề nghị, đổi được.
     - Chọn xong thì hiện **thuộc tính sản phẩm** của danh mục.
     - Thuộc tính bắt buộc đánh dấu sao.
  2. **Thuộc tính biến thể.**
     - Đã có từ đề nghị.
     - Thêm, bớt biến thể được khi chưa đăng.
     - [Mới] Chỉ gợi ý thuộc tính biến thể hợp với danh mục: điện thoại không có Hương vị. Danh sách theo danh mục là việc #3 ở `.claude/issues/luong-san-pham/README.md`; contract ở `21` mục 5.7 (`allowedAttributes`, `GET /catalog/attributes?groupId=`). Thuộc tính ngoài danh sách chỉ cảnh báo, không chặn.
  3. **Ảnh.**
     - Ảnh chung của sản phẩm.
     - Ảnh theo giá trị của một thuộc tính biến thể, thường là Màu sắc (`25` mục 5.4).
  4. **Mô tả, thương hiệu, xuất xứ.**
  5. **Riêng từng biến thể:**
     - cân nặng, kích thước gói;
     - giá muốn thực nhận: gợi ý = giá nhập × hệ số lãi, có làm tròn;
     - ngưỡng tồn: gợi ý theo danh mục hoặc theo công ty. [Mới] Nhập **một lần ở mức sản phẩm**, áp cho mọi biến thể; sửa riêng từng biến thể được. Vẫn lưu theo biến thể (`stock_levels.min_qty`), áp bằng sửa hàng loạt có sẵn (`21` mục 17.5); khớp `25` mục 5.3 (biến thể mới chép từ biến thể anh em). Lúc tạo tay, ngưỡng tồn áp sau khi tạo bằng sửa hàng loạt; lỗi thì hiện ở mục "Còn thiếu", sản phẩm vẫn tạo xong.
     - Sửa nhiều biến thể dạng bảng, chép từ biến thể bên cạnh. [Mới, 02/01/2027] Kéo góc ô để chép xuống các dòng dưới như Excel (`25` mục 5.3).
- **Hiện:**
  - [Có] `/catalog/products/:id`; sửa hàng loạt ở `21` mục 17.5.
  - [Mới] Thanh "Còn thiếu" liệt kê tên trường còn thiếu, bấm vào thì nhảy tới ô đó.
  - [Mới] Giá trị thuộc tính biến thể mới (màu, cỡ) thêm ngay trong form sản phẩm; không có trang riêng cho thuộc tính biến thể, danh sách xem ở một mục trong trang danh mục.
  - [Mới] Thiếu thuộc tính sản phẩm trong mẫu danh mục thì tạo ngay trong mẫu, một bước (`21` mục 5.6, `POST /catalog/groups/:id/template/fields`).
  - [Mới] Tách khỏi phần đăng sản phẩm: trang hoàn thiện không hỏi category, attribute của sàn (`25` mục 5.3 "Sản phẩm mới theo mẫu nhóm": "Category và attribute riêng của từng sàn không hỏi lúc tạo").
  - [Có] Giá trị gợi ý ghi rõ là "gợi ý"; người dùng xác nhận mới lưu (`25` mục 5.3).
  - [Mới, 02/01/2027] Vừa tạo sản phẩm bằng tay thì hiện một lần hộp "Sản phẩm mới chưa có hàng": chọn hoặc thêm nhà cung cấp, gõ số lượng và giá nhập từng SKU, tạo một đề nghị nhập hàng nháp mới. Chỉ hiện khi bật Nhập hàng và có `purchasing.request.manage`. Bấm Để sau thì mở lại từ dòng "Nhập hàng" trong khung Tiếp theo.
- **App lưu:**
  - `product.products`: `description`, `brand`, `origin_country`, `image_attribute_id`, `size_chart_file_id`.
  - `product.product_images`, `product.product_attribute_value_images`.
  - `product.product_spec_values`.
  - `product.product_variants`: `target_net_price`, `weight_g`, `length_mm`, `width_mm`, `height_mm`.
  - Ngưỡng tồn: `product.stock_levels.min_qty`, mỗi biến thể một số (`25` mục 7.5).
  - Độ hoàn thiện không lưu, tính lại mỗi lần đọc (`25` mục 5.1).
- **Sàn lưu:** không có. Hoàn thiện không gọi sàn.

### Bước 4. Đăng sản phẩm

- **Ai:** Admin. [Có] `25` mục 6.3, 11.
- **Điền:**
  1. Chọn sản phẩm "Sẵn sàng" và gian hàng `active` [Có] `25` mục 6.3 bước 1.
  2. Với **mỗi sàn** của các gian hàng đã chọn:
     - [Có] **Category**: gợi ý bằng API gợi ý category của sàn theo tên sản phẩm, kèm category danh mục này đã dùng trên sàn đó (`25` mục 5.3). Một sàn một bộ; các gian hàng cùng sàn dùng chung (`25` mục 5.2).
     - [Có] **Attribute của category**: app tự điền theo thứ tự: giá trị ghi đè riêng sàn, thuộc tính sản phẩm qua ánh xạ, hồ sơ công ty, mặc định của sàn (`25` mục 6.3 bước 2; `21` mục 18.8.2). [Mới] Màn hình chỉ hỏi ô **còn thiếu sau khi tự điền**; ô đã tự điền gộp lại "12 ô đã điền từ thông tin sản phẩm", mở ra xem được.
     - [Có] **Biến thể**: thuộc tính biến thể tự khớp sang thuộc tính bán hàng của sàn qua ánh xạ (`21` mục 18.8.3). Không khớp được thì báo, không đoán.
  3. **Xem trước** [Có] `25` mục 6.2, 6.3 bước 2; [Mới] sửa giá niêm yết thì thấy thực nhận ngay qua `POST /channel/products/:productId/price-quote` (`21` mục 18.9 R1):
     - bảng biến thể × gian hàng: giá niêm yết, thực nhận, phí và thuế %, cờ dưới giá thấp nhất, tồn sẽ đẩy; biên lãi chỉ hiện cho người xem được giá vốn [Có, đổi 22/11];
     - dòng thiếu thông tin hoặc dưới giá thấp nhất tô đỏ, không đăng được;
     - lỗi ghi theo từng sàn.
  4. **Xác nhận:** mỗi cặp (sản phẩm, gian hàng) thành một việc nền, đăng mọi biến thể hợp lệ trong một lần gọi sàn (`25` mục 6.3 bước 3).
- **Hiện:**
  - [Có] Kết quả trên từng listing: Chờ sàn duyệt, Đang hoạt động, Đăng lỗi kèm lý do sàn trả về (`25` mục 6.4).
  - [Có] Trang sản phẩm có tab gian hàng (`21` mục 18.5, `GET /channel/products/:productId/listings`).
- **App lưu:**
  - `channel.product_specs`: một dòng mỗi (sản phẩm, sàn): `external_category_id`, phần ghi đè `attributes`, `axis_map`, `value_map`.
  - `channel.shop_products`: sản phẩm trên gian hàng, `external_product_id`. Bảng này đang là đề xuất ở `19`, câu chốt Q1.
  - `channel.listings`: mỗi biến thể trên mỗi gian hàng; `external_sku_id`, `status`, `listed_price`.
  - `channel.price_calculations`.
  - Ánh xạ dùng để tự điền: `channel.spec_field_mappings`, `spec_option_mappings`, `axis_mappings`, gồm dòng của hệ thống và dòng công ty tự tạo (`19` mục 2).
- **Sàn lưu:**
  - [Có] `tich-hop-san/goi-thu-bien-the-thong-so.md` mục 3.1: **một sản phẩm nhiều biến thể**:
    - mã sản phẩm sàn;
    - mỗi biến thể một SKU sàn, mang SKU người bán, cặp (thuộc tính bán hàng, giá trị), giá, tồn;
    - ảnh theo một thuộc tính biến thể;
    - category, attribute, tên, mô tả, ảnh chung.
  - Luật riêng từng sàn (số thuộc tính biến thể tối đa, tên tự đặt, thuộc tính bán hàng bắt buộc) đi qua adapter, không ghi ở đây (mục 3.2 cùng file).

### Bước 5. Liên kết SKU

- **Khi nào:** hàng đã bán trên sàn trước khi dùng app, hoặc sàn có SKU mà app chưa biết. [Có] `25` mục 6.1 bước 1, 6.4 "Ghép listing có sẵn".
- **Ai:**
  - Admin hoặc người có quyền `listing.match`; khi thiết lập gian hàng thì CEO hoặc Admin.
  - Đổi liên kết đã có đơn thì CEO duyệt (`25` mục 6.4, 11).
- **Điền:**
  - [Có] Chọn SKU sàn → chọn biến thể trong app.
  - Hoặc "Tạo biến thể từ SKU sàn": lấy SKU người bán làm mã, tên, giá, ảnh lấy từ sàn; cần chọn danh mục (`21` mục 18.7, `createGroupId`).
  - SKU sàn không có SKU người bán thì không tạo được.
  - [Mới] Gợi ý cặp sẵn theo SKU người bán trùng; trùng tên gần đúng thì chỉ gợi ý, không tự liên kết. Liên kết nhiều cặp một lần, tạo biến thể từ SKU sàn ngay ở trang gian hàng, không chỉ lúc thiết lập: `21` mục 18.9 R2.
- **Hiện:**
  - [Có] `/channel/shops/:id`: cột SKU sàn, hộp liên kết.
  - Hộp liên kết hiện tồn và giá trên sàn (kèm giờ đọc) cạnh số có thể bán và giá trong app, ghi rõ số nào sẽ đẩy (`25` mục 6.4).
- **Sau khi liên kết** [Có] `25` mục 6.4:
  - listing ở Đang hoạt động, không đăng lại;
  - nội dung trên sàn vẫn là của người bán;
  - app điền ngược các trường **đang trống** của sản phẩm từ sàn: xuất xứ, thương hiệu, mô tả, cân nặng, kích thước;
  - category và attribute đọc về `product_specs` với `source = match`.
  - Biến thể chưa có số tồn (chưa nhập kho, chưa kiểm kê) thì không đẩy tồn, nhãn "Chưa có số tồn".
- **App lưu:**
  - `channel.listings`: `mode = mapped`, `variant_id`, `external_sku_id`, `mapping_requested_by`, các cột `pending_*` khi chờ CEO duyệt.
  - `channel.shop_products`: `origin = match`.
  - `channel.product_specs`: `source = match`.
  - Biến thể tạo từ sàn: `product.products`, `product.product_variants`.
  - Nguồn liên kết: `channel.remote_skus`.
- **Sàn lưu:** không đổi nội dung. Từ lúc liên kết, app chỉ đẩy giá và tồn theo SKU sàn (`25` mục 6.5).

## 5. Không gắn cứng tên sàn

- [Có] Mọi chỗ khác nhau giữa các sàn đi qua `capabilities` và dữ liệu ánh xạ của adapter (`tich-hop-san/README.md` mục Mục tiêu; `CLAUDE.md` "Thiết kế cho nhiều sàn").
- [Mới] Màn hình đăng sản phẩm lặp **theo sàn** của các gian hàng đã chọn, lấy tên sàn từ `GET /channel/shops/platforms`. Không có ô, nhánh, chữ riêng một sàn. Thêm sàn mới thì màn hình tự có thêm một khối.

## 6. Việc kéo theo (không làm trong PR này)

| Việc | Người | Ghi chú |
|---|---|---|
| Chọn sản phẩm sàn khi biến thể anh em nằm ở nhiều sản phẩm trên sàn (`platform_product_ambiguous`, `21` mục 18.5) | chưa giao | Màn Đăng cho chọn sản phẩm sàn cần thêm phân loại; `POST …/listings/push` nhận thêm mã sản phẩm sàn đã chọn (hợp đồng chốt khi làm). Tới lúc đó dòng bị chặn, không tạo sản phẩm sàn mới |
| Sinh sản phẩm khi nhập kho (BE + FE) | acn-92 (việc #6) | Theo `21` mục 16.3 đoạn "Dòng sản phẩm mới khi ghi sổ phiếu nhận", mã lỗi `new_product_name_taken` |
| Tính thử giá, liên kết SKU hàng loạt, tạo biến thể từ SKU sàn | acn-f9 (BE), acn-72 (FE) | `21` mục 18.9 |
| Tạo thuộc tính sản phẩm ngay trong mẫu danh mục | acn-1f (BE), acn-55 (FE) | `21` mục 5.6, `POST /catalog/groups/:id/template/fields` |
| Mã ca kiểm thử A1-04 trong `kiem-thu/ca-theo-so-do.md` | sinh từ máy trạng thái FE | File sinh tự động; sửa máy trạng thái FE thì sinh lại |
| Chữ trên các màn theo bảng thuật ngữ | acn-55, acn-72 (việc #4, #5) | |
| Danh mục chuẩn, thuộc tính biến thể theo danh mục | acn-1f, acn-f9 (việc #3) | |
