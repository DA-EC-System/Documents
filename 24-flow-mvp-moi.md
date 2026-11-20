# Flow MVP mới (brainstorm, 24/10/2026)

Bản ý tưởng làm lại từ đầu, không dựa trên thiết kế cũ. Riêng phần onboarding (mục 6) mô tả theo code hiện có trên `develop`.

> Cột MVP ở mục 7 là bản brainstorm, đã cũ. Phạm vi MVP chốt 26/10/2026 là toàn bộ `so-do-vong-doi/chuc-nang-vong-doi.html`, gồm cả trả hàng và đối soát tiền sàn; thiết kế đích ở `25-vong-doi-ly-tuong.md`.

## 1. Flow theo mô tả

| Bước | Ai làm | Việc | Trạng thái sau bước |
|---|---|---|---|
| 1 | Nhân viên (mua hàng/kho) | Lập yêu cầu nhập: sản phẩm, số lượng, giá nhập, nhà cung cấp | Chờ CEO duyệt |
| 1' | CEO | Duyệt yêu cầu | **Đang chờ vận chuyển** |
| 2 | Bộ phận kiểm hàng | Hàng tới công ty, kiểm, xác nhận nhận đủ | **Ready**: đã có sẵn thông tin từ yêu cầu |
| 3 | Nhân viên | Điền phần còn thiếu: giá muốn bán, ngưỡng tồn,… Hệ thống gợi ý khi có nhiều sản phẩm | Đủ thông tin |
| 4 | Nhân viên | Bấm **Push**. Danh sách đi qua bộ lọc giá theo từng sàn (TikTok Shop, Shopee,…) rồi lên sàn | Đang bán trên sàn |
| 5 | Hệ thống | Khách đặt trên sàn, sàn xác nhận, hệ thống lấy đơn về: trừ tồn, đơn ở trạng thái Chờ xác nhận | Đơn: Chờ xác nhận |
| 6 | Kho | Đóng gói xong, rẽ hai nhánh: (a) có hợp tác ĐVVC thì chờ ĐVVC tới lấy, đưa về kho tập trung của họ; (b) tự đi giao | (a) Chờ ĐVVC lấy hàng; (b) Tự giao |
| 7 | Hệ thống | Gọi API sàn, cập nhật trạng thái tới khi khách nhận hàng | Theo trạng thái sàn |

## 2. Chỗ còn thiếu

### 2.1 Ba thứ đang bị gộp vào một "status"

Từ bước 5 trở đi, mô tả đang chuyển *sản phẩm* sang "chờ xác nhận". Thực ra có ba thứ khác nhau:

| Thứ | Ví dụ | Gắn với |
|---|---|---|
| Trạng thái **lô nhập / yêu cầu nhập** | Chờ duyệt, Đang chờ vận chuyển, Đã nhận | Yêu cầu nhập (bước 1–2) |
| Trạng thái **sản phẩm** | Chờ hoàn thiện, Đang bán, Tạm ngừng | Sản phẩm/SKU (bước 3–4) |
| **Số tồn** | Tồn thực, đang giữ, có thể bán | Sản phẩm, theo kho |
| Trạng thái **đơn hàng** | Chờ xác nhận, Đang đóng gói, Đang giao | Đơn (bước 5–7) |

Một sản phẩm có 50 cái thì cùng lúc có thể có 3 đơn đang giao, 2 đơn chờ đóng gói. Vì vậy "chờ xác nhận" phải là trạng thái của **đơn**; sản phẩm vẫn "Đang bán", chỉ số tồn thay đổi.

### 2.2 Còn thiếu theo từng bước

