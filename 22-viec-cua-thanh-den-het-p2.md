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
- [ ] **#4 Schema nền tảng, đăng ký, đăng nhập** (ưu tiên cao nhất, Khang và Khoa đang chờ)
  - [ ] Schema `platform`, `identity`, `staff`, `access`, `audit`, `files`; migration
  - [ ] Seed danh mục quyền và 4 vai trò có sẵn theo `Documents/21` mục 8
  - [ ] `/identity/register`, `login`, `refresh`, `logout`, `me`, `select-company`, `change-password`
  - [ ] Access token JWT 15 phút trong body; refresh token trong cookie `HttpOnly`, lưu bản băm; mật khẩu băm argon2id
  - [ ] Khai Swagger cho từng API; unit test và integration test
- [ ] **#8 Phân quyền và RLS**
  - [ ] Middleware `authenticate → authorize → validate`
  - [ ] Đặt `app.company_id` mỗi giao dịch; bản ghi công ty khác trả 404
  - [ ] `/identity/permissions`, `/identity/roles` (chỉ cấp quyền mình đang có)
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
  - [ ] Theo `Documents/21` mục 5; test SKU theo mục 9
- [ ] **#38 Outbox và Kafka:** bảng outbox, relay trong worker, consumer chống trùng (Khang cần cho P3)
- [ ] Cuối P1: demo cho GVHD trên staging; Khoa nghiệm thu FE#18

## Sprint 3 (16/11 – 29/11): kho, đóng P2

- [ ] **#16 Kho** theo `Documents/21` mục 7
  - [ ] Tồn theo biến thể: thực có, đang giữ, khả dụng
  - [ ] Phiếu nhập/xuất (kể cả xuất tay `kind: manual`), chỉ đổi tồn khi ghi sổ, khoá dòng tồn
  - [ ] Giá vốn bình quân; ngưỡng tồn; giá vốn chỉ trả cho người có `inventory.cost.view`
  - [ ] Tồn không âm (`CHECK` trong database)
- [ ] Review PR #14 (ảnh, bảng giá) và PR P3 của Khang
- [ ] Cuối P2: Khoa nghiệm thu FE#19; demo sản phẩm → giá → kho trên staging

## Việc trưởng nhóm, mỗi sprint

- [ ] Đầu sprint: chọn việc từ Backlog, gán Sprint, kéo sang Todo
- [ ] Giữa sprint: xem view "Sprint hiện tại", gỡ người đang kẹt
- [ ] Mọi PR backend qua `npm run check`, có khai Swagger, khớp `Documents/21`
- [ ] Việc chưa xong chuyển sprint sau, ghi lý do vào issue

**Rủi ro:** #4 và #8 đều cỡ L và phải xong trong Sprint 1. Trễ thì phần P1 của Khang và việc nối API thật của Khoa trễ theo. Giữa Sprint 1 chưa xong #4 thì dời Report#34 sang Sprint 2.
