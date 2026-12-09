# Kịch bản test live Commerio

Nguồn: trang hướng dẫn theo vai trò <https://da-ec-system.github.io/Expect-Progress/expect.html> (7 luồng, bản 10/11/2026).
**Môi trường: staging, BE thật.** Các bước chỉ có ở bản FE mock đã bỏ khỏi kịch bản, liệt kê ở cuối file.
Soạn ngày 12/11/2026. Thứ tự chạy khác thứ tự trên trang: luồng 7 đi trước vì các luồng sau cần công ty, nhân viên, sản phẩm.

Cột "Kết quả" để trống, điền `Đạt` / `Lỗi` / `Bỏ qua` khi chạy. Lỗi thì ghi lại bước, kỳ vọng, thực tế và ảnh chụp.

## 0. Chuẩn bị

| Việc | Ghi chú |
|---|---|
| 4 tài khoản: CEO, Admin, Sale, Nhân viên kho | Tạo ở luồng 7. Mỗi vai mở một profile trình duyệt riêng (hoặc cửa sổ ẩn danh) và giữ nguyên, không đăng xuất đăng nhập lại |
| Giới hạn đăng nhập | Staging chặn 20 lần login/register mỗi 15 phút. Đăng nhập lại nhiều là bị khoá giữa buổi |
| Công ty mới, trống | Đăng ký công ty riêng cho buổi test để số phiếu bắt đầu từ `000001` và tồn bằng 0 |
| Dữ liệu dùng xuyên suốt | Danh mục `Áo thun`, quy tắc SKU `AO-{SEQ:4}`; sản phẩm `Áo thun trơn` 2 biến thể (Trắng, Đen); NCC `NCC Minh Anh`; giá nhập 50.000, giá bán 120.000 |
| Sàn | `Sàn giả lập` chỉ có ở bản FE chạy mock. Trên BE thật phải có shop Lazada thật (TikTok chưa xong, commerio-backend#252) |
| Mời nhân viên | BE thật không có nút thêm thẳng: tạo link mời, người được mời mở link, nhập email, nhận mã OTP qua thư, rồi chờ duyệt. Cần 3 hộp thư thật |

## Bước nào chạy được ở đâu

Đã thử ngày 12/11/2026 trên BE local, nhánh `main` (`f30412b`), DB trống, gọi API bằng tài khoản CEO.

| Luồng | Bản FE mock | BE thật (staging) |
|---|---|---|
| 7. Bắt đầu | Đủ | Đăng ký, phân hệ, danh mục, thuộc tính, sản phẩm: chạy. Nhân viên: qua link mời và OTP thư. Bảng giá: chưa thử |
| 1. Nhập hàng | Đủ | Chạy: đề nghị, trả về, gửi lại, duyệt, đặt NCC, phiếu nhận, ghi sổ, nháp phiếu trả NCC tự sinh. Số tồn đúng như kịch bản |
| 5. Phiếu kho | Đủ | Chạy (spec `e2e/be/p2` qua 4/4 hôm 12/11) |
| 2. Kênh bán | Đủ, dùng Sàn giả lập | Cần shop Lazada thật; không có Sàn giả lập |
| 3. Đơn hàng và kiện | Đủ | **Chỉ đơn sàn.** Chưa có API tạo đơn tay, xác nhận COD, huỷ đơn tay, khách hàng, đóng gói, báo sẵn sàng, tự giao (đều trả 404). Có: xem đơn, huỷ đơn sàn, bàn giao, hoàn tác bàn giao |
| 4. Yêu cầu trả | Đủ | Có xem, thao tác, quét nhận hàng trả, kiện không khớp (route `/returns` của #202 đã lên `main`). Chưa có lập yêu cầu tay. Cần yêu cầu trả từ sàn thật |
| 6. Tài chính | Đủ | Cấu hình phí thuế: chạy. Đối soát: cần quyết toán từ sàn thật hoặc nhập bằng route dev |


## Luồng 7. Bắt đầu: công ty, nhân viên, sản phẩm, bảng giá

| # | Vai | Thao tác | Kỳ vọng | Kết quả |
|---|---|---|---|---|
| 7.1 | CEO | Đăng ký công ty, đăng nhập, chọn công ty | Vào Tổng quan; menu chỉ có phân hệ đã bật | |
| 7.2 | CEO | Quản trị › Phân hệ: bật Nhập hàng, Kênh bán, Báo cáo | Menu Mua hàng, Kênh bán hiện ra | |
| 7.3 | Admin (CEO làm thay lần đầu) | Quản trị › Vai trò: tạo vai trò tuỳ biến `Kế toán` | Vai trò mới có trong danh sách | |
| 7.4 | CEO | Quản trị › Nhân viên: tạo link mời cho Admin, Sale, Nhân viên kho (mỗi link một vai); từng người mở link, nhập email, nhập OTP; CEO duyệt | 3 tài khoản có trong danh sách với đúng vai. | |
| 7.5 | Admin, Sale, Kho | Từng người đăng nhập, chọn công ty | Admin: không thấy Mua hàng, không lập được phiếu kho. Sale: chỉ đơn hàng, khách hàng, yêu cầu trả. Kho: nhập hàng, kho, kiện hàng | |
| 7.6 | Admin | Sản phẩm và kho › Danh mục & thuộc tính: tạo `Áo thun`, quy tắc SKU, thuộc tính Màu (Trắng, Đen) | Lưu được | |
| 7.7 | Admin | Sản phẩm: thêm `Áo thun trơn`, 2 biến thể | SKU sinh `AO-0001`, `AO-0002` | |
| 7.8 | Admin | Bảng giá: đặt giá bán 120.000 cho 2 biến thể | Giá hiện ở trang sản phẩm | |
| 7.9 | CEO | Quản trị › Nhật ký thao tác | Thấy các thao tác 7.2 đến 7.8, đúng người làm | |
| 7.10 | CEO | Tắt thử một phân hệ rồi bật lại | Tắt thì menu đó mất với mọi vai | |

## Luồng 1. Nhập hàng: từ đề nghị tới Nhận xong

| # | Vai | Thao tác | Kỳ vọng | Kết quả |
|---|---|---|---|---|
| 1.1 | Kho | Mua hàng › Tạo đề nghị nhập: NCC Minh Anh, Trắng 20, Đen 10; Lưu nháp rồi Gửi duyệt | Trạng thái Chờ duyệt | |
| 1.2 | CEO | Mở đề nghị, bấm Trả về kèm ghi chú | Kho thấy đề nghị quay lại, sửa và gửi lại được | |
| 1.3 | CEO | Duyệt, chốt giá nhập 50.000 | Trạng thái Đã duyệt | |
| 1.4 | Kho | Bấm Đã đặt hàng, nhập ngày giao dự kiến | Cột Đang về của Trắng +20, Đen +10 | |
| 1.5 | Kho | Lập phiếu nhận lần 1. Trắng: NCC báo giao 20, đạt 18, lỗi giữ 2. Đen: NCC báo giao 10, đạt 5 | Phiếu Đang kiểm hàng; Đen thiếu 5 nên nút ghi là "Ghi sổ, báo giao thiếu". Lưu ý: thiếu tính theo số NCC báo giao, không theo số đặt; báo giao 5 nhận 5 thì phiếu là Đã nhập kho | |
| 1.6 | Kho | Thử tự ghi sổ phiếu vừa lập | Bị chặn: cần người thứ hai | |
| 1.7 | CEO | Ghi sổ phiếu nhận | Tồn thực Trắng 18, Đen 5; chờ xử lý Trắng 2; đề nghị thành Nhận một phần; có nháp Phiếu trả NCC `TN-000001` cho 2 cái lỗi; phiếu nhận ở trạng thái "Thiếu hàng, chờ xử lý" | |
| 1.8 | Kho | Lập phiếu nhận lần 2, chọn "Giao bù cho phiếu" lần 1: Đen đạt 5 | Phiếu ghi rõ bù cho phiếu nào | |
| 1.9 | CEO | Ghi sổ phiếu lần 2 | Đen 10; đề nghị tự sang Đã nhận đủ (không có nút chuyển tay) | |
| 1.10 | Kho → CEO | Mở nháp Phiếu trả NCC: Gửi duyệt; CEO Duyệt và gửi NCC; ghi NCC hoàn tiền 100.000 | Chờ xử lý Trắng về 0; phiếu "NCC đã hoàn tiền"; tải lại trang vẫn đúng | |
| 1.11 | CEO | (Đề nghị thứ hai, nhận thiếu) bấm Đóng thiếu, ghi lý do | Đề nghị đóng, Đang về trừ phần thiếu | |
| 1.12 | Kho | Trong một đề nghị 2 dòng: loại một dòng, ghi lý do | Dưới dòng hiện "Lý do loại: …"; lấy lại được | |
| 1.13 | Admin, Sale | Gõ thẳng đường dẫn trang Mua hàng | Không có quyền | |

## Luồng 5. Phiếu kho: kiểm kê, xuất huỷ, chuyển chờ xử lý

Tồn đầu luồng: Trắng 18, Đen 10.

| # | Vai | Thao tác | Kỳ vọng | Kết quả |
|---|---|---|---|---|
| 5.1 | Kho | Kho › Phiếu kho › Kiểm kê: đếm Trắng 17; Lưu nháp, Gửi duyệt | `KK-000001`, Chờ duyệt | |
| 5.2 | CEO | Duyệt và ghi sổ | Đã ghi sổ; tồn thực Trắng 17 | |
| 5.3 | Kho | Xuất huỷ: Đen 2, lý do "Rách khi dỡ hàng"; Gửi duyệt | Dòng ghi "tạm khoá 2"; có thể bán của Đen còn 8, tồn thực vẫn 10 | |
| 5.4 | CEO | Từ chối, thử bỏ trống lý do rồi nhập lý do | Bắt buộc lý do; phiếu Bị từ chối; khoá nhả, có thể bán về 10 | |
| 5.5 | Kho → CEO | Chuyển chờ xử lý: Trắng 3, lý do "Lỗi đường may"; Gửi duyệt; CEO duyệt | Tồn thực Trắng 14, chờ xử lý 3 | |
| 5.6 | Kho | Lập một phiếu nháp rồi Huỷ phiếu | Huỷ được khi còn nháp; đã gửi duyệt thì không còn nút | |
| 5.7 | Kho | Thử tự duyệt phiếu mình lập | Nút mờ "Cần người thứ hai" | |
| 5.8 | CEO | CEO tự lập và tự duyệt một phiếu kiểm kê | Xem có cho không và có nhãn "Tự duyệt" (cần thử trước buổi live) | |
| 5.9 | Admin | Mở Kho | Xem được tồn, đặt được ngưỡng tồn; không có nút lập phiếu | |
| 5.10 | Tất cả | Danh sách Phiếu kho | Có `KK-`, `XH-`, `CXL-` đúng trạng thái | |

## Luồng 2. Kênh bán: kết nối gian hàng và đẩy sản phẩm

| # | Vai | Thao tác | Kỳ vọng | Kết quả |
|---|---|---|---|---|
| 2.1 | Admin | Kênh bán › Thêm gian hàng, chọn sàn (staging: Lazada) | Mở trang uỷ quyền của sàn; cho phép xong quay về Commerio | |
| 2.2 | Admin | Thiết lập gian hàng: ghép SKU, ngày trả hàng | Gian hàng "Chờ thiết lập" | |
| 2.3 | Admin | Chọn tồn đầu kỳ, Hoàn tất | Gian hàng đầu tiên của công ty: bắt buộc kiểm kê đầu kỳ | |
| 2.4 | Admin | Thử đẩy sản phẩm khi đang chờ kiểm kê | Chưa đẩy được, app báo lý do | |
| 2.5 | Kho → CEO | Đếm phiếu kiểm kê đầu kỳ, Gửi duyệt; CEO duyệt ghi sổ | Hệ thống kéo đơn còn mở, giữ hàng, đẩy tồn lần đầu; gian hàng sẵn sàng | |
| 2.6 | Admin | Sản phẩm trên sàn: ghép SKU, Đẩy lên sàn 2 biến thể | Trang tự cập nhật trạng thái sàn duyệt hoặc từ chối | |
| 2.7 | Admin | Chọn hơn 20 biến thể để đẩy một lần | Bị giới hạn 20 biến thể/lần | |
| 2.8 | Admin | Tab Đẩy lỗi, Giá chưa đẩy: sửa rồi đẩy lại | Dòng lỗi biến mất sau khi đẩy lại | |
| 2.9 | Sale | Mở Kênh bán | Chỉ xem, không có nút kết nối hay đẩy | |
| 2.10 | Admin | Ngắt gian hàng khi còn đơn chưa xong, rồi khi hết đơn | Còn đơn: bị chặn. Hết đơn: ngắt được | |
| 2.11 | Admin | (Nếu dựng được) mất uỷ quyền | Có nút Kết nối lại | |

## Luồng 3. Đơn hàng và kiện hàng (chỉ đơn sàn)

Cần: gian hàng Lazada đã sẵn sàng (luồng 2) và ít nhất 2 đơn mở trên sàn có SKU đã ghép. Các bước này chưa thử được trên local.

| # | Vai | Thao tác | Kỳ vọng | Kết quả |
|---|---|---|---|---|
| 3.1 | Hệ thống | Đặt một đơn trên sàn (hoặc bấm kéo đơn ở gian hàng) | Đơn tự về Đơn hàng, trạng thái Đang xử lý; có kiện "Chờ đóng gói"; có thể bán của biến thể giảm đúng số đặt | |
| 3.2 | Sale | Mở đơn sàn | Không có nút cập nhật giao tay; chỉ có "Huỷ đơn sàn" | |
| 3.3 | Hệ thống | Đơn sàn có biến thể hết tồn | Kiện "Chờ hàng" | |
| 3.4 | Kho | Đơn hàng › Kiện hàng: mở kiện của đơn 3.1 | Thấy dòng hàng, trạng thái theo sàn | |
| 3.5 | Kho | Bàn giao (quét mã kiện khi shipper lấy) | Kiện Đang vận chuyển; tồn thực giảm đúng số trong kiện | |
| 3.6 | Kho | Hoàn tác bàn giao một kiện vừa quét nhầm | Kiện quay lại trạng thái trước; tồn thực cộng lại | |
| 3.7 | Sale | Đơn sàn thứ hai, chưa bàn giao: Huỷ đơn sàn, chọn lý do | Đơn huỷ, nhả giữ hàng | |
| 3.8 | Sale | Thử huỷ đơn đã bàn giao | Không huỷ được | |
| 3.9 | Hệ thống | Sàn báo Đã giao | Đơn Hoàn thành | |
| 3.10 | Admin | Mở Đơn hàng | Xem và huỷ đơn sàn được như Sale | |
| 3.11 | Sale, Admin | Tìm nút Tạo đơn | Ghi lại hiện trạng: BE chưa có API tạo đơn tay, nút nếu còn hiện thì bấm sẽ lỗi | |

## Luồng 4. Yêu cầu trả hàng (chỉ yêu cầu từ sàn)

Cần: ít nhất 2 yêu cầu trả do khách gửi trên Lazada cho đơn đã giao. Route đã có trên BE nhưng chưa thử được trọn bước trên local.

| # | Vai | Thao tác | Kỳ vọng | Kết quả |
|---|---|---|---|---|
| 4.1 | Hệ thống | Khách gửi yêu cầu trả trên sàn | Yêu cầu tự về Đơn hàng › Yêu cầu trả | |
| 4.2 | Sale | Từ chối một yêu cầu, bỏ trống lý do rồi chọn lý do | Bắt buộc lý do | |
| 4.3 | Sale | Chấp nhận yêu cầu khác | Chờ khách gửi hàng, có mã vận đơn chiều về | |
| 4.4 | Sale | (Nếu sàn cho) Bấm Chỉ hoàn tiền, khách giữ hàng | Sang Chỉ hoàn tiền, không tạo phiếu kiểm hàng về, tồn không đổi | |
| 4.5 | Kho | Yêu cầu 4.3: quét Nhận hàng trả | Tạo phiếu kiểm hàng về, hàng vào chờ xử lý theo số quét | |
| 4.6 | Kho | Chia: bán lại được và hỏng; gửi duyệt; CEO ghi sổ | Phần bán lại vào tồn thực, phần hỏng ở chờ xử lý; yêu cầu đóng | |
| 4.7 | Kho | Chia tổng khác số đã quét rồi ghi sổ | Bị chặn | |
| 4.8 | Kho | Quét một mã vận đơn lạ | Vào danh sách kiện không khớp; gắn vào yêu cầu hoặc bỏ qua được | |
| 4.9 | Hệ thống | Khách rút yêu cầu trên sàn | Yêu cầu tự đóng | |

## Luồng 6. Tài chính: cấu hình phí, thuế và đối soát sàn

| # | Vai | Thao tác | Kỳ vọng | Kết quả |
|---|---|---|---|---|
| 6.1 | Admin | Tài chính › Cấu hình phí và thuế: soạn cấu hình, chạy thử | Thấy phí, thuế dự tính | |
| 6.2 | Admin | Gửi duyệt | Chờ duyệt; Admin không tự duyệt được | |
| 6.3 | CEO, Admin | CEO Trả về; Admin sửa, gửi lại; CEO Duyệt | Đã lên lịch; tới ngày hiệu lực thành Đang áp dụng | |
| 6.4 | Hệ thống | Sau khi kiện đầu của đơn sàn giao xong | Kéo quyết toán từ sàn; Đối soát sàn có dòng Khớp hoặc Chênh lệch | |
| 6.5 | Hệ thống | Dòng Khớp | Tự đóng, không cần ai bấm | |
| 6.6 | Admin | Chốt một dòng Lệch trong ngưỡng, ghi lý do | Chốt được; bỏ trống lý do thì không | |
| 6.7 | Admin | Thử chốt dòng Lệch vượt ngưỡng | Không được | |
| 6.8 | CEO | Chốt dòng vượt ngưỡng | Chốt được, có nhãn "Tự duyệt" | |
| 6.9 | Kế toán (vai 7.3) | Đăng nhập: xem Sổ tiền, lập phiếu thu chi | Làm được; không duyệt cấu hình | |
| 6.10 | Sale, Kho | Mở Tài chính | Không có quyền | |

**Lưu ý:** 6.4 đến 6.8 cần có quyết toán từ sàn. Chuẩn bị sẵn một dòng Lệch trong ngưỡng và một dòng vượt ngưỡng trước buổi live.

## Thứ tự chạy và thời lượng ước tính

| Thứ tự | Luồng | Phút |
|---|---|---|
| 1 | 7. Bắt đầu (kể cả chờ OTP) | 15 |
| 2 | 1. Nhập hàng | 15 |
| 3 | 5. Phiếu kho | 10 |
| 4 | 2. Kênh bán | 15 |
| 5 | 3. Đơn sàn và kiện | 10 |
| 6 | 4. Yêu cầu trả từ sàn | 10 |
| 7 | 6. Tài chính | 10 |

## Chuẩn bị trước buổi live (staging)

1. Shop Lazada thật: 2 đơn mở có SKU sẽ ghép, 1 đơn đã giao, 2 yêu cầu trả. Thiếu shop thì luồng 2, 3, 4 và phần đối soát của luồng 6 phải bỏ qua.
2. 3 hộp thư thật cho Admin, Sale, Nhân viên kho để nhận OTP.
3. Dòng đối soát Lệch (6.6 đến 6.8): một trong ngưỡng, một vượt ngưỡng.
4. Chạy thử trước một lượt luồng 7, 1, 5 trên staging bằng công ty nháp: đây là phần không phụ thuộc sàn.
5. Số tồn ở cột Kỳ vọng của luồng 1, 5 tính theo đúng thứ tự trên; đổi thứ tự thì tính lại.

## Đã bỏ khỏi kịch bản vì BE thật chưa có

Tạo đơn tay, xác nhận COD, mã thanh toán cho đơn tay, tự giao và cập nhật giao tay, huỷ đơn tay, khách hàng, đóng gói, mở kiện, báo sàn sẵn sàng, lập yêu cầu trả tay, báo khách không gửi hàng (chưa xác nhận), Sàn giả lập, sàn TikTok.
