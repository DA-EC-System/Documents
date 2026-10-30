# Epic SP: Sản phẩm và giá

> Đối tượng vòng đời: **B1** (sản phẩm, SKU). Issue: DA-EC-System/Documents#30. Khung chung và mẫu story: `27` (Documents#26).
> Căn cứ: `25` §5 (sản phẩm), §6.2 (bộ lọc giá), §12 E15–E19; `24` §7 "Gợi ý điền tự động"; `kiem-thu/ca-theo-so-do.md` mục B1; `kiem-thu/ma-tran-quyen.md`.
> Hiện trạng đối chiếu code ngày 30/10/2026.

Giáp ranh với epic khác:
- SKU sinh ra khi CEO duyệt đề nghị nhập: **NH**.
- Đẩy lên sàn, listing, duyệt giá mới: **GH**.
- Phiên bản cấu hình phí, thuế: **TI** (D4.4).
- Ngưỡng tồn và cảnh báo dưới ngưỡng: **TK**.

## Danh sách

| Mã | Story | Vai trò | Route FE | Hiện trạng |
|---|---|---|---|---|
| US-SP-01 | Thiết lập danh mục, quy tắc SKU, thuộc tính | CEO, Admin | `/c/:companyId/catalog/setup` | Có |
| US-SP-02 | Tạo sản phẩm có biến thể | CEO, Admin | `/c/:companyId/catalog/products/new` | Có |
| US-SP-03 | Hoàn thiện thông tin sản phẩm | Admin | `/c/:companyId/catalog/products/:id` | Có nhãn Chờ hoàn thiện; cần kiểm đủ trường bắt buộc `25` §5.2 |
| US-SP-04 | Điền hàng loạt có gợi ý | Admin | `/c/:companyId/catalog` | **Chưa có** (bảng tính, Excel, giá trị gợi ý) |
| US-SP-05 | Thêm, bỏ biến thể | CEO, Admin | `/c/:companyId/catalog/products/:id` | Có thêm và lưu trữ biến thể; luật đổi trục chưa kiểm |
| US-SP-06 | Tạm ngừng, ngừng nhập, bán lại | CEO, Admin | `/c/:companyId/catalog/products/:id` | FE có; **BE chưa có route chuyển** (chỉ có lưu trữ) |
| US-SP-07 | Lưu trữ, khôi phục sản phẩm | CEO, Admin | `/c/:companyId/catalog/products/:id` | BE có lưu trữ; khôi phục chưa có route |
| US-SP-08 | Tìm và lọc sản phẩm theo nhãn | Mọi vai trò có `catalog.product.view` | `/c/:companyId/catalog` | Có |
| US-SP-09 | Bảng giá | CEO, Admin; Sale xem | `/c/:companyId/pricing` | FE có; **BE chưa có** |
| US-SP-10 | Xem trước giá niêm yết theo gian hàng | Admin | màn xem trước khi đẩy (GH) | **Chưa có** |
| US-SP-11 | Cảnh báo listing rơi dưới đáy khi giá vốn đổi | Admin | `/c/:companyId/catalog` | **Chưa có** |

---

### US-SP-01 Thiết lập danh mục, quy tắc SKU, thuộc tính

**Là** Admin, **tôi muốn** tạo danh mục kèm quy tắc sinh mã SKU và các thuộc tính (màu, size), **để** sản phẩm tạo sau có mã đồng nhất và biến thể chọn từ danh sách sẵn.

- Route: `/c/:companyId/catalog/setup` (`CatalogSetupPage`, `CategoryFormDialog`, `AttributeFormDialog`). API: `GET|POST|PUT|DELETE /catalog/categories`, `/catalog/attributes`.
- Quyền: `catalog.category.manage`.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Danh mục "Áo" có quy tắc `AO-{màu}-{size}` | Tạo sản phẩm thuộc "Áo" | Mã SKU sinh theo quy tắc |
| 2 | Thuộc tính đang dùng ở biến thể | Xoá | Bị chặn |
| 3 | Sale | Mở trang | Không thấy nút sửa; API 403 |

### US-SP-02 Tạo sản phẩm có biến thể

**Là** Admin, **tôi muốn** tạo một sản phẩm cha với tối đa 2 trục phân loại, **để** trên sàn nó là một sản phẩm nhiều phân loại.

