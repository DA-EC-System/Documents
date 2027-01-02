# Vòng đời hàng hoá: bản lý tưởng cho MVP

Bản thiết kế đích, kế thừa `Documents/24-flow-mvp-moi.md` và sửa các chỗ hở ghi ở đó. Đây là bản ý tưởng, chưa đối chiếu code. Bản này đã qua ba vòng review độc lập; phần đơn và kiện tách riêng được review lại thêm ba vòng.

## 0. Phạm vi và nguyên tắc

**Phạm vi MVP:**
- Nền tảng cho nhiều công ty dùng chung; dữ liệu mỗi công ty tách riêng (`19-mo-hinh-du-lieu.md` mục 2, RLS). Mỗi công ty một kho.
- Đơn và kiện tách riêng; một đơn có thể nhiều kiện. App chỉ tự lập một kiện mỗi đơn, nhận nhiều kiện khi sàn đã chia (8).
- Tiền tính bằng VND.
- Bán trên Lazada (sàn thật đầu tiên, gọi được API từ 27/10/2026) và TikTok Shop (thuộc MVP, chốt 03/11/2026); Shopee để sau; thiết kế để thêm sàn khác được (checklist: `tich-hop-san/README.md`).
- Dòng tiền và đối soát (mục 10) thuộc MVP trọn vẹn, kể cả khớp quyết toán, xuất chứng từ kế toán, dự báo dòng tiền (chốt 26/10/2026). Danh sách chức năng và tiến độ: `so-do-vong-doi/chuc-nang-vong-doi.html`.
- Những phần chừa chỗ cho sau MVP: xem mục 13.

