# Yêu cầu từ phía khách hàng (đóng vai)

Văn bản này nhóm tự viết, đóng vai một doanh nghiệp thuê Commerio, để có một bộ yêu cầu nhìn từ phía người dùng thật. Doanh nghiệp, con số và tình huống là giả định, dựng sát với cách một shop vừa và nhỏ bán trên sàn đang vận hành. Phạm vi bám MVP chốt 26/10/2026 (`24-flow-mvp-moi.md`, `25-vong-doi-ly-tuong.md`, `so-do-vong-doi/chuc-nang-vong-doi.html`) và báo cáo tiến độ gửi GVHD ngày 28/10/2026. Commerio là nền tảng cho nhiều công ty thuê; Mộc An là một khách thuê, có dữ liệu, cấu hình phí, thuế riêng.

Sàn: **Lazada** (kênh chính) và **TikTok Shop**, đều là sàn thật (Shopee không cấp API cho sinh viên). Nghiệm thu trên shop thử Lazada và TikTok sandbox, không dùng sàn giả lập. *(Sửa 22/11/2026: bản 28/10 cho sàn thứ hai chạy trên sàn giả lập WireMock; từ 03/11/2026 TikTok Shop thuộc MVP và nối thật, nên bỏ sàn giả lập.)*

Ngày viết: 28/10/2026. Sửa ngày 28/10/2026: đổi sàn theo báo cáo tiến độ, thu hẹp nhóm Tiền. Sửa ngày 22/11/2026: cho khớp phạm vi hiện tại (sàn, vai trò, nhóm Tiền, tách kiện); đổi số file từ 26 thành 28 vì trùng `26-ke-hoach-kiem-thu.md`. Ý gốc của khách giữ nguyên, chỗ đổi có ghi chú ngay tại chỗ và tóm ở mục 10.

---

## 1. Chúng tôi là ai

Công ty TNHH Gia Dụng Mộc An (tên giả). Bán đồ gia dụng và phụ kiện nhà bếp: hộp đựng, dao kéo, khay, đồ silicon.

| | |
|---|---|
| Sản phẩm | khoảng 120 sản phẩm, 450 SKU (màu, dung tích) |
| Kênh bán | 1 gian hàng Lazada (kênh chính), 1 gian hàng TikTok Shop. Không bán web riêng |
| Đơn | 200–300 đơn/ngày thường; 1.500–2.000 đơn vào ngày đôi (9.9, 10.10, 11.11) |
| Nhà cung cấp | khoảng 15 NCC trong nước, nhập 2–3 lần/tuần |
| Kho | 1 kho thuê 120 m² ở Thủ Đức |
| Người | Chủ (CEO), 1 quản lý vận hành, 2 sale/CSKH, 1 người lo nhập hàng, 3 nhân viên kho |
| Công cụ đang dùng | Google Sheet cho tồn và nhập hàng, Seller Center của từng sàn, Zalo nhóm để báo nhau |

## 2. Chúng tôi đang khổ ở đâu

Đây là lý do chúng tôi cần hệ thống. Nếu Commerio không giải được mấy chuyện này thì chúng tôi không đổi.

1. **Bán vượt tồn.** Hai sàn chung một kho mà tồn cập nhật tay. Tháng 10 phải huỷ 37 đơn vì hết hàng, gian hàng Lazada bị trừ điểm do tỉ lệ huỷ phía người bán. Ngày 10.10 tệ nhất: một món hết lúc 20h mà tới 22h vẫn còn bán trên sàn kia.
2. **Tồn trên sheet không khớp kệ.** Kiểm kê quý III lệch khoảng 4% giá trị hàng. Không ai trả lời được lệch từ đâu vì sheet ai cũng sửa được, không có lịch sử.
3. **Không biết lãi thật từng đơn.** Biết doanh thu, nhưng sau phí cố định, phí thanh toán, phí dịch vụ, voucher shop, phí vận chuyển hàng hoàn thì không rõ còn bao nhiêu. Có mặt hàng bán chạy nhất mà tính kỹ thì gần như hoà vốn.
4. **Tiền sàn về không ai đối chiếu.** Sàn chuyển tiền theo đợt, đã trừ phí. Kế toán chỉ nhìn tổng, không biết đơn nào bị trừ sai, đơn nào chưa về tiền.
5. **Hàng hoàn mất dấu.** Kiện hoàn về chất một góc, không ai quét. Có kiện sàn báo đã hoàn mà kho không thấy, tới lúc phát hiện thì quá hạn khiếu nại.
6. **NCC giao thiếu, giao lỗi.** Nhận hàng chỉ đếm thùng, ký rồi để đó. Thiếu hay lỗi phát hiện sau vài ngày thì NCC không nhận.
7. **Một người làm trọn từ đặt tới nhận.** Người lo nhập hàng tự đặt, tự nhận, tự sửa sheet. Chúng tôi không nghi ai, nhưng muốn hệ thống chặn chứ không phải tin nhau.
8. **Giá trên hai sàn tính tay.** Phí mỗi sàn khác nhau và đổi vài lần một năm. Mỗi lần đổi phải ngồi sửa giá từng SKU, có lần quên một sàn và bán lỗ cả tuần.