- Route: `/c/:companyId/catalog/products/new` (`ProductFormPage`, `VariantBuilder`). API: `POST /catalog/products`.
- Quyền: `catalog.product.manage`.
- Căn cứ: `25` §5.4.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Trục Màu (Đỏ, Xanh) × Size (S, M, L) | Lưu | 1 sản phẩm cha, 6 SKU, mỗi SKU ở `selling` |
| 2 | Mặt hàng không biến thể | Lưu | Sản phẩm cha có đúng 1 SKU, giao diện không hiện lớp cha |
| 3 | Thêm trục thứ ba | Lưu | Bị chặn (giới hạn 2 trục theo TikTok Shop, Shopee) |
| 4 | Hai SKU trùng tổ hợp giá trị | Lưu | Bị chặn |
| 5 | Không ai chọn trạng thái | Tạo | SKU mặc định `selling` |

### US-SP-03 Hoàn thiện thông tin sản phẩm

**Là** Admin, **tôi muốn** thấy SKU nào còn thiếu thông tin và điền cho đủ, **để** sản phẩm sẵn sàng đẩy lên sàn.

- Route: `/c/:companyId/catalog/products/:id`. API: `GET|PUT /catalog/products/:id`.
- Quyền: `catalog.product.manage`.
- Căn cứ: `25` §5.1 lớp 1, §5.2, E15, E16.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | SKU thiếu cân nặng | Xem danh sách | Nhãn phụ "Chờ hoàn thiện"; mở ra thấy trường còn thiếu |
| 2 | Điền đủ tên, SKU, danh mục, giá muốn bán, ngưỡng tồn, 1 ảnh, cân nặng, kích thước gói | Lưu | SKU "Sẵn sàng" |
| 3 | Sản phẩm cha thiếu trường chung | Xem | Mọi SKU con "Chờ hoàn thiện" |
| 4 | Hàng đã về mà sản phẩm chưa hoàn thiện | Ghi sổ phiếu nhận | Vẫn ghi sổ; báo "có tồn mà chưa bán" |
| 5 | Thiếu danh mục sàn của Lazada | Xem trước đẩy lên Lazada | Chỉ chặn Lazada, sàn khác vẫn đẩy được |
| 6 | SKU đã có listing hoặc chứng từ | Sửa mã SKU | Bị chặn |
| 7 | Sản phẩm còn listing chưa gỡ | Xoá trống trường bắt buộc chung | Bị chặn |
| 8 | Hai người sửa cùng lúc | Người sau lưu | 409 kèm bản mới nhất |

### US-SP-04 Điền hàng loạt có gợi ý

**Là** Admin vừa nhận lô hàng mới, **tôi muốn** sửa nhiều SKU cùng lúc dạng bảng và nhận giá trị gợi ý, **để** hoàn thiện nhanh thay vì mở từng sản phẩm.

- Route: `/c/:companyId/catalog` (chế độ sửa bảng, **chưa có**).
- Quyền: `catalog.product.manage`.
- Căn cứ: `25` §5.3, `24` §7 "Gợi ý điền tự động".

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | SKU sinh từ đề nghị nhập | Mở bảng sửa | Tên, giá nhập, NCC lấy sẵn |
| 2 | Danh mục có hệ số lãi 1,4, giá nhập 100.000 | Xem giá muốn bán | Gợi ý 140.000 (đã làm tròn), ghi rõ là "gợi ý" |
| 3 | SKU có lịch sử bán | Xem ngưỡng tồn | Gợi ý `tốc độ bán/ngày × số ngày chờ hàng + tồn an toàn` |
| 4 | SKU mới thêm vào cha có sẵn | Xem | Cân nặng, kích thước, giá chép từ SKU anh em gần nhất |
| 5 | Giá trị gợi ý | Chưa xác nhận | Không lưu |
| 6 | File Excel đúng mẫu | Nhập | Cập nhật hàng loạt; dòng lỗi báo riêng, dòng đúng vẫn lưu |

### US-SP-05 Thêm, bỏ biến thể

**Là** Admin, **tôi muốn** thêm màu mới hoặc bỏ một size khỏi sản phẩm đang bán, **để** danh mục hàng khớp với thực tế.