| Bước | Thiếu gì |
|---|---|
| 1 | Một yêu cầu gồm nhiều dòng; CEO duyệt cả phiếu hay từng dòng, có được sửa số lượng hoặc giá khi duyệt không. Sau khi duyệt, ai gửi đơn cho nhà cung cấp (PO), gửi bằng gì. Có danh mục nhà cung cấp không. Ngân sách hoặc hạn mức duyệt |
| 1 | Sản phẩm **mới** hay sản phẩm **đã có** (nhập thêm). Sản phẩm đã có thì bước 3, 4 gần như bỏ qua: chỉ cộng tồn rồi đẩy số mới lên sàn |
| 2 | Nhận **thiếu, thừa, hỏng**, giao **nhiều đợt**. "Ready" khi mới nhận một phần thì sao. Nên lưu giá nhập thật (giá vốn) ở đây |
| 2 | "Ready" nhưng còn thiếu giá bán: tên dễ hiểu nhầm là đã bán được. Đề xuất đổi thành **Đã nhận, chờ hoàn thiện** |
| 3 | Thông tin sàn bắt buộc mà chưa nói tới: ảnh, mô tả, danh mục sàn, thuộc tính bắt buộc theo danh mục, **biến thể** (màu, size), SKU, **cân nặng và kích thước** (sàn dùng để tính phí ship) |
| 4 | Phải **kết nối gian hàng** (OAuth) trước khi push. Sàn **duyệt listing** (chờ duyệt, bị từ chối). Push lỗi một phần (sàn A được, sàn B lỗi). Đồng bộ tồn sau đó: bán ở sàn A thì sàn B phải giảm theo |
| 5 | Lấy đơn bằng webhook hay định kỳ, hay cả hai. Trừ tồn ở thời điểm nào (xem 2.3). Đơn bị khách huỷ trên sàn sau khi đã kéo về. Thanh toán: COD hay đã trả qua sàn |
| 6a | Trên TikTok Shop, Shopee, ĐVVC phần lớn do **sàn chỉ định**: shop chỉ cần "chuẩn bị hàng", in vận đơn, ĐVVC tới lấy. "Chờ nhập kho" nên gọi là **Chờ ĐVVC lấy hàng** để khỏi nhầm với nhập kho của mình |
| 6b | Tự giao thì sàn không có trạng thái để kéo về: người giao phải tự cập nhật (đã giao, giao thất bại). Không phải shop nào cũng được sàn cho tự giao |
| 7 | Sau "đã giao" còn: **trả hàng, hoàn tiền** từ sàn; **đối soát tiền** sàn chuyển về (đã trừ phí); thời hạn khiếu nại; khi nào đơn coi là xong hẳn |
| Vòng lặp | Tồn **dưới ngưỡng**: cảnh báo, gợi ý lập yêu cầu nhập mới (quay về bước 1). Ngưỡng ở bước 3 sinh ra để dùng chỗ này |
| Chung | Nhật ký ai làm gì (duyệt, sửa giá, push). Thông báo cho người cần làm tiếp (CEO có phiếu chờ duyệt, kho có đơn mới) |

### 2.3 Trừ tồn: đề xuất tách giữ chỗ và trừ thật

| Thời điểm | Tồn thực | Đang giữ | Có thể bán (đẩy lên sàn) |
|---|---|---|---|
| Lấy đơn về | giữ nguyên | +1 | −1 |
| Bàn giao ĐVVC hoặc xuất đi giao | −1 | −1 | giữ nguyên |
| Huỷ trước khi bàn giao | giữ nguyên | −1 | +1 |
| Hàng hoàn về, còn bán được | +1 | | +1 |

`khả dụng = tồn thực − đang giữ`. Lý do tách: huỷ trước khi đóng gói rất hay xảy ra, mà trừ thẳng tồn thực thì kiểm kê sẽ lệch.

## 3. Trạng thái đề xuất

**Yêu cầu nhập**

```
Nháp → Chờ duyệt → Đã duyệt (Đang chờ vận chuyển) → Đã nhận một phần → Đã nhận đủ → Đóng
                 ↘ Bị từ chối
                 ↘ Cần sửa → Chờ duyệt
Đã duyệt → Huỷ (NCC không giao)
```

**Sản phẩm (trạng thái chung)**

```
Chờ hoàn thiện → Sẵn sàng đăng → Đang bán ⇄ Tạm ngừng → Ngừng bán
```

**Sản phẩm trên từng sàn** (một sản phẩm có một dòng cho mỗi sàn)

```
Chưa đăng → Đang đẩy → Chờ sàn duyệt → Đang hiển thị
                     ↘ Lỗi đẩy         ↘ Sàn từ chối, Bị sàn ẩn
```

Hết hàng không phải trạng thái: tính ra từ số có thể bán.

**Đơn hàng**

```
Chờ xác nhận → Đang đóng gói → (a) Chờ ĐVVC lấy hàng → Đang giao → Đã giao → Hoàn tất
                             → (b) Tự giao ──────────↗
Nhánh: Huỷ (trước khi bàn giao) · Giao thất bại → Đang hoàn → Đã nhập hoàn · Đã giao → Trả hàng
```

## 4. Edge case

