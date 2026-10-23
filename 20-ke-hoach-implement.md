# Kế hoạch implement và bảng công việc

> Nguồn: nhận xét của GVHD trong nhóm chat (15/10/2026: "tính năng liệt kê sản phẩm; mua bán cơ bản, liên kết thanh toán; quản lý doanh số; tích hợp chatbot AI; bảo mật"), trả lời của Khoa ("tạo được công ty → tích hợp được nhiều sàn trên 1 công ty → rồi triển khai tiếp"), `docs/14` (phân công gói), `docs/17` (kiến trúc), `docs/19` (ERD), repo `commerio-backend` (khung 19 module, drizzle) và `FE` (Vite + React + MUI, `PLAN.md`). Soạn 15/10/2026.

## 0. Vai trò (chốt 15/10/2026)

| Người | Vai trò |
|---|---|
| **Thành** | Trưởng nhóm kỹ thuật (kiến trúc, review PR, chia việc, làm việc với GVHD); **thanh toán và tài chính** (4 cổng sandbox, webhook, phiếu thu/chi, hoá đơn, COD, hoàn tiền, đối soát, báo cáo doanh số); **DevOps** (CI/CD, staging, outbox + Kafka, K8s, giám sát); backend nền tảng (đăng ký, đăng nhập, phân quyền, RLS), sản phẩm, kho, thông báo |
| **Khang** | Backend: một phần P1 (Google, nhân viên, phân hệ, nhật ký); ảnh sản phẩm, bảng giá; kết nối sàn (P3); đơn hàng và duyệt đơn; trợ lý AI; hộp thư, mua hàng |
| **Khoa** | Frontend toàn bộ (repo `FE`); QA: viết acceptance criteria, E2E Cypress, nghiệm thu mỗi phase |

Issue backend chỉ còn phần BE; phần màn hình tách thành issue riêng ở repo `FE` (mục 3b).

## 1. Thứ tự làm

Theo đúng thứ tự Khoa đề xuất, mỗi giai đoạn gắn với một tính năng GVHD nêu.

| Giai đoạn | Mục tiêu | Tính năng GVHD | Người chính |
|---|---|---|---|
| **P1** Công ty và tài khoản | Đăng ký công ty, đăng nhập, phân quyền, cô lập dữ liệu công ty | Bảo mật | Thành, Khang, Khoa (FE) |
| **P2** Sản phẩm và kho | Danh mục, biến thể, SKU, giá, tồn, phiếu nhập/xuất | Liệt kê sản phẩm | Thành (BE), Khoa (FE) |
| **P3** Kết nối sàn | Một công ty kết nối nhiều gian hàng (sàn giả lập trước), kéo đơn, đẩy tồn | (bước 2 của Khoa) | Khang |
| **P4** Bán hàng và thanh toán | Đơn tay, đơn sàn, duyệt đơn, mã QR/link 4 cổng sandbox, phiếu thu, hoá đơn | Mua bán cơ bản, liên kết thanh toán | Khang (đơn, duyệt đơn), Thành (thanh toán, tài chính), Khoa (FE) |
| **P5** Doanh số | Bảng tổng quan, doanh thu và lãi theo kênh, đối soát tiền sàn | Quản lý doanh số | Thành |
| **P6** Trợ lý AI | Hỏi số liệu theo quyền, hỏi tài liệu nội bộ | Chatbot AI | Khang (BE), Khoa (FE) |
| **Sau** | Hộp thư chung, mua hàng, thông báo, vận hành | — | cả nhóm |

