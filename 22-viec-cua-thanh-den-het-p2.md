# Việc của Thành tới hết P2

> Soạn 16/10/2026. Vai trò: trưởng nhóm, thanh toán, DevOps (`docs/20` mục 0). Sprint 2 tuần: Sprint 1 bắt đầu 19/10, P2 đóng cuối Sprint 3 (29/11). Issue và trạng thái thật nằm trên board "Commerio — Implement"; file này là checklist cá nhân, tick khi xong.

## Trước Sprint 1 (16–18/10)

- [x] Chốt hợp đồng API với FE: `Documents/21` (đường dẫn, lỗi, token, danh mục quyền, bộ ví dụ SKU)
- [x] Định dạng lỗi theo hợp đồng: commerio-backend#41
- [x] Gửi handoff cho Khoa: `Documents/handoff/2026-10-16-hop-dong-api-cho-khoa.md`
- [x] Merge commerio-backend#41 (16/10)
- [x] **Report#33 S1:** soát ERD `nen-tang`, chốt D2–D5, D25–D26 trong `docs/19` (phải xong trước #4)
- [x] Merge Report#31 (ERD) và #32 (Phần 3) (16/10)
- [x] Bật hai workflow của board: "Item added to project" (Status = Backlog), "Auto-close issue"

## Sprint 1 (19/10 – 1/11): P1 lõi

- [ ] Thứ Hai 19/10, họp sprint: chốt việc từng người; Khoa viết acceptance criteria P1 (FE#18)
- [ ] **#4 Schema nền tảng, đăng ký, đăng nhập** (ưu tiên cao nhất, Khang và Khoa đang chờ). Code xong 16–17/10, PR #43 (schema) và #44 (API) chờ Khang review, merge #43 trước
  - [x] Schema `platform`, `identity`, `staff`, `access`, `audit`, `files`; migration
  - [x] Seed danh mục quyền và 4 vai trò có sẵn theo `Documents/21` mục 8
  - [x] `/identity/register`, `login`, `refresh`, `logout`, `me`, `select-company`, `change-password`
  - [x] Access token JWT 15 phút trong body; refresh token trong cookie `HttpOnly`, lưu bản băm; mật khẩu băm argon2id
  - [x] Khai Swagger cho từng API; unit test và integration test
  - [ ] Khang review, merge #43 rồi #44 (19–20/10)
- [ ] **#8 Phân quyền và RLS** (đã soát P0–P2, bản soát trên máy Thành)
  - [ ] **PR1 (~23/10, Khang chờ cho #7, #10):** middleware `authenticate → authorize → validate`; helper đặt `app.company_id` mỗi giao dịch; bản ghi công ty khác trả 404
  - [ ] PR2: `/identity/permissions`, `/identity/roles` (chỉ cấp quyền mình đang có)
  - [ ] Test công ty A không đọc được dữ liệu công ty B
- [ ] **Report#34:** DFD mức 0, mức 1, mức 2 Thanh toán (trễ #4 thì dời sang Sprint 2)
- [ ] Review PR của Khang cho #7, #10 trong vòng 1 ngày

## Sprint 2 (2/11 – 15/11): staging, sản phẩm

- [ ] **#37 Staging**
  - [ ] Đăng ký Oracle Cloud, tạo máy ARM 2 OCPU, 12 GB
  - [x] Tạo project Supabase làm database staging (17/10, `commerio-staging`, Singapore, PostgreSQL 17, tắt Data API; đã chạy migration 0000–0003 bằng `npm run db:migrate:staging`, migration chưa merge: nếu review đổi migration thì xoá schema và chạy lại)
  - [ ] GitHub Actions build image arm64, đẩy GHCR, SSH deploy, nạp dữ liệu demo
  - [ ] Khoa nối FE vào staging (`VITE_USE_MOCKS=false`), kiểm luồng P1 chạy thật
- [ ] **#12 Schema sản phẩm, giá, kho; danh mục, thuộc tính, sản phẩm, biến thể, SKU**
  - [ ] **PR1 (~4/11, Khang chờ cho #14):** migration catalog, pricing, inventory theo ERD; gửi Khang duyệt bảng pricing trước khi merge
  - [ ] PR2: API theo `Documents/21` mục 5; test SKU theo mục 9
- [ ] **#38 Outbox và Kafka:** bảng outbox, relay trong worker, consumer chống trùng (Khang cần cho P3; làm trước #16). Chốt chữ ký `publishEvent` sớm ở `Documents/21` mục 11
- [ ] Cuối P1: demo cho GVHD trên staging; Khoa nghiệm thu FE#18

## Sprint 3 (16/11 – 29/11): kho, đóng P2

- [ ] **#16 Kho** theo `Documents/21` mục 7 (cần #12, #38)
  - [ ] Tồn theo biến thể: thực có, đang giữ, khả dụng
  - [ ] Phiếu nhập/xuất (kể cả xuất tay `kind: manual`), chỉ đổi tồn khi ghi sổ, khoá dòng tồn
  - [ ] Giá vốn bình quân; ngưỡng tồn; giá vốn chỉ trả cho người có `inventory.cost.view`
  - [ ] Tồn không âm (`CHECK` trong database)
  - [ ] Phiếu nhập hàng hoàn (UC-IN-03), export `inventory.receiveReturn()` cho #25 của Khang
- [ ] **#23 PR1:** schema thanh toán và tài chính, cấu hình khoá cổng (không cần đơn hàng); sửa lỗi ERD đã soát (bản soát trên máy Thành)
- [ ] Review PR #14 (ảnh, bảng giá) và PR P3 của Khang
- [ ] Cuối P2: Khoa nghiệm thu FE#19; demo sản phẩm → giá → kho trên staging

## Việc của Khang để không chờ Thành (18/10/2026)

| Sprint | Khang |
|---|---|
| 1 | Review #43/#44 ngay 19–20/10 · **#17** sàn giả lập (chỉ cần #4) · #7 sau khi #8 PR1 merge |
| 2 | #7 xong · #10 · #14 sau khi #12 PR1 merge |
| 3 | #19 · bắt đầu #24 (schema `sales` thuộc #24) khi #16 có API giữ hàng |
| 4+ | #21 · #24 · #25 (gọi `finance`, `inventory` qua hợp đồng ở `Documents/21` mục 11) |

## Việc trưởng nhóm, mỗi sprint

- [ ] Đầu sprint: chọn việc từ Backlog, gán Sprint, kéo sang Todo
- [ ] Giữa sprint: xem view "Sprint hiện tại", gỡ người đang kẹt
- [ ] Mọi PR backend qua `npm run check`, có khai Swagger, khớp `Documents/21`
- [ ] Việc chưa xong chuyển sprint sau, ghi lý do vào issue

- [ ] Chốt `Documents/21` mục 11 (hợp đồng giữa module) với Khang: các câu hỏi chặn của #38, lỗi ERD của #23, chữ ký hàm từng module

**Rủi ro:** #4 và #8 đều cỡ L và phải xong trong Sprint 1. Trễ thì phần P1 của Khang và việc nối API thật của Khoa trễ theo. Giữa Sprint 1 chưa xong #4 thì dời Report#34 sang Sprint 2.