| # | Tình huống | Xử lý đề xuất |
|---|---|---|
| E1 | CEO duyệt nhưng NCC báo hết hàng hoặc tăng giá | Yêu cầu chuyển Huỷ hoặc Cần sửa, CEO duyệt lại khi giá vượt mức đã duyệt |
| E2 | Hàng về thiếu hoặc thừa so với yêu cầu | Nhận theo số thực, ghi chênh lệch; còn thiếu thì để Đã nhận một phần, chờ đợt sau hoặc chốt đóng |
| E3 | Hàng hỏng hoặc sai mẫu khi kiểm | Tách ra, không cộng tồn, lập phiếu trả NCC |
| E4 | Hàng về mà không có yêu cầu nào khớp | Không nhận hoặc tạo yêu cầu bổ sung cần CEO duyệt; không cho nhập "chui" |
| E5 | Sản phẩm đã có, nhập thêm | Khớp theo SKU, chỉ cộng tồn, tính lại giá vốn bình quân, đẩy số có thể bán mới lên sàn; không bắt điền lại |
| E6 | Push: sàn A thành công, sàn B lỗi | Trạng thái riêng từng sàn; thử lại riêng sàn lỗi, không push lại sàn đã lên |
| E7 | Sàn từ chối listing (thiếu thuộc tính, ảnh vi phạm) | Lưu lý do sàn trả về, cho sửa rồi đẩy lại |
| E8 | Giá sau bộ lọc thấp hơn giá vốn hoặc lãi tối thiểu | Chặn push dòng đó, báo người dùng (xem 5.3) |
| E9 | **Bán vượt tồn**: hai sàn cùng bán món cuối cùng trước khi kịp đồng bộ | Cập nhật tồn lên sàn ngay khi số có thể bán đổi; giữ lại một ít tồn đệm không đẩy lên sàn; đơn tới mà hết hàng thì báo người dùng xử lý (huỷ hoặc chờ hàng) |
| E10 | Kéo trùng một đơn (webhook và kéo định kỳ cùng về) | Khoá duy nhất theo (sàn, mã đơn sàn); kéo lại chỉ cập nhật trạng thái |
| E11 | Đơn có SKU chưa ghép với sản phẩm trong hệ thống | Đơn vào hàng chờ "chưa ghép", không trừ tồn tới khi ghép |
| E12 | Khách huỷ trên sàn sau khi đã kéo về | Kéo trạng thái huỷ về, trả giữ chỗ; nếu đã đóng gói thì báo kho dừng |
| E13 | Đã bàn giao ĐVVC rồi sàn mới báo huỷ | Không trả tồn ngay; chờ hàng hoàn về rồi nhập hoàn |
| E14 | Giao thất bại | Đang hoàn → kho kiểm → còn bán được thì nhập lại, hỏng thì xuất huỷ |
| E15 | Khách trả hàng sau khi nhận | Như E14, kèm hoàn tiền theo quyết định của sàn |
| E16 | Tự giao (6b) mà người giao quên cập nhật | Nhắc khi đơn ở Tự giao quá N ngày |
| E17 | Token sàn hết hạn hoặc bị thu hồi | Dừng đồng bộ, báo người dùng kết nối lại; kết nối lại thì đồng bộ bù |
| E18 | API sàn lỗi hoặc giới hạn tần suất | Hàng đợi, thử lại có giãn cách; trạng thái trong app ghi rõ "chưa đồng bộ" |
| E19 | Đổi giá bán sau khi đã lên sàn | Chạy lại bộ lọc giá cho sản phẩm đó, đẩy giá mới; không đụng giá của đơn đã đặt |
| E20 | Sàn đang chạy khuyến mãi của sàn, khoá giá | Đẩy giá bị sàn từ chối: giữ giá cũ, báo người dùng |
| E21 | Kiểm kê thấy lệch tồn | Phiếu điều chỉnh có duyệt, đẩy số có thể bán mới lên sàn |

## 5. Bộ lọc giá theo sàn (bước 4)

### 5.1 Ý tưởng

Người dùng nhập **giá muốn bán** = số tiền muốn thực nhận về cho mỗi món. Bộ lọc tính **giá niêm yết** trên từng sàn sao cho trừ hết phí sàn vẫn còn đúng số đó.

Bộ lọc là một chuỗi bước (pipeline). Mỗi sàn có cấu hình riêng, mỗi bước đọc giá từ bước trước:

