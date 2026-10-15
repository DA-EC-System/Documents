# Kế hoạch implement và bảng công việc

> Nguồn: nhận xét của GVHD trong nhóm chat (15/10/2026: "tính năng liệt kê sản phẩm; mua bán cơ bản, liên kết thanh toán; quản lý doanh số; tích hợp chatbot AI; bảo mật"), trả lời của Khoa ("tạo được công ty → tích hợp được nhiều sàn trên 1 công ty → rồi triển khai tiếp"), `docs/14` (phân công gói), `docs/17` (kiến trúc), `docs/19` (ERD), repo `commerio-backend` (khung 19 module, drizzle) và `FE` (Vite + React + MUI, `PLAN.md`). Soạn 15/10/2026.

## 1. Thứ tự làm

Theo đúng thứ tự Khoa đề xuất, mỗi giai đoạn gắn với một tính năng GVHD nêu.

| Giai đoạn | Mục tiêu | Tính năng GVHD | Người chính |
|---|---|---|---|
| **P1** Công ty và tài khoản | Đăng ký công ty, đăng nhập, phân quyền, cô lập dữ liệu công ty | Bảo mật | Thành, Khang, Khoa (FE) |
| **P2** Sản phẩm và kho | Danh mục, biến thể, SKU, giá, tồn, phiếu nhập/xuất | Liệt kê sản phẩm | Khoa |
| **P3** Kết nối sàn | Một công ty kết nối nhiều gian hàng (sàn giả lập trước), kéo đơn, đẩy tồn | (bước 2 của Khoa) | Khang |
| **P4** Bán hàng và thanh toán | Đơn tay, đơn sàn, duyệt đơn, mã QR/link 4 cổng sandbox, phiếu thu, hoá đơn | Mua bán cơ bản, liên kết thanh toán | Khoa, Khang |
| **P5** Doanh số | Bảng tổng quan, doanh thu và lãi theo kênh, đối soát tiền sàn | Quản lý doanh số | Thành, Khang |
| **P6** Trợ lý AI | Hỏi số liệu theo quyền, hỏi tài liệu nội bộ | Chatbot AI | Thành |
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
| 1 | Drizzle schema + migration nhóm nền tảng (platform, auth, staff, access, audit, files) theo `docs/19` | backend | P1 | BE | M | Thành | — |
| 2 | Đăng ký công ty, người đăng ký là CEO, chọn phân hệ (UC-PI-01) | backend | P1 | BE+FE | M | Thành | 1 |
| 3 | Đăng nhập mật khẩu, JWT + refresh token, chọn công ty (UC-PI-03) | backend | P1 | BE+FE | M | Thành | 1 |
| 4 | Đăng nhập Google OAuth2 | backend | P1 | BE+FE | S | Khang | 3 |
| 5 | Middleware phân quyền, vai trò tuỳ biến, RLS theo `company_id` (UC-PI-06) | backend | P1 | BE+FE | L | Thành | 3 |
| 6 | Mời nhân viên, khoá tài khoản theo công ty (UC-PI-05) | backend | P1 | BE+FE | M | Khang | 5 |
| 7 | Bật phân hệ tuỳ chọn; quản trị nền tảng khoá công ty (UC-PI-02, UC-PI-08) | backend | P1 | BE+FE | M | Khang | 5 |
| 8 | Nhật ký thao tác (UC-PI-07) | backend | P1 | BE+FE | S | Khang | 5 |
| 9 | Khung Admin: layout, login, route theo quyền (theo `FE/PLAN.md`) | FE | P1 | FE | M | Khoa | — |
| 9b | Màn hình đăng ký công ty và đăng nhập (FE#2) | FE | P1 | FE | M | Khoa | 2, 3, 9 |
| 10 | Drizzle schema + migration catalog, pricing, inventory | backend | P2 | BE | M | Khoa | 1 |
| 11 | Danh mục, thuộc tính, sản phẩm, biến thể, SKU tự sinh (UC-CP-01, UC-CP-02) | backend | P2 | BE+FE | L | Khoa | 5, 10 |
| 12 | Ảnh sản phẩm qua module files (presigned URL) | backend | P2 | BE+FE | S | Khoa | 11 |
| 13 | Bảng giá chuẩn và giá theo gian hàng (UC-CP-03) | backend | P2 | BE+FE | M | Khoa | 11 |
| 14 | Tồn kho, phiếu nhập/xuất, giá vốn bình quân, ngưỡng tồn (UC-IN-01..03) | backend | P2 | BE+FE | L | Khoa | 11 |
| 15 | Drizzle schema + migration channel | backend | P3 | BE | S | Khang | 1 |
| 16 | Sàn giả lập theo định dạng API TikTok Shop (OAuth, đơn, tồn, webhook) | backend | P3 | BE | L | Khang | — |
| 17 | Kết nối gian hàng qua OAuth, nhiều gian hàng mỗi công ty (UC-CH-01) | backend | P3 | BE+FE | M | Khang | 5, 15, 16 |
| 18 | Ghép SKU, đẩy sản phẩm và giá lên sàn (UC-CH-02) | backend | P3 | BE+FE | M | Khang | 11, 13, 17 |
| 19 | Kéo đơn từ sàn: webhook, tác vụ vét bù, chống trùng (UC-SF-03) | backend | P3 | BE | M | Khang | 17, 22 |
| 20 | Đẩy tồn lên sàn khi tồn đổi (worker, outbox, Kafka) | backend | P3 | BE | M | Khang | 14, 18 |
| 21 | Drizzle schema + migration sales, fulfillment, payment, finance | backend | P4 | BE | M | Khoa | 1 |
| 22 | Hồ sơ khách, tạo đơn tay, giữ hàng khi xác nhận (UC-SF-01, 02, 04) | backend | P4 | BE+FE | L | Khoa | 14, 21 |
| 23 | Duyệt đơn theo State Machine, nhặt/đóng gói theo lô, xuất kho (UC-SF-06..09) | backend | P4 | BE+FE | L | Khoa | 22 |
| 24 | Tạo mã QR/link VNPay, MoMo, ZaloPay, VietQR trên sandbox (UC-PF-01) | backend | P4 | BE+FE | L | Khang | 22 |
| 25 | Webhook thanh toán, phiếu thu, chống trùng giao dịch (UC-PF-02) | backend | P4 | BE | M | Khang | 24 |
| 26 | Hoá đơn tự sinh khi xuất kho; COD; phiếu chi, hoàn tiền (UC-PF-03..05) | backend | P4 | BE+FE | M | Khang | 23, 25 |
| 27 | Bảng tổng quan CEO, doanh thu và lãi theo kênh (UC-RP-01, 02) | backend | P5 | BE+FE | L | Thành | 23, 26 |
| 28 | Đối soát tiền sàn, gắn nhãn hoàn tiền (UC-PF-09) | backend | P5 | BE+FE | M | Khang | 19, 26 |
| 29 | Trợ lý AI hỏi số liệu theo quyền người hỏi (UC-AI-01) | backend | P6 | BE+FE | L | Thành | 27 |
| 30 | Tài liệu nội bộ cho trợ lý: tải lên, cắt đoạn, pgvector (UC-AI-02) | backend | P6 | BE+FE | M | Thành | 29 |
| 31 | Thông báo thời gian thực qua SSE (UC-NO-01) | backend | Sau | BE+FE | M | Thành | 5 |
| 32 | Hộp thư chung, tạo đơn từ hội thoại (UC-IB-*) | backend | Sau | BE+FE | L | Khang | 22, 24 |
| 33 | Mua hàng: nhà cung cấp, đơn mua, duyệt, nhận hàng (UC-PU-*) | backend | Sau | BE+FE | L | Khoa | 14 |
| 34 | Docker, K8s, Prometheus + Grafana | backend | Sau | Infra | M | Thành | — |

Số issue: Thành 9, Khoa 11, Khang 15. Sprint 1 (P1) chia đều: Thành 4 issue lõi (migration, đăng ký, đăng nhập, phân quyền + RLS), Khang 4 (Google, mời nhân viên, bật phân hệ, nhật ký), Khoa 2 màn hình FE (chia lại 15/10/2026).

## 4. Database dùng chung trong lúc phát triển

`report/assets/erd/supabase-core.sql` và `supabase-mo-rong.sql` tạo toàn bộ 67 bảng từ ERD, dùng để xem dữ liệu hoặc cho FE thử nhanh. Database của backend vẫn phải đi bằng migration drizzle (issue #1, #10, #15, #21), không chạy script này lên cùng database, vì drizzle sẽ báo bảng đã tồn tại.
