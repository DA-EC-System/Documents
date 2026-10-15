# Rà soát báo cáo giai đoạn đầu: mâu thuẫn và chỗ cần sửa

> Nguồn: repo `report/`, commit `b42cb35` (merge PR #25), `main.pdf` build 08/10/2026, 82 trang. Đối chiếu với `docs/00-de-tai.md`, `docs/14-danh-sach-use-case.md` (§3 danh sách UC, §5.2 quy tắc QT).
>
> Rà ngày 08/10/2026. Không gồm ba vấn đề lớn đang xử lý riêng: stack lệch đề bài, phạm vi lệch đề bài (đang trao đổi với thầy), độ lớn phạm vi.
>
> "Chuẩn" dưới đây là Phần 1–2 của báo cáo và `docs/14`. Chỗ nào UC nói khác chuẩn thì sửa UC, trừ khi nhóm quyết đổi chuẩn.

## 1. Gói SF — Bán hàng và duyệt đơn (Khoa)

Cả gói viết lệch State Machine và phạm vi đã chốt. Nên viết lại theo `docs/14` §3.8 và QT-22 đến QT-31, không vá từng chỗ.

### 1.1. Tên trạng thái đơn

Các UC dùng trạng thái không có trong State Machine: *Mới tạo*, *Chờ lấy hàng*, *Chờ giao cho đơn vị vận chuyển*, *Đang giao hàng*, *Chờ đủ hàng*.

Chuẩn (QT-25, bảng 2.4 dòng Fulfillment): Chờ xác nhận → Đã xác nhận → Nhặt hàng → Đóng gói → Đã xuất kho → Đang giao → Đã giao, hoặc Giao không thành công (trạng thái cuối). Đơn thiếu hàng ở lại Chờ xác nhận và được đánh dấu thiếu hàng (QT-24). Ngoài ra còn Đã huỷ.

### 1.2. Từng use case

| UC | Đang viết | Chuẩn | Sửa |
|---|---|---|---|
| SF-01 | Điều kiện sau trỏ tới UC-PF-01, chưa có | — | Giữ mã nếu Khang chốt PF-01 là "Tạo mã QR, link thanh toán"; nếu không thì đổi |
| SF-01 | Ngoại lệ bước 9 "không đủ tồn" khi tạo đơn | Tồn chỉ kiểm khi xác nhận (QT-14, QT-24) | Bỏ ngoại lệ này |
| SF-03 | Tác nhân chính Sale; đơn vào trạng thái Mới tạo; Sale mở trang xem | Tác nhân Sàn TMĐT, Bộ hẹn giờ. Webhook và tác vụ vét bù; mã đơn sàn duy nhất nên nhận trùng không ghi hai lần; giữ được hàng thì tự sang Đã xác nhận (QT-23) | Viết lại. Trên biểu đồ SF, SF-03 hiện không nối với tác nhân nào |
| SF-04 | Áp cho cả đơn sàn; Sale xác nhận "phí vận chuyển bên thứ ba" | Chỉ đơn hộp thư, đơn tạo tay; vận chuyển bên thứ ba ngoài phạm vi (1.3) | Bỏ phần phí ĐVVC; thêm bước giữ hàng (gọi inventory) |
| SF-04 | Sale bấm Từ chối thì đơn sang Đã huỷ | Huỷ là UC-SF-06 | Bỏ ngoại lệ, hoặc trỏ sang SF-06 |
| SF-05 | Cho chọn **chia đơn**: huỷ đơn gốc, tạo đơn mới bằng số khả dụng | "Không tách một đơn ra giao nhiều lần" (1.3, QT-28) | Bỏ chia đơn. Đơn hộp thư, tạo tay: chờ hàng hoặc huỷ. Đơn sàn: chờ hàng, hoặc huỷ trên Seller Center rồi hệ thống kéo trạng thái về |
| SF-05 | "Hệ thống tự động xử lý khi hàng về" | Không có quy tắc nào nói vậy | Ghi rõ: tồn tăng thì hệ thống thử giữ hàng lại, hay Sale bấm xác nhận lại |
| SF-06 | Bước 7 "hệ thống hoàn tiền nếu đã trả trước" | Hoàn tiền tự động là **ngoài phạm vi**; công ty chuyển khoản trả khách rồi ghi phiếu chi (QT-41) | Bỏ bước 7; điều kiện sau ghi "người có quyền tài chính hoàn tiền theo UC-PF-…" |
| SF-06 | Huỷ được khi "chưa giao cho đơn vị vận chuyển" | Huỷ được khi chưa **xuất kho**; đơn sàn không huỷ trong hệ thống (QT-27) | Sửa điều kiện; thêm ngoại lệ đơn sàn |
| SF-06 | Thiếu | Trả lại hàng đang giữ; huỷ mã QR, link chưa trả (QT-36); Admin cũng huỷ được | Thêm bước; thêm Admin vào tác nhân |
| SF-06 | Hai ngoại lệ "đã giao ĐVVC" và "COD đã giao ĐVVC" trùng nhau; ngoại lệ "không đủ tồn" chép nhầm từ SF-01 | — | Bỏ |
| SF-07 | Bước 6 giảm tồn khả dụng khi nhặt hàng | Hàng đã giữ từ lúc xác nhận (QT-14); trừ lần nữa là trừ hai lần | Nhặt hàng không đổi tồn khả dụng. Tồn thực giảm khi xuất kho (phiếu xuất) |
| SF-07 | Ngoại lệ "tồn không đủ cho một đơn trong lô" | Đơn đã giữ hàng thì không thể thiếu | Bỏ, hoặc đổi thành "hàng thực tế trên kệ thiếu" và ghi cách xử lý |
| SF-08 | Tác nhân Sale | Nhân viên kho (`docs/14`, 2.1) | Đổi tác nhân |
| SF-08 | "Gửi thông báo cho đơn vị vận chuyển"; trạng thái sang Đang giao hàng | Không tích hợp ĐVVC; trạng thái sang Đã xuất kho | Sửa |
| SF-08 | Thiếu | Đơn trả trước phải đã thu đủ mới xuất (QT-33); sinh hoá đơn bán (QT-39); xuất mỗi đơn một lần (QT-28) | Thêm bước và ngoại lệ |
| SF-09 | Tác nhân "Nhân viên giao hàng" trên "ứng dụng giao hàng" | Không có tác nhân này, không có ứng dụng giao hàng. Sale cập nhật đơn hộp thư, đơn tạo tay; đơn sàn lấy trạng thái từ sàn (QT-30) | Viết lại. Bỏ tác nhân khỏi biểu đồ SF |
| SF-09 | Bước 7 đồng bộ trạng thái **lên** sàn | Đơn sàn đi chiều ngược lại: kéo từ sàn về | Sửa |
| SF-09 | Trạng thái "đang lấy hàng", "hoàn hàng" | Đang giao → Đã giao / Giao không thành công | Sửa; Giao không thành công thì đơn COD sang Không thu (QT-34) và chờ phiếu nhập hoàn (UC-IN-03) |
| SF-10 | Tác nhân Sale | `docs/14` ghi Admin, CEO kế thừa | Thống nhất một bên |
| SF-10 | "Cập nhật trạng thái từ đơn vị vận chuyển" | Ngoài phạm vi | Bỏ |

## 2. Gói CP, IN, PU (Khoa)

| UC | Vấn đề | Sửa |
|---|---|---|
| CP-02 | Bước 6 sinh SKU cho **sản phẩm** | SKU thuộc biến thể (QT-11); bỏ bước 6 |
| CP-02 | "Quy tắc của danh mục" | Chuẩn là "quy tắc của từng loại sản phẩm" (1.3, QT-11); chọn một cách gọi, dùng ở cả CP-01 |
| CP-02 | Ngoại lệ bước 3 (Sửa, Xoá) quay về bước 5; ngoại lệ không theo thứ tự bước | Sắp theo thứ tự bước; Xoá cần xác nhận và kiểm sản phẩm đã có đơn, tồn chưa |
| CP-04, IN-01, SF-02, SF-10 | Ngoại lệ ở bước 6, luồng chính chỉ có 5 bước | Thêm bước 6 "Hệ thống hiện chi tiết…" hoặc dời ngoại lệ về bước 5 |
| IN-01 | Thiếu ý giá vốn, giá trị tồn chỉ hiện với người có quyền (`docs/14` §3.6) | Thêm vào bước hiện chi tiết |
| IN-02 | Điều kiện sau thiếu ý sinh đơn mua nháp khi bật Purchasing (QT-16) | Thêm |
| PU-02 | Bước 6 tính tiền theo "đơn giá của nhà cung cấp", không phần nào định nghĩa đơn giá này | Cho nhân viên kho nhập đơn giá từng dòng, hoặc thêm bảng giá nhà cung cấp vào PU-01 |
| PU-02 | Đơn nháp do hệ thống sinh lấy nhà cung cấp lần nhập gần nhất, để trống số lượng (QT-20) | Ghi vào bước 3–4 |
| PU-04 | Luồng chính chỉ có Nhân viên kho; ngoại lệ bước 5 của CEO không ghi tiếp tục ở bước nào | Thêm "sau đó use case này tiếp tục ở bước 6" |
| PU-05 | Ngoại lệ bước 6 (nhận vượt số đặt) không ghi tiếp tục ở bước nào | Thêm |
| PU-05 | Thiếu cập nhật giá vốn bình quân (QT-15) và thông báo hàng nhập về | Thêm vào bước 7 và điều kiện sau |
| Mọi UC của Khoa | Metadata ghi `duyet=13/10/2026`, ngày chưa tới | Sửa thành ngày duyệt thật |
| Mọi UC của Khoa | Dòng Dependencies để trống ở nhiều UC; mỗi bước ghi "Tác nhân …" trong khi UC của Thành không ghi | Thống nhất theo mẫu `docs/14` §6 |

## 3. Mã quy tắc QT

1. UC trích mã QT sai nghĩa so với `docs/14` §5.2:

   | Chỗ dùng | Ý định | Mã đúng nghĩa |
   |---|---|---|
   | SF-03 "QT-34" | Nhận đơn từ sàn | QT-22, QT-23 (QT-34 là trạng thái thanh toán) |
   | SF-04 "QT-35" | Xác nhận đơn | QT-23, QT-14 (QT-35 là kiểm chữ ký webhook) |
   | SF-05 "QT-38" | Xử lý thiếu hàng | QT-24 (QT-38 là xác nhận tiền COD) |
   | SF-06 "QT-36" | Hoàn tiền | QT-41; QT-36 là huỷ mã thanh toán, đúng cho bước huỷ mã |
   | SF-07 "QT-41" | Nhặt, đóng gói theo lô | QT-29 (QT-41 là hoàn tiền) |
   | SF-08 "QT-42" | Xuất kho | QT-28, QT-33, QT-39 (QT-42 là hoá đơn nhà cung cấp) |
   | SF-09 "QT-43" | Trạng thái giao | QT-30 (QT-43 là chứng từ đảo) |

2. Danh sách QT chỉ có trong `docs/14`, báo cáo không có. Người đọc PDF không tra được mã nào. Chọn một: đưa bảng QT vào Phần 4 (mục "Quy tắc nghiệp vụ"), hoặc bỏ mã QT khỏi đặc tả và viết thẳng nội dung.

## 4. Phần 1–3 và các UC khác (Thành, Khang)

| Chỗ | Vấn đề | Sửa |
|---|---|---|
| `giai-phap.tex:171` (2.5) | "Nhận thiếu thì phần còn lại nằm ở một phiếu nhập chờ đợt sau" | Chỗ khác (1.3, 2.4, QT-17, QT-21) nói phần còn lại nằm ở đơn mua trạng thái Đang nhận hàng. Sửa 2.5 theo chỗ khác |
| UC-NO-01 | Có loại thông báo "đơn thiếu hàng" | Danh sách ở `gioi-thieu.tex:73`, bảng 2.3 KK-09, bảng 2.4 dòng Notification không có. Thêm vào ba chỗ đó |
| UC-PI-02 | Điều kiện sau chỉ nói trường hợp bật | Thêm "hoặc đã tắt, khi công ty chưa có dữ liệu trong phân hệ đó" |
| `cong-nghe.tex:258` (bảng 3.3) | Dòng Kiến trúc gán KT-06, KT-09, KT-10 | KT-13 mới là khó khăn sinh ra từ kiến trúc (`cong-nghe.tex:20`). Xem lại cả bảng khi chốt stack |
| `danh-sach-thanh-vien.tex` | Cột Công việc chưa có Phần 4; cột % điền sẵn 100% | Thêm phân công Phần 4 theo `docs/14` §1; điền % thật khi nộp |
| Toàn báo cáo | Tên **Commerio** (chốt 01/10/2026) có trên tiêu đề các biểu đồ UC nhưng phần chữ không nhắc lần nào | Giới thiệu tên ở 1.2 hoặc 2.3, hoặc bỏ khỏi biểu đồ |

## 5. Trùng lặp, dài dòng

1. **Một nội dung viết bốn lần.** Luồng đơn, trả trước/COD, quyền tài chính, huỷ đơn có ở 1.3 Phạm vi, ở 2.1 (cả bảng lẫn danh sách mô tả), ở bảng 2.4, và ở bảng tác nhân 4.1. Đề xuất:
   - 1.3: mỗi phân hệ một, hai câu nói **có gì**; quy tắc chi tiết để 2.4.
   - 2.1: giữ bảng, bỏ danh sách "Mô tả các nhóm người dùng"; câu nào bảng chưa có thì đưa vào cột Việc chính.
   - 4.1: bảng tác nhân chỉ ghi quan hệ kế thừa và trỏ về 2.1.
2. **Phần 3 có chi tiết của chương Thiết kế**: token sống 15 phút, cookie HttpOnly, Kustomize, Tempo, Loki, số phiên bản cụ thể. Báo cáo giai đoạn đầu chỉ cần nêu công nghệ nào giải KT nào; chi tiết để báo cáo cuối kỳ. Làm cùng lúc với việc chốt stack.

## 6. Còn thiếu

- Gói PF, CH, IB (Khang): chưa có đặc tả và biểu đồ. `use-case.tex` bỏ qua file UC không tồn tại mà không báo gì, chỉ hiện chữ đỏ "[Cần viết: biểu đồ Use Case gói …]". Ba mục này trong PDF hiện chỉ có một dòng đỏ.
- Biểu đồ SF phải vẽ lại sau khi sửa mục 1 (bỏ Nhân viên giao hàng; thêm Sàn TMĐT, Bộ hẹn giờ, Admin; đổi tác nhân của SF-08).

## 7. Việc cần làm

- [ ] Khoa viết lại gói SF theo mục 1, vẽ lại biểu đồ SF
- [ ] Khoa sửa CP, IN, PU theo mục 2
- [ ] Sửa mã QT (mục 3.1); nhóm chọn cách xử lý mục 3.2
- [ ] Thành sửa mục 4 và mục 5 phần mình
- [ ] Khang làm gói PF, CH, IB