| Thứ tự | Bước | Việc |
|---|---|---|
| 1 | Giá gốc | Lấy giá muốn bán của sản phẩm |
| 2 | Bù phí sàn | `P = (giá muốn bán + phí cố định) / (1 − tổng phí %)` |
| 3 | Điều chỉnh theo sàn | Nhân hệ số hoặc cộng thêm theo sàn, theo danh mục (tuỳ chọn) |
| 4 | Làm tròn | Làm tròn **lên** theo bậc, kiểu giá tâm lý (…9.000) |
| 5 | Chặn sàn, trần | Kiểm biên lợi nhuận tối thiểu so với giá vốn; vi phạm thì không push dòng đó (E8) |
| 6 | Giá gạch (tuỳ chọn) | Muốn hiện "giảm X%": giá gạch = P / (1 − X%) |
| 7 | Ghi đè thủ công | Người dùng sửa tay giá một SKU trên một sàn thì dùng giá đó, vẫn qua bước 5 |

`tổng phí %` gồm phí cố định theo % của sàn, phí thanh toán, phí dịch vụ (freeship, voucher của sàn) và thuế khấu trừ nếu có. Tỷ lệ này cấu hình theo gian hàng, vì mỗi sàn và mỗi ngành hàng một khác.

### 5.2 Ví dụ (số minh hoạ, không phải phí thật)

Giá muốn bán 200.000 ₫, giá vốn 150.000 ₫, lãi tối thiểu 10%.

| Sàn | Tổng phí % | Phí cố định | Bù phí | Làm tròn | Thực nhận | Lãi so với giá vốn |
|---|---|---|---|---|---|---|
| Sàn A | 14% | 3.000 | 236.047 | 239.000 | ≈ 202.540 | 35% |
| Sàn B | 9% | 0 | 219.780 | 219.000 → lên **229.000** | ≈ 208.390 | 39% |

Sàn B: làm tròn lên bậc kết thúc bằng 9.000 gần nhất mà không thấp hơn 219.780, tức 229.000. Nếu thấy chênh lệch lớn quá thì dùng bậc nhỏ hơn (…900).

Thực nhận = `giá × (1 − tổng phí %) − phí cố định`.

### 5.3 Quy tắc phụ

- **Chặn giá thấp nhất**: thực nhận < giá vốn × (1 + lãi tối thiểu) thì đánh dấu dòng đó, không push.
- **Xem trước** trước khi push: bảng sản phẩm × sàn, có giá niêm yết, thực nhận, biên lãi; dòng vi phạm tô đỏ.
- Cấu hình phí và lần chạy bộ lọc đều có phiên bản, để biết giá trên sàn ra từ cấu hình nào.
- Đổi phí sàn thì tính lại hàng loạt, nhưng chỉ đẩy giá sau khi người dùng xác nhận.

## 6. Onboarding theo code hiện có

Code hiện có 4 vai trò có sẵn trong công ty: **CEO, Admin, Sale, Nhân viên kho** (`BE/src/modules/core/access/domain/catalog.ts`). Ngoài ra có **quản trị nền tảng** (cờ `is_platform_admin` trên tài khoản), là người khác hẳn với Admin của công ty.

### 6.1 CEO