## 3. Dùng xong phải đạt được gì

Chúng tôi sẽ đo sau 2 tháng chạy thật:

| # | Mục tiêu | Đo bằng |
|---|---|---|
| M1 | Đơn huỷ vì hết hàng gần như bằng 0 | ≤ 2 đơn/tháng, trừ trường hợp hai sàn cùng bán món cuối trong cùng một phút |
| M2 | Tồn trên hệ thống khớp kệ | Kiểm kê lệch ≤ 0,5% giá trị, và mọi khoản lệch đều chỉ ra được phiếu nào |
| M3 | Biết lãi từng đơn, từng SKU, từng sàn | Xem được trong ngày, không cần xuất Excel ra tính |
| M4 | Biết đơn nào sàn trả thiếu tiền | Danh sách đơn lệch sau mỗi đợt quyết toán |
| M5 | Không mất kiện hoàn | Mọi kiện sàn báo hoàn đều có kết quả quét hoặc cảnh báo trước hạn khiếu nại |
| M6 | Không ai đi trọn một vòng tiền–hàng một mình | Hệ thống chặn, có nhật ký |
| M7 | Đổi phí sàn không mất cả buổi | Đổi cấu hình, xem trước giá mới, xác nhận một lần |

## 4. Yêu cầu nghiệp vụ

Mức: **Bắt buộc** là thiếu thì không nghiệm thu. **Nên có** là muốn có trong đợt này nhưng chậm một chút cũng được. **Chờ chốt** là cần, nhưng cách làm phụ thuộc câu trả lời còn treo.

### 4.1 Nhập hàng (A1, A2, B4)

| Mã | Yêu cầu | Mức | Nghiệm thu khi |
|---|---|---|---|
| KH-01 | Người lo nhập hàng (vai trò Nhân viên kho) lập đề nghị nhập: một NCC, nhiều dòng, mỗi dòng có SKU (hoặc sản phẩm mới), số lượng, giá nhập. | Bắt buộc | Lập được đề nghị 20 dòng, có dòng là sản phẩm chưa có trong hệ thống |
| KH-02 | Tôi (CEO) duyệt, trả về kèm lý do, hoặc từ chối. Tôi được bỏ bớt dòng khi duyệt. Tôi muốn duyệt được trên điện thoại. | Bắt buộc | Duyệt xong trên điện thoại; dòng sản phẩm mới tự có SKU |
| KH-03 | Hàng tới thì kho lập phiếu nhận theo đề nghị, ghi từng dòng: số NCC báo giao, số nhận đạt, số lỗi giữ lại, số trả tại chỗ. Hệ thống tự tính số thiếu. | Bắt buộc | Nhận 95/100 đạt, 3 lỗi, 2 thiếu thì tồn tăng 95, có 3 ở chờ xử lý, đề nghị còn chờ 2 |
| KH-04 | NCC giao nhiều đợt cho một đề nghị. Tôi được chốt "đóng thiếu" khi NCC báo không giao nữa. | Bắt buộc | Đề nghị tự chuyển nhận một phần, nhận xong, hoặc đóng thiếu |
| KH-05 | Người giao không đứng chờ được thì kho ký theo số thùng, kiểm trong 24 giờ. Chụp ảnh phiếu giao và video mở thùng gắn vào phiếu. | Bắt buộc | Phiếu quá 24 giờ chưa kiểm thì có nhắc |
| KH-06 | Hàng lỗi tự sinh phiếu trả NCC ở dạng nháp. Tôi duyệt rồi kho gửi. Kết quả là hoàn tiền, bù hàng hoặc NCC không nhận. | Bắt buộc | Phiếu trả NCC đã gửi quá 14 ngày chưa có kết quả thì có nhắc |
| KH-07 | Ghi sổ phiếu nhận thì tính lại giá vốn bình quân. | Bắt buộc | Giá vốn đổi đúng công thức bình quân gia quyền |
| KH-08 | Báo cáo theo NCC: số lần giao thiếu, tỉ lệ hàng lỗi. Để tôi có cớ nói chuyện với NCC. | Nên có | Xem được theo tháng |

