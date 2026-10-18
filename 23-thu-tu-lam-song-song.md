# Thứ tự làm song song các issue của Thành

> Soạn 18/10/2026. Nguồn: bản soát P0–P2 (skill `lam-issue`) 11 issue của Thành, quyết định D1–D20 (`Documents/21` mục 10.8), phụ thuộc đã sắp lại (`Documents/20` mục 3). Mục tiêu: làm song song nhiều nhất mà khi ghép không vỡ, và không issue nào của Thành chờ code của Khang.

## 1. Ý chính

Các issue song song đụng nhau ở năm chỗ: migration (trùng số), `src/app.ts` (đăng ký router), `src/shared/` và `index.ts` của module khác (chữ ký hàm), `package.json` (dependency), và dữ liệu test. Cách gỡ: **một PR chuẩn bị làm tuần tự, chốt hết những thứ dùng chung**, sau đó mỗi issue chỉ sửa file trong module của nó, nên chạy song song được trên worktree riêng.

## 2. PR chuẩn bị (4 PR tuần tự CB-1..CB-4, Thành; CB-1 trước đợt A, CB-2 trước #12 PR2, CB-3 trước #23, CB-4 trước đợt B)

Plan chi tiết lập theo skill `lam-issue` (P4) trước khi code.

1. **#8 PR1:** `authorize` (D1, D3), `withCompany` (đặt role `commerio_app` và `app.company_id` cho giao dịch).
2. **Toàn bộ schema còn lại theo ERD** (D14): outbox (D4), catalog, pricing, inventory (D8), sales, fulfillment, channel, payment, finance (sửa ba lỗi ERD), report; RLS cho mọi bảng có `company_id`.
3. **Khung export** đúng chữ ký `Documents/21` mục 11, thân ném `not_implemented`; typecheck bắt bên gọi sai chữ ký.
4. **Kiểu sự kiện chung** (`src/shared/events.ts`): khung D4 và danh sách loại sự kiện.
5. **Gắn sẵn router và OpenAPI** của mọi module sẽ làm vào app.
6. **Helper test dùng chung:** tạo công ty, nhân viên theo vai trò kèm token, `asCompany`, tạo sản phẩm, tạo đơn (D17).
7. **Cài trước dependency** các đợt cần (client Kafka, `@testcontainers/kafka`…).
8. **Cổng và database riêng mỗi worktree** (`PORT`, cổng metrics, `DATABASE_URL` → `commerio_<n>`); Kafka dev 3 partition (D6).
9. **`Documents/21` mục 12:** API thanh toán và tài chính (D20), để Khoa làm FE#9, FE#12 song song.

Sau PR này Khang làm được #7, #10 (cần #8 PR1), #17 và #24 (schema đã có).

## 3. Các đợt

Mỗi issue một worktree (`C:/Bach_Khoa/Final_Year/ĐACN/cm-be-<n>`), một subagent chạy `/lam-issue` từ P3. Plan của cả đợt trình một lần (CỔNG C), PR của cả đợt duyệt một lần (CỔNG D+E).

| Đợt | Issue (song song) | Cần từ đợt trước |
|---|---|---|
| **A** | #8 PR2 API vai trò · #12 PR2 API sản phẩm · #38 relay và consumer · #37 staging local · #23 cấu hình cổng, link/QR | PR chuẩn bị |
| **B** | #16 kho · #33 SSE · #36 K8s và giám sát · #27 webhook, phiếu thu, hoá đơn, COD, hoàn tiền | #12 (`getVariants` thật), #38 (relay), #37 (image), #23 (link, khoá cổng) |
| **C** | #29 báo cáo CEO · #30 đối soát sàn · kiểm ghép toàn bộ | #27 (#29 dời sang đây 18/10: đọc hàm tổng hợp của #16, #27) |

Thứ tự merge trong đợt: issue cung cấp hàm cho issue khác merge trước (A: #38 → #8 → #12 → #23 → #37; B: #16 → #27 → #33 → #36; C: #29 → #30).

## 4. Luật ghép

1. **File chung chỉ sửa ở PR chuẩn bị**: migration, `src/app.ts`, `src/shared/`, `package.json`, `index.ts` của module khác. Nhánh trong đợt cần sửa file chung thì dừng, gom thành một PR chuẩn bị nhỏ, merge trước. Danh sách file mỗi issue được sửa: `.claude/issues/chuan-bi/ranh-gioi-dot.md` (trên máy Thành).
2. **Chữ ký ở `Documents/21` mục 11 là luật.** Đổi thì sửa tài liệu, khung export và code trong cùng một PR.
3. **Merge theo thứ tự cố định.** Mỗi lần merge, các nhánh còn lại rebase lên `develop` và chạy lại `npm run check`.
4. **Cuối mỗi đợt kiểm ghép trên `develop`:** `npm run check`, smoke backend có thêm bước của API mới, migration lên staging. Đỏ thì chưa sang đợt sau.
5. **PR xếp chồng** merge đúng thứ tự (`lam-issue/references/verification.md`).
6. **AC cần luồng thật của Khang** (tạo đơn → trả tiền → xuất kho → hoá đơn) ký là "kiểm lại khi #24/#25 merge"; không chặn DoD.

## 5. Phụ thuộc bên ngoài (không phải Khang)

| Việc | Ảnh hưởng | Người lo |
|---|---|---|
| VPS | Bước deploy của #37, chạy #36 trên k3s. Trước đó chạy local | Thành (đang xin) |
| VNPay sandbox (form đăng ký) | Phần VNPay của #23, #27 | Thành |
| Tài khoản SePay (Test mode) | Phần VietQR của #23, #27 | Thành |
| URL HTTPS công khai cho webhook | Test webhook thật của #27; local dùng `cloudflared` quick tunnel | — |
| MoMo, ZaloPay | Khoá test công khai, làm ngay | — |

## 6. Rủi ro

- Chỗ nghẽn là thời gian duyệt của Thành: mỗi đợt khoảng 5 plan và 5 PR.
- PR chuẩn bị lớn (toàn bộ schema). Chia 2–3 PR tuần tự nếu khó review.
- Máy dev chạy PostgreSQL 18 bằng superuser, staging Supabase PostgreSQL 17 không phải superuser: chạy migration lên staging ngay sau PR chuẩn bị để lộ lỗi quyền sớm.
- Năm worktree cùng chạy test integration (Testcontainers) tốn RAM; giới hạn số lần chạy test đồng thời nếu máy chậm.