1. Mở `/` khi chưa đăng nhập thì thấy trang giới thiệu Commerio (US-CT-14 của [27-user-story.md](27-user-story.md)), bấm "Đăng ký công ty" để vào `/register`; vào thẳng `/register` cũng được. Nhập tên công ty, mã số thuế, họ tên, email, mật khẩu. BE gửi mã 6 số tới email, chưa tạo gì. Mã số thuế đã có công ty dùng thì báo ngay ở bước này.
2. Nhập mã. Mã đúng thì BE tạo **trong một transaction**: công ty, tài khoản CEO, các phân hệ (lõi gồm cả Kênh bán; Nhập hàng bật sẵn), gán vai trò CEO, ghi nhật ký; rồi trả phiên đã gắn công ty mới. CEO vào thẳng `/c/:companyId`, không qua `/login`, `/select-company`. Hợp đồng ở [21-hop-dong-api-fe-be.md](21-hop-dong-api-fe-be.md) mục 2.1 (commerio-backend#459, 20/11/2026).
3. Lần sau: đăng nhập bằng mật khẩu (`/login`) hoặc Google (`/google`), rồi chọn công ty như mục 6.3. Google chỉ đăng nhập được tài khoản đã có, không tạo tài khoản mới. Google tự liên kết vào tài khoản cùng email (`core/identity/service/google.ts`), nên email phải được xác minh bằng mã lúc đăng ký: không thì người lạ đăng ký trước bằng email của chủ thật rồi chờ chủ thật bấm Google.
4. Thiết lập ban đầu (commerio-backend#461, 20/11/2026):
   - Ngay sau đăng ký, FE mở `/welcome`: các bước bắt buộc theo thứ tự, mỗi bước một trang: hồ sơ công ty, kết nối gian hàng Lazada hoặc TikTok, thiết lập gian hàng lần đầu (`/channel/shops/:id/setup`), tồn đầu kỳ. Bước sau mở khi bước trước xong theo dữ liệu thật; "Để sau" về Tổng quan. Không lưu cờ "đã xem". Không có bước chọn tính năng: các phân hệ có mặc định dùng được ngay, đổi ở trang Tính năng (đổi 20/11/2026).
   - Tổng quan: còn bước bắt buộc chưa xong thì có dải "Còn n việc trước khi bắt đầu bán" kèm nút "Tiếp tục thiết lập" (mở `/welcome` ở bước đầu tiên chưa xong); không ép chuyển trang. Việc tuỳ chọn thành bảng "Việc nên làm thêm": thêm sản phẩm (`/catalog/products/new`), mời nhân viên (`/admin/staff`), bật Báo cáo (`/admin/modules`). Mục nào xong do BE suy từ dữ liệu thật (`GET /onboarding`, 21 mục 23). Sản phẩm không bắt buộc vì shop đã bán trên sàn có SKU kho từ bước thiết lập gian hàng ("Tạo SKU kho từ SKU sàn", 21 mục 18.7.5) (đổi 20/11/2026).
   - Danh mục và thuộc tính sản phẩm (`/catalog/setup`), vai trò (`/admin/roles`) không thành mục riêng: công ty mới dùng được ngay nhóm hàng và vai trò có sẵn.
5. CEO là vai trò duy nhất có `purchasing.order.approve` (duyệt nhập) và `platform.module.manage` (bật/tắt phân hệ). Không ai đổi vai trò hoặc khoá được CEO.

### 6.2 Admin (của công ty)

1. Được CEO mời vào công ty.
2. Có quyền quản nhân viên và vai trò, sản phẩm, giá, kết nối sàn, đơn, báo cáo.
3. **Không** có quyền duyệt nhập, bật/tắt phân hệ, xem giá vốn, xử lý đóng gói.
4. Không đổi được vai trò của CEO và của chính mình. Gán được vai trò có sẵn Sale, Nhân viên kho; vai trò Admin và vai trò tự tạo thì chỉ gán được vai gồm quyền mình có (`25-vong-doi-ly-tuong.md` mục 11).

### 6.3 Nhân viên (Sale, Nhân viên kho)

1. Được CEO hoặc Admin mời, đăng nhập, chọn công ty.
2. Nếu đang dùng mật khẩu do thư mời gửi, bị buộc đổi mật khẩu trước khi làm gì khác. FE chuyển sang `/change-password`; BE chặn mọi API trừ `me`, `change-password`, `refresh`, `logout`.
3. Thấy menu theo quyền và phân hệ đang bật.
4. Một tài khoản có thể thuộc nhiều công ty; mỗi lần đăng nhập chọn công ty.

### 6.4 Quản trị nền tảng

Không qua đăng ký; tài khoản được đặt cờ sẵn trong DB. Đăng nhập xong vào thẳng `/platform`: xem các công ty, khoá công ty, xem nhật ký, nhưng không thấy dữ liệu kinh doanh của công ty.

### 6.5 Lỗ hổng hiện tại của onboarding

| Chỗ | Hiện trạng |
|---|---|
| Mời nhân viên | FE gọi `POST /identity/staff` (mời kèm mật khẩu tạm), nhưng **BE chưa có route này**. BE mới có xem danh sách, đổi vai trò, khoá, mở khoá |
| Spec mời mới | `BE/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md` đang **chờ duyệt**: link mời 72 giờ, OTP email, Admin duyệt mới tạo tài khoản; 2FA ngoài MVP |
| Quản trị nền tảng | FE gọi `/platform/companies`, `/platform/modules`, nhưng **router `platform` ở BE còn rỗng**. Chưa có cách tạo tài khoản quản trị nền tảng ngoài sửa DB |
| Thiết lập lần đầu | Có hướng: trang dẫn sau đăng ký và checklist ở Tổng quan (bước 4 mục 6.1; commerio-backend#461, US-CT-12, US-CT-13) |
| Tên gọi | "Admin" vừa là vai trò trong công ty, vừa dễ nhầm với quản trị nền tảng. Nên đổi một bên, ví dụ "Quản lý" và "Quản trị hệ thống" |

### 6.6 Ánh xạ vai trò vào flow mới

| Bước | Vai trò | Ghi chú |
|---|---|---|
| 1 Lập yêu cầu nhập | Nhân viên kho | Chốt 02/11/2026: không có vai trò Mua hàng; Kho có quyền lập đề nghị nhập |
| 1' Duyệt | CEO | Đã có quyền `purchasing.order.approve` |
| 2 Kiểm, nhận hàng | Nhân viên kho | |
| 3 Hoàn thiện thông tin | Admin, hoặc Sale nếu cho phép | |
| 4 Push lên sàn | Admin | Quyền `channel.listing.manage` |
| 5 Lấy đơn | Hệ thống | |
| 6 Đóng gói, giao | Nhân viên kho; Sale nếu tự giao | |
| 7 Theo dõi | Hệ thống; Sale xử lý ngoại lệ | |

## 7. Module đề xuất cho MVP

| # | Module | Bước | Việc chính | MVP |
|---|---|---|---|---|
| 1 | Tài khoản, công ty, vai trò | Nền | Đăng ký, đăng nhập, mời nhân viên, vai trò, quản trị nền tảng | Có |
| 2 | Yêu cầu nhập | 1 | Lập yêu cầu nhiều dòng, nhà cung cấp, CEO duyệt hoặc trả về | Có |
| 3 | Nhận hàng | 2 | Kiểm theo yêu cầu, ghi số thực, chênh lệch, hàng hỏng, nhận nhiều đợt | Có |
| 4 | Sản phẩm | 3 | Hoàn thiện thông tin, biến thể, SKU, sửa hàng loạt dạng bảng, gợi ý điền | Có |
| 5 | Tồn kho | Xuyên suốt | Tồn thực, đang giữ, số có thể bán, ngưỡng, cảnh báo dưới ngưỡng, giá vốn | Có |
| 6 | Định giá theo sàn | 4 | Cấu hình phí từng sàn, chạy bộ lọc giá, xem trước, chặn giá thấp nhất | Có |
| 7 | Kết nối sàn và đăng bán | 4, 7 | OAuth gian hàng, push listing, trạng thái từng sàn, đồng bộ tồn và giá, ghép SKU | Có |
| 8 | Đơn hàng | 5, 7 | Lấy đơn (webhook và định kỳ), chống trùng, trạng thái theo sàn, huỷ | Có |
| 9 | Giao hàng | 6 | Đóng gói, in vận đơn, nhánh ĐVVC hoặc tự giao, nhập hoàn | Có |
| 10 | Nhật ký và thông báo | Chung | Ai làm gì; báo CEO có phiếu chờ duyệt, báo kho có đơn mới | Có |
| 11 | Báo cáo | Sau | Doanh thu theo sàn, tồn, hàng bán chạy | Bản đơn giản |
| 12 | Đối soát tiền sàn, trả hàng, hoàn tiền | Sau 7 | Đối soát tiền sàn chuyển về, xử lý trả hàng | Sau MVP |
| — | Chat khách, trợ lý AI, cổng thanh toán, chứng từ kế toán đầy đủ | | | Ngoài MVP |

### Gợi ý điền tự động (bước 3)

- Lấy sẵn từ yêu cầu nhập: tên, số lượng, giá nhập, nhà cung cấp.
- **Giá muốn bán** = giá nhập × hệ số lãi theo danh mục, làm tròn.
- **Ngưỡng tồn**: sản phẩm đã có lịch sử thì `tốc độ bán trung bình/ngày × số ngày chờ hàng về + tồn an toàn`; sản phẩm mới dùng mặc định theo danh mục.
- Thuộc tính, cân nặng~~, danh mục sàn~~: chép từ sản phẩm cùng danh mục gần nhất. Category sàn (đổi 18/11/2026): chọn theo từng sản phẩm lúc đẩy, gợi ý bằng API của sàn (`25-vong-doi-ly-tuong.md` mục 5.2, 5.3).
- Sửa nhiều sản phẩm cùng lúc dạng bảng tính, và nhập từ Excel.
- Mô tả sản phẩm do AI gợi ý: tuỳ chọn, để sau MVP.
