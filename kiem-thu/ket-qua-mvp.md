# Kết quả kiểm thử MVP

Báo cáo của commerio-backend#120 theo `26-ke-hoach-kiem-thu.md` §9. Cập nhật sau mỗi lượt chạy; bản cuối nộp ở M5 (04/12/2026). Bản này: **29/10/2026**.

## 1. Kiểm bằng gì

| Bộ test | Ở đâu | Chạy khi nào | Kiểm gì |
|---|---|---|---|
| Hộp đen | `commerio-backend/test/blackbox/`, `npm run test:blackbox` | Mỗi PR (job `blackbox` của CI, api dựng trong runner); sau mỗi lần deploy staging (job `blackbox`, cần biến `STAGING_API_URL`); trên máy QA khi cần | Gọi HTTP vào server đang chạy như FE: luật chung của API, ma trận quyền, cô lập công ty, ca theo sơ đồ. Response so với schema của route (đủ trường, không thừa) và luật R2, R3, R5 của `21` §1.1 |
| Integration | `commerio-backend/test/integration/` | Mỗi PR (`npm test`) | Như trên nhưng gọi thẳng vào app, thêm ca cần dựng dữ liệu bằng SQL (sàn, đơn sàn, chạy đua có khoá) |
| E2E | `FE/e2e/` (Playwright) | CI của FE (mock), `pnpm e2e:be` trên máy | Màn hình, nút theo quyền và trạng thái |

Bộ hộp đen dùng hai công ty QA do `npm run db:seed` tạo ("Công ty QA Hộp Đen A" sáu tài khoản, "B" chỉ CEO), không đụng công ty demo. Nhóm ca của module chưa merge tự bỏ qua khi server chưa có route, merge xong tự chạy.

## 2. Các lượt chạy

| Ngày | Server | Code | Đạt | Bỏ qua | Lỗi | Ghi chú |
|---|---|---|---|---|---|---|
| 29/10/2026 | Máy QA, PostgreSQL 18, DB mới | `develop` `bbda0dc` + #120 | 110 | 17 | 0 | 17 ca D4 bỏ qua: #116–#118 chưa merge |
| 29/10/2026 | Như trên, tắt `/api/openapi.json` | `develop` + #120 | 109 | 17 | 0 | Kiểm đường dò route khi staging tắt Swagger |
| 29/10/2026 | Máy QA | `develop` + #116, #117, #118 + #120 | 127 | 0 | 0 | Chạy hai lần liền trên cùng DB, lần hai vẫn 127/127 (dữ liệu lần trước không làm đỏ) |
| Chưa chạy | Staging | | | | | Cần merge #120 (seed hai công ty QA) và đặt biến `STAGING_API_URL` |

Integration cùng ngày trên nhánh #117: finance, channel 280/280; unit 553/553.

## 3. Độ phủ theo sơ đồ

Số ca sinh từ bảng chuyển ở `ca-theo-so-do.md` (26 §3.2); D4 lấy từ bảng tay ở 26 §3.3, chưa sinh ca bị chặn ("—"). "Đã tự động" là ca đã có test chạy trong CI, theo mã ca.