- Route: `/c/:companyId/catalog/products/:id` (`AddVariantDialog`). API: `POST /catalog/products/:id/variants`, `DELETE /catalog/products/:id/variants/:variantId`.
- Quyền: `catalog.product.manage`.
- Căn cứ: `25` §5.4 "Sửa cấu trúc".

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Sản phẩm đã có trên gian hàng Lazada | Thêm SKU | SKU mới `not_listed` trên gian hàng đó; đẩy lên là thêm phân loại |
| 2 | SKU có listing | Bỏ biến thể | SKU lưu trữ, listing `delisted` |
| 3 | Sản phẩm đã đăng | Đổi trục phân loại | Bị chặn; gợi ý lập sản phẩm cha mới |
| 4 | Đổi "Xanh" thành "Xanh navy" | Lưu | Được; tính là sửa nội dung listing |

### US-SP-06 Tạm ngừng, ngừng nhập, bán lại

**Là** Admin, **tôi muốn** tạm ngừng bán hoặc thôi nhập một SKU, **để** dừng bán trên mọi sàn mà không phải vào từng sàn.

- Route: `/c/:companyId/catalog/products/:id` (`businessStatus.tsx`). API: **chưa có** route chuyển trạng thái ở BE.
- Quyền: `catalog.product.manage`.
- Căn cứ: `25` §5.1 lớp 2, E25. Ca kiểm thử: B1-01…B1-06, B1-01q…B1-06q, B1-X01…X04.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | SKU `selling` có listing `live` | Tạm ngừng | `paused`; mọi listing `live` → `hidden` (B1-01) |
| 2 | SKU `paused` | Listing vừa được sàn duyệt lên `live` | Tự ẩn ngay (E25) |
| 3 | SKU `paused` | Bỏ tạm ngừng | `selling`; listing `hidden` → `live` (B1-03) |
| 4 | SKU `selling` | Ngừng nhập | `discontinued`; vẫn bán hết tồn, không lập được đề nghị nhập mới (B1-04) |
| 5 | SKU `discontinued` | Nhập lại | `selling` (B1-06) |
| 6 | Sale | Gọi tạm ngừng | 403 (B1-01q) |
| 7 | Sản phẩm cha 6 SKU | Tạm ngừng ở cha | Thao tác hàng loạt; nhãn cha "Tạm ngừng 6/6" |

### US-SP-07 Lưu trữ, khôi phục sản phẩm

**Là** Admin, **tôi muốn** lưu trữ mẫu đã bỏ hẳn, **để** danh sách gọn mà lịch sử chứng từ vẫn còn.

- Route: `/c/:companyId/catalog/products/:id`. API: `DELETE /catalog/products/:id` (lưu trữ); khôi phục **chưa có**.
- Quyền: `catalog.product.manage`.
- Căn cứ: `25` §5.1 "Điều kiện lưu trữ", N8. Ca kiểm thử: B1-07, B1-07g, B1-08.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | SKU `discontinued`, tồn = 0, không đơn mở | Lưu trữ | `archived`; gỡ mọi listing; ẩn khỏi danh sách (B1-07) |
| 2 | Còn tồn hoặc đơn mở | Lưu trữ | 409 `archive_blocked`, liệt kê lý do chặn (B1-07g) |
| 3 | SKU `archived` | Khôi phục | `discontinued` (B1-08) |
| 4 | SKU `archived` | Hàng hoàn về | Tự khôi phục `discontinued`, bật cờ Cần xử lý |
| 5 | SKU `Chờ hoàn thiện` chưa có ở chứng từ nào | Xoá | Xoá hẳn được |
| 6 | SKU đã có chứng từ | Xoá | Chỉ lưu trữ được |

### US-SP-08 Tìm và lọc sản phẩm theo nhãn

**Là** nhân viên, **tôi muốn** tìm sản phẩm và lọc theo nhãn, **để** biết ngay mặt hàng nào đang bán, đang lỗi trên sàn, hay còn thiếu thông tin.

