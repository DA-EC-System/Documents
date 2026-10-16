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

| # | Issue | Repo | Phase | Area | Size | Giao | Phụ thuộc |
|---|---|---|---|---|---|---|---|
| 1 | Drizzle schema + migration nhóm nền tảng (platform, identity, staff, access, audit, files) theo `docs/19` | backend | P1 | BE | M | Thành | — |
| 2 | Đăng ký công ty, người đăng ký là CEO, chọn phân hệ (UC-PI-01) | backend | P1 | BE | M | Thành | 1 |
| 3 | Đăng nhập mật khẩu, JWT + refresh token, chọn công ty (UC-PI-03) | backend | P1 | BE | M | Thành | 1 |
| 4 | Đăng nhập Google OAuth2 | backend | P1 | BE | S | Khang | 3 |
| 5 | Middleware phân quyền, vai trò tuỳ biến, RLS theo `company_id` (UC-PI-06) | backend | P1 | BE | L | Thành | 3 |
| 6 | Mời nhân viên, khoá tài khoản theo công ty (UC-PI-05) | backend | P1 | BE | M | Khang | 5 |
| 7 | Bật phân hệ tuỳ chọn; quản trị nền tảng khoá công ty (UC-PI-02, UC-PI-08) | backend | P1 | BE | M | Khang | 5 |
| 8 | Nhật ký thao tác (UC-PI-07) | backend | P1 | BE | S | Khang | 5 |
| 9 | Khung Admin: layout, login, route theo quyền (theo `FE/PLAN.md`) | FE | P1 | FE | M | Khoa | — |
| 9b | Màn hình đăng ký công ty và đăng nhập (FE#2) | FE | P1 | FE | M | Khoa | 2, 3, 9 |
| 10 | Drizzle schema + migration catalog, pricing, inventory | backend | P2 | BE | M | Thành | 1 |
| 11 | Danh mục, thuộc tính, sản phẩm, biến thể, SKU tự sinh (UC-CP-01, UC-CP-02) | backend | P2 | BE | L | Thành | 5, 10 |
| 12 | Ảnh sản phẩm qua module files (presigned URL) | backend | P2 | BE | S | Khang | 11 |
| 13 | Bảng giá chuẩn và giá theo gian hàng (UC-CP-03) | backend | P2 | BE | M | Khang | 11 |
| 14 | Tồn kho, phiếu nhập/xuất, giá vốn bình quân, ngưỡng tồn (UC-IN-01..03) | backend | P2 | BE | L | Thành | 11 |
| 15 | Drizzle schema + migration channel | backend | P3 | BE | S | Khang | 1 |
| 16 | Sàn giả lập theo định dạng API TikTok Shop (OAuth, đơn, tồn, webhook) | backend | P3 | BE | L | Khang | — |
| 17 | Kết nối gian hàng qua OAuth, nhiều gian hàng mỗi công ty (UC-CH-01) | backend | P3 | BE | M | Khang | 5, 15, 16 |
| 18 | Ghép SKU, đẩy sản phẩm và giá lên sàn (UC-CH-02) | backend | P3 | BE | M | Khang | 11, 13, 17 |
| 19 | Kéo đơn từ sàn: webhook, tác vụ vét bù, chống trùng (UC-SF-03) | backend | P3 | BE | M | Khang | 17, 22, 36 |
| 20 | Đẩy tồn lên sàn khi tồn đổi (worker, outbox, Kafka) | backend | P3 | BE | M | Khang | 14, 18, 36 |
| 21 | Drizzle schema + migration sales, fulfillment, payment, finance | backend | P4 | BE | M | Thành | 1 |
| 22 | Hồ sơ khách, tạo đơn tay, giữ hàng khi xác nhận (UC-SF-01, 02, 04) | backend | P4 | BE | L | Khang | 14, 21 |
| 23 | Duyệt đơn theo State Machine, nhặt/đóng gói theo lô, xuất kho (UC-SF-06..09) | backend | P4 | BE | L | Khang | 22 |
| 24 | Tạo mã QR/link VNPay, MoMo, ZaloPay, VietQR trên sandbox (UC-PF-01) | backend | P4 | BE | L | Thành | 22 |
| 25 | Webhook thanh toán, phiếu thu, chống trùng giao dịch (UC-PF-02) | backend | P4 | BE | M | Thành | 24 |
| 26 | Hoá đơn tự sinh khi xuất kho; COD; phiếu chi, hoàn tiền (UC-PF-03..05) | backend | P4 | BE | M | Thành | 23, 25 |
| 27 | Bảng tổng quan CEO, doanh thu và lãi theo kênh (UC-RP-01, 02) | backend | P5 | BE | L | Thành | 23, 26 |
| 28 | Đối soát tiền sàn, gắn nhãn hoàn tiền (UC-PF-09) | backend | P5 | BE | M | Thành | 19, 26 |
| 29 | Trợ lý AI hỏi số liệu theo quyền người hỏi (UC-AI-01) | backend | P6 | BE | L | Khang | 27 |
| 30 | Tài liệu nội bộ cho trợ lý: tải lên, cắt đoạn, pgvector (UC-AI-02) | backend | P6 | BE | M | Khang | 29 |
| 31 | Thông báo thời gian thực qua SSE (UC-NO-01) | backend | Sau | BE | M | Thành | 5 |
| 32 | Hộp thư chung, tạo đơn từ hội thoại (UC-IB-*) | backend | Sau | BE | L | Khang | 22, 24 |
| 33 | Mua hàng: nhà cung cấp, đơn mua, duyệt, nhận hàng (UC-PU-*) | backend | Sau | BE | L | Khang | 14 |
| 34 | Kubernetes manifest, dashboard Prometheus + Grafana (compose, Dockerfile, CI đã có) | backend | Sau | Infra | M | Thành | 35, 36 |
| 35 | Staging: CI build image, đẩy GHCR, deploy nhánh develop, dữ liệu demo (#37) | backend | P1 | Infra | M | Thành | 1, 3 |
| 36 | Outbox và Kafka: relay trong worker, consumer chống trùng (#38) | backend | P2 | Infra | M | Thành | 1 |


## 3b. Issue FE và QA (Khoa, repo `FE`)

| Issue | Nội dung | Phase | Backend |
|---|---|---|---|
| FE#1 | Khung Admin, đăng nhập, route theo quyền | P1 | — |
| FE#2 | Màn hình đăng ký công ty và đăng nhập | P1 | #5, #6, #7 |
| FE#3 | Quản lý nhân viên và vai trò | P1 | #8, #9 |
| FE#4 | Cài đặt công ty và nhật ký thao tác | P1 | #10, #11 |
| FE#5 | Sản phẩm: danh mục, thuộc tính, biến thể, ảnh | P2 | #13, #14 |
| FE#6 | Bảng giá | P2 | #15 |
| FE#7 | Kho: tồn, phiếu nhập/xuất, ngưỡng | P2 | #16 |
| FE#8 | Gian hàng và ghép SKU | P3 | #19, #20 |
| FE#9 | Khách hàng và tạo đơn | P4 | #24 |
| FE#10 | Duyệt đơn, lô nhặt, xuất kho | P4 | #25 |
| FE#11 | Thanh toán: mã QR/link, cấu hình cổng | P4 | #26 |
| FE#12 | Tài chính: hoá đơn, phiếu thu/chi, COD, hoàn tiền | P4 | #27, #28 |
| FE#13 | Bảng tổng quan doanh số, đối soát | P5 | #29, #30 |
| FE#14 | Trợ lý AI: khung chat, tài liệu | P6 | #31, #32 |
| FE#15–17 | Thông báo, hộp thư, mua hàng | Sau | #33, #34, #35 |
| FE#18–23 | QA mỗi phase P1–P6: acceptance criteria, E2E Cypress, nghiệm thu | P1–P6 | các issue của phase |

Số hiệu backend ở bảng này là số issue trên GitHub (`commerio-backend#…`); cột "#" ở mục 3 là số thứ tự trong kế hoạch.

Tổng (điểm S=1, M=2, L=3): Thành 17 issue / 39 điểm, Khang 18 issue / 38 điểm, Khoa 23 issue FE và QA. P1: Thành 5, Khang 4, Khoa 5.

Chia lại 15/10/2026: Thành làm trưởng nhóm, thanh toán và DevOps, nhận phần nặng hơn một chút. Theo phase: P1 Thành 11 / Khang 6 điểm; P2–P3 song song Thành 10 / Khang 15; P4 Thành 9 (schema, thanh toán, tài chính) / Khang 6 (đơn, duyệt đơn); P5 Thành 5; P6 Khang 5; Sau Thành 4 / Khang 6.

## 4. Database dùng chung trong lúc phát triển

`report/assets/erd/supabase-core.sql` và `supabase-mo-rong.sql` tạo toàn bộ 67 bảng từ ERD, dùng để xem dữ liệu hoặc cho FE thử nhanh. Database của backend vẫn phải đi bằng migration drizzle (issue #1, #10, #15, #21), không chạy script này lên cùng database, vì drizzle sẽ báo bảng đã tồn tại.