### 4.2 Sản phẩm và tồn kho (B1, B2, B3)

| Mã | Yêu cầu | Mức | Nghiệm thu khi |
|---|---|---|---|
| KH-10 | Sản phẩm cha và SKU con, tối đa hai trục phân loại (màu, dung tích). | Bắt buộc | |
| KH-11 | Sản phẩm mới từ đề nghị nhập được điền thông tin trong lúc chờ hàng về: ảnh, mô tả, cân nặng, kích thước, danh mục sàn, thuộc tính bắt buộc. Sửa nhiều SKU cùng lúc dạng bảng, nhập được từ Excel. | Bắt buộc | Điền 30 SKU trong một màn hình, không mở từng cái |
| KH-12 | Nhìn mỗi SKU thấy ngay: tồn thực, đang giữ cho đơn, khả dụng, đang về, chờ xử lý, đang thiếu. | Bắt buộc | Số khả dụng = tồn thực − đang giữ − tạm khoá |
| KH-13 | **Không ai sửa tay số tồn.** Mọi thay đổi đi qua phiếu và có dòng thẻ kho trỏ về chứng từ gốc. | Bắt buộc | Bấm vào một SKU, xem được từng lần tăng giảm và vì sao |
| KH-14 | Kiểm kê: kho đếm, hệ thống tính chênh lệch, tôi duyệt mới ghi sổ. Xuất huỷ hàng hỏng cũng phải tôi duyệt. | Bắt buộc | Trong lúc chờ duyệt, phần hàng bị giảm bị khoá, không bán ra được |
| KH-15 | Đặt ngưỡng tồn từng SKU. Khi khả dụng + đang về − đang thiếu chạm ngưỡng thì gợi ý đưa vào đề nghị nhập nháp. Không tự gửi duyệt. | Bắt buộc | Gợi ý gom theo NCC |
| KH-16 | Trạng thái kinh doanh của SKU: đang bán, tạm ngừng, ngừng nhập, lưu trữ. Tạm ngừng thì tự ẩn trên cả hai sàn. | Bắt buộc | Tạm ngừng trên app, 5 phút sau sàn đã ẩn |

### 4.3 Lên sàn (C1, C2)

| Mã | Yêu cầu | Mức | Nghiệm thu khi |
|---|---|---|---|
| KH-20 | Kết nối gian hàng Lazada và TikTok Shop bằng đăng nhập sàn; thêm sàn khác không phải làm lại phần lõi. Lần đầu kết nối thì ghép được các listing đang có trên sàn, không phải đăng lại từ đầu. | Bắt buộc | Ghép 450 SKU đang bán mà không làm sàn tạo listing mới |
| KH-21 | Token sàn hết hạn thì báo tôi ngay, việc đang chờ không mất. Kết nối lại thì chạy tiếp. | Bắt buộc | Có thông báo trong app; sau khi kết nối lại, đơn trong thời gian mất kết nối được kéo bù |
| KH-22 | Tôi nhập **giá muốn thực nhận**. Hệ thống tính giá niêm yết riêng cho từng sàn theo phí sàn đó, làm tròn kiểu …9.000. | Bắt buộc | Xem trước bảng SKU × sàn: giá niêm yết, thực nhận, lãi |
| KH-23 | Giá ra thấp hơn giá vốn cộng biên tối thiểu thì chặn, tô đỏ, không đẩy. | Bắt buộc | Không có cách nào đẩy giá dưới đáy lên sàn ngoài sửa biên tối thiểu (cần tôi duyệt) |
| KH-24 | Đẩy lên sàn chạy nền. Sàn A được, sàn B lỗi thì chỉ đẩy lại sàn B. Sàn từ chối thì hiện lý do sàn trả về. | Bắt buộc | |
| KH-25 | Tồn khả dụng đổi thì đẩy lên cả hai sàn. | Bắt buộc | Ngày thường ≤ 1 phút; ngày đôi ≤ 3 phút |
| KH-26 | Đổi phí sàn thì tính lại giá hàng loạt, đưa vào danh sách chờ, tôi xác nhận mới đẩy. | Bắt buộc | |

