# Hợp đồng API giữa FE và BE

> Nguồn: Khoa soạn 15/10/2026 (`can-chot-voi-be.md`), Thành chốt 16/10/2026. Phạm vi: các phần FE đã làm từ FE PR #24 đến #32. Từ nay đây là đặc tả API cho BE; mock của FE (`src/mocks/handlers.ts`) phải khớp với file này. Đổi hợp đồng thì sửa file này trước.

## 0. Kết luận chốt 16/10/2026

Mọi đường dẫn trong file tính từ **`/api/v1`**. Đồng ý toàn bộ đề xuất của FE, trừ các chỗ ghi "Đồng ý một phần" hoặc ghi rõ cách chốt khác: C1, C2, C4, A1, A2, A3, A6, M1, G1, K8.

**FE (Khoa) sửa:**
- [ ] `VITE_API_BASE_URL=/api/v1`; đổi `/auth/*` thành `/identity/*` (A3), `/company/modules` thành `/platform/modules` (M1)
- [x] Mã lỗi viết gạch dưới, đọc từ trường `code` (C2): FE đã đúng, không phải sửa
- [ ] Access token chỉ giữ trong bộ nhớ, bỏ localStorage; tải lại trang thì gọi `POST /identity/refresh`; gửi kèm cookie (`withCredentials: true`) (A1, A2)
- [ ] Nút Google dùng Google Identity Services, gửi ID token (A6)
- [ ] Test `src/utils/sku.ts` theo bộ ví dụ ở mục 9 (P1)
- [ ] Lấy danh mục quyền từ `GET /identity/permissions`, đổi mã trong `src/utils/permissions.ts` theo mục 8 (I4)
- [ ] Mock đổi theo mục 10: bản ghi công ty khác trả 404 `not_found` (V1, V6); thêm `invalid_credentials`, `account_locked`, `forbidden`, `company_not_selected` (V2–V5); 422 kiểm dữ liệu có `code: validation_failed` (V45); API quản trị nền tảng dùng `version_conflict` (V18)
- [ ] Thuộc tính có ô `code` cho từng giá trị, `sku.ts` sinh SKU từ `code` (V21)
- [ ] Ẩn tab Nhập hoàn khi `VITE_USE_MOCKS=false` tới P4 (V34)
- [ ] Ghi quyết định dùng Vite + React 18 + MUI (khác CLAUDE.md) và lý do vào `docs/` (V44)
- [ ] FE#3: bỏ dialog mời theo email; thêm nút "Tạo link mời" (chọn vai trò, hiện link để copy) và hàng đợi duyệt hai nút Có/Không (I10, I12, mục 3.1). Thêm 21/10/2026 (#7), chờ Thành chốt
- [ ] Trang mới `/tham-gia`: đọc token sau `#`, nhập email và họ tên, nhập OTP, đặt mật khẩu hoặc đăng nhập tài khoản đã có, thiết lập 2FA, báo chờ duyệt (I11, mục 3.1). Thêm 21/10/2026 (#7), chờ Thành chốt
- [ ] FE#2: bước nhập mã 2FA khi `/login` hoặc `/google` trả `mfaRequired`; màn thiết lập 2FA khi gặp 403 `two_factor_setup_required` (A9, mục 2.1). Thêm 21/10/2026 (#7), chờ Thành chốt
- [x] Body `POST /identity/google` là `{ credential }` (A3): FE đã đúng

**BE sửa:**
- [x] Lỗi kiểm dữ liệu trả 422, `errors` dạng `{ "ceo.email": "…" }`; thêm trường `code`; mã lỗi viết gạch dưới (C1, C2): commerio-backend#41
- [x] ERD: `attribute_values.code`, `stock_issues.kind`, `note` và `created_by` cho phiếu, `pricelists.shop_id` unique (D27–D29 trong `docs/19`): Report#31
- [x] Báo cáo Phần 3: sửa đoạn lưu token và đăng nhập Google theo A1, A6: Report#32
- [x] Danh mục mã quyền đầy đủ và quyền vai trò có sẵn (I4): mục 8
- [x] Bộ ví dụ SKU (P1): mục 9
- [ ] Làm API theo hợp đồng: mỗi issue backend đã ghi mục cần theo

---

Cập nhật: 15/10/2026. Phạm vi: các phần FE đã làm từ PR #24 đến #32. Hiện FE chạy bằng mock MSW (`src/mocks/handlers.ts`). Khi chưa chốt, hợp đồng trong mock là đề xuất của FE.

Cột **Trạng thái**: kết luận đã chốt. Điểm mới phát sinh thì thêm dòng với trạng thái `Chờ BE`.

---

## 1. Quy ước chung

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| C1 | Lỗi theo ô trong Problem Details | 422 có `errors: { [field]: string }`, field lồng viết dạng `ceo.email` | Đồng ý. BE đổi lỗi kiểm dữ liệu từ 400 sang 422 và `errors` từ mảng sang object |
| C2 | Trường mở rộng trong Problem Details | `code` (mã lỗi máy đọc), `current` (bản mới nhất khi 409 `version_conflict`), `member` (khi 409 `already_member`) | Đồng ý. Mã lỗi viết gạch dưới (`validation_failed`, `not_found`); BE giữ thêm `type: /problems/<code>` theo RFC 9457 |
| C3 | Khoá lạc quan | Mọi bản ghi sửa được có `version`; PUT gửi `version` trong body, DELETE gửi `?version=`; lệch thì 409 `version_conflict` kèm `current` | Đồng ý. ERD đã có `version` ở mọi bảng sửa được theo quy ước (D30) |
| C4 | Công ty đang làm việc | Lấy từ token sau `/auth/select-company`, không truyền `companyId` trong URL hay body; đụng dữ liệu công ty khác trả 403 | Đồng ý một phần: công ty lấy từ token như đề xuất; bản ghi của công ty khác trả **404** vì RLS không thấy bản ghi đó, tránh lộ bản ghi có tồn tại. 403 dùng cho thiếu quyền |
| C5 | Phân trang | Query `page` (từ 1), `pageSize`; response `{ items, total, page, pageSize }` | Đồng ý |
| C6 | Múi giờ của bộ lọc ngày | `from`/`to` dạng `yyyy-mm-dd`, tính trọn ngày theo giờ Việt Nam (UTC+7) | Đồng ý |
| C7 | Body request quá lớn | Body JSON lớn hơn 1 MB trả 413 `payload_too_large` (Problem Details, không có `errors`); khác `file_too_large` (422, ảnh > 5 MB, mục 5.3) | Đã chốt (PR #61) |


### 1.1 Giao kèo response (28/10/2026, chờ Thành và Khoa chốt)

Mục 1 chốt cách gửi lỗi và phân trang. Mục này chốt **hình dạng dữ liệu trả về**, để FE hiện đúng mà không phải đoán. Mọi mục từ 14 trở đi theo các luật dưới đây, trừ khi mục đó ghi khác.

| # | Luật | Ví dụ |
|---|---|---|
| R1 | Tên trường camelCase. `id` là uuid dạng chuỗi; mã người đọc là `code` (`KH-000001`) | `{ "id": "…", "code": "DH-000123" }` |
| R2 | Tiền là **số nguyên đồng**, kiểu `number`, có dấu (âm là tiền ra). Không gửi chuỗi thập phân. Phần trăm là `number` theo đơn vị % (`4.5` là 4,5%) | `"amount": -12000`, `"fixedPct": 4` |
| R3 | Thời điểm là chuỗi ISO 8601 giờ UTC có `Z`. Ngày không có giờ là `yyyy-mm-dd` (C6). FE đổi sang giờ Việt Nam khi hiện | `"deliveredAt": "2026-10-28T02:15:00.000Z"` |
| R4 | Trường đã khai báo **luôn có mặt**. Không có giá trị thì `null`, không bỏ khoá. Mảng rỗng là `[]`, không phải `null`. Trường theo quyền (giá vốn, mã giao dịch) trả `null` khi thiếu quyền, không bỏ khoá | `"trackingCode": null`, `"flags": []` |
| R5 | Enum là chuỗi chữ thường, gạch dưới, đúng bảng của từng mục. BE **không** trả nhãn tiếng Việt; FE giữ bảng nhãn. FE gặp giá trị lạ thì hiện nguyên giá trị, không vỡ trang. Thêm giá trị enum là đổi hợp đồng | `"status": "awaiting_pickup"` |
| R6 | Danh sách có phân trang trả `Page<T>` (C5), được kèm `counts` cho tab. Route **mới** không phân trang trả `{ items: T[] }`, không trả mảng trần. Route đã chốt trả mảng thì giữ | `{ "items": [], "total": 0, "page": 1, "pageSize": 20 }` |
| R7 | Danh sách trả bản tóm tắt (`XSummary`: đủ cột của bảng). Chi tiết trả bản đủ, kèm `version` và `statusHistory` (mục 14). Thao tác (`POST …/:action`) trả **bản chi tiết mới nhất** để FE ghi thẳng vào cache, không cần gọi lại | `POST /fulfillment/packages/:id/ready` → `Package` |
| R8 | Lỗi theo C1, C2. Mỗi `code` mới phải nằm trong bảng mã lỗi của mục và có câu báo ở `FE/src/api/problemMessages.ts`. Lỗi của sàn: mã số của sàn không đưa vào `code`; BE đổi sang mã app và giữ mã gốc ở `platformCode` | 409 `{ "code": "item_not_packable", "platformCode": "700026" }` |
| R9 | Lỗi khi gọi sàn dùng chung: 503 `marketplace_unavailable` (lỗi tạm, thử lại được); 409 `marketplace_rejected` kèm `platformCode`, `platformMessage` (sàn từ chối, chưa có mã riêng); 422 `marketplace_unsupported` (sàn này không có năng lực đó, ví dụ chưa có adapter OAuth) | |
| R10 | Route trả tệp (vận đơn, xuất CSV) trả nhị phân, có `Content-Type` và `Content-Disposition: attachment; filename="…"`. Lỗi vẫn là Problem Details JSON | `GET /fulfillment/packages/documents` |
| R11 | Trường gốc của sàn (`rawMarketplaceStatus`, `platform.*`) chỉ để hiện. FE không rẽ nhánh theo các trường này; nút thao tác chỉ dựa vào `status`, `flags` và quyền | |
| R12 | Việc chạy lâu (đọc file AI, chạy đối soát) trả 202 kèm bản ghi ở trạng thái đang chạy. FE theo dõi bằng `GET` chi tiết hoặc sự kiện SSE (mục 13), không giữ request mở | `202 { "id": "…", "status": "parsing" }` |

**Nguồn sự thật và thứ tự sửa.** File này → schema Zod của response ở BE → kiểu ở `FE/src/types/*.ts` và mock MSW. Đổi hợp đồng thì mở PR sửa file này trước, Thành (BE) và Khoa (FE) cùng duyệt, rồi mỗi bên sửa phần mình. Đang làm mà thấy lệch thì không tự sửa một phía: ghi comment vào issue, sửa file này trước.

**Cách kiểm hai bên khớp.**
- BE: mỗi route khai schema request và response trong `api/openapi.ts` của module, dùng `.meta({ id: '<TênKiểu>' })` trùng tên kiểu ở FE. Swagger ở `/api/docs`, tài liệu máy đọc ở `/api/openapi.json`. Test integration của route parse body trả về bằng đúng schema đó, nên trả thừa hay thiếu trường là test đỏ.
- FE: kiểu ở `src/types/*.ts` đặt cùng tên với schema BE. Handler MSW trả dữ liệu có kiểu (`HttpResponse.json<Package>(…)`), nên mock lệch kiểu là typecheck đỏ.
- Hai bên gặp nhau: Cypress chạy với BE thật (`pnpm e2e:be`, DB `commerio_e2e`) cho màn của issue. Đạt thì coi như khớp.
- Đề xuất, chốt khi làm: FE chạy `openapi-typescript` trên `/api/openapi.json` của BE `develop` để sinh kiểu, rồi so với kiểu viết tay bằng một file test typecheck. Lệch tên trường hay enum thì báo ngay, không đợi tới e2e.

**Definition of Done về hợp đồng** cho mọi issue có API (BE và FE):
- [ ] Mục tương ứng trong file này đã có hoặc đã cập nhật (PR Documents đã merge).
- [ ] BE: schema response đăng ký trong OpenAPI, test integration parse body bằng schema đó.
- [ ] FE: kiểu và mock theo mục; mã lỗi mới có câu báo trong `problemMessages.ts`.
- [ ] `pnpm e2e:be` đạt cho màn liên quan.

## 2. Xác thực — UC-PI-01, 03, 04 (FE PR #24, #26)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| A1 | Lưu token | UC-PI-03 yêu cầu cookie HttpOnly. FE hiện giữ access token trong localStorage, chờ BE có refresh token | Đồng ý một phần: refresh token trong cookie `HttpOnly; Secure; SameSite=Strict`; access token trả trong body và FE **chỉ giữ trong bộ nhớ, không lưu localStorage**. Tải lại trang thì gọi `/identity/refresh` |
| A2 | Refresh token | `POST /auth/refresh` bằng cookie HttpOnly; access token trả trong body, thời hạn ngắn | Đồng ý, đường dẫn là `POST /identity/refresh` (xem A3). Access token sống 15 phút |
| A3 | Hợp đồng `/auth/*` | `login`, `select-company`, `register`, `google`, `change-password` (xem `src/types/auth.ts`) | Đồng ý một phần: giữ nội dung, đổi tiền tố `/auth/*` thành `/identity/*` (`/identity/login`, `/identity/register`, `/identity/google`, `/identity/select-company`, `/identity/change-password`, `/identity/me`, `/identity/refresh`, `/identity/logout`). Lý do: đường dẫn BE là `/api/v1/<module>/…`. Thêm 21/10 (#7): body `POST /identity/google` là `{ credential }` (ID token lấy từ Google Identity Services, 20–4096 ký tự); thành công trả như `/login`. Thêm 30/10 (#79): `POST /identity/select-company` trả `context.canSelfApprove: boolean`; `true` khi người gọi là CEO hoặc là thành viên hoạt động duy nhất của công ty. FE dùng cờ này cho đúng các bước máy trạng thái có `allowSelfApproval`, không suy từ tên vai trò |
| A4 | Mã lỗi | `email_taken`, `password_change_required` (403), `google_account_not_found`, `company_locked` (403) | Đồng ý. Thêm 21/10 (#7), chờ Thành chốt: 503 `google_unavailable` khi BE không lấy được khoá công khai của Google hoặc chưa cấu hình Google, để FE tách khỏi 401 `google_token_invalid` (token sai) |
| A5 | Quy tắc mật khẩu | 8–72 ký tự, có chữ và số | Đồng ý. BE băm bằng argon2id |
| A6 | Google (commerio-backend#7) | FE lấy ID token bằng Google Identity Services rồi gửi `POST /auth/google`, hay BE làm luồng chuyển hướng OAuth2? Nút Google đang tạm khoá khi chạy với BE thật | Chốt cách thứ nhất: FE lấy ID token bằng Google Identity Services, gửi `POST /identity/google`; BE kiểm chữ ký ID token. Không làm luồng chuyển hướng OAuth2 (commerio-backend#7) |
| A7 | Quên mật khẩu | Không làm (D26 bỏ `password_reset_tokens`) | Đã thống nhất theo D26 |
| A8 | Bảo vệ đổi mật khẩu | — | Đã làm (#8 PR2, #62): lỗi quá 5 lần trong 15 phút với một tài khoản thì 429 `too_many_requests`; đổi xong thu hồi mọi refresh token của tài khoản, cấp cookie mới cho phiên đang đổi. Từ #62, mọi access token phát trước lần đổi (kể cả token của chính phiên vừa đổi) bị 401 `unauthorized` ở request kế tiếp, kể cả kênh SSE lúc mở hay nối lại. FE không bắt buộc đổi gì: interceptor gặp 401 thì gọi `refresh` bằng cookie mới rồi gọi lại. Nên gọi `refresh` ngay sau khi đổi (không chỉ khi `mustChangePassword`) để khỏi tốn một vòng 401 |
| A9 | Xác thực hai lớp (commerio-backend#7) | — (nhóm tự thêm, không có trong đề bài) | Đề xuất 21/10/2026 (Khang), chờ Thành chốt: mã TOTP từ app Authenticator, bắt buộc với mọi tài khoản kể cả CEO và quản trị nền tảng; nhập mã sau cả đăng nhập mật khẩu và Google; 10 mã khôi phục; quản trị nền tảng reset. Hợp đồng ở mục 2.1 |

### 2.1 Xác thực hai lớp (A9, commerio-backend#7)

> Đề xuất 21/10/2026 (Khang), chờ Thành chốt. Nguồn: `commerio-backend/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md` mục 5.4, 6.5.

**Luồng**

```
Đã bật 2FA
  POST /identity/login | /identity/google   → 200 { mfaRequired: true, mfaToken }   (chưa có accessToken, chưa đặt cookie)
  POST /identity/login/2fa                  → 200 như /login, kèm cookie refresh

Chưa bật 2FA
  POST /identity/login | /identity/google   → 200 như /login; access token mang cờ "chưa thiết lập 2FA"
  API ngoài danh sách V10                   → 403 two_factor_setup_required
  POST /identity/2fa/setup                  → { secret, otpauthUrl }   FE vẽ QR từ otpauthUrl, hiện secret làm setup key
  POST /identity/2fa/confirm { code }       → { recoveryCodes }        2FA bật từ đây; FE gọi refresh để lấy token không còn cờ
```

**API**

| Method, path | Xác thực | Body | Thành công | Lỗi theo thứ tự kiểm |
|---|---|---|---|---|
| `POST /identity/login/2fa` | `mfaToken` trong body | `{ mfaToken, code }` hoặc `{ mfaToken, recoveryCode }` (đúng một trong hai) | 200 như `/login`, kèm cookie refresh | 422 → 401 `unauthorized` (`mfaToken` sai hoặc quá 5 phút) → 429 `too_many_requests` (sai 5 lần trong 15 phút, kể cả lần sau nhập đúng) → 401 `two_factor_invalid` (mã sai, mã đã dùng, mã khôi phục đã dùng) |
| `POST /identity/2fa/setup` | access token, được gọi khi còn cờ (V10) | — | 200 `{ secret, otpauthUrl }`; gọi lại sinh secret mới, không trả secret cũ | 409 `two_factor_already_enabled` |
| `POST /identity/2fa/confirm` | như trên | `{ code }` | 200 `{ recoveryCodes: string[10] }`, chỉ trả lần này | 422 `errors.code` (mã sai) → 409 `two_factor_already_enabled` → 429 (sai 5 lần trong 15 phút) |
| `POST /platform/accounts/:accountId/2fa/reset` | quản trị nền tảng | — | 204, gọi lại vẫn 204 | 401, 403 `forbidden` (Admin, CEO công ty), 404 |

**Ngữ nghĩa**

- Mã 6 chữ số, đổi mỗi 30 giây, nhận lệch một bước (±30 giây). Mỗi mã dùng được một lần.
- `otpauthUrl` dạng `otpauth://totp/Commerio:<email>?secret=<base32>&issuer=Commerio`. BE không sinh ảnh QR.
- `mfaToken` sống 5 phút, chỉ dùng cho `/login/2fa`; không dùng làm access token được.
- Mã khôi phục chỉ hiện một lần lúc thiết lập; mỗi mã dùng một lần. Hết mã thì quản trị nền tảng reset; Admin, CEO công ty không reset được vì một tài khoản dùng chung nhiều công ty.
- Reset xoá 2FA và mã khôi phục, thu hồi mọi refresh token; lần đăng nhập sau phải thiết lập lại. Ghi nhật ký cấp nền tảng.
- Nhân viên mới thiết lập 2FA ngay trong luồng tham gia qua link (mục 3.1, `/join/2fa/*`); duyệt xong tài khoản có 2FA bật sẵn.
- Trong các API của mục này và mục 3.1, chỉ `/login/2fa` trả 401 cho mã sai, giống `/login` trả 401 `invalid_credentials`; interceptor xử lý `/login/2fa` như `/login`.

## 3. Nhân viên và vai trò — UC-PI-05, 06, 09 (FE PR #27, commerio-backend#7 nhân viên, #8 vai trò)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| I1 | Hợp đồng `/identity/*` | `permissions`, `roles` (CRUD), `staff` (danh sách, thêm, đổi vai trò, `lock`/`unlock`); bảng chi tiết ở mô tả PR #27 | Đồng ý |
| I2 | Thêm nhân viên | 201 `{ outcome: 'invited' \| 'added', member }`. Email đã có trong công ty: 409 `already_member` kèm `member`. Email có tài khoản ở công ty khác: thêm vào, không lộ công ty kia | ~~Đồng ý~~ Đổi 21/10/2026 (#7), chờ Thành chốt: bỏ `POST /identity/staff` và mật khẩu thư mời; thay bằng mời bằng link một lần (I10–I12, mục 3.1). Ý "không lộ công ty kia" giữ nguyên |
| I3 | Mã lỗi | `role_name_taken`, `permission_not_held`, `builtin_role`, `role_in_use`, `protected_account` | Đồng ý |
| I4 | Danh mục mã quyền | `identity.account.view\|manage`, `identity.role.view\|manage`; docs/19 mới có hai ví dụ, cần danh mục đầy đủ | Đồng ý. Danh mục đầy đủ và quyền của vai trò có sẵn chốt ở mục 8; BE seed theo mục 8 (commerio-backend#4) |
| I5 | Giới hạn gán quyền | Không gán vai trò CEO qua màn này; không thêm hay gỡ vai trò có quyền mình không có | Đồng ý |
| I6 | Hình dạng response | `Role { id, name, builtIn, permissions, memberCount, version, updatedAt }`; `PermissionDef { code, module, label }` | Đã làm (#8). `permissions` của vai trò trả thô, sắp xếp; `memberCount` đếm cả tài khoản đang bị khoá. Danh sách: CEO, Admin, Sale, Nhân viên kho rồi vai trò tuỳ biến theo tên (`localeCompare 'vi'`) |
| I7 | Quyền xem danh sách vai trò | `GET /identity/roles` nhận `identity.role.view` hoặc `identity.account.view` (màn nhân viên cần khi mời) | Đã làm (#8). `GET /identity/permissions` chỉ nhận `identity.role.view` |
| I8 | Thứ tự kiểm khi sửa, xoá | Mock: 404 → `builtin_role` → `version_conflict` → `permission_not_held` → 422 → `role_name_taken` → `permission_not_held` | BE kiểm dữ liệu (`validate`) **trước** mọi bước trên, nên ba ca khác mock: body sai + vai trò có sẵn (BE 422, mock 403); `DELETE` thiếu `?version=` với vai trò có sẵn hoặc không tồn tại (BE 422, mock 403/404); `PUT` body sai + version cũ (BE 422, mock 409). `:id` không phải uuid: 404 `not_found` |
| I9 | `permission_not_held` và phân hệ tắt | Mock `lacking()` bỏ qua quyền của phân hệ chưa bật | Khác mock: so với **mọi** quyền người gọi đang có, kể cả của phân hệ tắt (không ai sửa, xoá được vai trò mang quyền mình không có, dù phân hệ đang tắt). Gửi quyền của phân hệ tắt: 422 `errors.permissions`; `PUT` giữ nguyên quyền phân hệ tắt mà vai trò đang có (D2). Mock FE nên đổi theo |
| I10 | Tạo link mời | — (BE đề xuất, #7) | Đề xuất 21/10/2026 (Khang), chờ Thành chốt: Admin chọn vai trò, BE trả link một lần sống 72 giờ, Admin tự copy gửi. Hợp đồng ở mục 3.1 |
| I11 | Tham gia qua link | — (BE đề xuất, #7) | Đề xuất 21/10/2026, chờ Thành chốt: người được mời nhập email và họ tên, xác minh bằng OTP gửi qua email, đặt mật khẩu (email mới) hoặc nhập mật khẩu tài khoản đã có, thiết lập 2FA, chờ duyệt. Mục 3.1 |
| I12 | Duyệt yêu cầu tham gia | — (BE đề xuất, #7) | Đề xuất 21/10/2026, chờ Thành chốt: hàng đợi với hai nút Có/Không; chỉ khi duyệt mới tạo tài khoản; không gửi thư báo kết quả. Mục 3.1 |

### 3.1 Nhân viên, mời và tham gia (I1, I10–I12, commerio-backend#7)

> Đề xuất 21/10/2026 (Khang), chờ Thành chốt. Nguồn: `commerio-backend/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md` mục 5.2, 5.3, 6.4, 6.5. Phần nhân viên (`/identity/staff`) giữ đường dẫn đã chốt ở I1.

**Luồng mời**

```
Admin      POST /identity/invitations { roleIds }                  → link <PUBLIC_WEB_URL>/tham-gia#<token>, copy gửi tay
Nhân viên  POST /identity/join/check    { token }                  → tên công ty, hạn link
           POST /identity/join/otp      { token, email, fullName } → 202; thư OTP gửi tới email đó
           POST /identity/join/verify   { token, email, code }     → registrationToken, next
           POST /identity/join/2fa/setup, /join/2fa/confirm        (chỉ khi next = set_password, mục 2.1)
           POST /identity/join/complete { registrationToken, … }   → chờ duyệt
Admin      GET  /identity/invitations?status=pending               → hàng đợi
           POST /identity/invitations/:id/approve | /reject { version }
```

- `next = set_password`: email chưa có tài khoản, nhập mật khẩu và nhập lại.
- `next = sign_in`: email đã có tài khoản ở công ty khác, nhập mật khẩu của tài khoản đó (kèm mã 2FA nếu tài khoản đã bật). Không đặt lại mật khẩu, vì như vậy thành quên mật khẩu (A7).
- Token đặt sau `#` để không lọt vào log proxy và header `Referer`. FE đọc rồi gửi trong body.

**Kiểu dữ liệu**

```ts
StaffMember = {
  accountId, email, fullName,
  roles: { id, name }[],
  status: 'active' | 'locked',
  isCeo: boolean,
  pendingFirstLogin: boolean,   // tài khoản còn phải đổi mật khẩu (V10)
  joinedAt, version             // của membership
}

Invitation = {
  id, status: 'open' | 'claimed' | 'pending' | 'approved' | 'rejected',
  expired: boolean,             // suy ra từ expiresAt khi open, claimed
  email, fullName,              // null khi open
  roles: { id, name }[],
  outdated: boolean,            // có vai trò đã bị xoá sau khi tạo link
  existingAccount: boolean,     // email đã có tài khoản; không lộ công ty nào
  createdBy: { id, fullName },
  createdAt, expiresAt, submittedAt, decidedAt, version
}
```

**Nhân viên** (quyền theo I4)

| Method, path | Quyền | Body / query | Thành công | Lỗi theo thứ tự kiểm |
|---|---|---|---|---|
| `GET /identity/staff` | `identity.account.view` | `search` (≤ 100 ký tự, tìm theo tên, email, không phân biệt hoa thường), `status`, `roleId`, `page`, `pageSize` (1–100, mặc định 20) | 200 `{ items: StaffMember[], total, page, pageSize }` | 403, 422 |
| `PUT /identity/staff/:accountId/roles` | `identity.account.manage` | `{ roleIds: uuid[1..20], version }` | 200 `StaffMember` | 404 → 403 `protected_account` (đích là CEO hoặc chính mình) → 409 `version_conflict` kèm `current` → 422 `errors.roleIds` (không tồn tại, của công ty khác) → 403 `protected_account` (gán CEO) → 403 `permission_not_held` (vai trò thêm hoặc gỡ có quyền người gọi không có) |
| `POST /identity/staff/:accountId/lock`, `/unlock` | `identity.account.manage` | `{ version }` | 200 `StaffMember` | 404 → 403 `protected_account` → 409 `version_conflict` (lệch, hoặc đã ở trạng thái đích) |

Khoá có hiệu lực ngay với API (D1); kênh SSE đang mở đóng chậm nhất khi token hết hạn (mục 13.1).

**Mời, phía Admin**

| Method, path | Quyền | Body / query | Thành công | Lỗi theo thứ tự kiểm |
|---|---|---|---|---|
| `POST /identity/invitations` | `identity.account.manage` | `{ roleIds: uuid[1..20] }` | 201 `{ id, link, expiresAt }`. Link chỉ trả lần này, BE không lưu token | 422 `errors.roleIds` → 403 `protected_account` (có vai trò CEO) → 403 `permission_not_held` |
| `GET /identity/invitations` | `identity.account.view` | `status` (mặc định `pending`), `page`, `pageSize` | 200 `{ items: Invitation[], total, page, pageSize }` | 403, 422 |
| `POST /identity/invitations/:id/approve` | `identity.account.manage` | `{ version }` | 200 `{ invitation, member: StaffMember }` | 404 → 409 `version_conflict` kèm `current` (kể cả không còn `pending`) → 409 `invitation_outdated` (vai trò đã bị xoá) → 403 `protected_account` → 403 `permission_not_held` → 409 `already_member` → 409 `email_taken` |
| `POST /identity/invitations/:id/reject` | `identity.account.manage` | `{ version }` | 200 `{ invitation }` | 404 → 409 `version_conflict` kèm `current` |

**Tham gia, phía người được mời** (công khai, có rate limit, token trong body)

| Method, path | Body | Thành công | Lỗi theo thứ tự kiểm |
|---|---|---|---|
| `POST /identity/join/check` | `{ token }` | 200 `{ companyName, expiresAt }` | 410 `invitation_invalid` → 409 `invitation_used` |
| `POST /identity/join/otp` | `{ token, email (≤ 254), fullName (2–100) }` | 202 `{}`, như nhau dù email có tài khoản hay không | 422 → 410 `invitation_invalid` → 409 `invitation_used` (link đã gắn email khác, hoặc đã nộp) → 429 `too_many_requests` (chưa qua 60 giây, có `Retry-After`; hết 5 lần gửi; vượt giới hạn theo IP, email) |
| `POST /identity/join/verify` | `{ token, email, code: 6 chữ số }` | 200 `{ registrationToken, next: 'set_password' \| 'sign_in' }` | 422 → 410 `invitation_invalid` → 409 `invitation_used` → 422 `errors.code` (mã sai, hết hạn, chưa xin mã, đã sai 5 lần) → 409 `already_member` (không kèm `member`) → 422 `errors.email` (email quản trị nền tảng, V15) |
| `POST /identity/join/2fa/setup` | `{ registrationToken }` | 200 `{ secret, otpauthUrl }` | 410 `registration_expired` → 409 `invitation_used` |
| `POST /identity/join/2fa/confirm` | `{ registrationToken, code }` | 200 `{ recoveryCodes: string[10] }` | 410 `registration_expired` → 409 `invitation_used` → 422 `errors.code` |
| `POST /identity/join/complete` | `{ registrationToken, password, confirmPassword?, totpCode? }` | 200 `{ status: 'pending' }` | 422 (mật khẩu sai quy tắc A5; `confirmPassword` khác khi `set_password`) → 410 `registration_expired` → 410 `invitation_invalid` (link hết hạn) → 422 `errors.password` (sai mật khẩu khi `sign_in`) → 422 `errors.totpCode` → 409 `already_member` → 409 `invitation_used` |

**Mã lỗi mới**

| Mã | HTTP | Khi nào |
|---|---|---|
| `invitation_invalid` | 410 | Link sai chữ ký, không phải link mời, quá 72 giờ, hoặc không còn lời mời |
| `invitation_used` | 409 | Link đã gắn email khác, đã nộp, đã duyệt hoặc đã từ chối |
| `invitation_outdated` | 409 | Lúc duyệt, một vai trò của lời mời đã bị xoá; Admin từ chối rồi tạo link mới |
| `registration_expired` | 410 | `registrationToken` sai hoặc quá 30 phút; FE đưa về bước nhập OTP |

Dùng lại: `protected_account`, `permission_not_held`, `already_member`, `email_taken`, `version_conflict`, `too_many_requests`, `not_found`, `forbidden`, `validation_failed`. Mã của 2FA ở mục 2.1.

**Ngữ nghĩa**

- Link dùng cho một người. Mỗi lần bấm tạo là một link mới, độc lập; không thu hồi được link chưa dùng (mất link thì tạo link khác).
- OTP 6 chữ số, sống 5 phút, sai tối đa 5 lần mỗi mã; xin lại sau 60 giây; tối đa 5 lần gửi mỗi link. Xin mã mới thì mã cũ mất hiệu lực ngay.
- Email chuẩn hoá chữ thường, cắt khoảng trắng. Link gắn với email ở bước `verify` (OTP đúng), không phải lúc xin mã: gõ sai email lần đầu không làm hỏng link (V46).
- `/join/otp` trả như nhau dù email có tài khoản hay không. Email đã là thành viên, email quản trị nền tảng chỉ báo ở `verify`, sau khi đã chứng minh sở hữu email (V47).
- `/join/*` không trả 401, để interceptor của FE không gọi `refresh` (V49, V50).
- Lúc chờ duyệt, dữ liệu nằm ở lời mời; tài khoản chỉ tạo khi Admin bấm Có. Bấm Không thì không còn gì ngoài dòng lời mời `rejected`.
- Lúc duyệt BE kiểm lại luật vai trò (không CEO, không vượt quyền người duyệt), vì quyền của Admin có thể đã đổi từ lúc tạo link. Link hết hạn sau khi yêu cầu đã nộp không chặn việc duyệt.
- Không gửi thư báo kết quả duyệt; người được mời biết khi đăng nhập.
- Nhật ký: tạo link `create`; duyệt `create` (thành viên mới); từ chối `update`. Nộp yêu cầu không ghi nhật ký.

## 4. Phân hệ và nhật ký — UC-PI-02, 07 (FE PR #29, commerio-backend#10)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| M1 | Hợp đồng | `GET /company/modules`, `PUT /company/modules/:code`, `GET /audit/logs`, `GET /audit/logs/:id` | Đồng ý một phần: `/company/modules` đổi thành `/platform/modules` (bảng `platform.company_modules`); `/audit/logs` giữ nguyên |
| M2 | Mã lỗi | `module_state_changed` (409 kèm `current`), `module_has_data`, `ai_consent_required` | Đồng ý |
| M3 | Quyền `platform.module.manage` (CEO), `platform.audit.view` (CEO, Admin) | Không nằm trong danh mục quyền nên không cấp được cho vai trò tuỳ biến; BE vẫn tự kiểm | Đồng ý |
| M4 | Phân hệ vừa tắt ở phiên nhân viên khác | Menu của nhân viên đang đăng nhập chỉ cập nhật khi tải lại trang hoặc chọn lại công ty. BE phải chặn API của phân hệ đã tắt. Mock đang trả 403 `module_disabled` | Đồng ý |
| M5 | Dạng bản ghi nhật ký | Theo ERD `audit.audit_logs`: `action` create/update/delete, `entity_type`, `entity_id`, `before`, `after` | Đồng ý |
| M6 | BE làm (commerio-backend#152, 29/10/2026), khác mock ở đâu | — | (1) `entityType` là tên bảng thật sau khi gom 6 module: `core.company_modules`, `core.roles`, `core.memberships`, `core.invitations`, `product.products`… (mock ghi `platform.company_modules`, nhãn FE còn tên schema cũ). Bật/tắt phân hệ: `entityId` trống, `after: { module, enabled[, aiConsentAt] }`, `entityLabel` là mã phân hệ. (2) `id` nhật ký là chuỗi số; id không phải số hay của công ty khác: 404. (3) Người làm là hệ thống: `actor = { accountId: '', email: '', fullName: 'Hệ thống' }`. (4) `hasData`: purchasing có NCC hoặc đề nghị nhập; channel có gian hàng (kể cả đã ngắt); inbox có kênh tin nhắn hoặc hội thoại; assistant có tài liệu; **report luôn tắt được** (bảng dựng lại). (5) Phân hệ đang tắt: `enabledAt`, `enabledBy`, `aiConsent*` là `null` |

## 5. Sản phẩm, danh mục, thuộc tính — UC-CP-01, 02 (FE PR #30, commerio-backend#12, #14 ảnh)

### 5.1 Quy tắc SKU (QT-11, D14, D25)

FE tự sinh SKU để xem trước (`src/utils/sku.ts`). **BE phải sinh SKU giống hệt** thì bản xem trước mới khớp với SKU thật.

- Ký tự cho phép ở phần chữ cố định: A-Z, 0-9, `-`, `_`. Tổng độ dài quy tắc tối đa 40.
- `{SEQ}` hoặc `{SEQ:n}`: bắt buộc, đúng một lần. Là số thứ tự của danh mục, đệm 0 đủ n chữ số (n từ 1 đến 9, mặc định 4).
- `{VAL}`: tuỳ chọn, tối đa một lần. Là mã các giá trị thuộc tính của biến thể, nối bằng `-` theo thứ tự thuộc tính.
- Mã giá trị: bỏ dấu (`đ` → `D`), viết hoa, chỉ giữ A-Z0-9, cắt còn tối đa 6 ký tự. Ví dụ `Xanh navy` → `XANHNA`.
- Biến thể không có thuộc tính: `{VAL}` rỗng và bỏ luôn dấu nối thừa (`AO-{SEQ}-{VAL}` → `AO-0003`).
- Mỗi biến thể dùng một số thứ tự, sinh lần lượt theo thứ tự biến thể trong request.

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| P1 | Cú pháp quy tắc và cách sinh mã giá trị | Như trên | Đồng ý. Bộ ví dụ dùng chung ở mục 9, FE và BE đều viết test theo bảng này |
| P2 | Mã giá trị trùng nhau sau khi cắt 6 ký tự (vd `Xanh navy` và `Xanh nhạt`) | Chưa xử lý. Đề xuất: cho mỗi giá trị trường `code` sửa được, mặc định sinh như trên | Đồng ý: thêm `catalog.attribute_values.code` (D27) |
| P3 | Đổi quy tắc SKU của danh mục | Chỉ áp dụng cho SKU sinh sau, SKU đã cấp giữ nguyên | Đồng ý |
| P4 | Danh mục có `skuNextSeq` | Trả trong `GET /catalog/categories` để FE xem trước | Đồng ý: `catalog.categories.sku_next_seq` đã có trong ERD |

### 5.2 Hợp đồng API

| Method | Path | Ghi chú |
|---|---|---|
| GET | `/catalog/categories` | Kèm `skuPattern`, `skuNextSeq`, `productCount`, `version` |
| POST, PUT, DELETE | `/catalog/categories[/:id]` | Quyền `catalog.category.manage` |
| GET | `/catalog/attributes` | Mỗi giá trị có `inUse`; thuộc tính có `productCount` |
| POST, PUT, DELETE | `/catalog/attributes[/:id]` | PUT gửi `values: [{ id?, value, code? }]` (V21); giá trị cũ không có trong danh sách là bị xoá |
| GET | `/catalog/products?search&categoryId&status&page&pageSize` | `search` khớp tên hoặc SKU (kể cả biến thể ngừng bán), không phân biệt hoa thường; `status` = `active` (mặc định) hoặc `archived`; ô rỗng (`categoryId=`) coi như không lọc; `page` ≥ 1, `pageSize` 1–100 (mặc định 20); dòng có `category`, `variantCount` (đang bán), `thumbnailUrl` |
| GET | `/catalog/products/:id` | Đủ trường của dòng danh sách, kèm `description`, `images[]` theo thứ tự, `variants[]` (kể cả đã ngừng bán, có `archivedAt`; `attributes` theo thứ tự thuộc tính của sản phẩm; `standardPrice` số nguyên đồng hoặc `null` khi chưa có giá, V22, #14) |
| POST | `/catalog/products` | `{ name, categoryId, description, imageFileIds, variants: [{ attributeValueIds }] }` |
| PUT | `/catalog/products/:id` | `{ name, description, imageFileIds, version }`, không gửi danh mục và biến thể |
| DELETE | `/catalog/products/:id?version=` | Lưu trữ |
| POST | `/catalog/products/:id/variants` | `{ attributeValueIds }`. 201 nếu tạo mới; 200 nếu tổ hợp từng ngừng bán, bán lại với SKU cũ |
| DELETE | `/catalog/products/:id/variants/:variantId` | Ngừng bán |
| POST | `/files/uploads` | `{ fileName, contentType, sizeBytes, purpose: 'product_image' }` → `{ fileId, uploadUrl, headers }` |
| PUT | `uploadUrl` | FE gửi thẳng file kèm `headers`, không gắn token Commerio |

### 5.3 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `in_use` | 409 | Xoá danh mục, thuộc tính hoặc giá trị thuộc tính đang có sản phẩm dùng |
| `variant_exists` | 409 | Thêm biến thể có tổ hợp đã có và đang bán |
| `last_variant` | 409 | Ngừng bán biến thể cuối cùng còn bán |
| `product_has_active_orders` | 409 | Xoá sản phẩm còn đơn hàng đang xử lý |
| `product_archived` | 409 | Sửa, xoá lại sản phẩm đã xoá, thêm hoặc ngừng bán biến thể của nó; kiểm trước `version_conflict` |
| `name_taken` | 409 | Tên danh mục, thuộc tính, sản phẩm đang bán trùng (không phân biệt hoa thường), kèm `errors.name` (V24) |
| `version_conflict` | 409 | Như C3 |
| `file_type_not_allowed` | 422 | Ảnh không phải JPG, PNG, WebP |
| `file_too_large` | 422 | Ảnh lớn hơn 5 MB |
| (lỗi theo ô) | 422 | `errors.name`, `errors.categoryId`, `errors.images`, `errors.variants`, `errors.skuPattern`, `errors.values`, `errors["values.<i>.code"]`, `errors["values.<i>.value"]`, `errors.description`, `errors.attributeValueIds` (thêm biến thể, V23), `errors.version` (V8), `errors.search`, `errors.status`, `errors.page`, `errors.pageSize` |

### 5.4 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| P5 | Xoá sản phẩm, biến thể | Là lưu trữ (`archived_at`); SKU không bao giờ cấp lại | Đồng ý |
| P6 | Đổi danh mục sau khi tạo | Không cho, vì SKU đã sinh theo danh mục | Đồng ý |
| P7 | Thêm hoặc ngừng bán biến thể | Không tăng `version` của sản phẩm, để người đang mở form sửa không bị 409 oan. Tạo sản phẩm cũng không tăng `version` của danh mục | Đồng ý |
| P12 | Thứ tự thuộc tính trong `{VAL}` (commerio-backend#12, Thành duyệt 18/10/2026) | — | Theo thứ tự giá trị trong biến thể đầu lúc tạo sản phẩm (lưu `position`, D8); biến thể sau, kể cả thêm sau, được BE sắp lại theo thứ tự đó |
| P13 | Ngừng bán biến thể (#12 B3) | — | `DELETE …/variants/:variantId` không nhận `version` (ngoại lệ của V8). Biến thể không có hoặc đã ngừng: 404 |
| P14 | Tên sản phẩm đã lưu trữ (#12 B1) | — | Dùng lại được: chỉ so với sản phẩm đang bán (index unique một phần, migration CB-4) |
| P15 | Ảnh trước khi có #14 (D9) | — | `imageFileIds` khác rỗng: 422 `errors.images`; `images: []`, `thumbnailUrl: null` |
| P16 | Thêm biến thể vào sản phẩm không có thuộc tính (#12 B11) | — | 422 `errors.attributeValueIds` |
| P17 | Nhật ký biến thể (#12 B8) | — | `catalog.product_variants`: thêm mới `create`, bán lại `update`, ngừng bán `delete`. Lưu trữ sản phẩm ghi `delete` |
| P8 | Giới hạn | Tối đa 100 biến thể mỗi lần tạo, 9 ảnh mỗi sản phẩm; mọi biến thể của một sản phẩm cùng bộ thuộc tính | Đồng ý |
| P9 | Ảnh đã tải nhưng không gắn vào sản phẩm | BE tự dọn sau một thời gian (đề xuất 24 giờ) | Đồng ý: worker dọn ảnh không gắn sau 24 giờ |
| P10 | Ảnh chưa PUT xong mà đã gửi `fileId` | 422 `errors.images` | Đồng ý |
| P11 | Quyền mới | `catalog.product.view`, `catalog.product.manage`, `catalog.category.manage`; CEO và Admin có cả ba, Sale chỉ có view | Đồng ý |

## 6. Bảng giá — UC-CP-03 (FE PR #31, commerio-backend#14)

### 6.1 Hợp đồng API

| Method | Đường dẫn | Ghi chú |
|---|---|---|
| GET | `/pricing/pricelists` | Mảng `Pricelist`, bảng chuẩn đứng đầu. Mỗi dòng có `type`, `shop {id, shopName, platform} \| null`, `pricedCount`, `variantCount`, `version`, `updatedAt` |
| GET | `/pricing/pricelists/:id` | Một `Pricelist` |
| GET | `/pricing/pricelists/:id/items` | Mọi biến thể đang bán: `variantId, productId, productName, sku, attributesLabel, categoryId, thumbnailUrl, price, standardPrice`. Không phân trang, FE lọc và phân trang tại chỗ |
| POST | `/pricing/pricelists` | `{ name, shopId, copyFromStandard }` → 201. Chỉ tạo bảng theo gian hàng |
| PUT | `/pricing/pricelists/:id` | `{ name, version }`: đổi tên |
| DELETE | `/pricing/pricelists/:id?version=` | 204 |
| PUT | `/pricing/pricelists/:id/items` | `{ version, items: [{ variantId, price \| null }] }`: chỉ gửi dòng đã đổi; `null` là bỏ giá. Trả `Pricelist` mới |

### 6.2 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `in_use` | 409 | Xoá bảng giá chuẩn; xoá bảng của gian hàng chưa ngắt kết nối |
| `version_conflict` | 409 | Như C3, kèm `current` là `Pricelist` mới nhất |
| (lỗi theo ô) | 422 | `errors.name`, `errors.shopId` khi tạo hoặc đổi tên |
| (lỗi theo dòng) | 422 | `errors["items.<variantId>"]`: giá âm, không nguyên, quá 10 tỷ, biến thể không còn bán, gửi trùng. `errors.items` khi danh sách rỗng hoặc quá 2000 dòng |

### 6.3 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| G1 | Kiểu giá | Số nguyên đồng (JSON number), 0 ≤ giá ≤ 10 tỷ. ERD để `numeric(18,2)`; FE không cho nhập lẻ | Đồng ý một phần: API dùng số nguyên đồng như đề xuất; DB giữ `numeric(18,2)`, BE tính bằng `decimal.js` |
| G2 | Bảng giá chuẩn | Mỗi công ty đúng một bảng, BE tạo sẵn khi tạo công ty, không xoá được; đổi tên được | Đồng ý |
| G3 | Bảng theo gian hàng | Tối đa một bảng mỗi gian hàng (`unique(shop_id)`); không tạo cho gian hàng đã ngắt | Đồng ý: `pricing.pricelists.shop_id` unique (D29) |
| G4 | "Đang được sử dụng" (UC-CP-03 ngoại lệ xoá) | Bảng chuẩn luôn đang dùng; bảng gian hàng đang dùng khi gian hàng chưa ở trạng thái `disconnected`. Khi có phân hệ Đơn hàng, cần thêm điều kiện "còn đơn đang xử lý lấy giá từ bảng này"? | Đồng ý. Điều kiện "còn đơn đang xử lý lấy giá từ bảng này" thêm ở P4 khi có phân hệ Đơn hàng |
| G5 | Biến thể chưa có giá trong bảng gian hàng | Lấy giá chuẩn; trong bảng chuẩn cũng chưa có thì đơn không lấy được giá (Đơn hàng xử lý sau) | Đồng ý |
| G6 | Lưu giá | Một lần `PUT items` là một giao dịch: lỗi một dòng thì không lưu dòng nào. Chỉ tăng `version` và ghi nhật ký khi có giá thật sự đổi; nhật ký chỉ ghi các dòng đổi | Đồng ý |
| G7 | `copyFromStandard` | Chép giá tại lúc tạo; sau đó hai bảng độc lập | Đồng ý |
| G8 | Biến thể hoặc sản phẩm bị ngừng bán | Giá vẫn giữ trong DB nhưng không hiện trên lưới và không tính vào `pricedCount`; bán lại thì giá cũ hiện lại | Đồng ý |
| G9 | Số dòng | `GET items` trả toàn bộ, ổn tới vài nghìn biến thể. Nếu công ty lớn hơn, cần phân trang phía BE và FE đổi lưới sang chế độ server | Đồng ý. Xem lại khi một công ty quá 2000 biến thể |
| G10 | Quyền mới | `pricing.pricelist.view` (CEO, Admin, Sale), `pricing.pricelist.manage` (CEO, Admin). Tạo bảng gian hàng cần thêm phân hệ Kênh bán bật và quyền xem gian hàng | Đồng ý |

## 7. Kho — UC-IN-01, 02, 03 (FE PR #32, commerio-backend#16)

> **Thay 28/10/2026.** Phiếu nhập/xuất tay và giữ hàng theo đơn đã bỏ cùng CSDL mới (commerio-backend#129). Tồn và phiếu kho theo mục 15; giữ, xuất, hoàn theo kiện qua cổng tồn mục 11.1.

### 7.1 Hợp đồng API

| Method | Đường dẫn | Ghi chú |
|---|---|---|
| GET | `/inventory/stock?page=&pageSize=&search=&categoryId=&belowMin=` | `{ items: StockLevel[], total, page, pageSize, summary: { variantCount, belowMinCount, totalValue \| null } }`. `StockLevel`: `variantId, productId, productName, sku, attributesLabel, category {id, name}, onHand, reserved, available, minQty \| null, belowMin, reorderVersion, avgCost \| null, stockValue \| null`. Gồm biến thể đang bán và biến thể ngừng bán còn hàng (`onHand ≠ 0`). Sắp theo tên sản phẩm rồi SKU. `search` khớp tên sản phẩm hoặc SKU, không phân biệt hoa thường. `page` từ 1 (mặc định 1), `pageSize` 1–100 (mặc định 20); sai → 422 (#16, 18/10) |
| GET | `/inventory/stock/:variantId` | `{ level, moves }`; `moves` tối đa 100 dòng mới nhất: `id, qtyChange, onHandAfter, document {id, number, type, kind}, unitCost \| null, doneAt, doneBy`. `id` là chuỗi; `doneBy` là tên người ghi sổ, `null` khi luồng hệ thống không có người (#16, 18/10) |
| PUT | `/inventory/stock/:variantId/reorder-rule` | `{ minQty: number \| null, version }`; `null` là bỏ ngưỡng. `minQty` nguyên 0–1.000.000; `version` là `reorderVersion` (0 khi chưa có ngưỡng) (#16, 18/10). Trả `StockLevel` mới |
| GET | `/inventory/documents?page=&pageSize=&type=&status=&search=` | Danh sách `StockDocSummary`: `id, number, type, kind, status, note, reference, lineCount, totalQty, createdBy, createdAt, postedBy, postedAt, version`. `note` là `''` khi trống; `createdBy`, `postedBy` là tên người (`null` nếu không có); `reference` hiện luôn `null` (mã đơn chưa truyền vào phiếu theo đơn). Mới nhất trước; `search` khớp số phiếu, ghi chú, `reference`. Phân trang như `/stock` (#16, 18/10) |
| GET | `/inventory/documents/:id` | `StockDoc` = summary + `lines [{variantId, sku, productName, attributesLabel, quantity, unitCost \| null}]` |
| POST | `/inventory/documents` | `{ type: 'receipt' \| 'issue', note, lines: [{variantId, quantity, unitCost?}] }` → 201, phiếu nháp lập tay. Giới hạn (V24): `quantity` nguyên 1–1.000.000; `unitCost` nguyên đồng 0–10.000.000.000 (bắt buộc với phiếu nhập, bỏ qua với phiếu xuất); 1–200 dòng; `note` ≤ 500 ký tự, bắt buộc với phiếu xuất; mỗi biến thể một dòng. Phiếu nhập không nhận biến thể ngừng bán; phiếu xuất tay nhận (xuất bỏ hàng còn lại). Số phiếu cấp lúc lập nháp; phiếu huỷ để lại lỗ số (#16, 18/10) |
| PUT | `/inventory/documents/:id` | `{ note, lines, version }`: chỉ sửa phiếu nháp lập tay |
| POST | `/inventory/documents/:id/post` | `{ version }`: ghi sổ, tồn đổi ngay |
| POST | `/inventory/documents/:id/cancel` | `{ version }`: chỉ huỷ được phiếu nháp |
| GET | `/inventory/returns` | Đơn giao không thành công: `orderId, orderCode, customerName, customerPhone, shipmentCode, failedReason, failedAt, lines [{variantId, sku, productName, attributesLabel, quantity}], receipt {id, number} \| null`. Đơn chưa xử lý đứng đầu. API làm ở commerio-backend#25 (fulfillment), gọi `inventory.receiveReturn`; #16 chưa đăng ký route (404) (#16, 18/10) |
| POST | `/inventory/returns` | `{ orderId, lines: [{variantId, quantity}], note }` → 201, phiếu nhập hoàn đã ghi sổ. API làm ở commerio-backend#25 (fulfillment), gọi `inventory.receiveReturn`; #16 chưa đăng ký route (404) (#16, 18/10) |

Số phiếu FE đề xuất: `PN-000001` (nhập), `PX-000001` (xuất), đánh số riêng theo công ty.

### 7.2 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `version_conflict` | 409 | Đặt ngưỡng, sửa, ghi sổ, huỷ phiếu khi `version` cũ; kèm `current` mới nhất (`StockLevel` hoặc `StockDoc`). Thứ tự kiểm: không thấy → 404, `version` lệch → 409 `version_conflict`, không còn nháp → 409 `not_draft` (#16, 18/10) |
| `not_draft` | 409 | Sửa, ghi sổ, huỷ phiếu không còn ở trạng thái nháp, hoặc sửa phiếu không phải lập tay |
| `already_processed` | 409 | Nhập hoàn đơn đã có phiếu; `detail` nêu số phiếu đã lập |
| `insufficient_stock` | 422 | Ghi sổ phiếu xuất vượt khả dụng; kèm `errors["lines.<i>.quantity"]` = "Chỉ còn X khả dụng" |
| (lỗi theo ô) | 422 | `errors.minQty`; `errors.note`; `errors["lines.<i>.variantId \| quantity \| unitCost"]` theo chỉ số dòng; `errors.lines` khi phiếu rỗng hoặc nhập hoàn toàn số 0. Thêm (#16, 18/10): `errors["lines.<i>.variantId"]` "Biến thể bị lặp" / "Biến thể không còn bán"; query sai `errors.page`, `errors.pageSize`, `errors.type`, `errors.status`, `errors.belowMin`, `errors.categoryId`. Lỗi kiểu/giới hạn số báo trước; giá nhập thiếu, lý do xuất, dòng trùng, biến thể không còn bán báo chung một lượt sau |

### 7.3 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| K1 | Số tồn | `available = onHand − reserved`; `reserved` là tổng giữ chỗ `active` của đơn. Phiếu xuất tay chỉ lấy phần khả dụng | Đồng ý |
| K2 | Giá vốn | Bình quân gia quyền, tính lại khi ghi sổ phiếu nhập mua/lập tay. Nhập hoàn lấy giá vốn hiện tại, không đổi bình quân. Phiếu xuất ghi nhận giá vốn lúc xuất | Đồng ý |
| K3 | Ai thấy giá | Giá vốn, giá trị tồn chỉ trả về cho người có `inventory.cost.view` (CEO), người khác nhận `null`. FE đề xuất thêm: người lập phiếu (`inventory.receipt.create`) thấy và nhập được giá nhập trên phiếu nhập lập tay, nhưng không thấy giá vốn bình quân | Đồng ý |
| K4 | Phiếu xuất tay | ERD chỉ có `receipt_kind`; FE thêm phiếu xuất lập tay (`kind: 'manual'`, bắt buộc ghi lý do) cho hàng hỏng, mất, kiểm kê lệch. Phiếu xuất theo đơn (`kind: 'order'`) do phân hệ Đơn hàng sinh, kho chỉ xem | Đồng ý: `inventory.stock_issues.kind` (`manual`, `order`), thêm `note`, `created_by` cho phiếu nhập và xuất (D28) |
| K5 | Quyền Admin | UC-IN-01, 02 cho Admin xem tồn và đặt ngưỡng, nên mock gán Admin `inventory.stock.view` và `inventory.reorder.manage` (trái với ghi chú cũ "Admin không có quyền kho"). Admin không lập phiếu, không thấy giá vốn | Đồng ý |
| K6 | Quyền mới | `inventory.receipt.create` (lập, ghi sổ, huỷ phiếu và nhập hoàn), `inventory.reorder.manage`, `inventory.cost.view`; `inventory.stock.view` đã có | Đồng ý |
| K7 | Ngưỡng tồn | Số nguyên ≥ 0 so với số khả dụng; `belowMin = available < minQty`. Thông báo dưới ngưỡng (QT-16) và sinh đơn mua nháp do BE làm, FE chỉ hiện cảnh báo trên lưới | Đồng ý |
| K8 | Nhập hoàn | Mỗi đơn nhập hoàn một lần; số thực nhận từ 0 tới số đã xuất, khác số đã xuất thì bắt buộc ghi chú. Phiếu ghi sổ ngay, dòng số 0 bị bỏ. Danh sách đơn hiện là dữ liệu mock thay cho phân hệ Đơn hàng/Giao vận | Đồng ý một phần: luật nhập hoàn giữ như đề xuất, nhưng `/inventory/returns` cần đơn hàng nên BE làm ở P4 (commerio-backend#25); tới đó FE giữ mock |
| K9 | Đẩy tồn lên sàn (QT-46) | Sau mỗi lần ghi sổ BE đẩy số khả dụng lên các gian hàng; FE chưa hiện trạng thái đồng bộ | Đồng ý |
| K10 | Ghi sổ | Một lần ghi sổ là một giao dịch, khoá dòng tồn để tránh hai phiếu xuất cùng lấy một số khả dụng. Phiếu đã ghi sổ không sửa, không huỷ; sai thì lập phiếu ngược | Đồng ý |
| K11 | `stockValue`, `totalValue` | `stockValue = round(onHand × avg_cost lưu trong DB, 2 chữ số)` về đồng (V30 rõ nghĩa: 5 × 100000.40 = 500002); `summary.totalValue` = tổng các `stockValue` đã làm tròn | Chốt 18/10 (#16 A4) |
| K12 | Ai thấy giá | `inventory.cost.view`: giá vốn, giá trị tồn, giá trên thẻ kho, giá mọi dòng phiếu. Chỉ có `inventory.receipt.create`: giá nhập trên phiếu nhập **tay** (`kind = 'manual'`). Quyền đọc từ DB mỗi request (D1): thu quyền là lần gọi sau thấy `null` | Chốt 18/10 (#16 A1, A14) |
| K13 | Ngưỡng và sự kiện | `inventory.stock_changed` mỗi lần khả dụng đổi (ghi sổ, giữ hàng, trả giữ chỗ); xuất theo đơn không đổi khả dụng nên không phát. `below_threshold` theo V31, kể cả do giữ hàng | Chốt 18/10 (#16 A9) |
| K14 | Giới hạn | Danh sách tồn lọc trong bộ nhớ (D10), ổn tới ~2000 biến thể; `stockValue` trên ~9×10^15 đồng mất chính xác ở JSON | Giới hạn đã biết (#16, 18/10) |

## 8. Danh mục quyền (I4, chốt 16/10/2026)

Mã dạng `<module>.<đối tượng>.<hành động>`. Giữ nguyên mọi mã FE đang dùng; thêm mã cho P3–P6 theo danh sách UC (`Documents/14`). Quyền của phân hệ chưa bật không có hiệu lực. CEO có mọi quyền. Hai quyền `platform.*` không nằm trong danh mục cấp được cho vai trò tuỳ biến.

| Mã | Ý nghĩa | UC | CEO | Admin | Sale | Kho |
|---|---|---|---|---|---|---|
| `platform.module.manage` | Bật, tắt phân hệ (không cấp cho vai trò tuỳ biến) | PI-02 | ✓ | | | |
| `platform.audit.view` | Xem nhật ký thao tác (không cấp cho vai trò tuỳ biến) | PI-07 | ✓ | ✓ | | |
| `identity.account.view` | Xem tài khoản nhân viên | PI-05 | ✓ | ✓ | | |
| `identity.account.manage` | Thêm nhân viên, gán vai trò, khoá tài khoản | PI-05 | ✓ | ✓ | | |
| `identity.role.view` | Xem vai trò | PI-06 | ✓ | ✓ | | |
| `identity.role.manage` | Tạo, sửa, xoá vai trò tuỳ biến | PI-06 | ✓ | ✓ | | |
| `catalog.product.view` | Xem, tra cứu sản phẩm | CP-02, CP-04 | ✓ | ✓ | ✓ | ✓ |
| `catalog.product.manage` | Thêm, sửa sản phẩm và biến thể | CP-02 | ✓ | ✓ | | |
| `catalog.category.manage` | Danh mục, thuộc tính, quy tắc SKU | CP-01 | ✓ | ✓ | | |
| `pricing.pricelist.view` | Xem bảng giá | CP-03 | ✓ | ✓ | ✓ | |
| `pricing.pricelist.manage` | Tạo bảng giá, sửa giá | CP-03 | ✓ | ✓ | | |
| `inventory.stock.view` | Xem tồn kho | IN-01 | ✓ | ✓ | | ✓ |
| `inventory.receipt.create` | Lập, ghi sổ, huỷ phiếu nhập/xuất; nhập hoàn | IN-03 | ✓ | | | ✓ |
| `inventory.reorder.manage` | Đặt ngưỡng tồn | IN-02 | ✓ | ✓ | | |
| `inventory.cost.view` | Xem giá vốn, giá trị tồn | IN-01 | ✓ | | | |
| `purchasing.supplier.manage` | Quản lý nhà cung cấp | PU-01 | ✓ | ✓ | | |
| `purchasing.order.manage` | Lập, gửi duyệt, huỷ đơn mua; nhận hàng | PU-02, 04, 05 | ✓ | | | ✓ |
| `purchasing.order.approve` | Duyệt, từ chối đơn mua | PU-03 | ✓ | | | |
| `sales.customer.view` | Xem hồ sơ khách hàng | SF-02 | ✓ | ✓ | ✓ | |
| `sales.order.view` | Xem, theo dõi đơn, xem đơn theo kênh | SF-10, CH-03 | ✓ | ✓ | ✓ | |
| `sales.order.create` | Tạo, xác nhận đơn; xử lý đơn không đủ hàng | SF-01, 04, 05 | ✓ | ✓ | ✓ | |
| `sales.order.cancel` | Huỷ đơn | SF-06 | ✓ | ✓ | ✓ | |
| `fulfillment.order.process` | Nhặt, đóng gói theo lô, xuất kho | SF-07, 08 | ✓ | | | ✓ |
| `fulfillment.delivery.update` | Cập nhật trạng thái giao | SF-09 | ✓ | | ✓ | |
| `payment.link.create` | Tạo, gửi mã QR hoặc link thanh toán | PF-01 | ✓ | ✓ | ✓ | |
| `payment.transaction.view` | Xem giao dịch thanh toán | PF-03 | ✓ | | | |
| `payment.gateway.manage` | Cấu hình khoá cổng thanh toán | PF-11 | ✓ | ✓ | | |
| `finance.invoice.view` | Xem hoá đơn, phiếu thu, phiếu chi, sổ quỹ, kết quả đối soát | PF-04..10 | ✓ | | | |
| `finance.voucher.create` | Xác nhận COD, lập phiếu chi, hoàn tiền, xử lý khoản thu chưa khớp, ghi hoá đơn nhà cung cấp | PF-04..08 | ✓ | | | |
| `finance.reversal.create` | Lập chứng từ đảo | PF-09 | ✓ | | | |
| `channel.shop.view` | Xem gian hàng | CH-01 | ✓ | ✓ | ✓ | |
| `channel.shop.connect` | Kết nối gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.shop.update` | Sửa gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.shop.disconnect` | Ngắt gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.shop.sync` | Đồng bộ gian hàng | CH-01 | ✓ | ✓ | | |
| `channel.listing.manage` | Ghép SKU, đẩy sản phẩm và giá lên sàn | CH-02 | ✓ | ✓ | | |
| `inbox.conversation.view` | Xem hội thoại | IB-01 | ✓ | ✓ | ✓ | |
| `inbox.conversation.reply` | Trả lời khách, tạo đơn từ hội thoại | IB-03, 04 | ✓ | ✓ | ✓ | |
| `inbox.conversation.assign` | Phân công hội thoại | IB-02 | ✓ | ✓ | | |
| `assistant.chat.use` | Hỏi trợ lý AI (chỉ trả số liệu người hỏi có quyền xem) | AI-01 | ✓ | ✓ | ✓ | ✓ |
| `assistant.document.manage` | Quản lý tài liệu nội bộ | AI-02 | ✓ | ✓ | | |
| `report.dashboard.view` | Xem báo cáo | RP-01 | ✓ | ✓ | | |
| `report.dashboard.export` | Xuất báo cáo ra tệp | RP-02 | ✓ | ✓ | | |

Ghi chú:
- Đổi so với mock FE: `fulfillment.order.approve` tách thành `fulfillment.order.process` và `fulfillment.delivery.update` (FE chưa làm màn P4 nên chưa ảnh hưởng). Thêm mới các mã P3–P6 chưa có trong mock.
- Admin không có quyền tài chính, giá vốn, lập phiếu kho (UC-PI-05, K5), nhưng có `purchasing.supplier.manage` vì UC-PU-01 giao Admin.
- "Người có quyền tài chính" ở UC-PF-04..09 là CEO hoặc vai trò tuỳ biến được cấp `finance.*`; không có vai trò Kế toán dựng sẵn.
- Vai trò "Chăm sóc khách hàng" trong mock là vai trò tuỳ biến ví dụ, không phải vai trò có sẵn.

## 9. Bộ ví dụ SKU dùng chung (P1, chốt 16/10/2026)

Sinh bằng `src/utils/sku.ts` của FE. BE viết test cho đúng các dòng này, FE giữ test tương ứng. Từ D27, `{VAL}` lấy `attribute_values.code` (mặc định bằng mã sinh từ giá trị theo bảng 9.2).

**9.1 Sinh SKU**

| Quy tắc | Số thứ tự | Giá trị thuộc tính | SKU |
|---|---|---|---|
| `AO-{SEQ:4}-{VAL}` | 12 | `Đen`, `XL` | `AO-0012-DEN-XL` |
| `AO-{SEQ}-{VAL}` | 3 | (không có) | `AO-0003` |
| `{VAL}-{SEQ:6}` | 1 | `Xanh navy`, `M` | `XANHNA-M-000001` |
| `QUAN_{SEQ:3}` | 7 | `Trắng` | `QUAN_007` |
| `GIAY-{SEQ:2}-{VAL}` | 123 | `Size 42` | `GIAY-123-SIZE42` (số vượt độ rộng thì giữ nguyên, không cắt) |
| `MP-{VAL}-{SEQ:5}` | 45 | `Hồng đất`, `50ml` | `MP-HONGDA-50ML-00045` |
| `DC{SEQ:1}{VAL}` | 9 | `Đỏ` | `DC9DO` |

**9.2 Mã giá trị**

| Giá trị | Mã |
|---|---|
| `Xanh navy` | `XANHNA` |
| `Xanh nhạt` | `XANHNH` |
| `Đỏ đô` | `DODO` |
| `Size 42` | `SIZE42` |
| `50ml` | `50ML` |
| `Ấm áp` | `AMAP` |

**9.3 Quy tắc sai (422, `errors.skuPattern`)**

| Quy tắc | Lỗi |
|---|---|
| `AO-{VAL}` | Quy tắc phải có đúng một {SEQ} để SKU không trùng |
| `AO-{SEQ}-{SEQ}` | Quy tắc phải có đúng một {SEQ} để SKU không trùng |
| `ao-{SEQ}` | Phần chữ cố định chỉ gồm A-Z, 0-9, "-" và "_" |
| `AO {SEQ}` | Phần chữ cố định chỉ gồm A-Z, 0-9, "-" và "_" |
| `AO-{SEQ:0}` | Số chữ số của {SEQ} từ 1 đến 9 |
| `AO-{VAL}-{VAL}-{SEQ}` | Chỉ dùng {VAL} một lần |

## 10. Điểm vênh phát hiện khi viết acceptance criteria (16/10/2026)

Gom từ lúc viết AC cho các issue P1–P2. **Đã chốt toàn bộ theo cột Đề xuất (Thành, 16/10/2026)**; các AC tương ứng đã thêm vào issue (dòng ghi `docs/21 V…`). Cột "Kéo theo" là chỗ phải sửa theo.

### 10.1 Mã lỗi và HTTP status

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V1 | Bản ghi công ty khác: UC-PI-02, 05, 06, 07, UC-CP-01..04, UC-IN-01, 02 ghi 403, C4 chốt 404 | Giữ 404 (C4) | Sửa đặc tả UC trong báo cáo; mock FE (`findOwned`, `ownedVariant`) đổi sang 404 |
| V2 | Sai email hoặc mật khẩu chưa có mã | 401 `invalid_credentials`, cùng một câu cho hai trường hợp | #4, FE#2 |
| V3 | Tài khoản bị khoá ở một công ty dùng chung `company_locked` | Thêm 403 `account_locked`; `company_locked` chỉ cho công ty bị khoá | #4, #7, FE#2 hiện hai thông báo khác nhau |
| V4 | Status chưa ghi | `email_taken` 409 kèm `errors["ceo.email"]`; `google_account_not_found` 401; ID token Google sai 401 `google_token_invalid`; `ai_consent_required` 422; `module_has_data` 409; `role_name_taken` 409 kèm `errors.name` | #4, #7, #8, #10 |
| V5 | Thiếu quyền và chưa chọn công ty chưa có `code` | 403 `forbidden`; 403 `company_not_selected` | #8 |
| V6 | Không tìm thấy dùng mã riêng (`role_not_found`) hay chung | Dùng chung 404 `not_found` | mock FE |
| V7 | Status thành công chưa ghi | Tạo 201 trả bản ghi; sửa 200 trả bản ghi mới; xoá 204; `POST /files/uploads` 201; đổi mật khẩu 204, kèm `Set-Cookie` refresh mới, mọi phiên refresh khác bị thu hồi (#8 PR2); access token cũ hết hiệu lực ngay (#62) | Mọi issue |
| V8 | `DELETE` thiếu `?version=` | 422 `errors.version`. Ngoại lệ (18/10, #12 B3): ngừng bán biến thể không nhận `?version=` (thao tác một chiều trên biến thể, không ghi đè dữ liệu người khác) | Mọi API xoá |

### 10.2 Xác thực và tài khoản

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V9 | `login` khi mọi công ty hoặc membership đều bị khoá | `login` vẫn 200 kèm `memberships` có trạng thái; chỉ `select-company` chặn; FE hiện mờ | #4, FE#2 |
| V10 | API còn gọi được khi `password_change_required` | `/identity/me`, `/identity/change-password`, `/identity/refresh`, `/identity/logout`. Thêm 21/10 (#7, V51), chờ Thành chốt: `/identity/2fa/setup`, `/identity/2fa/confirm`. Cùng danh sách này áp dụng khi tài khoản chưa thiết lập 2FA (403 `two_factor_setup_required` cho API khác, mục 2.1); token mang cả hai cờ gọi được cả danh sách | #4, #7 |
| V11 | Đăng nhập Google khi `google_sub` đã lưu khác `sub` mới | Từ chối 401 `google_account_not_found`; ~~tài khoản còn mật khẩu thư mời~~ tài khoản còn cờ phải đổi mật khẩu (V10) thì vẫn phải đổi mật khẩu. Sửa 21/10 (#7): không còn mật khẩu thư mời (I2) | #7 |
| V12 | Nhật ký đổi mật khẩu mang `company_id` nào | Để trống, như nhật ký cấp nền tảng (D4) | #4 |
| V13 | Đăng ký: giao dịch, bảng giá chuẩn | Tạo công ty, tài khoản, phân hệ, nhật ký trong một giao dịch, lỗi thì không còn gì. Bảng giá chuẩn: #14 thêm hàm trong `pricing/index.ts`, luồng đăng ký gọi khi pricing đã có; migration tạo cho công ty có sẵn | #4, #14 |
| V14 | Quy tắc mã số thuế, độ dài tên | Theo `FE/src/**/schemas.ts` | #4 |
| V15 | Mời email của tài khoản quản trị nền tảng | 422 `errors.email`. Thêm 21/10 (#7, V47): báo ở `/identity/join/verify`, sau khi qua OTP | #7 |

### 10.3 Vai trò, phân hệ, quản trị nền tảng

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V16 | Vai trò có sẵn: QT-05 ghi CEO, Admin, Sale; mục 8 có thêm Kho | 4 vai trò có sẵn: CEO, Admin, Sale, Nhân viên kho | Sửa QT-05, UC-PI-06 |
| V17 | Quyền Admin: QT-08 ghi không có quyền kho, mua hàng | Theo mục 8: Admin xem tồn, đặt ngưỡng, quản lý nhà cung cấp; không lập phiếu, không giá vốn, không tài chính | Sửa QT-08 |
| V18 | API quản trị nền tảng (UC-PI-08) chưa có trong hợp đồng | Theo mock: `GET /platform/companies`, `POST /platform/companies/:id/lock` `{ reason, version }`, `POST /platform/companies/:id/unlock` `{ version }`, `GET /platform/audit-logs`; xung đột trả 409 `version_conflict` kèm `current` (không dùng `state_conflict`) | #10, mock FE. BE làm ở commerio-backend#152 (29/10/2026), thêm `GET /platform/overview`. Khác mock: không phải quản trị nền tảng 403 có `code: forbidden`; `lockReason`, `lockedAt` là `null` khi đang mở (mock bỏ trường); lý do khoá 1–500 ký tự; khoá khi đã khoá hay mở khi đang mở cũng là 409 `version_conflict`. Cờ quản trị nền tảng (`core.accounts.is_platform_admin`) đọc mỗi request, cấp bằng `db/platform-admin.ts`. CEO trong danh sách công ty là người đăng ký (dòng nhật ký `create core.companies`); nhật ký nền tảng đọc từ `core.audit_logs` (`company.registered` · `company.locked` kèm `reason` · `company.unlocked`) |
| V19 | Bật/tắt phân hệ không gửi `version` | Ngoại lệ của C3: dùng `module_state_changed` như M2. Body `{ enabled, aiConsent? }`; trả `{ module, enabledModules }` | #10 |
| V20 | UC-PI-08 bước 6 (công ty bị khoá vẫn nhận thanh toán, đơn; dừng đẩy sàn) | Kiểm ở issue của P3, P4 (#21, #23), không ở #10 | — |

### 10.4 Sản phẩm, bảng giá

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V21 | D27 `attribute_values.code` chưa có trong API | `values: [{ id?, value, code? }]`; bỏ trống thì sinh từ `value` (bảng 9.2); trùng `code` trong một thuộc tính thì 422 `errors["values.<i>.code"]`; SKU dùng `code` | #12, FE#5, `sku.ts` |
| V22 | UC-CP-04 lọc theo kênh, xem giá chuẩn | Lọc theo gian hàng làm ở P3 (#19). Chi tiết sản phẩm: mỗi biến thể có `standardPrice`; catalog không import pricing (A12, chiều pricing → catalog), lấy qua `ctx.standardPrices` do `src/wiring.ts` tiêm; trả `null` tới khi #14 làm giá | #14, #19 |
| V23 | Thêm biến thể thiếu hoặc thừa thuộc tính | 422 `errors.attributeValueIds` | #12 |
| V24 | Giới hạn độ dài và tên trùng chỉ có trong mock | Nhận các giới hạn trong mock làm hợp đồng; tên trùng trong công ty trả 409 `name_taken` kèm `errors.name` | #12, #14, #16 |
| V25 | Xoá danh mục chỉ còn sản phẩm đã lưu trữ | Vẫn `in_use`, vì SKU đã cấp theo danh mục | #12 |
| V26 | Ảnh lớn hơn khai báo khi PUT lên `uploadUrl` | BE kiểm kích thước thật khi gắn ảnh vào sản phẩm, quá 5 MB trả 422 `errors.images` | #14 |
| V27 | Một `version` cho cả bảng giá (đổi tên làm người sửa lưới bị 409) | Chủ ý, giữ | — |
| V28 | "Theo kênh" và "theo gian hàng" | Báo cáo dùng "theo gian hàng" | Sửa UC-CP-03, QT-12 |

### 10.5 Kho

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V29 | Làm tròn giá vốn | DB `numeric(18,2)` làm tròn nửa lên; API trả số nguyên đồng | #16 |
| V30 | `stockValue` | `onHand × avgCost`, làm tròn đồng | #16 |
| V31 | Sự kiện dưới ngưỡng | `inventory.stock_changed` mỗi lần ghi sổ đổi `available`; `inventory.below_threshold` phát một lần khi xuống dưới ngưỡng (`alert_active` bật), lên lại ≥ ngưỡng thì reset; đặt ngưỡng khi đã dưới ngưỡng thì phát ngay | #16, #38 |
| V32 | Số phiếu unique | Unique theo `(company_id, number)` | ERD đã sinh như vậy, ghi rõ |
| V33 | Chưa có ngưỡng | `reorderVersion = 0`; `minQty: null` thì xoá dòng `reorder_rules` | #16 |
| V34 | Tab Nhập hoàn khi chạy API thật | Ẩn khi `VITE_USE_MOCKS=false` tới P4 | FE#6 |

### 10.6 Hạ tầng

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V35 | Kafka, Redis ở staging | ~~Chạy bằng `deploy/compose.yaml`; lên VPS dùng k3s (D13, #36)~~ Đổi 20/10 (D12): Kafka là StatefulSet trong cụm Kubernetes (k3s) của VPS. Không dựng Redis tới khi có bộ đệm | #37 |
| V36 | Chạy migration ở đâu | Runner CI chạy `drizzle-kit migrate` lên Supabase trước khi deploy | #37 |
| V37 | Dữ liệu demo | `npm run db:seed`, chạy lại không sinh trùng | #37 |
| V38 | Cookie refresh khi FE và API khác domain | Cùng domain: Caddy trên máy staging phục vụ FE ở `/` và API ở `/api`, HTTPS, giữ `SameSite=Strict` | #37 |
| V39 | Retry và dead-letter | 3 lần, chờ 1 s, 5 s, 30 s; topic `<topic>.dlq`; script đẩy lại từ dlq | #38 |
| V40 | Relay và RLS; giữ dòng outbox | ~~Relay dùng role DB riêng có `BYPASSRLS`~~ Đổi 18/10 (D5): relay chạy bằng role chủ bảng (đã bỏ qua RLS, Supabase có thể không cho tạo role `BYPASSRLS`); bộ xử lý sự kiện chạy dưới `withCompany`. Dòng đã gửi giữ 7 ngày rồi xoá | #38 |

### 10.7 Tài liệu và quy trình

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V41 | Đặc tả UC còn câu cũ | Sửa: UC-PI-04 bỏ nhánh quên mật khẩu (A7); UC-PI-03 lưu token theo A1, Google theo A6; UC-PI-02 bỏ chữ "Gateway"; UC-CP-02 SKU thuộc biến thể; 403 thành 404 (V1) | Báo cáo |
| V42 | #4, FE#2 làm cả UC-PI-04 nhưng tiêu đề không ghi | Thêm UC-PI-04 vào tiêu đề | Đã sửa |
| V43 | FE#1 đã đóng nhưng các việc A1, A2, A3 của FE chưa làm | Mở lại FE#1 đến khi đạt AC-3, 4, 5, 13 | FE#1 |
| V44 | FE dùng Vite + React 18 + MUI, khác stack trong CLAUDE.md (Next.js 16, React 19, Tailwind v4) | Ghi quyết định và lý do vào `docs/` như CLAUDE.md yêu cầu | Khoa |
| V45 | Mock trả 422 kiểm dữ liệu không có `code` | Mock thêm `code: validation_failed` | mock FE |

### 10.8 Quyết định khi soát P0–P2 11 issue của Thành (D1–D20, Thành chốt 18/10/2026)

Nguồn: bản soát `lam-issue` từng issue. Cột "Kéo theo" là issue phải làm theo.

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| D1 | `authorize` lấy quyền từ đâu | Đọc từ DB mỗi request: trạng thái công ty, membership, phân hệ bật, quyền. `perms` trong JWT chỉ để FE hiển thị | #8 |
| D2 | Cấp quyền của phân hệ đang tắt | Tạo/sửa vai trò gửi quyền phân hệ tắt: 422 `errors.permissions`. `PUT` giữ nguyên quyền phân hệ tắt mà vai trò đang có | #8, mock FE `lacking()` |
| D3 | Vai trò có sẵn, tên, khoá | 4 vai trò có sẵn (V16; AC-14 của #8 ghi 3 là cũ). Tên vai trò không phân biệt hoa thường, không trùng tên vai trò có sẵn. Membership khoá: 403 `account_locked`; công ty khoá: 403 `company_locked` | #8 |
| D4 | Topic và khung sự kiện | Mỗi module một topic `commerio.<module>`, key là mã đối tượng. Khung: `eventId` (uuid), `type`, `companyId`, `aggregateId`, `occurredAt`, `payload`, `sequence` (số nguyên, bằng id dòng outbox). Relay luôn gửi `sequence`; consumer coi là tuỳ chọn (PR #68) | #38 |
| D5 | Ngữ cảnh công ty ở worker | Xem V40 | #38 |
| D6 | Thứ tự relay, chia tải | Mỗi lúc một relay (`pg_try_advisory_xact_lock`). Kafka dev 3 partition | #38 |
| D7 | Phát lại để dựng báo cáo | Bỏ lời hứa phát lại Kafka (`Documents/17` mục 4). Dựng lại báo cáo bằng tính lại từ dữ liệu gốc | #38, #29 |
| D8 | Cột ERD còn thiếu | Thêm `stock_moves.on_hand_after`, `done_by`, bảng `inventory.doc_counters`, `variant_attribute_values.position` | PR chuẩn bị |
| D9 | Ảnh, xoá sản phẩm, SKU trùng | Gửi ảnh trước khi #14 xong: 422. `product_has_active_orders` N/A tới khi #24 xong. Hai danh mục sinh trùng SKU: nhảy số kế tiếp. `renderSku` theo đúng hành vi FE | #12 |
| D10 | Danh sách tồn, nhập hoàn | Gọi `catalog.getVariants` qua `index.ts`, lọc và phân trang trong bộ nhớ. Phiếu nhập hàng hoàn thuộc #16. Đơn mua nháp khi dưới ngưỡng để #35 | #16 |
| D11 | Xác thực SSE | Bearer qua `fetch` (không dùng `EventSource`); stream đóng khi token hết hạn, FE nối lại bằng token mới. Sự kiện → quyền: đơn và thanh toán `sales.order.view` (thanh toán thêm `finance.invoice.view`), tồn `inventory.stock.view`, đơn mua `purchasing.order.approve`. Không lưu lịch sử thông báo | #33, FE#15 |
| D12 | Staging | ~~`deploy/staging/compose.yaml` (api, worker, realtime, Redis, Kafka, Caddy); chạy local trước; deploy SSH chờ VPS~~ Đổi 20/10 (commerio-backend#82, FE#50): chạy trên Kubernetes (bản phân phối k3s) ở VPS, `deploy/k8s/overlays/vps`; bỏ compose của staging. FE là image riêng (`ghcr.io/da-ec-system/commerio-fe`), Deployment `fe`. FE và `/api` chung domain qua Caddy, không bật CORS (V38); `trust proxy`. DB staging Supabase; image build amd64 + arm64 đẩy GHCR. Merge vào `develop` thì CI SSH vào tài khoản `ci-deploy` chỉ gửi tag `sha-…`, VPS chạy `kubectl set image` bằng ServiceAccount chỉ có quyền đổi image; bí mật của app nằm trên VPS, CI không gửi. Seed chỉ dữ liệu P1 | #37 |
| D13 | Kubernetes, giám sát | Kustomize, thử trên Kubernetes của Docker Desktop, lên VPS dùng k3s. Prometheus + Grafana có dashboard. Migration chạy từ runner CI (V36), sửa `deploy/CLAUDE.md` | #36 |
| D14 | Schema chung, lỗi ERD tài chính | PR chuẩn bị tạo toàn bộ schema còn lại theo ERD (sales, fulfillment, channel, payment, finance, report…). `sales_invoices` bỏ unique `order_id`; `payment_vouchers` cho số âm; `payment_code` unique toàn hệ thống. #17, #24 bỏ phần schema | PR chuẩn bị, #17, #24 |
| D15 | Hàm ranh giới tiền của đơn | ~~trong module sales~~ Đổi 18/10 (A8 PR chuẩn bị): trạng thái tiền nằm ở `payment.order_payments` theo ERD, nên Thành viết ở **payment**: `initOrderPayment`, `cancelActiveLink`, `markRefundPending`, `markCodNotCollected`, `markDelivered` (fulfillment #25 gọi) và `markPaid`… (chỉ finance gọi). Sales chỉ export `getOrderForPayment`. Sales không gọi payment; link/QR do FE gọi API payment. Chiều gọi một chiều: fulfillment → finance → payment → sales; pricing → catalog; staff → access | #23, #27, #24, #25 |
| D16 | Webhook và công ty | Tìm `payment_code` toàn hệ thống bằng role chủ bảng, kiểm chữ ký bằng khoá cổng của đúng công ty, ghi dưới `withCompany`. SePay: URL webhook riêng mỗi công ty. Local dùng tunnel `cloudflared` | #27 |
| D17 | Link/QR không chờ #24 | Test trên đơn tạo bằng helper (repository của sales) | #23 |
| D18 | Báo cáo CEO | Tổng quan, lãi theo gian hàng (V28), chuỗi theo ngày, CSV. Cần `report.dashboard.view` + `finance.invoice.view`; giá vốn, lãi cần thêm `inventory.cost.view`. Bảng dựng sẵn, sự kiện chỉ là tín hiệu tính lại từ hàm tổng hợp của module nguồn | #29 |
| D19 | Đối soát sàn | Dòng khớp khi tìm được đơn, doanh thu sàn = `orders.total`, và `doanh thu − phí − vận chuyển ± điều chỉnh = tiền về`. Phiếu thu theo dòng khi bảng kê PAID, dòng âm không sinh phiếu. API tài chính của sàn giả lập do #30 thêm | #30 |
| D20 | API thanh toán, tài chính cho FE | Viết thành mục 12 trước khi code P4 | Khoa FE#9, FE#12 |

### 10.9 Quyết định khi thiết kế #7: mời bằng link, xác thực hai lớp (đề xuất 21/10/2026)

Nguồn: spec `commerio-backend/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md` mục 3 (Q13–Q19). Khang đề xuất, **chờ Thành chốt**. Hợp đồng đầy đủ ở mục 2.1 và 3.1.

| # | Điểm | Đề xuất | Kéo theo |
|---|---|---|---|
| V46 | Link gắn với email lúc nào | Lúc `verify` (OTP đúng), không phải lúc xin mã. Gõ sai email lần đầu không làm hỏng link; muốn chiếm link phải sở hữu email thật | #7, FE#3 |
| V47 | Báo `already_member`, email quản trị nền tảng ở bước nào | Ở `verify`, sau OTP. `/join/otp` trả 202 như nhau nên không dò được email nào có tài khoản | #7, FE#3 |
| V48 | Mã lỗi cho OTP | Không thêm mã: sai, hết hạn, hết lượt 422 `errors.code`; vượt giới hạn 429 `too_many_requests`. FE hiện thông điệp trong `errors.code` | #7, FE#3 |
| V49 | Sai mật khẩu khi tham gia bằng tài khoản đã có | 422 `errors.password` (như `change-password`), không 401, để interceptor của FE không gọi `refresh` | #7, FE#3 |
| V50 | `registrationToken` hết hạn | 410 `registration_expired`, tách khỏi link hết hạn (`invitation_invalid`); FE đưa về bước nhập OTP | #7, FE#3 |
| V51 | Tài khoản vừa phải đổi mật khẩu vừa chưa thiết lập 2FA | `me`, `change-password`, `2fa/setup`, `2fa/confirm`, `refresh`, `logout` gọi được với cả hai cờ (V10), làm theo thứ tự nào cũng không bế tắc | #7, FE#2 |
| V52 | Nhật ký liên kết Google lần đầu | `action: update`, `entityType` tài khoản, `after: { googleLinked: true }`, không có `company_id` (như V12). Enum `action` chỉ có `create`, `update`, `delete` (M5) | #7 |

## 11. Hợp đồng giữa module (đề xuất 18/10/2026, chốt với Khang)

> **Sửa 28/10/2026.** Module gọi nhau theo **module lớn** (`docs/17` mục 2): khác module lớn thì import `src/modules/<lớn>/index.ts`, cùng module lớn thì import `index.ts` của module con. Cột "Module cung cấp" dưới đây đọc là module con thuộc module lớn: `access`, `platform` thuộc `core`; `catalog`, `inventory` thuộc `product`; `sales` thuộc `order`; `payment`, `finance` thuộc `finance`; `channel` thuộc `channel`; `report` thuộc `insight`. Các hàm giữ hàng, xuất kho theo đơn của `inventory` (`reserve`, `release`, `issueForOrder`, `receiveReturn`) **bỏ**: giữ hàng, bàn giao, hoàn đi theo kiện (mục 19) và phiếu kiểm hàng về (mục 15). Hàm thay thế: mục 11.1.

Module gọi nhau qua hàm export ở `src/modules/<tên>/index.ts` (luật ranh giới, `backend/CLAUDE.md`). Chốt chữ ký ở đây **trước khi** bên gọi bắt đầu code, để hai người làm song song: bên cung cấp export đúng chữ ký (có thể là bản tạm ném lỗi `not_implemented`), bên gọi code và test theo đó. Đổi chữ ký sau khi chốt thì sửa mục này trong cùng PR.

Mọi hàm ghi nhận `tx` của giao dịch hiện tại qua `inTransaction()` (`AsyncLocalStorage`), không truyền tham số. Hàm của luồng trong công ty chạy dưới role `commerio_app` với `app.company_id` đã đặt.

| Module cung cấp | Hàm (đề xuất) | Ai gọi | Issue cung cấp | Trạng thái |
|---|---|---|---|---|
| shared/auth, access | `authorize(permission)` (middleware) · `withCompany(companyId, fn)` (đặt role và `app.company_id` cho giao dịch) | mọi module, worker (#38) | #8 PR1 | đề xuất |
| platform | `publishEvent({ type, aggregateId, payload })` ghi outbox trong giao dịch hiện tại · `registerConsumer(type, handler, { consumer, scope? })` chống trùng theo (`consumer`, `event_id`); `scope: 'instance'` cho consumer chạy ở mọi bản sao (realtime #33), mặc định `'shared'` | #16, #21, #25, #27, #29, #33 | #38 | đã làm (#38, PR #47) |
| catalog | `getVariants(ids)` → tên, SKU, danh mục, thuộc tính | inventory, pricing, sales, channel | #12 PR2 | đề xuất |
| inventory | `reserve(orderId, lines)` · `release(orderId)` · `issueForOrder(orderId, opts?: { actorId })` · `receiveReturn(orderId, lines, opts?: { note, actorId })`. Gọi lại an toàn: `issueForOrder` lần hai trả phiếu cũ; `receiveReturn` lần hai 409. Lỗi riêng cho bên gọi: `not_reserved` (xuất kho đơn chưa giữ hàng), `not_issued` (nhập hoàn đơn chưa xuất) | sales (#24), fulfillment (#25), channel (#21) | #16 | ~~chốt chữ ký (#16 A11, 18/10)~~ bỏ 28/10/2026, thay bằng kiện (mục 19) |
| sales | `getOrderForPayment(orderId, opts?: { lock?: 'share' })` → tổng tiền, phương thức, trạng thái, khách. `lock: 'share'` khoá dòng đơn (`FOR SHARE`) khi tạo mã; tham số tuỳ chọn, bên gọi cũ không đổi (#23, 18/10) | payment | Thành viết khung ở PR chuẩn bị; #24 giữ | chốt (D15 đổi; tham số khoá: #23 CỔNG C, 18/10) |
| payment | `initOrderPayment`, `cancelActiveLink`, `markRefundPending`, `markCodNotCollected`, `markDelivered` (fulfillment gọi) · `markPaid`, `markCodCollected`, `markRefunded`… (chỉ finance gọi) · `getOrderPayments`. Không export `createPaymentLink`: FE gọi `POST /payment/orders/:orderId/links`. Cho #25: huỷ đơn thì đổi `sales.orders` trước, gọi `cancelActiveLink` sau, cùng giao dịch (cùng thứ tự khoá với tạo mã, ngược lại PostgreSQL báo deadlock) (#23, 18/10) | fulfillment (#25), finance (#27) | #23, #27 (Thành) | chốt (D15 đổi) |
| finance | `issueInvoiceForOrder(orderId)` (gọi trong cùng giao dịch xuất kho; đơn không có dòng hàng → `AppError` 409 `order_has_no_lines`, không lập hoá đơn, #63 B16) · `recordCodCollected(orderId, amount)` | fulfillment (#25) | #27 | đề xuất |
| finance, inventory, payment, sales | `getDailyFinanceTotals({from,to})`, `getOrderCogs(ids)`, `getDailyPaymentFees({from,to})`, `getOrderChannels(ids)`; gọi trong `withCompany` | report | #29 | đã làm (#29) |
| channel | `getShops(ids)` → `{ id, shopName, platform }` | report (#29), đối soát (#30) | #29 (A6) | đã làm, báo Khang |

### 11.1 Cổng tồn theo kiện (đề xuất 28/10/2026, commerio-backend#101, chờ Khang xác nhận)

`inventory` cung cấp, `fulfillment` (#106) và yêu cầu trả (#107) gọi; bản thật và bản tạm ở #111. Hàng đang giữ nằm ở `"order".package_lines.reserved_qty`, `inventory` (lớp 2) không đọc được `order` (lớp 3), nên mọi hàm nhận dòng `{ variantId, quantity }[]`. Gọi trong giao dịch của bên gọi.

| Hàm | Việc | Ghi chú |
|---|---|---|
| `reserve(packageId, lines)` → `{ reserved: boolean }` | Giữ hàng cho một kiện | Nguyên kiện: đủ hết thì giữ, thiếu một dòng thì không giữ gì (`reserved: false`, kiện vào Thiếu hàng). Gọi lại cùng kiện không giữ hai lần (#111 chốt cách chống lặp) |
| `release(packageId, lines)` | Trả phần đang giữ | Huỷ kiện, mở kiện, đơn huỷ. Gọi lại không trả hai lần |
| `ship(packageId, lines, { actorId })` → phiếu `shipment` | Bàn giao: trừ tồn thực đúng một lần | Gọi lại cùng kiện trả phiếu cũ |
| `reverseShipment(packageId, lines, { actorId, reason })` → phiếu `shipment_reversal` | Đảo bàn giao (CEO duyệt ở #106) | |
| `receiveBack(source: { type: 'package' \| 'return_request', id }, lines)` → phiếu `return_inspection` | Kiện hoàn hoặc hàng trả về kho | Tồn chưa đổi tới khi phiếu kiểm hàng về ghi sổ (mục 15.3) |
| `availableOf(variantIds)` → `Map<variantId, number>` | Số khả dụng | Cho đẩy tồn lên sàn và chia hàng |

Chiều ngược: khi tồn thực tụt dưới số giữ hoặc khả dụng tăng, `inventory` phát `inventory.stock_changed` (đã có type, #111 phát ở mọi chỗ đổi số); `fulfillment` nghe, tự quyết kiện nào mất phần giữ hay được giữ (25 §7.4), rồi gọi `reserve`/`release`. Tạm khoá và chuyển chờ xử lý xảy ra bên trong `inventory` khi phiếu kho chuyển trạng thái, không nằm trong cổng.

### 11.2 Sự kiện vòng đời (đề xuất 28/10/2026, commerio-backend#101; Bình xác nhận phần finance nghe 29/10/2026)

Tên theo `<module phát>.<việc>` (`core/platform/domain/events.ts`). Thêm type vào `events.ts` khi issue phát làm. Tiền là chuỗi thập phân, ngày giờ ISO.

| Sự kiện | Ai phát (issue) | Payload | Ai nghe |
|---|---|---|---|
| `inventory.stock_changed` | inventory (#111) | đã có | channel đẩy tồn (#104), fulfillment chia hàng (#106) |
| `purchasing.request_submitted` | purchasing (#108, đã làm 29/10/2026; thay `purchasing.order_submitted`) | `{ requestId, number }` | thông báo người có `purchasing.request.approve` |
| `purchasing.goods_receipt_posted` | purchasing (#109) | `{ receiptId, requestId, lines: { variantId, accepted, defective }[] }` | báo cáo |
| `fulfillment.package_shipped` | fulfillment (#106) | `{ packageId, orderId, lines: { variantId, quantity, unitCost }[] }` | báo cáo |
| `fulfillment.package_delivered` | fulfillment (#106) | `{ packageId, orderId, shopId, deliveredAt, lines: { variantId, quantity, unitPrice, unitCost: string \| null }[], platformSubsidy, shippingIncome, shippingCost }` | finance sổ tiền (#116) |
| `fulfillment.package_delivery_failed` | fulfillment (#106) | `{ packageId, orderId, reason }` | thông báo |
| `fulfillment.package_returned` | fulfillment (#106) | `{ packageId, orderId, shopId, returnedAt }` | finance sổ tiền (#116) |
| `fulfillment.package_lost` | fulfillment (#106) | `{ packageId, orderId, claimCode }` | thông báo |
| `sales.order_cancelled` | sales (#105) | `{ orderId, by: 'shop' \| 'marketplace' }` | finance (#117) |
| `sales.return_refunded` | sales (#107) | `{ returnRequestId, orderId, shopId, refundAmount, refundedAt }` | finance sổ tiền (#116) |
| `inventory.return_inspected` | inventory (#112), chỉ phiếu kiểm hàng về có nguồn `return_request` | `{ inspectionId, orderId, shopId, inspectedAt, lines: { variantId, resellable, unitCost: string \| null }[] }` | finance sổ tiền (#116) |
| `finance.fee_config_activated` | finance (#118) | `{ configVersionId, kind, shopId, effectiveFrom, supersededId }` | channel tính lại giá (#104) |

**Phần finance nghe** (Bình, 29/10/2026; `25` §10.1, §10.2):
- `package_delivered` mang đủ số để ghi sổ mà không gọi lại module đơn: `unitPrice` là giá sau voucher shop, `unitCost` là giá vốn lưu trên dòng kiện lúc bàn giao (`25` §7.1), `null` khi dòng kiện không có giá vốn (dưới); `platformSubsidy` (voucher sàn, freeship sàn), `shippingIncome` (ship khách trả), `shippingCost` (ship shop chịu) là số của kiện, không có thì `"0"`. `package_shipped` vì vậy finance không cần nghe.
- `package_returned` bỏ `returnFee`: phí khi hoàn ước tính theo cấu hình phí của gian hàng (#118), số thật lấy từ quyết toán.
- `package_lost` finance không nghe: bồi thường không ước tính, chỉ ghi khi có quyết toán (#117).
- `sales.return_received` tách hai: `sales.return_refunded` (khi tiền hoàn cho khách: `refund_only` duyệt, hoặc đã nhận hàng trả) ghi hoàn tiền khách; `inventory.return_inspected` (phiếu kiểm hàng về ghi sổ) ghi giảm giá vốn phần bán lại được (`resellable`).
- `return_inspected` chỉ phát cho phiếu kiểm hàng về có nguồn `return_request` (yêu cầu trả, `25` §9). Kiện hoàn (`returned`, chưa giao được; `25` §7.3, §8.3) cũng sinh phiếu kiểm hàng về nhưng **không phát**: kiện hoàn chưa từng có dòng `cogs` (`cogs` chỉ ghi lúc `delivered`, `package_returned` không mang giá vốn), ghi `cogs_reversal` cho nó sẽ giảm một khoản giá vốn chưa ghi và làm lãi đơn cao giả (góp ý 29/10/2026 ở Documents#14, commerio-backend#143).
- `unitCost: null`: kiện bàn giao **trước mốc kết nối** (`25` §6.1 bước 4) chỉ được lưu, không qua `ship`, nên dòng kiện không có giá vốn; sàn báo giao xong thì `package_delivered` vẫn phát với `unitCost: null` cho các dòng đó. Finance không ghi `cogs` cho dòng `null` và đánh dấu lãi đơn thiếu giá vốn (`costMissing`, §21.1). Không lấy giá vốn bình quân lúc giao xong: bình quân lúc đó khác giá vốn lúc hàng rời kho (commerio-backend#143). Hàng trả từ dòng đó cũng mang `unitCost: null` trong `return_inspected` và không ghi `cogs_reversal` (inventory nhập lại tồn theo giá vốn bình quân, `25` §7.1, việc đó không vào sổ tiền). **Đề xuất ở Documents#14, chờ Bình và Thành chốt.**
- Sổ tiền ghi mỗi nguồn một lần: phát lại sự kiện không ghi trùng.

**Còn phải chốt cùng mục này** (từ bản soát P0–P2 ngày 18/10/2026):
- ~~#38: topic, ngữ cảnh công ty ở worker, V40, cột outbox~~ đã chốt ở mục 10.8 (D4–D7).
- ~~ERD tài chính~~ đã chốt D14, sửa trong PR chuẩn bị (không còn ở #23 PR1): `sales_invoices` bỏ unique `order_id` (chứng từ đảo cùng đơn); `payment_vouchers` cho phép số tiền âm của chứng từ đảo; `payment_code` unique toàn hệ thống (webhook đến không mang công ty).
- API thanh toán và tài chính cho FE#9, FE#12: đã có ở mục 12 (D20).

## 12. Thanh toán và tài chính — UC-PF-01, 03..07, 09..11, UC-RP-01, 02 (FE#9, FE#12, FE#13; commerio-backend#23, #27, #29, #30)

> **Sẽ viết lại (28/10/2026).** Sổ tiền theo đơn, trạng thái tiền của đơn, đối soát theo sàn, phiên bản cấu hình phí và thuế viết lại ở commerio-backend#116–#118. Phần dưới là mô hình chứng từ đang chạy.

> Thành chốt 18/10/2026 theo D20 (mục 10.8): các đề xuất của bản nháp được duyệt hết, trừ bộ lọc `paymentStatus` ở sales (thay bằng R1 dưới đây); điều chỉnh theo PR chuẩn bị CB-3 (A8: hàm trạng thái tiền ở payment, fulfillment gọi; R1; R2). Nguồn: bản soát P0–T2 của #23, #27, #29, #30 (`.claude/issues/backend-*/audit.md`), D14–D19 (mục 10.8), `Documents/14` mục 3.9, `Documents/19` (D11, D17–D22), ERD `Documents/erd/commerio-core.dbml` và `commerio-mo-rong.dbml`, `Documents/04`, `Documents/12` §7 (viết theo kiến trúc cũ, chỉ dùng phần mô tả API sàn), đặc tả UC trong `report/sections/uc/`. FE chưa có mock thanh toán, tài chính, báo cáo (`FE/src/mocks/handlers.ts` trên `origin/develop` `3bbb870`, đọc 18/10/2026). Khoa làm mock theo mục này; đổi hợp đồng thì sửa mục này trước.
>
> Cột **Trạng thái**: `Đã chốt (Dxx)` là quyết định đã có ở mục 10.8; `Đề xuất` là chờ Khoa (FE) và Khang (phần gọi từ sales, fulfillment) gật.

### 12.0 Mã UC

Mục này dùng mã của `Documents/14`. Báo cáo (`report/sections/uc/`) và tiêu đề issue backend đánh số khác từ PF-02 trở đi (Documents/14 thêm UC-PF-02 "Khách trả tiền"). Mục 8 dùng mã `Documents/14`.

| `Documents/14` | Báo cáo, issue | Tên | Issue BE | FE |
|---|---|---|---|---|
| UC-PF-01 | UC-PF-01 | Tạo, gửi mã QR hoặc link thanh toán | #23 | FE#9 |
| UC-PF-02 | (không có) | Khách trả tiền (ngoài hệ thống) | — | — |
| UC-PF-03 | UC-PF-02 | Nhận kết quả thanh toán (webhook, tra cứu quá hạn) | #27 | FE#9 (trạng thái), FE#12 (giao dịch) |
| UC-PF-04 | UC-PF-03 | Xác nhận đã nhận tiền COD | #27 | FE#12 |
| UC-PF-05 | UC-PF-04 | Lập phiếu chi | #27 | FE#12 |
| UC-PF-06 | UC-PF-05 | Hoàn tiền cho khách | #27 | FE#12 |
| UC-PF-07 | UC-PF-06 | Xử lý khoản thu chưa khớp | chưa có issue (soát #27 đề xuất gộp vào #27) | FE#12 |
| UC-PF-08 | UC-PF-07 | Ghi nhận hoá đơn nhà cung cấp | chưa có issue, đi với #35 ("Sau") | — (ngoài mục này) |
| UC-PF-09 | UC-PF-08 | Lập chứng từ đảo | chưa có issue (soát #27 đề xuất mở issue P5) | FE#12 |
| UC-PF-10 | UC-PF-09 | Đối soát tiền sàn | #30 | FE#13 |
| UC-PF-11 | UC-PF-10 | Cấu hình khoá kết nối cổng thanh toán | #23 | FE#9 |
| UC-RP-01, 02 | UC-RP-01, 02 | Xem báo cáo, xuất tệp | #29 | FE#13 |

Hoá đơn bán tự sinh khi xuất kho (QT-39) không có UC; #27 làm, FE#12 chỉ xem.

### 12.1 Quy ước riêng của mục này

Mọi quy ước mục 1 giữ nguyên (C1–C6, V1, V5–V8). Bổ sung:

| # | Điểm | Đề xuất | Trạng thái |
|---|---|---|---|
| T1 | Kiểu tiền | Như G1, V29: **số nguyên đồng, JSON number**; DB `numeric(18,2)`, BE tính bằng `decimal.js`. Mục 1 chưa có dòng riêng cho kiểu tiền; G1 (bảng giá) và V29 (giá vốn) đã chốt số nguyên, nên mục này theo đó, không dùng chuỗi thập phân. Chứng từ đảo mang số âm (D14). Tổng đơn có phần lẻ đồng thì không tạo được mã thanh toán (409 `payment_not_allowed`) | Đề xuất (theo G1, V29) |
| T2 | Số chứng từ | Hoá đơn `HD-000001`, phiếu thu `PT-000001`, phiếu chi `PC-000001`; đánh số riêng theo công ty, dùng `inventory.doc_counters` hoặc bảng đếm cùng kiểu (D8, V32). Chứng từ đảo cũng lấy số mới cùng loại | Đề xuất |
| T3 | Mã thanh toán (`paymentCode`) | `CM` + 10 ký tự base32 không dễ nhầm (bỏ `0 O 1 I L`), sinh ngẫu nhiên, **unique toàn hệ thống** (D14). Dùng làm `vnp_TxnRef`, MoMo `orderId`, hậu tố ZaloPay `app_trans_id` (`yymmdd_<code>`, ngày giờ VN), nội dung chuyển khoản VietQR | Mã unique toàn hệ thống: Đã chốt (D14); định dạng: Đề xuất |
| T4 | Khoá cổng là bí mật | API **không bao giờ trả lại khoá**. Mỗi ô khoá chỉ trả `{ last4 }` (4 ký tự cuối); `configured` cho biết đã cấu hình chưa. Không ghi giá trị khoá vào nhật ký thao tác, log, Problem Details, `current` của 409 | Đã chốt |
| T5 | Cổng | `vnpay`, `momo`, `zalopay`, `vietqr`; VietQR nhận kết quả qua SePay. Chỉ sandbox (MoMo, ZaloPay khoá mẫu; VNPay đăng ký `devreg`; SePay Test mode) | Đã chốt (D16) |
| T6 | Webhook | Đường dẫn dưới `/api/v1/payment/webhooks/*`, **không cần token, không kiểm quyền người dùng**, không bị chặn bởi phân hệ tắt hay công ty bị khoá (V20). Xác thực bằng chữ ký của cổng (SePay: API key). Phản hồi theo định dạng của từng cổng, không dùng Problem Details | Đã chốt (D16) |
| T7 | Quyền xem số tài chính | Hoá đơn, phiếu thu, phiếu chi, khoản thu chưa khớp, đối soát: `finance.invoice.view`. Thao tác ghi tiền: `finance.voucher.create`. Chứng từ đảo: `finance.reversal.create`. Báo cáo: `report.dashboard.view` **và** `finance.invoice.view`; giá vốn, lãi thêm `inventory.cost.view`, thiếu thì trả `null` (như K3) và tệp CSV bỏ cột | Đã chốt (D18) |
| T8 | Thông tin đơn trong danh sách tài chính | Mọi dòng có tham chiếu đơn trả `order: { id, code, customerName } \| null`; finance lấy qua `sales.getOrderForPayment` / hàm đọc của sales, không join chéo schema | Đề xuất |

### 12.2 Trạng thái và máy trạng thái

**Trạng thái thanh toán của đơn** — `payment.order_payments.status` (`PaymentStatus`, QT-34). Đơn sàn không có dòng `order_payments` (D11: `payment_method` để trống; sàn thu hộ, tiền về qua đối soát).

| Giá trị | Nghĩa |
|---|---|
| `unpaid` | Đơn trả trước, chưa thu |
| `paid` | Đơn trả trước, đã có phiếu thu |
| `cod_pending` | Đơn COD, chờ đơn vị vận chuyển chuyển tiền về |
| `cod_collected` | Đơn COD, đã xác nhận nhận tiền |
| `not_collected` | Đơn COD giao không thành công, không thu (kết thúc) |

| Từ | Sang | Khi nào | Ai làm |
|---|---|---|---|
| (tạo đơn) | `unpaid` / `cod_pending` | Tạo đơn trả trước / COD (đơn hộp thư, đơn tạo tay) | fulfillment #25 gọi `payment.initOrderPayment` khi xác nhận đơn; payment tự tạo dòng nếu Sale tạo mã trước đó (A8). Giữa lúc tạo và xác nhận, `GET /payment/orders/:orderId` trả trạng thái suy từ đơn, không 404 (404 chỉ cho đơn sàn) |
| `unpaid` | `paid` | Webhook, tra cứu quá hạn hoặc SePay báo đủ tiền đúng mã; hoặc gán khoản thu chưa khớp | #27 (webhook, worker); `POST /finance/unmatched-receipts/:id/assign` |
| `paid` | `unpaid` | Đảo phiếu thu của đơn | `POST /finance/receipts/:id/reverse` |
| `cod_pending` | `cod_collected` | Xác nhận COD | `POST /finance/cod-confirmations` |
| `cod_pending` | `not_collected` | Đơn COD giao không thành công | fulfillment #25 gọi hàm ranh giới (T30) |
| `cod_collected` | `cod_pending` | Đảo phiếu thu COD | `POST /finance/receipts/:id/reverse` |

**Trạng thái hoàn tiền** — `payment.order_payments.refund_status` (`RefundStatus`):

| Từ | Sang | Khi nào | Ai làm |
|---|---|---|---|
| (tạo đơn) | `none` | | |
| `none` | `pending_refund` | Huỷ đơn đang `paid` | sales/fulfillment #25 gọi hàm ranh giới (T30) |
| `pending_refund` | `refunded` | Ghi sổ phiếu chi `customer_refund` của đơn | `POST /finance/refunds` hoặc `POST /finance/payment-vouchers/:id/post` |
| `refunded` | `pending_refund` | Đảo phiếu chi hoàn tiền | `POST /finance/payment-vouchers/:id/reverse` |

**Mã thanh toán** — `payment.payment_links.status` (`LinkStatus`). Mỗi đơn tối đa một mã `active` (D21).

| Từ | Sang | Khi nào |
|---|---|---|
| (tạo) | `active` | `POST /payment/orders/:orderId/links` |
| `active` | `paid` | Giao dịch của mã thành công |
| `active` | `expired` | Quá `expiresAt` và tra cứu cổng chưa trả; hoặc Sale tạo lại mã (mã cũ đã quá hạn) |
| `active` | `cancelled` | Huỷ đơn (QT-36). Không gọi cổng: cả ba cổng không có API huỷ đơn chưa trả (#23, 18/10) |
| `expired` | `paid` | Tiền về muộn cho mã đã hết hạn, đơn vẫn `unpaid`, đủ tiền (T15) |

**Giao dịch cổng** — `payment.payment_transactions.status` (`TxnStatus`, D19): `pending` → `succeeded` \| `failed` \| `needs_review`. Ghi một lần theo kết quả cổng, không quay lại. `source` (`TxnSource`): `webhook`, `query` (tra cứu quá hạn), `sepay`.

**Chứng từ** (hoá đơn, phiếu thu, phiếu chi):

| Loại | Trạng thái | Chuyển |
|---|---|---|
| Hoá đơn bán (`InvoiceStatus`) | `posted`, `reversed` | sinh `posted` khi xuất kho; `posted` → `reversed` khi lập hoá đơn đảo |
| Phiếu thu (`VoucherStatus`) | `posted`, `reversed` (không có nháp) | sinh `posted`; `posted` → `reversed` |
| Phiếu chi (`VoucherStatus`) | `draft`, `posted`, `reversed` | `draft` → `posted` (ghi sổ); `draft` xoá được; `posted` → `reversed` |
| Chứng từ đảo | luôn `posted` | không đảo được chứng từ đảo |

**Khoản thu chưa khớp** — `finance.unmatched_receipts` (`UnmatchedStatus`, `UnmatchedReason`):

| Từ | Sang | Khi nào |
|---|---|---|
| (tạo) | `open` | Tiền về không có mã (`no_payment_code`), lệch số tiền (`amount_mismatch`), đơn đã huỷ (`order_cancelled`) |
| `open` | `assigned` | Gán vào đơn (sinh phiếu thu `source=unmatched_assignment`) |
| `open` | `refunded` | Ghi sổ phiếu chi `unmatched_refund` |
| `assigned` / `refunded` | `open` | Đảo phiếu thu gán / phiếu chi hoàn lại (UC-PF-09) |

**Dòng đối soát** — `finance.settlement_lines.match_status` (`MatchStatus`): `matched`, `discrepancy`, `refund_tagged`. Gán lúc khớp; `discrepancy` lý do `order_not_found` được khớp lại ở lần chạy sau (T26).

### 12.3 Hợp đồng API — cổng và mã thanh toán (#23; FE#9)

Lỗi chung cho mọi API có token (không nhắc lại ở từng dòng): 401 thiếu hoặc hết token; 403 `forbidden` thiếu quyền; 403 `company_not_selected`; 404 `not_found` bản ghi không có hoặc của công ty khác (C4, V1); 422 `validation_failed` có `errors` theo ô (C1).

| Method | Đường dẫn | Quyền | Vào | Ra | Lỗi riêng | BE / FE |
|---|---|---|---|---|---|---|
| GET | `/payment/gateways` | `payment.gateway.manage` hoặc `payment.link.create` | — | Mảng 4 phần tử, thứ tự `vnpay, momo, zalopay, vietqr`. Có `payment.gateway.manage`: `GatewayConfig`. Chỉ có `payment.link.create`: `{ gateway, configured }` | — | #23 PR2 / FE#9 màn Cổng thanh toán; hộp chọn cổng khi tạo mã |
| PUT | `/payment/gateways/:gateway` | `payment.gateway.manage` | `{ credentials: GatewayCredentialsInput, version }`; gửi **đủ** các ô của cổng (T11) | 200 `GatewayConfig` (đã che) | 409 `version_conflict` kèm `current` (đã che); 422 `errors["credentials.<ô>"]`; 404 khi `:gateway` không thuộc 4 cổng | #23 PR2 / FE#9 màn Cổng thanh toán |
| POST | `/payment/orders/:orderId/links` | `payment.link.create` | `{ gateway }` | 201 `PaymentLink` mới; **200** `PaymentLink` đang `active` nếu đơn đã có mã còn hạn (kể cả cổng khác, UC-PF-01 ngoại lệ b4) | 409 `payment_not_allowed` (đơn COD, đơn sàn, đã `paid`, đơn huỷ, tổng có phần lẻ, ngoài hạn mức MoMo 1.000–50.000.000 đ gồm hai đầu (#23, 18/10)); 422 `gateway_not_configured` kèm `errors.gateway`; 502 `gateway_unavailable` (cổng lỗi, quá 10 s, từ chối khoá; MoMo khuyên timeout tối thiểu 30 s, vẫn giữ 10 s (#23, 18/10)) | #23 PR3 / FE#9 hộp Thanh toán ở chi tiết đơn |
| GET | `/payment/orders/:orderId` | `sales.order.view` | — | `OrderPayment` | 404 đơn không có `order_payments` (đơn sàn) | #23 PR3 / FE#9 hộp Thanh toán |
| GET | `/payment/transactions?page&pageSize&gateway&status&from&to&search` | `payment.transaction.view` | `search` khớp `paymentCode`, `gatewayTxnId`, mã đơn | `{ items: PaymentTransaction[], total, page, pageSize }`, mới nhất trước | — | #27 / FE#12 tab Giao dịch cổng |
| GET | `/payment/transactions/:id` | `payment.transaction.view` | — | `PaymentTransaction` + `rawPayload` (đã bỏ chữ ký) | — | #27 / FE#12 |

Không có API xoá cấu hình cổng, huỷ mã bằng tay, hay tạo mã cho đơn sàn (UC không có).

### 12.4 Webhook của cổng (#27)

Không token, không quyền người dùng (T6). Mọi webhook làm theo D16: (1) lấy `paymentCode` từ payload (SePay: lấy công ty từ `receiverKey`); (2) tìm `payment_links` theo mã **toàn hệ thống** bằng role chủ bảng; (3) lấy khoá cổng của đúng công ty, kiểm chữ ký — sai thì dừng, **không ghi gì vào DB**, chỉ log `warn`; (4) mở giao dịch dưới `withCompany`: ghi `webhook_events` (chống trùng theo `event_key`), `payment_transactions`, phiếu thu, đổi `order_payments` và `payment_links`, outbox `payment.succeeded` — một giao dịch.

| Method | Đường dẫn | Xác thực | Khoá chống trùng (`event_key`) | Phản hồi cho cổng | Ghi chú |
|---|---|---|---|---|---|
| GET | `/payment/webhooks/vnpay?vnp_*` | `vnp_SecureHash` HMAC-SHA512 trên query đã sắp xếp, khoá `hashSecret` của công ty | `vnp_TransactionNo` | HTTP 200 JSON `{ RspCode, Message }`: `00` đã ghi (kể cả lệch tiền đã vào khoản thu chưa khớp, T16), `01` không tìm thấy mã, `02` đã xử lý trước đó, `97` sai chữ ký, `99` lỗi khác | IPN. `vnp_Amount` chia 100 trước khi so. `vnp_ResponseCode ≠ 00` → giao dịch `failed`, đơn không đổi |
| POST | `/payment/webhooks/momo` | `signature` HMAC-SHA256 trên chuỗi `key=value&…` theo tài liệu MoMo, khoá `secretKey` | `transId` | HTTP 204 không body khi đã ghi hoặc đã xử lý; 400 khi sai chữ ký hoặc không tìm thấy mã | `orderId` = `paymentCode`; `resultCode ≠ 0` → `failed` |
| POST | `/payment/webhooks/zalopay` | body `{ data, mac, type }`, `mac` = HMAC-SHA256(`data`, `key2`) | `zp_trans_id` trong `data` | HTTP 200 `{ return_code, return_message }`: `1` đã ghi, `2` đã xử lý, `-1` sai `mac`, `0` lỗi khác (ZaloPay gửi lại) | `paymentCode` lấy từ `app_trans_id` (`yymmdd_<code>`) |
| POST | `/payment/webhooks/sepay/:receiverKey` | `:receiverKey` xác định công ty; header `Authorization: Apikey <sepayApiKey>` so với khoá đã lưu | `id` của SePay | HTTP 200 `{ "success": true }` khi đã ghi, đã xử lý, hoặc bỏ qua tiền ra (`transferType = "out"`); 401 `{ "success": false }` sai key; 404 `receiverKey` không có | `paymentCode` tìm trong `code` hoặc `content` (regex `CM[A-HJ-NP-Z2-9]{10}`). Không có mã → khoản thu chưa khớp `no_payment_code` của công ty đó |

Trang trả về cho trình duyệt của khách (`vnp_ReturnUrl`, MoMo `redirectUrl`, ZaloPay `redirecturl`) là một trang tĩnh của FE (`/thanh-toan/ket-qua`), chỉ báo "đã nhận yêu cầu"; BE không xử lý kết quả ở đường này vì chỉ IPN được tin (`Documents/04` §2). Biến `PUBLIC_WEB_URL` là tuỳ chọn (PR #70): khi đặt, trang khách quay về sau thanh toán là `<PUBLIC_WEB_URL>/thanh-toan/ket-qua` trên domain FE; không đặt thì URL dựng từ origin của `PUBLIC_API_URL`. Máy dev (FE ở :5173) nên đặt biến này.

Cho #27: VNPay khai IPN URL theo merchant, không gửi theo từng request, nên `GatewayConfig` của `vnpay` có lẽ cũng cần `webhookUrl` để Admin dán sang VNPay như SePay (#23, 18/10; chốt khi #27 lập plan).

Tra cứu quá hạn (UC-PF-03, bộ hẹn giờ): vòng lặp mỗi 60 s trong `worker`, giữ advisory lock, tra mã `active` đã quá hạn không quá 24 giờ; kết quả ghi như webhook với `source=query`. Không có API.

### 12.5 Hợp đồng API — tài chính (#27; FE#12)

| Method | Đường dẫn | Quyền | Vào | Ra | Lỗi riêng | BE / FE |
|---|---|---|---|---|---|---|
| GET | `/finance/invoices?page&pageSize&status&from&to&search` | `finance.invoice.view` | `search` khớp số hoá đơn, mã đơn, tên khách; `from`/`to` theo `issuedAt` (C6) | Trang `InvoiceSummary` | — | #27 / FE#12 tab Hoá đơn |
| GET | `/finance/invoices/:id` | `finance.invoice.view` | — | `Invoice` (kèm `lines`) | — | #27 / FE#12 |
| GET | `/finance/receipts?page&pageSize&source&status&from&to&search&orderId` | `finance.invoice.view` | `source` ∈ `ReceiptSource` | Trang `Receipt` | — | #27 / FE#12 tab Phiếu thu |
| GET | `/finance/receipts/:id` | `finance.invoice.view` | — | `Receipt` | — | #27 / FE#12 |
| GET | `/finance/payment-vouchers?page&pageSize&purpose&status&from&to&search` | `finance.invoice.view` | `from`/`to` theo `paidOn` | Trang `PaymentVoucher` | — | #27 / FE#12 tab Phiếu chi |
| GET | `/finance/payment-vouchers/:id` | `finance.invoice.view` | — | `PaymentVoucher` | — | #27 / FE#12 |
| POST | `/finance/payment-vouchers` | `finance.voucher.create` | `{ purpose, orderId?, unmatchedReceiptId?, amount, paidOn, note }`; đúng một chứng từ gốc theo `purpose` | 201 `PaymentVoucher` `draft` | 422 `errors.purpose` khi `supplier_payment` (UC-PF-08 chưa làm); `errors.orderId` / `errors.unmatchedReceiptId` khi thiếu, sai loại hoặc không còn cần chi; `errors.amount` khi ≤ 0, không nguyên, hoặc khác số phải hoàn (T19); `errors.paidOn`, `errors.note` | #27 / FE#12 form Lập phiếu chi |
| PUT | `/finance/payment-vouchers/:id` | `finance.voucher.create` | `{ amount, paidOn, note, version }` (không đổi `purpose`, chứng từ gốc) | 200 `PaymentVoucher` | 409 `not_draft`; 409 `version_conflict` kèm `current`; 422 như POST | #27 / FE#12 |
| DELETE | `/finance/payment-vouchers/:id?version=` | `finance.voucher.create` | — | 204 | 409 `not_draft`; 409 `version_conflict`; 422 `errors.version` (V8) | #27 / FE#12 |
| POST | `/finance/payment-vouchers/:id/post` | `finance.voucher.create` | `{ version }` | 200 `PaymentVoucher` `posted`; cập nhật chứng từ gốc (đơn → `refunded`, khoản thu → `refunded`) cùng giao dịch | 409 `not_draft`; 409 `version_conflict`; 409 `already_processed` (đơn đã hoàn, khoản đã xử lý, kèm `detail` số phiếu đã có) | #27 / FE#12 |
| GET | `/finance/cod-orders?page&pageSize&status&from&to&search` | `finance.invoice.view` | `status` ∈ `cod_pending` (mặc định), `cod_collected`, `not_collected`; `from`/`to` theo ngày giao | Trang `CodOrder` | — | #27 / FE#12 tab COD |
| POST | `/finance/cod-confirmations` | `finance.voucher.create` | `{ orderIds: string[] }` (1–100, không trùng) | 200 `{ receipts: [{ orderId, receipt: { id, number } }] }` | 409 `payment_state_changed` kèm `orders: [{ orderId, code, status }]` các đơn không còn `cod_pending` — **cả lô không đổi** (T18); 422 `errors.orderIds` | #27 / FE#12 tab COD |
| GET | `/finance/refunds?page&pageSize&status&search` | `finance.invoice.view` | `status` ∈ `pending_refund` (mặc định), `refunded` | Trang `RefundItem` | — | #27 / FE#12 tab Cần hoàn tiền |
| POST | `/finance/refunds` | `finance.voucher.create` | `{ orderId, paidOn, note }` | 201 `PaymentVoucher` `customer_refund` đã `posted`, `amount` = số đã thu (BE tự điền); đơn sang `refunded` cùng giao dịch | 409 `already_processed` (đơn vừa được người khác hoàn, kèm số phiếu chi); 409 `payment_state_changed` (đơn không ở `pending_refund`) kèm `current: OrderPayment` | #27 / FE#12 |
| GET | `/finance/unmatched-receipts?page&pageSize&status&reason&from&to&search` | `finance.invoice.view` | `status` mặc định `open`; `search` khớp nội dung chuyển khoản | Trang `UnmatchedReceipt` | — | #27 hoặc issue PF-07 / FE#12 tab Khoản thu chưa khớp |
| POST | `/finance/unmatched-receipts/:id/assign` | `finance.voucher.create` | `{ orderId, version }` | 200 `{ unmatchedReceipt, receipt }`; đơn sang `paid` cùng giao dịch | 409 `already_processed` (khoản không còn `open`) kèm `current`; 409 `version_conflict`; 409 `payment_state_changed` (đơn không `unpaid`, hoặc đã huỷ) kèm `current: OrderPayment`; 422 `amount_mismatch` (số tiền khác tổng đơn) kèm `errors.orderId` | như trên |
| POST | `/finance/unmatched-receipts/:id/refund` | `finance.voucher.create` | `{ paidOn, note, version }` | 201 `PaymentVoucher` `unmatched_refund` đã `posted`, `amount` = số tiền khoản thu; khoản sang `refunded` | 409 `already_processed`; 409 `version_conflict` | như trên |
| POST | `/finance/invoices/:id/reverse` | `finance.reversal.create` | `{ reason, version }` | 201 `Invoice` đảo (dòng và tổng âm, `reversalOf`); gốc sang `reversed` | 409 `already_reversed`; 409 `version_conflict`; 409 `not_reversible` (chứng từ là chứng từ đảo); 422 `errors.reason` | chưa có issue (UC-PF-09) / FE#12 nút Lập chứng từ đảo |
| POST | `/finance/receipts/:id/reverse` | `finance.reversal.create` | `{ reason, version }` | 201 `Receipt` đảo (`amount` âm); gốc `reversed`; đơn về `unpaid` / `cod_pending`; phiếu thu từ khoản chưa khớp thì khoản về `open` | như trên | như trên |
| POST | `/finance/payment-vouchers/:id/reverse` | `finance.reversal.create` | `{ reason, version }` | 201 `PaymentVoucher` đảo (`amount` âm); gốc `reversed`; hoàn tiền thì đơn về `pending_refund`; hoàn khoản chưa khớp thì khoản về `open` | như trên; 409 `not_posted` (phiếu nháp) | như trên |

### 12.6 Hợp đồng API — đối soát tiền sàn (#30; FE#13)

Cần phân hệ Channel bật, thiếu thì 403 `module_disabled` (M4).

| Method | Đường dẫn | Quyền | Vào | Ra | Lỗi riêng | BE / FE |
|---|---|---|---|---|---|---|
| GET | `/finance/settlements?page&pageSize&shopId&paymentStatus&from&to` | `finance.invoice.view` | `from`/`to` theo `statementTime` (C6) | Trang `SettlementStatement`, mới nhất trước | 403 `module_disabled` | #30 / FE#13 màn Đối soát, danh sách bảng kê |
| GET | `/finance/settlements/:id` | `finance.invoice.view` | — | `SettlementStatement` | 403 `module_disabled` | #30 / FE#13 |
| GET | `/finance/settlement-lines?page&pageSize&statementId&matchStatus&shopId&orderId&from&to` | `finance.invoice.view` | Lọc theo bảng kê, trạng thái khớp, đơn; không có `statementId` thì lọc theo `statementTime` | Trang `SettlementLine` | 403 `module_disabled` | #30 / FE#13 bảng dòng, tab Chênh lệch, nhãn "sàn đã hoàn" ở chi tiết đơn |
| POST | `/finance/settlements/run` | `finance.voucher.create` | `{ shopId? }`; trống là mọi gian hàng đã kết nối | 202 `{ startedAt }`; worker chạy như bộ hẹn giờ | 409 `run_in_progress`; 403 `module_disabled`; 422 `errors.shopId` (gian hàng đã ngắt) | #30 / FE#13 nút Đối soát ngay (demo) |

Gắn nhãn hoàn tiền là tự động khi khớp (UC-PF-10), không có API gắn tay. Màn đơn đọc nhãn qua `GET /finance/settlement-lines?orderId=` (người có `finance.invoice.view`) hoặc qua trường do sales trả (T27).

### 12.7 Hợp đồng API — báo cáo CEO (#29; FE#13)

Quyền: `report.dashboard.view` **và** `finance.invoice.view` (D18); `cogs`, `profit` cần thêm `inventory.cost.view`, thiếu thì `null`. Phân hệ Report tắt: 403 `module_disabled`. `from`, `to` dạng `yyyy-mm-dd` theo giờ VN (C6). Thiếu cả hai: 30 ngày gần nhất tính đến hôm nay. Chỉ có `to`: 30 ngày tính tới `to`. Chỉ có `from`: tới hôm nay (`from` sau hôm nay → 422 `errors.from`). `to` ở tương lai được nhận, ngày tương lai trả 0. Tối đa 366 ngày (quá → 422 `errors.to`); `from > to` → 422 `errors.from`. Phân hệ Report tắt: 403 `module_disabled`, kiểm trước `forbidden`.

| Method | Đường dẫn | Quyền | Vào | Ra | Lỗi riêng | BE / FE |
|---|---|---|---|---|---|---|
| GET | `/report/overview?from&to` | như trên | — | `ReportFigures` của cả công ty + `{ from, to, asOf }` | 403 `module_disabled`; 422 | #29 / FE#13 Tổng quan, thẻ số |
| GET | `/report/shops?from&to` | như trên | — | `{ from, to, asOf, items: ShopFigures[], total: ReportFigures }`; không phân trang | như trên | #29 / FE#13 bảng lãi theo gian hàng |
| GET | `/report/daily?from&to&shopId&source` | như trên | `source` ∈ `marketplace`, `inbox`, `manual`; `shopId` chỉ hợp lệ với `marketplace`; `shopId` không kèm `source` được hiểu là `marketplace`; `shopId` kèm `source` khác `marketplace` → 422 `errors.shopId` | `{ from, to, asOf, items: (ReportFigures & { day })[] }`, đủ mọi ngày trong khoảng, ngày không có số trả 0 | như trên; 422 `errors.shopId` | #29 / FE#13 biểu đồ theo ngày |
| GET | `/report/export?report&from&to&shopId&source` | như trên **và** `report.dashboard.export` | `report` ∈ `overview`, `shops`, `daily`; `format` chỉ có CSV nên không cần tham số | 200 `text/csv; charset=utf-8`, UTF-8 có BOM, `Content-Disposition: attachment; filename="bao-cao-<report>-<from>-<to>.csv"`; cột theo `ReportFigures`, thiếu `inventory.cost.view` thì bỏ cột `cogs`, `profit`; tiêu đề cột CSV bằng tiếng Việt; `shops` có dòng "Tổng" cuối; `feesPending` ghi `có`/`không`; ô chữ bắt đầu bằng `= + - @`, Tab, CR được thêm dấu nháy | như trên; 422 `errors.report` khi thiếu hoặc sai `report` | #29 / FE#13 nút Xuất CSV |

### 12.8 Kiểu dữ liệu

Tiền là số nguyên đồng (T1). Thời điểm là chuỗi ISO 8601 có múi giờ; ngày là `yyyy-mm-dd`. `UserRef = { id, name }`. `OrderRef = { id, code, customerName }`. `DocRef = { id, number }`.

| Kiểu | Trường |
|---|---|
| `Gateway` | `'vnpay' \| 'momo' \| 'zalopay' \| 'vietqr'` |
| `GatewayCredentialsInput` | `vnpay`: `{ tmnCode, hashSecret }` · `momo`: `{ partnerCode, accessKey, secretKey }` · `zalopay`: `{ appId, key1, key2 }` · `vietqr`: `{ bankBin, accountNo, accountName, sepayApiKey }` |
| `GatewayConfig` | `gateway`, `configured: boolean`, `version` (chưa cấu hình: `0`, như V33), `updatedAt \| null`, `updatedBy: UserRef \| null`, `credentials: { [ô]: { last4 } } \| null` (null khi chưa cấu hình; hoặc khi đã cấu hình mà khoá đã lưu không giải mã được, vd đổi `PAYMENT_CREDENTIALS_KEY` hay bản mã hỏng: lúc đó `configured: true`, `version` thật, `display: null`, `webhookUrl` giữ nguyên; FE hiện "Khoá đã lưu không đọc được, nhập lại khoá" và gửi `PUT` với `version` đó như lưu lại bình thường, #63 B6), `display: { bankBin, bankName, accountName } \| null` (chỉ `vietqr`, không phải khoá), `webhookUrl: string \| null` (chỉ `vietqr`: URL SePay riêng của công ty, dán vào SePay) |
| `PaymentLink` | `id`, `orderId`, `gateway`, `paymentCode`, `amount`, `payUrl: string \| null` (VNPay, MoMo, ZaloPay), `qrContent: string` (chuỗi để FE vẽ QR, không phải ảnh, không mở như link: VietQR là chuỗi EMVCo; MoMo là `qrCodeUrl` dạng `momo://app?…isScanQR=true…`, không phải URL https; ZaloPay là `qr_code` (chuỗi EMVCo), riêng `app_id 554` không trả `qr_code` nên bằng `order_url`; VNPay bằng `payUrl` (#23, 18/10)), `bankTransfer: { bankBin, bankName, accountNo, accountName, content } \| null` (chỉ `vietqr`; `accountName` là `''` khi khoá VietQR đã lưu không đọc được hoặc máy chủ thiếu `PAYMENT_CREDENTIALS_KEY`, các ô khác giải từ chuỗi QR nên khách vẫn chuyển khoản được, #63 B6), `expiresAt`, `status: LinkStatus`, `createdAt`, `createdBy: UserRef` |
| `LinkStatus` | `'active' \| 'paid' \| 'expired' \| 'cancelled'` |
| `PaymentStatus` | `'unpaid' \| 'paid' \| 'cod_pending' \| 'cod_collected' \| 'not_collected'` |
| `RefundStatus` | `'none' \| 'pending_refund' \| 'refunded'` |
| `OrderPayment` | `orderId`, `method: 'prepaid' \| 'cod'`, `status: PaymentStatus`, `refundStatus: RefundStatus`, `amount` (tổng đơn), `paidAt \| null`, `activeLink: PaymentLink \| null`, `links: { id, gateway, paymentCode, amount, status, expiresAt, createdAt }[]` (lịch sử, mới nhất trước, tối đa 20) |
| `PaymentTransaction` | `id`, `gateway`, `gatewayTxnId`, `paymentCode \| null`, `order: OrderRef \| null`, `amount`, `source: 'webhook' \| 'query' \| 'sepay'`, `status: 'pending' \| 'succeeded' \| 'failed' \| 'needs_review'`, `occurredAt`, `receipt: DocRef \| null`, `unmatchedReceiptId \| null` |
| `InvoiceSummary` | `id`, `number`, `order: OrderRef`, `status: 'posted' \| 'reversed'`, `issuedAt`, `total`, `reversalOf: DocRef \| null`, `reversedBy: DocRef \| null`, `version` |
| `Invoice` | `InvoiceSummary` + `lines: { variantId, sku, productName, attributesLabel, quantity, unitPrice, lineTotal }[]` + `reversalReason \| null` |
| `ReceiptSource` | `'gateway' \| 'cod' \| 'settlement' \| 'unmatched_assignment'` |
| `Receipt` | `id`, `number`, `source`, `order: OrderRef \| null`, `amount`, `status: 'posted' \| 'reversed'`, `postedAt`, `gateway: Gateway \| null`, `paymentTransactionId \| null`, `settlementLineId \| null`, `unmatchedReceiptId \| null`, `reversalOf`, `reversedBy`, `reversalReason \| null`, `version` |
| `VoucherPurpose` | `'supplier_payment' \| 'customer_refund' \| 'unmatched_refund'` |
| `PaymentVoucher` | `id`, `number`, `purpose`, `order: OrderRef \| null`, `unmatchedReceipt: { id, amount, transferContent } \| null`, `supplierInvoiceId \| null`, `amount`, `paidOn`, `note`, `status: 'draft' \| 'posted' \| 'reversed'`, `createdBy: UserRef`, `createdAt`, `postedBy: UserRef \| null`, `postedAt \| null`, `reversalOf`, `reversedBy`, `reversalReason \| null`, `version` |
| `CodOrder` | `order: OrderRef & { customerPhone }`, `amount`, `deliveredAt`, `status: PaymentStatus` (một trong ba giá trị COD), `receipt: DocRef \| null` |
| `RefundItem` | `order: OrderRef & { customerPhone }`, `paidAmount`, `paidVia: Gateway \| 'unmatched_assignment'`, `paidAt`, `cancelledAt`, `refundStatus`, `voucher: DocRef \| null` |
| `UnmatchedReceipt` | `id`, `receivedAt`, `amount`, `transferContent`, `gateway: Gateway`, `reason: 'no_payment_code' \| 'amount_mismatch' \| 'order_cancelled'`, `status: 'open' \| 'assigned' \| 'refunded'`, `suggestedOrder: OrderRef \| null` (đơn mà mã thanh toán trỏ tới, nếu có), `assignedOrder: OrderRef \| null`, `receipt: DocRef \| null`, `voucher: DocRef \| null`, `version` |
| `SettlementStatement` | `id`, `shop: { id, shopName, platform }`, `externalStatementId`, `statementTime`, `settlementAmount`, `paymentStatus: string` (giữ nguyên chữ của sàn: `PAID`, `FAILED`, `PROCESSING`), `lineCount`, `matchedCount`, `discrepancyCount`, `refundTaggedCount`, `receiptTotal` (tổng phiếu thu đã sinh) |
| `SettlementFees` | `{ commission, transactionFee, infrastructureFee, affiliate, campaign, tax, other }`, mỗi ô là tiền; ánh xạ từ `fee_tax_breakdown` của sàn theo `Documents/12` §7.3 |
| `SettlementLine` | `id`, `statementId`, `kind: 'order' \| 'adjustment' \| 'reserve'`, `externalTransactionId`, `externalOrderId \| null`, `order: OrderRef \| null`, `revenue`, `fees: SettlementFees`, `feeTotal`, `shippingCost`, `adjustment`, `settlement`, `orderTotal \| null` (tổng đơn trong hệ thống để so), `matchStatus: 'matched' \| 'discrepancy' \| 'refund_tagged'`, `discrepancyReason: 'order_not_found' \| 'revenue_mismatch' \| 'formula_mismatch' \| null`, `receipt: DocRef \| null`, `receiptPending: boolean` (khớp nhưng bảng kê chưa `PAID`) |
| `ReportFigures` | `revenue`, `cashCollected`, `platformFee`, `paymentFee`, `shippingFee`, `cogs \| null`, `profit \| null`, `feesPending: boolean` (có ngày chưa đối soát nên phí sàn đang là 0). Mỗi thành phần đã làm tròn tới đồng trên từng dòng của bảng dựng sẵn; `profit` = `revenue − cogs − platformFee − paymentFee − shippingFee` trên số nguyên, nên `total` luôn bằng tổng các dòng |
| `ReportRange` (khung chung của `/report/*`) | `from`, `to` (`yyyy-mm-dd` giờ VN), `asOf: string \| null` (thời điểm tính lại gần nhất của số trong khoảng; `null` khi khoảng chưa có số) |
| `ShopFigures` | `ReportFigures` + `source: 'marketplace' \| 'inbox' \| 'manual'`, `shop: { id, shopName, platform } \| null` (trống với `inbox`, `manual`; gian hàng không còn trong `channel` thì `shopName`, `platform` là `null`) |

### 12.9 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `payment_not_allowed` | 409 | Tạo mã cho đơn COD, đơn sàn, đơn đã `paid`, đơn huỷ, tổng có phần lẻ đồng, hoặc ngoài hạn mức MoMo (1.000–50.000.000 đ, gồm hai đầu; #23, 18/10); `detail` nêu lý do |
| `gateway_not_configured` | 422 | Tạo mã với cổng công ty chưa cấu hình, hoặc đã cấu hình mà khoá đã lưu không giải mã được (#63 B6); kèm `errors.gateway` |
| `order_has_no_lines` | 409 | Lập hoá đơn bán (xuất kho đơn, #25) cho đơn không có dòng hàng nào. Thực tế kho đã chặn xuất kho đơn chưa giữ hàng bằng 409 `not_reserved` trước (#63 B16) |
| `gateway_unavailable` | 502 | Cổng lỗi, quá thời gian, hoặc từ chối khoá khi tạo mã; không ghi gì |
| `version_conflict` | 409 | Như C3; `current` là bản mới nhất (`GatewayConfig` đã che, `PaymentVoucher`, `UnmatchedReceipt`, chứng từ gốc khi đảo) |
| `not_draft` | 409 | Sửa, xoá, ghi sổ phiếu chi không còn nháp (dùng chung mã của mục 7) |
| `already_processed` | 409 | Hoàn tiền đơn đã hoàn; xử lý khoản thu đã gán hoặc đã hoàn; ghi sổ phiếu chi cho chứng từ gốc đã có phiếu (dùng chung mã của K8, `detail` nêu số chứng từ đã có) |
| `payment_state_changed` | 409 | Xác nhận COD có đơn không còn `cod_pending` (kèm `orders`); hoàn tiền đơn không ở `pending_refund`; gán khoản thu vào đơn không `unpaid` (kèm `current: OrderPayment`) |
| `amount_mismatch` | 422 | Gán khoản thu chưa khớp vào đơn có tổng khác số tiền; kèm `errors.orderId` |
| `already_reversed` | 409 | Đảo chứng từ đã bị đảo (kể cả người khác vừa đảo) |
| `not_reversible` | 409 | Đảo một chứng từ đảo |
| `not_posted` | 409 | Đảo phiếu chi còn nháp |
| `run_in_progress` | 409 | Bấm đối soát khi lần chạy trước của công ty chưa xong |
| `module_disabled` | 403 | API đối soát khi Channel tắt; API báo cáo khi Report tắt (M4) |
| (lỗi theo ô) | 422 | `errors["credentials.<ô>"]`, `errors.gateway`, `errors.purpose`, `errors.orderId`, `errors.unmatchedReceiptId`, `errors.amount`, `errors.paidOn`, `errors.note`, `errors.reason`, `errors.orderIds`, `errors.shopId`, `errors.from`, `errors.to`, `errors.source`, `errors.report`, `errors.version` |

Webhook không trả các mã trên; phản hồi theo cổng (12.4).

### 12.10 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất | Trạng thái |
|---|---|---|---|
| T9 | Hạn sống của mã | 15 phút cho cả bốn cổng (VNPay `vnp_ExpireDate`, ZaloPay `expire_duration_seconds`, MoMo theo tham số hết hạn của API, VietQR theo `expiresAt` của hệ thống) | Đề xuất (soát #23) |
| T10 | Tạo mã khi đã có mã | Mã `active` còn hạn: trả 200 mã đó, không gọi cổng. Mã `active` đã quá `expiresAt`: chuyển `expired` rồi tạo mã mới trong cùng giao dịch (UC-PF-01 ngoại lệ b1). Gọi cổng **ngoài** giao dịch DB; hai yêu cầu song song chỉ để lại một mã `active` nhờ unique một phần (D21), yêu cầu thua nhận 200 mã của yêu cầu thắng. Mã của yêu cầu thắng vừa rời `active` (đơn bị huỷ, khách vừa trả) trước khi yêu cầu thua đọc lại: yêu cầu thua làm lại từ đầu một lần, thường ra 409 `payment_not_allowed` với lý do theo trạng thái mới của đơn (#63 B8) | Đề xuất |
| T11 | Lưu khoá cổng | Gửi đủ mọi ô của cổng mỗi lần lưu (FE không có khoá cũ để điền sẵn, T4). Không gọi thử cổng khi lưu; khoá sai lộ ra ở lần tạo mã đầu (502 `gateway_unavailable`). Mã hoá AES-256-GCM, khoá chủ `PAYMENT_CREDENTIALS_KEY` trong `.env`. Nhật ký thao tác chỉ ghi "đổi khoá cổng X" | Đề xuất (soát #23) |
| T12 | URL webhook SePay | `receiverKey` 32 ký tự ngẫu nhiên, sinh lần đầu lưu cấu hình `vietqr`, không đổi khi lưu lại khoá; `webhookUrl` = `https://<host>/api/v1/payment/webhooks/sepay/<receiverKey>` | Đã chốt URL riêng mỗi công ty (D16); cách sinh: Đề xuất |
| T13 | Ai thấy trạng thái thanh toán | `GET /payment/orders/:orderId` cần `sales.order.view`, để Sale theo dõi đơn mình tạo mã. Không trả giao dịch cổng (cần `payment.transaction.view`), không trả phiếu thu (cần `finance.invoice.view`) | Đề xuất |
| T14 | Cập nhật trạng thái trên màn đơn | Chốt 18/10 (#33 A1): D11 đọc là **hoặc**, sự kiện SSE thanh toán gửi cho người có `sales.order.view` **hoặc** `finance.invoice.view`, nên Sale nhận `payment.succeeded`. Không thêm sự kiện `sales.order_payment_changed`. FE#9 nghe SSE; khi stream đang nối lại thì gọi `GET /payment/orders/:orderId` một lần để lấy trạng thái mới nhất | Đã chốt (#33) |
| T15 | Tiền về cho mã đã hết hạn | Đơn còn `unpaid`, đủ tiền: nhận như thường, mã `expired` → `paid`. Đơn đã `paid` bằng mã khác hoặc đơn huỷ: khoản thu chưa khớp (`amount_mismatch` / `order_cancelled`) | Đề xuất |
| T16 | Lệch tiền | Giao dịch `needs_review`, khoản thu chưa khớp `amount_mismatch`, không phiếu thu, đơn vẫn `unpaid`; phản hồi cổng là "đã nhận" (VNPay `00`, MoMo 204, ZaloPay `1`) để cổng không gửi lại | Đề xuất (soát #27) |
| T17 | Hoá đơn bán | Sinh `posted` trong cùng giao dịch ghi sổ phiếu xuất của đơn (`finance.issueInvoiceForOrder`, mục 11); dòng hoá đơn = dòng đơn; tổng = `orders.total`. Một đơn tối đa một hoá đơn `posted` chưa bị đảo | Đề xuất (mục 11) |
| T18 | Xác nhận COD theo lô | Tất cả hoặc không gì: một đơn không còn `cod_pending` thì 409 kèm danh sách, không đơn nào đổi. Mỗi đơn một phiếu thu `source=cod`, `amount` = `orders.total` (QT-38 không đối soát với đơn vị vận chuyển) | Đề xuất (soát #27) |
| T19 | Số tiền phiếu chi theo chứng từ gốc | `customer_refund`: bằng số đã thu của đơn; `unmatched_refund`: bằng số tiền khoản thu. Không hoàn một phần (QT-32 mỗi đơn thanh toán một lần) | Đề xuất |
| T20 | Hai đường hoàn tiền | `POST /finance/refunds` (một bước, lập và ghi sổ) và `POST /finance/payment-vouchers` + `/post` (nháp rồi ghi sổ) cùng kết quả; bên ghi sổ sau nhận 409 `already_processed` | Đề xuất |
| T21 | Chứng từ đảo | Dòng mới cùng bảng, `reversalOf` trỏ gốc, số tiền dấu ngược (D14), luôn `posted`, ngày chứng từ là ngày đảo (báo cáo không sửa ngày gốc). Gốc sang `reversed`. Hệ quả theo UC-PF-09 (12.5) trong cùng giao dịch | Đề xuất; số âm: Đã chốt (D14) |
| T22 | Phạm vi UC-PF-07 (khoản thu chưa khớp) | Gộp vào #27 vì #27 sinh khoản thu chưa khớp và đã có phiếu thu, phiếu chi | Đề xuất (soát #27) |
| T23 | Định nghĩa khớp đối soát | `matched` khi (a) tìm được đơn theo (`shop_id`, `external_order_id`); (b) `revenue` = `orders.total`; (c) `revenue − Σphí − vận chuyển ± điều chỉnh = settlement` đúng đến đồng. Sai (a) → `order_not_found`, sai (b) → `revenue_mismatch`, sai (c) → `formula_mismatch` | Đã chốt (D19) |
| T24 | Phiếu thu đối soát | Một phiếu thu `source=settlement` cho mỗi dòng `matched` có `settlement > 0`, sinh khi bảng kê `PAID`; chưa `PAID` thì `receiptPending: true`. Dòng âm không sinh phiếu | Đã chốt (D19) |
| T25 | Gắn nhãn hoàn tiền | `refund_tagged` khi dòng `order` có khoản hoàn của sàn (`refund_subtotal_before_discount_amount ≠ 0` hoặc `settlement < 0`); chỉ lưu trên dòng, không đổi `refund_status` của đơn (sàn hoàn, không phải công ty) | Đề xuất (soát #30) |
| T26 | Chạy lại đối soát | Bảng kê, dòng chống trùng theo `external_statement_id`, `external_transaction_id`; chạy lại không thêm gì, trừ: dòng `discrepancy` lý do `order_not_found` được thử khớp lại (đơn sàn có thể kéo về muộn); bảng kê vừa sang `PAID` thì sinh phiếu cho dòng `matched` còn chờ | Đề xuất |
| T27 | Nhãn đối soát trên màn đơn | `finance` export `getSettlementFlags(orderIds)`; sales trả cờ `marketplaceRefunded` trong chi tiết đơn nếu Khang đồng ý, nếu không thì FE#13 chỉ hiện ở màn đối soát | Đề xuất (soát #30) |
| T28 | Kênh trong báo cáo | Theo gian hàng (V28): khoá (`company_id`, `day`, `source`, `shop_id`), `shop_id` trống với `inbox`, `manual`. FE gộp lên mức nguồn bằng phép cộng | Đã chốt (D18, code #29) |
| T29 | Nguồn số báo cáo | Doanh thu = hoá đơn đã ghi sổ (gốc và đảo) theo ngày ghi hoá đơn, hoá đơn đảo trừ vào ngày đảo. Tiền đã thu = phiếu thu có đơn − phiếu chi hoàn tiền khách không nháp, theo ngày chứng từ. Giá vốn, phí sàn (Σ `fees`), phí vận chuyển sàn (`shipping_cost`) của đơn đi theo ngày hoá đơn, nhân hệ số hoá đơn ròng (số hoá đơn gốc − số hoá đơn đảo của đơn trong ngày). Phí cổng = `payment_transactions.fee` của giao dịch thành công theo ngày giao dịch (chưa cổng nào trả phí → 0). Chi phí vận chuyển đơn hộp thư, đơn tạo tay chưa có nguồn → 0. Chứng từ không có đơn (hoàn khoản thu chưa khớp, điều chỉnh của sàn) không vào báo cáo. `feesPending`: đơn sàn có hoá đơn ròng dương mà chưa có dòng đối soát. `asOf` = lần tính lại gần nhất | Đã chốt (D7, D18, CỔNG C #29 18/10) |
| T30 | Ai ghi `order_payments` | Payment giữ trạng thái tiền (D11). Đề xuất payment export `initOrderPayment(orderId, method)`, `cancelActiveLink(orderId)`, `markRefundPending(orderId)`, `markCodNotCollected(orderId)`; sales/fulfillment (#24, #25) gọi trong giao dịch của họ. Lệch với mục 11 và D15 (xem điểm mở) | Đề xuất |

### 12.11 Điểm đã chốt khi dán (từng là điểm mở của bản nháp)

- T1 kiểu tiền: theo G1, V29 (số nguyên đồng, JSON number) thay vì chuỗi thập phân → đề xuất ghi thêm dòng C7 vào mục 1 để mọi mục dùng chung.
- Mã điểm `T1…` của mục này trùng `P1–T11` của mục 5 (sản phẩm) và tên mục 9 → đề xuất đổi sang `T1…` (thanh toán) khi dán vào `Documents/21`.
- Mục 11 và D15 đặt `markRefundPending`, `markCodNotCollected`, `markPaid` ở **sales**, "ai gọi: payment, finance", trong khi trạng thái tiền nằm ở `payment.order_payments` (D11) và việc huỷ đơn, giao thất bại phát sinh ở sales/fulfillment → đề xuất đảo chiều như T30 (payment cung cấp, sales/fulfillment gọi), sales chỉ giữ `getOrderForPayment`; chốt với Khang trước PR chuẩn bị.
- Mục 11 chưa có `initOrderPayment`, `cancelActiveLink` (soát #23 Thiếu #5, #6) → thêm vào dòng payment của mục 11.
- ~~D11 (SSE) không gửi sự kiện thanh toán cho Sale (thiếu `finance.invoice.view`) → đề xuất thêm sự kiện `sales.order_payment_changed` chỉ mang `{ orderId, status }` với quyền `sales.order.view`; tới khi chốt, FE#9 dùng gọi lại 5 s (T14).~~ Bỏ (#33, 18/10): D11 đọc là "hoặc", Sale nhận `payment.succeeded` (T14, mục 13).
- ERD `payment.gateway_configs` thiếu `version`, `webhook_receiver_key` (unique toàn hệ thống), `updated_by` → thêm trong PR chuẩn bị (D14).
- ERD `finance.payment_vouchers` thiếu `note`, `created_by`, `posted_by`, `posted_at`, `version` → thêm trong PR chuẩn bị.
- ERD chứng từ (`sales_invoices`, `receipts`, `payment_vouchers`) thiếu `reversal_reason` → thêm cột `text`, bắt buộc khi có `reversal_of_id` (CHECK).
- ERD `finance.unmatched_receipts` thiếu `version` (khoá lạc quan cho gán/hoàn) → thêm.
- ERD `payment.payment_transactions` unique (`company_id`, `gateway_txn_id`) → đề xuất (`gateway`, `gateway_txn_id`) toàn hệ thống (soát #23, #27), vì webhook dò trùng trước khi biết công ty.
- ERD `finance.settlement_lines` thiếu `kind`, `external_transaction_id` (unique), `shipping_cost`, `adjustment`, `discrepancy_reason`, `raw` → thêm theo soát #30 Thiếu #4, sửa spec ERD ở repo Report.
- ERD `report.daily_channel_summary` khoá theo `order_source`, chưa theo gian hàng, thiếu `fees_pending` → sửa theo T28.
- Phí cổng thanh toán và chi phí vận chuyển của công ty chưa có cột nguồn (QT-45) → đề xuất để 0 kèm chú thích "chưa thu thập" trên màn báo cáo; thêm cột khi có nguồn.
- Đảo hoá đơn xong thì lập lại hoá đơn đúng thế nào (hoá đơn chỉ tự sinh khi xuất kho) → đề xuất `POST /finance/orders/:orderId/invoice` (quyền `finance.reversal.create`) chỉ khi đơn đã xuất kho và không còn hoá đơn `posted` chưa bị đảo; hoặc bỏ đảo hoá đơn khỏi phạm vi.
- UC-PF-09 (chứng từ đảo) chưa có issue backend → mở issue P5; tới khi có, FE#12 ẩn nút Lập chứng từ đảo khi chạy API thật (như V34).
- UC-PF-07 (khoản thu chưa khớp) chưa có issue → gộp vào #27 (T22), sửa tiêu đề #27.
- `supplier_payment` (UC-PF-08) trả 422 tới khi có issue cho hoá đơn nhà cung cấp (#35, "Sau") → FE#12 không hiện lựa chọn này.
- ~~Màn gán khoản thu tìm đơn qua `GET /sales/orders?paymentStatus=unpaid`~~ Chốt R1 (18/10): dùng `GET /payment/orders?status=unpaid&search` (payment lọc theo trạng thái tiền rồi đọc đơn qua `sales.getOrderForPayment`); sales không lọc theo trạng thái tiền, để khỏi vòng import sales ↔ payment.
- Ngày giao của tab COD (`CodOrder.deliveredAt`) lấy từ cột `payment.order_payments.delivered_at`, fulfillment ghi qua `payment.markDelivered()` khi giao xong (R2).
- Đơn sàn không có `order_payments` → `GET /payment/orders/:orderId` trả 404; đề xuất FE#9 ẩn hộp Thanh toán với đơn `source = marketplace` thay vì gọi.
- API tài chính của sàn giả lập do #30 thêm (D19) → hai đường dẫn theo OAS TikTok: `GET /finance/202309/statements`, `GET /finance/202501/statements/{id}/statement_transactions`.
- Demo, E2E Cypress cần trả tiền không qua cổng thật → đề xuất `POST /payment/dev/simulate/:paymentCode` chỉ bật khi `NODE_ENV ≠ production`, đi đúng đường xử lý webhook (bỏ bước chữ ký).
- Báo cáo vận hành (đơn, kho, giao, mua) của UC-RP-01 và "kết quả đối soát" trong báo cáo → báo cáo vận hành tách issue "Sau"; kết quả đối soát dùng API 12.6.
- Mã UC trong báo cáo và issue lệch `Documents/14` (12.0) → chốt một bộ đánh số; soát #23 đề xuất lấy số của báo cáo và sửa `Documents/14`, mục 8.
- Đặc tả UC-PF-*, UC-RP-* còn ghi "công ty khác → 403" → sửa thành 404 theo V1 (gộp vào V41).

### 12.12 Mã quyền

Không cần mã mới. Mọi API trên dùng mã đã có ở mục 8: `payment.link.create`, `payment.transaction.view`, `payment.gateway.manage`, `finance.invoice.view`, `finance.voucher.create`, `finance.reversal.create`, `report.dashboard.view`, `report.dashboard.export`, `inventory.cost.view`, `sales.order.view`.

Đề xuất sửa mục 8 (không thêm mã):
- Cột UC của `finance.voucher.create` ghi thêm "xử lý khoản thu chưa khớp (PF-07), chạy đối soát tay (PF-10)".
- Ghi chú dưới bảng: báo cáo tài chính cần `report.dashboard.view` **và** `finance.invoice.view` (D18), nên Admin có `report.dashboard.view` nhưng không xem được báo cáo tài chính.
- ~~Nếu đảo hướng ở điểm mở về SSE: không đổi quyền, chỉ thêm sự kiện.~~ Không còn áp dụng (#33, 18/10): không thêm sự kiện, xem mục 13.

## 13. Thông báo thời gian thực (SSE) — UC-NO-01 (commerio-backend#33, FE#15)

> **28/10/2026.** Sự kiện vòng đời ở mục 11.2 thêm vào luật thông báo khi issue phát chúng làm; `fulfillment.order_status_changed` cũ (vẫn còn trong code) bỏ khi đơn 4 trạng thái làm ở commerio-backend#105.

> Thành chốt 18/10/2026 theo D11 (mục 10.8) và CỔNG C của #33 (A1 = "hoặc"). Nguồn: `src/modules/notification/` (backend#33), `.claude/issues/backend-33/plan.md`. Đổi hợp đồng thì sửa mục này trước.

### 13.1 Kết nối

| Mục | Hợp đồng |
|---|---|
| Đường dẫn | `GET /notification/stream` (tức `/api/v1/notification/stream`), do tiến trình **realtime** phục vụ. Staging và Kubernetes: Caddy (cổng vào duy nhất, không dùng Ingress) chuyển đúng đường dẫn này sang realtime (#36, #37). Máy dev: Vite proxy `/api/v1/notification/stream` → `http://localhost:3002`, đặt **trước** dòng `/api` |
| Xác thực | `Authorization: Bearer <access token đã chọn công ty>`. Mở bằng `fetch` + đọc `ReadableStream` (gợi ý `@microsoft/fetch-event-source`), **không** dùng `EventSource` (không gửi được header) (D11) |
| Quyền mở | Không cần mã quyền riêng. Mỗi sự kiện chỉ gửi cho người có quyền tương ứng (13.2). Người không có quyền nào trong bảng vẫn mở được, chỉ nhận heartbeat |
| Kiểm truy cập | Lúc mở, từ DB như mọi API (D1). Stream giữ quyền chụp lúc mở tới khi đóng: khoá tài khoản, bớt quyền, tắt phân hệ có hiệu lực với thông báo chậm nhất 15 phút |
| Header trả về | `200`, `Content-Type: text/event-stream; charset=utf-8`, `Cache-Control: no-cache, no-transform`, `X-Accel-Buffering: no` |
| Mở đầu | `retry: 3000` (thư viện chờ 3 s trước khi nối lại khi mất mạng) |
| Heartbeat | Dòng chú thích `: ping` mỗi 25 s; FE bỏ qua |
| Đóng | Server đóng stream **đúng lúc access token hết hạn** (15 phút). Stream kết thúc (hoặc mở ra 401) thì FE gọi `POST /identity/refresh` **trước**, rồi mở lại bằng token mới. Mở bằng token sắp hết hạn sẽ bị đóng ngay |
| Lịch sử | Không lưu, không phát lại sự kiện lúc mất kết nối hay lúc realtime khởi động lại (D11). Sau khi nối lại, FE tải lại dữ liệu màn đang xem. Không có `Last-Event-ID` |
| Cổng vận hành | Cổng `REALTIME_OPS_PORT` (mặc định 3003) phục vụ `/health` và `/metrics`; cổng 3002 chỉ phục vụ stream (PR #72). FE không gọi cổng này |
| Giới hạn trình duyệt | HTTP/1.1 (máy dev qua Vite, Caddy `:80` trên máy) chỉ có 6 kết nối mỗi origin: mỗi tab giữ **một** stream |

### 13.2 Message

```
event: payment.succeeded
id: 3f6c…                (eventId, uuid; trùng id thì bỏ qua)
data: {"eventId":"3f6c…","type":"payment.succeeded","occurredAt":"2026-10-18T09:00:00.000Z","payload":{"orderId":"…","amount":150000}}
```

`data` không có `companyId`, `aggregateId`. Tiền là **số nguyên đồng** như REST (G1, V29): sự kiện nội bộ mang chuỗi thập phân, realtime làm tròn nửa lên (`"150000.50"` → `150001`). Thứ tự chỉ giữ trong cùng một đối tượng (cùng đơn, cùng biến thể); hai đơn khác nhau có thể tới đảo thứ tự.

| Thông báo (UC-NO-01) | `event` | Ai nhận (có **một** trong các quyền) | `payload` |
|---|---|---|---|
| Đơn mới | `sales.order_created` | `sales.order.view` | `orderId`, `code`, `source`, `total` |
| Đơn đổi trạng thái / đơn thiếu hàng | `fulfillment.order_status_changed` | `sales.order.view` | `orderId`, `from`, `to`, `isShortStock` (`true` = đơn thiếu hàng) |
| Thanh toán thành công | `payment.succeeded` | `sales.order.view` **hoặc** `finance.invoice.view` | `orderId`, `amount` (không có mã giao dịch, cổng: cần `payment.transaction.view`, T13) |
| Tồn dưới ngưỡng | `inventory.below_threshold` | `inventory.stock.view` | `variantId`, `available`, `minQty` |
| Hàng nhập về | `inventory.receipt_posted` | `inventory.stock.view` | `receiptId`, `number`, `kind` |
| Đơn mua chờ duyệt | `purchasing.order_submitted` | `purchasing.order.approve` | `purchaseOrderId`, `code` |

Quyền của phân hệ đang tắt không tính. Vai trò có sẵn: CEO nhận cả sáu; Admin, Sale nhận đơn và thanh toán (Admin thêm tồn, nhập hàng); Nhân viên kho nhận tồn và nhập hàng. Message không có tên sản phẩm hay SKU: FE dựng câu chữ và đường dẫn từ `event` và id trong `payload`.

#### Sự kiện của mô hình mới (commerio-backend#134, FE#81; 28/10/2026)

Mô hình đơn, kiện, trả, gian hàng ở mục 18–20 dùng các sự kiện dưới đây. Dòng `fulfillment.order_status_changed` ở bảng trên **bỏ** khi #134 xong. Payload chỉ mang id, `from`/`to` và cờ: FE dùng để làm mới dữ liệu (gọi lại `GET`), không dựng màn hình từ payload.

| Sự kiện | `event` | Ai nhận | `payload` | FE làm mới |
|---|---|---|---|---|
| Đơn đổi trạng thái hoặc cờ | `sales.order_status_changed` | `sales.order.view` | `orderId`, `code`, `from`, `to`, `flags` (mảng cờ hiện tại của đơn) | nhóm `sales`, `fulfillment`, `tasks` |
| Kiện đổi trạng thái | `fulfillment.package_status_changed` | `sales.order.view` hoặc `fulfillment.order.process` | `packageId`, `orderId`, `from`, `to` | `fulfillment`, `sales`, `tasks` |
| Yêu cầu trả đổi trạng thái | `sales.return_status_changed` | `sales.return.view` | `returnId`, `orderId`, `from`, `to` | `returns`, `sales` |
| Gian hàng đổi trạng thái | `channel.shop_status_changed` | `channel.shop.view` | `shopId`, `from`, `to` | `shops` |
| Đồng bộ listing đổi | `channel.listing_sync_changed` | `channel.shop.view` | `shopId`, `listingId`, `stockSync`, `priceSync`, `status` | `shops` |

`sales.order_created` giữ như bảng trên; FE hiện thông báo "Có đơn mới {code}". `from` là `null` khi bản ghi mới tạo. Đổi tên hay thêm trường payload là đổi hợp đồng (mục 1.1).

### 13.3 Mã lỗi (trước khi mở stream, Problem Details như mục 1)

| Mã | HTTP | Khi nào |
|---|---|---|
| `unauthorized` | 401 | Thiếu, sai, hết hạn token |
| `password_change_required` | 403 | Tài khoản phải đổi mật khẩu (V10) |
| `two_factor_setup_required` | 403 | Tài khoản chưa thiết lập xác thực hai lớp (mục 2.1, V10) |
| `company_not_selected` | 403 | Token chưa chọn công ty |
| `not_found` | 404 | Không còn là thành viên công ty trong token (C4) |
| `company_locked` | 403 | Công ty bị khoá |
| `account_locked` | 403 | Tài khoản bị khoá trong công ty (V3) |

### 13.4 Kéo theo

- T14 (mục 12.10) đã sửa theo A1 "hoặc" (commit `a31c70e`): Sale nhận `payment.succeeded` qua SSE. Đề xuất `sales.order_payment_changed` ở 12.11 đã gạch.
- Bên phát (#16 tồn, #24/#25 đơn, #27 thanh toán, #35 đơn mua) phát đúng loại ở 13.2; `aggregateId` của `payment.succeeded` đặt là `orderId`.

## 14. Vòng đời: nền dùng chung (FE#55, đề xuất 27/10/2026)

Theo `so-do-vong-doi`. Áp cho mọi thực thể có trạng thái ở các mục sau (phiếu kho, đề nghị nhập, phiếu nhận, đơn, kiện, yêu cầu trả...).

### 14.1 Chuyển trạng thái

- Mỗi thực thể có một bảng chuyển `{from, to, action}`. Thao tác là `POST /<thực thể>/:id/<action>`, body `{ reason?, version }`. FE lấy bảng ở `src/lib/stateMachine.ts` để chỉ hiện nút hợp lệ; BE kiểm lại theo cùng bảng.
- BE (commerio-backend#101): bảng chuyển khai bằng `defineMachine` và kiểm bằng `assertTransition` (`core`), cùng trường với `FE/src/lib/stateMachine.ts` cộng `allowSelfApproval` (bước người thứ hai cho CEO hoặc khách thuê một người tự làm, chỉ ở bảng có cột `self_approved`); lịch sử ghi `recordTransition`, đọc `getStatusHistory`. Hướng dẫn: `backend/src/modules/CLAUDE.md` mục Máy trạng thái.
- Lịch sử trạng thái trả trong chi tiết bản ghi: `statusHistory: StatusChange[]`, `StatusChange = { at, from, to, by: {id, name} | null, source: 'user' | 'marketplace' | 'system', reason? }`. `by` là null khi sàn hoặc hệ thống chuyển.

| Mã | HTTP | Khi nào |
|---|---|---|
| `invalid_transition` | 409 | Thao tác không đi ra từ trạng thái hiện tại; kèm `current` |
| `forbidden` | 403 | Thiếu quyền của bước |
| `second_person_required` | 409 | Bước cần người thứ hai, người làm trùng người lập (`createdBy`) |
| `reason_required` | 422 | Bước bắt buộc lý do, `reason` trống |

### 14.2 Việc cần làm (commerio-backend#179; cập nhật 30/10/2026)

| Method | Đường dẫn | Quyền | Vào | Ra | BE / FE |
|---|---|---|---|---|---|
| GET | `/tasks` | Mọi thành viên; mỗi loại việc lọc theo quyền riêng | — | `{ items: TaskItem[] }`, xếp `overdue` → `due_soon` → `info`, rồi theo `dueAt` tăng dần (`null` xếp cuối) | commerio-backend#179 / FE#55 thẻ trên trang chủ công ty |

`TaskItem = { id, kind, group, title, detail, dueAt: string | null, severity: 'overdue' | 'due_soon' | 'info', ref: { type, id } }` (`FE/src/types/tasks.ts`).

- `id` là `<kind>:<ref.id>`, giữ nguyên giữa các lần gọi.
- `dueAt` = mốc + thời hạn; `null` khi việc không có hạn. `severity`: `overdue` khi đã qua `dueAt`, `due_soon` khi còn ≤ 25% thời hạn, còn lại `info`.
- Quyền là quyền có hiệu lực: quyền của phân hệ đang tắt không tính (như mục 13.2).
- Không lưu việc, không gửi thông báo riêng: mỗi lần gọi tính lại từ dữ liệu. FE làm mới nhóm `tasks` khi nhận sự kiện SSE (mục 13.2).
- BE: mỗi module khai nguồn nhắc của mình, `core` gom lại (core không đọc bảng module khác). Thêm loại việc là thêm dòng vào bảng dưới và thêm nguồn ở module đó, không sửa route.

| `kind` | `group` | Quyền | Có việc khi | Mốc | Thời hạn | `ref.type` | BE |
|---|---|---|---|---|---|---|---|
| `purchase_request.approve` | Mua hàng | `purchasing.request.approve` | Đề nghị nhập `pending_approval` | Lần gửi duyệt gần nhất | 24 giờ | `purchase_request` | #179 |
| `goods_receipt.counting` | Mua hàng | `purchasing.receipt.manage` | Phiếu nhận `counting`, mọi cách giao | Lúc lập phiếu | 24 giờ | `goods_receipt` | #179 |
| `goods_receipt.short` | Mua hàng | `purchasing.request.manage` | Phiếu nhận `short`, chưa ghi kết quả | Lúc ghi sổ | 7 ngày | `goods_receipt` | #179 |
| `supplier_return.sent` | Mua hàng | `purchasing.return.manage` | Phiếu trả NCC `sent` | Lúc gửi | 14 ngày | `supplier_return` | #179 |
| `stock_document.approve` | Kho | `inventory.document.approve` | Phiếu kho chờ duyệt, trừ phiếu kiểm hàng về | Lần gửi duyệt gần nhất | 24 giờ | `stock_document` | #112 |
| `stock_document.inspection` | Kho | `inventory.receipt.create` | Phiếu kiểm hàng về chưa xong; hoặc xuất huỷ bị từ chối, chờ chọn cách xử lý hàng | Lúc lập phiếu | 24 giờ | `stock_document` | #112 |
| `package.ship_by` | Giao vận | `fulfillment.order.process` | Kiện chưa bàn giao, có hạn chuẩn bị hàng của sàn (25 §8.5) | Lúc lập kiện | Tới `shipBy` | `package` | #106 (mock FE chưa có) |
| `package.lost_reported` | Giao vận | `fulfillment.order.process` | Kiện báo thất lạc, chưa có người thứ hai xác nhận | Lúc báo | 24 giờ | `package` | #106 |
| `package.needs_open` | Giao vận | `fulfillment.order.process` | Kiện cần mở hoặc cần xử lý | Lần đổi trạng thái gần nhất | 24 giờ | `package` | #106 |
| `return.requested` | Bán hàng | `sales.return.process` | Yêu cầu trả `requested` | Lúc tạo | 2 ngày | `return_request` | #107 |
| `return.unmatched` | Giao vận | `fulfillment.order.process` | Kiện hàng trả không khớp đang mở | Lúc nhận | 24 giờ | `return_parcel` | #107 |
| `shop.reauth` | Gian hàng | `channel.shop.connect` | Gian hàng `needs_reauth`; hoặc `active` có `tokenExpiringSoon` (18.4: hạn gần hơn trong `authExpiresAt`, `refreshExpiresAt` còn dưới 3 ngày) | `needs_reauth`: lúc chuyển sang `needs_reauth`; sắp hết: hạn gần hơn đó | `needs_reauth`: `overdue` ngay; sắp hết: `due_soon` theo đúng ngưỡng 3 ngày của `tokenExpiringSoon`, không dùng luật ≤ 25% | `shop` | #181 |

Dòng của #106, #107, #112 lấy theo mock FE (`src/mocks/handlers/*.ts`); issue đó chốt lại khi làm, đổi thì sửa bảng này trước. Bỏ "đơn chờ xác nhận 24h" (`order.pending` ở mock FE, đơn COD tự lập): đơn bán tại chỗ ngoài MVP (25 §13); hạn của đơn sàn tính theo kiện ở `package.ship_by`.

### 14.3 Tệp đính kèm (commerio-backend#114; cập nhật 30/10/2026)

`POST /files/uploads` (mục 5.2) thêm `purpose: 'attachment'`. Kiểu và cỡ kiểm theo `purpose`; sai trả `file_type_not_allowed`, `file_too_large` (mục 5.3).

| `purpose` | Ai xin vé | Kiểu | Tối đa |
|---|---|---|---|
| `product_image` | Như mục 5.2 | JPG, PNG, WebP | 5 MB |
| `attachment` | Mọi thành viên | JPG, PNG, WebP, PDF | 10 MB |

- MVP không nhận video (25 §13).
- Vé `{ fileId, uploadUrl, headers }` có hạn 15 phút. `headers` gồm `Content-Type` và `Content-Length` đã ký theo `contentType`, `sizeBytes` lúc xin vé: FE gửi đúng các header này, PUT khác đi thì kho từ chối.
- Gắn vào chứng từ: chứng từ nhận `attachmentIds: string[]` trong body thao tác của nó (vd `PUT /purchasing/goods-receipts/:id`), **thay toàn bộ** danh sách, tối đa 10 tệp. Tệp phải cùng công ty, xin vé với `purpose: 'attachment'` và đã PUT xong; sai thì 422 `validation_failed`, lỗi ghi ở ô tệp của chứng từ đó (`errors.attachments` ở phiếu nhận, `errors.attachmentIds` ở yêu cầu trả, như mock FE). Gỡ tệp khỏi chứng từ không xoá tệp.
- Chi tiết chứng từ trả `attachments: Attachment[]`, `Attachment = { fileId, name, url, contentType }`. `url` là link ký sẵn để xem hoặc tải, hết hạn sau 15 phút: FE không lưu, cần thì tải lại chi tiết. Ảnh mở thẳng; PDF tải về dạng tệp (`Content-Disposition: attachment`).
- Chứng từ dùng: phiếu nhận (mục 16, nối ở #114), từ chối yêu cầu trả (mục 20, #107).

### 14.4 Sàn giả lập (chỉ ở mock, BE không làm)

`GET /dev/marketplace/events` trả `{ types, log }`; `POST /dev/marketplace/events` body `{ type, shopId?, params? }` phát một sự kiện như sàn đẩy về (webhook). Dùng để trình bày các luồng do sàn khởi phát.

## 15. Tồn kho và phiếu kho (FE#56, sơ đồ B2, B3; đề xuất 27/10/2026)

Thay mục UC-IN-01..03 cũ ở chỗ khác nhau: tồn có bảy con số, phiếu kho có duyệt, nhập hoàn thay bằng phiếu kiểm hàng về do hệ thống sinh. Phiếu nhập, xuất (`receipt`, `issue`) giữ để xem lịch sử, sẽ thay bằng phiếu nhận (FE#17) và kiện (FE#59).

### 15.1 Bảy con số

`tồn thực = khả dụng + đang giữ + tạm khoá`; `khả dụng = max(0, tồn thực − đang giữ − tạm khoá)` là số đẩy lên sàn. `chờ xử lý` nằm ngoài tồn thực. Nhãn suy ra, không lưu: `state` (`out` khi khả dụng ≤ 0, `low` khi khả dụng < ngưỡng như K7, còn lại `in_stock`), `belowMin` (khả dụng + đang về − đang thiếu ≤ ngưỡng), `negative` (cờ Tồn âm `invariant_broken`: tồn thực < 0 hoặc đang giữ > tồn thực sau bàn giao bắt buộc, kiểm kê CEO duyệt; `25` §7.1), `drift` (số trên sàn khác khả dụng sau lần đẩy gần nhất).

### 15.2 Hợp đồng API

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/inventory/stock` | `inventory.stock.view` | `page, pageSize, search, categoryId, belowMin, quarantine` | `{ items: StockLevel[], total, page, pageSize, summary }`; `summary = { variantCount, belowMinCount, quarantineCount, negativeCount, totalValue | null }` tính trên mọi biến thể đang hiện (không theo lọc, không theo trang): `quarantineCount` đếm dòng có chờ xử lý > 0, `negativeCount` đếm dòng `negative` (commerio-backend#162) |
| GET | `/inventory/stock/:variantId` | `inventory.stock.view` | — | `{ level: StockLevel, moves: StockMove[] }` (thẻ kho, mới nhất trước) |
| PUT | `/inventory/stock/:variantId/reorder-rule` | `inventory.reorder.manage` | `{ minQty \| null, version }` | `StockLevel` |
| GET | `/inventory/documents` | `inventory.stock.view` | `page, pageSize, type, status, search` | `{ items: StockDocSummary[], total, page, pageSize }` |
| GET | `/inventory/documents/:id` | `inventory.stock.view` | — | `StockDoc` |
| POST | `/inventory/documents` | `inventory.receipt.create` | `StockDocCreateInput` (chỉ `stocktake`, `write_off`, `to_quarantine`) | `StockDoc` nháp |
| PUT | `/inventory/documents/:id` | `inventory.receipt.create` | `StockDocUpdateInput` (chỉ phiếu nháp) | `StockDoc` |
| POST | `/inventory/documents/:id/:action` | theo bảng 15.3 | `{ version, reason? }` | `StockDoc` |
| POST | `/inventory/documents/:id/decide` | `inventory.receipt.create` | `{ decision: 'restock' \| 'supplier_return', version }` | `StockDoc` |

Kiểu dữ liệu đầy đủ ở `FE/src/types/inventory.ts`. `StockLevel` thêm `locked, incoming, quarantine, shortage, state, negative, drift`; `StockMove` thêm `area` và `document.type`; `StockDoc` thêm `area, source: DocRef | null, claimFlag, statusHistory, followUps, rejectDecision, needsDecision`; dòng phiếu thêm `bookQty, counted` (kiểm kê), `expected, resell, damaged, toSupplier` (kiểm hàng về), `locked`.

### 15.3 Máy trạng thái (`FE/src/lib/machines/stockDocument.ts`)

Kiểm kê, xuất huỷ, chuyển chờ xử lý:

| Từ | Thao tác | Đến | Quyền | Ghi chú |
|---|---|---|---|---|
| draft | submit | pending | `inventory.receipt.create` | Phiếu trống: `empty_document`. Phiếu giảm tồn tạm khoá số giảm; thiếu hàng: 422 `stock_insufficient` kèm `errors["lines.i.quantity"]` |
| draft | cancel | cancelled | `inventory.receipt.create` | |
| pending | approve | posted | `inventory.document.approve` | Ghi sổ, mở khoá |
| pending | reject | rejected | `inventory.document.approve` | Bắt buộc lý do; mở khoá. Xuất huỷ hàng chờ xử lý bị từ chối: `needsDecision = true` tới khi kho gọi `/decide` |

Kiểm hàng về (hệ thống sinh khi kiện hoặc yêu cầu trả quay về; `kind = 'auto'`):

| Từ | Thao tác | Đến | Quyền | Ghi chú |
|---|---|---|---|---|
| draft | post | posted | `inventory.receipt.create` | Chỉ khi không thiếu, ngược lại `shortage_needs_review` |
| draft | submit | pending | `inventory.receipt.create` | Chỉ khi có thiếu (`no_shortage`); bật `claimFlag` |
| pending | approve | posted | `inventory.receipt.create` | Người thứ hai: khác người quét (`second_person_required`) |
| pending | reject | draft | `inventory.receipt.create` | Yêu cầu kiểm lại, bắt buộc lý do |

Ghi sổ kiểm hàng về: bán lại vào tồn thực, hỏng và trả NCC vào chờ xử lý; phần hỏng sinh phiếu xuất huỷ nháp `area = 'quarantine'` (ghi ở `followUps`). Dòng phải có `resell + damaged + toSupplier = scanned`; dòng `expected = 0` là sai mẫu.

### 15.4 Mã lỗi mới

| Mã | HTTP | Khi nào |
|---|---|---|
| `empty_document` | 409 | Gửi duyệt phiếu không có dòng |
| `shortage_needs_review` | 409 | Ghi sổ thẳng kiểm hàng về có phần thiếu |
| `no_shortage` | 409 | Gửi duyệt kiểm hàng về không thiếu |
| `stock_insufficient` | 422 | Không đủ khả dụng hoặc chờ xử lý để giảm; `errors` theo dòng |
| `decision_made` | 409 | `/decide` khi đã chọn cách xử lý |

## 16. Nhập hàng: đề nghị nhập, phiếu nhận, trả NCC (FE#17, sơ đồ A1, A2, B4; đề xuất 27/10/2026)

Phân hệ tuỳ chọn `purchasing`. Phiếu nhận thay phiếu nhập `receipt` cũ ở mục 15 cho hàng mua từ NCC. Kiểu dữ liệu đầy đủ ở `FE/src/types/purchasing.ts`, máy trạng thái ở `FE/src/lib/machines/purchasing.ts`. Mọi thao tác ghi gửi `version`; lệch thì 409 `version_conflict` kèm `current`.

### 16.1 Quyền

| Quyền | Vai mẫu | Dùng cho |
|---|---|---|
| `purchasing.request.manage` | Mua hàng, CEO | NCC; lập, gửi, rút đề nghị; đặt NCC; ghi kết quả giao thiếu |
| `purchasing.request.approve` | CEO | Duyệt, trả về, từ chối, loại dòng, đóng thiếu, huỷ đề nghị đã duyệt; duyệt và gửi, trả về, huỷ phiếu trả NCC |
| `purchasing.receipt.manage` | Nhân viên kho, CEO | Lập, kiểm đếm, ghi sổ, huỷ phiếu nhận |
| `purchasing.return.manage` | Mua hàng, CEO | Lập, gửi duyệt phiếu trả NCC; ghi kết quả từ NCC |

Xem danh sách và chi tiết: có ít nhất một quyền trên. Người thứ hai: người duyệt đề nghị khác người lập; người ghi sổ phiếu nhận khác người lập đề nghị; người ghi kết quả trả NCC khác người gửi. Vi phạm trả 409 `second_person_required` (mục 14.1).

### 16.2 Hợp đồng API

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/purchasing/suppliers` | xem | `search, active` | `Supplier[]` |
| GET | `/purchasing/suppliers/report` | xem | — | `SupplierReport[]` (số phiếu nhận, số lần giao thiếu, tỉ lệ lỗi) |
| POST, PUT | `/purchasing/suppliers`, `/purchasing/suppliers/:id` | `request.manage` | `SupplierInput` (+ `version` khi sửa) | `Supplier` |
| GET | `/purchasing/requests` | xem | `page, pageSize, search, status, supplierId` | `{ items: PurchaseRequestSummary[], total, page, pageSize }` |
| GET | `/purchasing/requests/:id` | xem | — | `PurchaseRequest` (dòng có `received, defective, outstanding, closedShort, excluded`) |
| POST | `/purchasing/requests` | `request.manage` | `PurchaseRequestInput` (`sourceReturnId` khi lập đề nghị bù hàng; chưa hỗ trợ tới B4, khác `null` trả 422 `errors.sourceReturnId`) | `PurchaseRequest` nháp |
| PUT | `/purchasing/requests/:id` | `request.manage` | `PurchaseRequestInput` + `version` (nháp hoặc bị trả về) | `PurchaseRequest` |
| POST | `/purchasing/requests/add-line` | `request.manage` | `{ requestId \| null, supplierId \| null, variantId, quantity }` | `PurchaseRequest` (cộng dồn khi trùng biến thể; `requestId = null` thì lập nháp mới) |
| POST | `/purchasing/requests/:id/lines/:lineId/exclude` | `request.approve` | `{ excluded, version }` (chỉ khi chờ duyệt) | `PurchaseRequest` |
| POST | `/purchasing/requests/:id/:action` | theo máy trạng thái | `{ version, reason?, expectedDeliveryDate? }` (`expectedDeliveryDate` `yyyy-mm-dd`, chỉ dùng khi `order`) | `PurchaseRequest` |
| GET | `/purchasing/goods-receipts` | xem | `page, pageSize, search, status, requestId` | `{ items: GoodsReceiptSummary[], … }` |
| GET | `/purchasing/goods-receipts/:id` | xem | — | `GoodsReceipt` |
| POST | `/purchasing/goods-receipts` | `receipt.manage` | `{ requestId, deliveryMode, note }` (đề nghị `ordered` hoặc `partially_received`) | `GoodsReceipt` đang kiểm |
| PUT | `/purchasing/goods-receipts/:id` | `receipt.manage` | `GoodsReceiptUpdateInput` | `GoodsReceipt` |
| POST | `/purchasing/goods-receipts/:id/short-resolution` | `request.manage` | `{ kind, followUpNumber?, note, version }` | `GoodsReceipt` |
| POST | `/purchasing/goods-receipts/:id/:action` | theo máy trạng thái | `{ version, reason? }` | `GoodsReceipt` |
| GET | `/purchasing/supplier-returns` | xem | `page, pageSize, search, status, supplierId` | `{ items: SupplierReturnSummary[], … }` |
| GET | `/purchasing/supplier-returns/:id` | xem | — | `SupplierReturn` |
| POST, PUT | `/purchasing/supplier-returns`, `/:id` | `return.manage` | `SupplierReturnInput` (dòng `quantity ≤ chờ xử lý`) | `SupplierReturn` |
| POST | `/purchasing/supplier-returns/:id/:action` | theo máy trạng thái | `{ version, reason?, refundAmount?, cancelDecision? }` | `SupplierReturn` |

### 16.3 Máy trạng thái

Đề nghị nhập: `draft → pending_approval` (submit) `→ approved` (approve, chốt giá, tạo SKU cho dòng sản phẩm mới) `→ ordered` (order, cộng "đang về") `→ partially_received / received` (hệ thống, theo phiếu nhận ghi sổ). Rút lại về nháp; trả về (`changes_requested`, bắt buộc lý do) rồi gửi lại; từ chối (lý do). Đóng thiếu từ `ordered`/`partially_received` (lý do; không còn phiếu đang kiểm, ngược lại `receipt_counting`): phần còn chờ bị bỏ, "đang về" giảm. Huỷ: nháp, bị trả về, chờ duyệt thì không cần lý do; đã duyệt, đã đặt cần `request.approve` và lý do; có phiếu nhận thì `has_receipts`.

Bổ sung khi làm #108 (29/10/2026): gửi duyệt và gửi lại cần NCC đang giao dịch (422 `supplier_inactive`) và mọi dòng không bị loại có giá nhập > 0 (nháp được để 0; vi phạm trả 422 `validation_failed`, `errors["lines.i.unitCost"]`). Duyệt, trả về, từ chối: CEO hoặc khách thuê một người được tự làm với đề nghị mình lập (`self_approved`). Dòng sản phẩm mới (`{ name, categoryId }`) khi duyệt sinh một sản phẩm với một biến thể không thuộc tính, SKU theo quy tắc danh mục; tên đã có sản phẩm dùng thì 422 `errors["lines.i.newProduct.name"]` và đề nghị giữ nguyên trạng thái. `PUT` thay toàn bộ dòng. Dòng bị loại có còn chờ bằng 0.

Phiếu nhận: `counting → matched` (post, chỉ khi không thiếu; ngược lại `has_shortage`), `counting → short` (post_short, khi thiếu > 0), `counting → cancelled` (lý do). Dòng: `thiếu = báo giao − đạt − lỗi giữ − trả tại chỗ`; `đạt + lỗi giữ + trả tại chỗ ≤ báo giao`, `đạt + lỗi giữ ≤ còn chờ` (`over_outstanding`); có thiếu, lỗi hoặc trả tại chỗ thì bắt buộc `reason`. Ghi sổ: đạt vào tồn thực theo giá đề nghị, lỗi giữ vào chờ xử lý và sinh phiếu trả NCC nháp (ghi ở `followUps`), "đang về" giảm theo đạt + lỗi. `short → resolved` khi ghi kết quả: `follow_up` (số phiếu nhận khác, cùng đề nghị, chưa huỷ; sai thì `errors.followUpNumber`), `close_short` (cần `request.approve`, lý do; đóng thiếu cả đề nghị), `supplier_wrong` (lý do). Ghi lần hai: 409 `resolution_recorded`.

Phiếu trả NCC: `draft → pending_approval` (submit; cần NCC `supplier_required` và dòng `empty_document`) `→ sent` (approve_send, chờ xử lý giảm). Trả về nháp (lý do). Từ `sent`: `refunded` (record_refund, `refundAmount ≥ 1`), `replaced` (record_replaced; sau đó lập đề nghị bù hàng với `sourceReturnId`), `returned_to_us` (record_rejected, hàng quay lại chờ xử lý). Huỷ (`request.approve`, lý do, `cancelDecision: 'restock' | 'write_off'`, thiếu thì `cancel_decision_required`).

### 16.4 Mã lỗi mới

| Mã | HTTP | Khi nào |
|---|---|---|
| `all_lines_excluded` | 409 | Duyệt đề nghị mà mọi dòng đã bị loại |
| `has_receipts` | 409 | Huỷ đề nghị đã có phiếu nhận |
| `receipt_counting` | 409 | Đóng thiếu khi còn phiếu đang kiểm |
| `has_shortage` | 409 | Ghi sổ thường phiếu có thiếu |
| `supplier_required` | 409 | Gửi duyệt phiếu trả chưa chọn NCC |
| `over_outstanding` | 422 | Đạt + lỗi giữ vượt còn chờ; `errors` theo dòng |
| `resolution_recorded` | 409 | Ghi kết quả giao thiếu lần hai |
| `refund_required` | 422 | Ghi hoàn tiền thiếu số tiền |
| `cancel_decision_required` | 422 | Huỷ phiếu trả không chọn cách xử lý hàng |
| `follow_up_invalid` | 422 | Số phiếu giao bù không hợp lệ |
| `supplier_inactive` | 422 | Gửi duyệt hoặc gửi lại khi NCC đã ngừng giao dịch (lúc lập, sửa thì là `validation_failed` với `errors.supplierId`) |
| `not_draft` | 409 | Sửa đề nghị không ở nháp hoặc bị trả về; sửa phiếu nhận không còn đang kiểm |

### 16.5 Nhắc việc

`GET /tasks` (mục 14.2) có bốn loại của nhập hàng, quyền, mốc và thời hạn ở bảng mục 14.2 (commerio-backend#179): đề nghị chờ duyệt (`purchase_request.approve`), phiếu nhận đang kiểm quá 24 giờ (`goods_receipt.counting`), phiếu giao thiếu chưa ghi kết quả quá 7 ngày (`goods_receipt.short`), phiếu trả NCC đã gửi quá 14 ngày chưa có kết quả (`supplier_return.sent`). Nhắc mọi phiếu đang kiểm, không riêng "người giao đã đi" (cập nhật 30/10/2026, theo 25 §4.1).

## 17. Trạng thái sản phẩm (FE#57, sơ đồ B1; đề xuất 27/10/2026)

Thay "xoá sản phẩm = lưu trữ" và "ngừng bán biến thể" ở mục 5 bằng trạng thái kinh doanh lưu trên từng SKU. Kiểu dữ liệu ở `FE/src/types/catalog.ts`, máy trạng thái ở `FE/src/lib/machines/product.ts`. Bỏ `DELETE /catalog/products/:id` và `DELETE /catalog/products/:id/variants/:variantId`; mã `last_variant`, `product_has_active_orders` không dùng nữa.

### 17.1 Ba lớp nhãn

| Lớp | Lưu hay tính | Giá trị |
|---|---|---|
| Độ hoàn thiện `readiness` | Tính | `incomplete` khi thiếu ảnh hoặc mô tả (ở cha) hoặc giá chuẩn (ở SKU); `missing` liệt kê phần thiếu. Không chặn thao tác nào |
| Trạng thái kinh doanh `businessStatus` | Lưu theo SKU | `selling`, `paused`, `discontinued`, `archived`. SKU mới luôn `selling`. `archivedAt` có giá trị khi `archived` |
| Hiện diện trên sàn `presence` | Tính từ listing | `live` (có listing đã đẩy), `pending` (đã ghép, chưa đẩy), `error` (từ FE#58), `not_listed` |

Nhãn chính của SKU: `archived → discontinued → paused →` hiện diện (`error` hiện như `live` kèm nhãn phụ "Có lỗi"). "Hết hàng" không phải trạng thái. Nhãn cha suy từ con: mọi SKU lưu trữ thì cha `status = archived` và ẩn khỏi danh sách mặc định; có SKU `live` thì "Đang bán x/n", không thì nhãn của nhiều SKU nhất; `n` không tính SKU lưu trữ.

`ProductListItem` thêm `variantTotal`, `labelCounts: Record<VariantMainLabel, number>`, `incompleteCount`, `errorCount`; `variantCount` là số SKU chưa lưu trữ. `ProductVariant` thêm `businessStatus, readiness, missing, presence, listingCount, archiveBlockers`.

### 17.2 Hợp đồng API

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/catalog/products` | `product.view` | thêm `businessStatus` (có ít nhất một SKU ở trạng thái này; không nhận `archived`) | như cũ |
| POST | `/catalog/products/:id/business-status` | `product.manage` | `{ action, variantIds? }` | `{ product: ProductDetail, applied: string[], skipped: { variantId, sku, code, reasons[] }[] }` |
| POST | `/catalog/products/:id/variants` | `product.manage` | như cũ | tổ hợp trùng SKU đã lưu trữ: 409 `variant_archived` kèm `variantId` (dùng Khôi phục, không bán lại ngầm) |

Không có `variantIds` thì áp cho mọi SKU con: SKU không có thao tác này từ trạng thái hiện tại nằm trong `skipped` (`invalid_transition`), SKU bị chặn lưu trữ nằm trong `skipped` với `reasons`. Có đúng một `variantIds` mà không làm được thì trả lỗi như máy trạng thái khác: 409 `invalid_transition` hoặc 409 `archive_blocked` kèm `reasons`. Mỗi SKU đổi trạng thái ghi một dòng nhật ký `catalog.product_variants`.

### 17.3 Máy trạng thái

| Thao tác | Từ | Đến | Việc kèm theo |
|---|---|---|---|
| `pause` | `selling`, `discontinued` | `paused` | Listing của SKU chuyển ẩn trên sàn |
| `unpause` | `paused` | `selling` | Listing hiện lại |
| `discontinue` | `selling`, `paused` | `discontinued` | Rời gợi ý nhập lại; từ `paused` thì listing hiện lại |
| `reactivate` | `discontinued` | `selling` | |
| `archive` | `discontinued` | `archived` | Gỡ mọi listing của SKU; chặn (`archive_blocked`) khi tồn thực, đang giữ, đang về hoặc chờ xử lý khác 0, hoặc còn đề nghị nhập chưa xong, phiếu nhận đang kiểm, phiếu trả NCC chưa có kết quả, phiếu kho nháp/chờ duyệt có SKU này |
| `restore` | `archived` | `discontinued` | Giữ SKU cũ |
| (hệ thống) | `archived` | `discontinued` | Có hàng vào tồn thực hoặc chờ xử lý (khách trả, NCC bù) |

Quy tắc liên phân hệ: `discontinued`, `archived` không vào gợi ý nhập lại (`belowMin = false`) và không thêm được vào đề nghị nhập (`errors.variantId = 'SKU đã ngừng nhập'`). `paused` vẫn nhập và giữ tồn bình thường.

### 17.4 Mã lỗi mới

| Mã | HTTP | Khi nào |
|---|---|---|
| `archive_blocked` | 409 | Lưu trữ một SKU còn tồn hoặc chứng từ mở; `reasons` liệt kê lý do |
| `variant_archived` | 409 | Thêm biến thể trùng tổ hợp của SKU đã lưu trữ |

## 18. Gian hàng và listing (FE#58, sơ đồ C1, C2; đề xuất 27/10/2026)

Thay trạng thái gian hàng ở mục 7 (`connected/expiring/deauthorized/disconnected`) và "đã đẩy / chưa đẩy" của listing bằng hai máy trạng thái. Kiểu dữ liệu ở `FE/src/types/shop.ts`, máy trạng thái và khác biệt theo sàn ở `FE/src/lib/machines/channel.ts`.

### 18.1 Gian hàng

#### Danh sách gian hàng và sàn kết nối được (29/10/2026, FE#99 / commerio-backend#163)

**Trạng thái:** đường dẫn và response danh sách gian hàng dưới đây được đối chiếu với router/OpenAPI BE hiện có. Endpoint danh sách sàn là phần mới của #163, **chưa triển khai** tại lúc đối chiếu. Cách FE lọc/phân trang bên dưới là **đề xuất chờ Thành (BE) và Khoa (FE) duyệt**, chưa thay thế quyết định đã duyệt khác.

Mọi đường dẫn trong bảng tính từ `/api/v1`, theo quy ước chung. Module `channel` được mount tại `/api/v1/channel`; không dùng `/api/v1/shops/platforms`.

| Method | Đường dẫn | Quyền | Response | Tình trạng |
|---|---|---|---|---|
| GET | `/channel/shops` | `channel.shop.view` | `{ items: Shop[] }`; toàn bộ gian hàng thuộc công ty trong token, gồm `connecting`, `active`, `needs_reauth`, `disconnected`; cũ trước | BE hiện có, schema `ShopList`. Không có `total`, `page`, `pageSize`; BE hiện không xử lý `search`, `platform`, `status` |
| GET | `/channel/shops/platforms` | `channel.shop.view` | `{ items: ShopPlatform[] }`, với `ShopPlatform = { platform: string, name: string, connectable: true, methods: ('oauth' \| 'token')[] }` | Có từ commerio-backend#163; `platform` là mã sàn BE hỗ trợ, không phải nhãn hiển thị |

Quy tắc endpoint mới theo phạm vi #163:

- Chỉ trả sàn có adapter đã đăng ký **và** đủ cấu hình cho ít nhất một cách nối. Các mục trả về có `connectable: true`; FE vẫn kiểm cờ này trước khi cho kết nối.
- `methods` là các cách nối dùng được trên môi trường này, mỗi adapter tự khai theo chuẩn sàn của nó (`connectMethods()` của `MarketplaceAdapter`): `oauth` (`authorize-url` rồi `callback`), `token` (dán token lấy trên console của sàn, `POST /channel/shops/:platform/token`). Lazada: có key, secret thì có `token`; có thêm `LAZADA_REDIRECT_URL` thì có cả `oauth`. FE hiện nút theo `methods`, không viết cứng theo sàn.
- Không có adapter đủ cấu hình thì trả **200 `{ items: [] }`**. Không trả khóa, token, secret hoặc URL nội bộ.
- Không có sàn `mock` ở BE (chưa có adapter); sàn giả lập WireMock (commerio-backend#115) chạy qua chính adapter Lazada bằng `LAZADA_API_URL`. MSW có thể trả đủ bốn sàn cho trình diễn.
- Đăng ký route tĩnh `/shops/platforms` **trước** `/shops/:id`, tránh hiểu `platforms` là ID gian hàng. Quyền và phạm vi công ty giống danh sách gian hàng.
- `GET /channel/shops/:platform/authorize-url` trả 422 `marketplace_unsupported` khi không có adapter hoặc adapter thiếu cấu hình. Danh sách sàn đã tải không thay thế kiểm tra này tại BE.

Đề xuất chỉnh FE/mock để khớp BE hiện có:

1. HTTP client đọc `/channel/shops` dưới dạng `{ items }`, không gửi bộ lọc/phân trang lên endpoint này. FE tìm theo tên/mã gian hàng (không phân biệt hoa thường), lọc `platform`, `status`, rồi phân trang trên kết quả. `total` nếu cần cho bảng là giá trị tính tại FE, không phải trường response BE.
2. Ô lọc **Sàn** lấy mã sàn duy nhất từ toàn bộ `items` **trước** lọc/phân trang, kể cả gian hàng đã ngắt; không lấy từ danh sách adapter kết nối được. Đổi trang/từ khóa không làm mất lựa chọn sàn.
3. Khu **Kết nối gian hàng** lấy từ `/channel/shops/platforms`, dùng `name` do API trả, chỉ thêm gợi ý FE khi có. Không suy danh sách kết nối từ enum hoặc gian hàng cũ. Rỗng hiện: “Chưa có sàn nào được bật. Liên hệ quản trị nền tảng để kết nối sàn mới.”
4. Hai query có cache theo công ty và trạng thái tải/lỗi riêng. Danh sách sàn lỗi thì hiện nút thử lại, không chặn bảng gian hàng và không dùng bốn sàn viết cứng làm fallback. Không có quyền kết nối thì ẩn khu kết nối.
5. MSW `/channel/shops` trả đúng `{ items }` như BE; `/channel/shops/platforms` trả `{ items }` và đặt trước handler `/:id`. Rà cả nơi dùng `useShops`: trang gian hàng, chọn gian hàng cho bảng giá, hàng chờ kiện và trang mô phỏng sàn.

Kiểm thử cần có trước khi đóng FE#99: response thật không có `total` vẫn lọc/phân trang đúng; danh sách có nhiều trang không làm thiếu sàn trong bộ lọc; chỉ hiện sàn API trả và cho kết nối; danh sách rỗng/lỗi/thử lại; đổi công ty không lẫn cache; MSW mặc định đủ bốn sàn nhưng BE chưa cấu hình trả rỗng. Thay đổi trên chưa bao gồm sửa các API listing/đồng bộ ngoài phạm vi hai issue.

| Thao tác | Từ | Đến | Ai | Việc kèm theo |
|---|---|---|---|---|
| (OAuth lần đầu) | — | `connecting` | `shop.connect` | Callback trả `created: true`; FE mở wizard thiết lập. Ghép, đẩy gọi được (token đã có) nhưng chưa kéo đơn |
| `finish_setup` | `connecting` | `active` | `shop.connect` | Xem 18.2 |
| `lose_auth` | `connecting`, `active` | `needs_reauth` | hệ thống | Refresh token thất bại, hết hạn uỷ quyền, hoặc sàn trả lỗi mất uỷ quyền khi gọi API (seller gỡ ứng dụng). Từ `connecting`: seller gỡ app khi đang thiết lập (commerio-backend#171). Việc đẩy tồn xếp hàng chờ (`pendingJobs`), listing chuyển `stockSync = pending` |
| `reconnect` | `needs_reauth`, `disconnected` | `active` | `shop.connect` | Dùng lại bản ghi cũ; chạy hàng chờ, đưa lên lại listing gỡ do ngắt, kéo đơn từ `lastOrderSyncAt`. Callback trả `reconnect: { pulledFrom, relisted, jobsRun }` |
| `disconnect` | `connecting`, `active`, `needs_reauth` | `disconnected` | `shop.disconnect` | Listing còn trên sàn chuyển `delisted` (đánh dấu gỡ do ngắt); `zeroStock: true` thì đẩy tồn 0 trước. Hàng chờ bỏ. Xoá token |
| `resume_setup` (chỉ BE) | `disconnected` | `connecting` | `shop.connect` | Nối lại gian hàng ngắt khi chưa thiết lập (chưa có `orderCutoffAt`): về `connecting` để chạy thiết lập, callback trả `created: false`, `reconnect: null` (commerio-backend#103) |

"Sắp hết hạn" không còn là trạng thái: là nhãn phụ khi `active` và `tokenExpiringSoon` (BE tính, cách tính ở 18.4). Việc cần làm `shop.reauth` lấy gian hàng `needs_reauth` (quá hạn) hoặc sắp hết hạn (sắp đến hạn).

`Shop` thêm `orderCutoffAt` (mốc kéo đơn, null khi chưa thiết lập) và `pendingJobs`. `listingCount` chỉ đếm listing còn trên sàn.

### 18.2 Thiết lập lần đầu (commerio-backend#104)

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/shops/:id/setup` | `shop.connect` | | `{ suggestions: { externalSkuId, title, variantId, sku, available, platformStock }[], unmatchedRemote }`. Gợi ý là SKU sàn có SKU người bán trùng SKU Commerio. Gian hàng không ở `connecting`: 409 `invalid_transition` |
| POST | `/channel/shops/:id/setup` | `shop.connect` | `{ externalSkuIds, openingStock: 'push' \| 'stocktake' }` | `{ shop, matched, stocktakeNumber }` |

Kiểm: `openingStock` hợp lệ; mọi `externalSkuIds` còn trong gợi ý. Sai thì 422 với `errors` theo trường. Mỗi SKU chọn tạo listing `live` (listing có sẵn trên sàn). `push`: đẩy khả dụng ngay. `stocktake`: SKU có số trên sàn khác khả dụng giữ `stockSync = pending` và sinh một phiếu kiểm kê nháp (mục 15) gồm các SKU đó, số đếm điền sẵn bằng tồn thực; phiếu ghi sổ thì đẩy tồn.

**Mốc kéo đơn `orderCutoffAt`** (commerio-backend#169, theo `25` §6.1; đề xuất 30/10/2026, chờ duyệt). BE đặt, FE không gửi; FE cũ còn gửi thì BE bỏ qua.
- `push`: mốc là lúc gọi route này.
- `stocktake`: mốc là thời điểm đếm của phiếu kiểm kê đầu kỳ (`stocktakeNumber`). Tới khi phiếu ghi sổ, gian hàng ở chế độ chờ đầu kỳ (`25` §6.1 bước 3); ghi sổ xong BE đặt lại `orderCutoffAt` theo thời điểm đếm.
- Thiết lập xong, BE kéo một lượt **đơn còn mở** (chưa bàn giao) bất kể ngày đặt, lọc theo trạng thái đơn của sàn chứ không theo mốc cập nhật. Kiện chưa bàn giao: giữ hàng. Kiện bàn giao trước mốc: chỉ lưu. Kiện bàn giao sau mốc: trừ tồn.
- Các lượt kéo sau bỏ đơn đặt trước mốc, trừ đơn đã có trong DB (đơn mở kéo ở lượt đầu vẫn nhận cập nhật).

### 18.3 Listing

`ChannelListing` thêm `status`, `rejectReason`, `pushError`, `pushAttempts`, `hiddenBy ('platform' | 'zero_stock' | null)`, `stockSync`, `priceSync` (`synced | pending | error`), `platformStock`. Chưa có bản ghi là `not_listed` (FE hiện "Chưa lên sàn").

| Thao tác | Từ | Đến | Ai |
|---|---|---|---|
| `push` | `push_failed`, `rejected`, `delisted`, `live`, `under_review` (và tạo mới) | `pushing` | `listing.manage` |
| `go_live` / `send_review` | `pushing` | `live` (Shopee, sàn giả lập) / `under_review` (Lazada, TikTok) | sàn |
| `fail` | `pushing` | `push_failed` | sàn: lỗi vĩnh viễn, hoặc lỗi tạm thử 5 lần trong 30 phút vẫn hỏng |
| `approve` / `reject` | `under_review` | `live` / `rejected` (kèm `rejectReason`) | sàn; duyệt theo sản phẩm nên mọi SKU cùng `externalProductId` đi cùng |
| `hide` / `unhide` | `live` ↔ `hidden` | | hệ thống, theo trạng thái SKU (mục 17). Sàn không ẩn riêng phân loại (Shopee) thì đẩy tồn 0, `hiddenBy = zero_stock` |
| `hold` / `release` | `live`, `hidden` → `platform_hold` → `live` | | sàn |
| `delist` | mọi trạng thái còn trên sàn trừ `pushing` | `delisted` | `listing.manage`; giữ ghép để đẩy lại |

Hiện diện của SKU (mục 17.1) suy từ listing còn trên sàn: có `push_failed`, `rejected`, `platform_hold` thì `error`; có `live`, `hidden` thì `live`; còn lại `pending`. Cờ "Lệch tồn sàn" ở tồn kho (mục 15) là có listing còn trên sàn với `stockSync = error`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/channel/shops/:id/disconnect` | `shop.disconnect` | `{ version, zeroStock }` | `Shop`. `zeroStock` khi gian hàng không gọi được sàn: 422 `zero_stock_unavailable` |
| POST | `/channel/shops/:id/listings/:variantId/delist` | `listing.manage` | `{ version }` | `ChannelListing`. Sai trạng thái: 409 `invalid_transition` |
| POST | `/channel/shops/:id/listings/push` | `listing.manage` | `{ variantIds, imageUrls? }` (18.5) | thêm `status` vào từng kết quả. Thất bại theo dòng: `push_in_progress`, `platform_hold`, `price_missing` và các mã ở 18.5 |

Sàn giả lập (mục 14) thêm sự kiện: `shop.deauthorized`, `shop.outage` (bật/tắt lỗi tạm), `listing.push_timeout`, `listing.approved`, `listing.rejected` (chỉ Lazada, TikTok), `listing.hold`, `listing.release`. Sự kiện listing nhận `params.sku` (SKU Commerio hoặc SKU người bán), bỏ trống thì áp cho mọi listing hợp lệ.

### 18.4 Kết nối sàn thật và đồng bộ theo SKU (commerio-backend#103, #104; FE#73; đề xuất 28/10/2026)

Đường dẫn dùng `:platform` (`lazada`, sau này `shopee`, `tiktok`) theo adapter sàn ở #103. BE kiểm `:platform` theo danh sách adapter đã đăng ký, không theo danh sách viết cứng (commerio-backend#170). Sàn chưa có adapter, hoặc adapter chưa có năng lực đó: 422 `marketplace_unsupported` (mục 1.1 R9).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/shops` | `shop.view` | | `{ items: Shop[] }` (R6), cũ trước. Thay `Page<Shop>` của mock cũ |
| GET | `/channel/shops/:id` | `shop.view` | | `Shop` kèm `statusHistory` (R7). Công ty khác: 404 |
| GET | `/channel/shops/:platform/authorize-url` | `shop.connect` | | `{ url }`. `state` là token ký, hết hạn sau 10 phút, gắn công ty, người bấm và sàn (không lưu DB, không cần Redis). Nối lại cũng dùng route này: gian hàng nhận ra theo mã seller sàn trả về, không cần `shopId`. FE chuyển trang sang `url` |
| POST | `/channel/shops/:platform/callback` | `shop.connect` | `{ state, params: Record<string, string> }` | 201 khi có gian hàng tạo mới, 200 khi chỉ nối lại: `{ shop: Shop, created: boolean, reconnect: { pulledFrom, relisted, jobsRun } \| null, shops: { shop, created, reconnect }[] }` như 18.1. `params` là mọi query trên URL callback trừ `state` (Lazada: `code`; Shopee: `code` kèm `shop_id` hoặc `main_account_id`), adapter tự đọc (commerio-backend#170). Một lần uỷ quyền có thể gắn nhiều gian hàng (tài khoản chính Shopee): `shops` đủ cả, `shop`/`created`/`reconnect` là của phần tử đầu. FE mở wizard khi chỉ một gian hàng và `shop.status = connecting`; nhiều gian hàng thì về danh sách |
| POST | `/channel/shops/:platform/token` | `shop.connect` | `{ accessToken, refreshToken? }` | Như `callback`. Nối bằng token lấy trên console của sàn: shop thử Lazada không có mật khẩu nên không đi OAuth được (`tich-hop-san/lazada.md` §2). Có `refreshToken` thì BE làm mới một lần để biết hạn; không có thì `accessExpiresAt`, `refreshExpiresAt` là null, hết hạn thì dán token mới (commerio-backend#103) |

Trang FE `/channel/:platform/callback` đọc `state`, `error` trên URL và gửi mọi query còn lại vào `params`, không tự chọn tham số theo sàn (FE#103). Có `error` (người dùng bấm từ chối trên sàn) thì FE báo và không gọi BE. Seller ngoài whitelist của app (app in-house đang thử) bị Lazada chặn ngay trên trang uỷ quyền, không có `code`: BE không nhận được lỗi này nên không có mã `seller_not_whitelisted` (tài liệu Lazada "Seller authorization" FAQ Q2; `/auth/token/create` chỉ có lỗi `MissingParameter`, `IncompleteSignature`, `InvalidCode`).

Mã lỗi mới:

| HTTP | `code` | Khi nào | FE báo |
|---|---|---|---|
| 422 | `oauth_state_invalid` | `state` sai hoặc quá 10 phút | Phiên kết nối đã hết hạn, bấm Kết nối lại |
| 409 | `shop_connected_elsewhere` | Seller đang gắn (chưa ngắt) với công ty khác | Gian hàng này đã kết nối ở công ty khác |
| 422 | `marketplace_unsupported` | `zeroStock: true` khi ngắt, trước khi #104 làm đẩy tồn | Chưa hỗ trợ đẩy tồn 0 khi ngắt |

`Shop` thêm `refreshExpiresAt` (ISO, null với sàn giả lập hoặc token dán tay), `tokenExpiringSoon` (boolean, BE tính), `region` (null được), `authExpiresAt` (ISO, null được: hạn uỷ quyền seller chọn trên sàn, Shopee 7–365 ngày; Lazada không có). `pendingJobs` là 0 tới khi có hàng chờ (#102). Một seller chỉ gắn một công ty tại một thời điểm; công ty khác nối được sau khi công ty đang gắn ngắt. Access token tự làm mới khi tới **ngưỡng adapter khai** (#102, commerio-backend#171; Lazada: còn dưới 24 giờ; Shopee: access chỉ sống 4 giờ). Làm mới chạy trong khoá theo gian hàng, vì refresh token của một số sàn chỉ dùng được một lần. Nhãn "Sắp hết hạn" (`tokenExpiringSoon`) **tính theo hạn gần hơn trong `authExpiresAt`, `refreshExpiresAt`, còn dưới 3 ngày**; FE dùng trường BE trả, không tự tính. Tới hạn đó thì chỉ người dùng kết nối lại được.

`ShopPlatform` (18.1) và `Shop` thêm `capabilities: { listingReview: boolean, hideBy: 'deactivate' | 'zero_stock' }` do adapter khai: `listingReview` là sàn duyệt listing trước khi bán, `hideBy` là cách ẩn listing. FE rẽ nhánh theo năng lực, không theo mã sàn (commerio-backend#170, FE#102).

`ChannelListing` thêm:
- `qcAlert: { reason: string, at: string } | null`: sàn báo lỗi QC (`GetQCAlertProducts`).
- `stockSyncError`, `priceSyncError: { code: string, message: string, at: string } | null`: lỗi lần đẩy gần nhất **của riêng SKU đó**. Đẩy theo lô, SKU lỗi không đánh lỗi cả lô. `message` là câu của sàn, FE hiện nguyên văn.

Kéo đơn (commerio-backend#105; 29/10/2026):

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/channel/shops/:id/orders/pull` | `shop.sync` | | `{ pulled, created, updated }`: số đơn có cập nhật mới đã lấy chi tiết, số đơn mới, số đơn đổi trạng thái, cờ hoặc kiện. Gian hàng chưa kết nối: 409 `shop_not_connected`; sàn lỗi tạm: 503 `marketplace_unavailable` (các đơn trước lỗi đã lưu) |

BE tự kéo mỗi 5 phút, từ mốc `lastOrderSyncAt` (lần đầu: `orderCutoffAt` lúc thiết lập) lùi 2 phút; đơn đặt trước `orderCutoffAt` bỏ qua. Nút "Đồng bộ đơn" ở danh sách gian hàng gọi route này (thay `POST /channel/shops/:id/sync` chỉ có trong mock), xong thì làm mới danh sách gian hàng và đơn.

Không có webhook nhận đơn từ sàn: Lazada chỉ gửi push tới HTTPS có chứng chỉ OV hoặc EV, nhóm không xin được (commerio-backend#133, #135 đóng 31/10/2026). Đơn và trạng thái về bằng kéo định kỳ (`POST /channel/shops/:id/orders/pull` và vòng 5 phút, commerio-backend#105); mất uỷ quyền phát hiện khi gọi sàn bị từ chối.

### 18.5 Listing trên sàn thật (commerio-backend#104; FE#73; 28/10/2026)

Bản cơ bản cho luồng 3. Một SKU Commerio là một sản phẩm trên sàn, chưa dùng phân loại; SellerSku = SKU Commerio. Gọi sàn ngoài giao dịch: listing ghi `pushing` trước, gọi sàn, rồi ghi kết quả.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/shops/:id/categories?search=` | `listing.manage` | | `{ items: { externalId, name }[] }`: danh mục lá của sàn, `name` là cả đường dẫn, tối đa 50 |
| GET | `/channel/shops/:id/categories/:externalId/attributes` | `listing.manage` | | `{ items: { name, label, options[] }[] }`: thuộc tính bắt buộc cấp sản phẩm; tên, mô tả, giá, kích thước gói BE tự điền |
| GET | `/channel/shops/:id/category-maps` | `shop.view` | | `{ items: CategoryMap[] }` |
| PUT | `/channel/shops/:id/category-maps/:categoryId` | `listing.manage` | `{ externalCategoryId, attributes, version \| null }` | `CategoryMap` (`categoryId, platform, externalCategoryId, attributes, version, updatedAt`). Thuộc tính bắt buộc thiếu hoặc ngoài lựa chọn: 422 `errors["attributes.<tên>"]` |
| GET | `/channel/shops/:id/listings` | `shop.view` | | `{ items: ListingRow[] }` (R6, thay mảng trần của mock): biến thể đang bán, `price` là giá chuẩn, `priceSource: 'standard' \| null`, `thumbnailUrl: null` |
| POST | `/channel/shops/:id/listings/push` | `listing.manage` | `{ variantIds (1–20), imageUrls?: { [productId]: url[] } }` | `{ results: PushResult[] }`. Xem dưới |
| POST | `/channel/shops/:id/listings/sync` | `shop.sync` | | `{ checked, changed, pushed, errors }`. Xem dưới |
| POST | `/channel/shops/:id/listings/:variantId/delist` | `listing.manage` | `{ version }` | `ChannelListing`. Tắt sản phẩm trên sàn rồi `delisted` |
| GET, POST | `/channel/shops/:id/setup` | `shop.connect` | như 18.2 | như 18.2. `openingStock: 'stocktake'` chưa hỗ trợ (cần phiếu kiểm kê, #112): 422 `errors.openingStock`. `unmatchedRemote` luôn 0 (không quét cả shop thử dùng chung) |

Gian hàng không ở `connecting`/`active` hoặc không còn token: 409 `shop_not_connected`.

**Ghép danh mục.** Lazada cần danh mục lá và thuộc tính bắt buộc của danh mục. Ghép theo danh mục Commerio, lưu ở `channel.category_maps`. `product.product_channel_specs` (theo từng sản phẩm, `Documents/19`) chưa dùng: làm khi cần đặt danh mục riêng cho một sản phẩm.

**Đẩy.** Ảnh: catalog chưa lưu ảnh nên lần đầu đẩy một sản phẩm phải gửi `imageUrls` (URL công khai, JPG/PNG ≥ 330×330, ≤ 1MB); BE đưa lên sàn và giữ URL trên sàn cho lần sau. Sàn cho bán ngay (Lazada trả `item_status: Active`, gọi thật 28/10) thì `pushing → live` (`go_live`), không thì `under_review`. `PushResult.code` theo dòng:

| `code` | Khi nào |
|---|---|
| `not_found` | Biến thể không có hoặc ngừng bán |
| `push_in_progress`, `platform_hold` | Như 18.3 |
| `already_listed` | Đã có sản phẩm trên sàn: giá, tồn cập nhật bằng `sync`; sửa nội dung chưa làm |
| `price_missing` | Chưa có giá chuẩn |
| `category_unmapped` | Danh mục chưa ghép với danh mục sàn |
| `dimensions_missing` | Thiếu cân nặng hoặc kích thước gói (sàn bắt buộc) |
| `images_missing` | Chưa có ảnh trên sàn và không gửi `imageUrls` |
| `marketplace_rejected` | Sàn từ chối; `message` là câu của sàn; listing `push_failed` |
| `marketplace_unavailable` | Sàn lỗi tạm; listing `push_failed`, `pushAttempts + 1` |

**Đồng bộ.** Đọc trạng thái sàn chỉ theo SellerSku của công ty: duyệt → `approve`, từ chối → `reject` kèm `rejectReason`, khoá → `hold`, gỡ khoá → `release`; listing kẹt `pushing` quá 30 phút → `fail`. Rồi đẩy giá chuẩn và số khả dụng của listing có `stockSync`/`priceSync` khác `synced`, theo lô 20; lỗi ghi vào `stockSyncError`/`priceSyncError` của đúng SKU. `inventory.stock_changed` chỉ đánh dấu `stockSync = pending`, lần `sync` sau mới đẩy. Chạy tay tới khi #102 chạy định kỳ.

**Ngắt kèm `zeroStock`.** Đẩy tồn 0 cho listing còn trên sàn trước khi ngắt; không gọi được sàn: 422 `zero_stock_unavailable`, chưa ngắt (thay `marketplace_unsupported` ở 18.4).

`ChannelListing` thêm `stockSyncError`, `priceSyncError` (`{ code, message, at } | null`), `qcAlert` (luôn `null`, chưa đọc QC), `lastPushedAt`, `lastPushedPrice`; `externalProductId`, `externalSkuId`, `sellerSku` null được (listing đang đẩy lần đầu).

Lazada (gọi thật 28/10/2026, `tich-hop-san/lazada.md`): đổi giá, tồn phải gửi `ItemId` + `SkuId` (Lazada đã bỏ `SellerSku` ở API này); lỗi nghiệp vụ sản phẩm cũng mang `type: ISP`.

## 19. Đơn bán và kiện (FE#59, sơ đồ D1, D2; đề xuất 27/10/2026)

Thay enum đơn 9 trạng thái (mục 12), lô nhặt và xuất kho theo đơn bằng hai máy trạng thái: đơn 4 trạng thái, kiện là đơn vị giữ hàng, đóng gói, bàn giao, giao. Bỏ route `/fulfillment/orders`, `/fulfillment/batches*`, `/sales/orders/:id/delivery`. Kiểu dữ liệu ở `FE/src/types/{sales,fulfillment}.ts`, bảng chuyển và luật suy ra ở `FE/src/lib/machines/order.ts`.

### 19.1 Đơn

| Thao tác | Từ | Đến | Ai | Điều kiện |
|---|---|---|---|---|
| `confirm` | `unpaid` | `processing` | `sales.order.create` | Chỉ đơn COD không phải đơn sàn: sai thì 409 `not_allowed_for_source` / `payment_required`. Thiếu hàng vẫn xác nhận, kiện ở `backordered` |
| `pay` | `unpaid` | `processing` | hệ thống | Cổng thanh toán báo trả (mục 12), hoặc sàn báo đã trả |
| `complete` | `processing` | `completed` | hệ thống | Xem `completionBlocker` dưới đây |
| `cancel` | `unpaid`, `processing` | `cancelled` | `sales.order.cancel`, bắt buộc `reason` | Không phải đơn sàn (`not_allowed_for_source`); chưa kiện nào rời kho (`already_handed_over`) |
| `platform_cancel` | `unpaid`, `processing` | `cancelled` | sàn | |

`Order` thêm: `flags[]` (`needs_attention, unmapped_sku, cancel_requested, cancelling, platform_cancelled, due_soon, return_requested, cod_mismatch, shop_disconnected`), `stage` (giai đoạn hiển thị, suy ra), `outcome` (`full | partial | none`, khi hoàn tất), `completionBlocker` (`packages_open | return_window | return_requested | cod_unconfirmed | null`), `returnWindowEndsAt`, `rawMarketplaceStatus`, `shipBy`, `packages: PackageSummary[]`. Dòng đơn sàn thêm `externalSku`; `variantId = null` thì cờ `unmapped_sku`. Bỏ `isShortStock` và cột `available` ở dòng.

**Giai đoạn** (`stageOf`): huỷ, hoàn tất giữ nguyên; `unmapped` khi có cờ; `unpaid` thì `awaiting_confirmation` (COD người bán) hoặc `awaiting_payment`; cờ Đang huỷ thì `cancelling`; có kiện `lost`, `delivery_failed`, `returning` thì hiện trạng thái đó; mọi kiện đã dừng thì `awaiting_completion`; còn lại là trạng thái của kiện chậm nhất. FE hiện kèm "x/y kiện đã giao".

**Hoàn tất**: mọi kiện dừng (`delivered, returned, lost, cancelled`), qua 7 ngày từ kiện giao cuối, không còn yêu cầu trả mở, đơn COD người bán đã được kế toán xác nhận tiền. Kết quả tính trên kiện chưa huỷ.

**Huỷ**: kiện `reserved`/`backordered` huỷ ngay và nhả hàng; kiện đã đóng gói (`packed`, `awaiting_pickup`) gắn cờ `needs_open`, `openPurpose = cancel`, đơn mang cờ `cancelling` tới khi mở hết rồi mới sang `cancelled`. Mã thanh toán còn hiệu lực bị huỷ; đơn đã trả trước sang Chờ hoàn tiền (mục 12).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/sales/orders` | `sales.order.view` | thêm `stage`, `flag`; `status` nhận 4 giá trị mới | `Page<OrderSummary>` |
| POST | `/sales/orders` | `sales.order.create` | như mục 12 | `Order`; tạo một kiện mặc định, giữ hàng ngay nếu đủ, không thì `backordered` (không còn 409 `insufficient_stock`) |
| POST | `/sales/orders/:id/confirm` | `sales.order.create` | `{ version }` | `Order` |
| POST | `/sales/orders/:id/cancel` | `sales.order.cancel` | `{ version, reason }` (≤ 500 ký tự) | `{ order, pendingOpen }` (số kiện chờ mở). Đơn đang huỷ: 409 `invalid_transition` |

### 19.2 Kiện

`Package`: `id, code (KH-000001), order { id, code, status }, source, shop, customerName, status, flags[] (needs_open, needs_attention, lost_reported), flagNote, openPurpose, selfDelivery, paymentMethod, paymentStatus, trackingCode, platformPackageCode, shipBy, lines[] { variantId, sku, productName, attributesLabel, quantity }, totalQty, handedOverAt, deliveredAt, deliveredBy, lostReport { by, at, claimCode }, createdAt, version`, chi tiết thêm `statusHistory` (mục 14).

| Thao tác | Từ | Đến | Ai | Ghi chú |
|---|---|---|---|---|
| `hold` / `reclaim` | `backordered` ↔ `reserved` | | hệ thống | Khả dụng tăng thì chia cho kiện thiếu (hạn sớm, về trước), giữ nguyên kiện; tồn thực giảm thì lấy lại phần giữ của kiện chưa đóng gói, đơn chưa trả trước |
| `pack` | `reserved` | `packed` | `fulfillment.order.process` | Đơn phải `processing` (`order_not_processing`); số quét khớp từng dòng (`scan_mismatch`) |
| `mark_ready` | `packed` | `awaiting_pickup` | `fulfillment.order.process` | Không áp kiện tự giao (`self_delivery`). Sinh mã vận đơn, đơn sàn có mã kiện sàn |
| `hand_over` | `awaiting_pickup` | `in_transit` | `fulfillment.order.process` | Phiếu xuất theo kiện, tồn thực giảm đúng một lần, nhả Đang giữ; hoá đơn lập ở lần bàn giao đầu của đơn |
| `undo_handover` | `in_transit` | `awaiting_pickup` | `fulfillment.handover.revert`, bắt buộc lý do | Phiếu nhập đảo, hàng giữ lại cho kiện |
| `open` / `open_cancel` | `packed`, `awaiting_pickup` | `reserved` / `cancelled` | `fulfillment.order.process` | `open_cancel` khi kiện chờ mở để huỷ hoặc đơn đã/đang huỷ; nhả hàng |
| `self_deliver` | `packed` | `self_delivering` | `fulfillment.delivery.update` | Chỉ kiện tự giao (`carrier_delivery`); hàng rời kho như bàn giao |
| `deliver` | `in_transit`, `self_delivering`, `delivery_failed` | `delivered` | `fulfillment.delivery.update` | Đơn sàn: `not_allowed_for_source` |
| `fail` | `in_transit`, `self_delivering` | `delivery_failed` | `fulfillment.delivery.update`, bắt buộc lý do | như trên |
| `redeliver` | `delivery_failed` | `in_transit` / `self_delivering` | `fulfillment.delivery.update` | Chọn nhánh theo `selfDelivery` |
| `return` | `in_transit`, `delivery_failed`, `self_delivering` | `returning` | `fulfillment.delivery.update` | như trên |
| `receive_return` | `returning` | `returned` | `fulfillment.order.process` | Mã quét là mã kiện hoặc mã vận đơn (`package_mismatch`); sinh phiếu kiểm hàng về (mục 15) |
| `lose` | `awaiting_pickup`, `in_transit`, `delivery_failed`, `returning`, `self_delivering` | `lost` | `fulfillment.order.process`, người thứ hai | Hai bước: báo (mã khiếu nại) rồi người khác xác nhận; kiện tự giao còn phải khác người đi giao |
| `found` | `lost` | `returned` | `fulfillment.order.process` | Sinh phiếu kiểm hàng về |

Sàn đẩy trạng thái kiện: chuyển có trong bảng thì áp; nhảy tới trên đường chính `reserved → packed → awaiting_pickup → in_transit → delivered` thì áp và bù tồn một lần; còn lại gắn cờ `needs_attention`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/fulfillment/packages` | `fulfillment.order.process` | `tab` (`backordered, reserved, packed, awaiting_pickup, shipping, delivery_failed, returning, needs_open`; mặc định `reserved`), `search` (mã kiện, mã đơn, mã vận đơn), `source`, `shopId`, phân trang | `Page<PackageSummary> & { counts: Record<tab, number> }`. Tab `reserved` chỉ gồm kiện của đơn `processing`; sắp theo hạn bàn giao |
| GET | `/fulfillment/packages/:id` | `fulfillment.order.process` | | `Package` |
| GET | `/fulfillment/pick-list` | `fulfillment.order.process` | `ids` (phẩy), bỏ trống là mọi kiện Cần đóng gói | danh sách nhặt gộp theo biến thể, kèm số kiện |
| POST | `/fulfillment/packages/:id/pack` | `fulfillment.order.process` | `{ version, lines: { variantId, quantity }[] }` | `Package`; lệch thì 422 `scan_mismatch`, `errors["lines.<variantId>"]` |
| POST | `/fulfillment/packages/:id/ready` | `fulfillment.order.process` | `{ version }` | `Package` |
| POST | `/fulfillment/packages/hand-over` | `fulfillment.order.process` | `{ packages: { id, version }[] }` (1..50) | `{ handedOver: { id, code, issue: { id, number } }[], failed: { packageId, code, detail }[] }`; từng kiện riêng, kiện lỗi không chặn kiện khác |
| POST | `/fulfillment/packages/:id/undo-handover` | `fulfillment.handover.revert` | `{ version, reason }` | `Package` |
| POST | `/fulfillment/packages/:id/open` | `fulfillment.order.process` | `{ version }` | `Package` |
| POST | `/fulfillment/packages/:id/split` | `fulfillment.order.process` | `{ version, parts: { variantId, quantity }[][] }` | `Order`. Chỉ kiện `reserved`/`backordered` (đã đóng gói: 409 `package_sealed`); kiện cũ còn ít nhất một món; kiện mới mang theo hàng đã giữ |
| POST | `/fulfillment/packages/:id/self-deliver` | `fulfillment.delivery.update` | `{ version }` | `Package` |
| POST | `/fulfillment/packages/:id/delivery` | `fulfillment.delivery.update` | `{ version, action: deliver \| fail \| redeliver \| return, reason? }` | `Package` |
| POST | `/fulfillment/packages/:id/receive-return` | `fulfillment.order.process` | `{ version, code }` | `Package` |
| POST | `/fulfillment/packages/:id/report-lost` | `fulfillment.order.process` | `{ version, claimCode }` (≤ 100) | `Package` (trạng thái giữ nguyên, cờ `lost_reported`). Đã báo: 409 `already_reported` |
| POST | `/fulfillment/packages/:id/confirm-lost` | `fulfillment.order.process` | `{ version }` | `Package`. Chưa báo: 409 `not_reported`; cùng người báo: 409 `second_person_required` |
| POST | `/fulfillment/packages/:id/found` | `fulfillment.order.process` | `{ version }` | `Package` |

Mọi route kiện kiểm `version` (409 `version_conflict` kèm `current`) và trả 409 `invalid_transition` khi sai trạng thái, như mục 14. Mã lỗi mới FE đã có câu báo: `already_handed_over, order_not_processing, self_delivery, carrier_delivery, scan_mismatch, package_mismatch, package_sealed, already_reported, not_reported`.

Sàn giả lập (mục 14) thêm sự kiện:

- `order.created`: đơn `unpaid`, kiện giữ hàng ngay nếu đủ; SKU chưa ghép thì cờ `unmapped_sku`, chưa lập kiện.
- `order.paid`: đơn sang `processing` (`READY_TO_SHIP`).
- `package.shipping_update`: `params.target = "<mã kiện> <in_transit | delivered | delivery_failed | returning>"`, áp luật nhảy bước ở trên.
- `order.platform_cancelled`: chưa kiện nào rời kho thì huỷ như người bán huỷ; đã có thì cờ `platform_cancelled`, kiện chạy tiếp.
- `order.complete_job`: chạy job hoàn tất.

### 19.3 Thao tác đơn sàn như trên Seller Center (commerio-backend#105, #106; FE#74; đề xuất 28/10/2026)

Việc làm được trên Seller Center thì làm được trong app. Route `POST /sales/orders/:id/cancel` ở 19.1 vẫn chặn đơn sàn (`not_allowed_for_source`); đơn sàn huỷ bằng route riêng dưới đây.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/sales/orders/:id/cancel-reasons` | `sales.order.cancel` | | `{ items: { id: string, label: string }[] }`. BE gọi validate của sàn; sàn không cho huỷ thì 409 `marketplace_rejected` kèm `platformMessage`. Đơn tay: 422 `not_allowed_for_source` |
| POST | `/sales/orders/:id/platform-cancel` | `sales.order.cancel` | `{ version, reasonId }` | `{ order, pendingOpen }` như 19.1. Đơn mang cờ `cancelling` tới khi sàn xác nhận. `reasonId` không có trong danh sách: 422 `errors.reasonId` |
| POST | `/sales/orders/:id/cancel-request` | `sales.order.cancel` | `{ version, decision: 'accept' \| 'reject' }` | `Order`. Chỉ khi đơn có cờ `cancel_requested` (khách xin huỷ), không thì 409 `invalid_transition`. `accept` đi như huỷ; `reject` bỏ cờ |
| PUT | `/sales/orders/:id/invoice-number` | `sales.order.create` | `{ version, invoiceNumber }` (≤ 50 ký tự) | `Order` |
| GET | `/fulfillment/packages/:id/carriers` | `fulfillment.order.process` | | `{ items: { code, name, isDefault }[] }`. Kiện đơn tay: `{ items: [] }` |
| GET | `/fulfillment/packages/documents` | `fulfillment.order.process` | `ids` (phẩy, 1..50), `kind` (`awb`) | Tệp PDF hoặc HTML (mục 1.1 R10). Kiện chưa có mã kiện sàn: 409 `document_not_ready`, `detail` liệt kê mã kiện |

Thay đổi kiểu dữ liệu:
- `Order` thêm `invoiceNumber: string | null`. `rawMarketplaceStatus` (đã có) là giá trị gốc của sàn, ví dụ `ready_to_ship`, `lost_by_3pl`; chỉ để hiện (R11).
- `Package` thêm `carrier: { code, name } | null`.
- `POST /fulfillment/packages/:id/pack` thêm `carrierCode`. Đơn sàn cần nhà vận chuyển mà thiếu: 422 `errors.carrierCode`.
- `open` kiện sàn đã có `platformPackageCode` thì BE gọi đóng gói lại (repack) phía sàn. Không thêm route; FE dùng nút Mở kiện như cũ.

Mã lỗi sàn đổi sang mã app (R8), đều 409:

| `code` | `platformCode` (Lazada) | FE báo |
|---|---|---|
| `package_status_not_allowed` | `700000` | Sàn không cho thao tác ở trạng thái hiện tại của kiện, tải lại để xem trạng thái mới |
| `item_not_packable` | `700026` | Có món sàn không cho đóng gói (đã huỷ hoặc đang xin huỷ) |
| `rts_package_not_found` | `30012` | Sàn không thấy kiện để báo sẵn sàng giao, đóng gói lại rồi thử lại |
| `document_not_ready` | — | Kiện chưa có mã kiện sàn nên chưa in được vận đơn |

## 20. Yêu cầu trả (FE#60, sơ đồ D3; đề xuất 28/10/2026)

Yêu cầu trả gắn với dòng đơn và kiện đã giao; trả một phần được, đơn đã hoàn tất vẫn nhận yêu cầu. Đơn sàn: yêu cầu do sàn đẩy về (Shopee Returns API, Lazada reverse order), không lập tay. Đơn tạo tay: Sale lập tay. Yêu cầu còn mở (`requested`, `awaiting_return`, `received`) thì đơn mang cờ `return_requested` và chưa hoàn tất.

Quyền mới: `sales.return.view` (Sale, Kho), `sales.return.process` (Sale). Quét nhận hàng trả dùng `fulfillment.order.process`. Giá vốn giảm theo phần bán lại chỉ trả về khi có `inventory.cost.view`, không có thì `null`.

| Thao tác | Từ | Sang | Quyền / điều kiện | Ghi chú |
|---|---|---|---|---|
| `accept` | `requested` | `awaiting_return` | `sales.return.process` | Sàn: `ACCEPTED` |
| `reject` | `requested` | `rejected` | `sales.return.process`, bắt buộc lý do | Sàn: `SELLER_DISPUTE` |
| `refund_only` | `requested` | `refund_only` | `sales.return.process` | Hoàn tiền, khách giữ hàng |
| `platform_reopen` | `rejected` | `awaiting_return` | `sales.return.process`, chỉ yêu cầu từ sàn (`not_marketplace`) | Ghi nhận sàn xử cho khách (JUDGING) |
| `platform_refund` | `rejected` | `refund_only` | như trên | |
| `receive` | `awaiting_return` | `received` | `fulfillment.order.process` | Qua quét nhận; sinh phiếu kiểm hàng về (mục 15) với `source = { type: 'return_request' }` |
| `no_show` | `awaiting_return` | `closed` (`closeResult = no_show`) | `sales.return.process`, bắt buộc lý do | Không hoàn tiền |
| `close` | `received` | `closed` (`closeResult = inspected`) | hệ thống | Khi phiếu kiểm hàng về ghi sổ; ghi `resellQty` |
| `buyer_cancel` | `requested`, `awaiting_return` | `closed` (`closeResult = buyer_cancelled`) | hệ thống (sàn) | |

Tiền: `refundAmount` = Σ số trả × đơn giá; `refunded` đúng khi `refund_only` hoặc đóng do kiểm hàng về. `resellCost` = Σ min(bán lại, số trả) × giá vốn bình quân lúc lập yêu cầu. Phí trả hàng của sàn ghi ở sổ tiền (mục 21).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/returns` | `sales.return.view` | `status`, `search` (mã yêu cầu, mã đơn, tên khách), `source`, `orderId`, phân trang | `Page<ReturnRequestSummary> & { counts: Record<ReturnStatus, number> & { unmatched } }` |
| GET | `/returns/:id` | `sales.return.view` | | `ReturnRequest` (dòng kèm kiện, `inspection`, `money`, `statusHistory`) |
| GET | `/returns/returnable` | `sales.return.process` | `orderId` | `ReturnableLine[]`: đã giao trừ phần đã nằm ở yêu cầu khác (bị từ chối, khách rút thì không tính) |
| POST | `/returns` | `sales.return.process` | `{ orderId, reason, lines: { variantId, quantity }[] }` | `ReturnRequest` (201). Đơn sàn: 422 `marketplace_return`; vượt: 422 `return_exceeds_delivered`, `errors["lines.<i>.quantity"]` |
| POST | `/returns/:id/:action` | theo bảng | `{ version, reason? }`; `action` ∈ `accept, reject, refund-only, platform-reopen, platform-refund, no-show` | `ReturnRequest`; sai trạng thái 409 `invalid_transition`; lệch `version` 409 `version_conflict` kèm `current` |
| POST | `/returns/receive` | `fulfillment.order.process` | `{ code, note? }`: mã yêu cầu, mã vận đơn chiều về hoặc mã đơn | `{ kind: 'matched', request }` hoặc `{ kind: 'unmatched', parcel }`. Khớp yêu cầu chưa ở `awaiting_return`: 409 `return_not_awaiting` |
| GET | `/returns/unmatched` | `sales.return.view` | `status` (`open, attached, dismissed`) | `UnmatchedParcel[]` |
| POST | `/returns/unmatched/:id/attach` | `fulfillment.order.process` | `{ version, returnRequestId }` | `UnmatchedParcel`; yêu cầu được nhận như quét khớp. Kiện đã xử lý: 409 `parcel_resolved` |
| POST | `/returns/unmatched/:id/dismiss` | `fulfillment.order.process` | `{ version, reason }` | `UnmatchedParcel` |

Kiện không khớp nằm ở khu chờ xử lý và sinh việc `return.unmatched` (hạn 24 giờ, nhóm Giao vận). Yêu cầu mới sinh việc `return.requested` (hạn 2 ngày).

Sàn giả lập (mục 14) thêm sự kiện:

- `return.requested`: `params.target = "<mã đơn> [SKU:số ...]"`, chỉ đơn sàn; kiện đã rời kho mà chưa giao thì nhảy sang `delivered`, gắn cờ cần xử lý.
- `return.judged`: `params.target = "<mã yêu cầu> return | refund"`, yêu cầu đang `rejected`.
- `return.buyer_cancelled`: `params.code = <mã yêu cầu>`.

### 20.1 Yêu cầu trả từ sàn thật (commerio-backend#107; FE#75; đề xuất 28/10/2026)

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/returns/:id/reasons` | `sales.return.process` | `action` (`reject`, `refuse-refund`) | `{ items: { id: string, label: string, requiresImage: boolean }[] }`. Yêu cầu tạo tay: 422 `not_marketplace` |
| GET | `/returns/:id/platform-history` | `sales.return.view` | | `{ items: { at, reverseStatus, ofcStatus, note: string \| null }[] }`, mới nhất trước. Yêu cầu tạo tay: 422 `not_marketplace` |

`POST /returns/:id/:action` (mục 20) với yêu cầu từ sàn:
- Body thêm `reasonId`, `comment` (≤ 500), `attachmentIds` (tệp đã tải lên theo mục 14.3).
- `reject` bắt buộc `reasonId` thay cho `reason`. Lý do có `requiresImage` mà thiếu ảnh: 422 `errors.attachmentIds`.
- Không thêm action `confirm-delivery`: quét nhận hàng trả (`POST /returns/receive`) khớp yêu cầu từ sàn thì BE báo sàn đã nhận (`confirmDelivery`). FE#75 bỏ nút riêng.

`ReturnRequest` thêm:
- `platform: { reverseStatus, ofcStatus, disputeInProgress: boolean, returnTo: 'warehouse' | 'merchant' | null } | null`, `null` với yêu cầu tạo tay. Giá trị gốc của sàn, chỉ để hiện (R11).
- `rejectReason: { id, label } | null`, `attachments: Attachment[]` (mục 14.3).

Yêu cầu huỷ của khách (đơn ngược loại huỷ) **không** vào bảng yêu cầu trả: đơn mang cờ `cancel_requested`, xử lý ở mục 19.3.

## 21. Tiền theo sổ dòng (D4; commerio-backend#116, #117, #118; FE#76, #78, #79) — ĐỀ XUẤT CHỐT 28/10/2026, chờ Khoa xác nhận

Thay mục 12 (hoá đơn, đối soát cũ) khi #116–#118 xong. Bản nháp dựng từ bản mẫu `Test_UI/site/vd/d41-so-tien.js` … `d44-cau-hinh.js` và `25-vong-doi-ly-tuong.md` §10. Bản đề xuất chốt (Bình, 28/10/2026) đổi tên trường, enum theo CSDL đã duyệt (`19` §3.5, bảng `finance.ledger_entries`, `order_settlements`, `settlement_batches`, `config_versions`) và dùng quyền đã có trong `catalog.ts`. Khoa xác nhận thì bỏ dòng "chờ Khoa xác nhận". Mọi số tiền theo mục 1.1 R2.

**Đổi so với bản nháp:** enum `kind` của sổ, `kind` và `status` của cấu hình theo CSDL; bỏ `code` của dòng sổ, lần đối soát, phiên bản cấu hình (bảng không có số chứng từ, FE hiện theo loại, gian hàng, ngày); không thêm quyền mới, quyền xem theo cách mục 16.1; thêm `withdrawal` vào enum sổ (migration ở #117).

### 21.0 Quyền

| Quyền (đã có) | Vai mẫu | Dùng cho |
|---|---|---|
| `finance.config.manage` | CEO, Admin | Soạn, sửa, chạy thử, gửi duyệt, huỷ phiên bản cấu hình |
| `finance.config.approve` | CEO | Duyệt, trả về, từ chối phiên bản cấu hình |
| `finance.settlement.resolve` | CEO, Admin | Chạy kéo quyết toán, chốt lệch trong ngưỡng, khớp dòng với sao kê ngân hàng |
| `finance.settlement.approve` | CEO | Duyệt chốt lệch vượt ngưỡng |
| `report.dashboard.export` | CEO, Admin | Xuất sổ tiền ra tệp |

Xem sổ tiền, lãi theo đơn, trạng thái tiền, lần đối soát, cấu hình, cảnh báo thuế: có ít nhất một quyền `finance.config.*`, `finance.settlement.*` hoặc `finance.invoice.view`. Giá vốn (`cogs`, `cogs_reversal`, lãi gộp) chỉ trả khi có `inventory.cost.view`; thiếu thì là `null` và dòng giá vốn không có trong danh sách (R4).

### 21.1 Sổ tiền (D4.1)

`LedgerLine`: `id, kind, amount, estimated, replacesId, replacedBy, occurredOn, shopId, orderId, orderCode, packageId, returnRequestId, configVersionId, txnId, source: { type, id } | null, reason, createdAt, bankMatch: { bankRef, by, at } | null`.

- `amount` có dấu: tiền vào dương, ra âm. `occurredOn` là ngày (`YYYY-MM-DD`), không phải thời điểm.
- `replacesId`: dòng thực tế trỏ về dòng ước tính nó thay; `replacedBy`: id dòng thực tế đã thay dòng ước tính này (null nếu chưa). `txnId`: mã giao dịch sàn của dòng quyết toán, chỉ có ở dòng thực tế.
- `source.type` ∈ `package, return_request, supplier_return, settlement_batch, manual`.
- `bankMatch` lưu ở bảng riêng (sổ chỉ thêm, không cập nhật dòng; #117).

`kind` ∈ `revenue, platform_subsidy, shipping_income, shipping_cost, fee_fixed, fee_transaction, fee_service, fee_optional, withholding_tax, customer_refund, return_fee, lost_compensation, penalty, cogs, cogs_reversal, ads, opex, supplier_payment, supplier_refund, cod_collected, withdrawal, adjustment`. `cogs`, `cogs_reversal` không phải tiền mặt, không cộng vào thực nhận. `withdrawal` là chuyển từ ví sàn về ngân hàng, không vào lãi.

Dòng chỉ thêm, không sửa: số thực tế về thì thêm dòng thực tế trỏ `replacesId` về dòng ước tính; sai thì thêm dòng `adjustment` (bắt buộc `reason`).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/ledger` | xem | `filter` (`all, estimated, actual, replaced`), `kind`, `shopId`, `orderId`, `from`, `to`, phân trang | `Page<LedgerLine> & { totals: { receivable, platformBalance, withdrawn, committedPurchase } }` |
| GET | `/finance/orders/:orderId/profit` | xem | | `{ net, cogs, gross, estimated: boolean, costMissing: boolean, lines: LedgerLine[] }`. Chỉ tính phần đã giao. `costMissing`: có dòng kiện đã giao không có giá vốn (kiện bàn giao trước mốc kết nối, §11.2), `cogs` và `gross` thiếu phần đó |
| GET | `/finance/tax-warnings` | xem | | `{ regime, items: { milestone, ytdRevenue, over: boolean }[] }`, mốc 500 triệu và 3 tỷ, cảnh báo từ 90%. Mốc lấy từ phiên bản `tax_rules` đang áp dụng |
| GET | `/finance/ledger/export` | `report.dashboard.export` | `from`, `to`, `format` (`misa`) | Tệp CSV UTF-8 có BOM (R10) |

### 21.2 Trạng thái tiền của đơn (D4.2)

`OrderPayment`: `orderId, orderCode, shopId, status, estimatedTotal, settledTotal, diff (lệch tính từ lần chốt gần nhất), threshold { abs, pct, resolveLimit }, needsCeoApproval: boolean, ceoApproval { by, at } | null, resolved { by, at, reason } | null, feeConfigAuthor { id, name } | null, version, statusHistory`.

| Thao tác | Từ | Đến | Ai |
|---|---|---|---|
| `first_delivered` | `none` | `pending` | hệ thống, kiện đầu tiên giao xong |
| `settle` / `mismatch` | `pending` | `settled` / `mismatch` | hệ thống, sau lô quyết toán |
| `late_adjust` | `settled` | `mismatch` | hệ thống, lệch luỹ kế vượt ngưỡng |
| `cancelled_charged` | `none` | `mismatch` | hệ thống, sàn thu tiền đơn đã huỷ |
| `resolve` | `mismatch` | `resolved` | `finance.settlement.resolve`, bắt buộc lý do, khác người soạn cấu hình phí đang áp dụng cho gian hàng (409 `second_person_required`). Lệch vượt `resolveLimit`: người không có `finance.settlement.approve` cần CEO duyệt trước (409 `ceo_approval_required`); CEO tự chốt được, không cần bước duyệt |
| `new_adjust` | `resolved` | `mismatch` | hệ thống |

`ceo-approve` không đổi trạng thái (vẫn `mismatch`), chỉ ghi người duyệt; người duyệt khác người chốt sau đó (CHECK `order_settlements_approver`; người duyệt tự chốt thì bỏ dấu duyệt). Lệch chưa vượt `resolveLimit` thì `ceo-approve` trả 409 `approval_not_needed`; đơn không ở `mismatch` thì 409 `invalid_transition`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/payments` | xem | `status`, `shopId`, phân trang | `Page<OrderPayment> & { counts }` |
| GET | `/finance/payments/:orderId` | xem | | `OrderPayment` kèm `lines: LedgerLine[]` |
| POST | `/finance/payments/:orderId/resolve` | `finance.settlement.resolve` | `{ version, reason }` | `OrderPayment` |
| POST | `/finance/payments/:orderId/ceo-approve` | `finance.settlement.approve` | `{ version }` | `OrderPayment` |

`OrderSummary` và `Order` (mục 19) thêm `paymentStatus` của sổ (`none, pending, settled, mismatch, resolved`), không chặn trạng thái đơn. Đơn `mismatch` thêm cờ `payment_mismatch`.

### 21.3 Đối soát (D4.3)

`SettlementRun` (bảng `settlement_batches`): `id, shopId, source (api, file), fileId, from, to, status (running, done, failed), lineCount, duplicates, walletDiff, error, createdBy, createdAt`. `walletDiff` = số dư cuối kỳ sàn báo trừ `platformBalance` của sổ (null khi sàn không trả kỳ quyết toán), khác 0 là lệch ví. Mốc kéo của gian hàng chỉ tiến khi lô `done`; chạy lại bỏ trùng theo `txnId` (unique `external_transaction_id`), `duplicates` đếm số dòng bỏ.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/settlement-runs` | xem | `shopId`, phân trang | `Page<SettlementRun>` |
| POST | `/finance/settlement-runs` | `finance.settlement.resolve` | `{ shopId, fileId? }`. `fileId` (tệp báo cáo tải từ Seller Center) dùng khi gian hàng đã ngắt; **MVP chưa làm**: 422 `file_import_unsupported` | 202 `SettlementRun` ở `running` (R12). Đang có lần chạy: 409 `settlement_running`; gian hàng không thuộc công ty: 404 |
| GET | `/finance/bank-matching` | xem | `kind` (`withdrawal, supplier_refund, lost_compensation`), `matched` | `Page<LedgerLine>` |
| POST | `/finance/ledger/:id/bank-match` | `finance.settlement.resolve` | `{ bankRef }` | `LedgerLine`. Đã khớp: 409 `already_matched`; dòng ước tính hoặc loại khác ba loại trên: 422 `not_bank_matchable` |

`Shop` thêm cờ `wallet_mismatch` khi số dư sàn báo khác sổ (**MVP chưa làm**; FE đọc `walletDiff` của lần chạy gần nhất).

### 21.4 Phiên bản cấu hình (D4.4)

`FinanceConfig`: `id, kind, shopId (chỉ fee), payload, effectiveFrom, effectiveTo, supersedesId, isCorrection, retroactiveFrom, status, statusReason, createdBy, approvedBy, selfApproved, dryRun { at, rows: { shopId, shopName, feePct, taxPct, listingsRepriced, belowFloor }[], profit30: { now, next } } | null, version, statusHistory`. Ngày là `YYYY-MM-DD`.

`kind` ∈ `fee, tax_regime, tax_rules, mismatch_threshold, min_margin`. `payload` theo `kind` (Zod kiểm):
- `fee` → `{ fixedPct, transactionPct, servicePct, optionalPct, returnFee }`
- `tax_regime` → `{ regime: 'company' | 'household' | 'individual' }`
- `tax_rules` → `{ vatPct, pitPct, milestones: number[] }`; chờ GVHD trả lời câu hỏi thuế (`19` §7)
- `mismatch_threshold` → `{ abs, pct, resolveLimit }`
- `min_margin` → `{ pct }`

Máy trạng thái (khớp enum `config_status`):

| Thao tác | Từ | Đến | Quyền | Ghi chú |
|---|---|---|---|---|
| `submit` | `draft` | `pending_approval` | `finance.config.manage` | Chưa chạy thử: 422 `dry_run_required` |
| `request_changes` | `pending_approval` | `draft` | `finance.config.approve` | Khác người soạn, bắt buộc lý do |
| `approve` | `pending_approval` | `scheduled` | `finance.config.approve` | Khác người soạn (409 `second_person_required`; CEO tự duyệt được, ghi `selfApproved`). Ngày hiệu lực đã qua thì sang thẳng `active` và ghi điều chỉnh hồi tố |
| `reject` | `pending_approval` | `rejected` | `finance.config.approve` | Bắt buộc lý do |
| `cancel` | `draft`, `pending_approval`, `scheduled` | `cancelled` | `finance.config.manage` | Chỉ trước ngày hiệu lực (409 `config_already_effective`) |
| `activate` | `scheduled` | `active` | hệ thống | Việc nền, đúng ngày hiệu lực; phát `finance.fee_config_activated` |
| `expire` | `active` | `expired` | hệ thống | Khi bản sau cùng ô có hiệu lực; `effectiveTo` = ngày trước đó |

Trùng ngày hiệu lực với bản khác cùng ô (công ty, loại, gian hàng) mà không phải bản sửa lỗi: 409 `config_overlap`. Chạy thử không ghi sổ; `listingsRepriced`, `belowFloor` là `null` tới khi C2 (#104) có giá theo sàn. BE #118 làm theo bản đề xuất này (`createdBy`, `approvedBy` dạng `{ id, name }`, thêm `createdAt`).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/configs` | xem | `kind`, `shopId`, `status`, phân trang | `Page<FinanceConfig>` |
| GET | `/finance/configs/:id` | xem | | `FinanceConfig` |
| POST | `/finance/configs` | `finance.config.manage` | `{ kind, shopId?, payload, effectiveFrom, supersedesId?, isCorrection?, retroactiveFrom? }` | `FinanceConfig` (201, `draft`) |
| PUT | `/finance/configs/:id` | `finance.config.manage` | `{ version, payload, effectiveFrom }` | `FinanceConfig`; chỉ `draft` |
| POST | `/finance/configs/:id/dry-run` | `finance.config.manage` | `{ version }` | `FinanceConfig` có `dryRun`; không ghi sổ |
| POST | `/finance/configs/:id/:action` | theo máy trạng thái | `{ version, reason? }`; `action` ∈ `submit, approve, request-changes, reject, cancel` | `FinanceConfig` |
| GET | `/channel/listings/pending-prices` | `channel.listing.manage` | `shopId`, phân trang | `Page<{ listing: ChannelListingSummary, price, pendingPrice, belowFloor, configVersionId }>` |
| POST | `/channel/listings/:id/confirm-price` | `channel.listing.manage` | `{ version }` | `ChannelListing` |

Sự kiện nội bộ `finance.fee_config_activated` cho C2 tính lại giá; không đi qua SSE.

## 22. Nhập sản phẩm từ file bằng AI (commerio-backend#121; FE#77) — NHÁP, David chốt

David (BE) và Khoa (FE) sửa trực tiếp mục này khi thiết kế màn hình xong, bỏ chữ NHÁP khi chốt.

`ProductImport`: `id, code (NF-000001), fileName, status (uploaded, parsing, review, committed, failed, cancelled), progress { done, total } | null, error: string | null, groups: ImportGroup[], unprocessed: ImportSourceRow[], stats { products, skus, lowConfidence, aiInferred, missingImages }, version, statusHistory`.

- `ImportGroup`: `id, action ('create' | 'update'), existingProductId, name, category { appId, lazadaId } | null, axes: string[], missingAttributes: string[], images: Attachment[], skus: ImportSku[]`.
- `ImportSku`: `id, action, existingVariantId, sku, axisValues: Record<string, string>, price, cost, stock, barcode, images: Attachment[], fields: Record<string, ImportField>, skipped: boolean`.
- `ImportField`: `{ value, source: string | null (ví dụ "Sheet1!B12"), raw: string | null (ô gốc), confidence: number (0..1), aiInferred: boolean }`. FE tô ô khi `confidence < 0.7` hoặc `aiInferred`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/catalog/imports` | `catalog.product.create` | multipart `file` (CSV, XLSX, TXT ≤ 5 MB) hoặc `{ text }` | 202 `ProductImport` ở `parsing` (R12). Loại tệp khác: 422 `unsupported_file_type` |
| GET | `/catalog/imports` | `catalog.product.create` | `status`, phân trang | `Page<ProductImportSummary>` |
| GET | `/catalog/imports/:id` | `catalog.product.create` | | `ProductImport` |
| PATCH | `/catalog/imports/:id/groups/:groupId` | `catalog.product.create` | `{ version, … }` (sửa trường, ảnh, hành động) | `ProductImport`; chỉ ở `review` |
| POST | `/catalog/imports/:id/groups/merge` / `split` | `catalog.product.create` | `{ version, groupIds }` / `{ version, groupId, skuIds }` | `ProductImport` |
| POST | `/catalog/imports/:id/:action` | `catalog.product.create` | `{ version }`; `action` ∈ `retry, cancel, commit` | `ProductImport`. `commit` trả thêm `{ created, updated, stocktakeNumber, purchaseRequestCode }` |

Mã lỗi: `unsupported_file_type`, `import_budget_exceeded` (vượt giới hạn chi phí AI một lần nhập), `import_not_in_review`. Tiến độ đọc file: FE gọi lại `GET` chi tiết mỗi 2 giây khi `parsing`, hoặc nghe `catalog.import_status_changed` (mục 13.2, khi chốt).