- Route: `/c/:companyId/catalog` (`ProductListPage`). API: `GET /catalog/products`.
- Quyền: `catalog.product.view` (mọi vai trò có sẵn).
- Căn cứ: `25` §5.1 "Hiển thị".

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | SKU `selling`, có listing `live` | Xem | Nhãn chính "Đang bán" |
| 2 | Có listing `live` và một listing `rejected` | Xem | Nhãn chính "Đang bán", nhãn phụ "Có lỗi" |
| 3 | Cha có 4/6 SKU đang bán | Xem | "Đang bán 4/6" |
| 4 | Mọi SKU `archived` | Xem danh sách mặc định | Cha không hiện |
| 5 | Sale | Mở sản phẩm | Không thấy giá vốn (chỉ CEO có `inventory.cost.view`) |

### US-SP-09 Bảng giá

**Là** Admin, **tôi muốn** lập bảng giá và sửa giá hàng loạt, **để** Sale báo giá đơn tạo tay đúng một mức.

- Route: `/c/:companyId/pricing`, `/c/:companyId/pricing/:pricelistId` (`PricelistListPage`, `PricelistDetailPage`, `BulkPriceDialog`). API: **BE chưa có**.
- Quyền: `pricing.pricelist.manage`; Sale có `pricing.pricelist.view`.
- Cần nhóm chốt: bảng giá dùng cho đơn tạo tay, còn giá niêm yết trên sàn đi theo bộ lọc giá (US-SP-10). Nếu MVP không cần bảng giá riêng thì đưa story này xuống "Ngoài phạm vi".

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Bảng giá "Sỉ" | Tăng 5% cho cả danh mục | Xem trước giá mới, xác nhận mới lưu |
| 2 | Sale | Mở bảng giá | Xem được, không sửa được |
| 3 | Sale tạo đơn tay cho khách sỉ | Chọn bảng giá "Sỉ" | Giá dòng đơn lấy theo bảng |

### US-SP-10 Xem trước giá niêm yết theo gian hàng

**Là** Admin, **tôi muốn** nhập một giá muốn thực nhận và xem giá niêm yết từng gian hàng, **để** không bán lỗ vì phí sàn.

- Route: bước xem trước khi đẩy lên sàn (story GH), và tab giá ở trang sản phẩm. **Chưa có.**
- Quyền: `channel.listing.manage` để đẩy; cấu hình phí theo `finance.config.*` (TI).
- Căn cứ: `25` §6.2, E17, E18.
- Ràng buộc quyền: Admin không có `inventory.cost.view`, nên màn chỉ hiện "dưới đáy" hay "qua đáy", **không hiện giá vốn và con số đáy**.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Giá muốn bán 200.000, gian hàng A phí 14% + 3.000, đuôi làm tròn 9.000 | Xem trước | Giá niêm yết 239.000, thực nhận ≈ 202.540 (`25` §6.2 ví dụ) |
| 2 | Giá vốn 150.000, biên tối thiểu 10% | Ghi đè tay 195.000 ở gian hàng A | Thực nhận 164.700 < đáy 165.000: dòng bị chặn |
| 3 | Hộ kinh doanh | Xem trước | Tổng phí % cộng 1,5% thuế sàn khấu trừ |
| 4 | Tổng phí % > 50% | Xem trước | Cảnh báo có thể nhập nhầm |
| 5 | Admin | Muốn hạ phí để lọt giá thấp | Không sửa được cấu hình phí trực tiếp; phải qua phiên bản CEO duyệt (TI) |
| 6 | Giá niêm yết đã lưu | Xem chi tiết | Kèm phiên bản cấu hình phí đã dùng |

### US-SP-11 Cảnh báo listing rơi dưới đáy khi giá vốn đổi

**Là** Admin, **tôi muốn** được báo khi giá vốn tăng làm listing đang bán thấp hơn đáy, **để** duyệt giá mới trước khi bán lỗ.

- Route: `/c/:companyId/catalog`, Việc cần làm ở trang chủ. **Chưa có.**
- Căn cứ: `25` §6.2 "Khi đầu vào đổi", E19.

| # | Cho | Khi | Thì |
|---|---|---|---|
| 1 | Listing đang bán qua đáy | Phiếu nhận ghi sổ làm giá vốn bình quân tăng, listing rơi dưới đáy | Cảnh báo và đề xuất giá mới; **không tự đổi giá** |
| 2 | Đổi giá muốn bán hoặc cấu hình phí | Lưu | Chạy lại bộ lọc, ra giá mới chờ xác nhận (GH) |