P2 và P3 chạy song song sau khi P1 có đăng nhập và RLS (issue #3, #5).

## 1b. MVP (chốt 24/10/2026)

MVP là một vòng bán hàng chạy trọn trên staging, cộng kết nối sàn: tạo công ty, tạo nhân viên, thêm sản phẩm, nhập kho, kết nối gian hàng (sàn giả lập trước), nhận đơn tạo tay và đơn từ sàn, khách trả qua mã QR, hệ thống lập phiếu thu, xuất kho kèm hoá đơn. Gồm 20 trên 53 use case (`docs/14`). Bản mẫu giao diện: `https://116-118-6-7.sslip.io/mock_test/` (repo `Test_UI`).

| Bước | Use case | Issue | Người |
|---|---|---|---|
| Công ty, tài khoản | UC-PI-01 đăng ký công ty (chọn phân hệ tuỳ chọn lúc đăng ký), 03 đăng nhập, 04 đổi mật khẩu, 05 tài khoản nhân viên, 06 vai trò tuỳ biến | #4, #7, #8 | Thành, Khang |
| Sản phẩm | UC-CP-01 danh mục, quy tắc SKU; 02 sản phẩm, biến thể; 04 tra cứu | #12 | Thành |
| Kho | UC-IN-01 xem tồn (gồm phiếu nhập, phiếu xuất) | #16 | Thành |
| Kết nối sàn | UC-CH-01 kết nối gian hàng, 02 ghép SKU và đẩy sản phẩm, giá; 03 xem đơn theo kênh; UC-SF-03 nhận đơn từ sàn | #17, #19, #21 | Khang |
| Bán hàng | UC-SF-01 tạo đơn tay, 04 xác nhận đơn, 08 xuất kho, 10 theo dõi đơn | #24, #25 | Khang |
| Thanh toán | UC-PF-01 tạo mã QR, 02 khách trả tiền, 03 nhận kết quả (tự lập phiếu thu) | #23, #27 | Thành |

- UC-CH-03 chưa có issue riêng; làm cùng #21 vì chỉ là lọc đơn theo kênh nguồn.
- UC-SF-03 vào MVP cùng nhóm CH: kết nối gian hàng mà không nhận được đơn thì chưa dùng được.
- #24 chỉ cần phần UC-SF-01, 04 cho MVP; UC-SF-02 (hồ sơ khách) làm sau. #25 chỉ cần UC-SF-08 và chuyển trạng thái tới Đã xuất kho; lô nhặt hàng, cập nhật giao, huỷ đơn làm sau.
- Để sau MVP: UC-PI-02, 07, 08 (#10); UC-CP-03 bảng giá theo kênh (sàn dùng giá chuẩn); UC-IN-02, 03; UC-SF-02, 05, 06, 07, 09; UC-PF-04 tới 11; các gói NO, RP, AI, PU, IB.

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
| #17 | Sàn giả lập theo API TikTok Shop (schema channel đã có ở PR chuẩn bị, D14) | P3 | L | Khang | 4 |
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
| #35 | Mua hàng: nhà cung cấp, đơn mua, duyệt, nhận hàng (UC-PU-*) | Sau | L | Khang | 16 |

**Sắp lại phụ thuộc (18/10/2026)** để Thành và Khang không chờ nhau, sau khi soát P0–P2 cả 11 issue của Thành:
- Issue lớn mà người khác đang chờ thì tách PR, giao phần người khác cần trước: #8 PR1 (`authorize`, helper đặt công ty cho giao dịch) cho #7, #10; #12 PR1 (migration) cho #14; #23 PR1 (schema thanh toán) không cần đơn hàng.
- ~~Schema `sales` thuộc #24~~ Đổi cùng ngày (D14): **PR chuẩn bị của Thành tạo toàn bộ schema còn lại theo ERD** (sales, fulfillment, channel, payment, finance, report, catalog, pricing, inventory, outbox), #17 và #24 bỏ phần schema. Thành viết các hàm ranh giới sales mà payment, finance cần (D15). Nhờ vậy việc của Thành không chờ code của Khang; thứ tự song song ở `Documents/23`. Khang làm #17 trước trong Sprint 1 vì chỉ cần #4.
- Hai module gọi nhau thì chốt chữ ký hàm export qua `index.ts` trước khi code (`Documents/21` mục 11), mỗi bên code theo chữ ký đó.
- UC-IN-03 (nhập hàng hoàn) về #16; API tài chính của sàn giả lập do #30 tự thêm.

Đã xong ngoài danh sách: Swagger (PR #40), đổi module `auth` thành `identity` (PR #39).

## 3b. FE và QA (Khoa, repo `FE`, 18 issue)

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
| FE#18–21 | QA P1, P2, P3, P4: acceptance criteria, E2E Cypress, nghiệm thu | P1–P4 | các issue của phase |
| FE#22 | QA P5 và P6 | P5 | #29–#32 |

## 3c. Biểu đồ (repo `Report`, 10 issue)

Gộp 31 task của `docs/18` thành 10 issue, nhãn `biểu đồ`: Thành Report#33–#36, Khang #37–#39, Khoa #40–#42. Ba issue soát ERD + DFD (#33, #34, #37, #40) ở Sprint 1. Bảng chi tiết ở `docs/18` mục 3.

Tổng: Thành 12 issue code + 4 biểu đồ, Khang 12 + 3, Khoa 18 + 3.

## 4. Database dùng chung trong lúc phát triển

`Documents/erd/supabase-core.sql` và `supabase-mo-rong.sql` tạo toàn bộ 67 bảng từ ERD, chỉ dùng để xem dữ liệu. Database của backend (máy dev và staging) đi bằng migration drizzle (#4, #12, #17, #23); không chạy script này lên database đó, vì drizzle sẽ báo bảng đã tồn tại.