| Sơ đồ | Ca đúng | Đã tự động | Ca bị chặn | Đã tự động | Bằng | Còn thiếu |
|---|---|---|---|---|---|---|
| A1 Đề nghị nhập | 18 | 13 | 44 | 29 | Hộp đen `a1-de-nghi-nhap.test.ts`; integration `a1-ca-so-do.test.ts` (#122) | A1-08..A1-11, A1-13 cần phiếu nhận (#109); ca chặn `g` theo dòng |
| D4.1 Sổ thu chi | 4 bất biến (26 §3.3) | 4 | — | 2 | Integration `ledger.test.ts` (#116), `settlement-runs.test.ts` (#117: dòng thực tế thay dòng ước tính, chạy lại không ghi trùng); hộp đen D41 | Xuất kiểu MISA chưa làm |
| D4.2 Trạng thái tiền | 8 | 8 | — | 6 | Integration `settlement-runs.test.ts`, unit `settlement.test.ts` (`late_adjust`); hộp đen D42 | Cờ `payment_mismatch` trên đơn (D42-03) chưa làm; lệch tiền thật trên staging cần sàn giả lập #115 |
| D4.3 Đối soát | 2 | 2 | — | 4 | Như trên; hộp đen D43 | Chưa có ca `not_bank_matchable`; nhập từ tệp chưa làm |
| D4.4 Cấu hình tiền | 8 | 8 | — | 6 | Integration `config-versions.test.ts` (#118); hộp đen D44 | D44-06, D44-07 (việc nền) chỉ có ở integration, hộp đen không gọi được |
| A2, B1, B3, B4, C1, C2, D1, D2, D3 | 105 | 0 | 243 | 0 | | Chờ #109–#113; C1, C2 cần sàn giả lập |

Ngoài sơ đồ:
- **Luật chung** (`chung.test.ts`): 401 không token, token rác; 403 `company_not_selected`; 404 kèm `instance`; 400 `malformed_json`; 422 `validation_failed` kèm `errors` theo ô; `Page<T>` (R6).
- **Ma trận quyền** (`phan-quyen.test.ts`): 5 vai trò có sẵn × 10 route đọc = 50 ca, đáp án sinh từ `BUILTIN_ROLES` (cùng nguồn với `ma-tran-quyen.md`).
- **Cô lập công ty** (`co-lap-cong-ty.test.ts`): 5 ca; dùng id của công ty A từ công ty B thì 404 `not_found`, danh sách của B không lộ bản ghi của A (đề nghị nhập, NCC, sản phẩm, tồn, nhân viên).
- **Người duyệt khác**: ca `p` dùng tài khoản có vai trò tuỳ biến vừa lập vừa duyệt (không phải CEO): A1-04p, A1-05p, A1-06p, D44-03p. Ca CEO tự duyệt: A1-04s, D44-03s.

## 4. Lỗi và lệch

| Issue | Mức | Module | Trạng thái | Tìm thấy khi |
|---|---|---|---|---|
| DA-EC-System/FE#93 CEO lập đề nghị không thấy nút Duyệt, Ghi sổ (FE thiếu `allowSelfApproval`) | S3 | FE, Nhập hàng | Mở | Review luồng 1 (#122) |
| DA-EC-System/commerio-backend#131 Hai người cùng đặt ngưỡng tồn lần đầu đôi khi đều được 200 | chưa gắn | product, B2 | Mở | |
| DA-EC-System/commerio-backend#132 | | | Đóng, không tái hiện được | Soát lại |

Theo mức: S1 0, S2 0, S3 1, S4 0, chưa gắn mức 1.

Lệch đang chờ chủ module quyết: Q1, Q3 ở `26` §4 (quyền; Q2 Thành chốt 29/10, thêm ca D1-M01..M04 chờ #105); BE có mũi tên `short → resolved` của phiếu nhận mà bảng FE chưa có (ghi trong review PR #147).

Ghi chú của lượt 29/10: ca D44-08 ban đầu đợi `config_overlap` ở bước duyệt, server chặn sớm hơn ở bước gửi duyệt. `21` §21.4 không ghi bước nào, nên test chấp nhận cả hai; không phải lỗi.

## 5. Còn lại tới M5

- Chạy bộ hộp đen trên staging sau mỗi merge vào `develop`; điền lượt chạy vào mục 2.
- Viết ca theo sơ đồ cho A2, B1, B3, B4, D1, D2, D3 khi #109–#113 merge; C1, C2 và ca lệch tiền thật cần sàn giả lập #115 trên staging.
- Kiểm thử thủ công theo kịch bản `trinh-bay-vong-doi.html` với sàn giả lập; mỗi lỗi một issue theo mẫu, gán chủ module.
- Bản cuối: tỉ lệ đạt theo sơ đồ, lỗi theo mức và module, ảnh của các luồng.