### 4.4 Đơn, kiện, trả hàng (D1, D2, D3)

| Mã | Yêu cầu | Mức | Nghiệm thu khi |
|---|---|---|---|
| KH-30 | Đơn từ hai sàn tự về một danh sách chung, không trùng dù sàn gửi hai lần. | Bắt buộc | Đơn mới hiện trong app ≤ 2 phút sau khi khách đặt |
| KH-31 | Đơn về thì giữ hàng, chưa trừ tồn. Trừ tồn khi kiện bàn giao cho ĐVVC. Huỷ trước bàn giao thì trả lại khả dụng. | Bắt buộc | Huỷ 1 đơn chưa đóng gói, khả dụng tăng lại ngay và đẩy lên sàn |
| KH-32 | SKU trên sàn chưa ghép với SKU trong app thì đơn vào hàng chờ "chưa ghép", không trừ tồn bừa. | Bắt buộc | |
| KH-33 | Kho có danh sách kiện cần đóng, quét mã từng món, đủ mới cho in vận đơn. In bằng máy in nhiệt khổ A6. | Bắt buộc | Quét sai món thì báo, không cho đóng |
| KH-34 | Một đơn sàn chia thành nhiều kiện thì app theo dõi từng kiện, đơn hiện "2/3 kiện đã giao". | Bắt buộc | |
| KH-35 | Trạng thái giao vận lấy theo sàn: đang giao, đã giao, giao thất bại, đang hoàn, thất lạc. | Bắt buộc | |
| KH-36 | Kiện hoàn về kho phải quét nhận. Kho chia từng món: bán lại được, hỏng, trả NCC. Thiếu món thì bật cờ khiếu nại và cần người thứ hai duyệt. | Bắt buộc | Kiện sàn báo đã hoàn mà quá N ngày kho chưa quét thì có nhắc (N cấu hình được, mặc định 5) |
| KH-37 | Khách huỷ trên sàn khi kho đã đóng gói thì báo kho dừng, gắn cờ "chờ mở kiện". | Bắt buộc | |
| KH-38 | Yêu cầu trả hàng từ sàn về app, gắn với dòng đơn. Chấp nhận, từ chối, hoặc chỉ hoàn tiền. Trả một phần được. | Bắt buộc | |
| KH-39 | Đơn sắp trễ hạn giao cho ĐVVC thì nhắc kho. | Bắt buộc | Nhắc trước hạn 4 giờ |
| KH-40 | Đánh dấu thất lạc phải có mã khiếu nại với sàn và người thứ hai xác nhận. | Bắt buộc | |

### 4.5 Tiền (D4)

