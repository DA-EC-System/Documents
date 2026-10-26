# Kế hoạch implement và bảng công việc

> Nguồn: nhận xét của GVHD trong nhóm chat (15/10/2026: "tính năng liệt kê sản phẩm; mua bán cơ bản, liên kết thanh toán; quản lý doanh số; tích hợp chatbot AI; bảo mật"), trả lời của Khoa ("tạo được công ty → tích hợp được nhiều sàn trên 1 công ty → rồi triển khai tiếp"), `docs/14` (phân công gói), `docs/17` (kiến trúc), `docs/19` (ERD), repo `commerio-backend` (khung 19 module, drizzle) và `FE` (Vite + React + MUI, `PLAN.md`). Soạn 15/10/2026.

## 0. Vai trò (chốt 15/10/2026)

| Người | Vai trò |
|---|---|
| **Thành** | Trưởng nhóm kỹ thuật (kiến trúc, review PR, chia việc, làm việc với GVHD); **thanh toán và tài chính** (4 cổng sandbox, webhook, phiếu thu/chi, hoá đơn, COD, hoàn tiền, đối soát, báo cáo doanh số); **DevOps** (CI/CD, staging, outbox + Kafka, K8s, giám sát); backend nền tảng (đăng ký, đăng nhập, phân quyền, RLS), sản phẩm, kho, thông báo |
| **Khang** | Backend: một phần P1 (Google, nhân viên, phân hệ, nhật ký); ảnh sản phẩm, bảng giá; kết nối sàn (P3); đơn hàng và duyệt đơn; trợ lý AI; hộp thư, mua hàng |
| **Khoa** | Frontend toàn bộ (repo `FE`) |
| **Bình** | QA/QC (vào nhóm 22/10/2026, nhận lại phần QA của Khoa): viết acceptance criteria, E2E Cypress, test thủ công trên staging, báo lỗi, nghiệm thu mỗi phase; gác cổng phát hành (review mọi PR đổi hành vi từ góc QA, giữ bảng project đúng trạng thái); sàn giả lập bằng WireMock (#17); dữ liệu thực nghiệm (#92); mục Thực nghiệm trong báo cáo |

Issue backend chỉ còn phần BE; phần màn hình tách thành issue riêng ở repo `FE` (mục 3b).

## 1. Thứ tự làm

Theo đúng thứ tự Khoa đề xuất, mỗi giai đoạn gắn với một tính năng GVHD nêu.

| Giai đoạn | Mục tiêu | Tính năng GVHD | Người chính |
|---|---|---|---|
| **P1** Công ty và tài khoản | Đăng ký công ty, đăng nhập, phân quyền, cô lập dữ liệu công ty | Bảo mật | Thành, Khang, Khoa (FE) |
| **P2** Sản phẩm và kho | Danh mục, biến thể, SKU, giá, tồn, phiếu nhập/xuất | Liệt kê sản phẩm | Thành (BE), Khoa (FE) |
| **P3** Kết nối sàn | Một công ty kết nối nhiều gian hàng (sàn giả lập trước), kéo đơn, đẩy tồn | (bước 2 của Khoa) | Khang, Bình (sàn giả lập) |
| **P4** Bán hàng và thanh toán | Đơn tay, đơn sàn, duyệt đơn, mã QR/link 4 cổng sandbox, phiếu thu, hoá đơn | Mua bán cơ bản, liên kết thanh toán | Khang (đơn, duyệt đơn), Thành (thanh toán, tài chính), Khoa (FE) |
| **P5** Doanh số | Bảng tổng quan, doanh thu và lãi theo kênh, đối soát tiền sàn | Quản lý doanh số | Thành |
| **P6** Trợ lý AI | Hỏi số liệu theo quyền, hỏi tài liệu nội bộ | Chatbot AI | Khang (BE), Khoa (FE) |
| **Sau** | Hộp thư chung, vận hành (mua hàng và thông báo #33 vào MVP, mục 1b) | — | cả nhóm |

P2 và P3 chạy song song sau khi P1 có đăng nhập và RLS (issue #3, #5).

## 1b. MVP theo vòng đời hàng hoá (chốt 26/10/2026)

Thay bản 43 use case chốt 24/10/2026. MVP là toàn bộ danh sách chức năng trong `so-do-vong-doi/chuc-nang-vong-doi.html`, kể cả nhóm D4 (Tiền). Thiết kế đích: `25-vong-doi-ly-tuong.md`; flow gốc: `24-flow-mvp-moi.md`. Phạm vi: một công ty, một kho, bán trên TikTok Shop và Shopee. Bản mẫu giao diện: `https://116-118-6-7.sslip.io/mock_test/` (repo `Test_UI`).

Thứ tự làm: A, B, C, D1–D3 và E trước; D4 sau. Tiến độ là ước lượng ngày 26/10/2026 theo số ý đã có code BE chạy được (không tính mock FE), đối chiếu BE `refactor/gom-6-module` và FE `feature/fe13-bao-cao-doi-soat`.

**Cột "Người" là đề xuất, chờ Thành chốt.** Đề xuất giữ mảng mỗi người đang làm: Khang làm phía mua hàng, sàn và đơn; Thành làm sản phẩm, kho, tiền và nền tảng; Bình dựng sàn giả lập và nghiệm thu; Khoa làm FE cho mọi nhóm.

| Mã | Chức năng | Tiến độ | Issue có sẵn | Việc còn thiếu so với `25` | Người (đề xuất) |
|---|---|---|---|---|---|
| A1 | Đề nghị nhập | 5% | #35 (trước để sau MVP) | Trạng thái `changes_requested`, `ordered`, `partially_received`, `closed_short`; duyệt từng dòng; tự sinh SKU khi duyệt; số đang về | Khang |
| A2 | Phiếu nhận | 20% | #35, #16 (ghi sổ) | Đang kiểm, Khớp, Giao thiếu; số lỗi, trả tại chỗ; ảnh; tự sinh phiếu trả NCC; người thứ hai | Khang (phiếu), Thành (ghi sổ tồn) |
| B1 | Sản phẩm / SKU | 40% | #12 | Tạm ngừng, Ngừng nhập; điều kiện lưu trữ; ba lớp nhãn; ẩn listing khi tạm ngừng | Thành |
| B2 | Tồn kho | 45% | #16 | Tạm khoá, đang về, chờ xử lý, đang thiếu; giữ theo kiện; chia hàng cho kiện thiếu; cờ Tồn âm; gợi ý nhập lại | Thành |
| B3 | Phiếu kho | 25% | #16 | Bước chờ duyệt kèm tạm khoá; kiểm kê Δ; chuyển chờ xử lý; kiểm hàng về chia bán lại, hỏng, trả NCC | Thành |
| B4 | Phiếu trả NCC | 0% | chưa có, cần issue mới | Toàn bộ | Khang |
| C1 | Gian hàng | 15% | #17, #19 | Bộ trạng thái theo sơ đồ; ngắt và kết nối lại; kéo đơn định kỳ; cấu hình phí theo gian hàng | Khang; Bình (#17 sàn giả lập) |
| C2 | Listing | 10% | #19, #14 (giá) | Trạng thái listing; việc nền đẩy, thử lại; bộ lọc giá theo sàn; giá chờ xác nhận | Khang |
| D1 | Đơn bán | 15% | #21, #24 | Đổi enum 9 trạng thái sang 4 trạng thái kèm cờ; tự hoàn tất; huỷ theo kiện | Khang |
| D2 | Kiện | 5% | #25 (thay lô nhặt) | Thực thể Kiện; giữ, đóng gói, bàn giao trừ tồn một lần; cập nhật vận chuyển; tự giao, COD; thất lạc | Khang |
| D3 | Yêu cầu trả | 0% | chưa có, cần issue mới | Toàn bộ | Khang (yêu cầu), Thành (kiểm hàng về, tiền hoàn) |
| D4.1 | Sổ tiền và lãi theo đơn | 30% | #27, #29 | Sổ dòng ước tính / thực tế, dòng điều chỉnh; lãi theo đơn; cảnh báo thuế; xuất chứng từ kiểu MISA; dự báo dòng tiền | Thành |
| D4.2 | Trạng thái thanh toán của đơn | 10% | #23, #27 | `none → pending → settled / mismatch → resolved`, tách khỏi trạng thái cổng | Thành |
| D4.3 | Đối soát | 35% | #30 | Việc nền kéo theo mốc; Admin chốt lệch, CEO duyệt; khớp rút tiền với sao kê | Thành |
| D4.4 | Phiên bản cấu hình phí, thuế, ngưỡng lệch | 0% | chưa có, cần issue mới | Toàn bộ | Thành |
| E | Nền tảng dùng chung | 35% | #8, #10, #33, #38 | Bảng chuyển trạng thái dùng chung; quy tắc người thứ hai; việc nền kéo đơn, đẩy listing, kéo quyết toán; nhắc việc theo hạn | Thành |

So với bản 24/10/2026:
- **Vào MVP:** mua hàng (#35, UC-PU-*), phiếu trả NCC, yêu cầu trả, phiên bản cấu hình phí và thuế.
- **Đổi mô hình:** đơn một enum và lô nhặt (#24, #25) thay bằng đơn 4 trạng thái kèm kiện; trừ tồn theo kiện lúc bàn giao, không theo đơn.
- **Không có trong danh sách chức năng, chờ Thành chốt:** cổng thanh toán (#23, #27, đã chạy), báo cáo (#29), trợ lý AI (#31, #32), hộp thư (#34), đơn tay của Sale (UC-SF-01, 02). Trợ lý AI và liên kết thanh toán nằm trong năm tính năng GVHD nêu ngày 15/10/2026.
- **Use case (`docs/14`) chưa khớp:** danh sách UC và đặc tả viết theo mô hình cũ, cần soát lại theo các nhóm A–E.
- **Issue cần tạo:** B4, D3, D4.4; việc E (bảng chuyển trạng thái dùng chung, người thứ hai, nhắc việc) nên tách riêng khỏi #8, #10.

**Quyền của Admin (chốt 24/10/2026).** UC-PI-05 bước 4 chỉ cho gán vai trò nằm trong quyền người gán, nên Admin giữ đủ quyền của Sale (tạo, xác nhận đơn, gửi mã QR, trả lời hộp thư) để tạo được tài khoản Sale. Admin vẫn không có quyền kho, mua hàng, tài chính, giá vốn (QT-08). QT-23 giữ nghĩa: Sale là người xác nhận đơn hằng ngày; Admin làm được khi cần.

## 2. Cách tổ chức trên GitHub

- **Bảng:** GitHub Project của org `DA-EC-System`, dùng lại project #1 đang trống, đổi tên **"Commerio — Implement"**.
- **Trường của bảng:**
  - `Status`: Backlog, Todo, In progress, In review, Done
  - `Phase`: P1 … P6, Sau
  - `Area`: BE, FE, BE+FE, Infra
  - `Size`: S (≤1 ngày), M (2–3 ngày), L (≤1 tuần; lớn hơn thì tách)
  - `Sprint`: iteration 2 tuần
- **View:** Board theo Status; Table nhóm theo Phase; Board theo người được giao.
- **Issue ở đâu:** issue một lát cắt dọc (BE + FE) đặt ở `commerio-backend`, phần FE ghi thành checklist trong issue; PR bên `FE` ghi `Part of DA-EC-System/commerio-backend#<số>`. Issue chỉ có FE thì đặt ở `FE`.
- **Mỗi issue có:** mục tiêu, UC liên quan, bảng ERD liên quan, Definition of Done (API + test + màn hình nếu có).

## 3. Danh sách issue

Gộp lại 16/10/2026: mỗi issue khoảng 3–5 ngày làm, gộp các việc nhỏ cùng tính năng, việc lớn (L) để riêng, không gộp việc của hai người. Một issue có thể có nhiều PR: PR giữa chừng ghi `Part of #x`, PR cuối ghi `Closes #x`. Số dưới đây là số issue trên GitHub.

### Backend (`commerio-backend`, 24 issue)

| Issue | Nội dung | Phase | Size | Giao | Phụ thuộc |
|---|---|---|---|---|---|
| #4 | Schema nền tảng, đăng ký công ty, đăng nhập (UC-PI-01, 03) | P1 | L | Thành | — |
| #8 | Phân quyền: vai trò tuỳ biến, middleware RBAC, RLS (UC-PI-06). PR1: `authorize` + helper công ty; PR2: API vai trò | P1 | L | Thành | 4 |
| #37 | Staging: build image, đẩy GHCR, deploy nhánh develop, dữ liệu demo | P1 | M | Thành | 4 |
| #7 | Đăng nhập Google, quản lý nhân viên, mời bằng link, xác thực hai lớp (UC-PI-03, 05, 09). Sửa 21/10/2026: vượt cỡ L nhưng không tách issue, chia PR theo phần [A] Google, [B] nhân viên, [C] mời bằng link, [D] 2FA; [D] cắt được | P1 | XL | Khang | 4, 8 PR1, 38 |
| #10 | Bật phân hệ, khoá công ty, nhật ký thao tác (UC-PI-02, 07, 08) | P1 | L | Khang | 8 PR1 |
| #12 | Schema sản phẩm, giá, kho; danh mục, sản phẩm, biến thể, SKU (UC-CP-01, 02). PR1: migration catalog, pricing, inventory (Khang duyệt bảng pricing); PR2: API | P2 | L | Thành | 4, 8 |
| #16 | Tồn kho, phiếu nhập/xuất (kể cả phiếu nhập hàng hoàn, `receiveReturn`), giá vốn, ngưỡng tồn (UC-IN-01..03) | P2 | L | Thành | 8, 12, 38 |
| #38 | Outbox và Kafka: relay trong worker, consumer chống trùng | P2 | M | Thành | 4 |
| #14 | Ảnh sản phẩm và bảng giá (UC-CP-03) | P2 | L | Khang | 12 PR1 |
| #17 | Sàn giả lập theo API TikTok Shop, dựng bằng WireMock (schema channel đã có ở PR chuẩn bị, D14) | P3 | L | Bình | 4 |
| #19 | Kết nối gian hàng, ghép SKU, đẩy sản phẩm và giá (UC-CH-01, 02) | P3 | L | Khang | 8, 12, 14, 17 |
| #21 | Kéo đơn từ sàn và đẩy tồn lên sàn (UC-SF-03) | P3 | L | Khang | 16, 19, 24, 38 |
| #23 | Schema thanh toán và tài chính, cấu hình cổng (PR1); mã QR/link 4 cổng sandbox (PR2) (UC-PF-01) | P4 | L | Thành | 8; PR2 cần 24 |
| #27 | Webhook thanh toán, phiếu thu, hoá đơn, COD, hoàn tiền (UC-PF-02..05) | P4 | L | Thành | 23; với 25 qua hợp đồng giữa module (`Documents/21` mục 11) |
| #24 | Hồ sơ khách, tạo đơn tay, giữ hàng (UC-SF-01, 02, 04); schema sales đã có ở PR chuẩn bị (D14), gọi các hàm ranh giới sales của Thành (D15) | P4 | L | Khang | 16 |
| #25 | Duyệt đơn theo State Machine, lô nhặt/đóng gói, xuất kho, gọi `inventory.receiveReturn` khi hoàn (UC-SF-06..09) | P4 | L | Khang | 24 |
| #29 | Bảng tổng quan CEO, doanh thu và lãi theo kênh (UC-RP-01, 02) | P5 | L | Thành | 25, 27 |
| #30 | Đối soát tiền sàn, gắn nhãn hoàn tiền (UC-PF-09); tự thêm API tài chính vào sàn giả lập | P5 | M | Thành | 21, 27 |
| #31 | Trợ lý AI hỏi số liệu theo quyền (UC-AI-01) | P6 | L | Khang | 29 |
| #32 | Tài liệu nội bộ cho trợ lý, pgvector (UC-AI-02) | P6 | M | Khang | 31 |
| #33 | Thông báo thời gian thực qua SSE (UC-NO-01) | Sau | M | Thành | 8, 38 |
| #36 | Kubernetes manifest, dashboard Prometheus + Grafana | Sau | M | Thành | 37, 38 |
| #34 | Hộp thư chung, tạo đơn từ hội thoại (UC-IB-*) | Sau | L | Khang | 23, 24 |
| #35 | Mua hàng: nhà cung cấp, đơn mua, duyệt, nhận hàng (UC-PU-*); vào MVP 26/10/2026 (A1, A2 ở mục 1b) | MVP | L | Khang | 16 |

**Sắp lại phụ thuộc (18/10/2026)** để Thành và Khang không chờ nhau, sau khi soát P0–P2 cả 11 issue của Thành:
- Issue lớn mà người khác đang chờ thì tách PR, giao phần người khác cần trước: #8 PR1 (`authorize`, helper đặt công ty cho giao dịch) cho #7, #10; #12 PR1 (migration) cho #14; #23 PR1 (schema thanh toán) không cần đơn hàng.
- ~~Schema `sales` thuộc #24~~ Đổi cùng ngày (D14): **PR chuẩn bị của Thành tạo toàn bộ schema còn lại theo ERD** (sales, fulfillment, channel, payment, finance, report, catalog, pricing, inventory, outbox), #17 và #24 bỏ phần schema. Thành viết các hàm ranh giới sales mà payment, finance cần (D15). Nhờ vậy việc của Thành không chờ code của Khang; thứ tự song song ở `Documents/23`. Khang làm #17 trước trong Sprint 1 vì chỉ cần #4.
- Hai module gọi nhau thì chốt chữ ký hàm export qua `index.ts` trước khi code (`Documents/21` mục 11), mỗi bên code theo chữ ký đó.
- UC-IN-03 (nhập hàng hoàn) về #16; API tài chính của sàn giả lập do #30 tự thêm.

Đã xong ngoài danh sách: Swagger (PR #40), đổi module `auth` thành `identity` (PR #39).

## 3b. FE (Khoa) và QA (Bình), repo `FE`, 18 issue

| Issue | Nội dung | Phase | Backend |
|---|---|---|---|
| FE#1 | Khung Admin, đăng nhập, route theo quyền | P1 | — |
| FE#2 | Màn hình đăng ký công ty và đăng nhập | P1 | #4, #7 |
| FE#3 | Nhân viên, vai trò, cài đặt công ty, nhật ký | P1 | #7, #8, #10 |
| FE#5 | Sản phẩm: danh mục, thuộc tính, biến thể, ảnh | P2 | #12, #14 |
| FE#6 | Bảng giá và kho | P2 | #14, #16 |
| FE#8 | Gian hàng và ghép SKU | P3 | #19 |
| FE#9 | Khách hàng, tạo đơn, mã thanh toán | P4 | #23, #24 |
| FE#10 | Duyệt đơn, lô nhặt, xuất kho | P4 | #25 |
| FE#12 | Tài chính: hoá đơn, phiếu thu/chi, COD, hoàn tiền | P4 | #27 |
| FE#13 | Bảng tổng quan doanh số, đối soát | P5 | #29, #30 |
| FE#14 | Trợ lý AI: khung chat, tài liệu | P6 | #31, #32 |
| FE#15 | Thông báo và hộp thư chung | Sau | #33, #34 |
| FE#17 | Mua hàng | Sau | #35 |
| FE#18–21 | QA P1, P2, P3, P4: acceptance criteria, E2E Cypress, nghiệm thu (Bình) | P1–P4 | các issue của phase |
| FE#22 | QA P5 và P6 (Bình) | P5 | #29–#32 |

Việc QA thêm cho Bình (tạo 22/10/2026):

| Issue | Nội dung | Phase |
|---|---|---|
| FE#52 | Quy trình QA/QC, kế hoạch kiểm thử, template báo lỗi, nhãn mức độ | P1 |
| FE#53 | Chạy Cypress trong CI cho mỗi PR | Sau |
| #89 | Kiểm thử API hộp đen trên staging, ma trận phân quyền, cô lập công ty | P4 |
| #90 | Đo tiêu chí thành công trên staging, số liệu cho Report#50, #51 | Sau |
| #91 | Bộ câu hỏi mẫu nghiệm thu trợ lý AI | P6 |
| #92 | Bộ sinh dữ liệu giả cho thực nghiệm và E2E | Sau |

## 3c. Biểu đồ (repo `Report`, 10 issue)

Gộp 31 task của `docs/18` thành 10 issue, nhãn `biểu đồ`: Thành Report#33–#36, Khang #37, Bình #38, Khoa #39–#42 (#38 và #39 chuyển từ Khang 22/10/2026). Ba issue soát ERD + DFD (#33, #34, #37, #40) ở Sprint 1. Bảng chi tiết ở `docs/18` mục 3.

Tổng: Thành 12 issue code + 4 biểu đồ, Khang 11 + 1, Khoa 13 + 4, Bình 12 issue (FE#18–22, FE#52, FE#53, #17, #89–#92) + 1 biểu đồ + Report#50.

## 4. Database dùng chung trong lúc phát triển

`Documents/erd/supabase-core.sql` và `supabase-mo-rong.sql` tạo toàn bộ 67 bảng từ ERD, chỉ dùng để xem dữ liệu. Database của backend (máy dev và staging) đi bằng migration drizzle (#4, #12, #17, #23); không chạy script này lên database đó, vì drizzle sẽ báo bảng đã tồn tại.