| # | Nguyên tắc | Hệ quả |
|---|---|---|
| N1 | Mỗi đối tượng có **một máy trạng thái riêng** | Sản phẩm không mang trạng thái của đơn |
| N2 | **Tồn là con số**. Chỉ module tồn kho được đổi; mỗi lần đổi là một dòng thẻ kho, có loại phiếu và chứng từ gốc | Không ai sửa tay số tồn |
| N3 | **Chứng từ đã ghi sổ không sửa**. Sai thì lập phiếu kiểm kê có ghi chú | Lịch sử luôn truy được |
| N4 | Mỗi lần chuyển trạng thái đều kiểm điều kiện, ghi lịch sử (ai, lúc nào, từ, tới, lý do) và phát sự kiện | Chuyển sai luồng bị từ chối rõ ràng |
| N5 | Mọi thao tác ghi, dù từ người hay từ sàn, đều **chống trùng**: thao tác của người mang `version` (khoá lạc quan, N7); dữ liệu sàn có ràng buộc duy nhất theo mã của sàn; việc nền có khoá chống chạy đôi; bên nhận sự kiện ghi sự kiện đã xử lý (`19-mo-hinh-du-lieu.md` D5). Sự kiện phát ra qua **outbox** (ghi cùng giao dịch, gửi ít nhất một lần) | Bấm hai lần hay dữ liệu sàn tới hai lần thì kết quả như một lần. Lệnh tạo mới (`POST` lập phiếu) chưa có `version`: FE khoá nút trong lúc gửi; lỡ ra hai bản nháp thì huỷ một bản |
| N6 | **Sàn** là nguồn sự thật cho trạng thái giao vận của đơn và kiện sàn. **App** là nguồn sự thật cho tồn và giá | Đơn chạy theo sàn; tồn và giá do app đẩy lên, có điều kiện an toàn (6.5) |
| N7 | Sửa đồng thời dùng khoá lạc quan (`version`) | Người sửa sau nhận lỗi 409 kèm bản mới nhất |
| N8 | Dữ liệu đã có trong chứng từ thì không xoá, chỉ lưu trữ | Không xoá sản phẩm, NCC, gian hàng đã có giao dịch. Ngoại lệ: gian hàng đã ngắt, không có dữ liệu tiền (sổ tiền, đối soát, chứng từ, thanh toán): CEO xoá được kèm đơn, kiện, yêu cầu trả (commerio-backend#398, chốt 19/11/2026); phiếu kho đã ghi sổ và thẻ kho giữ lại |
| N9 | **Quy tắc người duyệt khác người làm bắt buộc**: không một người nào đi trọn một vòng tiền–hàng | Xem mục 11 |

## 1. Bức tranh tổng

```
 [A] Đề nghị nhập ──CEO duyệt──▶ Đặt NCC ──hàng về──▶ [B] Nhận hàng ──ghi sổ──▶ tồn tăng
      ▲                                                                          │
      │ số có thể bán + đang về − còn thiếu cho đơn ≤ ngưỡng                                  ▼
 [G] Gợi ý nhập lại ◀── số có thể bán giảm ── [E] Đơn bán ◀─ lấy đơn ─ [D] Đăng sàn ◀─ [C] Hoàn thiện SP
                                              │
                                              ▼
                       [F] Kiện: giữ hàng ─▶ đóng gói ─▶ bàn giao ─▶ giao   (đơn hoàn tất khi mọi kiện dừng)
                            nhánh: huỷ, giao thất bại, thất lạc, trả hàng ─▶ kiểm hàng hoàn ─▶ tồn
```

**[C] nối sau [B]** (đổi 22/11/2026, Thành chốt): sản phẩm mới (sản phẩm cha và SKU `Chờ hoàn thiện`) được tạo khi **ghi sổ phiếu nhận**, không phải khi đề nghị nhập được duyệt; hoàn thiện sản phẩm và đăng sản phẩm là hai bước riêng sau đó. Trong lúc chờ hàng về, nội dung của sản phẩm mới **soạn trước được** trên đề nghị nhập (không bắt buộc), đủ mọi thứ của bước hoàn thiện: mô tả, thương hiệu, xuất xứ, ảnh, bảng kích cỡ, thuộc tính sản phẩm, ảnh theo giá trị thuộc tính biến thể (ảnh theo màu), và theo từng biến thể: giá chuẩn, giá muốn bán, cân nặng và kích thước gói, ngưỡng tồn (nhập một số chung cho cả sản phẩm, sửa riêng từng biến thể được); ghi sổ phiếu nhận thì app chép sang sản phẩm và SKU vừa tạo, soạn đủ thì hàng về là đăng được ngay (22/11/2026, Thành chọn). ~~Sản phẩm mới được tạo ngay khi đề nghị nhập được duyệt. Nhân viên điền thông tin sản phẩm trong lúc chờ hàng về.~~ Luồng từng bước: `29-luong-san-pham.md`.

## 2. Các đối tượng

| Đối tượng | Một bản ghi là | Mục |
|---|---|---|
| Đề nghị nhập | Một lần xin nhập hàng: nhiều dòng, một nhà cung cấp | 3 |
| Phiếu nhận | Một đợt NCC giao hàng của một đề nghị nhập: lập khi hàng tới, kiểm xong thì ghi sổ, rồi theo dõi chỗ lệch với NCC | 4.1 |
| Phiếu trả NCC | Hàng lỗi do NCC phát hiện sau khi đã nhận, trả lại nhà cung cấp | 4.3 |
| Sản phẩm cha | Một mặt hàng, gom các biến thể của nó (màu, size…) | 5.4 |
| Sản phẩm (SKU) | Một biến thể bán được; thuộc đúng một sản phẩm cha | 5 |
| Gian hàng | Một shop đã kết nối trên một sàn | 6.1 |
| Listing | Một SKU trên một gian hàng (một phân loại của sản phẩm trên sàn) | 6.4 |
| Bảng ghép SKU | Ánh xạ SKU của sàn sang SKU của app, hoặc sang "không quản tồn" | 8.1 |
| Tồn | Các con số theo SKU; không có trạng thái riêng, chỉ có trạng thái suy ra | 7 |
| Phiếu kho khác | Kiểm kê, xuất huỷ, chuyển chờ xử lý, kiểm hàng hoàn | 7.3 |
| Đơn bán | Một đơn kéo về từ sàn: phần của khách (dòng, tiền, huỷ) | 8.2 |
| Kiện | Một gói hàng đi chung **một mã vận đơn**, gồm nhiều món từ một hoặc nhiều dòng của **một đơn**. Đơn vị để giữ hàng, đóng gói, bàn giao, giao, hoàn. Sàn gộp nhiều đơn vào một gói thì mỗi đơn vẫn có kiện riêng, dùng chung mã vận đơn (8.1) | 8.3 |
| Yêu cầu trả hàng | Một lần khách trả hàng sau khi đã nhận | 9 |
| Sổ thu chi | Các khoản tiền theo đơn và theo gian hàng: ước tính trước, thay bằng số quyết toán của sàn sau | 10 |

**Kiện về** (hàng quay lại kho) không phải đối tượng riêng: hoàn trước khi khách nhận là nhánh `returning` của kiện đi; trả sau khi nhận đi theo yêu cầu trả (8.4 quy tắc 6). Số được tính luôn là **số quét thực tế**, không phải số trên đơn.

## 3. Đề nghị nhập [A]

Gộp "yêu cầu nhập" và "đơn mua" thành **một chứng từ, gắn với một nhà cung cấp**.

### 3.1 Trạng thái

| Mã | Tên | Nghĩa | Kết thúc? |
|---|---|---|---|
| `draft` | Nháp | Đang soạn, sửa tự do | |
| `pending_approval` | Chờ duyệt | Đã gửi CEO, khoá sửa | |
| `changes_requested` | Cần chỉnh sửa | CEO trả về kèm lý do | |
| `rejected` | Đã từ chối | CEO không duyệt | ✔ |
| `approved` | Đã duyệt | Được phép đặt hàng, chưa gửi NCC | |
| `ordered` | **Đã đặt hàng** | Đã đặt NCC, có ngày giao dự kiến | |
| `partially_received` | Đã nhận một phần | Đã có phiếu nhận, nhưng còn dòng chưa nhận xong | |
| `received` | Đã nhận đủ | Mọi dòng có `còn chờ = 0` | ✔ |
| `closed_short` | Đã đóng (thiếu hàng) | CEO quyết định không chờ phần còn thiếu | ✔ |
| `cancelled` | Đã huỷ | Huỷ trước khi có phiếu nhận nào (không tính phiếu đã huỷ) | ✔ |

**Số theo từng dòng:**

```
còn chờ = số đặt − đã nhận − đã đóng do giao thiếu      (luôn ≥ 0)
```

**Giá nhập chốt cứng.** Giá trên dòng đề nghị là giá đã thoả thuận hoặc ký hợp đồng với NCC trước khi lập đề nghị. Sau khi duyệt, giá không đổi và là giá vốn của hàng nhận về (7.1).

**Đang về của SKU** = tổng `còn chờ` của các dòng thuộc những đề nghị đang ở `ordered` hoặc `partially_received`. Số này **tính lại từ nguồn**, không cộng trừ tay, nên không thể lệch. Dòng sản phẩm mới chưa có SKU tới lần ghi sổ phiếu nhận đầu tiên (4.2): tới lúc đó đang về chỉ hiện theo dòng đề nghị, từ lúc có SKU thì tính vào SKU như mọi dòng (thêm 22/11/2026).

### 3.2 Chuyển trạng thái

| Từ → Tới | Ai | Điều kiện | Tác động |
|---|---|---|---|
| `draft` → `pending_approval` | Người lập | Có NCC và ít nhất 1 dòng. Mỗi dòng có: SKU (có sẵn, hoặc "sản phẩm mới" kèm tên, giá trị phân loại và sản phẩm cha có sẵn hoặc mới), số lượng > 0, giá nhập > 0 | Báo CEO |
| `pending_approval` → `draft` | Người lập | Rút lại để sửa | |
| `pending_approval` → `approved` | CEO | Người duyệt khác người lập (trừ ngoại lệ ở mục 11). CEO được **loại từng dòng** kèm lý do nhưng không sửa số; sau khi loại phải còn ít nhất 1 dòng | ~~Dòng "sản phẩm mới" sinh ra SKU; các dòng chung một sản phẩm cha mới sinh ra một sản phẩm cha (5.4)~~ Chốt giá. Dòng "sản phẩm mới" **chưa** sinh SKU; hệ thống kiểm trước được không (tên cha chưa bị dùng, tổ hợp không trùng, SKU sinh ra không quá dài). SKU và sản phẩm cha sinh khi ghi sổ phiếu nhận (4.2; đổi 22/11/2026) |
| `pending_approval` → `changes_requested` | CEO | Bắt buộc ghi lý do | |
| `changes_requested` → `pending_approval` | Người lập | | |
| `pending_approval` → `rejected` | CEO | Bắt buộc ghi lý do | |
| `approved` → `ordered` | Người có quyền mua | Có ngày giao dự kiến; mã đơn NCC nếu có | Đang về tăng |
| `draft`, `changes_requested`, `pending_approval` → `cancelled` | Người lập | | |
| `approved`, `ordered` → `cancelled` | CEO | Chưa có phiếu nhận nào (không tính phiếu đã huỷ); bắt buộc ghi lý do | Đang về giảm (nếu đã `ordered`). ~~Sản phẩm mới chưa có chứng từ nào khác thì gợi ý lưu trữ~~ Dòng sản phẩm mới chưa sinh SKU nên không để lại sản phẩm mồ côi (22/11/2026) |
| `ordered` → `partially_received` | Hệ thống | Có phiếu nhận và vẫn còn dòng `còn chờ > 0` | |
| `ordered`, `partially_received` → `received` | Hệ thống | Mọi dòng có `còn chờ = 0` | |
| `partially_received` → `closed_short` | CEO | Bắt buộc ghi lý do. Bị chặn khi còn phiếu nhận Đang kiểm hàng | Mỗi dòng cộng `còn chờ` vào `đã đóng do giao thiếu`, nên đang về giảm đúng phần đó. Phiếu nhận còn ở "Thiếu hàng, chờ xử lý" tự sang Đã xử lý thiếu, kết quả "đóng do giao thiếu" (4.1) |

**Khi cần đổi số lượng hoặc giá sau khi duyệt** (không có phiếu điều chỉnh riêng):
- **Trước `ordered`:** CEO huỷ đề nghị, người lập lập đề nghị mới.
- **Sau `ordered`:**
  - NCC giao ít hơn: nhận theo số thực, rồi CEO đóng do giao thiếu.
  - NCC giao nhiều hơn: không nhận phần thừa.
  - NCC đòi đổi giá: không sửa giá trên đề nghị. Phần còn chờ thì CEO đóng do giao thiếu (hoặc huỷ nếu chưa nhận lần nào), rồi lập đề nghị mới theo giá mới.

## 4. Nhận hàng [B]

### 4.1 Phiếu nhận

Mỗi đợt NCC giao là một **phiếu nhận**, gắn với đề nghị đang ở `ordered` hoặc `partially_received`. Một đề nghị có thể có nhiều phiếu nhận. Kho lập phiếu khi hàng tới, kiểm xong thì ghi sổ một lần. Sau khi ghi sổ, vòng đời của phiếu chỉ theo dõi chỗ lệch với NCC, không ảnh hưởng tồn.

**Hai cách giao:**

| Cách | Khi nào | Xử lý lúc giao |
|---|---|---|
| Người giao chờ kiểm | Đơn nhỏ; NCC là cá nhân, hộ kinh doanh; shipper đứng đợi | Kho kiểm từng món ngay. Lỗi, sai mẫu, thừa: trả người giao ngay. Kiểm xong ghi sổ luôn; phiếu ở Đang kiểm hàng chỉ vài phút |
| Người giao rời đi | Lô lớn, nhiều thùng | Chỉ đếm số thùng, ký biên bản theo số thùng rồi người giao đi. Kho kiểm chi tiết sau, trong hạn 24 giờ. Lỗi, sai mẫu: **giữ lại**, ghi số lỗi. Mở thùng thì chụp ảnh hoặc quay video làm bằng chứng |

**Mỗi dòng ghi:**

| Số | Nghĩa |
|---|---|
| Số NCC báo giao | Theo phiếu giao của NCC. Không có phiếu thì lấy số người giao khai, ghi chú "không có phiếu" |
| Số nhận | Hàng đạt, vào tồn thực |
| Số lỗi giữ lại | Lỗi, sai mẫu phát hiện khi người giao đã đi; kèm lý do. Vào chờ xử lý |
| Số trả lại tại chỗ | Trả người giao ngay, kèm lý do: lỗi, sai mẫu~~, thừa~~ (từ 02/01/2027 màn hình không ghi phần thừa vào đây, xem E6). Chỉ có khi người giao còn đó |
| Thiếu so với phiếu giao | Tự tính: `max(0, báo giao − nhận − lỗi giữ lại − trả lại)` |

**Cách nhập trên màn hình** (Thành chốt 02/01/2027; số lưu và API giữ nguyên): người kiểm nhập số NCC báo giao, tổng **Hàng lỗi** và **Trong đó trả ngay** (không quá tổng lỗi). Lỗi giữ lại = tổng lỗi − trả ngay. Số nhận tự tính = báo giao − tổng lỗi; đếm được ít hơn phiếu giao thì sửa tay, phần còn lại là thiếu. Phần `còn chờ` chưa có trên phiếu giao lần này chỉ hiện để xem ("NCC còn giao sau"), không tính là thiếu. Người giao đã đi thì ô trả ngay bị khoá, số đã nhập chuyển sang lỗi giữ lại.

Không ghi giá: giá lấy từ dòng đề nghị (3.1).

Ràng buộc: `số nhận + số lỗi giữ lại ≤ còn chờ` của dòng. Kiểm lúc ghi sổ, trong giao dịch có khoá dòng đề nghị, nên hai phiếu đang kiểm song song không thể cùng vượt `còn chờ`.

**Trạng thái phiếu nhận:**

| Mã | Tên | Nghĩa | Kết thúc? |
|---|---|---|---|
| `counting` | Đang kiểm hàng | Hàng đã tới, đang kiểm. Chưa đổi tồn, hàng chưa bán được; đang về vẫn tính phần này. Sửa số tự do | |
| `matched` | Đã nhập kho | Đã ghi sổ; mọi dòng có thiếu so với phiếu giao = 0, kể cả khi có hàng lỗi hoặc trả lại | ✔ |
| `short` | Thiếu hàng, chờ xử lý | Đã ghi sổ; có dòng thiếu so với phiếu giao > 0. Chờ kho làm việc với NCC | |
| `resolved` | Đã xử lý thiếu | Đã ghi kết quả làm việc với NCC | ✔ |
| `cancelled` | Đã huỷ | Lập nhầm, không tác động tồn | ✔ |

| Từ → Tới | Ai | Điều kiện | Tác động |
|---|---|---|---|
| (lập) → `counting` | Kho | Hàng tới; đề nghị ở `ordered` hoặc `partially_received`. Lưu ảnh phiếu giao, biên bản có chữ ký người giao (theo số thùng nếu người giao không chờ) | |
| `counting` → `matched` / `short` | Kho | Ghi sổ. Người ghi khác người lập đề nghị (11). Kiểm ràng buộc `còn chờ` | Tác động ở 4.2. Vào `short` thì báo kho và CEO |
| `counting` → `cancelled` | Kho | Chỉ khi lập nhầm (sai đề nghị, trùng phiếu); bắt buộc ghi lý do. Hàng thật đã tới thì phải có phiếu nhận đúng thay thế | |
| `short` → `resolved` | Kho hoặc CEO | Bắt buộc chọn kết quả: giao bù (tham chiếu phiếu nhận giao bù), đóng do giao thiếu, NCC nhận sai phiếu; kèm ghi chú | Lưu người xử lý, thời điểm. Không đổi `còn chờ` |
| `short` → `resolved` | Hệ thống | Đề nghị sang `received` (giao bù đủ) hoặc `closed_short` | Kết quả tự điền: "giao bù" hoặc "đóng do giao thiếu" |

- **Đang kiểm hàng quá 24 giờ** kể từ lúc lập thì nhắc kho và CEO (8.5).
- Khi còn phiếu Đang kiểm hàng, đề nghị **không được huỷ hoặc đóng do giao thiếu**: hàng đã ở trong kho, phải ghi sổ trước.
- **Cờ "NCC giao thiếu" trên đề nghị** không lưu riêng: suy ra từ việc còn phiếu nhận ở `short`. Danh sách đề nghị lọc được theo cờ này.
- Phiếu nhận giao bù được chọn phiếu `short` mà nó bù để tham chiếu; việc chuyển phiếu cũ sang `resolved` vẫn do người xử lý làm, trừ khi đề nghị tự sang `received`.

**Theo dõi NCC:** báo cáo theo NCC đếm số phiếu nhận từng ở `short`, số phiếu có hàng lỗi hoặc trả lại và tỉ lệ hàng lỗi, dùng để đánh giá NCC.

Phiếu nhận là chứng từ: lưu người nhận, thời điểm hàng tới, thời điểm ghi sổ, các số trên từng dòng, ảnh phiếu giao, biên bản giao nhận có chữ ký người giao, ảnh hoặc video mở thùng (bắt buộc khi có lỗi hoặc thiếu mà người giao đã đi). Dùng để đối chiếu với NCC và làm chứng từ chi phí (10.4). MVP lưu ảnh và PDF, chưa lưu video (21 §14.3; mục 13).

### 4.2 Khi ghi sổ

| Phần | Xử lý |
|---|---|
| Dòng sản phẩm mới (thêm 22/11/2026) | Làm **trước** các dòng dưới, trong cùng giao dịch. Lần ghi sổ đầu tiên có số nhận hoặc lỗi giữ lại > 0 của dòng: sinh SKU `Chờ hoàn thiện` (`selling`) theo tên, giá trị phân loại trên dòng; các dòng cùng một sản phẩm cha mới của đề nghị sinh chung **một** sản phẩm cha (5.4), dòng chưa nhận gì thì thêm SKU vào cha đó ở lần nhận sau. Gắn SKU vào dòng đề nghị và dòng phiếu nhận. Cha mới có bản soạn trước thì chép bản soạn sang cha (`21` mục 16.3 "Bản soạn trước"); giá trị không còn hợp lệ thì bỏ, ghi nhật ký, không chặn ghi sổ. Dòng không nhận được gì (đóng do giao thiếu, huỷ) thì không sinh gì. Chỉ có hàng lỗi giữ lại vẫn sinh, vì chờ xử lý và phiếu trả NCC cần SKU. SKU đã sinh không gỡ. Dữ liệu đổi sau lúc duyệt: cha có sẵn vừa có SKU đúng tổ hợp thì dùng SKU đó, ghi nhật ký; tên cha mới vừa bị sản phẩm khác dùng thì chặn ghi sổ, báo đúng dòng, đổi tên sản phẩm kia rồi ghi sổ lại (`21` mục 16.3) |
| Nhận | Tồn thực tăng, `còn chờ` giảm. Tính lại giá vốn theo giá dòng đề nghị (7.1) |
| Lỗi giữ lại | Chờ xử lý tăng, `còn chờ` giảm; giá trên chờ xử lý theo giá dòng đề nghị, không vào giá vốn bình quân. **Tự sinh phiếu trả NCC** ở `draft`, tham chiếu phiếu nhận (4.3) |
| Trả lại tại chỗ, thiếu so với phiếu giao | Không đổi tồn; vẫn trong `còn chờ`. Thiếu > 0 thì phiếu nhận ở `short` (4.1) |
| Còn dòng `còn chờ > 0` | Đề nghị ở lại hoặc sang `partially_received`; hết thì sang `received` |

Khoản phải trả NCC tính theo **số nhận + số lỗi giữ lại** của phiếu (10.1). Phần lỗi lấy lại qua phiếu trả NCC: NCC hoàn tiền hoặc bù hàng.

**Ghi sổ nhầm số:**
- Không đảo phiếu nhận.
- Lập **phiếu kiểm kê** ghi chú tham chiếu phiếu nhận gốc; CEO duyệt. Phiếu kiểm kê sửa tồn thực hoặc chờ xử lý.
- `còn chờ` và giá vốn giữ nguyên.
- Phần NCC còn giao thêm thì lập đề nghị mới.

**Ngay sau khi ghi sổ**, theo thứ tự:
1. Phân hàng cho các kiện `backordered` của SKU (7.4). Thứ tự "phân hàng cho kiện trước, cập nhật tồn lên sàn sau" áp cho **mọi** biến động làm số có thể bán tăng, không riêng nhận hàng.
2. Phần còn lại là số có thể bán mới, đẩy lên sàn (6.5).
3. Sản phẩm chưa hoàn thiện vẫn được ghi sổ; trang tổng quan báo "có tồn mà chưa bán".
4. Giá vốn đổi thì kiểm lại giá thấp nhất các listing đang bán (6.2).

### 4.3 Phiếu trả NCC

**Nguồn:** hàng lỗi do NCC mà không trả được người giao ngay: lỗi giữ lại khi kiểm sau lúc người giao đã đi (**tự sinh** khi ghi phiếu nhận, 4.2), thấy trên kệ hoặc lúc nhặt hàng (phiếu chuyển chờ xử lý), khách trả vì lỗi sản xuất (9), hoặc CEO từ chối xuất huỷ (7.3). Hàng lỗi khi người giao còn đó thì trả ngay, không cần phiếu (4.1).

| Mã | Tên | Tác động |
|---|---|---|
| `draft` | Nháp | Hàng nằm ở chờ xử lý |
| `pending_approval` | Chờ duyệt | CEO duyệt, hoặc trả về `draft` kèm lý do |
| `sent` | Đã gửi NCC | Chờ xử lý giảm |
| `refunded` | NCC đã hoàn tiền | Kết thúc; **bắt buộc ghi số tiền** |
| `replaced` | NCC đã đổi hàng | Kết thúc. Lập đề nghị nhập mới có liên kết, giá bằng giá dòng gốc; đi lại luồng [A] |
| `returned_to_us` | NCC từ chối nhận | Kết thúc. Hàng hoàn chờ xử lý; xử lý tiếp bằng phiếu xuất huỷ (7.3), CEO từ chối xuất huỷ thì nhập lại tồn |
| `cancelled` | Đã huỷ | Xem điều kiện bên dưới |

**Chuyển trạng thái:**

```
draft → pending_approval (⇄ draft) → sent → refunded | replaced | returned_to_us
```

**Ai làm:**
- Mọi phiếu cần CEO duyệt, vì hàng rời khỏi sổ qua đường này. Duyệt và gửi là **một bước** (`pending_approval → sent`, chốt 30/10/2026): hàng lỗi nằm ở chờ xử lý, không bán được, nên lệch vài ngày tới lúc hàng thật rời kho chỉ ảnh hưởng con số chờ xử lý.
- **Kết quả** (`refunded`, `replaced`, `returned_to_us`) do kho hoặc CEO xác nhận, **khác người gửi**.
- Huỷ phiếu: CEO.
- `sent` quá 14 ngày chưa có kết quả thì nhắc (8.5).

**Huỷ phiếu:**
- Được huỷ từ `draft` hoặc `pending_approval` (chốt 30/10/2026: `returned_to_us` là kết thúc, không huỷ).
- Khi huỷ, **bắt buộc chọn** cách xử lý hàng đang ở chờ xử lý:
  - Nhập lại tồn (vẫn bán được). Giá vốn theo giá vốn bình quân hiện tại; hàng nguồn từ khách trả thì theo giá vốn trên dòng kiện (7.1).
  - Hoặc lập phiếu xuất huỷ (cần CEO duyệt).

## 5. Sản phẩm [C]

### 5.1 Ba lớp trạng thái

Sản phẩm có ba lớp trạng thái riêng, để không mâu thuẫn với listing.

**1. Độ hoàn thiện** (hệ thống tự tính):
- `Chờ hoàn thiện`: thiếu trường bắt buộc chung.
- `Sẵn sàng`: đủ trường bắt buộc chung, gồm cả thông số bắt buộc của mẫu danh mục sản phẩm (5.2; thêm 21/11/2026). Thiếu thuộc tính "Cần cho Sẵn sàng" (UI trước ghi "Bắt buộc") không chặn lưu, không chặn đăng (24/11/2026).
- Thiếu không chặn lưu (sản phẩm sinh khi ghi sổ phiếu nhận, từ SKU sàn chưa có thông số); chặn đẩy như mọi trường chung (6.3 bước 1), không chặn ghép listing có sẵn (quy tắc khác dưới).

**2. Trạng thái kinh doanh** (được lưu):

SKU mới luôn ở `selling`, dù sinh ra khi ghi sổ phiếu nhận (dòng sản phẩm mới của đề nghị nhập; đổi 22/11/2026, trước đây là lúc CEO duyệt đề nghị) hay do Admin tạo tay. Không ai phải chọn trạng thái lúc tạo. Ba trạng thái còn lại chỉ dùng **về sau**, khi muốn tạm dừng bán, thôi nhập, hoặc bỏ hẳn mẫu.

| Mã | Tên | Nghĩa |
|---|---|---|
| `selling` | Đang kinh doanh | Mặc định |
| `paused` | Đang tạm ngừng bán | Mọi listing `live` chuyển `hidden`. Listing nào lên `live` trong lúc tạm ngừng thì tự ẩn ngay. Vẫn nhận hàng. Rời `paused` (sang `selling` hoặc `discontinued`) thì listing `hidden` → `live` |
| `discontinued` | Đã ngừng nhập | Vẫn bán hết tồn; không gợi ý nhập, không cho lập đề nghị nhập mới |
| `archived` | Đã lưu trữ | Gỡ mọi listing, ẩn khỏi danh sách |

Các chuyển:
- `selling` ⇄ `paused`
- `selling`, `paused` ⇄ `discontinued`
- `discontinued` → `archived`
- `archived` → `discontinued` (khôi phục)

**Điều kiện lưu trữ** (Admin bấm, hoặc hệ thống tự làm):
- Tồn thực, đang về và chờ xử lý đều = 0.
- Không có đơn mở, yêu cầu trả đang mở, phiếu trả NCC chưa kết thúc, hay listing đang `pushing`.
- Hàng về sau khi đã lưu trữ (yêu cầu trả tới muộn, hàng hoàn): sản phẩm tự khôi phục về `discontinued` và bật cờ Cần xử lý.

**3. Hiện diện trên sàn** (tính từ listing, không lưu):

| Giá trị | Khi |
|---|---|
| `Đang bán` | Có ít nhất một listing `live` |
| `Chờ sàn duyệt` | Có listing `pushing` hoặc `under_review`, chưa có `live` |
| `Listing lỗi` | Có listing `push_failed`, `rejected` hoặc `platform_hold` |
| `Chưa đăng bán` | Các trường hợp còn lại |

**Hiển thị:**
- **Nhãn chính** lấy theo thứ tự ưu tiên: Đã lưu trữ → Đã ngừng nhập → Đang tạm ngừng bán → Hiện diện trên sàn.
- `Chờ hoàn thiện` và `Listing lỗi` (khi đã có `Đang bán`) hiện thành **nhãn phụ**, nên không che nhau.

**Quy tắc khác:**
- Sản phẩm còn listing chưa gỡ thì không được xoá trống trường bắt buộc chung.
- Chỉ **xoá hẳn** được sản phẩm `Chờ hoàn thiện` chưa xuất hiện ở chứng từ nào.
- **Mã SKU không sửa được** sau khi đã có listing hoặc chứng từ.
- **Hết hàng không phải là trạng thái** (7.2).
- Ghép listing có sẵn (6.4) không phụ thuộc độ hoàn thiện. Sản phẩm thiếu thông tin vẫn bán; hệ thống nhắc hoàn thiện.

**Danh mục sản phẩm** (đổi 19/11/2026, thay danh mục nội bộ; tên UI theo `29-luong-san-pham.md` mục 2): phân loại để quản lý, lọc và đặt gợi ý giá, ngưỡng tồn trong app; một cấp, bắt buộc. Không ghép sang category sàn khi đẩy: category sàn chọn theo từng sản phẩm (6.3). Chỉ có **gợi ý một chiều** category sàn → danh mục chuẩn, dùng lúc tạo sản phẩm từ SKU sàn (thiết lập gian hàng, bước Danh mục sản phẩm); người dùng đổi được, không lưu liên kết ngược. Bảng gợi ý là dữ liệu chuẩn dùng chung của nền tảng (`21` mục 18.5) (đổi 24/11/2026). **Mẫu nhóm** (thêm 21/11/2026): mỗi nhóm có tối đa hai trục phân loại chuẩn (form tạo sản phẩm chọn sẵn, đổi được trước khi tạo) và danh sách thông số lấy từ thư viện thông số của công ty, mỗi thông số bắt buộc hoặc tuỳ chọn. Thông số là của sản phẩm cha (vd Chất liệu, Kiểu cổ); ánh xạ sang attribute của từng sàn đặt một lần trên thông số, nên đẩy lên sàn nào cũng tự điền (6.3). Đổi mẫu không sửa sản phẩm, chỉ đổi độ hoàn thiện; đổi nhóm của sản phẩm giữ giá trị thông số cũ. 12 nhóm có sẵn mang mẫu theo nghiên cứu thị trường. **Dữ liệu chuẩn của nền tảng** (22/11/2026, Thành chốt): 12 nhóm có sẵn, thư viện thông số, mẫu của chúng, bốn thuộc tính chuẩn (Màu sắc, Kích cỡ, Dung tích, Hương vị) và ánh xạ sang sàn của chúng là dữ liệu dùng chung mọi công ty, không chép riêng cho từng công ty. Nền tảng cập nhật một lần thì mọi công ty có ngay, kể cả công ty tạo từ trước. Công ty không sửa, xoá dữ liệu chuẩn, nhưng: thêm được thông số riêng vào mẫu của nhóm chuẩn (không bỏ được dòng của mẫu chuẩn); ẩn được nhóm chuẩn mình không bán; thêm được lựa chọn riêng vào thông số chuẩn và giá trị riêng vào thuộc tính chuẩn; ánh xạ được thông số và lựa chọn riêng của mình sang sàn. Ánh xạ của thông số chuẩn chỉ nền tảng sửa (`21-hop-dong-api-fe-be.md` mục 5.6). Lý do: dữ liệu chép theo công ty làm công ty tạo trước lần chép không có mẫu, và sửa dữ liệu chuẩn phải sửa từng bản sao. Công ty mới có sẵn 12 nhóm; người dùng tạo nhóm mới ngay trong form sản phẩm, đề nghị nhập; đổi nhóm của sản phẩm được, xoá nhóm phải chuyển hết sản phẩm sang nhóm khác. Mã SKU sinh theo **mẫu của công ty**, không theo nhóm. Lý do: trước đây công ty mới phải tạo danh mục trước mới thêm được sản phẩm, danh mục giữ quy tắc SKU nên không đổi danh mục được, còn category sàn đã chọn theo từng sản phẩm lúc đẩy (18/11/2026) nên danh mục nội bộ không còn dùng để lên sàn.

### 5.2 Thông tin bắt buộc

| Nhóm | Trường | Kiểm khi |
|---|---|---|
| Chung | Tên, SKU, danh mục sản phẩm, giá muốn bán, ngưỡng tồn, ít nhất 1 ảnh, ảnh phân loại: có thì phải đủ mọi giá trị đang dùng của thuộc tính gắn ảnh (5.4), cân nặng, kích thước gói, thông số đánh dấu bắt buộc trong mẫu nhóm hàng của sản phẩm (thêm 21/11/2026; chỉ thông số mà quy định nhãn hoặc mọi sàn đều đòi, `21-hop-dong-api-fe-be.md` mục 5.5) | Tính độ hoàn thiện |
| Theo sàn | ~~Danh mục sàn, các thuộc tính bắt buộc của danh mục đó~~ Category sàn (leaf), các attribute bắt buộc của category đó (kể cả bắt buộc theo điều kiện), ánh xạ trục phân loại sang sales attribute của sàn; số ảnh tối thiểu của sàn; sales attribute bắt buộc của category (có ở một số category Lazada), số trục không vượt số sàn cho ở category đó, ảnh phân loại đủ mọi giá trị nếu đã gắn (thêm 21/11/2026, `tich-hop-san/goi-thu-bien-the-thong-so.md`). App tự kiểm hết trước khi đẩy vì có sàn mỗi lần chỉ báo một lỗi | Bước xem trước khi đẩy lên sàn đó (6.3) |

Thiếu thông tin của sàn X thì chỉ chặn việc đẩy lên sàn X.

Category và attribute sàn là thông tin theo **sản phẩm cha × sàn** (đổi 18/11/2026, Thành chốt; thay ghép danh mục nội bộ sang danh mục sàn): chọn lúc đẩy sản phẩm lên sàn, hoặc đọc từ sản phẩm trên sàn khi ghép SKU có sẵn; mỗi sàn một bộ, mọi gian hàng của sàn dùng chung; lưu ở module channel (`channel.product_specs`, `19-mo-hinh-du-lieu.md` mục 3.3; route ở `21-hop-dong-api-fe-be.md` mục 18.5). Việc đẩy, quyền bán category (TikTok) và trạng thái listing vẫn tính theo gian hàng. Danh mục nội bộ không quyết định category sàn.

### 5.3 Hỗ trợ điền hàng loạt

- **Lấy sẵn từ đề nghị nhập:** tên, giá nhập, NCC, và bản soạn trước của sản phẩm mới nếu có (thêm 22/11/2026).
- **Giá muốn bán** = giá nhập × hệ số lãi (danh mục sản phẩm đặt riêng, không thì theo công ty; đổi 19/11/2026), có làm tròn.
- **Ngưỡng tồn:**
  - Có lịch sử bán: `tốc độ bán/ngày × số ngày chờ hàng + tồn an toàn`.
  - Sản phẩm mới: lấy mặc định theo danh mục sản phẩm, không thì theo công ty.
- SKU mới thêm vào sản phẩm cha có sẵn: lấy trường chung từ cha; cân nặng, kích thước, giá chép từ SKU anh em gần nhất.
- ~~Sản phẩm cha mới: chép thuộc tính và danh mục sàn từ sản phẩm cha cùng danh mục gần nhất.~~ (bỏ 18/11/2026) Category sàn: gợi ý bằng API gợi ý category của sàn theo tên và ảnh sản phẩm (Lazada `GetCategorySuggestion`, TikTok `Recommend Category`), người dùng chọn lúc đẩy; kèm category công ty đã dùng gần đây trên sàn đó (thêm 19/11/2026). Gợi ý theo sản phẩm tương tự làm sau.
- **Sản phẩm mới theo mẫu nhóm** (thêm 21/11/2026): chọn nhóm thì form chọn sẵn trục chuẩn và hiện thông số của nhóm; điền một lần, dùng cho mọi sàn. Category và attribute riêng của từng sàn không hỏi lúc tạo, mà ở tab sàn của trang sản phẩm hoặc lúc đẩy.
- Category sàn còn gợi ý thêm category mà sản phẩm **cùng danh mục sản phẩm** đã dùng trên sàn đó, xếp theo số sản phẩm (thêm 21/11/2026).
- Sửa nhiều sản phẩm cùng lúc dạng bảng tính, hoặc nhập từ file Excel. Bảng nhập số chạy như Excel (thêm 02/01/2027): kéo góc ô để chép nguyên giá trị sang dòng khác, Ctrl+D, dán từ Excel, Ctrl+Z hoàn tác; không dùng nút "áp cho tất cả" trên bảng.
- Giá trị gợi ý luôn hiện là "gợi ý"; người dùng xác nhận thì mới lưu.

### 5.4 Sản phẩm cha

Sản phẩm cha gom các SKU của cùng một mặt hàng, khác nhau ở phân loại. Ví dụ "Áo thun A" có 2 màu × 3 size là một sản phẩm cha với 6 SKU. Trên sàn, một sản phẩm cha là **một sản phẩm có nhiều phân loại**; mỗi SKU là một phân loại.

**Cấu trúc:**
- Mỗi SKU thuộc đúng một sản phẩm cha.
- Mặt hàng không có biến thể: sản phẩm cha có đúng một SKU, tạo tự động, giao diện không bắt người dùng nhìn thấy lớp cha.
- Tối đa **2 trục phân loại** (ví dụ màu, size), theo giới hạn của Lazada (`VARIATION_SIZE_LIMIT` 2; TikTok cho 3; ~~theo giới hạn chung của TikTok Shop và Shopee~~ sửa lý do 19/11/2026). Tên trục tối đa 15 ký tự, giá trị tối đa 20, mỗi trục tối đa 50 giá trị (luật Lazada, chặt hơn TikTok). ~~Trục tự đặt tên được cả hai sàn nhận (Lazada `customize: true`, TikTok tên sales attribute tự đặt)~~ Trục tự đặt tên chỉ một số sàn nhận: TikTok nhận (sàn sinh id mới), Lazada chỉ nhận trục là sale prop của category đã chọn và từ chối tên tự đặt (`BIZ_CHECK_SALEPROP_ATTRIBUTE_INVALID`; đo khi tạo sản phẩm thật 21/11/2026, `tich-hop-san/goi-thu-bien-the-thong-so.md`), nên trục phải ánh xạ sang sale prop của sàn (`21-hop-dong-api-fe-be.md` mục 18.8.3). Người mua chỉ lọc được theo Màu sắc, Kích cỡ chuẩn của sàn; vì vậy công ty có sẵn hai thuộc tính chuẩn sàn này và form tạo sản phẩm đưa chúng lên đầu. Mỗi SKU có một giá trị cho mỗi trục; không hai SKU trong cùng cha trùng tổ hợp giá trị.
- Mỗi sản phẩm cha có mã riêng, duy nhất, khoá sau khi có listing (giống mã SKU).

**Trường nằm ở đâu:**

| Ở sản phẩm cha (dùng chung) | Ở SKU (riêng từng biến thể) |
|---|---|
| Tên chung, mô tả, danh mục sản phẩm, xuất xứ, thương hiệu (dùng chung mọi sàn), thông số theo mẫu danh mục (dùng chung mọi sàn, thêm 21/11/2026), ảnh chung, trục phân loại, thuộc tính gắn ảnh, ảnh phân loại theo giá trị của thuộc tính gắn ảnh; category sàn và attribute sàn (một bộ mỗi sàn, lưu ở channel, 5.2; đổi 18/11/2026) | Mã SKU, giá trị phân loại, giá muốn bán, ngưỡng tồn, cân nặng, kích thước gói, ảnh phân loại (chỉ hiển thị, suy từ giá trị của SKU ở thuộc tính gắn ảnh) |

- **Ảnh phân loại** gắn vào giá trị của một trục do người dùng chọn (thuộc tính gắn ảnh, ví dụ Màu), không gắn vào từng SKU: áo 3 màu × 4 size có 3 ảnh, hai SKU cùng màu luôn cùng ảnh, thêm size mới không phải tải lại. Lý do: TikTok chỉ cho gắn ảnh vào một sales attribute và bắt đủ ảnh cho mọi giá trị của nó; Lazada chỉ nhận ảnh ở Variation1 (commerio-backend#340, chốt 18/11/2026). Đổi thuộc tính gắn ảnh thì bỏ hết ảnh của thuộc tính cũ, có hỏi xác nhận (`21-hop-dong-api-fe-be.md` mục 17.2).

- Tồn, giá vốn, giữ hàng, chứng từ và listing **vẫn tính theo SKU**. Sản phẩm cha không có số tồn riêng; màn hình chỉ cộng gộp để xem.
- Độ hoàn thiện (5.1): SKU `Sẵn sàng` khi đủ trường của nó **và** đủ trường chung của cha. Cha thiếu trường chung thì mọi SKU con cùng `Chờ hoàn thiện`.

**Trạng thái:**
- Sản phẩm cha **không có trạng thái lưu riêng**. Trạng thái kinh doanh vẫn đặt theo từng SKU (5.1).
- Thao tác trên cha (tạm ngừng, ngừng nhập, lưu trữ) là thao tác hàng loạt lên mọi SKU con, từng SKU vẫn phải qua điều kiện của nó.
- Nhãn hiển thị của cha suy ra từ con: mọi SKU `archived` thì cha ẩn khỏi danh sách; còn lại hiện nhãn của SKU "sống" nhất kèm số đếm, ví dụ "Đang bán 4/6".

**Sửa cấu trúc:**
- **Thêm biến thể:** thêm SKU vào cha. Cha đã có trên gian hàng nào thì SKU mới ở `not_listed` trên gian hàng đó; đẩy lên là thêm phân loại vào sản phẩm sẵn có trên sàn.
- **Bỏ biến thể:** lưu trữ SKU đó (5.1); listing của nó `delisted`, tức là gỡ phân loại khỏi sản phẩm trên sàn.
- **Đổi trục phân loại** (thêm, bớt, đổi tên trục): chỉ khi cha chưa có listing chưa `delisted`. Đã đăng thì lập sản phẩm cha mới, vì sàn thường không cho đổi cấu trúc phân loại của sản phẩm đang bán.
- **Đổi tên giá trị phân loại** (ví dụ "Xanh" thành "Xanh navy"): được; tính là sửa nội dung (6.4).
- **Chuyển SKU sang cha khác:** chỉ khi SKU chưa có listing chưa `delisted`. Tồn và chứng từ đi theo SKU.

## 6. Gian hàng, giá và đăng sàn [D]

### 6.1 Gian hàng

| Mã | Tên | Nghĩa |
|---|---|---|
| `connecting` | Chờ thiết lập | Đang qua bước OAuth |
| `active` | Đã kết nối | Đồng bộ bình thường |
| `needs_reauth` | Cần kết nối lại | Token hết hạn hoặc bị thu hồi. Dừng đồng bộ; việc cần đẩy nằm trong hàng chờ |
| `disconnected` | Đã ngắt kết nối | Dừng đồng bộ |

**Định danh:**
- Mỗi gian hàng xác định bằng cặp (sàn, mã shop của sàn).
- Kết nối lại cùng một shop thì dùng lại bản ghi cũ và về thẳng `active` (xem Kết nối lại). Riêng gian hàng chưa thiết lập xong (chưa có thời điểm bắt đầu lấy đơn) mà bị ngắt hoặc mất uỷ quyền thì `disconnected` hoặc `needs_reauth` → `connecting` để chạy thiết lập.

**Kết nối lần đầu:**
1. Kéo danh sách sản phẩm của shop và ghép listing có sẵn (6.4). SKU sàn chưa khớp SKU kho nào thì người dùng có thể **tạo SKU kho từ SKU sàn** (mã SKU kho là SKU người bán; tên, giá, ảnh lấy từ sàn) và ghép luôn, để shop đã bán trên sàn không phải tạo lại sản phẩm bằng tay. SKU sàn không có SKU người bán thì không tạo được (chưa có mã để đối chiếu lần sau). SKU người bán trùng SKU kho đã có, kể cả SKU tạo từ gian hàng khác, thì ghép vào SKU đó, không tạo trùng (commerio-backend, chốt 20/11/2026).
2. **Gian hàng đầu tiên của công ty** (chưa có phiếu kiểm kê đầu kỳ nào ghi sổ): lập **phiếu kiểm kê đầu kỳ** cho tồn thực. **Thời điểm đếm** của phiếu này là **thời điểm bắt đầu lấy đơn** dùng ở mọi chỗ khác (8.1). Gian hàng thứ hai trở đi không kiểm kê lại; mốc là thời điểm kết nối, giữ hàng ngay như bình thường.
3. Với gian hàng đầu tiên, tới khi phiếu kiểm kê đầu kỳ ghi sổ, gian hàng ở chế độ **chờ kiểm kê lần đầu**: không cập nhật tồn lên sàn, không đối chiếu tồn (6.5), không giữ hàng, không bàn giao bắt buộc; cập nhật trạng thái kiện từ sàn được lưu nhưng hoãn áp. Kiện trong chế độ này không tính vào Còn thiếu cho đơn. Đơn và kiện vẫn được kéo về và lưu. Ghi sổ xong thì áp các cập nhật đã hoãn trước (kiện bàn giao sau mốc thì trừ tồn theo 8.1), rồi chạy phân hàng cho mọi kiện chưa bàn giao (7.4), rồi mới bật cập nhật tồn lên sàn. Áp trước vì kiện rời kho sau lúc đếm đã thật sự lấy hàng; phân hàng trước thì kiện chưa đi giữ mất phần đó và kiện đã đi thành bàn giao bắt buộc dù không có gì sai (đổi thứ tự 09/11/2026, commerio-backend#199 phần b). Nhờ vậy shop không bị cập nhật tồn lên sàn 0 lên sàn lúc mới kết nối.
4. Lấy đơn còn mở, xét từng kiện:
   - Kiện chưa bàn giao: giữ hàng như kiện mới.
   - Kiện bàn giao **trước mốc**: chỉ lưu để theo dõi, không tác động tồn (hàng đã rời kho trước lúc đếm).
   - Kiện bàn giao **sau mốc** luôn tác động tồn, dù kéo về muộn ở trạng thái nào (8.1).

**Kết nối lại** (về `active` sau khi đứt):
1. Lấy đơn từ lần lấy đơn thành công cuối cùng.
2. Với listing đã `delisted` lúc ngắt mà sản phẩm trên sàn vẫn còn: tự tạo **listing mới** theo trạng thái trên sàn (`live`, `under_review`, `platform_hold`, `hidden` do sàn, `rejected` kèm lý do; sàn đã xoá thì không tạo), liên kết listing cũ, chờ đẩy giá và tồn (`delisted` vẫn là trạng thái kết thúc). Sản phẩm đang khoá hay chờ duyệt mà ghi `live` thì đồng bộ sẽ đẩy sai (commerio-backend#219, chốt 11/11/2026).
3. Đối chiếu tồn và giá (6.5).

**Ngắt gian hàng:**
- Listing trong app chuyển `delisted`.
- App hỏi người dùng có muốn đặt tồn trên sàn về 0 trước khi ngắt không.
- Còn đơn chưa `completed` hoặc `cancelled` thì **không cho ngắt** (409 `shop_has_open_orders`, commerio-backend#178; chốt 30/10/2026). Ngắt xong app không còn nhận cập nhật từ sàn, nên phải đợi đơn xong rồi mới ngắt.
- Mất uỷ quyền (token hết hạn, seller gỡ app, kể cả khi đang thiết lập) không phải ngắt: gian hàng `connecting` hoặc `active` sang `needs_reauth`, đơn vẫn chờ, kết nối lại thì lấy lại đơn bị sót.
- Báo mất uỷ quyền bằng mail (commerio-backend#312, thêm 12/11/2026): gian hàng đứng càng lâu càng mất doanh số (đơn mới không về app, tồn của các sản phẩm bán ở gian hàng đó tạm ngừng cập nhật lên các gian hàng khác), mà chuông việc chỉ thấy khi mở app. CEO và Admin nhận mail khi uỷ quyền còn 3 ngày, còn 1 ngày, ngay lúc mất uỷ quyền, rồi cứ 6 giờ một thư tới khi kết nối lại hoặc ngắt. Mỗi mốc một thư (`21` mục 14.2).

### 6.2 Bộ lọc giá theo sàn

Người dùng nhập **giá muốn bán**: số tiền muốn **thực nhận** cho mỗi món. Bộ lọc tính ra giá niêm yết cho từng gian hàng:

| Bước | Tên | Việc |
|---|---|---|
| 1 | Giá gốc | Lấy giá muốn bán |
| 2 | Bù phí sàn | `P = (giá muốn bán + phí cố định mỗi món) / (1 − tổng phí %)` |
| 3 | Điều chỉnh | Nhân hệ số hoặc cộng thêm theo gian hàng, theo danh mục (tuỳ chọn). MVP chưa làm bước này (chốt 17/11/2026, commerio-backend#225) |
| 4 | Làm tròn | Làm tròn **lên** tới số gần nhất có đuôi theo bậc đã cấu hình, ví dụ đuôi 9.000: 236.047 → 239.000 |
| 5 | Chặn giá thấp nhất | Thực nhận phải ≥ giá thấp nhất (công thức dưới bảng). Không đạt thì chặn dòng đó |
| 6 | Ghi đè | Người dùng sửa tay giá một listing. Giá sửa tay vẫn phải qua bước 5 |

Công thức ở bước 5:
- `Thực nhận = P × (1 − tổng phí %) − phí cố định mỗi món`
- `Giá thấp nhất = giá vốn × (1 + lãi tối thiểu)`

**Cấu hình:**
- `tổng phí %` gồm phí sàn, phí thanh toán, phí dịch vụ và phần thuế theo loại hình thuế của công ty (10.4):
  - Hộ kinh doanh: cộng **thuế sàn khấu trừ** (1% GTGT + 0,5% TNCN).
  - Doanh nghiệp: cộng **phần GTGT đầu ra nằm trong giá**, `v / (1 + v)` với `v` là thuế suất (10% thì ≈ 9,09%). Giá vốn khi đó tính chưa VAT.
- Ràng buộc `0 ≤ tổng phí % < 100%`. Trên 50% thì cảnh báo có thể nhập nhầm.
- Cấu hình phí đặt theo từng gian hàng và có phiên bản. Giá niêm yết lưu kèm phiên bản cấu hình đã dùng.
- **Hoa hồng (phí cố định %) chia theo category sàn** (Thành chốt 22/11/2026, `.claude/issues/luong-san-pham/tra-phi-san.md`): cả hai sàn tính hoa hồng theo ngành, một tỷ lệ cho cả gian hàng sẽ lệch khi gian hàng bán nhiều ngành. Cấu hình có hoa hồng mặc định và danh sách tỷ lệ theo category (áp cho category con, lấy dòng gần nhất); category của SKU lấy từ listing, không thì từ thông tin sàn của sản phẩm. Phí giao dịch, phí dịch vụ, phí tuỳ chọn, phí cố định mỗi món tính chung cho gian hàng (`21` mục 21.4).
- Soạn cấu hình từ **biểu phí mẫu của nền tảng** (theo sàn và loại shop, lấy từ trang chính sách của sàn) là tuỳ chọn: chỉ là gợi ý, người bán sửa, CEO duyệt mới áp (`21` mục 21.6). Không sàn nào có API trả biểu phí trước khi có đơn.
- **Gian hàng chưa có cấu hình phí thì không đăng sản phẩm lên được** (Thành chốt 22/11/2026, `21` mục 18.9 R5): không tính được giá thấp nhất. Liên kết SKU đã bán trên sàn và đẩy tồn vẫn chạy.
- **Đổi cấu hình phí và đổi lãi tối thiểu đều cần CEO duyệt.** Hạ phí trên giấy cũng làm lọt giá thấp, nên Admin không tự sửa được.

**Đây là công thức xấp xỉ:**
- Phí cố định thực tế thường tính theo đơn; MVP chia cho một món, nên đơn nhiều món sẽ ra giá hơi cao.
- Phí có trần thì công thức cũng ra giá cao hơn mức cần.

**Giá vốn dùng ở bước 5:** giá vốn bình quân hiện tại. Nếu chưa có thì dùng giá nhập trên đề nghị nhập.

**Khi đầu vào đổi:**

| Đổi gì | Xử lý |
|---|---|
| Giá vốn | Kiểm lại bước 5 cho mọi listing đang bán. Listing nào rơi dưới giá thấp nhất thì cảnh báo và đề xuất giá mới; **không tự đổi**. Giá đề xuất là một **giá mới chờ xác nhận** (6.5) tính với thực nhận mục tiêu = giá muốn bán, hoặc giá thấp nhất nếu giá muốn bán thấp hơn, nên luôn đủ giá thấp nhất. Đã có giá chờ đủ giá thấp nhất thì giữ (commerio-backend#225) |
| Giá muốn bán hoặc cấu hình phí | Chạy lại cả bộ lọc, ra **giá mới chờ xác nhận** (6.5) |

**Ví dụ minh hoạ** (số giả định): giá muốn bán 200.000, giá vốn 150.000, lãi tối thiểu 10%, nên giá thấp nhất = 165.000.

| Sàn | Phí | P trước làm tròn | Giá niêm yết | Thực nhận | Trên giá thấp nhất? |
|---|---|---|---|---|---|
| A | 14% + 3.000 | 203.000 / 0,86 = 236.047 | 239.000 | ≈ 202.540 | ✔ |
| B | 9% | 200.000 / 0,91 = 219.780 | 229.000 | ≈ 208.390 | ✔ |
| A, ghi đè tay | 14% + 3.000 | | 195.000 | 195.000 × 0,86 − 3.000 = 164.700 | ✘ bị chặn |

### 6.3 Đẩy lên sàn

1. **Chọn:**
   - Sản phẩm `Sẵn sàng`, trạng thái kinh doanh là `selling` hoặc `discontinued`.
   - Gian hàng đang `active`.
2. **Xem trước:**
   - Bảng SKU × gian hàng, gom theo sản phẩm cha: giá niêm yết, thực nhận, phí và thuế %, cờ dưới giá thấp nhất, tồn sẽ đẩy. Biên lãi chỉ hiện cho người xem được giá vốn (đổi 22/11/2026: giá thấp nhất và biên lãi suy ra được giá vốn; `21-hop-dong-api-fe-be.md` mục 18.9 R1).
   - Thiếu trường chung theo sàn của cha: chặn cả sản phẩm cha trên sàn đó.
   - Attribute của sàn tự điền theo thứ tự: giá trị người dùng ghi đè riêng sàn đó, thông số của sản phẩm qua ánh xạ (gồm thương hiệu, xuất xứ), hồ sơ công ty, mặc định của sàn (`21-hop-dong-api-fe-be.md` mục 18.8.2; thêm 21/11/2026). Trục Màu, Kích cỡ chuẩn tự ghép sang sales attribute chuẩn của sàn.
   - Một SKU bị chặn (thiếu trường riêng, dưới giá thấp nhất): chỉ bỏ phân loại đó; các SKU còn lại vẫn đẩy được. Sàn không cho thêm phân loại vào sản phẩm đã có thì chặn cả sản phẩm cha trên gian hàng đó, vì phân loại bị bỏ không thêm lại được (`21-hop-dong-api-fe-be.md` mục 18.8.4; thêm 21/11/2026).
   - Dòng thiếu thông tin sàn hoặc bị chặn giá thấp nhất tô đỏ, không được đẩy.
3. **Xác nhận:**
   - Mỗi cặp (sản phẩm cha, gian hàng) có dòng hợp lệ thành một **việc nền**, đẩy mọi phân loại hợp lệ trong một lần gọi sàn.
   - Khoá chống trùng: theo listing; listing đang `pushing` (đã có việc đẩy) thì dòng báo `push_in_progress` (`21-hop-dong-api-fe-be.md` mục 18.3). Hiện mỗi listing là một SKU, một sản phẩm trên sàn, nên mỗi listing một việc nền; gom các phân loại của một sản phẩm cha vào một việc và khoá theo (sản phẩm cha, gian hàng, phiên bản dữ liệu) làm ở commerio-backend#295 (chốt 11/11/2026, commerio-backend#219).
4. **Chạy nền:** kết quả hiện trên từng listing.

### 6.4 Listing

| Mã | Tên | Nghĩa |
|---|---|---|
| `not_listed` | Chưa đăng | Có trong app, chưa đẩy |
| `pushing` | Đang đăng | Việc nền đang chạy |
| `push_failed` | Đăng lỗi | Lỗi kỹ thuật hoặc lỗi dữ liệu |
| `under_review` | Chờ sàn duyệt | Sàn đang duyệt và chưa bán: lần đầu, hoặc sau khi sửa nội dung mà sàn ngừng bán bản cũ |
| `rejected` | Bị từ chối | Kèm lý do |
| `live` | Đang hoạt động | Khách mua được |
| `hidden` | Tạm ẩn | Mình ẩn (sản phẩm tạm ngừng), hoặc app dừng bán vì sàn đổi listing ngoài app, chờ CEO quyết |
| `platform_hold` | Bị sàn khoá | Sàn ẩn do vi phạm, kèm lý do |
| `delisted` | Đã gỡ khỏi sàn | Kết thúc |

| Từ → Tới | Khi |
|---|---|
| `not_listed`, `push_failed`, `rejected`, `platform_hold` → `pushing` | Người dùng đẩy hoặc đẩy lại |
| `pushing` → `under_review`, `live` hoặc `push_failed` | Theo trạng thái sàn trả về sau khi đẩy, không gắn cứng theo sàn: sàn báo đang duyệt thì sang `under_review`, báo đang bán thì sang thẳng `live` (thường gặp ở Shopee). `pushing` quá 30 phút không có kết quả thì chuyển `push_failed` |
| `push_failed` chưa có mã sàn → `live` | Ghép tay SKU sàn có sẵn vào biến thể có lần đẩy hỏng (sàn có thể đã tạo sản phẩm dù báo lỗi): dùng lại listing đó, không đẩy lại. Đổi SKU người bán mà đã có đơn mang SKU người bán cũ thì cần CEO duyệt (mục 11) |
| `under_review` → `live` hoặc `rejected` | Sàn duyệt xong |
| `live`, `hidden` → `rejected` | Sàn từ chối cả sản phẩm khi listing đang bán hoặc đang ẩn: sau khi app bật lại sản phẩm (sàn duyệt lại mà listing giữ `live`), hoặc sàn tự duyệt lại. Bản sửa nội dung bị từ chối thì sản phẩm vẫn bán bản cũ, listing giữ `live`, chỉ `pendingRevision` báo trượt (commerio-backend#389) |
| `live` → `under_review` | Sửa nội dung mà sàn đòi duyệt lại **và ngừng bán bản cũ** trong lúc duyệt. Sàn vẫn bán bản cũ trong lúc duyệt bản sửa (TikTok Shop, gọi thật 09/11/2026) thì listing giữ `live` và ghi bản sửa đang chờ (`pendingRevision`): duyệt qua thì xoá, trượt thì giữ bản cũ kèm lý do. Theo trạng thái sàn trả về, không gắn cứng theo sàn. Đổi tồn hoặc giá **không** đổi trạng thái |
| `live` ⇄ `hidden` | Tạm ngừng hoặc bỏ tạm ngừng sản phẩm. Listing đang dừng vì sàn đổi ngoài app thì bỏ tạm ngừng **không** đưa về `live` |
| `live` → `hidden` | Lượt đồng bộ thấy sàn đổi listing ngoài app: sàn tắt SKU (nhãn "Bị tắt trên Seller Center · chờ CEO"), hoặc giá gốc trên sàn khác giá app đẩy thành công lần cuối (nhãn "Giá bị sửa trên Seller Center: {giá} · chờ CEO"). App tắt SKU trên sàn, sàn không tắt riêng phân loại được thì đưa tồn trên sàn về 0, và thôi đẩy số có thể bán |
| `hidden` → `live` | CEO quyết listing bị sàn đổi: đẩy lại giá app và bật bán lại, hoặc nhận giá sàn làm giá của listing rồi bật bán lại. Chọn gỡ thì đi `→ delisted` như dưới |
| `live`, `hidden` → `platform_hold` | Sàn báo khoá |
| `platform_hold` → `live` | Sàn gỡ khoá, không cần đẩy lại |
| Mọi trạng thái còn trên sàn trừ `pushing` → `delisted` | Gỡ trong app, gỡ trên sàn (sàn báo về), ngắt gian hàng, hoặc lưu trữ sản phẩm. `not_listed` chưa có bản ghi nên không gỡ. "Gỡ trên sàn" áp cho mọi listing còn mã sàn, kể cả `rejected`, `push_failed`. Sàn xoá sản phẩm thì bỏ mã sàn và ảnh, giữ SellerSku; đẩy lại tạo sản phẩm mới (Lazada nhận lại cùng SellerSku, gọi thật 11/11/2026, commerio-backend#219). Ghép SKU sàn đã có listing sang biến thể còn listing lỗi đẩy chưa có mã sàn thì listing lỗi tự gỡ. |

```
 not_listed ─▶ pushing ─▶ under_review ─▶ live ⇄ hidden
 push_failed ─┘ │ ▲  ▲        │          ▲ │ │
 rejected ──────┼─┘  │        ▼          │ │ └─▶ under_review (sửa nội dung)
 platform_hold ─┼────┘     rejected      │ ▼
                ▼                        └─ platform_hold
           push_failed       pushing ─▶ live (sàn báo đang bán ngay)
 push_failed ─▶ live (ghép tay SKU sàn có sẵn)
 Mọi trạng thái trừ pushing ─▶ delisted
```

**Ghi chú:**
- **Lỗi đẩy:**
  - Lỗi tạm (mạng, giới hạn tần suất): tự thử lại tối đa 5 lần, giãn cách tăng dần.
  - Lỗi dữ liệu: chờ người sửa.
  - Sàn báo lỗi nhưng vẫn tạo sản phẩm: ghép tay SKU sàn đó vào listing lỗi, không đẩy lại.
  - Tạo mới mà sàn đã có sẵn đúng một sản phẩm cùng SellerSku chưa ghép: nhận về và ghi dữ liệu của app lên, không tạo trùng.
- **Ghép listing có sẵn** (shop đã bán trước khi dùng app): tạo listing ở `live`, không đẩy lại. Sản phẩm trên sàn ghép với một sản phẩm cha; từng phân loại ghép với một SKU. Nội dung (tên, mô tả, ảnh, danh mục) vẫn là của người bán: gỡ rồi đẩy lại chỉ bật lại phân loại và đẩy giá, tồn; app không ghi nội dung của mình lên trừ khi CEO chọn ghi đè (thao tác riêng, có xác nhận vì mất nội dung đang có). Chiều ngược lại, từ sàn về app (commerio-backend#497, chốt 20/11/2026): lúc ghép, app đọc sản phẩm trên sàn một lần và điền các trường dùng chung của sản phẩm cha **đang trống** trong app (xuất xứ, thương hiệu, mô tả, cân nặng và kích thước đóng gói của SKU; ảnh và ảnh bảng size ở commerio-backend#498). Trường app đã có giá trị thì không ghi đè; trang sản phẩm hiện giá trị sàn đang ghi kèm nút dùng giá trị đó. Mỗi lần điền ghi nhật ký, người làm là hệ thống, kèm gian hàng nguồn. Hai gian hàng ghép cùng sản phẩm cùng lúc: trường của app do bản điền trước giữ (chỉ điền khi trống); bản "sàn đang ghi" là bản đọc sau (theo giờ đọc). Đẩy SKU mà sàn đã có sản phẩm người bán mang cùng SKU người bán thì báo lỗi, người dùng ghép thay vì đẩy (commerio-backend#399). Hộp ghép hiện tồn và giá trên sàn (bản sao SKU sàn lần đọc gần nhất, kèm giờ đọc) cạnh số có thể bán và giá đang bán của SKU trong app, ghi rõ số nào sẽ đẩy; người dùng xem rồi mới lưu ghép. SKU **chưa có số tồn** (chưa có thẻ kho tăng tồn thực, chưa nằm trên phiếu kiểm kê đã ghi sổ; thẻ giảm do bàn giao bắt buộc không tính) thì app không đẩy tồn và không đối chiếu tồn mọi listing của SKU đó, nhãn "Chưa có số tồn"; giá vẫn đẩy theo 6.5. SKU có số từ phiếu nhận hoặc phiếu kiểm kê (kể cả đếm 0) thì đẩy như thường. Gian hàng đang chờ kiểm kê lần đầu (18.2) giữ tồn theo luật riêng, xét trước luật này (commerio-backend#460).
- **Theo sản phẩm cha:**
  - Các listing cùng sản phẩm cha trên một gian hàng chung một mã sản phẩm sàn.
  - Sàn duyệt, từ chối, khoá theo cả sản phẩm: `under_review`, `rejected`, `platform_hold` áp cho mọi listing cùng mã sản phẩm sàn. Ngoại lệ: bật lại sản phẩm sau khi app tự tắt (TikTok đưa vào duyệt lại) thì listing giữ `live`, vì shop thử duyệt xong trong khoảng 10 giây (gọi thật 17/11/2026), còn chuyển `under_review` thì listing báo đang duyệt tới lượt đồng bộ sau dù sàn đã bán lại. Sàn từ chối lần duyệt lại đó thì listing sang `rejected` kèm lý do (commerio-backend#389).
  - Sửa trường chung của cha: mọi listing `live` của cha trên gian hàng đó sang `under_review` nếu sàn đòi duyệt lại; sàn vẫn bán bản cũ thì giữ `live` kèm `pendingRevision` (6.4).
  - Sàn không ẩn riêng được một phân loại: listing `hidden` được cập nhật tồn lên sàn 0, vẫn ghi là `hidden`. Mọi phân loại đều do app ẩn (không có phân loại chờ quyết sàn đổi ngoài app) thì ẩn cả sản phẩm trên sàn.
  - Gỡ phân loại cuối cùng thì gỡ cả sản phẩm trên sàn.
- **Ràng buộc duy nhất** (SKU, gian hàng) chỉ áp cho listing chưa `delisted`.
- **Trạng thái đồng bộ** là trường riêng, không phải trạng thái listing:
  - Giá trị: `Đã đồng bộ`, `Chờ`, `Lỗi`.
  - Tách riêng cho tồn và cho giá.
  - Kèm thời điểm đồng bộ thành công cuối.
- **Sàn đổi listing ngoài app** (người bán sửa trên Seller Center):
  - Lượt đối chiếu 15 phút đọc trạng thái và giá gốc của SKU trên sàn cùng một lần. Chỉ so giá gốc, không so giá khuyến mãi (6.5 bước 3, E32). So với giá đã đẩy thành công lần cuối, không so với giá app đang chờ đẩy. Chờ 15 phút sau lần đẩy **giá** thành công gần nhất (sàn có thể áp giá chậm); lần đẩy chỉ có tồn không tính.
  - Áp cho listing `live`. Listing `hidden` do tạm ngừng sản phẩm thì giữ `hidden`; chỉ gắn nhãn khi giá bị sửa (sàn báo tắt là do chính app tắt), và khi đã có nhãn thì bỏ tạm ngừng cũng chưa hiện lại tới khi CEO quyết.
  - Nhận giá sàn đi qua kiểm giá thấp nhất như giá ghi đè tay (6.2): dưới giá thấp nhất thì không nhận được, CEO chọn đẩy lại giá app hoặc gỡ.
  - Nhãn và lý do giữ tới khi CEO quyết; quyết xong thì xoá.

### 6.5 Đồng bộ tồn và giá

**Cập nhật tồn lên sàn:**
- Số đẩy lên = số có thể bán của SKU. MVP dùng một kho tồn chung, không có tồn đệm. Sàn có nhiều kho (Lazada): app chỉ đọc và đẩy tồn ở kho bán mặc định của người bán; kho khác app không đọc, không đẩy, không nhận đơn xuất từ đó (commerio-backend#430, chốt 19/11/2026).
- Đẩy cho **mọi listing đã có trên sàn**: `under_review`, `live`, `hidden`, `platform_hold`. Lúc listing chuyển sang `live` cũng đẩy ngay. Trừ SKU chưa có số tồn (6.4 "Ghép listing có sẵn"): không đẩy, không đối chiếu tới khi kho có số.
- Đẩy khi số có thể bán thay đổi. Việc đẩy luôn đọc số mới nhất tại lúc chạy.

**Đối chiếu tồn mỗi 15 phút**, đúng thứ tự:
1. Lấy đơn mới của gian hàng (8.1), kể cả đơn chưa thanh toán.
2. Đọc tồn trên sàn và so với số có thể bán:
   - **Sàn cao hơn app:** đẩy giảm ngay. Đã đẩy đúng số mà lượt liền sau sàn vẫn cao hơn: vẫn đẩy và bật cờ "Lệch tồn" (commerio-backend#430).
   - **Sàn thấp hơn app:** chưa đẩy tăng. Đợi lần đối chiếu sau (đã lấy đơn thêm một lần); vẫn lệch mới đẩy tăng, và bật cờ "Lệch tồn" ngay ở lần thứ hai đó (`21` mục 18.6.6: hai lượt đối chiếu liền).
3. Listing đang trong khuyến mãi mà sàn tạm ẩn tồn hoặc giá: không ghi đè, chỉ báo.

**Giá:**
- Giá mới (6.2) chờ người dùng duyệt rồi mới đẩy.
- Đơn đã đặt giữ nguyên giá.
- Sàn từ chối giá (thường do khuyến mãi): giữ giá cũ và báo người dùng.
- Giá gốc trên sàn khác giá app đã đẩy (người bán sửa ngoài app): không tự đẩy đè. Listing dừng bán, gắn nhãn "Giá bị sửa trên Seller Center: {giá} · chờ CEO", chờ CEO quyết (6.4).

## 7. Tồn kho

### 7.1 Các con số theo SKU

| Số | Nghĩa | Lưu hay tính |
|---|---|---|
| **Tồn thực** | Hàng **bán được** đang trong kho, gồm cả hàng trong kiện chưa bàn giao | Lưu, từ thẻ kho |
| **Đang giữ** | Phần tồn thực đã giữ cho kiện chưa bàn giao | Lưu, từ dòng kiện |
| **Giữ lại chờ duyệt phiếu** | Số kho đã báo thiếu hoặc lỗi trên phiếu kiểm kê giảm, phiếu chuyển chờ xử lý, hoặc phiếu xuất huỷ từ kệ **đang chờ duyệt**. Hết khi phiếu được ghi sổ hoặc bị từ chối | Tính, từ phiếu chờ duyệt |
| **Có thể bán** | `max(0, tồn thực − đang giữ − giữ lại chờ duyệt phiếu)` | Tính |
| **Đang về** | Tổng `còn chờ` (3.1) | Tính |
| **Chờ xử lý** | Hàng lỗi chờ trả NCC; hàng hoàn hoặc hàng trả chưa kiểm. Không bán được, không thuộc tồn thực | Lưu, từ thẻ kho |
| **Còn thiếu cho đơn** | `max(0, tổng số lượng SKU này trên các dòng kiện đã ghép, có quản tồn, của kiện backordered − số có thể bán)`. Không tính kiện chờ thay (8.1) và kiện trong chế độ chờ kiểm kê lần đầu (6.1) | Tính |

**Bất biến:**
- `tồn thực ≥ 0`
- `0 ≤ đang giữ ≤ tồn thực`
- `chờ xử lý ≥ 0`
- `còn chờ ≥ 0`

**Kiểm bất biến theo kiểu "không làm tệ hơn":**
- Thao tác làm vỡ bất biến thì bị từ chối trong cùng giao dịch.
- Chỉ có **hai ngoại lệ**: bàn giao bắt buộc theo sàn (8.4 quy tắc 3), và phiếu kiểm kê đã được CEO duyệt (số đếm là sự thật, phải ghi được). Sau ngoại lệ, tồn thực có thể âm, hoặc nhỏ hơn đang giữ.
- Trong lúc đang vỡ, thao tác nào **cải thiện** tình trạng (nhập hàng, kiểm kê tăng, hàng hoàn) vẫn được phép, kể cả khi kết quả vẫn còn âm.
- SKU đang vỡ bất biến luôn mang cờ đỏ "Tồn âm".

**Giá vốn bình quân gia quyền:**
- Cập nhật mỗi khi tồn thực tăng mà có giá:
  - Phiếu nhận: theo giá dòng đề nghị nhập.
  - Hàng hoàn hoặc hàng trả bán lại được: theo giá vốn đã lưu trên dòng kiện (hàng trả: xem 9). Không có (đơn trước thời điểm bắt đầu lấy đơn, kiện không khớp yêu cầu, hàng sai mẫu): theo giá vốn bình quân hiện tại.
  - Huỷ phiếu trả NCC rồi nhập lại tồn: theo giá vốn bình quân hiện tại, hoặc giá vốn trên dòng kiện nếu hàng nguồn từ khách trả.
- Tồn thực trước khi tăng ≤ 0 thì giá vốn mới = giá của lần tăng đó.
- ~~Kiểm kê không đổi giá vốn.~~ Kiểm kê không đổi giá vốn, trừ **kiểm kê đầu kỳ**: mỗi dòng bắt buộc có giá vốn đầu kỳ. Ghi sổ thì phần tồn tăng tính theo giá này như một lần nhập (tồn trước ≤ 0 thì giá vốn = giá đầu kỳ, còn lại bình quân gia quyền); phần đếm thiếu không đổi giá vốn. Sửa 03/12/2026 (Thành chốt): không có giá này thì đơn bán từ hàng có sẵn mang giá vốn 0, lãi bị thổi lên (đơn thử DH-000006 trên staging biên lãi 88%).
- Mỗi dòng kiện lưu giá vốn tại lúc kiện bàn giao. Dòng chưa ghép trong bàn giao bắt buộc thì lưu giá vốn tại lúc ghép xong và trừ tồn (8.4 quy tắc 3).

### 7.2 Trạng thái suy ra (không lưu)

| Trạng thái | Điều kiện |
|---|---|
| Còn hàng | Có thể bán > ngưỡng |
| Sắp hết | 0 < số có thể bán ≤ ngưỡng |
| Hết hàng | Có thể bán = 0 |

**Nhãn kèm theo:**
- "Đang về N".
- "Thiếu N cho đơn" (chỉ khi còn thiếu cho đơn > 0).
- "Lệch tồn".
- "Tồn âm".

### 7.3 Phiếu kho

| Phiếu | Trạng thái | Lập / duyệt | Tác động khi ghi sổ |
|---|---|---|---|
| Phiếu nhận (của đề nghị nhập) | Đang kiểm hàng → Đã nhập kho, hoặc "Thiếu hàng, chờ xử lý" → Đã xử lý thiếu; hoặc Đã huỷ (4.1) | Kho lập và ghi sổ; kho hoặc CEO xử lý phiếu thiếu hàng | 4.2 |
| Phiếu kiểm kê | Nháp → Chờ duyệt → Đã ghi sổ, hoặc Bị từ chối | Kho lập; **CEO duyệt mọi phiếu** | Tồn thực ±Δ, **hoặc** chờ xử lý ±Δ (chọn khu vực đếm) |
| Phiếu xuất huỷ | Nháp → Chờ duyệt → Đã ghi sổ, hoặc Bị từ chối | Kho lập; CEO duyệt | Tồn thực hoặc chờ xử lý giảm, tuỳ nguồn. Bị từ chối mà nguồn là chờ xử lý thì kho **bắt buộc chọn**: nhập lại tồn, hoặc lập phiếu trả NCC |
| Phiếu chuyển chờ xử lý | Nháp → Chờ duyệt → Đã ghi sổ, hoặc Bị từ chối | Kho lập; CEO duyệt | Tồn thực giảm, chờ xử lý tăng. Dùng khi thấy hàng lỗi trên kệ hoặc lúc nhặt hàng |
| Phiếu kiểm hàng hoàn | Nháp → Đã ghi sổ | Kho | Mỗi dòng: `bán lại + hỏng + trả NCC = số quét`; `thiếu = số dự kiến − số quét` |

**Phiếu kiểm kê:**
- Đếm cả hàng trên kệ lẫn hàng trong kiện chưa bàn giao.
- Lưu **thời điểm đếm** và tồn sổ lúc đó. `Δ = số đếm − tồn sổ lúc đếm`, nên kiện bàn giao hay hàng về giữa lúc đếm và lúc duyệt không bị tính sai.

**Phiếu kiểm hàng hoàn:**
- Sinh tự động khi kiện tới `returned` (8.3) hoặc khi yêu cầu trả tới `received` (9).
- Chờ xử lý tăng theo **số quét thực tế** khi nhận, không theo số trên đơn.
- Món **chưa xác định được SKU** (dòng nguồn chưa ghép SKU, món kho chưa nhận ra) thì chưa cộng chờ xử lý; cộng khi kho ghi SKU thực nhận trên phiếu, hoặc khi ghép xong (chốt 11/11/2026). Kiện trả về không khớp yêu cầu nào thì món đã rõ SKU cộng chờ xử lý ngay lúc nhận theo số quét (mục 9) (đổi 11/11/2026). Phiếu kiểm hàng hoàn của kiện này đặt số dự kiến bằng số quét cho mọi dòng: kiện lạ không có số dự kiến để so, phiếu không có phần thiếu nên không cần người duyệt khác, kho ghi sổ được ngay; khi gắn kiện vào yêu cầu thì số dự kiến đặt lại theo dòng yêu cầu (đổi 11/11/2026).
- Phần **thiếu** khác 0 thì phiếu cần **người duyệt khác** (CEO, hoặc kho khác người quét) duyệt trước khi ghi sổ.
- Dòng nguồn **chưa ghép SKU** (hàng chưa từng bị trừ tồn) thì phần bán lại chưa ghi sổ được; ghép xong mới ghi.
- Cách xử lý từng phần:

  | Phần | Xử lý |
  |---|---|
  | Bán lại | Chờ xử lý giảm, tồn thực tăng |
  | Hỏng | Sinh phiếu xuất huỷ |
  | Trả NCC | Sinh phiếu trả NCC |
  | Thiếu (không quét được) | Không đổi tồn; bật cờ khiếu nại ĐVVC hoặc sàn |
  | Sai mẫu (đã quét, khác SKU dự kiến) | Ghi vào dòng của SKU thực nhận, rồi chia như trên; dòng SKU dự kiến tính là thiếu. Không rõ SKU thì đi phần hỏng |

**Nhắc:** hàng ở chờ xử lý quá 7 ngày mà chưa có phiếu xử lý thì nhắc kho.

**Bảng biến động tổng hợp:**

| Sự kiện | Tồn thực | Đang giữ | Đang về | Chờ xử lý |
|---|---|---|---|---|
| Đề nghị chuyển `ordered` | | | + còn chờ | |
| Ghi sổ nhận: phần đạt | +q | | −q | |
| Ghi sổ nhận: phần lỗi | | | −q | +q |
| Huỷ đề nghị, đóng do giao thiếu | | | − còn chờ | |
| Gửi trả NCC | | | | −q |
| NCC không nhận trả (`returned_to_us`) | | | | +q |
| Huỷ phiếu trả NCC, chọn nhập lại tồn | +q | | | −q |
| Kiện giữ hàng | | +q | | |
| Kiện huỷ trước bàn giao, huỷ dòng, lấy lại phần giữ | | −q | | |
| Sàn chia lại kiện chưa đóng (cùng giao dịch) | | − phần của kiện cũ, + phần giữ được cho kiện mới | | |
| **Bàn giao kiện** | −q | −q | | |
| Huỷ bàn giao nhầm (kho quét nhầm, CEO duyệt) | +q | +q | | |
| **Bàn giao bắt buộc** (8.4) | −q (đủ số của kiện) | − phần đã giữ cho kiện | | |
| Hàng hoàn hoặc hàng trả tới kho | | | | + số quét |
| Kiểm hàng hoàn: phần bán lại | +q | | | −q |
| Xuất huỷ từ kệ | −q | | | |
| Xuất huỷ từ chờ xử lý | | | | −q |
| Chuyển chờ xử lý | −q | | | +q |
| Phiếu kiểm kê giảm, phiếu chuyển chờ xử lý: lúc gửi duyệt | | | | |
| Kiểm kê | ±Δ | | | |
| Kiểm kê khu vực chờ xử lý | | | | ±Δ |

Phiếu đang chờ duyệt không đổi các cột trên nhưng làm **giữ lại chờ duyệt phiếu** tăng, nên số có thể bán giảm ngay (7.1).

Biến động nào làm số có thể bán **tăng** thì chạy phân hàng cho kiện `backordered` (7.4) trước, rồi mới phát sự kiện cập nhật tồn lên sàn (6.5). Biến động làm số có thể bán giảm thì đẩy ngay.

### 7.4 Giữ hàng

**Giữ theo kiện, nguyên kiện:**
- Đơn vị giữ hàng là **kiện** (8.3). Kiện chỉ giữ khi **mọi dòng có quản tồn** của kiện đều đủ số có thể bán; không giữ từng phần.
- Đơn một kiện (mặc định MVP) nên giữ nguyên kiện cũng là giữ nguyên đơn. Đơn sàn đã chia nhiều kiện thì kiện nào đủ hàng giữ được kiện đó, để shop gửi phần có hàng trước.
- Kiện có dòng chưa ghép SKU thì chưa giữ.

**Phân hàng cho kiện `backordered`**, và cho kiện đã đóng (`packed`, `awaiting_pickup`) mà chưa giữ hàng (sàn báo đã đóng gói khi chưa đủ hàng; giữ được thì trạng thái không đổi), mỗi khi số có thể bán tăng: hàng về, kiện khác huỷ, huỷ dòng, kiểm kê tăng, kiểm hàng hoàn phần bán lại, huỷ phiếu trả NCC chọn nhập lại tồn, phiếu chờ duyệt bị từ chối (hết giữ lại chờ duyệt phiếu), ghép xong SKU:
- Duyệt kiện theo thứ tự:
  0. Kiện đã đóng mà chưa giữ hàng trước, vì hàng đã nằm trong hộp (thêm 09/11/2026, commerio-backend#199 phần b).
  1. Hạn chuẩn bị hàng của sàn sớm hơn trước.
  2. Cùng hạn thì đơn kéo về trước.
- Kiện nào đủ thì giữ; kiện không đủ thì **bỏ qua, xét tiếp kiện sau**.
- Chỉ chia từ số có thể bán; không lấy phần đã giữ của kiện khác.

**Khi tồn thực xuống dưới đang giữ** (kiểm kê giảm, chuyển chờ xử lý, xuất huỷ từ kệ, nhặt hàng thấy thiếu, bàn giao bắt buộc):
- Hệ thống lấy lại phần giữ của các kiện `reserved` theo thứ tự:
  1. Kiện của đơn `unpaid`.
  2. Kiện của đơn `processing`.
- Trong mỗi nhóm, lấy kiện giữ **sau cùng** trước. Kiện bị lấy lại chuyển `backordered`.
- Kiện từ `packed` trở đi không bị lấy lại, vì hàng đã nằm trong kiện đóng.
- Sau khi lấy lại hết kiện `reserved` mà tồn thực vẫn nhỏ hơn đang giữ (bàn giao bắt buộc, hoặc kiểm kê thấy kiện đóng thiếu món): giữ cờ "Tồn âm"; nếu do kiểm kê thì tạo việc Dỡ kiện về kệ cho các kiện đóng của SKU để kho kiểm lại (cờ Cần mở lại kiện với mục đích "kiểm kê"; cờ tự gỡ khi tồn thực của mọi SKU kiện đang giữ không còn nhỏ hơn đang giữ, trừ khi kiện đang có báo thất lạc chờ người thứ hai xác nhận, commerio-backend#238).

### 7.5 Ngưỡng và vòng nhập lại [G]

**Cảnh báo:**
- Điều kiện: `có thể bán + đang về − còn thiếu cho đơn ≤ ngưỡng`, và sản phẩm không ở `discontinued` hoặc `archived`.
- Mỗi lần chạm ngưỡng chỉ báo một lần. Lên lại trên ngưỡng rồi mới báo lại.

**Gợi ý số lượng:**
- Công thức: `mức tối đa − (có thể bán + đang về) + còn thiếu cho đơn`.
- Mức tối đa mặc định = 2 × ngưỡng.
- Kết quả ≤ 0 thì không gợi ý.

**Gom thành đề nghị nháp:**
- Gợi ý được gom theo NCC gần nhất vào một **đề nghị nhập nháp** do hệ thống tạo.
- Đã có nháp gợi ý cho NCC đó thì thêm dòng vào nháp đó.
- **Hệ thống không tự gửi duyệt.**

## 8. Đơn bán và kiện [E] [F]

**Đơn và kiện là hai đối tượng, hai máy trạng thái (N1):**
- **Đơn** là cái khách mua: các dòng, tiền, thanh toán, huỷ, yêu cầu trả.
- **Kiện** là cái kho gửi đi: một nhóm món đi chung **một mã vận đơn**. Giữ hàng, đóng gói, bàn giao, giao, hoàn và thất lạc đều tính theo kiện.

**Quan hệ:**
- Một đơn có **một hoặc nhiều** kiện.
- **Dòng đơn** giữ đúng độ chi tiết của sàn: mỗi dòng đơn ứng với một mã dòng của sàn (TikTok có thể tách mỗi đơn vị hàng thành một dòng; app không gộp theo SKU).
- Một kiện chứa **nhiều món**, có thể từ nhiều dòng đơn. Mỗi phần của dòng đơn nằm trong kiện là một **dòng kiện** (dòng đơn, số lượng).
- Một dòng đơn có thể chia ra nhiều kiện.
- **Bất biến:** với mỗi dòng đơn, tổng số lượng trên các kiện **đang hiệu lực** = số lượng còn hiệu lực của dòng (sau khi trừ phần huỷ dòng). Kiện đang hiệu lực là kiện chưa huỷ, trừ các phần đang chờ bỏ khi dỡ kiện về kệ (8.3). Kiện mới đang chờ thay kiện cũ (8.1) **có tính**: phần tương ứng ở kiện cũ đã thành chờ bỏ (commerio-backend#238, sửa câu "không tính kiện chờ thay" trước đây).
- **CSDL ép bất biến**, không dựa vào bên gọi (commerio-backend#205): constraint trigger trên dòng kiện, kiểm **lúc commit** vì trong một giao dịch dòng kiện đi qua trạng thái trung gian (tách kiện chuyển dòng, sàn chia lại). Đi hai bước: bước 1 chặn tổng **vượt** số lượng dòng đơn (món bị nhân đôi trên hai kiện); bước 2 siết thành kiểm **bằng** khi có huỷ dòng (`cancelled_qty`) và phần chờ bỏ (`pending_drop_qty`).

**MVP:** app lập **một kiện chứa cả đơn**. Kho **tách được** kiện chưa đóng gói thành nhiều kiện để gửi phần có hàng trước (commerio-backend#177; chốt 30/10/2026). Sàn đã chia (shop tách trên app của sàn, hoặc sàn tự tách) thì app nhận đúng theo sàn.

### 8.1 Lấy đơn, ghép SKU và lập kiện

**Lấy đơn:**
- Nguồn: **kéo định kỳ** mỗi 5 phút (chốt 04/11/2026, cả Lazada và TikTok); đơn đổi thì đẩy lên FE qua SSE. Không dùng push: Lazada chỉ gửi push tới HTTPS có chứng chỉ OV hoặc EV, nhóm không xin được (commerio-backend#133, #135 đóng 31/10/2026).
- Kéo theo khoảng "cập nhật sau mốc cuối", chồng lấn vài phút. Lật trang theo con trỏ của sàn hoặc theo mốc cập nhật của đơn cuối trang, **không theo offset**: danh sách đổi trong lúc lật thì offset làm sót đơn (commerio-backend#168).
- Khoá duy nhất của đơn: (gian hàng, mã đơn sàn). Kéo lại thì chỉ cập nhật đơn đã có.
- Kéo kèm **danh sách kiện của sàn**: mã kiện, các món trong kiện, mã vận đơn, trạng thái.
- **Kéo cả đơn chưa thanh toán**, và cả đơn đang trong thời gian khách còn được huỷ (TikTok "on hold"). Lý do: sàn đã trừ tồn ngay khi khách đặt.
- Lưu nguyên dữ liệu gốc của sàn kèm mỗi lần cập nhật.

**Lập kiện** khi đơn về lần đầu:
- Sàn đã gửi danh sách kiện: lập kiện **đúng theo danh sách của sàn**.
- Sàn chưa gửi: lập **một kiện tạm** chứa toàn bộ đơn, chưa có mã kiện sàn.
- Khoá duy nhất của kiện: (gian hàng, mã kiện sàn, đơn). Có "đơn" trong khoá vì TikTok có thể gộp nhiều đơn của cùng khách vào một gói (combine package): khi đó **mỗi đơn có kiện riêng**, chỉ chứa món của đơn đó, các kiện này dùng chung mã kiện sàn và mã vận đơn.
- **Nhóm gói:** các kiện chung mã kiện sàn là một nhóm, vì là một gói vật lý. Nhóm đi cùng nhau:
  - Chỉ đóng gói khi mọi kiện trong nhóm `reserved` và mọi đơn của nhóm đã `processing`.
  - Báo sàn, lấy vận đơn, bàn giao và cập nhật trạng thái áp cho cả nhóm.
  - Một đơn trong nhóm bị huỷ thì sàn tách gói: gói đã đóng thì cả nhóm qua Dỡ kiện về kệ (8.3). Sau khi mở, mỗi kiện đi theo quy tắc kết quả dỡ kiện về kệ (8.3).
- **Khớp kiện** mỗi khi danh sách kiện của sàn đổi, áp cho mọi kiện chưa bàn giao (kể cả kiện tạm): so tập (mã dòng sàn, số lượng). Khớp đúng thì chỉ gắn lại mã kiện sàn, không đổi gì khác (sàn đổi mã gói, arrange lại). Chỉ phần không khớp mới xử lý như "sàn chia lại kiện" bên dưới. Ba luật thêm (commerio-backend#238):
  - Nhóm của sàn mang mã của một kiện còn sống mà các món của nhóm nằm trọn trong kiện đó: **kiện đó giữ nhóm** (sàn giữ mã cũ cho phần còn lại), các món khác của kiện đi theo nhóm của chúng.
  - Nhóm mang mã của một kiện còn sống mà có món ngoài kiện đó (sàn gộp món vào mã kiện cũ), hoặc một món nằm ở hai nhóm: app **không tự xử lý**, giữ nguyên, đơn bật Cần xử lý.
  - Mã nhóm đang nằm ở kiện đã huỷ (hay kiện không nhận nhóm đó) thì gỡ khỏi kiện đó trước khi gắn.
- Kiện vừa lập thử giữ hàng ngay (7.4), kể cả khi đơn còn `unpaid`.

**Sàn chia lại kiện** (danh sách kiện của sàn khác danh sách trong app):
- Kiện cũ **chưa đóng** (`backordered`, `reserved`), xử lý trong một giao dịch:
  1. Kiện cũ mất mọi món thì chuyển `cancelled`; còn món (sàn giữ mã cũ cho phần còn lại) thì chỉ bớt các món chuyển đi. Phần đã giữ của món chuyển đi trả về số có thể bán.
  2. Lập kiện mới theo sàn ở `backordered`, rồi áp trạng thái sàn như kiện đã có (nhảy cóc, bàn giao bù); không đi luật "kiện lần đầu thấy" (6.1, mốc bắt đầu lấy đơn) vì hàng của nó đã nằm trong kho.
  3. Chạy phân hàng cho kiện (7.4) ngay, **xét kiện mới của đơn này trước** các kiện `backordered` khác. Vì cùng giao dịch nên đơn khác không chen vào được phần vừa trả.
  4. Kiện mới nào không giữ đủ (giữ nguyên kiện) thì ở `backordered`.
- Kiện cũ **đã đóng nhưng chưa bàn giao** (`packed`, `awaiting_pickup`): kiện cũ giữ nguyên trạng thái, vẫn giữ hàng; các món chuyển đi thành **chờ bỏ**, kiện bật cờ Cần mở lại kiện với mục đích "chia lại" (8.3; không bật Cần xử lý). Kiện mới theo sàn được lập ngay (để cập nhật của sàn theo mã mới có chỗ áp) nhưng **chờ thay**: ở `backordered` (sàn báo đã đóng gói thì theo trạng thái sàn), không giữ phần hàng còn nằm trong kiện cũ, không tham gia phân hàng cho kiện; tính vào bất biến (phần ở kiện cũ đã chờ bỏ). Sàn gom vào một kiện mới cả món của kiện đã đóng lẫn món của kiện chưa đóng: kiện mới **giữ ngay** phần từ kiện chưa đóng trong cùng giao dịch (bước 3: đơn khác không chen vào phần vừa trả), chỉ phần từ kiện đã đóng chờ thay. "Chờ thay" suy từ dòng chờ bỏ của kiện cũ đang đóng, không lưu cờ: kiện cũ mở xong, bị xác nhận mất, hay rời kho thì kiện mới tự hết chờ thay. Kho mở xong thì kiện cũ đi theo quy tắc kết quả dỡ kiện về kệ (8.3) và kiện thay của cùng đơn **giữ hàng ngay**, trước mọi kiện `backordered` khác, rồi phần dư mới phân cho kiện khác.
  - Mục đích mở khi kiện đang chờ mở vì lý do khác: chia lại thắng sửa (huỷ dòng) và kiểm kê; huỷ thắng chia lại (sàn huỷ cả kiện, hay huỷ cả đơn khi mọi món đã sang kiện thay: đơn ở Đang huỷ tới khi kho mở kiện cũ).
  - Nếu sàn báo **kiện chờ thay đã được ĐVVC lấy** trước khi kho dỡ kiện về kệ cũ: chuyển phần giữ của kiện cũ sang kiện mới, huỷ kiện cũ, rồi bàn giao kiện mới như thường; **không** chạy bàn giao bắt buộc. Kiện cũ đã có kiện thay thì không bao giờ tự ghi bàn giao. (Shopee sau khi đã báo sàn sẵn sàng thường không cho tách nữa, nên trường hợp này hiếm.)
- Kiện **đã bàn giao** không chia lại được. Sàn báo khác đi thì giữ nguyên trong app và bật cờ Cần xử lý (trên kiện và trên đơn).

**Đơn mới về, lần đầu app thấy, đã ở trạng thái muộn:**
- Đơn đã huỷ (chưa kiện nào bàn giao): lưu lại, không tác động tồn.
- Kiện đã qua bàn giao (kể cả `delivered`, `delivery_failed`, `returning`), xét **từng kiện**:
  - Kiện bàn giao **sau thời điểm bắt đầu lấy đơn** (6.1): thử giữ hàng cho kiện trước (7.4). Giữ đủ thì coi là **nhảy cóc** qua bàn giao bình thường (8.4 quy tắc 2); không đủ thì **bàn giao bắt buộc** (8.4 quy tắc 3). Sau đó áp trạng thái hiện tại. Hàng về sau đó mới cộng lại, nên không đếm hai lần.
  - Kiện bàn giao **trước thời điểm bắt đầu lấy đơn**: chỉ lưu, không tác động tồn (6.1).
- Kiện chưa bàn giao: giữ hàng như kiện mới.

**Ghép SKU:**
- Bảng ghép lưu ánh xạ (gian hàng, SKU sàn) → SKU app, hoặc → **"không quản tồn"**. "Không quản tồn" dùng cho quà tặng của sàn, combo, dịch vụ.
- Ghép một lần, các đơn sau tự áp.
- **Chưa ghép** là **cờ** trên dòng đơn, không phải trạng thái.
- Có thể ghép ở mọi trạng thái. Kiện có dòng chưa ghép thì chưa giữ hàng được.
- Dòng kiện lưu **SKU app tại lúc giữ hàng**. Đổi ánh xạ của dòng đang giữ hàng ở kiện chưa đóng: nhả phần giữ theo SKU cũ, giữ lại theo SKU mới. Kiện đã đóng thì phải qua Dỡ kiện về kệ trước, vì trong hộp là món cũ đã quét. Kiện đã bàn giao không đổi tồn theo ánh xạ mới; lệch thì đi phiếu kiểm kê.
- Ghép sang "không quản tồn", hoặc đổi một ánh xạ đã dùng cho đơn, cần **CEO duyệt** và hiện trên báo cáo, vì đây là đường xuất hàng không trừ tồn.

### 8.2 Trạng thái đơn

Đơn chỉ lưu phần **của khách**: thanh toán, huỷ, hoàn tất. Tiến độ giao **suy ra từ kiện**.

| Mã | Tên | Nghĩa | Kết thúc? |
|---|---|---|---|
| `unpaid` | Chưa thanh toán | Chưa trả tiền, hoặc khách còn được huỷ. Kiện được giữ hàng nhưng **chưa đóng gói** | |
| `processing` | Đang xử lý | Đã xác nhận. Tiến độ xem theo kiện | |
| `completed` | Hoàn thành | Mọi kiện đã dừng, có ít nhất một kiện không huỷ; hết hạn trả hàng nếu có kiện đã giao; không còn yêu cầu trả đang mở | ✔ |
| `cancelled` | Đã huỷ | Huỷ khi **chưa kiện nào** bàn giao, hoặc mọi kiện đều đã huỷ | ✔ |

| Từ → Tới | Ai hoặc cái gì | Điều kiện | Tác động |
|---|---|---|---|
| (mới) → `unpaid` | Lấy đơn | Chưa thanh toán, hoặc khách còn được huỷ | Lập kiện, giữ hàng từng kiện nếu đủ |
| (mới) → `cancelled` hoặc `completed` | Lấy đơn | Đơn về muộn đã ở trạng thái kết thúc (8.1) | Lập kiện theo sàn, xử lý tồn theo 8.1 |
| (mới), `unpaid` → `processing` | Lấy đơn | Đã thanh toán, hoặc COD đã được sàn xác nhận; hết thời gian khách được huỷ | Lập kiện nếu chưa có. Kiện `reserved` vào danh sách chờ đóng gói |
| `unpaid`, `processing` → `cancelled` | Sàn hoặc khách, sàn tự huỷ (quá hạn), hoặc shop huỷ kèm lý do | Chưa kiện nào bàn giao, **và không kiện nào đang chờ mở** | Mọi kiện → `cancelled` (8.3) |
| `processing` (giữ nguyên, cờ **Đang huỷ**) | Như dòng trên | Lệnh huỷ tới khi còn kiện đã đóng | Kiện đã đóng qua Dỡ kiện về kệ. Mọi kiện đã `cancelled` thì đơn → `cancelled`. Có kiện hoá ra đã bàn giao (sàn báo đã lấy, hoặc không tìm thấy kiện) thì đi theo "Sàn huỷ đơn khi đã có kiện bàn giao": cờ Đang huỷ gỡ khi không còn kiện chờ mở, đơn mang cờ Sàn đã huỷ (commerio-backend#238) |
| `processing` → `cancelled` | Hệ thống | Mọi kiện đều đã `cancelled` và mọi món đã huỷ (ví dụ huỷ dòng làm hết món, hoặc cờ Đang huỷ đã mở xong mọi kiện). Đơn sàn ghi `platform_cancel` (sàn huỷ), đơn khác `auto_cancel` (`21` mục 19.1). Đơn sàn còn món chưa huỷ nằm ngoài mọi kiện thì giữ `processing` (sàn còn bán món đó) | |
| `processing` → `completed` | Hệ thống | (1) Mọi kiện đã **dừng**: `delivered`, `returned`, `lost` hoặc `cancelled`, và có ít nhất một kiện không `cancelled`. (2) Có kiện `delivered` thì đã hết hạn trả hàng của sàn, tính từ kiện giao sau cùng. Sàn không trả hạn trả (Lazada) thì hạn = mốc giao + số ngày cấu hình cho gian hàng; sàn có trạng thái hết quyền trả (TikTok `COMPLETED`) thì theo trạng thái đó (`21` mục 19). (3) Không còn yêu cầu trả đang mở (`rejected` không tính là mở). (4) Mọi kiện tự giao có thu COD đã được xác nhận số thực thu | Ghi **kết quả đơn** (bên dưới) |

**Sàn huỷ đơn khi đã có kiện bàn giao:**
- Đơn **không** sang `cancelled`, vì còn hàng ngoài kho.
- Kiện chưa bàn giao → `cancelled` (kiện đã đóng thì qua Dỡ kiện về kệ, 8.3).
- Kiện đã bàn giao **giữ nguyên trạng thái** và chạy tiếp theo cập nhật của sàn (thường sàn sẽ báo giao thất bại rồi hoàn). App không tự ép sang `returning`.
- Đơn bật cờ **Sàn đã huỷ**, tự sang `completed` khi các kiện đã dừng.

**Kết quả đơn** (lưu lúc `completed`, cập nhật nếu kiện mở lại): **Giao đủ** (mọi kiện không huỷ đều `delivered`), **Giao một phần** (có kiện `delivered`, có kiện `returned` hoặc `lost`), **Không giao được** (không kiện nào `delivered`). Báo cáo doanh thu và số đơn thành công chỉ tính theo phần đã giao, nên đơn "Không giao được" không bị đếm là đơn bán thành công.

**Đơn đã `completed` mà một kiện mở lại** (ví dụ kiện `lost` được sàn báo đã giao, hoặc tìm thấy): đơn giữ nguyên `completed`, bật cờ Cần xử lý.

**Trạng thái hiển thị của đơn** (tính từ kiện, không lưu):
- Đơn `unpaid`, `cancelled`: hiện đúng trạng thái đơn.
- Đơn `processing` hoặc `completed`, bỏ qua kiện `cancelled`, lấy theo thứ tự ưu tiên:
  1. Có kiện ở nhánh lỗi (`delivery_failed`, `returning`, `lost`): hiện trạng thái đó, ưu tiên Thất lạc → Giao thất bại → Đang hoàn hàng.
  2. Còn kiện chưa dừng: hiện trạng thái của kiện **đi chậm nhất** trên luồng chính: Thiếu hàng → Chờ đóng gói → Đã đóng gói → Chờ lấy hàng / Shop tự giao → Đang vận chuyển.
  3. Mọi kiện đã dừng: tất cả `delivered` thì "Đã giao"; tất cả `returned` thì "Đã hoàn về kho"; lẫn lộn thì "Giao một phần". Đơn `completed` hiện thêm nhãn Hoàn thành.
- Đơn nhiều kiện kèm nhãn **"x/y kiện đã giao"**.

**Cờ trên đơn** (không phải trạng thái):
- **Cần xử lý**.
- **Chưa liên kết SKU** (trên dòng).
- **Yêu cầu huỷ**.
- **Sắp trễ hạn** (còn kiện chưa bàn giao và còn ≤ 25% thời gian tới hạn chuẩn bị hàng của sàn, 8.5).
- **Đã trễ hạn bàn giao** (còn kiện chưa bàn giao mà đã qua hạn chuẩn bị hàng của sàn). Hai cờ không bật cùng lúc: qua hạn thì tắt Sắp trễ hạn, bật Đã trễ hạn bàn giao.
- **Yêu cầu trả hàng**.
- **Sàn đã huỷ**.
- **Đang huỷ** (đã có lệnh huỷ, còn kiện chờ mở).
- **Chênh lệch COD** (số thực thu khác số phải thu).

**Cờ trên kiện:**
- **Cần xử lý**.
- **Lỗi lấy mã vận đơn**.
- **Cần mở lại kiện** (8.3).
- **Chờ xác nhận COD** (kiện tự giao có thu COD, 8.3).
- **Sàn chưa xác nhận lấy hàng** (8.3).

### 8.3 Trạng thái kiện

| Mã | Tên | Nghĩa | Kết thúc? |
|---|---|---|---|
| `backordered` | Thiếu hàng | Chưa giữ đủ mọi món của kiện, hoặc có dòng chưa ghép | |
| `reserved` | Chờ đóng gói | Giữ đủ. Đóng gói được khi đơn đã `processing` | |
| `packed` | Đã đóng gói | Đã nhặt, quét đủ món và đóng hộp; chưa dán nhãn sàn. Hàng vẫn tính trong tồn thực | |
| `awaiting_pickup` | Chờ lấy hàng | (a) Đã báo sàn sẵn sàng giao, đã lấy vận đơn và dán nhãn | |
| `self_delivering` | Shop tự giao | (b) Nhân viên mang đi; đã bàn giao | |
| `in_transit` | Đang vận chuyển | ĐVVC đã lấy kiện | |
| `delivered` | Đã giao | Khách đã nhận kiện | Dừng |
| `delivery_failed` | Giao thất bại | Chưa giao được | |
| `returning` | Đang hoàn hàng | Kiện đang quay về kho | |
| `returned` | Đã hoàn về kho | Đã quét nhận, đã sinh phiếu kiểm hàng hoàn | ✔ |
| `lost` | Thất lạc | ĐVVC hoặc sàn xác nhận mất, hoặc người dùng đánh dấu sau khi khiếu nại | Dừng, nhưng còn mở lại được (bảng dưới) |
| `cancelled` | Đã huỷ | Bỏ trước khi bàn giao: đơn huỷ, sàn chia lại kiện, hoặc huỷ dòng làm kiện hết món | ✔ |

"Dừng" là điều kiện để đơn hoàn tất (8.2), chưa phải kết thúc của kiện: kiện `delivered` vẫn có thể nhận yêu cầu trả (9), kiện `lost` vẫn có thể được tìm thấy.

```
 lập kiện ─┬─▶ reserved ⇄ backordered
           └─▶ backordered
 reserved ⇄ packed   (packed, awaiting_pickup → reserved hoặc cancelled sau khi dỡ kiện về kệ;
                      đóng gói chỉ khi đơn processing)
 packed ─┬─(a)▶ awaiting_pickup ─▶ in_transit ─┬─▶ delivered
         └─(b)▶ self_delivering ───────────────┤
                       ▲                       ▼
                       └── giao lại ── delivery_failed ── giao lại ─▶ in_transit
                                               │
                                               ▼
                                           returning ─▶ returned
 in_transit, self_delivering ─▶ returning   (sàn báo hoàn thẳng)
 delivery_failed ─▶ delivered   (sàn báo giao lại thành công)
 in_transit ─▶ awaiting_pickup  (huỷ bàn giao nhầm do kho quét nhầm, CEO duyệt)
 in_transit, self_delivering, delivery_failed, returning ─▶ lost ─▶ returned (tìm thấy)
 Mọi trạng thái trước bàn giao (backordered … awaiting_pickup) ─▶ cancelled
   (kiện đã đóng thì qua Dỡ kiện về kệ)
```

**Giữ hàng:**

| Từ → Tới | Ai hoặc cái gì | Điều kiện | Tồn |
|---|---|---|---|
| (lập) → `reserved` hoặc `backordered` | Hệ thống | Giữ đủ mọi dòng có quản tồn của kiện thì `reserved` | Giữ cả kiện nếu đủ |
| `backordered` → `reserved` | Hệ thống | Giữ đủ (7.4) | Tăng phần giữ |
| `reserved` → `backordered` | Hệ thống hoặc kho | Bị lấy lại phần giữ, hoặc nhặt thiếu (kèm phiếu chuyển chờ xử lý hoặc phiếu kiểm kê) | Trả phần giữ |

**Đóng gói và bàn giao:**

| Từ → Tới | Ai hoặc cái gì | Điều kiện | Tồn |
|---|---|---|---|
| `reserved` → `packed` | Kho | Đơn đã `processing`. Quét đủ từng món của kiện. Kiện trong nhóm gói (8.1): mọi kiện của nhóm cùng đủ điều kiện | |
| `packed`, `awaiting_pickup` → `reserved` | Kho | Xác nhận đã dỡ kiện về kệ (xem Dỡ kiện về kệ bên dưới); kiện còn món | Giữ phần còn lại, trả phần bị bỏ |
| `packed` → `awaiting_pickup` | Kho | Theo đúng thứ tự của sàn: báo sàn sẵn sàng giao (Shopee `ship_order`, TikTok arrange), lấy vận đơn, in nhãn, dán. Lazada cấp vận đơn ngay lúc đóng gói nên kho in và dán nhãn được khi kiện còn `packed`, trước khi báo sàn, như Seller Center; TikTok chỉ cấp vận đơn sau khi báo sàn nên in sau bước báo sàn. App cho in khi kiện có mã kiện sàn và mã vận đơn, không xét trạng thái (commerio-backend#239, PR #446; `tich-hop-san/lazada.md` mục 11.8). Đơn Lazada người bán tự giao (SOF) sàn không cấp vận đơn, in phiếu giao của shop. Lỗi thì thử lại; kiện ở lại `packed` kèm cờ Lỗi lấy mã vận đơn. Sau bước này shop thường không còn tự huỷ hay tách kiện được | |
| `packed` → `self_delivering` | Kho | Gian hàng được sàn cho tự vận chuyển | **Bàn giao kiện** |
| `awaiting_pickup` → `in_transit` | Sàn báo đã lấy, **hoặc** kho quét bàn giao, tính lần tới trước | Kho quét mà sàn chưa xác nhận lấy sau 24 giờ: bật cờ "Sàn chưa xác nhận lấy hàng" | **Bàn giao kiện** (đúng một lần) |
| `in_transit` → `awaiting_pickup` | Kho, **CEO duyệt** | Chỉ khi kiện vào `in_transit` do kho quét, sàn vẫn chưa xác nhận lấy, và hàng còn ở kho. Đơn đã có cờ Đang huỷ hoặc Sàn đã huỷ thì tự tạo việc Dỡ kiện về kệ ngay sau đó | Huỷ bàn giao nhầm: tồn thực và đang giữ cộng lại |

**Giao và kết thúc:**

| Từ → Tới | Ai hoặc cái gì | Điều kiện | Tồn |
|---|---|---|---|
| `in_transit`, `delivery_failed` → `delivered` | Sàn | `delivery_failed` → `delivered`: ĐVVC giao lại thành công mà sàn không báo `in_transit` trước | |
| `self_delivering` → `delivered` | Sàn xác nhận; nếu sàn không hỗ trợ thì người giao báo | Kiện có thu COD: ghi **số phải thu** của kiện; kiện bật cờ Chờ xác nhận COD tới khi **người duyệt khác** (kho hoặc CEO) nhập số thực thu. Lệch thì đơn bật cờ Chênh lệch COD; không chặn trạng thái kiện | |
| `in_transit`, `self_delivering` → `delivery_failed` | Sàn; với tự giao là người giao | Có lý do | |
| `delivery_failed` → `in_transit` | Sàn giao lại | Kiện (a) | |
| `delivery_failed` → `self_delivering` | Người giao đi giao lại | Kiện (b) | |
| `delivery_failed` → `returning` | Sàn, **hoặc người dùng chuyển tay** sau 3 ngày sàn không cập nhật | | |
| `in_transit`, `self_delivering` → `returning` | Sàn (ví dụ khách từ chối nhận ở cửa, hoặc sàn huỷ vì giao không thành công); với tự giao là người khác người giao | | |
| `returning` → `returned` | Kho quét nhận | | Chờ xử lý + số quét; sinh phiếu kiểm hàng hoàn |
| `in_transit`, `self_delivering`, `delivery_failed`, `returning` → `lost` | Sàn xác nhận, hoặc người dùng đánh dấu sau khiếu nại | Đánh dấu tay: kèm mã khiếu nại, **người duyệt khác** (CEO, hoặc kho khác người đánh dấu) xác nhận | Không đổi (đã trừ lúc bàn giao). Ghi bồi thường nếu có |
| `packed`, `awaiting_pickup` → `lost` | Kho báo, **người duyệt khác** xác nhận | Chỉ khi Dỡ kiện về kệ mà không tìm thấy kiện, sàn không báo đã lấy | Ghi **bàn giao kiện** trước, rồi `lost` |
| `lost` → `returned` | Kho quét nhận kiện tìm thấy | | Như `returned` |
| `lost`, `returning` → `in_transit` hoặc `delivered` | Sàn | Chỉ khi trạng thái hiện tại do **người chuyển tay**. Bật cờ Cần xử lý | Không đổi |
| `backordered`, `reserved` → `cancelled` | Hệ thống | Đơn huỷ; sàn chia lại kiện (8.1); hoặc huỷ dòng làm kiện hết món | Trả phần đã giữ |
| `packed`, `awaiting_pickup` → `cancelled` | Kho | Đã xác nhận dỡ kiện về kệ; lý do như dòng trên | Trả phần đã giữ |
| `packed`, `awaiting_pickup` → `cancelled` | Sàn | Kiện thay đã được ĐVVC lấy trước khi kho dỡ kiện cũ, kiện cũ hết món (8.1; thao tác `replaced`, commerio-backend#238) | Phần giữ chuyển sang kiện thay |

**Dỡ kiện về kệ** (kiện `packed` hoặc `awaiting_pickup` cần huỷ, huỷ dòng, hay đóng lại theo sàn):
- Hệ thống không đổi trạng thái kiện ngay. Kiện bật cờ **Cần mở lại kiện**, kho nhận việc "dỡ kiện về kệ, đưa hàng về kệ"; kiện **vẫn giữ hàng** cho tới khi kho xác nhận, vì hàng vẫn nằm trong kiện. Phần sẽ bị bỏ được đánh dấu **chờ bỏ** trên dòng kiện, không tính vào bất biến dòng kiện (8).
- Kiện `awaiting_pickup` đã có vận đơn hiệu lực trên sàn: **giữ vận đơn**, trừ khi sàn xác nhận đã huỷ yêu cầu lấy hàng. Đóng lại xong thì `packed → awaiting_pickup` dùng lại vận đơn cũ, chỉ in lại nhãn, không gọi lại API báo sẵn sàng. Mở kiện như vậy không gọi đóng gói lại (repack) trên sàn; đóng lại cũng không gọi đóng gói của sàn (commerio-backend#238: cột `waybill_kept`, tắt khi kiện báo sẵn sàng lại hay sàn đổi mã kiện).
- Kiện đang chờ dỡ kiện về kệ **không báo sẵn sàng, không quét bàn giao** được: mở kiện trước (commerio-backend#238), vì bàn giao lúc đó sẽ trừ cả phần chờ bỏ. Kiện chờ thay (8.1) cũng vậy: hàng của nó còn trong kiện cũ, kiện cũ vẫn giữ phần đó, nên mở kiện cũ trước.
- Sàn báo kiện đã rời kho (ĐVVC lấy) khi kho chưa dỡ: đi theo sàn, bàn giao trừ **mọi** món trong kiện kể cả phần chờ bỏ (hộp rời kho còn nguyên món); cờ Cần mở lại kiện gỡ. Kiện chờ dỡ để huỷ, sửa hay chia lại thì bật Cần xử lý "Sàn báo kiện rời kho khi còn chờ dỡ kiện về kệ" để người xem (có thể xuất thêm một lần nếu kho đã gỡ món ra mà chưa bấm mở; lệch thì kiểm kê); chờ dỡ vì kiểm kê thì gỡ cờ, không báo. Kiện thay (nếu có) hết chờ thay, đi phân hàng như kiện `backordered` thường.
- **Kết quả dỡ kiện về kệ** (một quy tắc chung cho huỷ, huỷ dòng, chia lại kiện, tách gói gộp), khi kho xác nhận đã mở:
  - Kiện còn món **và** mã kiện sàn vẫn còn trong danh sách của sàn → `reserved`.
  - Kiện hết món, đơn bị huỷ, hoặc mã kiện sàn đã bị sàn bỏ → `cancelled`; kiện thay (nếu có) chạy các bước 1–4 của 8.1.
  - Phần bị bỏ trả về số có thể bán.
- Kho **không tìm thấy kiện**: nếu sàn báo ĐVVC đã lấy thì đi theo sàn (bàn giao như thường). Nếu không, kho báo, **người duyệt khác** xác nhận, hệ thống ghi bàn giao rồi chuyển `lost`.

**Bàn giao kiện:** tồn thực và đang giữ giảm đúng theo các món **trong kiện đó**; giá vốn lúc bàn giao được lưu vào dòng kiện. Kiện khác của cùng đơn không đổi.

**Chuyển tay với kiện tự giao (b):** `→ returning` và `→ lost` phải do người **khác người giao** (kho hoặc CEO), giống xác nhận COD. Nếu không, người giao có thể báo thất bại rồi tự đánh dấu mất để giữ hàng và tiền.

**Huỷ dòng** (sàn cho shop huỷ SKU hết hàng, hoặc khách sửa đơn), chỉ khi các kiện chứa dòng đó chưa bàn giao:
- Kiện chưa đóng (`backordered`, `reserved`): giảm dòng kiện tương ứng và trả ngay phần giữ của phần bị bỏ. Kiện hết món thì `cancelled`.
- Kiện đã đóng (`packed`, `awaiting_pickup`): đi qua **Dỡ kiện về kệ**; phần giữ chỉ trả khi kho xác nhận.
- Kiện `backordered` còn lại thì thử giữ lại cả kiện.
- Mọi kiện của đơn đều huỷ thì đơn → `cancelled` (8.2).

Phần MVP đã làm (commerio-backend#205, sàn báo huỷ một món; huỷ vì giao không thành là kiện hoàn về, không phải huỷ dòng):
- Xét theo từng kiện chứa món; kiện đã rời kho thì không đổi gì (E96).
- Kiện chưa đóng: xoá dòng kiện, trả phần giữ của dòng, xếp lượt phân hàng cho SKU của kiện; kiện giữ trạng thái, lịch sử ghi một dòng "Sàn huỷ n món".
- Kiện đã đóng: dòng **chờ bỏ** (`pending_drop_qty`), kiện chờ mở để sửa, vẫn giữ hàng; kho mở kiện thì bỏ dòng và trả phần giữ. Kiện `awaiting_pickup` mở được từ commerio-backend#238 (giữ vận đơn, 8.3).
- Kiện hết món: đường huỷ cả kiện (kiện đã đóng thì mọi dòng chờ bỏ, mở kiện là huỷ kiện, rồi đơn → `cancelled`).
- Đơn lần đầu về app đã có món huỷ: món đó không vào kiện (kiện chưa rời kho).
- Số đã huỷ ghi trên dòng đơn (`cancelled_qty`); CSDL ép bằng: số còn hiệu lực trên các kiện chưa huỷ = số còn hiệu lực của dòng đơn (§8 trên, `19` §3.4).
- Chưa làm: huỷ dòng do shop sửa đơn tay.

**Yêu cầu huỷ từ khách** (sàn hỏi ý shop):
- Bật cờ, trạng thái giữ nguyên.
- Shop chấp nhận: đơn chuyển `cancelled` (hoặc theo cách huỷ khi đã có kiện bàn giao, 8.2).
- Shop từ chối: gỡ cờ.

**Đổi hàng:** sàn tạo đơn thay thế (thường giá 0). App kéo về như đơn thường, có liên kết tới đơn gốc.

### 8.4 Quy tắc với cập nhật từ sàn

1. **Bảng chuyển hợp lệ** (8.2 cho đơn, 8.3 cho kiện) thay cho thứ hạng tuyến tính.
   - Cập nhật từ sàn chỉ áp nếu là một chuyển có trong bảng. Ngoại lệ là nhảy cóc (quy tắc 2).
   - Bản cũ tới muộn bị bỏ qua: so thời điểm cập nhật của sàn với lần áp cuối, tính riêng cho đơn và cho từng kiện.
   - Trạng thái kiện của sàn áp vào kiện có cùng mã kiện sàn. Sàn chỉ báo trạng thái ở cấp đơn mà đơn có đúng một kiện thì áp vào kiện đó; đơn nhiều kiện thì bật cờ Cần xử lý. Đây là **ngoại lệ có chủ ý** của quy tắc 8, chỉ dùng khi sàn không có trạng thái theo kiện.
2. **Nhảy cóc**, ví dụ kiện từ `reserved` tới `in_transit` khi shop thao tác trên app của sàn:
   - Cho phép nếu là đi tới trên luồng chính của kiện.
   - Bù tác động tồn của các bước bị bỏ qua, đúng một lần.
   - Kiện chưa bàn giao (`backordered` … `awaiting_pickup`) mà sàn báo luôn nhánh giao lỗi (`delivery_failed`, `returning`) cũng xử lý như nhảy cóc: bù bàn giao (trừ tồn một lần, không đủ thì bàn giao bắt buộc theo quy tắc 3) rồi áp. Hàng chắc chắn đã rời kho; giữ cờ thì kiện kẹt, không tới được quét nhận hàng hoàn (commerio-backend#199 phần c). Sàn báo `lost` cho kiện chưa bàn giao cũng xử lý như vậy: ĐVVC làm mất nghĩa là kiện đã rời kho, chỉ bật cờ thì tồn còn tính hàng không còn (commerio-backend#238).
3. **Bàn giao bắt buộc**: sàn báo một kiện đã giao cho ĐVVC trong khi kiện đó chưa giữ đủ (kiện `backordered`, hoặc kiện vừa lập từ dữ liệu sàn đã qua bàn giao).
   - Trước hết thử giữ hàng cho kiện (7.4), chỉ xét các dòng đã ghép. Các dòng đã ghép giữ đủ thì đi như nhảy cóc (quy tắc 2) cho phần đó, không bật "Tồn âm" hay bắt kiểm kê; dòng chưa ghép xử lý như dòng cuối dưới đây.
   - Không đủ thì ghi nhận theo sàn.
   - Dòng kiện đã ghép: tồn thực trừ đủ số của kiện, đang giữ trừ đúng phần đã giữ cho kiện. Tồn có thể vỡ bất biến (7.1).
   - Chạy ngay bước lấy lại phần giữ (7.4).
   - Bật cờ Cần xử lý và **bắt buộc lập phiếu kiểm kê** cho SKU.
   - Dòng chưa ghép: chưa trừ, ghép xong mới trừ, giá vốn lưu lúc đó.
4. **Sàn báo huỷ sau khi đã có kiện bàn giao** (8.2):
   - Không trả tồn ngay.
   - Kiện đã bàn giao giữ trạng thái, chạy tiếp theo cập nhật của sàn; hàng chỉ cộng lại khi kiện tới `returned`.
   - Kiện mang cờ "Sàn chưa xác nhận lấy hàng" mà đơn bị sàn huỷ: bắt buộc xử lý cờ trước (huỷ bàn giao nhầm nếu hàng còn ở kho, hoặc khiếu nại), không được đánh dấu `lost` khi chưa xử lý.
   - Ngoại lệ: lý do huỷ của sàn là **giao không thành công** hoặc **trả về người gửi** thì kiện đã bàn giao (chưa `delivered`) sang `returning` ngay, vì sàn thường không báo thêm bước hoàn riêng. Bảng ánh xạ đọc lý do huỷ để phân biệt. Lazada: món có `cancel_return_initiator = cancellation-failed Delivery` (không có mã lý do riêng; `tich-hop-san/lazada.md` 11.5).
5. **Cập nhật không áp được** (trạng thái không ánh xạ được, hoặc ánh xạ được nhưng không có trong bảng chuyển và không phải nhảy cóc): giữ trạng thái cũ, bật cờ Cần xử lý kèm dữ liệu gốc. Không có cập nhật nào bị bỏ qua mà không báo, trừ bản cũ tới muộn.
6. **Mỗi kiện về chỉ gắn một luồng:**
   - Hoàn **trước** khi khách nhận: luồng `returning` của **chính kiện đó**.
   - Trả **sau** khi khách nhận: luồng yêu cầu trả (9).
   - Bảng ánh xạ phải phân biệt hai luồng này, vì có sàn gọi chung là "return".
7. **Danh sách kiện của sàn đổi:** xử lý theo "sàn chia lại kiện" (8.1).
8. **Bảng ánh xạ trạng thái** là cấu hình theo từng sàn, tách riêng cho đơn và cho kiện; đối chiếu tài liệu từng sàn ở `tich-hop-san/` khi làm.
   - Trạng thái kiện lấy từ **trạng thái vận chuyển theo kiện** của sàn (Shopee: `logistics_status` theo mã kiện; TikTok: trạng thái package), không suy từ trạng thái đơn.
   - Trạng thái đơn của sàn chỉ dùng cho phần của khách: thanh toán, huỷ, hoàn tất.

### 8.5 Hạn và nhắc

| Việc | Nhắc khi |
|---|---|
| Đề nghị `ordered` quá ngày giao dự kiến | Nhắc người lập và người đặt NCC |
| Phiếu nhận ở Đang kiểm hàng quá 24 giờ | Nhắc kho và CEO (4.1) |
| Phiếu nhận ở "Thiếu hàng, chờ xử lý" quá 7 ngày | Nhắc kho (4.1) |
| Phiếu trả NCC ở `sent` quá 14 ngày | Nhắc kho hoặc CEO chốt kết quả |
| Hạn chuẩn bị hàng của sàn | Còn 25% thời gian, xét từng kiện chưa bàn giao (cờ Sắp trễ hạn). Quá hạn mà còn kiện chưa bàn giao thì đơn đổi sang cờ Đã trễ hạn bàn giao; sàn tự huỷ thì kéo về như đơn huỷ |
| Dòng chưa ghép SKU | Ngay khi xuất hiện |
| Kiện `backordered` | Ngay khi vào, và khi sắp quá hạn chuẩn bị |
| Kiện `self_delivering` quá 2 ngày | Nhắc người giao |
| Kiện `delivery_failed` quá 3 ngày | Cho phép chuyển tay sang `returning` |
| Kiện `returning` hoặc `in_transit` quá 14 ngày | Khiếu nại ĐVVC hoặc sàn; cho phép đánh dấu `lost` |
| Hàng ở chờ xử lý quá 7 ngày | Nhắc kho |
| Cờ "Yêu cầu huỷ" | Ngay; hạn phản hồi theo sàn |
| Cờ "Tồn âm" | Ngay; nhắc mỗi ngày tới khi có phiếu kiểm kê |

## 9. Yêu cầu trả hàng

Khách trả sau khi đã nhận. Sàn quyết định phần lớn; app ghi nhận và xử lý phần hàng.

**Gắn với đơn:**
- Yêu cầu gắn với đơn và từng dòng đơn, kèm số lượng, và với các kiện chứa phần đó.
- Yêu cầu từ sàn **luôn được nhận**. Nếu kiện liên quan trong app chưa `delivered`:
  - Kiện còn trên luồng chính (`in_transit`, `self_delivering`, `delivery_failed`): đưa tới `delivered` như nhảy cóc (8.4 quy tắc 2), bật cờ Cần xử lý.
  - Kiện ở `returning`, `lost`: giữ nguyên, yêu cầu và đơn bật cờ Cần xử lý để người dùng đối chiếu với sàn.
  - Kiện đã `returned` (hàng đã về kho): giữ nguyên; yêu cầu bật cờ Cần xử lý và **không** sinh phiếu kiểm hàng hoàn lần nữa. Hàng về theo yêu cầu (nếu có) đi như kiện không khớp bên dưới.
- Đơn `processing` có yêu cầu đang mở thì chưa chuyển `completed`.
- Đơn đã `completed` vẫn nhận yêu cầu trả tới muộn. Đơn giữ nguyên `completed`, chỉ bật cờ.
- Giá vốn của hàng trả: theo dòng kiện đã giao. Dòng đơn nằm ở nhiều kiện đã giao thì lấy bình quân gia quyền các dòng kiện đó.

| Mã | Tên | Ghi chú |
|---|---|---|
| `requested` | Chờ phản hồi | Đơn bật cờ "Yêu cầu trả hàng" |
| `rejected` | Đã từ chối | Gần như kết thúc: sàn phân xử lại thì mở ra |
| `refund_only` | Chỉ hoàn tiền | Kết thúc; không đổi tồn |
| `awaiting_return` | Chờ hàng hoàn về | |
| `received` | Đã nhận hàng hoàn | Chờ xử lý + số quét; sinh phiếu kiểm hàng hoàn |
| `closed` | Hoàn thành | Kết thúc; ghi kết quả hoàn tiền của sàn |

**Chuyển trạng thái:**
- `requested` → `rejected`, `refund_only`, hoặc `awaiting_return`.
- `requested` → `closed`: khách rút yêu cầu, hoặc sàn tự đóng. Không đổi tồn.
- `rejected` không tính là yêu cầu đang mở khi xét hoàn tất đơn (8.2); sàn mở lại thì đơn đã `completed` chỉ bật cờ.
- `rejected` → `refund_only` hoặc `awaiting_return`: sàn phân xử cho khách sau khiếu nại.
- `awaiting_return` → `received` → `closed`. Đóng khi phiếu kiểm hàng hoàn đã ghi sổ.
- `awaiting_return` → `closed`: khách không gửi hàng, hoặc sàn tự đóng. Không đổi tồn.

**Trường hợp đặc biệt:**
- **Hàng về sai hoặc thiếu so với yêu cầu:** ghi phần "thiếu/sai" trên phiếu kiểm hàng hoàn, bật cờ **Khiếu nại sàn**.
- **Kiện trả về không khớp yêu cầu nào** (ví dụ yêu cầu đã đóng): kho nhận vào chờ xử lý kèm cờ Cần xử lý, phiếu kiểm hàng hoàn nháp sinh tự động lúc nhận, số dự kiến bằng số quét (đổi 11/11/2026; trước đây ghi lập phiếu thủ công). Nếu sau đó sàn mới mở yêu cầu cho kiện này, người dùng **gắn kiện đã nhận** vào yêu cầu; yêu cầu sang `received` mà không quét và không cộng chờ xử lý lần nữa.
- **Trả một phần đơn:** yêu cầu có dòng và số lượng riêng.
- **Khách gửi trả thành nhiều kiện:** kiện về đầu tiên đưa yêu cầu sang `received`. Kiện về sau: phiếu kiểm hàng hoàn của yêu cầu còn nháp thì quét thêm vào phiếu đó; đã ghi sổ thì đi như kiện không khớp ở trên.

## 10. Dòng tiền và đối soát

Sơ đồ trong `so-do-vong-doi/`: `dong-tien.html` (luồng tiền), `thanh-toan.html` (trạng thái thanh toán), `doi-soat.html` (đối soát quyết toán), `phien-ban-cau-hinh.html` (phiên bản cấu hình phí, thuế).

Tiền đi theo một chiều:
1. Khách trả tiền vào **ví sàn**; sàn giữ hộ tới khi đơn giao xong.
2. Sàn trừ phí, và trừ thuế nếu người bán là hộ kinh doanh.
3. Phần còn lại sàn quyết toán vào số dư của shop, shop rút về ngân hàng.
4. Từ ngân hàng, tiền đi trả NCC, quảng cáo, vận hành, thuế; phần còn lại là lợi nhuận.

**Phạm vi:**
- MVP, làm trước: sổ thu chi theo đơn với số **ước tính** (10.1), lãi theo đơn và SKU (10.2), loại hình thuế của công ty (10.4).
- MVP, làm sau nhóm nhập–kho–sàn–đơn (từ 26/10/2026, trước đó để sau MVP): khớp quyết toán của sàn (10.3), xuất sang phần mềm kế toán (10.5), dự báo dòng tiền (10.6).
- MVP không chờ tiền về mới hoàn tất đơn (8.2).

**Nguyên tắc:**

| # | Nguyên tắc | Hệ quả |
|---|---|---|
| T1 | **Sổ thu chi giống thẻ kho (N2, N3)**: mỗi khoản là một dòng, có loại khoản, đơn hoặc kiện hoặc chứng từ gốc, cờ ước tính hay thực tế. Không sửa dòng đã ghi | Sai thì ghi dòng điều chỉnh; truy được vì sao lãi đổi |
| T2 | **Ghi gộp**: doanh thu ghi theo giá bán, từng loại phí ghi riêng. Không ghi thẳng số thực nhận | Biết được phí nào ăn vào lãi (cách MISA ghi đơn sàn) |
| T3 | **Tiền ở sàn chưa phải tiền của shop**: là khoản phải thu sàn cho tới khi về ngân hàng | Báo cáo tách "đang ở sàn" và "đã về ngân hàng" |
| T4 | **Sàn là nguồn sự thật cho số đã trừ** (mở rộng N6). App chỉ ước tính trước theo cấu hình phí (6.2) | Có quyết toán thì số thật thay số ước tính |
| T5 | **Không cứng hoá mức phí và thuế suất**: đều là cấu hình có phiên bản, CEO duyệt | Sàn đổi phí, luật đổi thuế thì đổi cấu hình, không sửa code |

### 10.1 Các khoản tiền của một đơn

| Khoản | Chiều | Nguồn ước tính | Ghi khi |
|---|---|---|---|
| Doanh thu hàng: giá bán sau voucher shop | vào | Dòng đơn | Kiện `delivered` |
| Sàn trợ giá: voucher sàn, freeship sàn | vào | Dữ liệu đơn | Kiện `delivered` |
| Ship khách trả; phí ship đầy đủ | vào; ra | Dữ liệu đơn | Kiện `delivered` |
| Phí bắt buộc: phí cố định hoặc hoa hồng, phí giao dịch, phí hạ tầng hoặc xử lý đơn | ra | Cấu hình phí của gian hàng (6.2); hoa hồng theo category sàn của SKU | Kiện `delivered` |
| Phí tuỳ chọn: Voucher Xtra, Freeship Xtra, hoa hồng affiliate | ra | Cấu hình gian hàng; affiliate theo dữ liệu đơn | Kiện `delivered` |
| Thuế sàn khấu trừ (chỉ hộ kinh doanh) | ra, là tạm nộp | Loại hình thuế (10.4) | Kiện `delivered` |
| Hoàn tiền khách | ra | Yêu cầu trả `refund_only` hoặc đã nhận hàng trả (9); tối đa bằng doanh thu đã ghi của các dòng trả | Yêu cầu sang trạng thái đó |
| Phí khi hoàn, trả: phí không được hoàn, ship chiều về | ra | Cấu hình "phí khi hoàn" của gian hàng | Kiện `returned`, yêu cầu trả đóng |
| Bồi thường thất lạc, hư hỏng | vào | Không ước tính | Sàn báo duyệt bồi thường |
| Phạt, điều chỉnh khác của sàn | ra | Không ước tính | Chỉ có từ quyết toán (10.3) |

- Ship: dòng ra là phí ship đầy đủ, freeship sàn nằm ở "Sàn trợ giá", nên ship khách trả + freeship sàn − phí ship đầy đủ = −(phần shop chịu). Đơn nhiều kiện: ship cấp đơn ghi một lần vào kiện đầu tiên báo giao xong.

**Khoản không gắn đơn**, ghi theo gian hàng hoặc công ty:
- Theo gian hàng: quảng cáo (nạp ví ads hoặc trừ vào số dư), phí dịch vụ theo tháng, phạt không gắn đơn.
- Ngoài sàn:
  - Tiền trả NCC theo phiếu nhận (4.2); NCC hoàn tiền theo phiếu trả NCC (4.3).
  - COD tự giao đã xác nhận (8.3).
  - Chi vận hành: lương, kho, bao bì.

**Đơn huỷ, hoàn, trả:**
- Đơn huỷ khi chưa kiện nào bàn giao: không phát sinh khoản nào.
- Kiện hoàn về (`returned`): không có doanh thu cho phần đó. Phí đã thu có thể không được hoàn: ví dụ phí xử lý đơn của Lazada không hoàn; phí giao dịch của Shopee không hoàn, trừ lý do "chưa nhận được hàng". Ước tính theo cấu hình "phí khi hoàn", số thật lấy từ quyết toán.
- Trả hàng sau khi nhận: ghi hoàn tiền khách. Giá vốn của phần trả được ghi giảm nếu hàng bán lại được (7.1); hỏng hoặc xuất huỷ thì giá vốn vẫn tính vào đơn.
  - Phí của phần trả: giữ các dòng phí ước tính đã ghi lúc giao, app không tự ghi hoàn phí. Sàn hoàn phí nào thì lấy theo quyết toán (10.3).
  - Thuế sàn khấu trừ của phần trả: không ghi ước tính, lấy theo quyết toán của sàn (10.3, 10.4).
- Sàn báo hoàn tiền mà đơn chưa có doanh thu cho phần trả (kiện chưa giao, hoặc kiện COD hoàn về nên chưa thu): chỉ ghi hoàn tiền tới mức doanh thu đã ghi của các dòng trả. Phần vượt không ghi; yêu cầu trả bật cờ Cần xử lý để người dùng đối chiếu với sàn. Ví dụ: đơn COD hoàn về, sàn vẫn báo đã hoàn 110.000 ₫; doanh thu đã ghi của dòng trả là 0 nên sổ không có dòng hoàn tiền nào, Phải thu sàn và lãi theo đơn không âm.

**Phí tham khảo** (~~10/2026, nguồn thứ cấp~~ sửa 22/11/2026 theo trang chính sách chính thức, truy cập 21/11/2026, chi tiết và câu trích ở `.claude/issues/luong-san-pham/tra-phi-san.md`; dùng để soạn biểu phí mẫu, `21` mục 21.6; sàn đổi phí thường xuyên, luôn đối chiếu Seller Center):

| Sàn | Phí bắt buộc | Tuỳ chọn |
|---|---|---|
| Shopee | Phí cố định theo ngành; phí xử lý giao dịch 6% (từ 01/05/2026); phí hạ tầng 3.000đ/đơn | Voucher Xtra 5,5%, tối đa 50.000đ/sản phẩm; Freeship Xtra; affiliate; ads |
| TikTok Shop | Hoa hồng theo ngành cấp 3 (bảng trong tệp "Phí suất từ ngày 20 tháng 10 năm 2026"); ngành không có trong bảng: mặc định **14,00%** shop thường, **16,00%** Mall (từ 03/08/2026), tính trên giá gốc trừ chiết khấu người bán; phí giao dịch **6%** (đơn từ 09/05/2026), giảm 0–1,5% theo bậc chi quảng cáo 30 ngày từ 21/10/2026; phí xử lý đơn **3.000đ/đơn** giao thành công; phí vận hành logistic kiện > 10 kg từ 3.000đ tới 65.000đ/kiện (từ 12/10/2026) | Voucher Xtra 5,0%, tối đa 50.000đ/sản phẩm (tính cả đơn không dùng voucher); Freeship Xtra (không có trang chính thức ghi mức); affiliate; ads |
| Lazada | Phí cố định theo ngành (tệp đính kèm, shop thường từ 02/07/2025, LazMall từ 04/06/2026), đã gồm GTGT 8%, tính trên giá niêm yết; shop kích hoạt dưới 90 ngày miễn phí cố định 30 ngày; phí xử lý đơn hàng (tên cũ "Phí thanh toán", từ 01/01/2024): không có trang chính thức ghi tỷ lệ | LazCoins; Freeship Max (không có trang ghi mức); affiliate; ads |

- Mức phí đã gồm VAT; sàn xuất hoá đơn phí cho người bán.
- Phí cố định thường tính trên giá sau voucher shop, không gồm phí ship.

### 10.2 Lãi theo đơn

Tính cho **phần đã giao** của đơn, khớp kết quả đơn (8.2):

```
Doanh thu thuần = Σ doanh thu hàng của phần đã giao − hoàn tiền khách
                  (doanh nghiệp: chia cho 1 + v để bỏ GTGT đầu ra, 10.4)
Thực nhận       = doanh thu thuần + sàn trợ giá + ship khách trả − phí ship đầy đủ
                  − phí bắt buộc − phí tuỳ chọn − phí khi hoàn − thuế sàn khấu trừ + bồi thường
Giá vốn         = Σ giá vốn trên dòng kiện đã giao (7.1) − giá vốn phần trả bán lại được
Lãi gộp         = thực nhận − giá vốn
```

- Lãi gộp mang nhãn **Ước tính** cho tới khi đơn được quyết toán (10.3), rồi thay bằng số thật.
- **Không cộng** hoa hồng affiliate, bồi thường hay tiền NCC hoàn vào doanh thu bán hàng: mỗi khoản là một dòng riêng (T2).
- Thực nhận thực tế (sau quyết toán) của đơn thấp hơn giá thấp nhất (giá vốn × (1 + lãi tối thiểu), 6.2) thì bật cờ **Dưới giá thấp nhất thực tế**: cấu hình phí có thể đã lỗi thời.

**Báo cáo theo kỳ:**
- Lãi gộp theo đơn, SKU, sản phẩm cha, gian hàng, sàn.
- Lãi đóng góp = lãi gộp − quảng cáo. Quảng cáo của gian hàng chia cho các đơn trong kỳ theo doanh thu.
- Lãi ròng = lãi đóng góp − chi vận hành − thuế thu nhập. Chỉ tính ở cấp công ty theo kỳ, không chia xuống đơn.
- Tiền tách hai chỗ (T3): **đang ở sàn** (đã giao, chưa về) và **đã về ngân hàng**.

### 10.3 Đối soát quyết toán

Mỗi đơn có **trạng thái thanh toán** riêng, tách khỏi trạng thái đơn (N1):

| Mã | Tên | Nghĩa |
|---|---|---|
| `none` | Chưa phát sinh | Đơn huỷ khi chưa bàn giao |
| `pending` | Chờ sàn thanh toán | Có kiện đã giao, sàn chưa trả tiền vào số dư |
| `settled` | Đã đối soát khớp | Sàn báo số tiền, lệch so với ước tính trong ngưỡng |
| `mismatch` | Chênh lệch | Lệch vượt ngưỡng, ví dụ hơn 1.000đ hoặc 1% |
| `resolved` | Đã xử lý chênh lệch | Người có quyền chấp nhận khoản lệch, kèm lý do |

**Chuyển trạng thái:**
- `pending` → `settled` hoặc `mismatch`.
- `mismatch` → `resolved`.
- Sàn điều chỉnh sau khi đã `settled` (hoàn tiền muộn, khiếu nại): ghi dòng điều chỉnh. Lệch luỹ kế vượt ngưỡng thì quay lại `mismatch`.
- Điều chỉnh mới sau khi đã `resolved`: lệch tính từ lần chốt; vượt ngưỡng thì quay lại `mismatch`.
- `none` → `mismatch`: sàn vẫn thu hoặc trả tiền cho đơn huỷ khi chưa bàn giao.

**Quy tắc:**
- Nguồn: API tài chính hoặc báo cáo quyết toán của sàn, kéo định kỳ.
  - Khoá chống trùng: (gian hàng, mã giao dịch sàn). Không gồm mã đơn vì khoản không gắn đơn (phạt, rút tiền) cũng có mã giao dịch (chốt 02/11/2026; mã giao dịch Lazada có duy nhất theo seller hay không: cần tra tài liệu Lazada).
- Quyết toán về thì ghi các dòng **thực tế** theo từng loại phí. Dòng ước tính được đánh dấu "đã thay", không xoá (T1).
- Khoản sàn trừ không gắn đơn (phạt, ads trừ số dư) ghi thành dòng của gian hàng.
- **Rút tiền**: mỗi lần rút từ ví sàn về ngân hàng là một dòng, khớp với sao kê ngân hàng.
- Số dư ví sàn trong app = tổng đã quyết toán − tổng đã rút − khoản trừ của gian hàng. Lệch với số dư sàn báo thì bật cờ trên gian hàng.
- Bồi thường hàng thất lạc, tiền NCC hoàn và tiền COD tự giao cũng đối soát ở đây.
- Đơn đã `completed` vẫn nhận quyết toán; chỉ sổ thu chi thay đổi, trạng thái đơn giữ nguyên.

### 10.4 Thuế

Công ty có cấu hình **loại hình thuế**, có phiên bản và ngày hiệu lực, CEO duyệt (giống cấu hình phí, 6.2).

| Loại hình | Sàn khấu trừ | Cộng vào tổng phí % (6.2) | Người bán tự làm |
|---|---|---|---|
| Hộ, cá nhân KD, doanh thu ≤ 500 triệu/năm | Sàn vẫn có thể khấu trừ; được hoàn khi quyết toán | 1,5% (tính thận trọng) | Theo dõi luỹ kế doanh thu năm để xin hoàn |
| Hộ trên 500 triệu đến 3 tỷ | 1% GTGT + 0,5% TNCN mỗi giao dịch (NĐ 117/2025) | 1,5% | Khai theo quý (NĐ 68/2026). Không còn thuế khoán từ 2026 |
| Hộ trên 3 tỷ | Như trên, là tạm nộp | 1,5% | TNCN 17% trên lợi nhuận, quyết toán năm, trừ phần sàn đã nộp thay; phải chứng minh chi phí |
| Doanh nghiệp | Không khấu trừ | GTGT đầu ra `v / (1 + v)` | Xuất hoá đơn điện tử, khai GTGT (đầu ra trừ đầu vào, gồm hoá đơn phí sàn), TNDN 15% (doanh thu ≤ 3 tỷ), 17% (3–50 tỷ), 20% (Luật 67/2025) |

- App **không khai thuế**; chỉ cung cấp số liệu và chứng từ.
- Luỹ kế doanh thu năm theo công ty: cảnh báo khi sắp vượt 500 triệu và 3 tỷ, vì loại hình thuế và tổng phí % sẽ đổi.
- Lưu chứng từ khấu trừ thuế do sàn cấp, gắn vào gian hàng và kỳ.
- Giữ chứng từ chi phí (phiếu nhận kèm biên bản giao nhận, hoá đơn phí sàn, hoá đơn ads) để hộ trên 3 tỷ và doanh nghiệp chứng minh chi phí hợp lệ.
- Đổi loại hình thuế: phiên bản mới áp từ ngày hiệu lực. Đơn trước đó giữ cách tính cũ. Giá niêm yết chạy lại bộ lọc, ra giá mới chờ xác nhận (6.5).
- Thuế suất và ngưỡng ở bảng trên là theo văn bản tới 10/2026; trong app đều là cấu hình (T5).

**Khi chính sách thuế đổi:**

Luật thuế không nằm trong code mà nằm trong **bảng quy tắc thuế**. Mỗi phiên bản quy tắc gồm:
- Văn bản gốc (số nghị định, luật), ngày hiệu lực từ và đến.
- Các **bậc** theo doanh thu luỹ kế năm. Mỗi bậc có:
  - Loại hình.
  - Sàn có khấu trừ không, theo tỷ lệ nào.
  - Thuế suất.
  - **Kiểu tính**: % trên doanh thu, % trên lợi nhuận, hoặc khoán theo kỳ.
  - Kỳ khai.
- **Thời điểm áp bậc mới khi vượt ngưỡng**: ngay giao dịch sau, từ kỳ khai sau, hoặc từ năm sau.

Cách app chọn quy tắc và tính thuế:
1. **Chọn phiên bản theo ngày phát sinh**: dùng ngày kiện `delivered`, không dùng ngày tính. Mỗi dòng thuế trong sổ thu chi lưu mã phiên bản đã dùng.
2. **Chọn bậc**: theo doanh thu luỹ kế năm tới thời điểm đó và quy tắc áp bậc của phiên bản.
3. **Tính theo kiểu tính của bậc**:
   - % trên doanh thu: ước tính theo từng đơn.
   - % trên lợi nhuận: chỉ tính theo kỳ, ở cấp công ty.

Quy trình khi có luật mới:
1. CEO hoặc kế toán soạn phiên bản mới, ngày hiệu lực ở tương lai. Văn bản thường ban hành trước khi có hiệu lực.
2. App **chạy thử** trên dữ liệu hiện có, không ghi gì. Kết quả chạy thử gồm:
   - Tổng phí % mới của từng gian hàng.
   - Danh sách listing có giá đề xuất đổi, hoặc rơi dưới giá thấp nhất.
   - Lãi gộp ước tính của 30 ngày gần nhất nếu áp luật mới.
3. CEO duyệt. Tới ngày hiệu lực, phiên bản tự kích hoạt; giá mới đi theo luồng chờ xác nhận (6.5).
4. Đơn phát sinh trước ngày hiệu lực giữ phiên bản cũ.

Trường hợp đặc biệt:
- **Luật hồi tố**: không sửa dòng đã ghi. App ghi **dòng điều chỉnh** cho mọi đơn trong khoảng hồi tố, theo phiên bản mới, mỗi dòng ghi lý do (T1).
- **Sàn áp luật mới sớm hoặc muộn hơn app**: số thật lấy từ quyết toán (T4). Lệch thuế giữa số ước tính và số sàn trừ bật cờ **Lệch thuế** ở đối soát (10.3).
- **Luật cần kiểu tính chưa có** (ví dụ thuế bậc thang luỹ tiến): đây là giới hạn của cấu hình, phải thêm kiểu tính mới vào code. Các kiểu tính là danh sách đóng, mỗi kiểu có kiểm thử riêng.

**Vòng đời một phiên bản cấu hình tiền**

Áp chung cho cấu hình phí của gian hàng (6.2), loại hình thuế, quy tắc thuế và mức lệch cho phép quyết toán:

| Mã | Tên | Nghĩa |
|---|---|---|
| `draft` | Nháp | Đang soạn, sửa tự do, chạy thử bao nhiêu lần cũng được |
| `pending_approval` | Chờ duyệt | Khoá sửa, kèm kết quả chạy thử lần cuối |
| `scheduled` | Chưa có hiệu lực | Đã duyệt, ngày hiệu lực ở tương lai |
| `active` | Đang áp dụng | Phiên bản dùng cho giao dịch phát sinh từ ngày hiệu lực |
| `superseded` | Đã thay thế | Phiên bản sau đã có hiệu lực; vẫn dùng cho giao dịch cũ |
| `rejected` | Đã từ chối | CEO không duyệt |
| `cancelled` | Đã huỷ | Huỷ khi chưa tới ngày hiệu lực |

- Chuyển: `draft → pending_approval`; `pending_approval → scheduled`, `active` (ngày hiệu lực đã tới), `draft` (yêu cầu sửa) hoặc `rejected`; `draft`, `pending_approval`, `scheduled → cancelled` (chỉ trước ngày hiệu lực); `scheduled → active`; `active → superseded`. Tên trạng thái khớp `21-hop-dong-api-fe-be.md` mục 21.4 (chốt 02/11/2026).
- Phiên bản đã duyệt không sửa được; muốn đổi thì tạo phiên bản mới.
- Người duyệt khác người soạn. CEO tự soạn thì tự duyệt được, như ngoại lệ tự duyệt ở mục 11 (chốt 30/10/2026).
- Hai phiên bản thường không được cùng ngày hiệu lực. Ngoại lệ: phiên bản sửa lỗi, ghi rõ thay cho bản nào.
- Ngày hiệu lực ở quá khứ (hồi tố): khi sang `active` ghi dòng điều chỉnh cho giao dịch trong khoảng hồi tố.

### 10.5 Ghi sổ kế toán

Theo cách các phần mềm như MISA (AMIS Kế toán, MISA eShop) ghi đơn sàn:
- Mỗi gian hàng là một **đối tượng công nợ**.
- Phần mềm sinh chứng từ tự động theo quy tắc từng sàn.
- Tiền về được khớp theo từng mã đơn với báo cáo quyết toán.

**Bút toán mẫu** cho doanh nghiệp:

| Sự kiện | Bút toán |
|---|---|
| Kiện giao xong | Nợ 131 (sàn) / Có 511, Có 3331. Đồng thời Nợ 632 / Có 156 theo giá vốn dòng kiện |
| Phí sàn | Nợ 641, Nợ 1331 (nếu có hoá đơn) / Có 131 (sàn) |
| Hoàn tiền khách | Ghi giảm doanh thu / Có 131 (sàn); hàng về bán lại được: Nợ 156 / Có 632 |
| Tiền về ngân hàng | Nợ 112 / Có 131 (sàn) |
| Quảng cáo | Nợ 641 / Có 112, hoặc Có 131 nếu sàn trừ vào số dư |
| Trả NCC | Nợ 331 / Có 112 |

- Số hiệu tài khoản là **cấu hình**, vì chế độ kế toán có thể đổi.
- Hộ kinh doanh dùng sổ đơn giản theo chế độ kế toán hộ, không cần bút toán kép.
- App xuất chứng từ ra mẫu nhập của phần mềm kế toán (Excel hoặc API), không tự làm sổ cái.
- Hoá đơn điện tử (doanh nghiệp): app cung cấp dữ liệu đơn đã giao để phần mềm hoá đơn lập.

### 10.6 Dự báo dòng tiền

- **Tiền sẽ về**: Σ thực nhận ước tính của đơn `pending`, xếp theo ngày dự kiến. Ngày dự kiến = ngày giao + hạn trả hàng + chu kỳ quyết toán của sàn (cấu hình gian hàng).
- **Tiền sẽ ra**: tiền đề nghị nhập đã duyệt chưa trả NCC (3), quảng cáo đã cam kết, chi cố định hằng tháng.
- Gợi ý nhập lại (7.5) hiện thêm số tiền dự kiến còn lại sau khi nhập. Chỉ để tham khảo, không chặn.

## 11. Vai trò và quy tắc người duyệt khác người làm

**CEO có mọi quyền thao tác.** Bảng dưới là phần việc thường ngày của từng vai trò. Người có quyền quản lý tài khoản (`identity.account.manage`: CEO, Admin, hoặc vai tự tạo được cấp quyền này) gán và mời được vai trò có sẵn Sale, Nhân viên kho (không gán được CEO), kể cả khi vai đó có quyền mình không có. Với vai trò Admin và vai trò tự tạo thì chỉ thêm hay gỡ được vai gồm những quyền mình đang có, để không ai leo quyền qua vai Admin hay vai tự tạo.

| Việc | Vai trò |
|---|---|
| Lập, sửa, gửi đề nghị nhập; đánh dấu đã đặt NCC | Nhân viên kho |
| Duyệt, trả về, từ chối đề nghị nhập; huỷ đề nghị đã duyệt; đóng do giao thiếu | CEO |
| Duyệt phiếu kiểm kê, xuất huỷ, chuyển chờ xử lý, phiếu trả NCC | CEO |
| Duyệt cấu hình phí sàn và lãi tối thiểu | CEO |
| Kiểm hàng tại chỗ và ghi phiếu nhận; giao hàng trả NCC | Nhân viên kho |
| Chuyển phiếu nhận "Thiếu hàng, chờ xử lý" sang Đã xử lý thiếu, ghi kết quả làm việc với NCC | Kho hoặc CEO |
| Chốt kết quả phiếu trả NCC (hoàn tiền, bù hàng, NCC không nhận) | Kho hoặc CEO, khác người gửi |
| Huỷ phiếu trả NCC | CEO |
| Đóng gói, dỡ kiện về kệ, bàn giao kiện, nhận hàng hoàn, kiểm hàng hoàn | Nhân viên kho |
| Lập phiếu kiểm kê, xuất huỷ, chuyển chờ xử lý | Nhân viên kho |
| Hoàn thiện sản phẩm, soạn cấu hình phí | Admin |
| Đẩy lên sàn, duyệt giá mới, tạm ngừng, ngừng nhập, lưu trữ | Admin |
| Quyết listing bị sàn đổi ngoài app: đẩy lại giá app và bán lại, nhận giá sàn, hoặc gỡ | CEO |
| Ghép SKU (quyền riêng `channel.listing.match`, chốt 05/11/2026) | Admin, Sale |
| Xử lý cờ Cần xử lý, huỷ đơn phía shop, trả lời yêu cầu huỷ | Admin, Sale |
| Tự giao, báo kết quả tự giao | Nhân viên kho |
| Xác nhận đã nhận tiền COD tự giao | Người khác người giao: kho hoặc CEO |
| Kết nối, ngắt gian hàng | CEO, Admin |
| Duyệt loại hình thuế, mức lệch cho phép quyết toán | CEO |
| Xử lý đơn lệch quyết toán | Admin; lệch vượt ngưỡng chốt cần CEO duyệt |
| Ghi khoản không gắn đơn (ads, chi vận hành, trả NCC) | Admin hoặc CEO |

**Quy tắc người duyệt khác người làm bắt buộc** (hệ thống chặn, không chỉ khuyến nghị):
- Người duyệt đề nghị nhập khác người lập.
- Người ghi phiếu nhận khác người lập đề nghị nhập đó.
- Phiếu cần duyệt: người duyệt khác người lập.
- Người xác nhận COD khác người giao.
- Với kiện tự giao: người chuyển tay `→ returning` hoặc `→ lost` khác người giao.
- Mọi chuyển tay `→ lost` (kể cả khi dỡ kiện về kệ không tìm thấy kiện): người xác nhận khác người đánh dấu.
- Phiếu kiểm hàng hoàn có phần thiếu: người duyệt khác người quét.
- Huỷ bàn giao nhầm `in_transit → awaiting_pickup`: CEO duyệt.
- Ghép SKU sang "không quản tồn" hoặc đổi ánh xạ đã dùng: CEO duyệt.
- Người chốt kết quả phiếu trả NCC khác người gửi.
- Người chấp nhận khoản lệch quyết toán khác người soạn cấu hình phí của gian hàng đó.

**Ngoại lệ tự duyệt:** được tự duyệt khi người lập là CEO, hoặc công ty chỉ có một người dùng. Mỗi lần tự duyệt được gắn nhãn trong nhật ký thao tác; CEO lọc riêng các lần tự duyệt ở đó, mở từ trang chủ.

**Tồn đầu kỳ** (Thành chốt 02/01/2027): trong bước thiết lập ban đầu, người được tự duyệt đếm xong thì xác nhận một lần là ghi sổ ngay, không qua Chờ duyệt. Phiếu vẫn ghi người đó lập, tự duyệt và gắn nhãn. Người khác đếm thì gửi duyệt như thường.

## 12. Edge case

### Nhập và nhận

| # | Tình huống | Xử lý |
|---|---|---|
| E1 | CEO chỉ đồng ý một phần đề nghị | Loại dòng kèm lý do; phải còn ít nhất 1 dòng (3.2) |
| E2 | Muốn sửa đề nghị đang chờ duyệt | Người lập rút về `draft` (3.2) |
| E3 | NCC đòi đổi giá sau khi đã đặt | Giá đã chốt không sửa. Phần còn chờ: CEO đóng do giao thiếu hoặc huỷ, lập đề nghị mới theo giá mới (3.2) |
| E4 | NCC không giao được | CEO huỷ đề nghị; đang về giảm; dòng sản phẩm mới chưa sinh SKU nên không có sản phẩm mồ côi (3.2, 4.2; đổi 22/11/2026) |
| E5 | Hàng về thiếu so với số đặt | `partially_received`; chờ đợt sau hoặc đóng do giao thiếu (3.2) |
| E6 | Hàng về thừa | Người giao còn đó: trả ngay~~, ghi số trả lại lý do thừa~~; từ 02/01/2027 màn hình chặn nhận quá `còn chờ` và bảo sửa số báo giao về số nhận được, không ghi phần thừa vào số trả lại vì hàng đó không lỗi và sẽ làm sai tỉ lệ lỗi của NCC. Người giao đã đi: không ghi sổ phần thừa, để riêng, báo kho và CEO; NCC lấy lại, hoặc lập đề nghị bổ sung chờ CEO duyệt rồi nhận (4.1) |
| E7 | Hàng lỗi, sai mẫu lúc giao | Người giao còn đó: trả ngay, ghi số trả lại; vẫn trong `còn chờ`. Người giao đã đi: ghi số lỗi giữ lại, vào chờ xử lý, tự sinh phiếu trả NCC (4.1, 4.2) |
| E8 | NCC đền bằng hàng | `replaced`, lập đề nghị nhập mới có liên kết (4.3) |
| E9 | NCC không nhận hàng trả | `returned_to_us`, kết thúc; hàng về chờ xử lý, lập phiếu xuất huỷ; CEO từ chối xuất huỷ thì nhập lại tồn (4.3, 7.3) |
| E10 | Hàng về nhưng không có đề nghị nhập | Không ghi được phiếu nhận. Phải lập đề nghị, chờ CEO duyệt, rồi mới nhận |
| E11 | Ghi nhầm số nhận | Phiếu kiểm kê tham chiếu phiếu nhận gốc, CEO duyệt (4.2) |
| E12 | Hàng về trễ | Nhắc người lập; đề nghị vẫn ở `ordered` (8.5) |
| E13 | Nhập thêm sản phẩm đã có | Cộng tồn, tính lại giá vốn, kiểm lại giá thấp nhất (4.2) |
| E14 | Kho tự đưa hàng ra khỏi sổ qua đường trả NCC | Phiếu chuyển chờ xử lý và mọi phiếu trả NCC đều cần CEO duyệt (7.3, 4.3) |
| E154 | NCC giao bù phần lỗi đã trả lúc giao | Ghi phiếu nhận mới trên cùng đề nghị; phần đó vẫn trong `còn chờ` nên không cần đề nghị mới (4.1) |
| E155 | Một dòng lỗi toàn bộ, các dòng khác đạt | Dòng lỗi ghi số nhận 0, toàn bộ là trả lại tại chỗ hoặc lỗi giữ lại (4.1) |
| E156 | Ghi sổ xong mới thấy lỗi (kiểm sót) | Phiếu còn Đang kiểm hàng thì sửa số lỗi giữ lại. Đã ghi sổ thì xử lý như lỗi phát hiện sau khi nhận: phiếu chuyển chờ xử lý, phiếu trả NCC, CEO duyệt (7.3, 4.3) |
| E157 | Hoá đơn NCC ghi giá khác giá trên đề nghị | Giá vốn và khoản trả NCC vẫn theo đề nghị; ghi chú lên phiếu nhận, kho làm việc với NCC; NCC không chịu thì xử lý như E3 (3.1) |
| E158 | NCC giao tiếp khi đề nghị đã `received` hoặc `closed_short` | Không ghi được phiếu nhận; trả người giao, hoặc lập đề nghị mới chờ CEO duyệt (4.1) |
| E159 | Người lập đề nghị đang trực kho lúc hàng về | Không được ghi phiếu nhận của đề nghị mình lập; người kho khác ghi (11) |
| E160 | Phiếu giao ghi 60, thực tế chỉ có 55 | Ghi báo giao 60, nhận 55; thiếu 5, phiếu nhận ở "Thiếu hàng, chờ xử lý"; ảnh phiếu giao và biên bản có chữ ký người giao (4.1) |
| E161 | NCC giao không kèm phiếu giao | Lấy số người giao khai làm số báo giao, ghi chú "không có phiếu" (4.1) |
| E162 | Hàng thực có nhiều hơn số trên phiếu giao | Thiếu tính ra 0; phần dư xử lý như hàng thừa (E6) |
| E163 | NCC nói đã giao đủ, kho ghi thiếu | Đối chiếu ảnh phiếu giao và biên bản có chữ ký; kho ghi kết quả khi chuyển phiếu sang Đã xử lý thiếu (4.1) |
| E164 | NCC giao thiếu hoặc giao lỗi nhiều lần | Báo cáo theo NCC hiện số phiếu từng "Thiếu hàng, chờ xử lý" và tỉ lệ hàng trả lại; chỉ để tham khảo khi chọn NCC, không chặn (4.1) |
| E165 | CEO đóng đề nghị do giao thiếu khi còn phiếu nhận "Thiếu hàng, chờ xử lý" | Phiếu tự sang Đã xử lý thiếu, kết quả "đóng do giao thiếu" (4.1) |
| E166 | NCC giao bù phần thiếu của phiếu trước | Lập phiếu nhận mới, chọn phiếu "Thiếu hàng, chờ xử lý" mà nó bù; đề nghị nhận đủ thì phiếu cũ tự Đã xử lý thiếu, chưa đủ thì kho tự chuyển (4.1) |
| E167 | Phiếu "Thiếu hàng, chờ xử lý" để lâu không ai xử lý | Còn ở "Thiếu hàng, chờ xử lý" quá 7 ngày thì nhắc kho; cờ trên đề nghị vẫn hiện (4.1) |
| E168 | Lô lớn, người giao để hàng rồi đi | Ký biên bản theo số thùng; phiếu ở Đang kiểm hàng, hàng chưa bán được; kiểm chi tiết trong 24 giờ (4.1) |
| E169 | Phiếu Đang kiểm hàng quá 24 giờ | Nhắc kho và CEO; hàng vẫn chưa vào tồn, đang về vẫn tính (4.1, 8.5) |
| E170 | Mở thùng thấy thiếu khi người giao đã đi | Ghi thiếu, phiếu sang "Thiếu hàng, chờ xử lý"; ảnh hoặc video mở thùng làm bằng chứng (4.1) |
| E171 | CEO muốn huỷ hoặc đóng đề nghị do giao thiếu khi còn phiếu Đang kiểm hàng | Bị chặn; kho ghi sổ phiếu trước (4.1) |
| E172 | Hai phiếu Đang kiểm hàng song song, phiếu đầu ghi sổ làm đề nghị nhận đủ | Phiếu sau ghi sổ với số nhận bị chặn bởi `còn chờ`; phần dư xử lý như hàng thừa (E6, E81) |
| E173 | Lập phiếu nhận nhầm đề nghị | Phiếu còn Đang kiểm hàng: huỷ kèm lý do, lập phiếu trên đề nghị đúng. Đã ghi sổ: phiếu kiểm kê như E11 (4.1) |

### Sản phẩm và sàn

| # | Tình huống | Xử lý |
|---|---|---|
| E15 | Hàng đã về mà sản phẩm chưa hoàn thiện | Vẫn ghi sổ; báo "có tồn mà chưa bán" |
| E16 | Thiếu thông tin của một sàn | Chỉ chặn sàn đó (5.2) |
| E17 | Giá dưới mức lãi tối thiểu | Chặn ở bước xem trước (6.2) |
| E18 | Hạ phí trên giấy để lọt giá thấp | Đổi cấu hình phí cần CEO duyệt (6.2) |
| E19 | Giá vốn tăng làm listing đang bán rơi dưới giá thấp nhất | Cảnh báo, đề xuất giá mới, không tự đổi (6.2) |
| E20 | Đẩy được sàn A, lỗi sàn B | Trạng thái riêng từng listing; chỉ thử lại B (6.4) |
| E21 | Việc đẩy chết giữa chừng | `pushing` quá 30 phút thì sang `push_failed` (6.4) |
| E22 | Sàn từ chối, khoá rồi gỡ khoá listing | `rejected` hoặc `platform_hold`, rồi `platform_hold → live` (6.4) |
| E23 | Sửa nội dung listing đang bán | `live → under_review`, hoặc giữ `live` kèm `pendingRevision` khi sàn vẫn bán bản cũ (6.4) |
| E24 | Shop tự gỡ sản phẩm trên sàn | Sàn báo về thì listing chuyển `delisted` (6.4) |
| E25 | Sản phẩm tạm ngừng mà listing vừa được sàn duyệt | Tự ẩn ngay (5.1) |
| E26 | Listing đang chờ duyệt mang tồn cũ | Cập nhật tồn lên sàn cho mọi listing đã có trên sàn (6.5) |
| E27 | Bấm đẩy hai lần | Khoá chống trùng (6.3) |
| E28 | Token hết hạn | `needs_reauth`; kết nối lại thì lấy đơn trước, rồi đối chiếu (6.1). Tới khi lấy đơn xong, SKU bán trên gian hàng đó **không được đẩy tăng tồn lên mọi gian hàng** của công ty, vì số có thể bán chưa trừ đơn bán bên đó (chỉ có thể cao hơn số thật); đẩy giảm vẫn đi, nhưng chỉ khi vừa đọc số trên sàn và số mới không lớn hơn số đó (không so với số app gửi lần trước, vì sàn có thể đã bán bớt). Lấy đơn lỗi liên tục quá 15 phút cũng vậy, kèm lỗi kéo đơn hiện trên gian hàng. Tồn các gian hàng khác không tăng được trong lúc này, nên hệ thống gửi mail báo CEO và Admin khi uỷ quyền sắp hết hạn hoặc đã mất (commerio-backend#312, không thuộc commerio-backend#223) |
| E29 | Ngắt rồi kết nối lại cùng shop | Dùng lại bản ghi cũ; ghép lại listing tự động (6.1) |
| E30 | Kết nối lần đầu, sàn có sẵn đơn cũ | Kiểm kê đầu kỳ; mốc là lúc đếm; chưa ghi sổ thì không cập nhật tồn lên sàn, không giữ hàng, hoãn áp bàn giao (6.1) |
| E31 | API lỗi, giới hạn tần suất | Hàng chờ, thử lại giãn cách (6.4) |
| E32 | Sàn khoá giá khuyến mãi | Giữ giá cũ, báo người dùng (6.5) |
| E33 | Ngắt gian hàng khi còn listing, còn đơn | Còn đơn chưa `completed` hoặc `cancelled` thì không cho ngắt (409 `shop_has_open_orders`); hết đơn mở thì hỏi đặt tồn về 0 rồi ngắt (6.1) |
| E175 | Người bán tắt SKU trên Seller Center | Listing `live → hidden`, nhãn "Bị tắt trên Seller Center · chờ CEO", thôi đẩy tồn; CEO bật bán lại hoặc gỡ (6.4) |
| E176 | Người bán sửa giá trên Seller Center | Listing `live → hidden`, nhãn "Giá bị sửa trên Seller Center: {giá} · chờ CEO", app tắt SKU hoặc đưa tồn sàn về 0; CEO đẩy lại giá app, nhận giá sàn hoặc gỡ (6.4, 6.5) |
| E177 | Sửa mẫu danh mục sản phẩm (thêm thông số bắt buộc) khi nhóm đã có sản phẩm | Không sửa sản phẩm; sản phẩm thiếu thông số mới sang `Chờ hoàn thiện`: listing đang bán giữ nguyên, lần đẩy mới bị chặn tới khi điền đủ (5.1, 6.3; thêm 21/11/2026) |
| E178 | Thông số đã ánh xạ mà leaf của sàn không có attribute đó | Bỏ qua ánh xạ ở leaf này, không lỗi; attribute bắt buộc của leaf vẫn tính `missing` (5.2; thêm 21/11/2026) |
| E179 | Người dùng sửa một attribute ở tab sàn khác giá trị thông số Commerio | Lưu thành ghi đè riêng sàn đó; thông số gốc và sàn khác không đổi; có nút về giá trị Commerio (thêm 21/11/2026) |
| E180 | Các SKU của một sản phẩm cha đang là nhiều sản phẩm riêng trên một gian hàng (đẩy trước khi gom biến thể) | Không tự gom; trang sản phẩm báo và cho "Gom thành một sản phẩm": tạo sản phẩm nhiều phân loại rồi gỡ sản phẩm lẻ (5.4; thêm 21/11/2026) |
| E181 | Công ty tạo nhóm, thuộc tính hoặc thông số trùng tên dữ liệu chuẩn của nền tảng | Không tạo; báo trùng tên và chỉ dùng dòng chuẩn. Giá trị hay lựa chọn mới trùng dòng chuẩn của cùng thông số hay thuộc tính thì dùng luôn dòng chuẩn, không tạo bản sao (5.2; `21-hop-dong-api-fe-be.md` mục 5.6; thêm 22/11/2026) |
| E182 | Ẩn nhóm chuẩn đang có sản phẩm | Cho ẩn; sản phẩm giữ nhóm, vẫn hiện và lọc được; chỉ ô chọn nhóm khi tạo sản phẩm, đề nghị nhập không gợi nhóm đó. Hiện lại thì gợi như cũ (thêm 22/11/2026) |
| E183 | Nền tảng thêm thông số bắt buộc vào mẫu chuẩn, hoặc thêm vào mẫu chuẩn một thông số công ty đã tự thêm vào mẫu của mình | Như E177: sản phẩm không bị sửa, thiếu thì sang `Chờ hoàn thiện`. Dòng mẫu công ty trùng thông số mới của mẫu chuẩn thì migration của nền tảng bỏ dòng công ty, giữ dòng chuẩn (thêm 22/11/2026) |
| E184 | Công ty xoá lựa chọn hoặc giá trị riêng đang có sản phẩm dùng | Chặn, báo đang dùng; lựa chọn, giá trị chuẩn thì công ty không xoá được (thêm 22/11/2026) |

### Tồn và đơn

| # | Tình huống | Xử lý |
|---|---|---|
| E34 | Hai sàn cùng bán món cuối | Kiện của đơn sau `backordered`. Để giảm rủi ro: kéo cả đơn chưa thanh toán và cập nhật tồn lên sàn tức thì (6.5, 8.1) |
| E35 | Đối chiếu ghi đè số trên sàn bằng số cũ | Lấy đơn trước; chỉ đẩy giảm ngay (6.5) |
| E36 | Webhook trùng | Khoá (gian hàng, mã đơn) (8.1) |
| E37 | Cập nhật tới sai thứ tự | So thời điểm cập nhật của sàn (8.4) |
| E38 | Kiện nhảy cóc | Bù tác động tồn đúng một lần (8.4) |
| E39 | Sàn báo kiện đã giao ĐVVC khi app chưa giữ đủ | Bàn giao bắt buộc; cờ "Tồn âm"; bắt buộc kiểm kê (8.4) |
| E40 | Hàng về khi tồn đang âm | Vẫn nhận được: "không làm tệ hơn"; giá vốn = giá dòng đề nghị (7.1) |
| E41 | Đơn có combo, quà tặng của sàn | Ghép "không quản tồn" (8.1) |
| E42 | Đơn chưa trả tiền mà có SKU chưa ghép | Cờ "Chưa ghép"; ghép được ở mọi trạng thái (8.1) |
| E43 | TikTok "on hold": đã trả tiền nhưng khách còn được huỷ | Coi như `unpaid`; kiện được giữ hàng, chưa đóng gói (8.2) |
| E44 | Đơn chưa thanh toán rồi bị huỷ | `unpaid → cancelled`; kiện huỷ, trả phần giữ (8.2, 8.3) |
| E45 | Khách huỷ trước, hoặc sau khi đóng gói | Kiện chưa đóng huỷ ngay; còn kiện đã đóng thì đơn giữ `processing` với cờ Đang huỷ, kiện qua Dỡ kiện về kệ, xong mới `cancelled` (8.2, 8.3) |
| E46 | Khách yêu cầu huỷ, shop phải chọn đồng ý hay không | Dùng cờ, không lùi trạng thái (8.3) |
| E47 | Huỷ một dòng, hoặc khách sửa đơn khi đã đóng gói | Kiện chưa đóng: trả phần giữ ngay. Kiện đã đóng: qua Dỡ kiện về kệ rồi `→ reserved` hoặc `cancelled`. Mọi kiện huỷ thì đơn huỷ (8.2, 8.3) |
| E48 | Sàn báo huỷ sau khi đã có kiện bàn giao | Kiện đã bàn giao chạy theo sàn; lý do huỷ là giao không thành công thì sang `returning` ngay; kiện chưa bàn giao huỷ; đơn mang cờ "Sàn đã huỷ" (8.2, 8.4) |
| E49 | Quá hạn chuẩn bị hàng | Cờ Đã trễ hạn bàn giao thay Sắp trễ hạn, nhắc; sàn tự huỷ thì kéo về như đơn huỷ (8.2, 8.5) |
| E50 | Hai đơn mỗi đơn giữ một nửa | Không xảy ra vì giữ nguyên kiện (7.4) |
| E51 | Kiện đầu hàng đợi không đủ hàng, kiện sau thì đủ | Bỏ qua kiện đầu, giữ cho kiện sau (7.4) |
| E52 | Kiểm kê hoặc nhặt hàng thấy thiếu | Lấy lại phần giữ của kiện `reserved`: đơn `unpaid` trước, đơn `processing` sau (7.4) |
| E53 | Thấy hàng lỗi trên kệ | Phiếu chuyển chờ xử lý, CEO duyệt (7.3) |
| E54 | Bàn giao kiện bị báo hai lần | Trừ tồn một lần, theo lần tới trước (8.3) |
| E55 | Lấy vận đơn lỗi khi báo sàn sẵn sàng | Thử lại; kiện ở `packed` kèm cờ Lỗi lấy mã vận đơn (8.3) |
| E56 | Đơn đổi hàng giá 0 | Kéo như đơn thường, có liên kết đơn gốc (8.3) |
| E57 | Khách đổi địa chỉ | Kiện chưa bàn giao thì cập nhật; đã bàn giao thì theo sàn |

### Giao và trả

| # | Tình huống | Xử lý |
|---|---|---|
| E58 | Giao thất bại | Giao lại đúng kênh (ĐVVC hoặc tự giao) hoặc hoàn; sàn im lặng 3 ngày thì chuyển tay (8.3) |
| E59 | ĐVVC làm mất kiện trên đường giao | Kiện `in_transit → lost` (8.3) |
| E60 | Hàng hoàn mãi không về | Khiếu nại sau 14 ngày; đánh dấu `lost` (8.5) |
| E61 | Kiện đã đánh dấu thất lạc lại về kho | Kiện `lost → returned` (8.3) |
| E62 | Hàng hoàn về thiếu hoặc sai | Ghi "thiếu/sai" trên phiếu kiểm hàng hoàn; cờ khiếu nại (7.3) |
| E63 | Tự giao: khai đã giao, giữ tiền COD | Mỗi kiện tự giao ghi số phải thu; người duyệt khác nhập số thực thu, lệch thì cờ Chênh lệch COD; đơn chỉ hoàn tất khi đã xác nhận (8.2, 8.3, 11) |
| E64 | Tự giao mà quên cập nhật | Nhắc sau 2 ngày (8.5) |
| E65 | Yêu cầu trả tới khi đơn đã hoàn tất | Gắn vào đơn `completed`, chỉ cho phần trong kiện đã giao (9) |
| E66 | Shop từ chối trả, sàn xử cho khách | `rejected` mở lại (9) |
| E67 | Khách trả một phần | Yêu cầu theo dòng (9) |
| E68 | Hàng trả hỏng hoặc lỗi NCC | Phiếu kiểm hàng hoàn chia hướng xử lý (7.3) |
| E69 | Hoàn tiền không cần trả hàng | `refund_only` (9) |
| E70 | Khách không gửi hàng trả | `awaiting_return → closed` (9) |
| E71 | Kiện trả về không khớp yêu cầu nào | Vào chờ xử lý, cờ Cần xử lý (9) |
| E72 | Một kiện bị tính hoàn hai lần | Mỗi kiện gắn đúng một luồng (8.4) |

### Hệ thống và phân quyền

| # | Tình huống | Xử lý |
|---|---|---|
| E73 | Hai người sửa cùng chứng từ | Khoá lạc quan, lỗi 409 (N7) |
| E74 | Tiến trình nền chết giữa chừng | Outbox, gửi ít nhất một lần; bên nhận chống trùng (N5) |
| E75 | Nhân viên bị khoá khi còn phiếu đang làm | Phiếu vẫn còn; người có quyền khác làm tiếp |
| E76 | Xoá dữ liệu đã có giao dịch | Chỉ lưu trữ (N8); ngoại lệ gian hàng đã ngắt không có dữ liệu tiền (N8, `21` mục 18.6.12) |
| E77 | CEO tự lập phiếu cần duyệt | Tự duyệt, gắn nhãn nhật ký (11) |
| E78 | Một người tự lập, tự nhận, tự huỷ hàng | Bị chặn bởi quy tắc người duyệt khác người làm (11) |
| E79 | Giờ giấc | Lưu UTC, hiển thị giờ Việt Nam; hạn của sàn lưu đúng mốc sàn trả về |
| E80 | Hàng lỗi do NCC phát hiện sau khi đã nhận | Phiếu chuyển chờ xử lý, rồi phiếu trả NCC; CEO duyệt cả hai (7.3, 4.3) |
| E81 | Hai người cùng ghi phiếu nhận, tổng vượt số còn chờ | Kiểm trong giao dịch có khoá dòng đề nghị; người sau bị chặn (4.1) |
| E82 | Nhặt thiếu, phiếu chờ CEO duyệt mà món đó bị bán tiếp | Giữ lại chờ duyệt phiếu trừ vào số có thể bán ngay khi gửi duyệt (7.1) |
| E83 | CEO từ chối xuất huỷ hàng ở chờ xử lý | Bắt buộc chọn nhập lại tồn hoặc trả NCC (7.3) |
| E84 | Gian hàng `needs_reauth` vài ngày, đơn kéo về đã giao xong | Từng kiện: thử giữ hàng, đủ thì nhảy cóc qua bàn giao, không đủ thì bàn giao bắt buộc (8.1) |
| E85 | Đã đánh dấu tay `lost`, sau đó sàn báo đã giao | Áp theo sàn, bật cờ (8.3) |
| E86 | Tự giao: báo thất bại rồi tự đánh dấu mất | Chuyển tay phải do người khác (8.3, 11) |
| E87 | Ngắt gian hàng khi còn kiện đang giao | Không cho ngắt tới khi mọi đơn xong (6.1) |
| E88 | Kiện trả không khớp đã nhận, sau đó sàn mới mở yêu cầu trả | Gắn kiện vào yêu cầu, không cộng lại (9) |

### Đơn nhiều kiện

| # | Tình huống | Xử lý |
|---|---|---|
| E89 | Shop tách đơn trên app của sàn | Kéo về thấy danh sách kiện khác: huỷ kiện cũ chưa đóng, lập kiện mới, phân hàng cho kiện ưu tiên kiện mới của đơn này trong cùng giao dịch (8.1) |
| E90 | Sàn chia lại khi kiện cũ đã đóng | Kiện cũ vẫn giữ hàng, món chuyển đi chờ bỏ, việc Dỡ kiện về kệ mục đích chia lại; kiện mới lập ngay ở dạng chờ thay; mở xong thì kiện cũ huỷ hoặc về `reserved` với phần còn lại, kiện thay giữ hàng trước kiện khác (8.1, 8.3) |
| E91 | Sàn báo chia lại kiện đã bàn giao | Giữ nguyên trong app, cờ Cần xử lý (8.1) |
| E92 | Một kiện đủ hàng, kiện kia thiếu | Kiện đủ giữ và đóng gửi trước; kiện thiếu ở `backordered` (7.4) |
| E93 | Kiện A đã giao, kiện B đang giao | Đơn hiện "Đang vận chuyển", nhãn "1/2 kiện đã giao" (8.2) |
| E94 | Một kiện thất lạc, các kiện khác đã giao | Đơn hiện "Thất lạc"; hoàn tất khi mọi kiện đã dừng và hết hạn trả (8.2) |
| E95 | Huỷ đơn khi một kiện đã bàn giao | Không sang `cancelled`; kiện chưa bàn giao huỷ, kiện đã bàn giao chạy theo sàn (8.2) |
| E96 | Huỷ một dòng nằm ở kiện đã bàn giao | Không huỷ dòng được; theo sàn (hoàn hoặc yêu cầu trả) (8.3) |
| E97 | Sàn chỉ báo trạng thái cấp đơn cho đơn nhiều kiện | Không đoán kiện; bật cờ Cần xử lý (8.4) |
| E98 | Sàn mở yêu cầu trả cho kiện app chưa thấy giao | Vẫn nhận yêu cầu; kiện nhảy cóc tới `delivered`, cờ Cần xử lý (9) |
| E99 | Dòng đơn chia ra hai kiện bàn giao lúc giá vốn khác nhau | Mỗi dòng kiện lưu giá vốn riêng; hàng trả lấy bình quân (7.1, 9) |
| E100 | TikTok gộp nhiều đơn của cùng khách vào một gói | Mỗi đơn có kiện riêng, dùng chung mã kiện sàn và vận đơn; khoá (gian hàng, mã kiện sàn, đơn) (8.1) |
| E101 | Phải dỡ kiện về kệ mà kho không tìm thấy kiện | Sàn báo đã lấy thì theo sàn; không thì người duyệt khác xác nhận, ghi bàn giao rồi `lost` (8.3) |
| E102 | Huỷ dòng làm mọi kiện của đơn đều huỷ | Đơn `processing → cancelled` (8.2) |
| E103 | Kiện bàn giao giữa lúc đếm và lúc duyệt kiểm kê | Δ tính theo tồn sổ lúc đếm, không lệch (7.3) |
| E104 | Kho quét bàn giao nhưng ĐVVC không tới lấy | Sau 24 giờ cờ "Sàn chưa xác nhận lấy hàng"; CEO duyệt huỷ bàn giao nhầm (8.3) |
| E105 | Một đơn trong gói gộp TikTok bị huỷ | Cả nhóm gói qua Dỡ kiện về kệ, lập lại theo sàn (8.1) |
| E106 | TikTok tách mỗi đơn vị hàng thành một dòng | Dòng đơn giữ mã dòng của sàn, không gộp theo SKU; khớp kiện theo mã dòng (8, 8.1) |
| E107 | Đổi ánh xạ SKU khi kiện đang giữ hàng | Nhả phần giữ SKU cũ, giữ lại theo SKU mới; ánh xạ đã dùng cần CEO duyệt (8.1) |
| E108 | Cập nhật từ sàn hợp lệ nhưng không có trong bảng chuyển | Không áp; cờ Cần xử lý kèm dữ liệu gốc (8.4) |
| E109 | Yêu cầu trả cho kiện app đang ghi đã hoàn về kho | Giữ kiện `returned`, cờ Cần xử lý, không kiểm hàng hoàn hai lần (9) |
| E110 | Đơn có mọi kiện hoàn về | `completed` với kết quả "Không giao được"; không tính là đơn thành công (8.2) |
| E111 | Khách từ chối nhận ở cửa, sàn báo hoàn thẳng | `in_transit → returning` (8.3) |
| E112 | Kiểm kê thấy kiện đóng thiếu món | Phiếu kiểm kê vẫn ghi sổ (ngoại lệ); cờ Tồn âm, tạo việc Dỡ kiện về kệ (7.1, 7.4) |
| E113 | Kiện chờ thay được ĐVVC lấy trước khi dỡ kiện về kệ cũ | Chuyển phần giữ sang kiện mới, huỷ kiện cũ; không bàn giao bắt buộc (8.1) |
| E114 | Kết nối gian hàng thứ hai | Không kiểm kê lại, không chế độ chờ; mốc là lúc kết nối (6.1) |
| E115 | Dỡ kiện về kệ đã có vận đơn rồi đóng lại | Giữ vận đơn cũ, in lại nhãn (8.3) |
| E116 | Thêm size mới cho áo đang bán | Thêm SKU vào sản phẩm cha; đẩy thêm phân loại vào sản phẩm sẵn có trên sàn (5.4) |
| E117 | Một phân loại dưới giá thấp nhất lúc đẩy | Bỏ phân loại đó, đẩy các phân loại còn lại (6.3) |
| E118 | Muốn thêm trục phân loại cho sản phẩm đang bán | Không cho; lập sản phẩm cha mới (5.4) |
| E119 | Sàn khoá cả sản phẩm nhiều phân loại | Mọi listing cùng mã sản phẩm sàn sang `platform_hold` (6.4) |
| E120 | Tạm ngừng một màu, sàn không ẩn riêng phân loại | Cập nhật tồn lên sàn 0 cho các phân loại đó, ghi `hidden` (6.4) |

### Tiền và thuế

| # | Tình huống | Xử lý |
|---|---|---|
| E121 | Sàn tăng phí giữa chừng (ví dụ phí giao dịch 5% lên 6%) | CEO duyệt cấu hình mới; giá mới chờ xác nhận; đơn cũ giữ phiên bản phí cũ (6.2, 10.1) |
| E122 | Quyết toán khác số ước tính | Trong ngưỡng: `settled`, lấy số thật. Vượt ngưỡng: `mismatch` (10.3) |
| E123 | Kiện hoàn mà sàn vẫn thu phí | Ghi phí khi hoàn; đơn lỗ hiện trên báo cáo (10.1) |
| E124 | Khách được hoàn tiền, hàng trả về hỏng | Ghi hoàn tiền; giá vốn vẫn tính vào đơn; hàng đi xuất huỷ (10.1, 7.3) |
| E125 | Sàn bồi thường kiện thất lạc | Dòng tiền vào gắn kiện `lost`, đối soát ở 10.3 |
| E126 | Sàn phạt hoặc trừ ads vào số dư | Dòng của gian hàng, không gắn đơn (10.3) |
| E127 | Affiliate ăn hoa hồng trên đơn | Phí tuỳ chọn của đơn, không trừ thẳng vào doanh thu (10.2) |
| E128 | Doanh thu năm sắp vượt 500 triệu hoặc 3 tỷ | Cảnh báo; CEO cập nhật loại hình thuế (10.4) |
| E129 | Hộ kinh doanh lên doanh nghiệp | Phiên bản loại hình thuế mới từ ngày hiệu lực; tổng phí % đổi, giá mới chờ xác nhận (10.4) |
| E130 | Số dư ví sàn trong app khác số sàn báo | Cờ trên gian hàng; tìm dòng quyết toán hoặc rút tiền còn thiếu (10.3) |
| E131 | Doanh nghiệp bán giá đã gồm VAT | Doanh thu trong lãi = giá / (1 + v); bộ lọc giá cộng phần GTGT vào tổng phí % (6.2, 10.4) |
| E132 | Thực nhận thực tế (sau quyết toán, sau hoàn) của đơn thấp hơn giá thấp nhất (sửa 15/11/2026) | Cờ Dưới giá thấp nhất thực tế; xem lại cấu hình phí (10.2) |
| E133 | Luật thuế mới ban hành, hiệu lực tháng sau | Soạn phiên bản quy tắc mới, chạy thử, CEO duyệt, tự kích hoạt ngày hiệu lực (10.4) |
| E134 | Luật thuế hồi tố | Dòng điều chỉnh cho các đơn trong khoảng hồi tố, không sửa dòng cũ (10.4) |
| E135 | Sàn trừ thuế theo mức khác app | Cờ Lệch thuế ở đối soát; số sàn trừ là số thật (10.3, 10.4) |
| E174 | Sàn báo hoàn tiền cho đơn chưa có doanh thu (COD hoàn về, kiện chưa giao) | Chỉ ghi hoàn tiền tới mức doanh thu đã ghi của các dòng trả; phần vượt không ghi, yêu cầu trả bật cờ Cần xử lý (10.1) |

### Thanh toán và đối soát

| # | Tình huống | Xử lý |
|---|---|---|
| E136 | Sàn điều chỉnh trong ngưỡng trên đơn `settled` | Ghi dòng điều chỉnh, giữ `settled` (10.3) |
| E137 | Điều chỉnh mới trên đơn `resolved` | Lệch tính từ lần chốt; vượt ngưỡng thì về `mismatch` (10.3) |
| E138 | Sàn thu hoặc trả tiền cho đơn huỷ khi chưa bàn giao | Ghi dòng thực tế; `none` → `mismatch` (10.3) |
| E139 | Quyết toán về trước khi app thấy kiện `delivered` | Ghi dòng thực tế, kéo lại trạng thái kiện; xét `settled` hay `mismatch` sau khi kiện `delivered` (10.3) |
| E140 | Quyết toán của đơn không có trong app (đơn trước khi kết nối) | Dòng của gian hàng, cờ Không rõ đơn (10.3) |
| E141 | Cùng giao dịch kéo về hai lần | Bỏ qua theo khoá (gian hàng, mã đơn, mã giao dịch sàn) (10.3) |
| E142 | Việc nền đối soát lỗi giữa chừng | Chạy lại an toàn nhờ khoá chống trùng; mốc kéo chỉ tiến khi cả lô ghi xong (10.3) |
| E143 | Gian hàng ngắt khi còn đơn `pending` | Nhập file báo cáo quyết toán của sàn thay cho API (10.3) |
| E144 | Bồi thường về sau khi đơn đã `settled` | Dòng thực tế gắn kiện `lost`; khoản không có ước tính nên không tính là lệch (10.1, 10.3) |
| E145 | Lần rút không thấy trên sao kê | Cờ trên gian hàng; Admin tìm lại sao kê hoặc hỏi sàn (10.3) |
| E146 | Admin muốn chấp nhận khoản lệch vượt ngưỡng chốt | Cần CEO duyệt; người chốt khác người soạn cấu hình phí (10.3, 11) |

### Phiên bản cấu hình tiền

| # | Tình huống | Xử lý |
|---|---|---|
| E147 | Muốn sửa phiên bản đã duyệt | Không sửa; tạo phiên bản mới (10.4) |
| E148 | Phát hiện phiên bản `active` nhập sai số | Tạo phiên bản sửa lỗi cùng ngày hiệu lực, ghi rõ thay cho bản nào; duyệt xong bản cũ sang `superseded`, ghi dòng điều chỉnh như hồi tố (10.4) |
| E149 | Hai phiên bản thường cùng ngày hiệu lực | Không cho duyệt bản thứ hai; huỷ bản kia hoặc đổi ngày (10.4) |
| E150 | Duyệt sau khi đã qua ngày hiệu lực | `pending_approval` → `active`; giao dịch từ ngày hiệu lực tới hôm nay ghi dòng điều chỉnh (10.4) |
| E151 | Luật đổi tiếp khi phiên bản đang `scheduled` | Huỷ bản đó, soạn bản mới (10.4) |
| E152 | CEO tự soạn phiên bản | CEO tự duyệt được; nhật ký gắn nhãn tự duyệt (10.4, 11) |
| E153 | Chạy thử cho thấy nhiều listing rơi dưới giá thấp nhất | Vẫn duyệt được; các listing đó vào danh sách giá chờ xác nhận, kèm cờ Dưới giá thấp nhất (6.2, 6.5) |

## 13. Ngoài phạm vi MVP

- Nhiều kho và chuyển kho, kể cả quản nhiều kho trên sàn (chọn kho, chia tồn theo kho).
- Combo trừ tồn theo thành phần. MVP ghép combo vào "không quản tồn".
- Lô và hạn dùng.
- Tồn đệm, chia tồn riêng theo sàn.
- Giá gạch.
- Kiểm hàng mù.
- Phiếu điều chỉnh đề nghị nhập sau khi duyệt.
- Đảo phiếu nhận có đảo giá vốn. MVP dùng phiếu kiểm kê.
- Vòng giao bù gắn trực tiếp vào phiếu trả NCC. MVP lập đề nghị nhập mới.
- Đơn bán tại chỗ hoặc qua mạng xã hội: dùng lại máy trạng thái đơn, bỏ bước lấy đơn.
- Video làm chứng từ (mở thùng, giao nhận). MVP nhận ảnh JPG, PNG, WebP và PDF, tối đa 10 MB (21 §14.3).
- Hoá đơn điện tử: không làm (chốt 08/12/2026). App chỉ đưa dữ liệu đơn đã giao để phần mềm hoá đơn của doanh nghiệp lập (10.5).
- Quảng cáo: không làm (chốt 08/12/2026). Các chỗ nhắc quảng cáo ở mục 10, 11 và E126 không áp dụng.