Theo báo cáo 28/10, nhóm Tiền gồm: sổ tiền ước tính theo đơn, lãi từng đơn, trạng thái tiền của đơn, đối chiếu quyết toán của sàn, phiên bản cấu hình phí và thuế. Cách tính thuế theo loại hình người bán (công ty, cá nhân, hộ kinh doanh) đang chờ GVHD giải đáp (mục 3 báo cáo). *(Sửa 22/11/2026: thêm KH-57 xuất sổ cho MISA và KH-58 dự báo dòng tiền, vì hai việc này đã có issue trong MVP: [commerio-backend#232](https://github.com/DA-EC-System/commerio-backend/issues/232), [#233](https://github.com/DA-EC-System/commerio-backend/issues/233); bản 28/10 để ở mục 7.)*

| Mã | Yêu cầu | Mức | Nghiệm thu khi |
|---|---|---|---|
| KH-50 | Mỗi đơn có sổ tiền: doanh thu, từng loại phí, thuế sàn khấu trừ, giá vốn, phí hoàn. Lúc đầu là số ước tính, khi sàn quyết toán thì thay bằng số thật. Sai thì thêm dòng điều chỉnh, không sửa dòng cũ. | Bắt buộc | Mở một đơn thấy từng khoản, khoản nào ước tính, khoản nào thật |
| KH-51 | Lãi theo đơn, theo SKU, theo sàn, theo tháng. Lãi gộp chỉ tính phần đã giao. | Bắt buộc | |
| KH-52 | Trạng thái tiền của đơn tách riêng khỏi trạng thái đơn: không phát sinh, chờ sàn quyết toán, đã quyết toán, lệch, đã xử lý. Đơn huỷ mà sàn vẫn thu tiền, hoặc sàn điều chỉnh muộn, thì quay về lệch. | Bắt buộc | |
| KH-53 | Kéo quyết toán của sàn định kỳ (gian hàng đã ngắt thì nhập file), ghép với đơn, gom danh sách đơn lệch. Lệch dưới ngưỡng quản lý vận hành tự chốt; vượt ngưỡng cần tôi duyệt. | Bắt buộc | Chạy lại không ghi trùng |
| KH-54 | Phí sàn, loại hình thuế, ngưỡng lệch lưu theo phiên bản có ngày hiệu lực: soạn, chạy thử xem lãi đổi thế nào, người khác duyệt hoặc từ chối, tới ngày thì tự áp dụng. Đơn giao ngày nào tính theo phiên bản ngày đó. | Bắt buộc | Đổi phí từ 1/12 thì đơn giao 30/11 vẫn tính phí cũ |
| KH-55 | Thuế tính theo loại hình của công ty tôi (công ty, cá nhân hoặc hộ kinh doanh). Cảnh báo khi doanh thu luỹ kế năm sắp vượt mốc 500 triệu, 3 tỷ; cờ lệch thuế khi sàn khấu trừ khác số app tính. | Chờ chốt | Chốt sau khi GVHD trả lời bốn câu hỏi thuế |
| KH-56 | Ghi khoản không gắn đơn: tiền chạy quảng cáo, thuê kho, tiền NCC hoàn. Chia chi phí quảng cáo vào lãi đơn. | Nên có | |
| KH-57 | Xuất sổ thu chi để kế toán nhập vào MISA, không phải gõ lại. | Bắt buộc | Theo [commerio-backend#232](https://github.com/DA-EC-System/commerio-backend/issues/232) |
| KH-58 | Dự báo dòng tiền: bao giờ sàn trả tiền, bao nhiêu, đủ trả NCC không. | Bắt buộc | Theo [commerio-backend#233](https://github.com/DA-EC-System/commerio-backend/issues/233) |

### 4.6 Dùng chung (E)

| Mã | Yêu cầu | Mức |
|---|---|---|
| KH-60 | Vai trò: CEO, Admin (quản lý vận hành), Sale, Nhân viên kho. *(Sửa 22/11/2026: bỏ vai trò Mua hàng theo `24-flow-mvp-moi.md` mục 6.6, chốt 02/11/2026; Nhân viên kho lập đề nghị nhập.)* Mỗi người chỉ thấy menu và thao tác theo vai. Admin không xem giá vốn nếu tôi không cho. | Bắt buộc |
| KH-61 | Người duyệt phải khác người lập, áp cho: duyệt nhập, ghi phiếu nhận, phiếu kho, xác nhận thất lạc, xác nhận tiền COD tự giao, chốt lệch quyết toán, duyệt phiên bản phí. Tôi tự lập thì được tự duyệt nhưng có nhãn trong nhật ký. | Bắt buộc |
| KH-62 | Nhật ký: ai, lúc nào, đổi gì từ đâu sang đâu, lý do. Không xoá được. | Bắt buộc |
| KH-63 | Một chỗ "việc của tôi" cho từng người: CEO thấy phiếu chờ duyệt, kho thấy kiện cần đóng và kiện hoàn chưa quét, kho thấy gợi ý nhập. | Bắt buộc |
| KH-64 | Mời nhân viên bằng email, nghỉ việc thì khoá tài khoản ngay, dữ liệu họ làm vẫn còn. | Bắt buộc |

## 5. Ràng buộc không thương lượng

- Hai người bấm cùng lúc, hoặc sàn gửi một sự kiện hai lần, thì kết quả như một lần.
- Chứng từ đã ghi sổ không sửa, không xoá. Sai thì lập chứng từ điều chỉnh.
- Không xoá sản phẩm, NCC, gian hàng đã có giao dịch. Chỉ lưu trữ.
- App là nguồn sự thật cho tồn và giá. Sàn là nguồn sự thật cho giao vận.
- Sàn lỗi hoặc giới hạn tần suất thì xếp hàng thử lại, và màn hình ghi rõ "chưa đồng bộ". Không im lặng.

## 6. Yêu cầu phi chức năng

| Mã | Yêu cầu |
|---|---|
| NF-01 | Ngày đôi chịu được 2.000 đơn/ngày, đỉnh khoảng 400 đơn trong một giờ sau 0h, mà đồng bộ tồn vẫn đạt KH-25. |
| NF-02 | Kho dùng điện thoại Android tầm trung để quét mã vạch bằng camera. Màn hình đóng gói và nhận hàng dùng được bằng một tay. |
| NF-03 | Danh sách đơn 10.000 dòng lọc theo trạng thái, sàn, ngày ra kết quả dưới 2 giây. |
| NF-04 | Dữ liệu sao lưu hằng ngày. Mất điện, sập máy thì không mất đơn đã kéo về. |
| NF-05 | Đăng nhập có thể bật xác thực hai lớp cho CEO và Admin. *(Sửa 22/11/2026: ngoài MVP theo `27-user-story.md` mục 7.)* |
| NF-06 | Giao diện tiếng Việt, tiền VND, ngày dd/mm/yyyy, giờ Việt Nam. |
| NF-07 | Chúng tôi xuất được toàn bộ dữ liệu của mình ra Excel/CSV bất cứ lúc nào. |

## 7. Chưa cần trong đợt này

Để chúng tôi không đòi thêm và đội làm không làm thừa:

- Nhiều kho, chuyển kho.
- Web bán hàng riêng, bán tại quầy, bán qua Facebook/Zalo.
- Lô, hạn dùng.
- Combo trừ tồn theo thành phần.
- Chia tồn riêng cho từng sàn, giữ tồn đệm.
- Hoá đơn điện tử.
- Khớp các lần rút tiền từ ví sàn với sao kê ngân hàng.

*(Sửa 22/11/2026: bỏ khỏi mục này ba ý đã vào MVP: nối thật sàn thứ hai (TikTok Shop, 03/11/2026), tự tách kiện trong app (chốt 30/10/2026, `27-user-story.md` US-DH-19), xuất chứng từ sang MISA và dự báo dòng tiền (KH-57, KH-58).)*
- Trợ lý AI viết mô tả sản phẩm, chat với khách.

## 8. Kịch bản nghiệm thu

Chúng tôi sẽ cho người của mình tự làm các kịch bản này trên môi trường thử, với shop thử Lazada và TikTok sandbox. Tình huống khó tạo (giao thất bại, thất lạc, trả hàng, lệch tiền) tạo trên TikTok sandbox hoặc bằng đơn thật trên shop thử Lazada. Qua hết thì nhận. *(Sửa 22/11/2026: bản 28/10 chạy các tình huống này trên sàn giả lập.)*

| # | Kịch bản | Kết quả mong đợi |
|---|---|---|
| UAT-01 | Nhân viên kho lập đề nghị 10 dòng, trong đó 2 sản phẩm mới. CEO bỏ 1 dòng, duyệt. Nhân viên kho tự duyệt đề nghị của mình. | Duyệt thành công, 2 sản phẩm mới có SKU. Tự duyệt bị chặn |
| UAT-02 | NCC giao đợt 1 thiếu 10%, có 3 món lỗi. Đợt 2 giao nốt một phần, CEO đóng thiếu phần còn lại. | Tồn, chờ xử lý, đang về đúng từng bước. Có phiếu trả NCC nháp cho 3 món lỗi |
| UAT-03 | Điền thông tin 2 sản phẩm mới, nhập giá muốn thực nhận, xem trước giá hai sàn, một SKU dưới đáy. | SKU dưới đáy tô đỏ, không đẩy được. SKU còn lại lên cả hai sàn |
| UAT-04 | SKU còn 1 cái. Đặt 1 đơn trên Lazada. | Trong 1 phút, gian hàng TikTok Shop nhận tồn bằng 0 |
| UAT-05 | Đơn 3 món về, kho quét đóng gói, quét nhầm một món. | Bị chặn. Quét đúng thì in được vận đơn |
| UAT-06 | Khách huỷ trên sàn sau khi kho đã đóng gói. | Kiện có cờ chờ mở kiện, mở xong thì khả dụng tăng lại |
| UAT-07 | Kiện giao thất bại, hoàn về thiếu 1 món. | Kho quét, chia bán lại/hỏng, phần thiếu bật cờ khiếu nại, cần người thứ hai duyệt |
| UAT-08 | Khách trả 1 trong 2 món sau khi nhận. | Yêu cầu trả gắn đúng dòng, tồn và sổ tiền điều chỉnh đúng |
| UAT-09 | Nhập file quyết toán có 1 đơn sàn trừ phí sai. Chạy nhập hai lần. | Đơn đó vào danh sách lệch. Lần nhập thứ hai không tạo dòng trùng |
| UAT-10 | Soạn phiên bản phí Lazada mới có hiệu lực từ ngày mai, chạy thử, người khác duyệt. Người soạn tự duyệt. | Tự duyệt bị chặn. Danh sách giá mới chờ xác nhận. Đơn giao hôm nay tính phí cũ, ngày mai tính phí mới |
| UAT-11 | Kiểm kê thấy lệch 2 món. Kho lập phiếu, CEO duyệt. | Tồn đổi, thẻ kho có dòng kiểm kê, số mới lên sàn |
| UAT-12 | Rút quyền ứng dụng trên gian hàng thử Lazada, đặt 5 đơn, rồi kết nối lại. | App báo mất kết nối. Kết nối lại thì 5 đơn được kéo bù, không trùng |

## 9. Điều chúng tôi muốn đội làm tư vấn thêm

- Kéo đơn bằng webhook có đủ nhanh để đạt KH-30 không, hay phải kết hợp kéo định kỳ.
- Sàn không cho ẩn riêng một phân loại thì xử lý tạm ngừng SKU thế nào (đẩy tồn 0 có ổn không).
- Ngưỡng lệch quyết toán mặc định nên đặt bao nhiêu cho shop cỡ chúng tôi.
- Vai trò Mua hàng có cần tách khỏi Kho không khi công ty chỉ có một người mua hàng. *(Đã trả lời 02/11/2026: không tách; Nhân viên kho lập đề nghị nhập, CEO duyệt, `24-flow-mvp-moi.md` mục 6.6.)*

## 10. Các lần sửa

| Ngày | Sửa gì | Lý do |
|---|---|---|
| 28/10/2026 | Đổi sàn theo báo cáo tiến độ, thu hẹp nhóm Tiền | Báo cáo tiến độ gửi GVHD |
| 22/11/2026 | Sàn thứ hai là TikTok Shop thật; bỏ sàn giả lập ở phần đầu, mục 7, mục 8 | TikTok Shop thuộc MVP từ 03/11/2026; nghiệm thu trên sàn thật |
| 22/11/2026 | Bỏ vai trò Mua hàng (KH-01, KH-60, KH-63, UAT-01, mục 9); người lo nhập hàng dùng vai trò Nhân viên kho | `24-flow-mvp-moi.md` mục 6.6, chốt 02/11/2026 |
| 22/11/2026 | Thêm KH-57 (MISA), KH-58 (dự báo dòng tiền); bỏ khỏi mục 7 | Đã có issue trong MVP: commerio-backend#232, #233 |
| 22/11/2026 | Bỏ "tự tách kiện trong app" khỏi mục 7 | Thuộc MVP từ 30/10/2026 (`27-user-story.md` US-DH-19) |
| 22/11/2026 | Ghi NF-05 (xác thực hai lớp) là ngoài MVP | `27-user-story.md` mục 7 |
| 22/11/2026 | Ghi rõ Commerio là nền tảng nhiều công ty, Mộc An là một khách thuê | Định vị sản phẩm |
| 22/11/2026 | Đổi tên file từ `26-yeu-cau-tu-khach-hang.md` thành `28-yeu-cau-tu-khach-hang.md` | Trùng số với `26-ke-hoach-kiem-thu.md` |
