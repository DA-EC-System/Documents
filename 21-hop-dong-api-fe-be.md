# Hợp đồng API giữa FE và BE

> **Đã bỏ 30/10/2026 (ngoài MVP, xem lịch sử git):** xác thực hai lớp (mục 2.1 cũ và các bước `2fa` của luồng tham gia), mục 12 cũ (cổng thanh toán VNPay, MoMo, ZaloPay, VietQR, webhook cổng, chứng từ thu chi, đối soát cũ; tiền nay theo mục 21), sự kiện `payment.succeeded` ở mục 13, quyền `payment.*`, `inbox.*`, `assistant.*` ở mục 8, mã UC trong tiêu đề mục (theo `Documents/14` đã xoá).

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
- [ ] Trang mới `/tham-gia`: đọc token sau `#`, nhập email và họ tên, nhập OTP, đặt mật khẩu hoặc đăng nhập tài khoản đã có, báo chờ duyệt (I11, mục 3.1). Thêm 21/10/2026 (#7), chờ Thành chốt
- [x] Body `POST /identity/google` là `{ credential }` (A3): FE đã đúng

**BE sửa:**
- [x] Lỗi kiểm dữ liệu trả 422, `errors` dạng `{ "ceo.email": "…" }`; thêm trường `code`; mã lỗi viết gạch dưới (C1, C2): commerio-backend#41
- [x] ERD: `attribute_values.code`, `stock_issues.kind`, `note` và `created_by` cho phiếu, `pricelists.shop_id` unique (D27–D29 trong `docs/19`; bảng giá bỏ theo D9, mục 6): Report#31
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
| C7 | Body request quá lớn | Body JSON lớn hơn 1 MB trả 413 `payload_too_large` (Problem Details, không có `errors`); khác `file_too_large` (422, ảnh > 1 MB, mục 5.3) | Đã chốt (PR #61) |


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
| R13 | Chức năng có route mà chưa làm vì chờ issue khác: 501 `not_implemented`, problem body kèm `issue` (mã issue đầy đủ) và `owner` (người phụ trách). FE bắt chung mọi 501. Việc chạy ngầm không ném lỗi mà gắn `notices` lên bản ghi (18.7.9) | `501 { "code": "not_implemented", "issue": "commerio-backend#245", "owner": "Bình" }` |

**Nguồn sự thật và thứ tự sửa.** File này → schema Zod của response ở BE → kiểu ở `FE/src/types/*.ts` và mock MSW. Đổi hợp đồng thì mở PR sửa file này trước, Thành (BE) và Khoa (FE) cùng duyệt, rồi mỗi bên sửa phần mình. Đang làm mà thấy lệch thì không tự sửa một phía: ghi comment vào issue, sửa file này trước.

**Cách kiểm hai bên khớp.**
- BE: mỗi route khai schema request và response trong `api/openapi.ts` của module, dùng `.meta({ id: '<TênKiểu>' })` trùng tên kiểu ở FE. Swagger ở `/api/docs`, tài liệu máy đọc ở `/api/openapi.json`. Test integration của route parse body trả về bằng đúng schema đó, nên trả thừa hay thiếu trường là test đỏ.
- FE: kiểu ở `src/types/*.ts` đặt cùng tên với schema BE. Handler MSW trả dữ liệu có kiểu (`HttpResponse.json<Package>(…)`), nên mock lệch kiểu là typecheck đỏ.
- Hai bên gặp nhau: Playwright chạy với BE thật (`pnpm e2e:be`, DB `commerio_e2e`) cho màn của issue. Đạt thì coi như khớp.
- Đề xuất, chốt khi làm: FE chạy `openapi-typescript` trên `/api/openapi.json` của BE `develop` để sinh kiểu, rồi so với kiểu viết tay bằng một file test typecheck. Lệch tên trường hay enum thì báo ngay, không đợi tới e2e.

**Definition of Done về hợp đồng** cho mọi issue có API (BE và FE):
- [ ] Mục tương ứng trong file này đã có hoặc đã cập nhật (PR Documents đã merge).
- [ ] BE: schema response đăng ký trong OpenAPI, test integration parse body bằng schema đó.
- [ ] FE: kiểu và mock theo mục; mã lỗi mới có câu báo trong `problemMessages.ts`.
- [ ] `pnpm e2e:be` đạt cho màn liên quan.

## 2. Xác thực (FE PR #24, #26)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| A1 | Lưu token | use case cũ PI-03 yêu cầu cookie HttpOnly. FE hiện giữ access token trong localStorage, chờ BE có refresh token | Đồng ý một phần: refresh token trong cookie `HttpOnly; Secure; SameSite=Strict`; access token trả trong body và FE **chỉ giữ trong bộ nhớ, không lưu localStorage**. Tải lại trang thì gọi `/identity/refresh` |
| A2 | Refresh token | `POST /auth/refresh` bằng cookie HttpOnly; access token trả trong body, thời hạn ngắn | Đồng ý, đường dẫn là `POST /identity/refresh` (xem A3). Access token sống 15 phút. Thêm 06/11/2026 (sửa lỗi F5 hai lần bị đăng xuất): refresh token xoay vòng có hạn dùng lại (RFC 9700 §4.14.2). Mỗi lần gọi cấp cookie mới; cookie cũ còn đổi được trong 30 giây (`REFRESH_REUSE_GRACE_SECONDS`), nên F5 liên tiếp hay nhiều tab gọi `refresh` cùng lúc đều nhận 200. Cookie cũ dùng lại sau hạn đó: 401 `unauthorized`, mọi cookie của lần đăng nhập ấy hết hiệu lực (BE ghi nhật ký), phản hồi không xoá cookie. Đăng xuất, đổi mật khẩu vẫn thu hồi ngay, không có hạn dùng lại. FE không phải đổi gì; không cần tự khoá để chỉ một tab gọi `refresh` |
| A3 | Hợp đồng `/auth/*` | `login`, `select-company`, `register`, `google`, `change-password` (xem `src/types/auth.ts`) | Đồng ý một phần: giữ nội dung, đổi tiền tố `/auth/*` thành `/identity/*` (`/identity/login`, `/identity/register`, `/identity/google`, `/identity/select-company`, `/identity/change-password`, `/identity/me`, `/identity/refresh`, `/identity/logout`). Lý do: đường dẫn BE là `/api/v1/<module>/…`. Thêm 21/10 (#7): body `POST /identity/google` là `{ credential }` (ID token lấy từ Google Identity Services, 20–4096 ký tự); thành công trả như `/login`. Thêm 30/10 (#79): `POST /identity/select-company` trả `context.canSelfApprove: boolean`; `true` khi người gọi là CEO hoặc là thành viên hoạt động duy nhất của công ty. FE dùng cờ này cho đúng các bước máy trạng thái có `allowSelfApproval`, không suy từ tên vai trò. Đổi 20/11/2026 (commerio-backend#459): đăng ký thành hai bước có mã xác minh email, xác nhận xong trả phiên đã gắn công ty; xem mục 2.1 |
| A4 | Mã lỗi | `email_taken`, `password_change_required` (403), `google_account_not_found`, `company_locked` (403) | Đồng ý. Thêm 21/10 (#7), chờ Thành chốt: 503 `google_unavailable` khi BE không lấy được khoá công khai của Google hoặc chưa cấu hình Google, để FE tách khỏi 401 `google_token_invalid` (token sai). Thêm 20/11/2026 (#459): 409 `tax_code_taken`, 429 `otp_send_limit`; `email_taken` của đăng ký chuyển sang bước nhập mã (mục 2.1) |
| A5 | Quy tắc mật khẩu | 8–72 ký tự, có chữ và số | Đồng ý. BE băm bằng argon2id |
| A6 | Google (commerio-backend#7) | FE lấy ID token bằng Google Identity Services rồi gửi `POST /auth/google`, hay BE làm luồng chuyển hướng OAuth2? Nút Google đang giữ lại chờ duyệt phiếu khi chạy với BE thật | Chốt cách thứ nhất: FE lấy ID token bằng Google Identity Services, gửi `POST /identity/google`; BE kiểm chữ ký ID token. Không làm luồng chuyển hướng OAuth2 (commerio-backend#7) |
| A7 | Quên mật khẩu | Không làm (D26 bỏ `password_reset_tokens`) | Đã thống nhất theo D26 |
| A8 | Bảo vệ đổi mật khẩu | — | Đã làm (#8 PR2, #62): lỗi quá 5 lần trong 15 phút với một tài khoản thì 429 `too_many_requests`; đổi xong thu hồi mọi refresh token của tài khoản, cấp cookie mới cho phiên đang đổi. Từ #62, mọi access token phát trước lần đổi (kể cả token của chính phiên vừa đổi) bị 401 `unauthorized` ở request kế tiếp, kể cả kênh SSE lúc mở hay nối lại. FE không bắt buộc đổi gì: interceptor gặp 401 thì gọi `refresh` bằng cookie mới rồi gọi lại. Nên gọi `refresh` ngay sau khi đổi (không chỉ khi `mustChangePassword`) để khỏi tốn một vòng 401 |
| ~~A9~~ | ~~Xác thực hai lớp (commerio-backend#7)~~ | — | Bỏ 30/10/2026: ngoài MVP |

### 2.1 Đăng ký công ty (commerio-backend#459, 20/11/2026)

Công khai, có rate limit. Thay `POST /identity/register` một bước cũ (trả `{ companyId, email }`, FE chuyển về `/login`).

`RegistrationStatus = { registrationId, codeExpiresAt, registrationExpiresAt, resendAfterSeconds }`: hai mốc là chuỗi ISO 8601; `resendAfterSeconds` là số giây phải chờ trước khi xin mã lại (như header `Retry-After`).

| Method, path | Body | Thành công | Lỗi theo thứ tự kiểm |
|---|---|---|---|
| `POST /identity/register` | `{ company: { name (2–200), taxCode }, ceo: { fullName (2–100), email (≤ 254), password (A5) } }` | 202 `RegistrationStatus`, như nhau dù email có tài khoản hay không | 429 `too_many_requests` (theo IP) → 422 (`errors["company.taxCode"]` khi sai định dạng) → 429 `too_many_requests` (theo email: đã có 3 đăng ký còn hạn, hoặc đã gửi 5 thư trong một giờ) → 409 `tax_code_taken` (`errors["company.taxCode"]`) |
| `POST /identity/register/resend` | `{ registrationId }` | 202 `RegistrationStatus` | 429 `too_many_requests` (theo IP) → 422 → 410 `registration_expired` → 429 `too_many_requests` (chưa qua 60 giây, có `Retry-After`; hoặc trần theo email như trên) → 429 `otp_send_limit` (đã gửi đủ 5 thư cho lần đăng ký này) |
| `POST /identity/register/verify` | `{ registrationId, code: 6 chữ số }` | 201 `{ accessToken, account, memberships, context }`, header `Cache-Control: no-store`, đặt cookie refresh như `/login`; `context` như `select-company`, access token có `cid` của công ty mới | 429 `too_many_requests` (theo IP, theo `registrationId`) → 422 → 410 `registration_expired` → 422 `errors.code` (mã sai, hết hạn, đã sai 5 lần; email đã có tài khoản cũng vào đây) → 409 `email_taken` (tài khoản cùng email vừa được tạo trong lúc chờ mã) → 409 `tax_code_taken` (công ty khác vừa đăng ký mã này) |

**Mã lỗi**

| Mã | HTTP | Khi nào |
|---|---|---|
| `tax_code_taken` | 409 | Mã số thuế (sau chuẩn hoá) đã thuộc một công ty. Câu báo: "Mã số thuế này đã có công ty đăng ký. Nếu đây là doanh nghiệp của bạn, liên hệ hỗ trợ." |
| `otp_send_limit` | 429 | Lần đăng ký này đã gửi đủ 5 thư; FE báo đăng ký lại từ đầu (khác hết 60 giây chờ, là `too_many_requests`) |
| `registration_expired` | 410 | Dùng lại mã của mục 3.1, nghĩa rộng ra: `registrationId` không có, quá 30 phút, hoặc đã dùng xong. FE đưa về form đăng ký, giữ các ô đã nhập trừ mật khẩu |

Dùng lại: `email_taken`, `too_many_requests`, `validation_failed`.

**Ngữ nghĩa**

- Email chuẩn hoá: cắt khoảng trắng, chữ thường.
- Mã số thuế: bỏ khoảng trắng, dấu chấm, dấu gạch; còn lại phải là 10 số (doanh nghiệp), 12 số (số định danh cá nhân, dùng làm mã số thuế của hộ, cá nhân kinh doanh từ 01/07/2025 theo Thông tư 86/2024/TT-BTC) hoặc 13 số (đơn vị phụ thuộc). Lưu dạng chuẩn: 10 và 12 số giữ nguyên, 13 số ghi `0123456789-001`. So trùng trên dạng chuẩn; CSDL ép unique. Bước 1 chỉ so với công ty đã có, không giữ chỗ mã số thuế cho đăng ký đang chờ.
- Mã xác minh như luồng mời (mục 3.1): 6 chữ số, sống 5 phút (`codeExpiresAt`), sai tối đa 5 lần mỗi mã, xin lại sau 60 giây, tối đa 5 thư mỗi lần đăng ký; xin mã mới thì mã cũ mất hiệu lực. Lần đăng ký sống 30 phút từ lúc gửi form (`registrationExpiresAt`).
- Email đã có tài khoản: chạy y như email mới (băm mật khẩu, lưu lần đăng ký, xếp việc gửi thư, cùng các bộ đếm và cùng `RegistrationStatus`), chỉ khác thư: báo email đã có tài khoản kèm link `/login`, không có mã, tối đa một thư như vậy mỗi email mỗi 24 giờ. `verify` với mọi mã trả 422 `errors.code`. Không lộ email nào có tài khoản qua nội dung hay thời gian phản hồi (như V47).
- Trần theo email lưu trong CSDL, đếm như nhau ở cả hai nhánh: tối đa 3 lần đăng ký còn hạn và 5 thư mỗi giờ cho một email.
- Mật khẩu băm ngay ở bước 1; BE không lưu mật khẩu gốc, không lưu mã gốc (chỉ bản băm). Lần đăng ký bị xoá khi hết hạn (việc nền dọn định kỳ), khi đã tạo công ty, hoặc khi `verify` trả `email_taken`, `tax_code_taken` (người dùng gửi lại form).
- Hai `verify` đúng mã cùng lúc: một 201, một 410 `registration_expired`. Mã sai vẫn được đếm dù request lỗi.
- Email có yêu cầu tham gia đang chờ duyệt ở công ty khác (chưa có tài khoản) vẫn đăng ký được. Yêu cầu đó được duyệt thì gắn vào tài khoản vừa tạo, bỏ mật khẩu đặt trong lời mời (mục 3.1).
- Phân hệ khi tạo: mọi phân hệ lõi (kể cả Kênh bán, lõi từ 20/11/2026) và Nhập hàng. Hộp thư chung, Trợ lý AI, Báo cáo bật sau ở `/admin/modules`; Trợ lý AI hỏi đồng ý gửi dữ liệu lúc bật (M2). Bỏ `optionalModules`, `assistantDataConsent` khỏi body.
- Thư gửi bằng việc nền, không gửi trong request. Thư mã ghi tên công ty đang đăng ký và câu "Nếu không phải bạn đăng ký, hãy bỏ qua thư này. Đừng đưa mã cho ai."
- Không trả 401 ở ba route này (interceptor FE coi 401 là hết phiên).
- Nhật ký: `create` trên `core.companies` như cũ, người làm là CEO vừa tạo.
- Google vẫn chỉ đăng nhập tài khoản đã có (A6). Tài khoản tạo trước ngày này chưa qua xác minh email.
- Mã thử cho e2e (chỉ staging và môi trường test, như số thử của Twilio Verify): khi đặt cả hai biến `REGISTRATION_TEST_EMAIL_DOMAIN` và `REGISTRATION_TEST_CODE` (6 chữ số), email có phần sau `@` đúng bằng miền đó nhận mã cố định thay cho mã ngẫu nhiên, không gửi thư. Miền phải thuộc TLD dành riêng `.test`, `.invalid` hoặc `.example`, nên không trùng hộp thư thật của ai. BE từ chối khởi động khi thiếu một trong hai biến, miền sai, hoặc `APP_ENV` không phải `staging`/`test`. Mã thử đi chung đường kiểm với mã thật (bản băm, đếm sai, hạn dùng, giới hạn tần suất), không xuất hiện ở response, log, nhật ký. Nhật ký tạo công ty ghi `testRegistration: true`. Google từ chối email thuộc miền thử.

**Mã số thuế sau khi tạo**

| Method, path | Quyền | Body | Thành công | Lỗi |
|---|---|---|---|---|
| `POST /platform/companies/:id/release-tax-code` | cờ quản trị nền tảng | `{ reason (1–500), version }` | 200 `PlatformCompany` với `taxCode: null` | 404 → 409 `invalid_transition` (đã không có mã số thuế) → 409 `version_conflict` kèm `current` |
| `PUT /platform/company` (M7) | `platform.company.manage` | thêm `taxCode?` | như M7 | như M7, cộng 422 `errors.taxCode` (sai định dạng), 409 `tax_code_taken`, và 422 `errors.taxCode` khi công ty đang có mã số thuế (chỉ nhập được khi đang trống) hoặc khi mã gửi lên đúng là mã quản trị nền tảng đã gỡ khỏi chính công ty này (thêm 20/11/2026) |

Gỡ mã: ghi nhật ký nền tảng (`update`, `operation` `release_tax_code`, `before { taxCode }`, `reason`), gửi thư báo kèm lý do tới CEO của công ty. `GET /platform/audit-logs` hiện dòng này là `company.tax_code_released` kèm `reason`, lọc được bằng `action=company.tax_code_released`; FE ghi "Gỡ mã số thuế" (thêm 20/11/2026, #459). CEO nhập lại mã đúng ở hồ sơ công ty: ghi nhật ký công ty `update` như M7. `taxCode` của `GET /platform/company` và danh sách công ty của quản trị nền tảng thành `string | null`.

Nguồn mã số thuế 12 số: Thông tư 86/2024/TT-BTC về đăng ký thuế, khoản 2 Điều 38 (mã số thuế cấp cho cá nhân, hộ gia đình, hộ kinh doanh dùng đến hết 30/6/2025; từ 01/7/2025 dùng số định danh cá nhân). Tra 20/11/2026 qua bài tóm tắt, chưa đối chiếu văn bản gốc TT86/2024/TT-BTC: [luatvietnam.vn](https://luatvietnam.vn/tin-van-ban-moi/tu-01-7-2025-so-dinh-danh-ca-nhan-thay-the-hoan-toan-ma-so-thue-ca-nhan-186-100501-article.html), [thuvienphapluat.vn](https://thuvienphapluat.vn/ma-so-thue/phap-luat-thue/ma-so-thue-ca-nhan-duoc-quy-dinh-the-nao-theo-thong-tu-862024ttbtc-214134.html).

### 2.2 Xoá công ty thử (22/11/2026, Thành chốt; CI tự dọn sau e2e)

Nguồn: `.claude/issues/du-lieu-chung/README.md` việc 2. Mỗi lần chạy, e2e đăng ký công ty mới bằng email miền thử (mục 2.1, "Mã thử cho e2e"). Không dọn thì staging đầy công ty rác (22/11/2026 có 12 công ty).

| Method | Đường dẫn | Quyền | Ra | Lỗi |
|---|---|---|---|---|
| DELETE | `/platform/company` | CEO của công ty trong token | 204 | Xem các điều kiện dưới |

Điều kiện, kiểm theo thứ tự:
1. **Route chỉ có khi server đặt `REGISTRATION_TEST_EMAIL_DOMAIN`.** Không đặt (production) thì 404 `not_found`, như route không tồn tại.
2. Thiếu token: 401. Token chưa chọn công ty, hoặc người gọi không có vai trò CEO của công ty đó: 403 `forbidden`.
3. **Mọi thành viên** của công ty (kể cả đã khoá) và mọi lời mời đang chờ có email `@<REGISTRATION_TEST_EMAIL_DOMAIN>`; **không thành viên nào** là quản trị nền tảng (`is_platform_admin`). Sai một điều: 403 `not_test_company` "Chỉ xoá được công ty thử". Hai chặn này giữ cho route không bao giờ xoá công ty thật, kể cả khi miền thử bị cấu hình nhầm.

Xoá trong **một giao dịch**, khoá dòng công ty (`FOR UPDATE`) rồi kiểm lại điều kiện 3 trong giao dịch:
- Mọi dòng có `company_id` của công ty ở mọi schema, theo thứ tự khoá ngoại; tham khảo `.claude/plan-2011/don-db/don-db2.js`.
- Membership của công ty. Tài khoản miền thử **chỉ bị xoá khi không còn membership ở công ty nào khác**, kèm refresh token của nó; còn membership khác thì chỉ xoá membership của công ty này.
- Dòng `files` của công ty. Object trên kho tệp chưa xoá; việc dọn object mồ côi để sau.
- Việc nền đang xếp của công ty (pg-boss) không xoá; lúc chạy chúng không thấy công ty nên tự bỏ.

Không ghi `audit_logs`, vì nhật ký thuộc công ty vừa xoá. Ghi log `info` gồm id công ty và số dòng đã xoá theo bảng.

~~**Việc nền `platform.test_company_cleanup`**: chạy mỗi đêm, chỉ khi có `REGISTRATION_TEST_EMAIL_DOMAIN`. Xoá công ty thoả điều kiện 3 và có `created_at < now() - interval '6 hours'` (test chết giữa chừng). Mỗi công ty xoá trong một giao dịch riêng, kiểm lại điều kiện trong giao dịch, nên một công ty lỗi không chặn các công ty khác. Công ty seed cố ý (vd "Công ty Demo Cách Ly", email `@bk.demo`) không thuộc miền thử nên được giữ.~~

**Không có việc nền dọn định kỳ** (Thành chốt 21/11/2026). e2e tự dọn: `dangKyCongTyApi` ghi sổ công ty thử của lượt chạy; `xoaCongTyThu` xoá trong `dispose()`/`afterAll`; project teardown `be-don` (`e2e/be/don-cuoi-luot.teardown.ts`) xoá mọi công ty còn trong sổ (đăng nhập lại nếu token hết hạn); job `e2e-be` chạy lại bước dọn đó với `if: always()`. Công ty nào không xoá được thì lượt chạy đỏ. Lý do: không chạy thêm lịch trên server; dọn ngay sau lượt chạy thì staging sạch ngay, không phải chờ 6 giờ.

~~**FE e2e:** công ty giả gọi route này ở `afterAll` (`e2e/be/congTyGia.ts` `dispose()`).~~ (gộp vào đoạn trên)

## 3. Nhân viên và vai trò (FE PR #27, commerio-backend#7 nhân viên, #8 vai trò)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| I1 | Hợp đồng `/identity/*` | `permissions`, `roles` (CRUD), `staff` (danh sách, thêm, đổi vai trò, `lock`/`unlock`); bảng chi tiết ở mô tả PR #27 | Đồng ý |
| I2 | Thêm nhân viên | 201 `{ outcome: 'invited' \| 'added', member }`. Email đã có trong công ty: 409 `already_member` kèm `member`. Email có tài khoản ở công ty khác: thêm vào, không lộ công ty kia | ~~Đồng ý~~ Đổi 21/10/2026 (#7), chờ Thành chốt: bỏ `POST /identity/staff` và mật khẩu thư mời; thay bằng mời bằng link một lần (I10–I12, mục 3.1). Ý "không lộ công ty kia" giữ nguyên |
| I3 | Mã lỗi | `role_name_taken`, `permission_not_held`, `builtin_role`, `role_in_use`, `protected_account` | Đồng ý |
| I4 | Danh mục mã quyền | `identity.account.view\|manage`, `identity.role.view\|manage`; docs/19 mới có hai ví dụ, cần danh mục đầy đủ | Đồng ý. Danh mục đầy đủ và quyền của vai trò có sẵn chốt ở mục 8; BE seed theo mục 8 (commerio-backend#4) |
| I5 | Giới hạn gán quyền | Không gán vai trò CEO qua màn này; không thêm hay gỡ vai trò có quyền mình không có | Đổi 17/11/2026 (commerio-backend#351): vai trò có sẵn Sale, Nhân viên kho gán và mời được, không so quyền; luật "chỉ vai gồm quyền mình có" áp cho vai trò Admin và vai trò tự tạo (`25-vong-doi-ly-tuong.md` mục 11). Không gán vai trò CEO giữ nguyên. Đổi 19/11/2026 (commerio-backend#455): chỉ CEO mời (tạo link, duyệt) người vai Admin, gán hoặc gỡ vai Admin, đổi vai, khoá hoặc mở khoá người đang có vai Admin; người khác làm thì 403 `ceo_only`. Admin và CEO ngang quyền ở mọi việc khác; vai trò tự tạo không xét luật này |
| I6 | Hình dạng response | `Role { id, name, builtIn, permissions, memberCount, version, updatedAt }`; `PermissionDef { code, module, label }` | Đã làm (#8). `permissions` của vai trò trả thô, sắp xếp; `memberCount` đếm cả tài khoản đang bị khoá. Danh sách: CEO, Admin, Sale, Nhân viên kho rồi vai trò tuỳ biến theo tên (`localeCompare 'vi'`) |
| I7 | Quyền xem danh sách vai trò | `GET /identity/roles` nhận `identity.role.view` hoặc `identity.account.view` (màn nhân viên cần khi mời) | Đã làm (#8). `GET /identity/permissions` chỉ nhận `identity.role.view` |
| I8 | Thứ tự kiểm khi sửa, xoá | Mock: 404 → `builtin_role` → `version_conflict` → `permission_not_held` → 422 → `role_name_taken` → `permission_not_held` | BE kiểm dữ liệu (`validate`) **trước** mọi bước trên, nên ba ca khác mock: body sai + vai trò có sẵn (BE 422, mock 403); `DELETE` thiếu `?version=` với vai trò có sẵn hoặc không tồn tại (BE 422, mock 403/404); `PUT` body sai + version cũ (BE 422, mock 409). `:id` không phải uuid: 404 `not_found` |
| I9 | `permission_not_held` và phân hệ tắt | Mock `lacking()` bỏ qua quyền của phân hệ chưa bật | Khác mock: so với **mọi** quyền người gọi đang có, kể cả của phân hệ tắt (không ai sửa, xoá được vai trò mang quyền mình không có, dù phân hệ đang tắt). Gửi quyền của phân hệ tắt: 422 `errors.permissions`; `PUT` giữ nguyên quyền phân hệ tắt mà vai trò đang có (D2). Mock FE nên đổi theo |
| I10 | Tạo link mời | — (BE đề xuất, #7) | Đề xuất 21/10/2026 (Khang), chờ Thành chốt: Admin chọn vai trò, BE trả link một lần sống 72 giờ, Admin tự copy gửi. Hợp đồng ở mục 3.1 |
| I11 | Tham gia qua link | — (BE đề xuất, #7) | Đề xuất 21/10/2026, chờ Thành chốt: người được mời nhập email và họ tên, xác minh bằng OTP gửi qua email, đặt mật khẩu (email mới) hoặc nhập mật khẩu tài khoản đã có, chờ duyệt. Mục 3.1 |
| I12 | Duyệt yêu cầu tham gia | — (BE đề xuất, #7) | Đề xuất 21/10/2026, chờ Thành chốt: hàng đợi với hai nút Có/Không; chỉ khi duyệt mới tạo tài khoản; không gửi thư báo kết quả. Mục 3.1 |

### 3.1 Nhân viên, mời và tham gia (I1, I10–I12, commerio-backend#7)

> Đề xuất 21/10/2026 (Khang), chờ Thành chốt. Nguồn: `commerio-backend/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md` mục 5.2, 5.3, 6.4, 6.5. Phần nhân viên (`/identity/staff`) giữ đường dẫn đã chốt ở I1.

**Luồng mời**

```
Admin      POST /identity/invitations { roleIds }                  → link <PUBLIC_WEB_URL>/tham-gia#<token>, copy gửi tay
Nhân viên  POST /identity/join/check    { token }                  → tên công ty, hạn link
           POST /identity/join/otp      { token, email, fullName } → 202; thư OTP gửi tới email đó
           POST /identity/join/verify   { token, email, code }     → registrationToken, next
           POST /identity/join/complete { registrationToken, … }   → chờ duyệt; thư báo người duyệt
Admin      GET  /identity/invitations?status=pending               → hàng đợi
           POST /identity/invitations/:id/approve | /reject { version } → thư báo kết quả cho người đăng ký
           GET  /identity/invitations?status=open,claimed          → link đã tạo, chưa nộp
           POST /identity/invitations/:id/revoke { version }       → huỷ link chưa nộp
```

- `next = set_password`: email chưa có tài khoản, nhập mật khẩu và nhập lại.
- `next = sign_in`: email đã có tài khoản ở công ty khác, nhập mật khẩu của tài khoản đó. Không đặt lại mật khẩu, vì như vậy thành quên mật khẩu (A7).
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
  id, status: 'open' | 'claimed' | 'pending' | 'approved' | 'rejected' | 'revoked',
  expired: boolean,             // suy ra từ expiresAt khi open, claimed
  email, fullName,              // null khi chưa qua OTP: open, và revoked huỷ từ open (BE xoá luôn trong DB, commerio-backend#403)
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
| `PUT /identity/staff/:accountId/roles` | `identity.account.manage` | `{ roleIds: uuid[1..20], version }` | 200 `StaffMember` | 404 → 403 `protected_account` (đích là CEO hoặc chính mình) → 409 `version_conflict` kèm `current` → 422 `errors.roleIds` (không tồn tại, của công ty khác) → 403 `protected_account` (gán CEO) → 403 `ceo_only` (gán, gỡ vai Admin, hoặc đích đang có vai Admin, mà người gọi không phải CEO, I5) → 403 `permission_not_held` (vai trò Admin hoặc vai trò **tự tạo** thêm hoặc gỡ có quyền người gọi không có; vai trò có sẵn Sale, Nhân viên kho không xét, I5) |
| `POST /identity/staff/:accountId/lock`, `/unlock` | `identity.account.manage` | `{ version }` | 200 `StaffMember` | 404 → 403 `protected_account` → 403 `ceo_only` (đích đang có vai Admin mà người gọi không phải CEO, I5) → 409 `invalid_transition` kèm `current` (đã ở trạng thái đích) → 409 `version_conflict` kèm `current` (lệch version) |

Khoá có hiệu lực ngay với API (D1); kênh SSE đang mở đóng chậm nhất khi token hết hạn (mục 13.1).

**Mời, phía Admin**

| Method, path | Quyền | Body / query | Thành công | Lỗi theo thứ tự kiểm |
|---|---|---|---|---|
| `POST /identity/invitations` | `identity.account.manage` | `{ roleIds: uuid[1..20] }` | 201 `{ id, link, expiresAt }`. Link chỉ trả lần này, BE không lưu token | 422 `errors.roleIds` → 403 `protected_account` (có vai trò CEO) → 403 `ceo_only` (có vai trò Admin mà người gọi không phải CEO, I5) → 403 `permission_not_held` (có vai trò Admin hoặc vai trò tự tạo mang quyền người gọi không có, I5) |
| `GET /identity/invitations` | `identity.account.view` | `status` (mặc định `pending`; nhiều trạng thái cách nhau bằng dấu phẩy, vd `open,claimed`), `page`, `pageSize` | 200 `{ items: Invitation[], total, page, pageSize }` | 403, 422 |
| `POST /identity/invitations/:id/approve` | `identity.account.manage` | `{ version }` | 200 `{ invitation, member: StaffMember }` | 404 → 409 `invalid_transition` kèm `current` (không còn `pending`) → 409 `version_conflict` kèm `current` → 409 `invitation_outdated` (vai trò đã bị xoá) → 403 `protected_account` → 403 `ceo_only` (lời mời có vai Admin mà người duyệt không phải CEO, I5) → 403 `permission_not_held` (vai trò Admin hoặc vai trò tự tạo, I5) → 409 `already_member` → 409 `email_taken` (hiếm: tài khoản cùng email vừa được tạo song song lúc duyệt) |
| `POST /identity/invitations/:id/reject` | `identity.account.manage` | `{ version }` | 200 `{ invitation }` | 404 → 409 `invalid_transition` kèm `current` (không còn `pending`) → 409 `version_conflict` kèm `current` |
| `POST /identity/invitations/:id/revoke` | `identity.account.manage` | `{ version }` | 200 `{ invitation }` (`status: 'revoked'`) | 404 → 409 `invalid_transition` kèm `current` (không còn `open`, `claimed`: đã nộp, đã quyết định hay đã huỷ) → 409 `version_conflict` kèm `current` (lệch version) |

**Tham gia, phía người được mời** (công khai, có rate limit, token trong body)

| Method, path | Body | Thành công | Lỗi theo thứ tự kiểm |
|---|---|---|---|
| `POST /identity/join/check` | `{ token }` | 200 `{ companyName, expiresAt }` | 410 `invitation_invalid` → 409 `invitation_used` |
| `POST /identity/join/otp` | `{ token, email (≤ 254), fullName (2–100) }` | 202 `{}`, như nhau dù email có tài khoản hay không | 422 → 410 `invitation_invalid` → 409 `invitation_used` (link đã gắn email khác, hoặc đã nộp) → 429 `too_many_requests` (chưa qua 60 giây, có `Retry-After`; hết 5 lần gửi; vượt giới hạn theo IP, email) |
| `POST /identity/join/verify` | `{ token, email, code: 6 chữ số }` | 200 `{ registrationToken, next: 'set_password' \| 'sign_in' }` | 422 → 410 `invitation_invalid` → 409 `invitation_used` → 422 `errors.code` (mã sai, hết hạn, chưa xin mã, đã sai 5 lần) → 409 `already_member` (không kèm `member`) → 422 `errors.email` (email quản trị nền tảng, V15) |
| `POST /identity/join/complete` | `{ registrationToken, password, confirmPassword? }` | 200 `{ status: 'pending' }` | 422 (mật khẩu sai quy tắc A5; `confirmPassword` khác khi `set_password`) → 410 `registration_expired` → 410 `invitation_invalid` (link hết hạn) → 422 `errors.password` (sai mật khẩu khi `sign_in`) → 409 `already_member` → 409 `invitation_used` |

**Mã lỗi mới**

| Mã | HTTP | Khi nào |
|---|---|---|
| `invitation_invalid` | 410 | Link sai chữ ký, không phải link mời, quá 72 giờ, đã bị Admin huỷ, hoặc không còn lời mời |
| `invitation_used` | 409 | Link đã gắn email khác, đã nộp, đã duyệt hoặc đã từ chối |
| `invitation_outdated` | 409 | Lúc duyệt, một vai trò của lời mời đã bị xoá; Admin từ chối rồi tạo link mới |
| `registration_expired` | 410 | `registrationToken` sai hoặc quá 30 phút; FE đưa về bước nhập OTP |
| `ceo_only` | 403 | Việc chỉ CEO làm: mời (tạo link, duyệt), gán hoặc gỡ vai Admin, đổi vai, khoá hoặc mở khoá người vai Admin (I5, thêm 19/11/2026) |

Dùng lại: `protected_account`, `permission_not_held`, `already_member`, `email_taken`, `version_conflict`, `invalid_transition` (mục 14, kèm `current` là lời mời hoặc nhân viên), `too_many_requests`, `not_found`, `forbidden`, `validation_failed`.

**Ngữ nghĩa**

- Link dùng cho một người. Mỗi lần bấm tạo là một link mới, độc lập.
- Admin huỷ được link `open`, `claimed` (kể cả đã quá hạn); link đã huỷ trả 410 `invitation_invalid` ở mọi bước `/join/*`. Yêu cầu đã nộp (`pending`) thì từ chối, không huỷ. Huỷ ghi `decidedBy`, `decidedAt`.
- OTP 6 chữ số, sống 5 phút, sai tối đa 5 lần mỗi mã; xin lại sau 60 giây; tối đa 5 lần gửi mỗi link. Xin mã mới thì mã cũ mất hiệu lực ngay.
- Email chuẩn hoá chữ thường, cắt khoảng trắng. Link gắn với email ở bước `verify` (OTP đúng), không phải lúc xin mã: gõ sai email lần đầu không làm hỏng link (V46).
- `/join/otp` trả như nhau dù email có tài khoản hay không. Email đã là thành viên, email quản trị nền tảng chỉ báo ở `verify`, sau khi đã chứng minh sở hữu email (V47).
- `/join/*` không trả 401, để interceptor của FE không gọi `refresh` (V49, V50).
- Lúc chờ duyệt, dữ liệu nằm ở lời mời; tài khoản chỉ tạo khi người duyệt bấm Có; email đã có tài khoản lúc duyệt (vd vừa được duyệt ở công ty khác) thì gắn vào tài khoản đó, bỏ mật khẩu đặt trong lời mời (đổi 19/11/2026, commerio-backend#455). Bấm Không thì không còn gì ngoài dòng lời mời `rejected`.
- Lúc duyệt BE kiểm lại luật vai trò (không CEO; vai trò Admin và vai trò tự tạo không vượt quyền người duyệt, I5), vì quyền của Admin hay của vai tự tạo có thể đã đổi từ lúc tạo link. Link hết hạn sau khi yêu cầu đã nộp không chặn việc duyệt.
- Duyệt hoặc từ chối thì worker gửi thư báo kết quả tới email của yêu cầu; gửi lỗi không làm hỏng việc duyệt.
- Nộp yêu cầu (`pending`) thì worker gửi thư cho thành viên `active` có quyền `identity.account.manage` (gồm CEO, trừ quản trị nền tảng), kèm link `<PUBLIC_WEB_URL>/admin/staff?tab=pending`. Gửi lỗi không làm hỏng việc nộp.
- Thư gửi qua sự kiện và outbox (`staff.invitation_otp_requested`, `staff.invitation_submitted`, `staff.invitation_decided`), không gửi trong request. Sự kiện không mang email, họ tên; consumer đọc dòng lời mời lúc gửi và bỏ qua khi trạng thái đã khác.
- Nhật ký: tạo link `create`; duyệt `create` (thành viên mới, `operation` `join`); từ chối `update` (`operation` `reject`); huỷ link `update` (`operation` `revoke`). Nộp yêu cầu không ghi nhật ký. Khoá, mở khoá nhân viên: `update`, `operation` `lock` / `unlock`, `before`/`after { status }`; đổi vai trò: `update`, `operation` `change_roles`, `before`/`after { roles: [tên vai] }`. Nhãn nhân viên "Họ tên (email)" (duyệt tài khoản đã có: họ tên của tài khoản); nhãn lời mời đã có email "Link mời vai <vai> cho Họ tên (email)", chưa có "Link mời vai <vai> (tạo dd/MM HH:mm)" (M5; commerio-backend#352).

## 4. Phân hệ và nhật ký (FE PR #29, commerio-backend#10)

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| M1 | Hợp đồng | `GET /company/modules`, `PUT /company/modules/:code`, `GET /audit/logs`, `GET /audit/logs/:id` | Đồng ý một phần: `/company/modules` đổi thành `/platform/modules` (bảng `platform.company_modules`); `/audit/logs` giữ nguyên |
| M2 | Mã lỗi | `module_state_changed` (409 kèm `current`), `module_has_data`, `ai_consent_required` | Đồng ý |
| M3 | Quyền `platform.module.manage` (CEO), `platform.audit.view` (CEO, Admin) | Không nằm trong danh mục quyền nên không cấp được cho vai trò tuỳ biến; BE vẫn tự kiểm | Đồng ý |
| M4 | Phân hệ vừa tắt ở phiên nhân viên khác | Menu của nhân viên đang đăng nhập chỉ cập nhật khi tải lại trang hoặc chọn lại công ty. BE phải chặn API của phân hệ đã tắt. Mock đang trả 403 `module_disabled` | Đồng ý |
| M5 | Dạng bản ghi nhật ký | Theo ERD `audit.audit_logs`: `action` create/update/delete, `entity_type`, `entity_id`, `before`, `after` | Đồng ý. Bổ sung khi làm commerio-backend#352 (18/11/2026): bảng thêm `entity_label` (tên đối tượng lúc ghi, mọi dòng mới đều có) và `operation` (mã thao tác cụ thể, trống khi chỉ là thêm/sửa/xoá thường). `action` vẫn ba giá trị. `CompanyAuditLog`: `entityLabel` là `entity_label`; dòng ghi trước ngày này (cột trống) giữ cách cũ: trường đầu tiên có trong `name`, `fullName`, `email`, `module`, `code` của `after` (hoặc `before`), không có thì `entityType`. Thêm `operation: string \| null`, FE dịch ra chữ (khoá `lock` "Tạm khoá", mở `unlock` "Mở khoá", đổi vai `change_roles` "Đổi vai trò", duyệt lời mời tạo thành viên `join` "Duyệt vào công ty", huỷ link `revoke` "Huỷ link", từ chối `reject` "Từ chối"; dòng tự duyệt là mã thao tác của máy trạng thái, nhãn ở `FE/src/lib/machines/*`). Nhãn theo loại, ví dụ: nhân viên, tài khoản "Họ tên (email)"; lời mời đã có email "Link mời vai <vai, vai> cho Họ tên (email)", chưa có email "Link mời vai <vai, vai> (tạo dd/MM HH:mm)" giờ Việt Nam; chứng từ là số chứng từ (`DN-`, `NH-`, `TN-`, số phiếu kho, mã kiện, mã đơn); gian hàng là tên gian hàng; phân hệ là tên tiếng Việt; cấu hình phí, thuế "Phí sàn <gian hàng> từ dd/MM/yyyy" hoặc "<loại cấu hình> từ dd/MM/yyyy"; biến thể, ngưỡng tồn "<tên SP> · <SKU>"; ghép SKU là SKU người bán (thiếu thì mã SKU sàn); việc nền lỗi "Việc nền <hàng việc>"; loại khác dùng tên hoặc mã người dùng thấy trên màn của loại đó. Vai trò trong `before`, `after` là tên vai, không phải id |
| M6 | BE làm (commerio-backend#152, 29/10/2026), khác mock ở đâu | — | (1) `entityType` là tên bảng thật sau khi gom 6 module: `core.company_modules`, `core.roles`, `core.memberships`, `core.invitations`, `product.products`… (mock ghi `platform.company_modules`, nhãn FE còn tên schema cũ). Bật/tắt phân hệ: `entityId` trống, `after: { module, enabled[, aiConsentAt] }`, `entityLabel` là tên tiếng Việt của phân hệ (vd "Mua hàng", "Trợ lý AI"; trước commerio-backend#352 là mã phân hệ). (2) `id` nhật ký là chuỗi số; id không phải số hay của công ty khác: 404. (3) Người làm là hệ thống: `actor = { accountId: '', email: '', fullName: 'Hệ thống' }`. (4) `hasData`: purchasing có NCC hoặc đề nghị nhập; inbox có kênh tin nhắn hoặc hội thoại; assistant có tài liệu; **report luôn tắt được** (bảng dựng lại). Từ 20/11/2026 (commerio-backend#459) channel là phân hệ lõi, không bật/tắt được. (5) Phân hệ đang tắt: `enabledAt`, `enabledBy`, `aiConsent*` là `null` |
| M7 | Hồ sơ công ty, tổ chức chịu trách nhiệm hàng hoá (commerio-backend#292, 17/11/2026) | — | `GET /platform/company` → `{ id, name, taxCode, address, responsibleName, responsibleAddress, effectiveResponsible: { name, address }, version }`. `PUT /platform/company`, body `{ address?, responsibleName?, responsibleAddress?, version }`; mỗi ô là chuỗi đã trim dài 1–500, hoặc `null` (theo công ty); trả cùng shape với GET. `name` chỉ đọc ở route này; `taxCode` chỉ nhập được khi đang trống (sau khi quản trị nền tảng gỡ, mục 2.1; thêm 20/11/2026, #459), `taxCode` trả về là `string | null`. `effectiveResponsible.name = responsibleName ?? name`, `effectiveResponsible.address = responsibleAddress ?? address` (null được). Quyền `platform.company.manage` cho cả GET và PUT. Lỗi: 401; 403 `company_not_selected`, `forbidden`; 422 `validation_failed` có `errors` theo ô; 409 `version_conflict`. Sửa thì ghi `core.audit_logs`: `entityType` `core.companies`, `action` `update`; trang nhật ký nền tảng không hiện dòng này |

## 5. Sản phẩm, danh mục sản phẩm, thuộc tính (FE PR #30, commerio-backend#12, #14 ảnh)

> **Thuật ngữ** (theo `29-luong-san-pham.md`, áp cho UI và câu lỗi từ 24/11/2026; FE#474, commerio-backend#584): "Danh mục sản phẩm" (code `product_groups`, trước gọi "nhóm hàng"), chia "Danh mục mặc định" (dòng nền tảng) và "Danh mục tự tạo" (dòng công ty). "Thuộc tính sản phẩm" là spec (trước gọi "thông số"), "Thuộc tính biến thể" là trục. "Category {Sàn}" là của sàn, không gọi là "danh mục". Tên bảng, route, mã lỗi giữ nguyên; các đoạn cũ trong tài liệu còn chữ "nhóm" đọc theo nghĩa trên. Trục chuẩn và cờ `required` của danh mục chỉ là gợi ý lúc tạo và tính độ hoàn thiện: không chặn lưu, không chặn đăng (chặn đăng là attribute bắt buộc của category sàn, mục 18.5).

### 5.1 Quy tắc SKU (QT-11, D14, D25)

FE tự sinh SKU để xem trước (`src/utils/sku.ts`). **BE phải sinh SKU giống hệt** thì bản xem trước mới khớp với SKU thật.

- Ký tự cho phép ở phần chữ cố định: A-Z, 0-9, `-`, `_`. Tổng độ dài quy tắc tối đa 40.
- `{SEQ}` hoặc `{SEQ:n}`: bắt buộc, đúng một lần. Là số thứ tự ~~của danh mục~~ **của công ty** (`product.company_product_settings.sku_next_seq`, đổi 19/11/2026), đệm 0 đủ n chữ số (n từ 1 đến 9, mặc định 4).
- `{VAL}`: tuỳ chọn, tối đa một lần. Là mã các giá trị thuộc tính của biến thể, nối bằng `-` theo thứ tự thuộc tính.
- Mã giá trị: bỏ dấu (`đ` → `D`), viết hoa, chỉ giữ A-Z0-9, cắt còn tối đa 6 ký tự. Ví dụ `Xanh navy` → `XANHNA`.
- Biến thể không có thuộc tính: `{VAL}` rỗng và bỏ luôn dấu nối thừa (`AO-{SEQ}-{VAL}` → `AO-0003`).
- Mỗi biến thể dùng một số thứ tự, sinh lần lượt theo thứ tự biến thể trong request.

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| P1 | Cú pháp quy tắc và cách sinh mã giá trị | Như trên | Đồng ý. Bộ ví dụ dùng chung ở mục 9, FE và BE đều viết test theo bảng này |
| P2 | Mã giá trị trùng nhau sau khi cắt 6 ký tự (vd `Xanh navy` và `Xanh nhạt`) | Chưa xử lý. Đề xuất: cho mỗi giá trị trường `code` sửa được, mặc định sinh như trên | Đồng ý: thêm `catalog.attribute_values.code` (D27) |
| P3 | Đổi quy tắc SKU ~~của danh mục~~ của công ty (`PUT /catalog/settings`, đổi 19/11/2026) | Chỉ áp dụng cho SKU sinh sau, SKU đã cấp giữ nguyên | Đồng ý |
| P4 | ~~Danh mục~~ Công ty có `skuNextSeq` (đổi 19/11/2026) | Trả trong ~~`GET /catalog/categories`~~ `GET /catalog/settings` để FE xem trước | Đồng ý: `catalog.categories.sku_next_seq` đã có trong ERD |

### 5.2 Hợp đồng API

| Method | Path | Ghi chú |
|---|---|---|
| ~~GET~~ | ~~`/catalog/categories`~~ | Bỏ 19/11/2026, thay bằng `/catalog/groups` và `/catalog/settings` (dưới) |
| GET | `/catalog/groups` | Quyền `catalog.product.view`. `{ items: ProductGroup[] }`, `ProductGroup = { id, name, productCount, suggest, updatedAt, version }`; `productCount` kể cả sản phẩm đã lưu trữ; `suggest` ở mục 17.5 |
| POST | `/catalog/groups` | `{ name, suggest? }`, tên 1–60 ký tự, unique không phân biệt hoa thường (`name_taken`). Quyền `catalog.group.manage`; chỉ gửi `name` thì `catalog.product.manage` hoặc `purchasing.request.manage` cũng được (tạo nhanh trong form sản phẩm, đề nghị nhập); gửi `suggest` mà thiếu `catalog.group.manage`: 403 `forbidden` |
| PUT, DELETE | `/catalog/groups/:id` | Quyền `catalog.group.manage`. PUT `{ name, suggest?, version }` (`suggest` không gửi thì giữ); DELETE `?version=`, còn sản phẩm (kể cả lưu trữ): 409 `in_use`. **Chép mẫu từ nhóm khác** (thêm 21/11/2026, mục 5.5): `POST /catalog/groups` và `PUT /catalog/groups/:id` nhận thêm `copyTemplateFromGroupId?`. Có thì chép mẫu thông số (`group_spec_fields`: thông số, `required`, thứ tự) và trục chuẩn của nhóm nguồn sang nhóm này trong cùng giao dịch; `PUT` **thay** mẫu và trục đang có (FE hỏi xác nhận khi nhóm đích đã có mẫu), tăng `version`. Mục đích: nhóm công ty tự tạo (vd "Áo") có ngay mẫu của nhóm mặc định gần nhất ("Thời trang nam") mà không chọn lại từng thông số. Nhóm vẫn một cấp: chép là chép một lần, không tạo quan hệ cha con, sửa nhóm nguồn sau đó không đổi nhóm đích. Quyền `catalog.group.manage` (tạo nhanh chỉ với `name` không nhận trường này: 403 `forbidden`). Nhóm nguồn không có, của công ty khác, hoặc trùng nhóm đích: 422 `errors.copyTemplateFromGroupId` |
| POST | `/catalog/groups/:id/move-products` | Quyền `catalog.product.manage`. `{ targetGroupId, productIds? }`, không gửi `productIds` là cả nhóm → `{ moved }`. Chuyển cả sản phẩm đã lưu trữ; không tăng `version` của hai nhóm; tăng `version` sản phẩm, ghi nhật ký `update` từng sản phẩm. `targetGroupId` trùng nhóm nguồn hoặc không có: 422 `errors.targetGroupId`; `productIds` có sản phẩm không thuộc nhóm nguồn: 422 `errors.productIds` "Có sản phẩm không thuộc nhóm này", không chuyển sản phẩm nào (19/11/2026) |
| GET, PUT | `/catalog/settings` | Cài đặt sản phẩm của công ty: `{ skuPattern, skuNextSeq, suggest, version }`. GET quyền `catalog.product.view`; PUT `{ skuPattern, suggest?, version }` quyền `catalog.group.manage` (`suggest` vắng, hoặc vắng từng trường của nó, là giữ; `null` là xoá; mục 17.5), `skuNextSeq` chỉ đọc; luật mẫu ở 5.1 (`errors.skuPattern`) |
| GET | `/catalog/attributes` | Mỗi giá trị có `inUse`; thuộc tính có `productCount`, `platformKind` (23 kind ở mục 5.7, 22/11/2026; trước đó `'color' \| 'size' \| 'volume' \| 'flavor' \| null`) (thêm 19/11/2026: thuộc tính chuẩn sàn, chỉ đọc, do hệ thống tạo khi lập công ty; bước Variants của trang đẩy ghép `color` sang Màu sắc, `size` sang Kích cỡ của sàn; `volume`, `flavor` thêm 21/11/2026, ghép theo mục 18.8.3) |
| POST, PUT, DELETE | `/catalog/attributes[/:id]` | Quyền `catalog.group.manage`. Tên tối đa 20 ký tự, mỗi giá trị tối đa 20 (~~Tên tối đa 15 ký tự~~; sửa 24/11/2026, commerio-backend#572: 20 là giới hạn tên tự đặt nhỏ nhất của các sàn đang nối, TikTok 20, Lazada 50 đo thật; giới hạn của từng sàn kiểm lúc đăng bằng `maxAxisNameLength`, 18.8.3). PUT gửi `values: [{ id?, value, code? }]` (V21); giá trị cũ không có trong danh sách là bị xoá |
| GET | `/catalog/products?search&groupId&status&page&pageSize` | `search` khớp tên hoặc SKU (kể cả biến thể ngừng bán), không phân biệt hoa thường; `status` = `active` (mặc định) hoặc `archived`; ô rỗng (`groupId=`) coi như không lọc; `page` ≥ 1, `pageSize` 1–100 (mặc định 20); dòng có `group: { id, name }` (thay `category`, 19/11/2026), `variantCount` (đang bán), `thumbnailUrl` (`url` của ảnh đại diện, `null` khi chưa có ảnh; commerio-backend#303) |
| GET | `/catalog/products/:id` | Đủ trường của dòng danh sách, kèm `description`, `images[]` theo thứ tự (`{ id, fileId, url, position }`, `position` 0 là ảnh đại diện, `url` là link cố định của ảnh, chuỗi rỗng khi máy chủ chưa cấu hình link ảnh), `variants[]` (kể cả đã ngừng bán, có `archivedAt`; `attributes` theo thứ tự thuộc tính của sản phẩm; `standardPrice`, `targetNetPrice` số nguyên đồng hoặc `null` khi chưa có giá, V22, #14) |
| POST | `/catalog/products` | ~~`{ name, categoryId, description, imageFileIds, sizeChartFileId?, variants: [{ attributeValueIds }] }`~~ Đổi 19/11/2026: `{ name, groupId, description, imageFileIds, sizeChartFileId?, axes: Axis[], variants: [{ options: string[] }] }`, `Axis = { attributeId?: string, name?: string, values: { id?: string, value: string }[] }`, tối đa 2 trục. Có `attributeId` thì dùng thuộc tính đó; chỉ có `name` thì dùng thuộc tính cùng tên (so `lower(trim)`), chưa có thì tạo. Giá trị tương tự trong thuộc tính, mã sinh như V21; mã sinh ra trùng mã đang có của thuộc tính hoặc rỗng thì BE thêm hậu tố số (`XANHD2`, `V1`), sửa lại ở trang Thuộc tính. Thuộc tính, giá trị mới tạo **cùng giao dịch** với sản phẩm, quyền `catalog.product.manage` là đủ. `variants[].options[i]` là một `value` của `axes[i]` (so `lower(trim)`), đủ số trục; không trục thì `variants: [{ options: [] }]`. Luật: tên trục ≤ 15 ký tự, giá trị ≤ 20, mỗi trục ≤ 50 giá trị trong sản phẩm, không trùng giá trị trong trục, hai trục khác thuộc tính (Lazada `VARIATION_*`, trang "Custom sales attributes" của open.lazada.com, đọc 19/11/2026); SKU sinh ra ≤ 50 ký tự (TikTok `seller_sku`), quá thì 422 `errors["variants.<i>"]` |
| PUT | `/catalog/products/:id` | `{ name, description, imageFileIds, sizeChartFileId?, groupId?, version }`, ~~không gửi danh mục và biến thể~~ gửi `groupId` để đổi nhóm hàng (19/11/2026), không gửi biến thể. `imageFileIds` (cả `POST`): tối đa 9, theo thứ tự hiển thị, ảnh đầu là ảnh đại diện; `PUT` không gửi thì giữ nguyên ảnh, gửi `[]` thì gỡ hết, gửi danh sách thì thay toàn bộ; gỡ ảnh không xoá tệp (commerio-backend#303). **Ảnh bảng kích cỡ** (commerio-backend#347): `sizeChartFileId` (cả `POST`) là một tệp ảnh lấy bằng `POST /files/uploads` với `purpose: 'product_image'` như ảnh sản phẩm (JPG/PNG ≤ 1 MB); `PUT` không gửi thì giữ nguyên, `null` thì gỡ, id thì thay; tệp lỗi: 422 `errors.sizeChart`. `ProductDetail` thêm `sizeChart: { fileId, url } \| null` (`url` rỗng khi máy chủ chưa cấu hình link ảnh). Mỗi sản phẩm một ảnh, dùng chung cho mọi SKU và mọi gian hàng |
| DELETE | `/catalog/products/:id?version=` | Lưu trữ |
| POST | `/catalog/products/:id/variants` | `{ attributeValueIds }`. 201 nếu tạo mới; 200 nếu tổ hợp từng ngừng bán, bán lại với SKU cũ. SKU sinh ra quá 50 ký tự: 422 `errors.attributeValueIds` "SKU sinh ra quá 50 ký tự, sửa mẫu SKU ở Cài đặt sản phẩm" (19/11/2026) |
| DELETE | `/catalog/products/:id/variants/:variantId` | Ngừng bán |
| POST | `/files/uploads` | `{ fileName, contentType, sizeBytes, purpose: 'product_image' }` → `{ fileId, uploadUrl, headers }` |
| PUT | `uploadUrl` | FE gửi thẳng file kèm `headers`, không gắn token Commerio |

### 5.3 Mã lỗi

| Mã | HTTP | Khi nào |
|---|---|---|
| `in_use` | 409 | Xoá nhóm hàng, thuộc tính hoặc giá trị thuộc tính đang có sản phẩm dùng |
| `variant_exists` | 409 | Thêm biến thể có tổ hợp đã có và đang bán |
| `last_variant` | 409 | Ngừng bán biến thể cuối cùng còn bán |
| `product_has_active_orders` | 409 | Xoá sản phẩm còn đơn hàng đang xử lý |
| `product_archived` | 409 | Sửa, xoá lại sản phẩm đã xoá, thêm hoặc ngừng bán biến thể của nó; kiểm trước `version_conflict` |
| `name_taken` | 409 | Tên nhóm hàng, thuộc tính, thông số (mục 5.5), sản phẩm đang bán trùng (không phân biệt hoa thường), kèm `errors.name` (V24). Tính cả trùng với dòng nền tảng (mục 5.6) |
| `platform_managed` | 403 | Sửa, xoá dữ liệu chuẩn của nền tảng bằng route của công ty (mục 5.6, 18.8.1; thêm 22/11/2026) |
| `version_conflict` | 409 | Như C3 |
| `file_type_not_allowed` | 422 | Ảnh không phải JPG, PNG (commerio-backend#303: bỏ WebP cho khớp điều kiện ảnh của sàn) |
| `file_too_large` | 422 | Ảnh lớn hơn 1 MB (commerio-backend#303) |
| `storage_unavailable` | 503 | Máy chủ chưa cấu hình kho tệp (commerio-backend#212) |
| `storage_quota_exceeded` | 507 | Tổng dung lượng tệp của hệ thống chạm trần (gói miễn phí của kho, commerio-backend#212) |
| (lỗi theo ô) | 422 | `errors.name`, `errors.groupId`, `errors.axes`, `errors["axes.<i>.name"]`, `errors["axes.<i>.values"]`, `errors["axes.<i>.values.<j>.value"]`, `errors["variants.<i>"]`, `errors.targetGroupId`, `errors.productIds`, `errors.images`, `errors.variants`, `errors.skuPattern`, `errors.values`, `errors["values.<i>.code"]`, `errors["values.<i>.value"]`, `errors.description`, `errors.attributeValueIds` (thêm biến thể, V23), `errors.version` (V8), `errors.search`, `errors.status`, `errors.page`, `errors.pageSize` |

### 5.4 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| P5 | Xoá sản phẩm, biến thể | Là lưu trữ (`archived_at`); SKU không bao giờ cấp lại | Đồng ý |
| P6 | Đổi ~~danh mục~~ nhóm hàng sau khi tạo | ~~Không cho, vì SKU đã sinh theo danh mục~~ | ~~Đồng ý~~ Đổi 19/11/2026: cho, vì SKU theo mẫu của công ty, không gắn với nhóm. Một sản phẩm: `PUT` có `groupId`; nhiều sản phẩm, kể cả đã lưu trữ: `move-products` |
| P7 | Thêm hoặc ngừng bán biến thể | Không tăng `version` của sản phẩm, để người đang mở form sửa không bị 409 oan. Tạo, chuyển sản phẩm cũng không tăng `version` của nhóm hàng | Đồng ý |
| P12 | Thứ tự thuộc tính trong `{VAL}` (commerio-backend#12, Thành duyệt 18/10/2026) | — | Theo thứ tự giá trị trong biến thể đầu lúc tạo sản phẩm (lưu `position`, D8); biến thể sau, kể cả thêm sau, được BE sắp lại theo thứ tự đó |
| P13 | Ngừng bán biến thể (#12 B3) | — | `DELETE …/variants/:variantId` không nhận `version` (ngoại lệ của V8). Biến thể không có hoặc đã ngừng: 404 |
| P14 | Tên sản phẩm đã lưu trữ (#12 B1) | — | Dùng lại được: chỉ so với sản phẩm đang bán (index unique một phần, migration CB-4) |
| P15 | Ảnh trước khi có #14 (D9) | — | `imageFileIds` khác rỗng: 422 `errors.images`; `images: []`, `thumbnailUrl: null`. Hết hiệu lực từ commerio-backend#303 (catalog lưu ảnh, đổi 11/11/2026, 14/11/2026) |
| P16 | Thêm biến thể vào sản phẩm không có thuộc tính (#12 B11) | — | 422 `errors.attributeValueIds` |
| P17 | Nhật ký biến thể (#12 B8) | — | `catalog.product_variants`: thêm mới `create`, bán lại `update`, ngừng bán `delete`. Lưu trữ sản phẩm ghi `delete` |
| P8 | Giới hạn | Tối đa 100 biến thể mỗi lần tạo, 9 ảnh mỗi sản phẩm; mọi biến thể của một sản phẩm cùng bộ thuộc tính | Đồng ý |
| P9 | Ảnh đã tải nhưng không gắn vào sản phẩm | BE tự dọn sau một thời gian (đề xuất 24 giờ) | Đồng ý: worker dọn ảnh không gắn sau 24 giờ. Tách khỏi commerio-backend#303 thành issue riêng (14/11/2026) |
| P10 | Ảnh chưa PUT xong mà đã gửi `fileId` | 422 `errors.images` | Đồng ý. Câu lỗi `errors.images` (commerio-backend#303): `Tối đa 9 ảnh`; `Ảnh bị trùng`; `Có ảnh chưa tải xong hoặc không thuộc công ty` (chưa PUT xong, tệp công ty khác, tệp không phải ảnh sản phẩm); `Ảnh <tên tệp> không phải JPG hoặc PNG`, `Ảnh <tên tệp> lớn hơn 1 MB` (tệp xin vé trước khi đổi luật) |
| P11 | Quyền mới | `catalog.product.view`, `catalog.product.manage`, `catalog.group.manage` (tên cũ `catalog.category.manage`, đổi 19/11/2026); CEO và Admin có cả ba, Sale chỉ có view | Đồng ý |

### 5.5 Thuộc tính sản phẩm theo danh mục (đề xuất 21/11/2026, chờ Thành duyệt)

Nguồn: Thành chốt hướng 21/11/2026 (`.claude/issues/thong-so-san-pham/README.md`). Bảng ở `19-mo-hinh-du-lieu.md` mục 3.2 (`spec_fields`, `spec_field_options`, `group_spec_fields`, `product_spec_values`, trục chuẩn của `product_groups`) và 3.3 (`spec_field_mappings`, `spec_option_mappings`, `axis_mappings`). Ánh xạ sang sàn và tự điền khi đẩy ở mục 18.8.

Ba lớp, đặt ở đâu và vì sao:
- **Thư viện thông số** (cấp công ty): một thông số như "Chất liệu" định nghĩa một lần, mọi nhóm dùng lại. Ánh xạ sang sàn cũng làm một lần trên thông số, không lặp theo nhóm hay theo sản phẩm.
- **Mẫu nhóm hàng**: nhóm chọn thông số nào, bắt buộc hay tuỳ chọn, thứ tự, và tối đa hai trục phân loại chuẩn. Form tạo sản phẩm dựng theo mẫu.
- **Giá trị của sản phẩm**: theo sản phẩm cha, không theo SKU. Thông số là của mặt hàng; điều gì khác nhau giữa các SKU thì là trục phân loại, nên một thuộc tính đã là trục của nhóm (vd Dung tích) thì không đồng thời là thông số của cha.

Thương hiệu, xuất xứ giữ là trường của sản phẩm (mục 17.2, commerio-backend#340): form luôn hiện, không phải thêm vào mẫu.

**Bắt buộc ở mẫu nghĩa là bắt buộc với mọi sàn.** Cờ `required` chỉ đặt cho thông số mà quy định nhãn hàng hoá đòi (đã xác minh), hoặc mọi sàn đang có adapter đều bắt buộc. Thông số chỉ một sàn đòi (vd giấy phép TikTok `102872`…, bảng kích cỡ theo category) để tuỳ chọn ở mẫu. Sàn đó vẫn chặn đúng chỗ: thiếu thì `missing` của spec sàn đó báo (mục 18.5), giá trị lấy từ catalog qua ánh xạ nếu đã điền. Lý do: `25-vong-doi-ly-tuong.md` mục 5.2 "Thiếu thông tin của sàn X thì chỉ chặn việc đẩy lên sàn X". Đưa luật của một sàn lên độ hoàn thiện chung sẽ chặn cả việc đẩy lên sàn khác.

**Ranh giới: thông số là của mặt hàng, không của lô hàng.** Ngày sản xuất, hạn dùng cụ thể (ngày) và số lô khác nhau theo từng lần nhập, nên là thông tin của lô kho. Chúng không lưu ở `product_spec_values` và không có trong thư viện. MVP chưa quản lô (`25-vong-doi-ly-tuong.md` mục 13 "Lô và hạn dùng"). Thông số chỉ giữ điều đúng cho mọi đơn vị của mặt hàng, vd "Hạn sử dụng" dạng thời hạn (12 tháng, 24 tháng), không phải ngày hết hạn.

**Thông số chung có sẵn trong thư viện** (mọi công ty; nhóm nào cần thì thêm vào mẫu; không có mã sàn):
- Hướng dẫn sử dụng, bảo quản (`huong_dan_su_dung`, text);
- Cảnh báo (`canh_bao`, text);
- Hợp quy (`hop_quy`, select: Không thuộc diện, Có dấu CR);
- Số chứng nhận hợp quy (`so_hop_quy`, text, tuỳ chọn: mẫu chưa có bắt buộc theo điều kiện).

Nguồn: `.claude/issues/thong-so-san-pham/market.md`. Quy định nhãn hàng hoá đòi hướng dẫn sử dụng, cảnh báo an toàn và dấu hợp quy với nhiều nhóm hàng. Chỉ dùng phần đã xác minh trong file đó.

Danh sách thông số, lựa chọn, trục và ánh xạ của 12 nhóm mặc định là **dữ liệu seed**, lấy từ `.claude/issues/thong-so-san-pham/research.md` mục 3 (đã gộp `market.md`; gọi API thật 68 leaf, 33 Lazada và 35 TikTok, ngày 21/11/2026). Cờ `required` ở seed theo luật trên. Hai ví dụ rút gọn, **seed theo research**:

| Nhóm | Trục chuẩn | Thông số (B = bắt buộc) |
|---|---|---|
| Thời trang nữ | Màu sắc, Kích cỡ | Chất liệu (multiselect, B), Hướng dẫn giặt (multiselect, B), Họa tiết (select), Dáng (select), Độ dài váy/đầm (select), Cổ áo (select), Độ dài tay (select), Cạp (select), Trang trí (multiselect), Phong cách (multiselect), Dịp mặc (multiselect), Mùa (multiselect) |
| Mỹ phẩm & làm đẹp | Màu sắc, Dung tích | Thành phần (INCI) (text, B), Hướng dẫn sử dụng (text, B), Lưu ý an toàn (`canh_bao`, text, B), Công dụng (multiselect, B), Loại da (multiselect), Hạn sử dụng (select tháng), Dạng sản phẩm (select), Chỉ số chống nắng (select), Chỉ số PA (select), Hoàn thiện (select), Loại giấy phép, Số công bố, Ngày cấp (`date`), Nơi cấp (tuỳ chọn ở mẫu; TikTok bắt buộc qua `missing`) |

Giấy phép riêng sàn (TikTok `102872`, `102999`, `103000`, `103001`, bắt buộc ở leaf mỹ phẩm, thực phẩm, bình sữa) trước đây chỉ điền theo sàn trong spec (mục 18.5, commerio-backend#400). Nay đó là thông số của nhóm, có ánh xạ sang các mã trên, nên chỉ điền một lần ở sản phẩm. Spec theo sàn vẫn ghi đè được (mục 18.8.2).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/catalog/spec-fields` | `catalog.product.view` | | `{ items: SpecField[] }`, `SpecField = { id, code, name, input: 'select' \| 'multiselect' \| 'text' \| 'number' \| 'date', unit: string \| null, allowCustom, options: { id, value, position, inUse }[], groupCount, productCount, updatedAt, version }`. Xếp theo tên |
| POST | `/catalog/spec-fields` | `catalog.group.manage` | `{ code?, name, input, unit?, allowCustom, options?: { value }[] }`. Không gửi `code` thì BE sinh từ tên (bỏ dấu, chữ thường, `_`); trùng thì thêm hậu tố số | `SpecField`. Lỗi: `name_taken` (409, `errors.name`); `code_taken` (409, `errors.code`); `unit` khi `input ≠ number`, `options` khi `input` không phải select/multiselect: 422 theo ô |
| PUT | `/catalog/spec-fields/:id` | `catalog.group.manage` | `{ name, unit?, allowCustom, options?: { id?, value }[], version }`, như thuộc tính (V21): lựa chọn cũ không có trong danh sách là xoá; thứ tự mảng là `position`. Không nhận `code`, `input` | `SpecField`. Xoá lựa chọn sản phẩm đang dùng: 409 `in_use` kèm `errors["options.<i>"]`. Đổi `unit` khi đã có giá trị: 422 `errors.unit` (đổi đơn vị làm sai số đã lưu). Muốn đổi `input` thì tạo thông số mới, vì đổi kiểu làm hỏng giá trị đã lưu và ánh xạ. Xoá lựa chọn phát `catalog.spec_option_deleted` |
| DELETE | `/catalog/spec-fields/:id?version=` | `catalog.group.manage` | | 204, phát `catalog.spec_field_deleted`. Còn nhóm có thông số này trong mẫu, hoặc còn sản phẩm có giá trị: 409 `in_use` kèm `groupCount`, `productCount` và `groups: { id, name }[]` (các nhóm đang dùng thông số trong mẫu, xếp theo tên, tối đa 20; thêm 21/11/2026) để FE chỉ người dùng gỡ khỏi mẫu nhóm nào |
| GET | `/catalog/groups` | như mục 5.2 | | Mỗi dòng thêm `axes: { attributeId, name, platformKind }[]` (0–2, theo thứ tự), `specFieldCount`, `requiredCount` |
| GET | `/catalog/groups/:id/template` | `catalog.product.view` | | `GroupTemplate = { groupId, axes: { attributeId, name, platformKind, values: { id, value }[] }[], fields: { fieldId, code, name, input, unit, allowCustom, required, options: { id, value }[] }[], version }` (`version` là của nhóm). Form tạo sản phẩm gọi route này khi chọn nhóm |
| PUT | `/catalog/groups/:id/template` | `catalog.group.manage` | `{ axisAttributeIds: string[] (0–2, khác nhau), fields: { fieldId, required }[] (thứ tự mảng là thứ tự hiển thị, không trùng), version }` | `GroupTemplate`, tăng `version` của nhóm. Thuộc tính hay thông số không có, hoặc của công ty khác: 422 `errors.axisAttributeIds` / `errors["fields.<i>.fieldId"]`. Không chạm sản phẩm: độ hoàn thiện tính lại lúc đọc (mục 17.1) |
| POST | `/catalog/products` | như mục 5.2 | Thêm `specs?: SpecInput[]`, `originCountry?`, `brand?` (điền ngay lúc tạo, không phải lưu xong mới điền như hiện nay). `variants[]` thêm `standardPrice?`, `targetNetPrice?`, `weightG?`, `lengthMm?`, `widthMm?`, `heightMm?` (luật như `PATCH …/variants/:variantId`, mục 17.2), để form tạo đủ giá, cân nặng, kích thước gói trong một lần lưu (README mục 3). Thêm `imageAxis?: 0 \| 1` (chỉ số trục trong `axes` làm thuộc tính gắn ảnh, như `imageAttributeId` của `PUT`) và `axes[].values[].imageFileId?` (ảnh phân loại của giá trị; tệp `purpose: 'product_image'` như `PUT …/attribute-value-images/:attributeValueId`) (thêm 21/11/2026): giá trị trục có thể mới tạo trong cùng request nên chưa có id, vì vậy gắn ảnh theo vị trí trục và giá trị. `imageFileId` ở trục khác `imageAxis`, hoặc có `imageFileId` mà không có `imageAxis`: 422 `errors["axes.<i>.values.<j>.imageFileId"]`; `imageAxis` ngoài số trục: 422 `errors.imageAxis`. Được gắn ảnh cho một phần giá trị; độ hoàn thiện báo `variantImages` như mục 17.1 | như cũ |
| PUT | `/catalog/products/:id` | như mục 5.2 | Thêm `specs?: SpecInput[]`. Không gửi thì giữ; gửi thì thay giá trị của **từng `fieldId` có trong mảng**, thông số không gửi giữ nguyên. `optionIds: []` hoặc `value: ''` là xoá giá trị của thông số đó | như cũ |

`SpecInput = { fieldId, optionIds?: string[], newValues?: string[], value?: string }`. Luật (POST và PUT):
- `select`: đúng một trong `optionIds` hoặc `newValues`, mỗi mảng 1 phần tử.
- `multiselect`: `optionIds` và `newValues` cộng lại 1–20 phần tử. Thứ tự gửi lên sàn theo `spec_field_options.position`.
- `text`: `value` ≤ 2000 ký tự.
- `number`: `value` là số thập phân ≥ 0, tối đa 3 chữ số lẻ, lưu dạng chuẩn hoá.
- `date`: `value` dạng `YYYY-MM-DD`, phải là ngày có thật.
- `newValues` chỉ nhận khi thông số có `allowCustom`. BE tạo lựa chọn mới trong cùng giao dịch; so `lower(trim)` với lựa chọn có sẵn, trùng thì dùng lựa chọn đó. Quyền `catalog.product.manage` là đủ, như trục (mục 5.2).
- `fieldId` không có hoặc của công ty khác: 422 `errors["specs.<i>"]`. BE kiểm, không dựa vào khoá ngoại.
- Lỗi theo ô: `errors["specs.<i>"]`.
- Thông số không thuộc mẫu nhóm vẫn nhận, để giữ giá trị khi đổi nhóm.
- **Thiếu thông số bắt buộc không chặn lưu.** Sản phẩm chỉ ở trạng thái `incomplete` (mục 17.1), vì sản phẩm sinh từ đề nghị nhập (commerio-backend#243) và từ SKU sàn (commerio-backend#500) chưa có thông số.

`ProductDetail` thêm hai trường:
- `specs: ProductSpecValue[]`, với `ProductSpecValue = { fieldId, code, name, input, unit, allowCustom, required, inTemplate, selected: { id, value }[], choices: { id, value }[], value: string | null }`. Danh sách gồm mọi thông số của mẫu nhóm hiện tại (kể cả chưa có giá trị, theo thứ tự mẫu), rồi tới các thông số ngoài mẫu đang có giá trị. Thông số ngoài mẫu có `inTemplate = false`; FE hiện chúng ở mục "Thông số khác" và cho xoá. `choices` là mọi lựa chọn của thông số.
- `missingSpecFieldIds: string[]`: thông số `required` của mẫu đang trống.

Xoá thuộc tính phân loại đang là trục chuẩn của nhóm nào đó: 409 `in_use` kèm `groupCount` (thêm vào luật `DELETE /catalog/attributes/:id`, mục 5.2). Xoá thuộc tính phát `catalog.attribute_deleted`.

**Sự kiện cho channel dọn ánh xạ** (bảng ánh xạ ở channel không có khoá ngoại sang catalog, `19-mo-hinh-du-lieu.md` mục 3.3):
- `catalog.spec_field_deleted { fieldId }`
- `catalog.spec_option_deleted { fieldId, optionIds }`
- `catalog.attribute_deleted { attributeId }`

Channel nghe và xoá dòng ánh xạ tương ứng. Lúc đọc, channel cũng bỏ qua dòng ánh xạ mồ côi (sự kiện tới trễ).

**Seed.** ~~`seedCompanyDefaults` (mục 11.3) thêm: thuộc tính "Dung tích" (`volume`) và "Hương vị" (`flavor`), thư viện thông số mặc định, mẫu của 12 nhóm. Ánh xạ mặc định là dữ liệu của channel: sau khi catalog seed xong, core gọi cổng channel `seedSpecMappings(companyId)` (mục 11.3), không phải catalog gọi lên channel. Channel tra thông số theo `code` qua `getSpecFields`, rồi ghi các dòng ánh xạ từ bảng mặc định mà adapter của từng sàn khai, nên thêm sàn chỉ cần thêm dữ liệu.~~ Đổi 22/11/2026 (mục 5.6): thuộc tính chuẩn, thư viện thông số, mẫu 12 nhóm và ánh xạ mặc định là dòng nền tảng, ghi bằng migration; đăng ký công ty không chép gì. Thêm sàn vẫn chỉ cần thêm dữ liệu: adapter khai `defaultSpecMappings`, migration ghi thành dòng nền tảng.

Migration dữ liệu cho công ty đã có, chạy lại được, theo mẫu `20261119171451_nhom-hang-du-lieu`:
- chèn thông số (so `code`), mẫu nhóm và ánh xạ mà công ty chưa có;
- thuộc tính "Dung tích", "Hương vị": công ty đã có thuộc tính cùng tên (không phân biệt hoa thường) và chưa có `platform_kind` thì gắn `platform_kind` vào thuộc tính đó; chưa có thì tạo mới.

Phụ thuộc: commerio-backend#214 (Khang, nhập sản phẩm từ file bằng AI) dùng `GroupTemplate` làm schema đầu ra cho AI. Ở đây chỉ ghi phụ thuộc, không làm thay.

### 5.6 Dữ liệu chuẩn hai tầng: nền tảng và công ty (22/11/2026, Thành chốt)

Nguồn: `.claude/issues/du-lieu-chung/README.md`. Bảng ở `19-mo-hinh-du-lieu.md` mục 2 "Dữ liệu chuẩn hai tầng" và mục 3.2, 3.3. Nghiệp vụ ở `25-vong-doi-ly-tuong.md` mục 5.

Nhóm hàng, thông số, lựa chọn, mẫu nhóm, thuộc tính, giá trị thuộc tính và ánh xạ sang sàn có hai tầng. Dòng **nền tảng** (`company_id` null) dùng chung mọi công ty và chỉ đổi bằng migration. Dòng **của công ty** do công ty tạo. Mọi công ty, kể cả công ty tạo trước khi có dữ liệu chuẩn, thấy cùng 12 nhóm, cùng thư viện thông số và cùng 4 thuộc tính chuẩn (Màu sắc, Kích cỡ, Dung tích, Hương vị). **Đổi 22/11/2026:** 27 danh mục, 98 thuộc tính sản phẩm, 23 thuộc tính biến thể chuẩn (mục 5.7).

Bốn chốt của Thành:
1. Công ty thêm được thông số riêng vào mẫu của nhóm chuẩn. Không bỏ được dòng của mẫu chuẩn.
2. Công ty ẩn được nhóm chuẩn mình không bán.
3. Ánh xạ sang sàn của thông số chuẩn chỉ nền tảng sửa; công ty chỉ ánh xạ thông số riêng của mình. Bổ sung của cố vấn (22/11/2026): công ty ánh xạ được lựa chọn riêng của mình, kể cả lựa chọn nằm trong thông số chuẩn (mục 18.8.1).
4. Công ty thêm được lựa chọn riêng vào thông số chuẩn, và giá trị riêng vào thuộc tính chuẩn.

**Cờ tầng.** Mọi dòng trả về có `scope: 'platform' | 'company'`: `ProductGroup`, `SpecField` và từng phần tử `options[]`, từng dòng `fields[]`, `axes[]` của `GroupTemplate`, thuộc tính và từng giá trị ở `GET /catalog/attributes`, dòng ánh xạ ở mục 18.8.1. FE dựa vào cờ này để khoá sửa, xoá và chia hai mục "Chuẩn nền tảng" / "Của công ty". Số đếm (`productCount`, `groupCount`, `specFieldCount`, `inUse`) chỉ tính dữ liệu của công ty hiện tại.

**Ghi vào dòng nền tảng** bằng route của công ty: 403 `platform_managed` "Dữ liệu chuẩn của nền tảng, công ty không sửa được". Thứ tự kiểm: 401 → 403 quyền → 404 → 403 `platform_managed` → 422 → 409.

| Method | Đường dẫn | Quyền | Vào | Ra, lỗi |
|---|---|---|---|---|
| GET | `/catalog/groups` | như mục 5.2 | Query `includeHidden?` (`true` lấy cả nhóm đã ẩn; mặc định không) | Dòng thêm `scope`, `hidden` (nhóm công ty luôn `false`). Nhóm nền tảng: `suggest` và `version` lấy từ `company_group_settings` (chưa có dòng thì gợi ý trống, `version` 0). Form tạo sản phẩm, đề nghị nhập gọi không tham số; trang Nhóm hàng gọi `includeHidden=true` |
| PUT | `/catalog/groups/:id/hidden` | `catalog.group.manage` | `{ hidden: boolean }` | `ProductGroup`. Nhóm của công ty: 422 `errors.hidden` "Chỉ ẩn được nhóm chuẩn". Ẩn không đụng sản phẩm đang ở nhóm: sản phẩm vẫn hiện, lọc được theo nhóm; chỉ ô chọn nhóm không gợi nhóm đã ẩn. Gọi lại cùng giá trị là 200, không lỗi |
| PUT | `/catalog/groups/:id` | như mục 5.2 | Nhóm nền tảng: chỉ `{ suggest, version }` (`version` của `company_group_settings`) | Gửi `name`: 422 `errors.name` "Nhóm chuẩn không đổi tên được". `DELETE` nhóm nền tảng: 403 `platform_managed` |
| GET | `/catalog/groups/:id/template` | như mục 5.5 | | `fields[]` thêm `scope`; dòng nền tảng đứng trước theo thứ tự của mẫu chuẩn, rồi tới dòng công ty theo thứ tự công ty đặt. `axes[]` thêm `scope`. Nhóm nền tảng: `version` của `company_group_settings` |
| PUT | `/catalog/groups/:id/template` | như mục 5.5 | Nhóm nền tảng: `{ fields: { fieldId, required }[], version }`, **chỉ phần của công ty** (thứ tự mảng là thứ tự hiển thị sau dòng chuẩn). Nhóm của công ty: như mục 5.5 | Nhóm nền tảng: gửi `axisAttributeIds`: 422 `errors.axisAttributeIds` "Trục của nhóm chuẩn do nền tảng đặt"; `fieldId` đã có trong mẫu chuẩn: 422 `errors["fields.<i>.fieldId"]` "Đã có trong mẫu chuẩn". Tăng `version` của `company_group_settings` |
| POST | `/catalog/groups/:id/template/fields` | `catalog.group.manage` | `{ field: { name, input, unit?, allowCustom, options?: { value }[] } \| { fieldId }, required, version }` (đề xuất 22/11/2026, `29-luong-san-pham.md` bước 3; BE acn-1f) | `GroupTemplate`. Tạo thuộc tính sản phẩm mới vào thư viện của công ty (luật như `POST /catalog/spec-fields`) hoặc chọn thuộc tính có sẵn, rồi gắn vào cuối mẫu của danh mục, **một giao dịch**: không có chuyện tạo xong mà gắn lỗi. Danh mục mặc định của hệ thống: dòng thêm là dòng của công ty (như `PUT` trên). Thuộc tính không có hoặc đã có trong mẫu: 422 `errors["field.fieldId"]`; lỗi theo ô của thuộc tính mới ở `errors["field.<ô>"]` (`field.name`, `field.input`, `field.allowCustom`, `field.unit`, `field.options.<i>`), tên trùng 409 `name_taken` kèm `errors["field.name"]` (đổi 22/11/2026, commerio-backend#552: khoá theo đường dẫn body). `version` là version của mẫu (danh mục mặc định: của `company_group_settings`); lệch thì 409 `version_conflict`. Danh mục khác chọn lại được thuộc tính này qua `{ fieldId }` |
| POST, PUT | `/catalog/groups[/:id]` với `copyTemplateFromGroupId` | như mục 5.2 | Nhóm nguồn là nhóm nền tảng được | Chép dòng nền tảng và dòng công ty của nhóm nguồn thành dòng công ty của nhóm đích, cùng trục. Nhóm đích là nhóm nền tảng: 422 `errors.copyTemplateFromGroupId` |
| PUT, DELETE | `/catalog/spec-fields/:id` | như mục 5.5 | | Thông số nền tảng: 403 `platform_managed` |
| POST | `/catalog/spec-fields/:id/options` | `catalog.group.manage` | `{ value }` (1–60 ký tự) | 201 `{ id, value, position, scope: 'company', inUse: false }`; lựa chọn công ty đứng sau lựa chọn chuẩn. Chỉ cho thông số nền tảng `select`/`multiselect`: thông số của công ty (sửa qua `PUT` như mục 5.5) hoặc kiểu khác: 422 `errors.value`. Trùng lựa chọn có sẵn (`lower(trim)`, cả hai tầng): 409 `name_taken` |
| DELETE | `/catalog/spec-fields/:id/options/:optionId` | `catalog.group.manage` | | 204, phát `catalog.spec_option_deleted`. Lựa chọn nền tảng: 403 `platform_managed`; sản phẩm đang dùng: 409 `in_use` |
| PUT, DELETE | `/catalog/attributes/:id` | như mục 5.2 | | Thuộc tính nền tảng: 403 `platform_managed` |
| POST | `/catalog/attributes/:id/values` | `catalog.group.manage` | `{ value, code? }` (luật như V21, ≤ 20 ký tự) | 201 giá trị `{ id, value, code, scope: 'company', inUse: false }`. Chỉ cho thuộc tính nền tảng; thuộc tính của công ty sửa qua `PUT` như mục 5.2: 422 `errors.value`. Trùng giá trị có sẵn: 409 `name_taken`. Mã sinh ra trùng mã có sẵn (cả hai tầng): thêm hậu tố số |
| DELETE | `/catalog/attributes/:id/values/:valueId` | `catalog.group.manage` | | 204. Giá trị nền tảng: 403 `platform_managed`; SKU đang dùng: 409 `in_use` |

**Tạo dữ liệu công ty trùng dòng nền tảng.**
- Tên nhóm, thuộc tính, thông số của công ty trùng tên dòng nền tảng: 409 `name_taken`.
- `code` thông số trùng `code` nền tảng: 409 `code_taken`. Mã BE tự sinh thì thêm hậu tố số.
- `newValues` (mục 5.5) và giá trị trục mới ở `POST /catalog/products` trùng dòng nền tảng của cùng thông số hay thuộc tính: dùng dòng nền tảng. Không trùng thì tạo dòng công ty, kể cả khi thông số hay thuộc tính là của nền tảng.

**Cổng giữa module** (mục 11.3):
- `seedCompanyDefaults` chỉ tạo `company_product_settings`.
- Bỏ cổng `seedSpecMappings`.
- `getSpecFields` trả cả hai tầng, mỗi dòng và mỗi lựa chọn có `scope`.

**Migration** (commerio-backend, issue catalog và channel của việc này):
1. Ghi dòng nền tảng từ dữ liệu seed: 12 nhóm, 76 thông số, mẫu, trục, 4 thuộc tính chuẩn kèm giá trị, ánh xạ mặc định của adapter.
2. Mỗi công ty, khớp bản sao sang dòng nền tảng:
   - nhóm: `lower(name)`;
   - thông số: `code`;
   - lựa chọn: `lower(value)` trong cùng thông số;
   - thuộc tính: `platform_kind`, không có thì `lower(name)`;
   - giá trị: `lower(value)` trong cùng thuộc tính.
3. Chuyển mọi tham chiếu sang dòng nền tảng: sản phẩm, giá trị thông số, giá trị trục của SKU, ảnh phân loại, trục của nhóm, mẫu, khoá trong `channel.product_specs`.
4. Xoá bản sao. Dòng công ty không khớp dòng nào giữ nguyên làm dòng công ty. Gợi ý của nhóm bản sao chuyển sang `company_group_settings`.
5. Catalog ghi bảng tạm `product.tier_merge_remap(kind, old_id, new_id)`; migration channel chạy sau, đọc bảng này rồi xoá nó.

Test bất biến: công ty mới và công ty có từ trước thấy cùng 12 nhóm, cùng thư viện thông số, mẫu đủ, 4 thuộc tính chuẩn; không công ty nào còn dòng trùng `code` hay tên với dòng nền tảng.

**Việc sau MVP:** route quản trị nền tảng (`is_platform_admin`) sửa thư viện, mẫu chuẩn, ánh xạ chuẩn; ẩn dòng tuỳ chọn của mẫu chuẩn theo công ty. Riêng **biểu phí mẫu** (21.6) đã vào MVP: quản trị nền tảng sửa qua `/platform/fee-templates` (Thành chốt 22/11/2026, commerio-backend#561).

### 5.7 Danh mục chuẩn và thuộc tính biến thể theo danh mục (22/11/2026, cố vấn duyệt thay Thành)

Nguồn: `.claude/issues/luong-san-pham/du-lieu-chuan.md` (nghiên cứu 68 leaf gọi API sàn, cây category Lazada, TikTok, nhóm ngành Shopee, KiotViet, Sapo, luật nhãn) và `anh-xa-bien-the-san.md` (acn-f9). Việc #3 ở `.claude/issues/luong-san-pham/README.md`; luồng ở `29-luong-san-pham.md` bước 3.

**Dữ liệu chuẩn mới** (thay số ở mục 5.6: 12 nhóm, 76 thông số, 4 thuộc tính):
- 27 danh mục sản phẩm mặc định của hệ thống (26 sát danh mục cấp 1 của các sàn cộng "Khác"). Danh sách, thuộc tính sản phẩm bắt buộc và tuỳ chọn của từng danh mục ở `du-lieu-chuan.md` mục 2.
- 98 thuộc tính sản phẩm (76 cũ cộng 22 mới, mục 3).
- 23 thuộc tính biến thể chuẩn, mỗi cái một `platformKind`:
  - `color`, `size`, `shoe_size`, `bra_size`, `age`, `ring_size`;
  - `storage`, `version`, `screen_size`, `connector`, `length`, `battery_capacity`;
  - `voltage`, `power`, `volume`, `weight`, `flavor`, `scent`;
  - `pack`, `diaper_size`, `bed_size`, `style`, `compatible_model`.

  Có giá trị gợi ý (mục 4.1). Không có kind "Kích thước (cm)" chung: đo 11 leaf nội thất, gia dụng trên hai sàn, không sàn nào có sale prop kích thước chung (`.claude/issues/luong-san-pham/raw/sale-prop-dot3-noi-that.json`).
- Mã sale prop của từng kind là hằng `standardSalesAttributes` của adapter (mục 18.8.3), không phải dữ liệu.

**Biến thể được phép của danh mục.** Mỗi danh mục có danh sách thuộc tính biến thể **được phép** (bảng `group_allowed_attributes`, `19` mục 3.2). Trục chuẩn (`axes`, tối đa 2) là phần đầu của danh sách và là biến thể mặc định khi tạo sản phẩm.
- Danh sách dùng để **gợi ý và lọc ô chọn**, **không chặn** trong app: app là nơi lưu thật của sản phẩm. Sản phẩm dùng thuộc tính ngoài danh sách vẫn lưu được; FE cảnh báo "Thuộc tính này không thuộc danh mục <tên>". Luật của từng sàn chặn lúc đăng qua adapter (`axis_unmapped`, `missing`, mục 18).
- Thuộc tính biến thể mặc định của danh mục nền tảng chỉ dùng kind mà leaf Lazada phổ biến của danh mục có sale prop, để thuộc tính biến thể khớp thẳng sale prop chuẩn của sàn (~~vì Lazada không nhận tên tự đặt~~; sửa 24/11/2026, commerio-backend#572: Lazada nhận tên tự đặt, 18.8.3). Kind không có sale prop ở leaf Lazada phổ biến (`age`, `weight` trừ thức ăn thú cưng, `version`, `style`) chỉ có trong danh sách được phép; dùng kind đó thì thuộc tính biến thể lên Lazada bằng tên tự đặt (`__custom`).
- Hai tầng như mục 5.6: danh mục nền tảng có danh sách nền tảng; công ty thêm được thuộc tính (của mình hay của nền tảng) vào danh sách của danh mục nền tảng bằng dòng công ty, không bỏ được dòng nền tảng. Danh mục của công ty chỉ có dòng công ty.

| Method | Đường dẫn | Quyền | Vào | Ra, lỗi |
|---|---|---|---|---|
| GET | `/catalog/groups/:id/template` | như mục 5.5 | | `GroupTemplate` thêm `allowedAttributes: { attributeId, name, platformKind, scope, isAxis }[]`, xếp: trục chuẩn theo thứ tự, rồi dòng nền tảng theo `position`, rồi dòng công ty. `isAxis` đúng với thuộc tính đang là trục chuẩn |
| PUT | `/catalog/groups/:id/template` | như mục 5.5 | Thêm `allowedAttributeIds?: string[]` (bỏ trường là giữ). Danh mục nền tảng: **chỉ phần của công ty** (thứ tự mảng là thứ tự sau dòng nền tảng); id đã có trong danh sách nền tảng: 422 `errors["allowedAttributeIds.<i>"]` "Đã có trong danh sách chuẩn". Danh mục của công ty: cả danh sách; `axisAttributeIds` chưa có trong danh sách thì BE tự thêm vào đầu | Thuộc tính không có hoặc của công ty khác: 422 `errors["allowedAttributeIds.<i>"]`. Tăng `version` như mục 5.5, 5.6 |
| GET | `/catalog/attributes` | như mục 5.2 | Query `groupId?` | Có `groupId`: chỉ thuộc tính trong danh sách được phép của danh mục, theo thứ tự của `allowedAttributes`. Không có: mọi thuộc tính (như cũ, trang danh mục dùng). Danh mục có danh sách được phép rỗng (danh mục tự tạo không chép mẫu) thì trả `[]`; FE thấy rỗng thì hiện mọi thuộc tính biến thể (gọi không `groupId`), không cảnh báo "không thuộc danh mục" (22/11/2026, cố vấn chốt). `groupId` không có hoặc của công ty khác: 404 `not_found`. `platformKind` là một trong 23 kind ở trên hoặc null |
| POST, PUT | `/catalog/groups[/:id]` với `copyTemplateFromGroupId` | như mục 5.6 | | Chép thêm danh sách được phép (dòng nền tảng và dòng công ty của danh mục nguồn) thành dòng công ty của danh mục đích. FE gọi tính năng này là **"Dựa trên danh mục chuẩn"** khi tạo danh mục tự tạo, gợi ý danh mục nền tảng gần nhất. Danh mục tự tạo không chọn danh mục gốc vẫn được |

`POST /catalog/products`, ~~`PUT` trục sản phẩm~~ (chưa có route đổi trục của sản phẩm đã tạo, 24/11/2026), dòng hàng mới của đề nghị nhập (mục 16) **không** kiểm danh sách được phép.

**Gộp danh mục cũ** (migration dữ liệu, không route): bảy danh mục nền tảng cũ giữ `id` và đổi tên (vd "Điện tử" → "Phụ kiện điện thoại & máy tính", "Túi ví" → "Túi xách & vali"); bảng đầy đủ ở `du-lieu-chuan.md` mục 5. Sản phẩm, `company_group_settings`, ánh xạ channel không đổi. Không tự chuyển sản phẩm sang danh mục hẹp hơn.
- `ProductGroup` của danh mục nền tảng thêm `renamedFrom: string | null` (tên cũ) và `splitInto: { id, name }[]` (danh mục hẹp hơn tách từ danh mục cũ; rỗng là không tách).
- FE ở trang danh mục và trang sản phẩm thuộc danh mục có `splitInto` gợi ý "Danh mục <tên cũ> đã tách, chọn danh mục phù hợp hơn". Người dùng tự xác nhận rồi đổi danh mục bằng `PUT /catalog/products/:id` như hiện có.
- Danh mục của công ty trùng tên mới: migration đổi tên thêm " (riêng)" như migration mục 5.6.

## 6. Bảng giá (FE PR #31, commerio-backend#14)

> **Bỏ khỏi MVP** (`19-mo-hinh-du-lieu.md` D9; chốt 02/11/2026). Giá chuẩn là cột của SKU (mục 17), giá niêm yết theo sàn nằm ở listing (mục 18.5). Phần dưới giữ làm lịch sử, không làm; FE xoá route `/pricing`.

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
| G4 | "Đang được sử dụng" (use case cũ CP-03 ngoại lệ xoá) | Bảng chuẩn luôn đang dùng; bảng gian hàng đang dùng khi gian hàng chưa ở trạng thái `disconnected`. Khi có phân hệ Đơn hàng, cần thêm điều kiện "còn đơn đang xử lý lấy giá từ bảng này"? | Đồng ý. Điều kiện "còn đơn đang xử lý lấy giá từ bảng này" thêm ở P4 khi có phân hệ Đơn hàng |
| G5 | Biến thể chưa có giá trong bảng gian hàng | Lấy giá chuẩn; trong bảng chuẩn cũng chưa có thì đơn không lấy được giá (Đơn hàng xử lý sau) | Đồng ý |
| G6 | Lưu giá | Một lần `PUT items` là một giao dịch: lỗi một dòng thì không lưu dòng nào. Chỉ tăng `version` và ghi nhật ký khi có giá thật sự đổi; nhật ký chỉ ghi các dòng đổi | Đồng ý |
| G7 | `copyFromStandard` | Chép giá tại lúc tạo; sau đó hai bảng độc lập | Đồng ý |
| G8 | Biến thể hoặc sản phẩm bị ngừng bán | Giá vẫn giữ trong DB nhưng không hiện trên lưới và không tính vào `pricedCount`; bán lại thì giá cũ hiện lại | Đồng ý |
| G9 | Số dòng | `GET items` trả toàn bộ, ổn tới vài nghìn biến thể. Nếu công ty lớn hơn, cần phân trang phía BE và FE đổi lưới sang chế độ server | Đồng ý. Xem lại khi một công ty quá 2000 biến thể |
| G10 | Quyền mới | `pricing.pricelist.view` (CEO, Admin, Sale), `pricing.pricelist.manage` (CEO, Admin). Tạo bảng gian hàng cần thêm phân hệ Kênh bán bật và quyền xem gian hàng | Đồng ý |

## 7. Kho (FE PR #32, commerio-backend#16)

> **Thay 28/10/2026.** Phiếu nhập/xuất tay và giữ hàng theo đơn đã bỏ cùng CSDL mới (commerio-backend#129). Tồn và phiếu kho theo mục 15; giữ, xuất, hoàn theo kiện qua cổng tồn mục 11.1.

### 7.1 Hợp đồng API

| Method | Đường dẫn | Ghi chú |
|---|---|---|
| GET | `/inventory/stock?page=&pageSize=&search=&groupId=&belowMin=` | `{ items: StockLevel[], total, page, pageSize, summary: { variantCount, belowMinCount, totalValue \| null } }`. `StockLevel`: `variantId, productId, productName, sku, attributesLabel, ~~category {id, name}~~ group {id, name} (19/11/2026), onHand, reserved, available, minQty \| null, belowMin, reorderVersion, avgCost \| null, stockValue \| null`. Gồm biến thể đang bán và biến thể ngừng bán còn hàng (`onHand ≠ 0`). Sắp theo tên sản phẩm rồi SKU. `search` khớp tên sản phẩm hoặc SKU, không phân biệt hoa thường. `page` từ 1 (mặc định 1), `pageSize` 1–100 (mặc định 20); sai → 422 (#16, 18/10) |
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
| `insufficient_stock` | 422 | Ghi sổ phiếu xuất vượt số có thể bán; kèm `errors["lines.<i>.quantity"]` = "Chỉ còn X có thể bán" |
| (lỗi theo ô) | 422 | `errors.minQty`; `errors.note`; `errors["lines.<i>.variantId \| quantity \| unitCost"]` theo chỉ số dòng; `errors.lines` khi phiếu rỗng hoặc nhập hoàn toàn số 0. Thêm (#16, 18/10): `errors["lines.<i>.variantId"]` "Biến thể bị lặp" / "Biến thể không còn bán"; query sai `errors.page`, `errors.pageSize`, `errors.type`, `errors.status`, `errors.belowMin`, `errors.groupId` (tên cũ `errors.categoryId`, 19/11/2026). Lỗi kiểu/giới hạn số báo trước; giá nhập thiếu, lý do xuất, dòng trùng, biến thể không còn bán báo chung một lượt sau |

### 7.3 Ngữ nghĩa

| # | Điểm cần chốt | Đề xuất của FE | Trạng thái |
|---|---|---|---|
| K1 | Số tồn | `available = onHand − reserved`; `reserved` là tổng giữ chỗ `active` của đơn. Phiếu xuất tay chỉ lấy phần có thể bán | Đồng ý |
| K2 | Giá vốn | Bình quân gia quyền, tính lại khi ghi sổ phiếu nhập mua/lập tay. Nhập hoàn lấy giá vốn hiện tại, không đổi bình quân. Phiếu xuất ghi nhận giá vốn lúc xuất | Đồng ý |
| K3 | Ai thấy giá | Giá vốn, giá trị tồn chỉ trả về cho người có `inventory.cost.view` (~~CEO~~ CEO, Nhân viên kho: thêm 03/12/2026, Thành chốt, để kho nhập giá vốn đầu kỳ, mục 15.2), người khác nhận `null`. FE đề xuất thêm: người lập phiếu (`inventory.receipt.create`) thấy và nhập được giá nhập trên phiếu nhập lập tay, nhưng không thấy giá vốn bình quân | Đồng ý |
| K4 | Phiếu xuất tay | ERD chỉ có `receipt_kind`; FE thêm phiếu xuất lập tay (`kind: 'manual'`, bắt buộc ghi lý do) cho hàng hỏng, mất, kiểm kê lệch. Phiếu xuất theo đơn (`kind: 'order'`) do phân hệ Đơn hàng sinh, kho chỉ xem | Đồng ý: `inventory.stock_issues.kind` (`manual`, `order`), thêm `note`, `created_by` cho phiếu nhập và xuất (D28) |
| K5 | Quyền Admin | use case cũ IN-01, 02 cho Admin xem tồn và đặt ngưỡng, nên mock gán Admin `inventory.stock.view` và `inventory.reorder.manage` (trái với ghi chú cũ "Admin không có quyền kho"). Admin không lập phiếu, không thấy giá vốn | Đồng ý |
| K6 | Quyền mới | `inventory.receipt.create` (lập, ghi sổ, huỷ phiếu và nhập hoàn), `inventory.reorder.manage`, `inventory.cost.view`; `inventory.stock.view` đã có | Đồng ý |
| K7 | Ngưỡng tồn | ~~Số nguyên ≥ 0 so với số có thể bán; `belowMin = available < minQty`.~~ Thay bằng mục 15.1 và `25-vong-doi-ly-tuong.md` mục 7.5 (02/11/2026). Thông báo dưới ngưỡng (QT-16) và sinh đơn mua nháp do BE làm, FE chỉ hiện cảnh báo trên lưới | Đồng ý |
| K8 | Nhập hoàn | Mỗi đơn nhập hoàn một lần; số thực nhận từ 0 tới số đã xuất, khác số đã xuất thì bắt buộc ghi chú. Phiếu ghi sổ ngay, dòng số 0 bị bỏ. Danh sách đơn hiện là dữ liệu mock thay cho phân hệ Đơn hàng/Giao vận | Đồng ý một phần: luật nhập hoàn giữ như đề xuất, nhưng `/inventory/returns` cần đơn hàng nên BE làm ở P4 (commerio-backend#25); tới đó FE giữ mock |
| K9 | Cập nhật tồn lên sàn (QT-46) | Sau mỗi lần ghi sổ BE đẩy số có thể bán lên các gian hàng; FE chưa hiện trạng thái đồng bộ | Đồng ý |
| K10 | Ghi sổ | Một lần ghi sổ là một giao dịch, khoá dòng tồn để tránh hai phiếu xuất cùng lấy một số có thể bán. Phiếu đã ghi sổ không sửa, không huỷ; sai thì lập phiếu ngược | Đồng ý |
| K11 | `stockValue`, `totalValue` | `stockValue = round(onHand × avg_cost lưu trong DB, 2 chữ số)` về đồng (V30 rõ nghĩa: 5 × 100000.40 = 500002); `summary.totalValue` = tổng các `stockValue` đã làm tròn | Chốt 18/10 (#16 A4) |
| K12 | Ai thấy giá | `inventory.cost.view`: giá vốn, giá trị tồn, giá trên thẻ kho, giá mọi dòng phiếu. Chỉ có `inventory.receipt.create`: giá nhập trên phiếu nhập **tay** (`kind = 'manual'`). Quyền đọc từ DB mỗi request (D1): thu quyền là lần gọi sau thấy `null`. Vai trò có sẵn có quyền này: CEO, Nhân viên kho (thêm Nhân viên kho 03/12/2026, Thành chốt); Admin, Sale không có | Chốt 18/10 (#16 A1, A14) |
| K13 | Ngưỡng và sự kiện | ~~`inventory.stock_changed` mỗi lần số có thể bán đổi (ghi sổ, giữ hàng, trả giữ chỗ); xuất theo đơn không đổi có thể bán nên không phát.~~ Sửa 04/11/2026: `inventory.stock_changed` phát theo mục 11.1 (tồn thực hoặc phần tạm khoá đổi; giữ và nhả cho kiện không phát). `below_threshold` theo V31, kể cả do giữ hàng | Chốt 18/10 (#16 A9) |
| K14 | Giới hạn | Danh sách tồn lọc trong bộ nhớ (D10), ổn tới ~2000 biến thể; `stockValue` trên ~9×10^15 đồng mất chính xác ở JSON | Giới hạn đã biết (#16, 18/10) |

## 8. Danh mục quyền (I4, chốt 16/10/2026)

Mã dạng `<module>.<đối tượng>.<hành động>`. Giữ nguyên mọi mã FE đang dùng; thêm mã cho P3–P6. Quyền của phân hệ chưa bật không có hiệu lực. CEO có mọi quyền. Các quyền `platform.*` không nằm trong danh mục cấp được cho vai trò tuỳ biến.

**Bảng quyền đầy đủ ở [kiem-thu/ma-tran-quyen.md](kiem-thu/ma-tran-quyen.md)** (thay bảng cũ ngày 02/11/2026): 51 quyền (bỏ 4 quyền cổng thanh toán, chứng từ đảo ngày 13/11/2026, commerio-backend#235; thêm `platform.company.manage` ngày 17/11/2026, commerio-backend#292), 4 vai trò có sẵn CEO, Admin, Sale, Kho. Không có vai trò Mua hàng: việc nhập hàng do Kho và CEO làm (`25-vong-doi-ly-tuong.md` mục 11). Bảng cũ ở đây còn mã `purchasing.order.*`, `purchasing.supplier.manage` và nghĩa "nhặt, đóng gói theo lô" đã bỏ.

Ghi chú:
- `platform.module.manage`, `platform.audit.view`, `platform.job.manage`, `platform.company.manage` không cấp cho vai trò tuỳ biến.
- `platform.company.manage` (CEO, Admin): xem, sửa hồ sơ công ty (mục 4, M7; commerio-backend#292).
- 10 quyền thuộc phần ngoài MVP vẫn còn trong code (hộp thư, trợ lý AI, bảng giá, đơn ngoài sàn); danh sách ở `27-user-story.md` mục 8.2. FE ẩn màn của các quyền này.
- "Người có quyền tài chính" là CEO hoặc vai trò tuỳ biến được cấp `finance.*`; không có vai trò Kế toán dựng sẵn.

## 9. Bộ ví dụ SKU dùng chung (P1, chốt 16/10/2026)

Số thứ tự là bộ đếm của công ty (đổi 19/11/2026, trước đó của danh mục); quy tắc là mẫu của công ty. Sinh bằng `src/utils/sku.ts` của FE. BE viết test cho đúng các dòng này, FE giữ test tương ứng. Từ D27, `{VAL}` lấy `attribute_values.code` (mặc định bằng mã sinh từ giá trị theo bảng 9.2).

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
| V1 | Bản ghi công ty khác: use case cũ PI-02, 05, 06, 07, use case cũ CP-01..04, use case cũ IN-01, 02 ghi 403, C4 chốt 404 | Giữ 404 (C4) | Sửa đặc tả UC trong báo cáo; mock FE (`findOwned`, `ownedVariant`) đổi sang 404 |
| V2 | Sai email hoặc mật khẩu chưa có mã | 401 `invalid_credentials`, cùng một câu cho hai trường hợp | #4, FE#2 |
| V3 | Tài khoản bị khoá ở một công ty dùng chung `company_locked` | Thêm 403 `account_locked`; `company_locked` chỉ cho công ty bị khoá | #4, #7, FE#2 hiện hai thông báo khác nhau |
| V4 | Status chưa ghi | `email_taken` 409 kèm `errors["ceo.email"]`; `google_account_not_found` 401; ID token Google sai 401 `google_token_invalid`; `ai_consent_required` 422; `module_has_data` 409; `role_name_taken` 409 kèm `errors.name` | #4, #7, #8, #10 |
| V5 | Thiếu quyền và chưa chọn công ty chưa có `code` | 403 `forbidden`; 403 `company_not_selected` | #8 |
| V6 | Không tìm thấy dùng mã riêng (`role_not_found`) hay chung | Dùng chung 404 `not_found` | mock FE |
| V7 | Status thành công chưa ghi | Tạo 201 trả bản ghi; sửa 200 trả bản ghi mới; xoá 204; `POST /files/uploads` 201; đổi mật khẩu 204, kèm `Set-Cookie` refresh mới, mọi phiên refresh khác bị thu hồi (#8 PR2); access token cũ hết hiệu lực ngay (#62) | Mọi issue |
| V8 | `DELETE` thiếu `?version=` | 422 `errors.version`. Ngoại lệ (18/10, #12 B3): ngừng bán biến thể không nhận `?version=` (thao tác một chiều trên biến thể, không ghi đè dữ liệu người khác). Ngoại lệ (commerio-backend#340, chốt 18/11/2026): `PUT`, `DELETE /catalog/products/:id/attribute-value-images/:attributeValueId` (ảnh phân loại, mục 17.2) không nhận `version`, khoá dòng sản phẩm thay thế | Mọi API xoá |

### 10.2 Xác thực và tài khoản

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V9 | `login` khi mọi công ty hoặc membership đều bị khoá | `login` vẫn 200 kèm `memberships` có trạng thái; chỉ `select-company` chặn; FE hiện mờ | #4, FE#2 |
| V10 | API còn gọi được khi `password_change_required` | `/identity/me`, `/identity/change-password`, `/identity/refresh`, `/identity/logout`. | #4, #7 |
| V11 | Đăng nhập Google khi `google_sub` đã lưu khác `sub` mới | Từ chối 401 `google_account_not_found`; ~~tài khoản còn mật khẩu thư mời~~ tài khoản còn cờ phải đổi mật khẩu (V10) thì vẫn phải đổi mật khẩu. Sửa 21/10 (#7): không còn mật khẩu thư mời (I2) | #7 |
| V12 | Nhật ký đổi mật khẩu mang `company_id` nào | Để trống, như nhật ký cấp nền tảng (D4) | #4 |
| V13 | Đăng ký: giao dịch, bảng giá chuẩn | Tạo công ty, tài khoản, phân hệ, nhật ký trong một giao dịch, lỗi thì không còn gì. ~~Bảng giá chuẩn: #14 thêm hàm trong `pricing/index.ts`, luồng đăng ký gọi khi pricing đã có; migration tạo cho công ty có sẵn~~ Bỏ theo D9 (mục 6): đăng ký không tạo bảng giá, giá chuẩn là cột của SKU | #4 |
| V14 | Quy tắc mã số thuế, độ dài tên | Theo `FE/src/**/schemas.ts` | #4 |
| V15 | Mời email của tài khoản quản trị nền tảng | 422 `errors.email`. Thêm 21/10 (#7, V47): báo ở `/identity/join/verify`, sau khi qua OTP | #7 |

### 10.3 Vai trò, phân hệ, quản trị nền tảng

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V16 | Vai trò có sẵn: QT-05 ghi CEO, Admin, Sale; mục 8 có thêm Kho | 4 vai trò có sẵn: CEO, Admin, Sale, Nhân viên kho | Sửa QT-05, use case cũ PI-06 |
| V17 | Quyền Admin: QT-08 ghi không có quyền kho, mua hàng | Theo mục 8: Admin xem tồn, đặt ngưỡng, quản lý nhà cung cấp; không lập phiếu, không giá vốn, không tài chính | Sửa QT-08 |
| V18 | API quản trị nền tảng (use case cũ PI-08) chưa có trong hợp đồng | Theo mock: `GET /platform/companies`, `POST /platform/companies/:id/lock` `{ reason, version }`, `POST /platform/companies/:id/unlock` `{ version }`, `GET /platform/audit-logs`; xung đột trả 409 `version_conflict` kèm `current` (không dùng `state_conflict`) | #10, mock FE. BE làm ở commerio-backend#152 (29/10/2026), thêm `GET /platform/overview`. Khác mock: không phải quản trị nền tảng 403 có `code: forbidden`; `lockReason`, `lockedAt` là `null` khi đang mở (mock bỏ trường); lý do khoá 1–500 ký tự; khoá khi đã khoá hay mở khi đang mở cũng là 409 `version_conflict`. Cờ quản trị nền tảng (`core.accounts.is_platform_admin`) đọc mỗi request, cấp bằng `db/platform-admin.ts`. CEO trong danh sách công ty là người đăng ký (dòng nhật ký `create core.companies`); nhật ký nền tảng đọc từ `core.audit_logs` (`company.registered` · `company.locked` kèm `reason` · `company.unlocked` · `company.tax_code_released` kèm `reason`, thêm 20/11/2026, #459, mục 2.1); dòng `update` khác trên `core.companies` không hiện |
| V19 | Bật/tắt phân hệ không gửi `version` | Ngoại lệ của C3: dùng `module_state_changed` như M2. Body `{ enabled, aiConsent? }`; trả `{ module, enabledModules }` | #10 |
| V20 | use case cũ PI-08 bước 6 (công ty bị khoá vẫn nhận thanh toán, đơn; dừng đẩy sàn) | Kiểm ở issue của P3, P4 (#21, #23), không ở #10 | — |

### 10.4 Sản phẩm, bảng giá

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V21 | D27 `attribute_values.code` chưa có trong API | `values: [{ id?, value, code? }]`; bỏ trống thì sinh từ `value` (bảng 9.2); trùng `code` trong một thuộc tính thì 422 `errors["values.<i>.code"]`; SKU dùng `code` | #12, FE#5, `sku.ts` |
| V22 | use case cũ CP-04 lọc theo kênh, xem giá chuẩn | Lọc theo gian hàng làm ở P3 (#19). Chi tiết sản phẩm: mỗi biến thể có `standardPrice`; đọc thẳng từ cột giá chuẩn của SKU (mục 17; module con `pricing` bỏ theo D9, mục 6) | #19 |
| V23 | Thêm biến thể thiếu hoặc thừa thuộc tính | 422 `errors.attributeValueIds` | #12 |
| V24 | Giới hạn độ dài và tên trùng chỉ có trong mock | Nhận các giới hạn trong mock làm hợp đồng; tên trùng trong công ty trả 409 `name_taken` kèm `errors.name` | #12, #14, #16 |
| V25 | Xoá ~~danh mục~~ nhóm hàng chỉ còn sản phẩm đã lưu trữ | Vẫn `in_use`; ~~vì SKU đã cấp theo danh mục~~ chuyển sản phẩm sang nhóm khác bằng `move-products` rồi xoá (đổi 19/11/2026) | #12 |
| V26 | Ảnh lớn hơn khai báo khi PUT lên `uploadUrl` | Cỡ đã ký vào URL PUT nên kho từ chối tệp khác cỡ đã khai. Lúc gắn vào sản phẩm BE hỏi kho cỡ thật; khác cỡ đã khai thì không ghi nhận đã tải xong, trả 422 `errors.images` "Có ảnh chưa tải xong hoặc không thuộc công ty". Ảnh tối đa 1 MB | #14, commerio-backend#303 |
| V27 | Một `version` cho cả bảng giá (đổi tên làm người sửa lưới bị 409) | Chủ ý, giữ | — |
| V28 | "Theo kênh" và "theo gian hàng" | Báo cáo dùng "theo gian hàng" | Sửa use case cũ CP-03, QT-12 |

### 10.5 Kho

| # | Điểm | Đã chốt | Kéo theo |
|---|---|---|---|
| V29 | Làm tròn giá vốn | DB `numeric(18,2)` làm tròn nửa lên; API trả số nguyên đồng | #16 |
| V30 | `stockValue` | `onHand × avgCost`, làm tròn đồng | #16 |
| V31 | Sự kiện dưới ngưỡng | ~~`inventory.stock_changed` mỗi lần ghi sổ đổi `available`; `inventory.below_threshold` phát một lần khi xuống dưới ngưỡng (`alert_active` bật), lên lại ≥ ngưỡng thì reset; đặt ngưỡng khi đã dưới ngưỡng thì phát ngay~~ Sửa 05/11/2026: `inventory.below_threshold` phát một lần khi vừa chạm ngưỡng theo điều kiện `belowMin` ở mục 15.1 (`alert_active` bật); lên lại **trên** ngưỡng, bỏ ngưỡng, SKU ngừng bán hoặc lưu trữ thì tắt (`25-vong-doi-ly-tuong.md` mục 7.5); đặt ngưỡng khi đã ở dưới thì phát ngay. Xét lại mỗi khi một số trong điều kiện đổi: ghi sổ tồn, giữ và nhả cho kiện, đặt ngưỡng, đang về đổi, trạng thái kinh doanh của SKU đổi. Khi nào phát `stock_changed` theo mục 11.1 | #16, #38; commerio-backend#255 |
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
| V41 | Đặc tả UC còn câu cũ | Sửa: use case cũ PI-04 bỏ nhánh quên mật khẩu (A7); use case cũ PI-03 lưu token theo A1, Google theo A6; use case cũ PI-02 bỏ chữ "Gateway"; use case cũ CP-02 SKU thuộc biến thể; 403 thành 404 (V1) | Báo cáo |
| V42 | #4, FE#2 làm cả use case cũ PI-04 nhưng tiêu đề không ghi | Thêm use case cũ PI-04 vào tiêu đề | Đã sửa |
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
| D9 | Ảnh, xoá sản phẩm, SKU trùng | Gửi ảnh trước khi #14 xong: 422. `product_has_active_orders` N/A tới khi #24 xong. ~~Hai danh mục sinh trùng SKU~~ SKU sinh ra trùng SKU đã có (đổi mẫu, dữ liệu cũ; 19/11/2026): nhảy số kế tiếp. `renderSku` theo đúng hành vi FE | #12 |
| D10 | Danh sách tồn, nhập hoàn | Gọi `catalog.getVariants` qua `index.ts`, lọc và phân trang trong bộ nhớ. Phiếu nhập hàng hoàn thuộc #16. Đơn mua nháp khi dưới ngưỡng để #35 | #16 |
| D11 | Xác thực SSE | Bearer qua `fetch` (không dùng `EventSource`); stream đóng khi token hết hạn, FE nối lại bằng token mới. Sự kiện → quyền: đơn `sales.order.view`; kiện `sales.order.view` hoặc `fulfillment.order.process`; yêu cầu trả `sales.return.view`; gian hàng, listing `channel.shop.view`; tồn `inventory.stock.view`; đề nghị nhập `purchasing.request.approve` (19/11/2026, commerio-backend#216). Không lưu lịch sử thông báo | #33, FE#15 |
| D12 | Staging | ~~`deploy/staging/compose.yaml` (api, worker, realtime, Redis, Kafka, Caddy); chạy local trước; deploy SSH chờ VPS~~ Đổi 20/10 (commerio-backend#82, FE#50): chạy trên Kubernetes (bản phân phối k3s) ở VPS, `deploy/k8s/overlays/vps`; bỏ compose của staging. FE là image riêng (`ghcr.io/da-ec-system/commerio-fe`), Deployment `fe`. FE và `/api` chung domain qua Caddy, không bật CORS (V38); `trust proxy`. DB staging Supabase; image build amd64 + arm64 đẩy GHCR. Merge vào `develop` thì CI SSH vào tài khoản `ci-deploy` chỉ gửi tag `sha-…`, VPS chạy `kubectl set image` bằng ServiceAccount chỉ có quyền đổi image; bí mật của app nằm trên VPS, CI không gửi. Seed chỉ dữ liệu P1 | #37 |
| D13 | Kubernetes, giám sát | Kustomize, thử trên Kubernetes của Docker Desktop, lên VPS dùng k3s. Prometheus + Grafana có dashboard. Migration chạy từ runner CI (V36), sửa `deploy/CLAUDE.md` | #36 |
| D14 | Schema chung, lỗi ERD tài chính | PR chuẩn bị tạo toàn bộ schema còn lại theo ERD (sales, fulfillment, channel, payment, finance, report…). `sales_invoices` bỏ unique `order_id`; `payment_vouchers` cho số âm; `payment_code` unique toàn hệ thống. #17, #24 bỏ phần schema | PR chuẩn bị, #17, #24 |
| D15 | Hàm ranh giới tiền của đơn | ~~trong module sales~~ Đổi 18/10 (A8 PR chuẩn bị): trạng thái tiền nằm ở `payment.order_payments` theo ERD, nên Thành viết ở **payment**: `initOrderPayment`, `cancelActiveLink`, `markRefundPending`, `markCodNotCollected`, `markDelivered` (fulfillment #25 gọi) và `markPaid`… (chỉ finance gọi). Sales chỉ export `getOrderForPayment`. Sales không gọi payment; link/QR do FE gọi API payment. Chiều gọi một chiều: fulfillment → finance → payment → sales; pricing → catalog; staff → access | #23, #27, #24, #25 |
| D16 | Webhook và công ty | Tìm `payment_code` toàn hệ thống bằng role chủ bảng, kiểm chữ ký bằng khoá cổng của đúng công ty, ghi dưới `withCompany`. SePay: URL webhook riêng mỗi công ty. Local dùng tunnel `cloudflared` | #27 |
| D17 | Link/QR không chờ #24 | Test trên đơn tạo bằng helper (repository của sales) | #23 |
| D18 | Báo cáo CEO | Tổng quan, lãi theo gian hàng (V28), chuỗi theo ngày, CSV. Cần `report.dashboard.view`; giá vốn, lãi cần thêm `inventory.cost.view`. ~~Cần thêm `finance.invoice.view`; bảng dựng sẵn, sự kiện chỉ là tín hiệu tính lại từ hàm tổng hợp của module nguồn~~ Đổi 20/11/2026 (commerio-backend#333): bỏ `finance.invoice.view` để Admin xem doanh thu; số đọc thẳng từ sổ tiền mỗi lần gọi, không bảng dựng sẵn (mục 21.5) | #29, #333 |
| D19 | Đối soát sàn | Dòng khớp khi tìm được đơn, doanh thu sàn = `orders.total`, và `doanh thu − phí − vận chuyển ± điều chỉnh = tiền về`. Phiếu thu theo dòng khi bảng kê PAID, dòng âm không sinh phiếu. API tài chính của sàn giả lập do #30 thêm | #30 |
| D20 | API thanh toán, tài chính cho FE | Viết thành mục 12 trước khi code P4 | Khoa FE#9, FE#12 |

### 10.9 Quyết định khi thiết kế #7: mời bằng link (đề xuất 21/10/2026)

Nguồn: spec `commerio-backend/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md` mục 3 (Q13–Q19). Khang đề xuất, **chờ Thành chốt**. Hợp đồng đầy đủ ở mục 3.1.

| # | Điểm | Đề xuất | Kéo theo |
|---|---|---|---|
| V46 | Link gắn với email lúc nào | Lúc `verify` (OTP đúng), không phải lúc xin mã. Gõ sai email lần đầu không làm hỏng link; muốn chiếm link phải sở hữu email thật | #7, FE#3 |
| V47 | Báo `already_member`, email quản trị nền tảng ở bước nào | Ở `verify`, sau OTP. `/join/otp` trả 202 như nhau nên không dò được email nào có tài khoản | #7, FE#3 |
| V48 | Mã lỗi cho OTP | Không thêm mã: sai, hết hạn, hết lượt 422 `errors.code`; vượt giới hạn 429 `too_many_requests`. FE hiện thông điệp trong `errors.code` | #7, FE#3 |
| V49 | Sai mật khẩu khi tham gia bằng tài khoản đã có | 422 `errors.password` (như `change-password`), không 401, để interceptor của FE không gọi `refresh` | #7, FE#3 |
| V50 | `registrationToken` hết hạn | 410 `registration_expired`, tách khỏi link hết hạn (`invitation_invalid`); FE đưa về bước nhập OTP | #7, FE#3 |
| V52 | Nhật ký liên kết Google lần đầu | `action: update`, `entityType` tài khoản, `after: { googleLinked: true }`, không có `company_id` (như V12). Enum `action` chỉ có `create`, `update`, `delete` (M5) | #7 |

## 11. Hợp đồng giữa module (đề xuất 18/10/2026, chốt với Khang)

> **Sửa 28/10/2026.** Module gọi nhau theo **module lớn** (`docs/17` mục 2): khác module lớn thì import `src/modules/<lớn>/index.ts`, cùng module lớn thì import `index.ts` của module con. Cột "Module cung cấp" dưới đây đọc là module con thuộc module lớn: `access`, `platform` thuộc `core`; `catalog`, `inventory` thuộc `product`; `sales` thuộc `order`; `payment`, `finance` thuộc `finance`; `channel` thuộc `channel`; `report` thuộc `insight`. Các hàm giữ hàng, xuất kho theo đơn của `inventory` (`reserve`, `release`, `issueForOrder`, `receiveReturn`) **bỏ**: giữ hàng, bàn giao, hoàn đi theo kiện (mục 19) và phiếu kiểm hàng hoàn (mục 15). Hàm thay thế: mục 11.1.

Module gọi nhau qua hàm export ở `src/modules/<tên>/index.ts` (luật ranh giới, `backend/CLAUDE.md`). Chốt chữ ký ở đây **trước khi** bên gọi bắt đầu code, để hai người làm song song: bên cung cấp export đúng chữ ký (có thể là bản tạm ném lỗi `not_implemented`), bên gọi code và test theo đó. Đổi chữ ký sau khi chốt thì sửa mục này trong cùng PR.

Mọi hàm ghi nhận `tx` của giao dịch hiện tại qua `inTransaction()` (`AsyncLocalStorage`), không truyền tham số. Hàm của luồng trong công ty chạy dưới role `commerio_app` với `app.company_id` đã đặt.

| Module cung cấp | Hàm (đề xuất) | Ai gọi | Issue cung cấp | Trạng thái |
|---|---|---|---|---|
| shared/auth, access | `authorize(permission)` (middleware) · `withCompany(companyId, fn)` (đặt role và `app.company_id` cho giao dịch) | mọi module, worker (#38) | #8 PR1 | đề xuất |
| platform | `publishEvent({ type, aggregateId, payload })` ghi outbox trong giao dịch hiện tại · `registerConsumer(type, handler, { consumer, scope? })` chống trùng theo (`consumer`, `event_id`); `scope: 'instance'` cho consumer chạy ở mọi bản sao (realtime #33), mặc định `'shared'` | #16, #21, #25, #27, #29, #33 | #38 | đã làm (#38, PR #47) |
| catalog | ~~`getVariants(ids)`~~ `getVariants(ids?, { productIds? })` (lọc theo id biến thể, hoặc theo sản phẩm cha với `productIds`; commerio-backend#400, chốt 18/11/2026) → mã sản phẩm cha (`productCode`, commerio-backend#400), tên, SKU, danh mục, thuộc tính, ảnh phân loại (`image`, suy từ giá trị của SKU ở thuộc tính gắn ảnh, mục 17.2; commerio-backend#340), xuất xứ và thương hiệu của sản phẩm cha (`originCountry`, `brand`, mục 17.2; commerio-backend#340) | inventory, sales, channel | #12 PR2 | đề xuất |
| inventory | ~~`reserve(orderId, lines)` · `release(orderId)` · `issueForOrder(orderId, opts?: { actorId })` · `receiveReturn(orderId, lines, opts?: { note, actorId })`. Gọi lại an toàn: `issueForOrder` lần hai trả phiếu cũ; `receiveReturn` lần hai 409. Lỗi riêng cho bên gọi: `not_reserved` (xuất kho đơn chưa giữ hàng), `not_issued` (nhập hoàn đơn chưa xuất)~~ | sales (#24), fulfillment (#25), channel (#21) | #16 | bỏ 02/11/2026: thiết kế cũ (đơn 9 trạng thái, phiếu nhập/xuất, cổng thanh toán, hoá đơn). Thay bằng mục 11.1, 11.2; báo cáo tính từ sổ thu chi mục 21.1 |
| sales | ~~`getOrderForPayment(orderId, opts?: { lock?: 'share' })` → tổng tiền, phương thức, trạng thái, khách. `lock: 'share'` khoá dòng đơn (`FOR SHARE`) khi tạo mã; tham số tuỳ chọn, bên gọi cũ không đổi (#23, 18/10)~~ | payment | Thành viết khung ở PR chuẩn bị; #24 giữ | bỏ 02/11/2026: thiết kế cũ (đơn 9 trạng thái, phiếu nhập/xuất, cổng thanh toán, hoá đơn). Thay bằng mục 11.1, 11.2; báo cáo tính từ sổ thu chi mục 21.1 |
| payment | ~~`initOrderPayment`, `cancelActiveLink`, `markRefundPending`, `markCodNotCollected`, `markDelivered` (fulfillment gọi) · `markPaid`, `markCodCollected`, `markRefunded`… (chỉ finance gọi) · `getOrderPayments`. Không export `createPaymentLink`: FE gọi `POST /payment/orders/:orderId/links`. Cho #25: huỷ đơn thì đổi `sales.orders` trước, gọi `cancelActiveLink` sau, cùng giao dịch (cùng thứ tự khoá với tạo mã, ngược lại PostgreSQL báo deadlock) (#23, 18/10)~~ | fulfillment (#25), finance (#27) | #23, #27 (Thành) | bỏ 02/11/2026: thiết kế cũ (đơn 9 trạng thái, phiếu nhập/xuất, cổng thanh toán, hoá đơn). Thay bằng mục 11.1, 11.2; báo cáo tính từ sổ thu chi mục 21.1 |
| finance | ~~`issueInvoiceForOrder(orderId)` (gọi trong cùng giao dịch xuất kho; đơn không có dòng hàng → `AppError` 409 `order_has_no_lines`, không lập hoá đơn, #63 B16) · `recordCodCollected(orderId, amount)`~~ | fulfillment (#25) | #27 | bỏ 02/11/2026: thiết kế cũ (đơn 9 trạng thái, phiếu nhập/xuất, cổng thanh toán, hoá đơn). Thay bằng mục 11.1, 11.2; báo cáo tính từ sổ thu chi mục 21.1 |
| finance, inventory, payment, sales | ~~`getDailyFinanceTotals({from,to})`, `getOrderCogs(ids)`, `getDailyPaymentFees({from,to})`, `getOrderChannels(ids)`; gọi trong `withCompany`~~ | report | #29 | bỏ 02/11/2026: thiết kế cũ (đơn 9 trạng thái, phiếu nhập/xuất, cổng thanh toán, hoá đơn). Thay bằng mục 11.1, 11.2; báo cáo tính từ sổ thu chi mục 21.1 |
| channel | `getShops(ids)` → `{ id, shopName, platform }` | report (#29), đối soát (#30) | #29 (A6) | đã làm, báo Khang |
| inventory (trong `product`) | `receiveGoods(receiptId, lines: { lineId, variantId, accepted, defective, unitCost }[], actorId)`: đạt vào tồn thực theo giá nhập, lỗi vào chờ xử lý · `stockOf(variantIds)` → tồn thực, đang giữ, giữ lại chờ duyệt phiếu, số có thể bán, chờ xử lý, giá vốn · `nextDocNumber(docType)` → số kế tiếp của loại chứng từ trong công ty (bên gọi ghép tiền tố) | purchasing (#108, #109) | #111 | đã làm (#108, #111) |

### 11.1 Cổng tồn theo kiện (chốt chữ ký 29/10/2026, thêm `forced` cho `ship` 06/11/2026, thân ở commerio-backend#206)

`inventory` cung cấp, `fulfillment` (#106) và yêu cầu trả (#107) gọi. #111 đã export đủ chữ ký: `availableOf` có thân từ #111; năm hàm còn lại có thân từ commerio-backend#206 (PR #266). Hàng đang giữ nằm ở `"order".package_lines.reserved_qty`, `inventory` (lớp 2) không đọc được `order` (lớp 3), nên mọi hàm nhận dòng `{ variantId, quantity }[]`; riêng `ship` mỗi dòng có thêm `packageLineId` (id dòng kiện) để chống gọi lặp. Gọi trong giao dịch của bên gọi.

| Hàm | Việc | Ghi chú |
|---|---|---|
| `reserve(packageId, lines)` → `{ reserved: boolean }` | Giữ hàng cho một kiện | Nguyên kiện: đủ hết thì giữ, thiếu một dòng thì không giữ gì (`reserved: false`, kiện vào Thiếu hàng). Chống lặp ở `fulfillment`: khoá kiện, đổi `reserved_qty` có điều kiện trong cùng giao dịch; `inventory` cộng trừ đúng số được truyền |
| `release(packageId, lines)` | Trả phần đang giữ | Huỷ kiện, dỡ kiện về kệ, đơn huỷ. Chống lặp ở `fulfillment`: khoá kiện, đổi `reserved_qty` có điều kiện trong cùng giao dịch; `inventory` cộng trừ đúng số được truyền |
| `ship(packageId, lines: { variantId, quantity, packageLineId }[], { actorId, forced? })` → phiếu `shipment` `{ documentId, number }` | Bàn giao: trừ tồn thực đúng một lần | `actorId` trống khi sàn báo bàn giao. `forced: true` là bàn giao bắt buộc (`25` §8.4 quy tắc 3): trừ đủ tồn thực, không trừ đang giữ, được vỡ bất biến, bật Tồn âm. `fulfillment` gọi đúng một lần theo `stock_deducted`; trong lượt bàn giao chưa đảo, gọi lại đúng tập `packageLineId` của một phiếu thì `inventory` trả phiếu cũ, lẫn dòng kiện đã trừ với dòng mới thì lỗi; dòng ghép SKU sau trừ bằng một lần `ship` riêng (phiếu mới, kể cả khi trùng SKU, số với lần trước). Nghĩa vụ bên gọi: truyền `forced: true` khi và chỉ khi có dòng kiện `reserved_qty < quantity`; `ship` thường chỉ kiểm tổng đang giữ của SKU, không biết kiện nào giữ, nên gọi `ship` thường cho kiện chưa giữ sẽ lấy mất phần giữ của kiện khác. Giá vốn dòng kiện: đọc `stockOf(...).avgCost` sau `ship` trong cùng giao dịch |
| `reverseShipment(packageId, lines, { actorId, reason })` → phiếu `shipment_reversal` `{ documentId, number }` | Huỷ bàn giao nhầm (CEO duyệt ở #106) | Đảo lượt bàn giao gần nhất chưa đảo; mỗi SKU không quá số đã xuất trong lượt; cộng lại tồn thực và đang giữ, kể cả khi lượt đó là bàn giao bắt buộc, nên `fulfillment` đặt lại `reserved_qty = quantity`, `stock_deducted = false` cho dòng được đảo. Một lần đảo đóng cả lượt: SKU không có trong `lines` không đảo được nữa, nên `fulfillment` truyền đủ mọi dòng của lượt |
| `receiveBack(source: { type: 'package' \| 'return_request' \| 'unmatched_parcel', id }, lines: { variantId, expected, scanned }[], meta?)` → phiếu `return_inspection` `{ documentId, number }` | Kiện hoàn, hàng trả, kiện trả không khớp yêu cầu nào về kho | Đổi 11/11/2026. **Bên gọi** (route kiện của fulfillment, route trả hàng) gộp dòng nguồn với số quét từ `lines` của route rồi mới gọi: món nguồn vắng trong `lines` thì `scanned = 0`; `variantId` ngoài nguồn thì `expected = 0`. Kho không đọc dòng kiện hay dòng yêu cầu trả, chỉ ghi: chờ xử lý tăng ngay trong lời gọi theo `scanned` (thẻ kho ngăn `quarantine`, nguồn là phiếu vừa sinh); tồn thực chưa đổi tới khi phiếu kiểm hàng hoàn ghi sổ (mục 15.3). Nguồn `'unmatched_parcel'` là kiện trả không khớp yêu cầu nào (mục 20): mọi dòng `expected = scanned` (đổi 11/11/2026): kiện lạ không có số dự kiến để so, phiếu không có phần thiếu nên không đòi người duyệt khác, kho ghi sổ được ngay; gắn kiện vào yêu cầu thì đặt lại `expected` theo dòng yêu cầu (`fromUnmatchedParcelId` bên dưới). Gọi lại cùng nguồn trả phiếu cũ, không cộng lần nữa. `meta` tuỳ chọn (thêm ở commerio-backend#208, tương thích chữ ký cũ): `{ actorId?, number?, orderId?, shopId?, unitCosts?: Record<variantId, string \| null>, note?, fromUnmatchedParcelId? }`: `actorId` là người quét (thêm 11/11/2026; ghi vào thẻ kho và phiếu, dùng cho luật người duyệt khác người quét ở mục 15.3; route mới luôn truyền); mã chứng từ nguồn để hiện, đơn và gian hàng cho `inventory.return_inspected`, giá vốn của dòng kiện gốc (mục 11.2); `fromUnmatchedParcelId` dùng khi gắn kiện không khớp vào yêu cầu (mục 20): kho chuyển phiếu sẵn có của kiện sang nguồn là yêu cầu, đặt lại `expected` theo `lines`, không đổi chờ xử lý |
| `availableOf(variantIds)` → `Map<variantId, number>` | Số có thể bán `max(0, tồn thực − đang giữ − tạm khoá)` | Cho cập nhật tồn lên sàn và phân hàng cho kiện. Có mọi biến thể của công ty trong `variantIds` (chưa có tồn thì 0); id của công ty khác, không tồn tại hoặc không phải uuid thì không có trong Map. Đã làm (#111) |

Chiều ngược: `inventory` phát `inventory.stock_changed { variantId, onHand, reserved, available }` mỗi lần **tồn thực hoặc phần tạm khoá** của SKU đổi: ghi sổ phiếu, giữ lại hoặc nhả phần chờ duyệt phiếu (một sự kiện cho mỗi SKU trong mỗi lần ghi; chỉ đổi chờ xử lý thì không phát). Giữ và nhả cho kiện (`reserve`, `release`) **không phát**: số đang giữ do `fulfillment` ghi nên `fulfillment` tự biết (chốt 04/11/2026, thay câu cũ ở K13 mục 7). Payload là số tuyệt đối sau khi ghi, nên bên nghe đọc lại `availableOf` khi nhận, không cộng dồn theo payload; `fulfillment` nghe, tự quyết kiện nào mất phần giữ hay được giữ (25 §7.4), rồi gọi `reserve`/`release`. Xong mỗi lượt phân hàng (do `stock_changed`, kiện mới, kiện huỷ hoặc dỡ về kệ), `fulfillment` phát `fulfillment.allocation_done { variantIds }`, kể cả khi lượt không giữ hay lấy lại kiện nào, để số có thể bán giảm cũng được đẩy ngay; kiện mới giữ được hàng thì phát cho SKU của kiện (thêm 09/11/2026, commerio-backend#199 phần b); `channel` đẩy tồn lên sàn khi nhận sự kiện này, **không nghe thẳng `stock_changed`**, để số đẩy lên đã trừ phần vừa giữ cho kiện (chia hàng trước, đẩy sàn sau; Thành chốt 03/11/2026). Phiếu kiểm kê đầu kỳ ghi sổ (`inventory.stocktake_posted` nguồn `shop_setup`) thì channel, trong giao dịch thoát chờ kiểm kê, gọi `settleOpeningStocktake` của fulfillment (mục 11.3; đổi 09/11/2026, thay cho "fulfillment nghe `stocktake_posted`": hai consumer độc lập để hở khoảng kiện hoãn trừ không được bù). Hàm này bù kiện hoãn trừ, phân hàng cho mọi kiện chưa bàn giao rồi **luôn** phát `allocation_done` có `cause: { type: 'stocktake', documentId }`, kể cả khi không có kiện nào cần phân (`variantIds` rỗng); `channel` thoát chờ phân hàng khi nhận sự kiện có `cause` trùng phiếu (mục 18.6.11; Thành chốt 09/11/2026). Giữ lại chờ duyệt phiếu và chuyển chờ xử lý xảy ra bên trong `inventory` khi phiếu kho chuyển trạng thái, không nằm trong cổng.

### 11.2 Sự kiện vòng đời (đề xuất 28/10/2026, commerio-backend#101; Bình xác nhận phần finance nghe 29/10/2026)

Tên theo `<module phát>.<việc>` (`core/platform/domain/events.ts`). Thêm type vào `events.ts` khi issue phát làm. Tiền là chuỗi thập phân, ngày giờ ISO.

| Sự kiện | Ai phát (issue) | Payload | Ai nghe |
|---|---|---|---|
| `inventory.stock_changed` | inventory (#111) | đã có | fulfillment phân hàng cho kiện (#106). Channel không nghe (mục 11.1) |
| `fulfillment.allocation_done` | fulfillment (commerio-backend#199; phần phiếu đầu kỳ ở #199 phần b), sau mỗi lượt phân hàng. Sau lượt phân hàng do phiếu kiểm kê đầu kỳ ghi sổ thì **luôn** phát một lần, kể cả khi không có kiện nào cần phân (`variantIds` rỗng) | `{ variantIds: string[], cause?: { type: 'stocktake', documentId } }` (thêm `cause` 09/11/2026: chỉ có ở lượt phân hàng do `inventory.stocktake_posted` nguồn `shop_setup`, `documentId` là id phiếu; các lượt khác không có trường này) | channel đọc `availableOf` rồi đẩy tồn lên sàn (Lazada, TikTok). Có `cause` trùng phiếu đầu kỳ của một gian hàng đang chờ phân hàng thì gian hàng thoát chờ, bật đẩy tồn (mục 18.6.11) |
| `purchasing.request_submitted` | purchasing (#108, đã làm 29/10/2026; thay `purchasing.order_submitted`) | `{ requestId, number }` | thông báo người có `purchasing.request.approve` |
| `purchasing.goods_receipt_posted` | purchasing (#109) | `{ receiptId, requestId, supplierId, postedAt, replacement, lines: { variantId, accepted, defective, unitPrice }[] }` (`unitPrice`: giá dòng đề nghị; `replacement`: phiếu của đề nghị bù hàng) | báo cáo; finance sổ thu chi: dòng thực tế `supplier_payment` = −Σ (`accepted` + `defective`) × `unitPrice`, làm tròn trên tổng phiếu, ngày ghi sổ, chờ khớp ngân hàng; `replacement` không sinh dòng vì NCC bù hàng thay hoàn tiền (`25-vong-doi-ly-tuong.md` mục 4.2, 4.3, 10.1; thêm 17/11/2026, commerio-backend#357) |
| `fulfillment.package_shipped` | fulfillment (commerio-backend#199) | `{ packageId, orderId, lines: { variantId, quantity, unitCost }[] }` | báo cáo |
| `fulfillment.package_delivered` | fulfillment (commerio-backend#199 phần c), một lần mỗi kiện khi kiện vào `delivered` (chặn bằng `packages.delivery_posted_at`); kiện hoãn trừ (gian hàng chờ kiểm kê) phát sau khi phiếu đầu kỳ ghi sổ | `{ packageId, orderId, shopId, deliveredAt, lines: { variantId: string \| null, quantity, unitPrice, unitCost: string \| null }[], platformSubsidy, shippingIncome, shippingCost }` (`variantId` null được từ 10/11/2026: dòng chưa ghép SKU) | finance sổ thu chi (#116) |
| `fulfillment.package_delivery_failed` | fulfillment (commerio-backend#199 phần c), mỗi lần kiện đổi sang `delivery_failed` (sàn báo lại cùng trạng thái không phát) | `{ packageId, orderId, reason }`: `reason` lấy từ hành trình của sàn khi có (Lazada `/logistic/order/trace`, mô tả của mốc giao không thành muộn nhất), không thì "Sàn báo giao không thành công" | thông báo |
| `fulfillment.package_returned` | fulfillment (commerio-backend#199 phần c), khi kho quét nhận hàng hoàn (`receive-return`, mục 19.2). Sàn báo hoàn xong không phát (kiện ở `returning` chờ quét); kiện lần đầu thấy đã hoàn về của đơn đặt trước mốc bắt đầu lấy đơn vào thẳng `returned`, không phát (kiểm kê đầu kỳ đã đếm hàng đó) | `{ packageId, orderId, shopId, returnedAt }` | finance sổ thu chi (#116) |
| `fulfillment.package_lost` | fulfillment (commerio-backend#238), mỗi lần kiện sang `lost`: người xác nhận (`confirm-lost`) hoặc sàn báo. Kiện lần đầu thấy đã `lost` của đơn đặt trước mốc bắt đầu lấy đơn không phát | `{ packageId, orderId, claimCode }` (`claimCode` null khi sàn báo mà kho chưa báo trước) | thông báo |
| `sales.order_cancelled` | sales (#105) | `{ orderId, by: 'shop' \| 'marketplace' }` | finance trạng thái thanh toán của đơn (#117; phân biệt đơn huỷ ở commerio-backend#247). Sổ thu chi không nghe (đổi 12/11/2026, commerio-backend#308): đơn huỷ khi chưa kiện nào bàn giao không phát sinh khoản nào, phạt huỷ chỉ có từ quyết toán (`25-vong-doi-ly-tuong.md` mục 10.1) |
| `sales.return_refunded` | sales (#107) | `{ returnRequestId, orderId, shopId, refundAmount, refundedAt }` | finance sổ thu chi (#116); đọc dòng trả qua cổng `returnLinesOf` để chặn hoàn tiền ở mức doanh thu đã ghi, vượt thì gọi `flagReturnForReview` (mục 11.3; 17/11/2026, commerio-backend#355) |
| `inventory.return_inspected` | inventory (#112), chỉ phiếu kiểm hàng hoàn có nguồn `return_request`: lúc phiếu ghi sổ, hoặc lúc gắn kiện trả không khớp có phiếu đã ghi sổ vào yêu cầu (commerio-backend#202) | `{ inspectionId, orderId, shopId, inspectedAt, lines: { variantId, resellable, unitCost: string \| null }[] }` | finance sổ thu chi (#116); yêu cầu trả đóng yêu cầu (#107) |
| `purchasing.supplier_return_refunded` | purchasing (#113) | `{ supplierReturnId, supplierId, refundAmount, recordedAt }` | finance sổ thu chi: dòng `supplier_refund` chờ khớp ngân hàng (`25-vong-doi-ly-tuong.md` mục 10.1, US-NH-14) |
| `finance.fee_config_activated` | finance (#118) | `{ configVersionId, kind, shopId, effectiveFrom, supersededId }` | channel tính lại giá (commerio-backend#225; `kind` fee, tax_regime, tax_rules, min_margin; bỏ qua `mismatch_threshold`, `account_map`) |
| `inventory.stocktake_posted` | inventory (#112; phiếu đầu kỳ của gian hàng ở K4), thêm 04/11/2026 | `{ documentId, number, source: { type: 'shop_setup', shopId } \| null, postedAt, countedAt, lines: { variantId, countedQty, delta }[] }` (thêm `countedAt` 06/11/2026: thời điểm đếm, khác `postedAt` là lúc ghi sổ) | channel (~~#169~~ commerio-backend#198 phần 2): phiếu nguồn `shop_setup` ghi sổ thì đặt lại `orderCutoffAt` = `countedAt`, bỏ chế độ chờ kiểm kê, ~~bật đẩy tồn~~ sang chờ phân hàng; bật đẩy tồn khi nhận `fulfillment.allocation_done` có `cause.documentId` trùng phiếu (đổi 09/11/2026, mục 18.6.2, 18.6.11). fulfillment không nghe phiếu nguồn `shop_setup`: channel gọi `settleOpeningStocktake` (mục 11.3) trong giao dịch thoát chờ, hàm này bù kiện hoãn trừ, phân hàng cho mọi kiện chưa bàn giao rồi phát `allocation_done` có `cause` (commerio-backend#199 phần b; đổi 09/11/2026). fulfillment nghe phiếu không nguồn (kiểm kê thường, commerio-backend#208; thêm 11/11/2026): một lượt phân hàng cho SKU của phiếu, không gắn `cause`; lấy lại hết kiện `reserved` mà tồn thực vẫn nhỏ hơn đang giữ thì kiện đã đóng đang giữ SKU đó bật Cần xử lý (dỡ kiện về kệ; `25` mục 7.4; chưa có khung việc commerio-backend#209) |
| `catalog.variant_status_changed` | catalog (#110), thêm 04/11/2026 | `{ variantId, productId, from, to, changedAt }` | channel ẩn, hiện listing theo trạng thái SKU (`25` mục 6.4). Product ở lớp dưới channel nên không gọi thẳng được. inventory xét lại cảnh báo dưới ngưỡng (V31; catalog ở dưới inventory nên không gọi thẳng) |
| `catalog.variant_price_changed` | catalog (commerio-backend#204 sửa SKU, #242 sửa hàng loạt), thêm 13/11/2026 | `{ variantId, productId, from, to, changedAt }`; `from`, `to` là giá muốn bán (số muốn thực nhận, cột `target_net_price`, [25-vong-doi-ly-tuong.md](25-vong-doi-ly-tuong.md) mục 6.2), đổi giá chuẩn không phát. `from`, `to` là chuỗi thập phân (`"150000.00"`), `null` được: `from` null khi đặt giá lần đầu, `to` null khi người dùng xoá giá muốn bán (PATCH gửi `targetNetPrice: null`; commerio-backend#204 D3, 16/11/2026). Chỉ phát khi giá đổi thật (so theo giá trị; gửi lại cùng giá không phát) | channel chạy lại bộ lọc giá cho mọi gian hàng có listing của SKU, ra giá mới chờ xác nhận (commerio-backend#225). Product ở lớp dưới channel nên không gọi thẳng được |

**Phần finance nghe** (Bình, 29/10/2026; `25` §10.1, §10.2):
- `package_delivered` mang đủ số để ghi sổ mà không gọi lại module đơn: `unitPrice` là giá sau voucher shop, `unitCost` là giá vốn lưu trên dòng kiện lúc bàn giao (`25` §7.1), `null` khi dòng kiện không có giá vốn (dưới); `platformSubsidy` (voucher sàn, freeship sàn), `shippingIncome` (ship khách trả), `shippingCost` (phí ship đầy đủ, không phải phần shop chịu; cách tính ở dưới) là số của kiện, không có thì `"0.00"`. `package_shipped` vì vậy finance không cần nghe.
- Cách tính số của `package_delivered` (commerio-backend#199 phần c, 10/11/2026):
  - `unitPrice` mỗi dòng = `order_lines.unit_price − seller_discount ÷ quantity` của dòng đơn (giá một món sau voucher shop; `seller_discount`, `platform_discount` là tổng cả dòng đơn). Dòng kiện chỉ là một phần dòng đơn thì voucher chia theo tỉ lệ số lượng.
  - `platformSubsidy` = Σ `platform_discount × quantity ÷ quantity dòng đơn` của các dòng kiện, cộng `shipping_fee_discount_platform` (trợ ship sàn) khi kiện là kiện đầu tiên phát `package_delivered` của đơn.
  - Ship cấp đơn ghi trọn vào kiện **đầu tiên phát `package_delivered`** của đơn: `shippingIncome = shipping_fee` (ship khách trả), `shippingCost = shipping_fee_original` (phí đầy đủ; đơn trước #260 không có thì `shipping_fee`). Kiện sau: cả hai `"0.00"`. Ship thực nhận = khách trả + sàn trợ − phí đầy đủ = −(phần shop chịu). Kiện giao trước mà bị hoãn phát tin vì chờ kiểm kê đầu kỳ (dưới) thì ship rơi vào kiện phát tin trước. Ví dụ đơn 2 kiện, phí đầy đủ 30.000, khách trả 15.000, sàn trợ 12.000: kiện đầu +15.000 +12.000 −30.000 = −3.000, kiện sau 0.
  - Đơn có kiện giao xong và kiện giao thất bại hoặc hoàn: kiện giao xong vẫn mang trọn ship; không kiện nào giao xong thì không ghi ship (phí ship chiều về ước tính theo cấu hình "phí khi hoàn", `25` §10.1; số thật do đối soát).
  - Voucher chia theo tỉ lệ số lượng rồi làm tròn từng kiện, nên tổng các kiện có thể lệch vài đồng so với tổng dòng đơn sau làm tròn. Phần lẻ không dồn vào kiện nào; số thật do đối soát thay (`25` §10.3).
  - Có `shipping_fee_original` mà `shipping_fee_discount_platform` trống: trợ ship sàn tính là 0, ship thực nhận = khách trả − phí đầy đủ (coi như shop chịu cả phần giảm); số thật do đối soát thay.
  - Làm tròn 2 chữ số `ROUND_HALF_UP`, chuỗi thập phân.
  - Phát một lần mỗi kiện (`packages.delivery_posted_at`), kể cả khi kiện vào `delivered` lần hai. Kiện còn dòng đã ghép chưa trừ tồn (gian hàng chờ kiểm kê đầu kỳ) hoãn tới khi phiếu đầu kỳ ghi sổ và chốt giá vốn rồi mới phát.
  - Dòng chưa ghép SKU (hay ghép "không quản tồn") vẫn có trong `lines` với `variantId: null`, `unitCost: null`, `unitPrice` đủ: bỏ dòng thì finance mất doanh thu của dòng đó (D6). Ghép muộn sau khi đã phát thì không phát bù.
- `package_returned` bỏ `returnFee`: phí khi hoàn ước tính theo cấu hình phí của gian hàng (#118), số thật lấy từ quyết toán.
- `package_lost` finance không nghe: bồi thường không ước tính, chỉ ghi khi có quyết toán (#117).
- `sales.order_cancelled` sổ thu chi không nghe (đổi 12/11/2026, commerio-backend#308): đơn huỷ khi chưa kiện nào bàn giao không có dòng nào để ghi hay đảo (doanh thu, phí, `cogs` chỉ ghi lúc `delivered`); huỷ sau bàn giao thì kiện về kho, phí khi hoàn ghi theo `package_returned`; phạt huỷ chỉ có từ quyết toán (`25-vong-doi-ly-tuong.md` mục 10.1). Trạng thái thanh toán của đơn huỷ (`cancelled_charged`, mục 21.2) thuộc commerio-backend#247.
- `sales.return_received` tách hai: `sales.return_refunded` (khi tiền hoàn cho khách: `refund_only` duyệt, hoặc đã nhận hàng trả) ghi hoàn tiền khách; `inventory.return_inspected` (phiếu kiểm hàng hoàn ghi sổ) ghi giảm giá vốn phần bán lại được (`resellable`).
- `return_inspected` chỉ phát cho phiếu kiểm hàng hoàn có nguồn `return_request` (yêu cầu trả, `25` §9). Kiện hoàn (`returned`, chưa giao được; `25` §7.3, §8.3) cũng sinh phiếu kiểm hàng hoàn nhưng **không phát**: kiện hoàn chưa từng có dòng `cogs` (`cogs` chỉ ghi lúc `delivered`, `package_returned` không mang giá vốn), ghi `cogs_reversal` cho nó sẽ giảm một khoản giá vốn chưa ghi và làm lãi đơn cao giả (góp ý 29/10/2026 ở Documents#14, commerio-backend#143).
- `unitCost: null`: kiện bàn giao **trước thời điểm bắt đầu lấy đơn** (`25` §6.1 bước 4) chỉ được lưu, không qua `ship`, nên dòng kiện không có giá vốn; sàn báo giao xong thì `package_delivered` vẫn phát với `unitCost: null` cho các dòng đó. Finance không ghi `cogs` cho dòng `null` và đánh dấu lãi đơn thiếu giá vốn (`costMissing`, §21.1). Không lấy giá vốn bình quân lúc giao xong: bình quân lúc đó khác giá vốn lúc hàng rời kho (commerio-backend#143). Hàng trả từ dòng đó cũng mang `unitCost: null` trong `return_inspected` và không ghi `cogs_reversal` (inventory nhập lại tồn theo giá vốn bình quân, `25` §7.1, việc đó không vào sổ thu chi). **Đề xuất ở Documents#14, chờ Bình và Thành chốt.**
- Sổ thu chi ghi mỗi nguồn một lần: phát lại sự kiện không ghi trùng.

**Còn phải chốt cùng mục này** (từ bản soát P0–P2 ngày 18/10/2026):
- ~~#38: topic, ngữ cảnh công ty ở worker, V40, cột outbox~~ đã chốt ở mục 10.8 (D4–D7).
- ~~ERD tài chính~~ đã chốt D14, sửa trong PR chuẩn bị (không còn ở #23 PR1): `sales_invoices` bỏ unique `order_id` (chứng từ đảo cùng đơn); `payment_vouchers` cho phép số tiền âm của chứng từ đảo; `payment_code` unique toàn hệ thống (webhook đến không mang công ty).
- API tiền cho FE: mục 21 (thay mục 12 cũ).

### 11.3 Cổng bổ sung (đề xuất 04/11/2026)

Bản tạm trả giá trị mặc định ghi ở cột cuối, để bên gọi làm trước khi bên cung cấp xong.

| Cổng | Bên cung cấp (issue) | Bên gọi | Ghi chú, bản tạm |
|---|---|---|---|
| `seedCompanyDefaults(companyId)` (thêm 19/11/2026) | catalog | core (`createCompany`), chạy trong giao dịch của bên gọi (cùng giao dịch tạo công ty) | Tạo cài đặt sản phẩm (mẫu SKU `SP{SEQ:5}-{VAL}`, số kế tiếp 1, gợi ý trống), 12 nhóm hàng có sẵn (Thời trang nam, Thời trang nữ, Giày dép, Túi ví, Phụ kiện, Mỹ phẩm & làm đẹp, Nhà cửa & đời sống, Điện tử, Thực phẩm, Mẹ & bé, Thể thao, Khác), thuộc tính "Màu sắc" (`platformKind: color`; Đen, Trắng, Đỏ, Xanh dương, Vàng, Hồng, Xám, Be) và "Kích cỡ" (`size`; S, M, L, XL, XXL). ~~Người dùng sửa, xoá như dữ liệu tự tạo, trừ `platformKind`.~~ **Đổi 22/11/2026 (mục 5.6): chỉ tạo cài đặt sản phẩm.** Nhóm, thuộc tính, thông số, mẫu là dòng nền tảng dùng chung, ghi bằng migration, không chép vào công ty. ~~**Thêm 21/11/2026 (mục 5.5):** thuộc tính "Dung tích" (`volume`) và "Hương vị" (`flavor`), thư viện thông số mặc định, mẫu thông số và trục chuẩn của 12 nhóm; danh sách theo `.claude/issues/thong-so-san-pham/research.md` mục 3. Ánh xạ sang sàn không seed ở đây mà ở cổng channel `seedSpecMappings` (dưới)~~ |
| `settleOpeningStocktake({ shopId, documentId, countedAt })` → `{ deducted, storedOnly, held }` | fulfillment (commerio-backend#199 phần b, thêm 09/11/2026) | channel (commerio-backend#198 phần 2), trong giao dịch thoát chờ kiểm kê, sau khi đặt `openingStocktake = null` | Bù kiện rời kho lúc chờ kiểm kê (từ `countedAt` trở đi thì trừ tồn, trước đó chỉ lưu), rồi phân hàng cho mọi kiện chưa bàn giao (kiện đã đóng chưa giữ trước), rồi phát `allocation_done` có `cause: { type: 'stocktake', documentId }`, kể cả `variantIds` rỗng. Kiện đã đóng không giữ được thì bật Cần xử lý (dỡ kiện về kệ); kiện đã đóng đang giữ SKU mà lấy lại hết kiện `reserved` vẫn thiếu cũng vậy (`25` mục 7.4, như phiếu kiểm kê thường ở mục 11.2). Gọi lại không trừ, không giữ thêm, chỉ phát lại sự kiện. Lỗi thì ném, giao dịch thoát chờ rollback |
| `createOpeningStocktake(shopId, { actorId })` → `{ documentId, number, created: boolean }` | inventory (K4, commerio-backend#245) | channel, thiết lập gian hàng đầu tiên của công ty (~~#169~~ commerio-backend#198) | Lập phiếu kiểm kê nháp nguồn `shop_setup`. Gọi lại khi gian hàng đã có phiếu nháp nguồn này thì trả phiếu cũ, `created: false`. Ghi sổ xong phát `inventory.stocktake_posted` (mục 11.2). Bản thật ở commerio-backend#245 (06/11/2026): mỗi SKU đang bán một dòng, ~~số đếm điền sẵn bằng tồn thực~~ số đếm để trống (`counted_qty` null), `bookQty` là tồn thực lúc lập (đổi 24/11/2026, commerio-backend#569); phiếu đang mở (nháp hoặc chờ duyệt) là duy nhất theo gian hàng (unique `stock_documents_opening_uq`), hai lần gọi đua cũng ra một phiếu; ghi sổ xong thì lập được phiếu mới. Phiếu đầu kỳ không giới hạn số dòng, cả lúc lập lẫn lúc sửa số đếm (`PUT /inventory/documents/:id`); giới hạn dòng của phiếu lập tay không áp cho phiếu này (thêm 09/11/2026, commerio-backend#278). Phiếu cũ bị từ chối hoặc huỷ thì channel gọi lại cổng để lập phiếu mới (mục 18.6.11) |
| `openingStocktakeStatusOf(documentIds)` → `Map<documentId, 'draft' \| 'pending' \| 'rejected' \| 'posted' \| 'cancelled'>` (thêm 06/11/2026) | inventory (commerio-backend#245) | channel, `Shop.openingStocktake.status` (commerio-backend#198, mục 18.6.2) | Đọc một lần cho cả danh sách gian hàng. Id không thuộc công ty thì không có trong Map. Bản thật ở commerio-backend#245: đọc trạng thái phiếu kho theo id |
| `packageStatusOf(packageIds)` → `Map<packageId, { orderId, status, deliveredAt: string \| null }>` | fulfillment (#106) | finance, quyết toán về trước khi kiện giao xong (E139) | Id không thuộc công ty thì không có trong Map. Bản tạm: Map rỗng |
| `hasOpenReturns(orderId)` → `boolean` | yêu cầu trả (#107) | sales, điều kiện hoàn tất đơn (mục 19) | Mở là `requested`, `awaiting_return`, `received`; `refund_only` không tính (mục 20). Bản tạm: `false` |
| `targetNetPricesOf(variantIds)` → `Map<variantId, Decimal \| null>` (thêm 16/11/2026) | catalog (commerio-backend#204 D2, commerio-backend#339) | channel, bộ lọc giá theo gian hàng (commerio-backend#225) | Giá muốn bán (`target_net_price`) của SKU, cùng luật với `standardPricesOf`: Map có đủ mọi id đầu vào, chưa đặt giá hoặc id không thuộc công ty thì `null`. Gọi trong `withCompany` của bên gọi. Không cần bản tạm |
| `variantReadiness(variantIds)` → `Map<variantId, { readiness, missing }>` (thêm 17/11/2026) | catalog (commerio-backend#204 PR 3) | channel, thay luật tạm "`paused` là `sku_not_ready`" khi đẩy listing (mục 18.5) | Độ hoàn thiện theo mục 17.1 (cùng luật với `ProductVariant.readiness`, `missing`). Id không thấy (không có, sai dạng, không thuộc công ty) thì không có trong Map. Gọi trong `withCompany` của bên gọi. Không cần bản tạm |
| `walletDiffOf(shopIds)` → `Map<shopId, string>` (thêm 11/11/2026) | finance (đối soát, commerio-backend#251) | channel, `Shop.walletMismatch`, `Shop.walletDiff` (mục 21.3) | `walletDiff` của lần chạy `done` gần nhất có `walletDiff` khác null của từng gian hàng; "gần nhất" xếp theo ngày cuối kỳ quyết toán (`to`) giảm dần, bằng nhau thì theo `createdAt`, nên chạy lại một kỳ cũ không đổi cờ của kỳ mới hơn (đổi 11/11/2026); lần `done` sàn không trả kỳ quyết toán (`walletDiff = null`) bỏ qua. Đọc một lần cho cả danh sách gian hàng. Gian hàng chưa có lần nào như vậy, hoặc id không thuộc công ty, thì không có trong Map. Bản tạm: Map rỗng (cờ `false`) |
| `responsibleOrgOf(companyId)` → `{ name: string; address: string \| null }` (thêm 17/11/2026) | platform (core, commerio-backend#292) | channel, tự điền thuộc tính tổ chức chịu trách nhiệm hàng hoá khi ~~ghép danh mục~~ đọc attribute của category sàn, lưu spec của sản phẩm (đổi 18/11/2026) và khi đẩy listing (mục 18.5) | Giá trị hiệu lực của hồ sơ công ty (mục 4, M7): `name = responsibleName ?? name`, `address = responsibleAddress ?? address`. Không cần bản tạm |
| `returnLinesOf(returnRequestId)` → `{ orderLineId, packageId, quantity, unitPrice }[]` (thêm 17/11/2026; `packageId`, `unitPrice` thêm 20/11/2026: doanh thu ghi theo kiện, finance cần kiện và đơn giá để tính phần đã ghi) | sales (commerio-backend#202) | finance (commerio-backend#355), khi nhận `sales.return_refunded` | Dòng trả của yêu cầu, để finance tính doanh thu đã ghi của các dòng trả (`25-vong-doi-ly-tuong.md` mục 10.1). Có từ commerio-backend#474 |
| `flagReturnForReview({ returnRequestId, reason })` (thêm 17/11/2026) | sales (commerio-backend#202) | finance (commerio-backend#355) | Bật `needs_attention` của yêu cầu trả, ghi lý do vào nhật ký. Gọi khi sàn báo hoàn tiền vượt doanh thu đã ghi của các dòng trả (`25` mục 10.1). Có từ commerio-backend#474 |
| `fillProductFacts(productId, facts, { shopId })` → `{ filled: string[] }` (thêm 20/11/2026) | catalog (commerio-backend#497) | channel, việc dựng spec từ ghép SKU (`channel.spec_from_match`) | Chỉ ghi trường **đang trống**: `originCountry`, `brand` null; `description` rỗng; cân nặng, kích thước đóng gói của variant null (`facts.variants[]` theo `variantId`); ảnh, ảnh bảng size khi chưa có (commerio-backend#498). Trường đã có giá trị bỏ qua, không lỗi. Có trường được ghi thì tăng `version` sản phẩm và ghi nhật ký, người làm là hệ thống, kèm gian hàng nguồn. Trả tên các trường đã ghi. Gọi trong `withCompany` của bên gọi. Không cần bản tạm. **Thêm 21/11/2026 (mục 18.8.2):** `facts.specs?: { fieldId, optionIds?: string[], value?: string }[]`: thông số đang không có giá trị thì ghi (channel đã đổi mã sàn sang lựa chọn qua ánh xạ), đã có thì bỏ qua; `filled` trả `specs.<code>` |
| `getProductSpecs(productIds)` → `Map<productId, { groupId, values: { fieldId, code, input, unit, allowCustom, optionIds: string[], optionLabels: string[], value: string \| null, position: number \| null }[] }>`. `values` đã xếp: thông số trong mẫu nhóm theo `group_spec_fields.position` (`position` khác null), rồi thông số ngoài mẫu theo `code` (`position` null); `optionIds` theo `spec_field_options.position`. Channel không phải đọc mẫu nhóm (thêm 21/11/2026) | catalog | channel (`resolveSpecAttributes`: đọc trang spec, đẩy, đổi category; mục 18.8.2) | Giá trị thông số của sản phẩm cha, kể cả thông số ngoài mẫu nhóm. Một câu truy vấn cho cả mảng. Gọi trong `withCompany` của bên gọi |
| `getSpecFields()` → `{ id, code, name, input, unit, allowCustom, options: { id, value, position }[] }[]` (thêm 21/11/2026) | catalog | channel (trang ánh xạ và gợi ý ánh xạ lúc đọc, `seedSpecMappings`; mục 18.8.1) | Thư viện thông số của công ty, cả dòng nền tảng và dòng công ty, mỗi dòng và lựa chọn có `scope` (22/11/2026, mục 5.6). Gọi trong `withCompany` của bên gọi |
| ~~`seedSpecMappings(companyId)` (thêm 21/11/2026)~~ **Bỏ 22/11/2026** (mục 5.6): ánh xạ mặc định là dòng nền tảng, ghi bằng migration | channel | core (`createCompany`), sau `seedCompanyDefaults`, cùng giao dịch | Ghi ánh xạ mặc định (`spec_field_mappings`, `spec_option_mappings`, `axis_mappings` khi cần) từ bảng mặc định mà adapter của từng sàn khai; tra thông số, lựa chọn theo `code`, nhãn qua `getSpecFields`; thông số không có thì bỏ qua. Core gọi cả hai cổng nên product không gọi lên channel |
| `companyProfileFilled()` → `boolean` (thêm 20/11/2026) | platform (core, commerio-backend#461) | insight onboarding (mục 23) | `core.companies.address` khác null. Gọi trong `withCompany` của bên gọi. Không cần bản tạm |
| `teamSetupState()` → `{ otherActiveMembers: number, invitations: number }` (thêm 20/11/2026) | staff (core, commerio-backend#461) | insight onboarding (mục 23) | Số membership `active` không mang vai trò CEO; số lời mời (link mời, yêu cầu tham gia) mọi trạng thái trừ `revoked`. Gọi trong `withCompany` của bên gọi |
| `shopSetupState()` → `{ connected: { id, status }[], setUp: number, current: { id, status, draftConfirmed: { link_skus: string \| null, assign_groups: string \| null, stock_sync: string \| null } } \| null }` (thêm 20/11/2026; `current` thêm 24/11/2026) | channel (commerio-backend#461) | insight onboarding (mục 23) | Gian hàng chưa `disconnected`, xếp `createdAt` tăng dần; số gian hàng có `order_cutoff_at` (đã hoàn tất thiết lập). `current` là gian hàng đang thiết lập (mục 23: cũ nhất, chưa có `order_cutoff_at`, `connecting` hoặc `needs_reauth`); `draftConfirmed` đọc từ `setup_draft` (18.7.5). Gọi trong `withCompany` của bên gọi |
| `onboardingCompletedAt()` → `string \| null` (thêm 24/11/2026) | platform (core, commerio-backend#461) | insight onboarding (mục 23) | Đọc `core.companies.onboarding_completed_at` của công ty hiện tại. Gọi trong `withCompany` của bên gọi |
| `markOnboardingCompleted()` → `{ completedAt: string, changed: boolean }` (thêm 24/11/2026) | platform (core, commerio-backend#461) | insight onboarding (mục 23) | `UPDATE … WHERE onboarding_completed_at IS NULL`; `changed` cho biết có đổi đúng một dòng hay không (để ghi nhật ký, mục 23) |
| `hasCatalogData()` → `boolean` (thêm 20/11/2026) | catalog (commerio-backend#461) | insight onboarding (mục 23) | Có variant chưa lưu trữ. Gọi trong `withCompany` của bên gọi |
| `openingStockState()` → `{ openingPosted: boolean, pendingOpening: { id, status } \| null, hasMoves: boolean }` (thêm 20/11/2026) | inventory (commerio-backend#461) | insight onboarding (mục 23) | Đã có phiếu kiểm kê đầu kỳ (`is_opening`) ghi sổ chưa; phiếu đầu kỳ mới nhất chưa ghi sổ, chưa huỷ; có dòng thẻ kho hay chưa. Gọi trong `withCompany` của bên gọi |
| `activeConfigState({ shopId? })` → `{ taxRegime: boolean, taxRules: boolean, fee: boolean, pending: { kind, id }[] }` (thêm 09/12/2026) | finance | insight onboarding (mục 23) | Có bản đang áp dụng hôm nay của `tax_regime`, `tax_rules` (cấp công ty) và `fee` của `shopId` (không có `shopId` thì `fee = false`); `pending` là các bản `pending_approval` của các ô đó. Gọi trong `withCompany` của bên gọi |
| `getEffectiveConfig('fee', shopId, day)` (đã có; thêm nơi dùng 09/12/2026) | finance | channel, `Shop.feeConfigId` (18.7.1), 409 `fee_not_configured` của `POST /setup` (18.7.5) | Bản cấu hình phí đang áp dụng của gian hàng vào ngày `day`; cùng hàm `push-block` dùng khi đăng |

Category và attribute của sàn (thêm 18/11/2026, mục 18.5): không thêm cổng. Spec sàn của sản phẩm (`channel.product_specs`) chỉ channel đọc ghi; catalog không biết category sàn, không đọc spec. Channel lấy mã, tên, ảnh đầu, trục và giá trị phân loại của sản phẩm qua `getVariants` (bảng trên; theo sản phẩm thì gửi `productIds`, commerio-backend#400) như lúc đẩy; xuất xứ, thương hiệu đọc từ sản phẩm ở catalog (commerio-backend#340).

## 12. (bỏ) Thanh toán và tài chính cũ

Thay bằng mục 21. Bản cũ xem lịch sử git.

## 13. Thông báo thời gian thực (SSE) (commerio-backend#33, FE#15)

> **28/10/2026.** Sự kiện vòng đời ở mục 11.2 thêm vào luật thông báo khi issue phát chúng làm; `fulfillment.order_status_changed` cũ (vẫn còn trong code) bỏ khi đơn 4 trạng thái làm ở commerio-backend#105.

> **19/11/2026.** Đã làm ở commerio-backend#216 (thay #134, #105): luật thông báo có bảy sự kiện của mô hình mới (đơn, kiện, kiện giao không thành công, kiện thất lạc, yêu cầu trả, gian hàng, listing); bỏ `fulfillment.order_status_changed` và `payment.succeeded`.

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
event: sales.order_created
id: 3f6c…                (eventId, uuid; trùng id thì bỏ qua)
data: {"eventId":"3f6c…","type":"sales.order_created","occurredAt":"2026-10-18T09:00:00.000Z","payload":{"orderId":"…","code":"DH-000001","source":"manual","total":150000}}
```

`data` không có `companyId`, `aggregateId`. Tiền là **số nguyên đồng** như REST (G1, V29): sự kiện nội bộ mang chuỗi thập phân, realtime làm tròn nửa lên (`"150000.50"` → `150001`). Thứ tự chỉ giữ trong cùng một đối tượng (cùng đơn, cùng biến thể); hai đơn khác nhau có thể tới đảo thứ tự.

| Thông báo | `event` | Ai nhận (có **một** trong các quyền) | `payload` |
|---|---|---|---|
| Đơn mới | `sales.order_created` | `sales.order.view` | `orderId`, `code`, `source`, `total` |
| Tồn dưới ngưỡng | `inventory.below_threshold` | `inventory.stock.view` | `variantId`, `available`, `minQty` |
| Hàng nhập về | `inventory.receipt_posted` | `inventory.stock.view` | `receiptId`, `number`, `kind` |
| Đề nghị nhập chờ duyệt | `purchasing.request_submitted` | `purchasing.request.approve` | `requestId`, `number` |
| Công ty hoàn tất thiết lập ban đầu (lần đầu bấm Vào Tổng quan, mục 23; FE đọc lại `GET /onboarding` để tắt dải "Công ty đang thiết lập"; thêm 03/12/2026) | `platform.onboarding_completed` | mọi thành viên của công ty, không xét quyền | `completedAt` |

Quyền của phân hệ đang tắt không tính. Vai trò có sẵn (gồm cả bảng "Sự kiện của mô hình mới" dưới đây): CEO nhận mọi loại; Admin, Sale nhận đơn, kiện, yêu cầu trả, gian hàng, listing (Admin thêm tồn, nhập hàng); Nhân viên kho nhận kiện, yêu cầu trả, tồn, nhập hàng (không nhận đơn, gian hàng, listing). Message không có tên sản phẩm hay SKU: FE dựng câu chữ và đường dẫn từ `event` và id trong `payload`.

#### Sự kiện của mô hình mới (commerio-backend#216, FE#81; 28/10/2026, làm 19/11/2026)

Mô hình đơn, kiện, trả, gian hàng ở mục 18–20 dùng các sự kiện dưới đây. Payload chỉ mang id, `from`/`to` và cờ: FE dùng để làm mới dữ liệu (gọi lại `GET`), không dựng màn hình từ payload.

| Sự kiện | `event` | Ai nhận | `payload` | FE làm mới |
|---|---|---|---|---|
| Đơn đổi trạng thái hoặc cờ | `sales.order_status_changed` | `sales.order.view` | `orderId`, `code`, `from`, `to`, `flags` (mảng cờ hiện tại của đơn) | nhóm `sales`, `fulfillment`, `tasks` |
| Kiện đổi trạng thái | `fulfillment.package_status_changed` | `sales.order.view` hoặc `fulfillment.order.process` | `packageId`, `orderId`, `from`, `to` | `fulfillment`, `sales`, `tasks` |
| Kiện giao không thành công | `fulfillment.package_delivery_failed` | `sales.order.view` hoặc `fulfillment.order.process` | `packageId`, `orderId`, `reason` | `fulfillment`, `sales`, `tasks`; toast |
| Kiện thất lạc | `fulfillment.package_lost` | `sales.order.view` hoặc `fulfillment.order.process` | `packageId`, `orderId`, `claimCode` | `fulfillment`, `sales`, `tasks`; toast |
| Yêu cầu trả đổi trạng thái hoặc thông tin hiện trên màn | `sales.return_status_changed` | `sales.return.view` | `returnId`, `orderId`, `from`, `to` (`from = to` khi trạng thái giữ nguyên mà cờ Cần xử lý hay thông tin sàn đổi: trạng thái sàn, tranh chấp, tiền hoàn, vận đơn trả; như dòng đơn) | `returns`, `sales` |
| Gian hàng đổi trạng thái | `channel.shop_status_changed` | `channel.shop.view` | `shopId`, `from`, `to` | `shops` |
| Đồng bộ listing đổi | `channel.listing_sync_changed` | `channel.shop.view` | `shopId`, `listingId`, `stockSync`, `priceSync`, `status`: giá trị **sau khi đổi**. Phát khi một trong `status`, `stockSync`, `priceSync` đổi (kể cả do hệ thống); đổi khác (nội dung lỗi, cờ tên trên sàn) không phát. Ngắt gian hàng không phát cho từng listing: FE làm mới nhóm `shops` theo `channel.shop_status_changed` | `shops` |

Hai dòng kiện giao không thành công, kiện thất lạc mang thêm `reason`/`claimCode` (mục 11.2) để FE dựng câu toast: ngoại lệ của luật "chỉ id, `from`/`to`, cờ". `sales.order_created` giữ như bảng trên; FE hiện thông báo "Có đơn mới {code}". `from` là `null` khi bản ghi mới tạo. Đổi tên hay thêm trường payload là đổi hợp đồng (mục 1.1).

### 13.3 Mã lỗi (trước khi mở stream, Problem Details như mục 1)

| Mã | HTTP | Khi nào |
|---|---|---|
| `unauthorized` | 401 | Thiếu, sai, hết hạn token |
| `password_change_required` | 403 | Tài khoản phải đổi mật khẩu (V10) |
| `company_not_selected` | 403 | Token chưa chọn công ty |
| `not_found` | 404 | Không còn là thành viên công ty trong token (C4) |
| `company_locked` | 403 | Công ty bị khoá |
| `account_locked` | 403 | Tài khoản bị khoá trong công ty (V3) |

### 13.4 Kéo theo

- Bên phát (#16 tồn, #24/#25 đơn, #35 đơn mua) phát đúng loại ở 13.2.
- #216: sales phát `sales.return_status_changed` (yêu cầu trả); channel phát `channel.shop_status_changed` (gian hàng) và `channel.listing_sync_changed` (listing). Đơn, kiện đã phát từ #199, #202, #219.

## 14. Vòng đời: nền dùng chung (FE#55, đề xuất 27/10/2026)

Theo `so-do-vong-doi`. Áp cho mọi thực thể có trạng thái ở các mục sau (phiếu kho, đề nghị nhập, phiếu nhận, đơn, kiện, yêu cầu trả...).

### 14.1 Chuyển trạng thái

- Mỗi thực thể có một bảng chuyển `{from, to, action}`. Thao tác là `POST /<thực thể>/:id/<action>`, body `{ reason?, version }`. FE lấy bảng ở `src/lib/stateMachine.ts` để chỉ hiện nút hợp lệ; BE kiểm lại theo cùng bảng.
- BE (commerio-backend#101): bảng chuyển khai bằng `defineMachine` và kiểm bằng `assertTransition` (`core`), cùng trường với `FE/src/lib/stateMachine.ts` cộng `allowSelfApproval`; lịch sử ghi `recordTransition`, đọc `getStatusHistory`. Hướng dẫn: `backend/src/modules/CLAUDE.md` mục Máy trạng thái.
- **Ngoại lệ tự duyệt** (`25-vong-doi-ly-tuong.md` mục 11, chốt 02/11/2026): mọi bước người duyệt khác trong danh sách "Quy tắc người duyệt khác người làm bắt buộc" của mục 11 đều bật `allowSelfApproval`, không riêng bảng nào. Bước đó cho người làm trùng người lập khi người làm là CEO, hoặc công ty chỉ có **một người dùng đang hoạt động** tại lúc bấm (không tính lời mời đang chờ, tài khoản bị khoá, quản trị nền tảng). Mỗi bảng có bước người duyệt khác mang cột `self_approved` (`19-mo-hinh-du-lieu.md` mục 2). Bước do sàn hoặc hệ thống làm không cần người duyệt khác.
- Lịch sử trạng thái trả trong chi tiết bản ghi: `statusHistory: StatusChange[]`, `StatusChange = { at, from, to, by: {id, name} | null, source: 'user' | 'marketplace' | 'system', reason?, selfApproved: boolean }`. `by` là null khi sàn hoặc hệ thống chuyển. `selfApproved` true khi bước người duyệt khác đi theo ngoại lệ tự duyệt; nhật ký thao tác hiện nhãn "Tự duyệt".
- Nhãn "Tự duyệt" ngoài chi tiết bản ghi (commerio-backend#246, 06/11/2026):
  - Nhật ký thao tác: mỗi lần tự duyệt thêm một dòng `update` cho chính chứng từ đó (`entityType` `<schema>.<bảng>` như các dòng khác, vd `product.purchase_requests`; `entityLabel` là số chứng từ, vd `DN-0001`; cấu hình phí, thuế không có số thì "Phí sàn <gian hàng> từ dd/MM/yyyy"), `operation` là mã thao tác của máy trạng thái (vd `approve_send`; FE hiện "Duyệt và gửi · TN-000001"), `before { status }`, `after { code?, status, action, selfApproved: true }`. `CompanyAuditLog` thêm `selfApproved: boolean`; `GET /audit/logs?selfApproved=true` chỉ trả các dòng này. Bước bình thường chỉ có trong `statusHistory`, không vào nhật ký.
  - Báo cáo CEO: `GET /report/self-approvals` (`from?, to?` như các route báo cáo khác, `page`, `pageSize` ≤ 100; quyền như `/report/overview`) → `{ from, to, items: SelfApproval[], total, page, pageSize }`, mới trước. `SelfApproval = StatusChange & { entityType, entityId, action }`. BE giữ route này, FE không còn dùng từ [FE#249](https://github.com/DA-EC-System/FE/issues/249) (17/11/2026): trang `/reports` ngoài MVP; CEO xem lần tự duyệt ở nhật ký thao tác (`GET /audit/logs?selfApproved=true`), mở bằng link "Xem lần tự duyệt" trên trang chủ (`/admin/audit-logs?selfApproved=true`).

| Mã | HTTP | Khi nào |
|---|---|---|
| `invalid_transition` | 409 | Thao tác không đi ra từ trạng thái hiện tại; kèm `current` |
| `forbidden` | 403 | Thiếu quyền của bước |
| `second_person_required` | 409 | Bước cần người duyệt khác, người làm trùng người lập (`createdBy`) |
| `reason_required` | 422 | Bước bắt buộc lý do, `reason` trống |

### 14.2 Việc cần làm (commerio-backend#179; cập nhật 30/10/2026)

| Method | Đường dẫn | Quyền | Vào | Ra | BE / FE |
|---|---|---|---|---|---|
| GET | `/tasks` | Mọi thành viên; mỗi loại việc lọc theo quyền riêng | — | `{ items: TaskItem[], failedSources: string[] }`, xếp `overdue` → `due_soon` → `info`, rồi theo `dueAt` tăng dần (`null` xếp cuối) | commerio-backend#179 / FE#55 thẻ trên trang chủ công ty |

`TaskItem = { id, kind, group, title, detail, dueAt: string | null, severity: 'overdue' | 'due_soon' | 'info', ref: { type, id } }` (`FE/src/types/tasks.ts`).

- `id` là `<kind>:<ref.id>`, giữ nguyên giữa các lần gọi.
- `dueAt` = mốc + thời hạn; `null` khi việc không có hạn. `severity`: `overdue` khi đã qua `dueAt`, `due_soon` khi còn ≤ 25% thời hạn, còn lại `info`.
- Quyền là quyền có hiệu lực: quyền của phân hệ đang tắt không tính (như mục 13.2).
- Một nguồn lỗi không làm hỏng cả danh sách (thêm 08/12/2026, commerio-backend#209): BE trả việc của các nguồn chạy được, `failedSources` là các `kind` của nguồn lỗi (rỗng khi mọi nguồn chạy được), ghi log từng lỗi kèm nguyên nhân, vẫn 200. `failedSources` khác rỗng thì FE báo "Một số nhắc việc chưa tải được" ở chuông và ô Việc cần làm.
- Không lưu việc, không gửi thông báo riêng: mỗi lần gọi tính lại từ dữ liệu. FE làm mới nhóm `tasks` khi nhận sự kiện SSE (mục 13.2).
- BE: mỗi module khai nguồn nhắc của mình, `core` gom lại (core không đọc bảng module khác). Thêm loại việc là thêm dòng vào bảng dưới và thêm nguồn ở module đó, không sửa route.

| `kind` | `group` | Quyền | Có việc khi | Mốc | Thời hạn | `ref.type` | BE |
|---|---|---|---|---|---|---|---|
| `purchase_request.approve` | Nhập hàng | `purchasing.request.approve` | Đề nghị nhập `pending_approval` | Lần gửi duyệt gần nhất | 24 giờ | `purchase_request` | #179 |
| `goods_receipt.counting` | Nhập hàng | `purchasing.receipt.manage` | Phiếu nhận `counting`, mọi cách giao | Lúc lập phiếu | 24 giờ | `goods_receipt` | #179 |
| `goods_receipt.short` | Nhập hàng | `purchasing.request.manage` | Phiếu nhận `short`, chưa ghi kết quả | Lúc ghi sổ | 7 ngày | `goods_receipt` | #179 |
| `supplier_return.sent` | Nhập hàng | `purchasing.return.manage` | Phiếu trả NCC `sent` | Lúc gửi | 14 ngày | `supplier_return` | #179 |
| `purchase_request.overdue` | Nhập hàng | `purchasing.request.manage` | Đề nghị nhập `ordered` đã qua ngày giao dự kiến, chưa có phiếu nhận (`25` §8.5, thêm 05/11/2026) | Ngày giao dự kiến | 0 (quá hạn ngay khi qua mốc; ngày giao dự kiến không có giờ nên quá hạn từ 00:00 ngày hôm sau, giờ Việt Nam, thêm 08/12/2026) | `purchase_request` | #179 |
| `stock_document.approve` | Kho | `inventory.document.approve` | Phiếu kho chờ duyệt, trừ phiếu kiểm hàng hoàn | Lần gửi duyệt gần nhất | 24 giờ | `stock_document` | #112 |
| `stock_document.inspection` | Kho | `inventory.receipt.create` | Phiếu kiểm hàng hoàn chưa xong; hoặc xuất huỷ bị từ chối, chờ chọn cách xử lý hàng | Lúc lập phiếu | 24 giờ | `stock_document` | #112 |
| `package.ship_by` | Giao vận | `fulfillment.order.process` | Kiện chưa bàn giao, có hạn chuẩn bị hàng của sàn (25 §8.5) | Lúc lập kiện | Tới `shipBy` | `package` | commerio-backend#238 (mock FE chưa có) |
| `package.lost_reported` | Giao vận | `fulfillment.order.process` | Kiện báo thất lạc, chưa có người duyệt khác xác nhận | Lúc báo | 24 giờ | `package` | commerio-backend#238 |
| `package.needs_open` | Giao vận | `fulfillment.order.process` | Kiện cần mở hoặc cần xử lý | Lần đổi trạng thái gần nhất | 24 giờ | `package` | commerio-backend#238 |
| `return.requested` | Bán hàng | `sales.return.process` | Yêu cầu trả `requested` | Lúc tạo | 2 ngày | `return_request` | #107 |
| `return.unmatched` | Giao vận | `fulfillment.order.process` | Kiện hàng trả không khớp đang mở | Lúc nhận | 24 giờ | `return_parcel` | #107 |
| `order.unmapped_sku` | Đơn hàng | `channel.listing.match` | Đơn `unpaid`, `processing` có dòng chưa ghép SKU (`variant_id` null, không phải "không quản tồn"); mỗi đơn một việc (thêm 08/12/2026, `25` §8.5) | Lúc lập đơn | Không có hạn (`dueAt` null, `info`) | `order` | #209 (gộp #241) |
| `order.cancel_requested` | Đơn hàng | `sales.order.cancel` | Đơn có cờ Yêu cầu huỷ (`cancel_requested`) (thêm 08/12/2026, `25` §8.5) | — | Không có hạn (`dueAt` null, `info`): BE không lưu hạn phản hồi của sàn | `order` | #209 (gộp #241) |
| `shop.reauth` | Gian hàng | `channel.shop.connect` | Gian hàng `needs_reauth`; hoặc `active` có `tokenExpiringSoon` (18.4: hạn gần hơn trong `authExpiresAt`, `refreshExpiresAt` còn dưới 3 ngày) | `needs_reauth`: lúc chuyển sang `needs_reauth`; sắp hết: hạn gần hơn đó | `needs_reauth`: `overdue` ngay; sắp hết: `due_soon` theo đúng ngưỡng 3 ngày của `tokenExpiringSoon`, không dùng luật ≤ 25% | `shop` | #181 |

**Mail cho `shop.reauth`** (commerio-backend#312, thêm 12/11/2026): chuông việc chỉ có tác dụng khi có người mở app, nên BE gửi thêm mail cho mọi thành viên đang hoạt động có vai trò CEO hoặc Admin của công ty (không gửi quản trị nền tảng). Mốc: còn dưới 3 ngày tới hạn (đúng ngưỡng `tokenExpiringSoon`, cùng lúc nhãn "Sắp hết hạn"), còn dưới 1 ngày, và một thư ngay lúc chuyển sang `needs_reauth` rồi cứ 6 giờ một thư tới khi `active` hoặc `disconnected`. Token dán tay không có hạn thì chỉ có thư sau khi mất quyền; sàn thu hồi trước hạn thì vào thẳng nhịp 6 giờ. Mỗi mốc một thư cho mỗi gian hàng, ép bằng ràng buộc của `channel.shop_reauth_mails` (19 §3.3); hạn chỉ lệch dưới 1 giờ (tính lại sau khi làm mới token) vẫn là mốc cũ, nối lại hay hạn gia hạn thật thì tính lại theo hạn mới. Lazada: refresh token có hạn cố định theo lần uỷ quyền nên làm mới token giữ hạn đã lưu. Việc nền xếp mốc mỗi 15 phút, phát `channel.shop_reauth_mail` `{ mailId, shopId }` qua outbox, worker gửi. SMTP hỏng lâu hơn các lần thử của outbox thì việc nền phát lại thư chưa gửi sau 10 phút, tối đa 8 lần, chỉ khi thư còn đúng mốc; gửi xong ghi kết quả nên không gửi lần hai. Thư tiếng Việt, văn bản thường: tên gian hàng, sàn, hạn (giờ Việt Nam), hậu quả (đơn mới không về app; tồn của các sản phẩm bán ở gian hàng này tạm ngừng cập nhật lên các gian hàng khác), link `/channel/shops/:id`; không có token, mã uỷ quyền, số tiền. Người dùng chưa tắt được thư. Không có API mới cho FE.

Dòng của #106, #107, #112 lấy theo mock FE (`src/mocks/handlers/*.ts`); issue đó chốt lại khi làm, đổi thì sửa bảng này trước. Bỏ "đơn chờ xác nhận 24h" (`order.pending` ở mock FE, đơn COD tự lập): đơn bán tại chỗ ngoài MVP (25 §13); hạn của đơn sàn tính theo kiện ở `package.ship_by`.

### 14.3 Tệp đính kèm (commerio-backend#212, thay #114; cập nhật 11/11/2026)

`POST /files/uploads` (mục 5.2) thêm `purpose: 'attachment'`. Kiểu và cỡ kiểm theo `purpose`; sai trả `file_type_not_allowed`, `file_too_large` (mục 5.3).

| `purpose` | Ai xin vé | Kiểu | Tối đa |
|---|---|---|---|
| `product_image` | Như mục 5.2 | JPG, PNG | 1 MB |
| `attachment` | Mọi thành viên | JPG, PNG, WebP, PDF | 10 MB |

- MVP không nhận video (25 §13).
- Kho là Cloudflare R2 (`17` §5). Máy chủ chưa cấu hình kho: 503 `storage_unavailable`. Tổng dung lượng tệp của mọi công ty chạm trần (giữ trong gói miễn phí của kho): 507 `storage_quota_exceeded`; FE báo "Kho tệp đã đầy, hãy báo quản trị hệ thống". Hai mã này áp cho mọi `purpose` (mục 5.3).
- `uploadUrl` ở tên miền khác FE (kho R2): bucket đã bật CORS cho origin FE (staging và `http://localhost:5173`). Trình duyệt tự đặt `Content-Length` theo thân tệp và bỏ qua header này nếu FE gửi kèm, nên gửi nguyên `headers` của vé là được.
- Ảnh sản phẩm có link cố định (bucket công khai, có cache); đính kèm chỉ có link ký sẵn như dưới.
- Vé `{ fileId, uploadUrl, headers }` có hạn 15 phút. `headers` gồm `Content-Type` và `Content-Length` đã ký theo `contentType`, `sizeBytes` lúc xin vé: FE gửi đúng các header này, PUT khác đi thì kho từ chối.
- Gắn vào chứng từ: chứng từ nhận `attachmentIds: string[]` trong body thao tác của nó (vd `PUT /purchasing/goods-receipts/:id`), **thay toàn bộ** danh sách, tối đa 10 tệp. Tệp phải cùng công ty, xin vé với `purpose: 'attachment'` và đã PUT xong; sai thì 422 `validation_failed`, lỗi ghi ở ô tệp của chứng từ đó (`errors.attachments` ở phiếu nhận, `errors.attachmentIds` ở yêu cầu trả, như mock FE). Gỡ tệp khỏi chứng từ không xoá tệp. Không gửi `attachmentIds` thì giữ nguyên danh sách cũ. Câu lỗi: `Có tệp chưa tải xong hoặc không thuộc công ty`, `Có tệp bị lặp`. Kho không trả lời khi kiểm tệp đã PUT xong: 503 `storage_unavailable`.
- Chi tiết chứng từ trả `attachments: Attachment[]`, `Attachment = { fileId, name, url, contentType }`. `url` là link ký sẵn để xem hoặc tải, hết hạn sau 15 phút: FE không lưu, cần thì tải lại chi tiết. Ảnh mở thẳng; PDF tải về dạng tệp (`Content-Disposition: attachment`). Link ở tên miền của kho R2: R2 không trả `X-Content-Type-Options: nosniff` và link ký sẵn không thêm được; kiểu tệp đã khoá lúc tải lên và ép lại lúc tải xuống, tệp ở origin khác app.
- Chứng từ dùng: phiếu nhận (mục 16, nối ở #114), từ chối yêu cầu trả (mục 20, #107).

### 14.4 Sàn giả lập (chỉ ở mock, BE không làm)

`GET /dev/marketplace/events` trả `{ types, log }`; `POST /dev/marketplace/events` body `{ type, shopId?, params? }` phát một sự kiện như sàn đẩy về (webhook). Dùng để trình bày các luồng do sàn khởi phát.

### 14.5 Việc nền lỗi (commerio-backend#102, 02/11/2026)

Việc gọi sàn chạy nền theo gian hàng: lấy đơn 5 phút (không dùng webhook sàn, chốt 04/11/2026; mỗi gian hàng 288 lượt kéo một ngày, chưa tính lượt đọc dòng đơn), đồng bộ listing 15 phút, làm mới token 3 giờ sáng. Lỗi tạm thì tự thử lại giãn cách (tối đa 5 lần); vẫn lỗi thì việc vào hàng việc lỗi, giữ 30 ngày. Gian hàng mất uỷ quyền thì việc được giữ (không vào hàng lỗi), `Shop.pendingJobs` đếm số việc đang giữ, nối lại thì chạy tiếp. Trang cho Admin: FE#92.

| Method | Đường dẫn | Body / Query → Response |
|---|---|---|
| GET | `/platform/jobs/dead` | Query `queue?` (hàng gốc, vd `channel.order_pull`, ≤ 100 ký tự), `page` (mặc định 1), `pageSize` (1–100, mặc định 20) → `{ items: DeadJob[], total, page, pageSize }`, mới nhất trước, chỉ việc của công ty đang chọn. `DeadJob = { id, queue, shopId \| null, attempts, lastError, failedAt }`; `attempts` kể cả lần đầu; FE tự giữ nhãn tiếng Việt của `queue` |
| POST | `/platform/jobs/dead/:id/retry` | → 204. Đưa việc về hàng gốc với lượt thử mới, ghi nhật ký thao tác |

Quyền `platform.job.manage` (CEO, Admin). Mã lỗi: 403 `forbidden`, `company_not_selected`, `company_locked`, `account_locked`; 404 `not_found` khi việc không còn trong hàng lỗi hoặc của công ty khác (id sai dạng cũng 404); 422 `validation_failed`.

Hạn mức gọi sàn: Lazada cho app 10.000 lời gọi/ngày, mọi công ty cộng chung. BE đếm ở `channel.api_usage` và dừng ở `LAZADA_DAILY_CALL_LIMIT` (mặc định 9.000); hết lượt thì việc nền thử lại sau, thao tác bấm tay gọi sàn trả 503 `marketplace_unavailable` kèm `platformCode: daily_call_limit`. Từ commerio-backend#215 mỗi công ty còn có phần riêng trong trần chung, luật chia ở 18.6.8.

Tên hàng (`queue`) FE cần nhãn: `channel.order_pull` (Lấy đơn), `channel.listing_sync` (Đồng bộ listing), `channel.token_refresh` (Làm mới uỷ quyền sàn), thêm từ commerio-backend#219, #223: `channel.listing_push` (Đẩy sản phẩm lên sàn), `channel.stock_push` (Cập nhật tồn, giá lên sàn). Gặp tên lạ thì FE hiện nguyên tên.

## 15. Tồn kho và phiếu kho (FE#56, sơ đồ B2, B3; đề xuất 27/10/2026)

Thay mục use case cũ IN-01..03 cũ ở chỗ khác nhau: tồn có bảy con số, phiếu kho có duyệt, nhập hoàn thay bằng phiếu kiểm hàng hoàn do hệ thống sinh. Phiếu nhập, xuất (`receipt`, `issue`) giữ để xem lịch sử, sẽ thay bằng phiếu nhận (FE#17) và kiện (FE#59).

### 15.1 Bảy con số

`tồn thực = khả dụng + đang giữ + tạm khoá`; `khả dụng = max(0, tồn thực − đang giữ − tạm khoá)` là số đẩy lên sàn. `chờ xử lý` nằm ngoài tồn thực. Nhãn suy ra, không lưu: `state` (`out` khi số có thể bán ≤ 0, `low` khi 0 < số có thể bán ≤ ngưỡng theo `25-vong-doi-ly-tuong.md` mục 7.2, còn lại `in_stock`), `belowMin` (số có thể bán + đang về − còn thiếu cho đơn ≤ ngưỡng, và SKU không ở `discontinued`, `archived`; `25` mục 7.5), `negative` (cờ Tồn âm `invariant_broken`: tồn thực < 0 hoặc đang giữ > tồn thực sau bàn giao bắt buộc, kiểm kê CEO duyệt; `25` §7.1), `drift` (số trên sàn khác có thể bán sau lần đẩy gần nhất).

### 15.2 Hợp đồng API

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/inventory/stock` | `inventory.stock.view` | `page, pageSize, search, groupId, productId, belowMin, quarantine, negative` (`negative=true`: chỉ SKU Tồn âm; `productId` (uuid): chỉ SKU của sản phẩm đó, cho trang sản phẩm, commerio-backend#467, thêm 20/11/2026; sản phẩm không có hoặc của công ty khác thì `items` rỗng; các lọc gộp AND) | `{ items: StockLevel[], total, page, pageSize, summary }`; `summary = { variantCount, belowMinCount, quarantineCount, negativeCount, totalValue | null }` tính trên mọi biến thể đang hiện (không theo lọc, không theo trang): `quarantineCount` đếm dòng có chờ xử lý > 0, `negativeCount` đếm dòng `negative` (commerio-backend#162) |
| GET | `/inventory/stock/:variantId` | `inventory.stock.view` | — | `{ level: StockLevel, moves: StockMove[] }` (thẻ kho, mới nhất trước) |
| PUT | `/inventory/stock/:variantId/reorder-rule` | `inventory.reorder.manage` | `{ minQty \| null, version }` | `StockLevel` |
| GET | `/inventory/documents` | `inventory.stock.view` | `page, pageSize, type, status, search` | `{ items: StockDocSummary[], total, page, pageSize }` |
| GET | `/inventory/documents/:id` | `inventory.stock.view` | — | `StockDoc` |
| POST | `/inventory/documents` | `inventory.receipt.create` | `StockDocCreateInput` (chỉ `stocktake`, `write_off`, `to_quarantine`) | `StockDoc` nháp |
| PUT | `/inventory/documents/:id` | `inventory.receipt.create` | `StockDocUpdateInput` (chỉ phiếu nháp) | `StockDoc` |
| POST | `/inventory/documents/:id/:action` | theo bảng 15.3 | `{ version, reason?, thresholds? }` (`thresholds` thêm 02/01/2027) | `StockDoc`, có `thresholds` thì kèm `thresholdErrors` |
| POST | `/inventory/documents/:id/confirm` | `inventory.receipt.create` **và** `inventory.document.approve`, được tự duyệt (mục 14.1) | `{ version, thresholds? }` | `StockDoc` đã ghi sổ, có `thresholds` thì kèm `thresholdErrors` (thêm 02/01/2027) |
| POST | `/inventory/documents/:id/decide` | `inventory.receipt.create` | `{ decision: 'restock' \| 'supplier_return', version }` | `StockDoc` |

Bổ sung khi làm commerio-backend#208 (06/11/2026): duyệt, từ chối kiểm kê, xuất huỷ, chuyển chờ xử lý cần người khác người lập (409 `second_person_required`), theo ngoại lệ tự duyệt mục 14.1; phiếu lấy từ chờ xử lý không tạm khoá tồn thực; `area` của API là `stock` (ngăn tồn thực) hoặc `quarantine`. Thao tác sai mã (`/documents/:id/xyz`) là 422 `validation_failed` ở `params.action`.

Giá vốn đầu kỳ (Thành chốt 03/12/2026, `25-vong-doi-ly-tuong.md` mục 7.1): dòng phiếu kiểm kê đầu kỳ (`isOpening`) có `unitCost` (số nguyên đồng, `null` khi chưa nhập; cột `stock_document_lines.unit_cost` có sẵn). `PUT` nhận `unitCost` từng dòng, phiếu khác bỏ qua trường này. Gửi duyệt hoặc ghi sổ khi còn dòng có số đếm > 0 mà thiếu `unitCost` thì 422 `errors["lines.<i>.unitCost"]`; dòng đếm 0 không cần giá. Phiếu mới lập điền sẵn giá vốn bình quân hiện có của SKU nếu > 0. Ghi sổ: phần tồn tăng tính giá vốn theo `unitCost` như một lần nhập; phần đếm thiếu không đổi giá vốn. Mỗi dòng của phiếu đầu kỳ có thêm `costMissing: boolean` (Thành chốt 08/12/2026): `true` khi số đếm > 0 mà `unitCost` còn `null` trên dòng đã lưu, trả cho **mọi** người xem phiếu, kể cả người thiếu `inventory.cost.view` (chỉ là cờ, không lộ giá); phiếu khác luôn `false`. FE dùng cờ để khoá trước Gửi duyệt, Ghi sổ với người không nhập được giá vốn, kèm câu "Cần CEO hoặc Nhân viên kho điền giá vốn đầu kỳ"; 422 ở trên vẫn là chốt chặn cuối.

Xác nhận tồn đầu kỳ một bước (Thành chốt 02/01/2027): `POST /inventory/documents/:id/confirm` ghi sổ thẳng phiếu kiểm kê đầu kỳ đang nháp, không qua `pending`. Người gọi là người lập kiêm người duyệt, `selfApproved = true`, lịch sử thêm một dòng `draft → posted`. Một giao dịch: lỗi thì phiếu còn nguyên nháp. Kiểm số đếm và giá vốn như khi gửi duyệt. Lỗi: phiếu không phải đầu kỳ 409 `not_opening_stocktake`; không được tự duyệt 409 `second_person_required`; thiếu một trong hai quyền 403; `version_conflict`, `invalid_transition`, `empty_document` như các thao tác khác. Người không được tự duyệt vẫn `submit` rồi người khác `approve`.

Ngưỡng tồn khi ghi sổ phiếu đầu kỳ (thêm 02/01/2027): dòng phiếu đầu kỳ trả `minQty` (ngưỡng đang đặt của SKU, không thuộc phiếu) và `reorderVersion`. `confirm` và `approve` nhận `thresholds: { variantId, minQty | null, version }[]`, cần `inventory.reorder.manage` (thiếu thì 403); thao tác và phiếu khác bỏ qua. Ngưỡng ghi trong cùng giao dịch ghi sổ, cảnh báo dưới ngưỡng xét trên tồn sau ghi sổ. SKU không có trên phiếu hoặc lặp: 422 `errors["thresholds.<i>.variantId"]`. Ngưỡng vừa bị người khác đổi (`version` lệch) không chặn ghi sổ và không bị ghi đè; SKU đó nằm trong `thresholdErrors: { variantId, code: 'version_conflict' }[]`, FE cho lưu lại bằng `PUT /inventory/stock/:variantId/reorder-rule`.

Kiểu dữ liệu đầy đủ ở `FE/src/types/inventory.ts`. `StockLevel` thêm `locked, incoming, quarantine, shortage, state, negative, drift`; `StockMove` thêm `area` và `document.type`; `StockDoc` thêm `area, source: DocRef | null, claimFlag, statusHistory, followUps, rejectDecision, needsDecision`; dòng phiếu thêm `bookQty, counted` (kiểm kê), `expected, resell, damaged, toSupplier` (kiểm hàng hoàn), `locked`.

Thẻ kho và `StockLevel` (commerio-backend#206 phần 2a):
- `StockMove.area` là `'stock' | 'quarantine'` (ngăn tồn thực hoặc chờ xử lý); `onHandAfter` là số của ngăn đó sau biến động.
- `document.type` là loại phiếu kho (`stocktake`, `write_off`, `to_quarantine`, `return_inspection`, `shipment`, `shipment_reversal`), `goods_receipt` hoặc `supplier_return`; `document.number` là số phiếu (`KK-`, `XK-`, `NH-`, `TN-`…).
- `document.kind` suy ra, không lưu: `purchase` cho phiếu nhận, phiếu trả NCC; `order` cho `shipment`, `shipment_reversal`; `auto` cho `return_inspection`, kiểm kê đầu kỳ, phiếu kho sinh từ chứng từ khác (có `source_type`); còn lại (`stocktake`, `write_off`, `to_quarantine` do người lập) là `manual`.
- `StockLevel.drift` luôn `false` tới commerio-backend#206 phần 2b (cần dữ liệu đẩy tồn của `channel`).

### 15.3 Máy trạng thái (`FE/src/lib/machines/stockDocument.ts`)

Kiểm kê, xuất huỷ, chuyển chờ xử lý:

| Từ | Thao tác | Đến | Quyền | Ghi chú |
|---|---|---|---|---|
| draft | submit | pending | `inventory.receipt.create` | Phiếu trống: `empty_document`. Phiếu giảm tồn giữ lại chờ duyệt phiếu số giảm; thiếu hàng: 422 `stock_insufficient` kèm `errors["lines.i.quantity"]` |
| draft | confirm | posted | `inventory.receipt.create` và `inventory.document.approve` | Chỉ phiếu kiểm kê đầu kỳ, người được tự duyệt (mục 15.2, thêm 02/01/2027). Route riêng, chỉ dùng ở bước Tồn đầu kỳ của wizard |
| draft | cancel | cancelled | `inventory.receipt.create` | |
| pending | approve | posted | `inventory.document.approve` | Ghi sổ, mở khoá |
| pending | reject | rejected | `inventory.document.approve` | Bắt buộc lý do; mở khoá. Xuất huỷ hàng chờ xử lý bị từ chối: `needsDecision = true` tới khi kho gọi `/decide` |

Kiểm hàng hoàn (hệ thống sinh khi kiện hoặc yêu cầu trả quay về; `kind = 'auto'`):

| Từ | Thao tác | Đến | Quyền | Ghi chú |
|---|---|---|---|---|
| draft | post | posted | `inventory.receipt.create` | Chỉ khi không thiếu, ngược lại `shortage_needs_review` |
| draft | submit | pending | `inventory.receipt.create` | Chỉ khi có thiếu (`no_shortage`); bật `claimFlag` |
| pending | approve | posted | `inventory.receipt.create` | Người duyệt khác: khác người quét (`second_person_required`) |
| pending | reject | draft | `inventory.receipt.create` | Yêu cầu kiểm lại, bắt buộc lý do |

Chờ xử lý tăng lúc quét nhận, không đợi ghi sổ (đổi 11/11/2026; `25-vong-doi-ly-tuong.md` mục 7.3): route nhận hàng về (mục 19.2, mục 20) gộp `lines` với dòng nguồn rồi gọi `receiveBack` (mục 11.1), phiếu nháp sinh ra có sẵn `scanned` bằng số quét. Sửa `scanned` trên phiếu nháp (`PUT /inventory/documents/:id`) thì chờ xử lý đổi đúng phần chênh. Món chưa xác định được SKU (dòng nguồn chưa ghép SKU, món kho chưa nhận ra) thì chưa cộng chờ xử lý; cộng khi kho ghi SKU thực nhận trên phiếu, hoặc khi ghép xong. Kiện trả không khớp yêu cầu nào thì món đã rõ SKU cộng chờ xử lý ngay lúc nhận như trên (mục 20).

`lines` của route nhận (thêm 11/11/2026, theo bảng "Cách xử lý từng phần" của `25-vong-doi-ly-tuong.md` mục 7.3; dùng chung cho `POST /fulfillment/packages/:id/receive-return`, `POST /fulfillment/packages/:id/found` ở mục 19.2 và `POST /returns/receive` ở mục 20): `lines: { variantId, quantity }[]` là số kho quét từng món lúc nhận. BE của route gộp `lines` với dòng nguồn (dòng kiện, dòng yêu cầu trả) rồi gọi `receiveBack` (mục 11.1) kèm `meta.actorId` là người quét: món của kiện hoặc của yêu cầu trả không có trong `lines` thì `scanned = 0`, dòng đó tính là thiếu; `variantId` không thuộc kiện hoặc yêu cầu trả là sai mẫu, vẫn nhận, cộng chờ xử lý và thành dòng `expected = 0` trên phiếu. `lines` là mảng rỗng thì hợp lệ (kho không quét được món nào, mọi dòng tính là thiếu).

Giai đoạn chuyển tiếp (11/11/2026): `lines` là tuỳ chọn ở cả ba route. FE cũ không gửi `lines` thì BE coi như kho quét đủ số dự kiến của mọi dòng nguồn (`scanned = expected`); có gửi thì theo số gửi. Sau khi DA-EC-System/FE#212 xong (ba màn quét nhận gửi `lines`), `lines` thành bắt buộc: thiếu thì 422 `validation_failed`, `errors.lines`.

Lỗi của `lines` (ba route dùng chung, không ghi gì khi lỗi):

| Sai | Khoá lỗi (422 `validation_failed`) |
|---|---|
| `lines` không phải mảng | `errors.lines` |
| `quantity` âm hoặc không nguyên (`quantity = 0` hợp lệ) | `errors["lines.<i>.quantity"]` |
| Trùng `variantId` | `errors["lines.<i>.variantId"]`, câu "Biến thể bị lặp" |
| `variantId` không phải SKU của công ty | `errors["lines.<i>.variantId"]` |

### 15.4 Mã lỗi mới

| Mã | HTTP | Khi nào |
|---|---|---|
| `empty_document` | 409 | Gửi duyệt phiếu không có dòng |
| `shortage_needs_review` | 409 | Ghi sổ thẳng kiểm hàng hoàn có phần thiếu |
| `no_shortage` | 409 | Gửi duyệt kiểm hàng hoàn không thiếu |
| `stock_insufficient` | 422 | Không đủ số có thể bán hoặc chờ xử lý để giảm; `errors` theo dòng |
| `decision_made` | 409 | `/decide` khi đã chọn cách xử lý |
| `not_opening_stocktake` | 409 | `/confirm` trên phiếu không phải kiểm kê đầu kỳ (thêm 02/01/2027) |

## 16. Nhập hàng: đề nghị nhập, phiếu nhận, trả NCC (FE#17, sơ đồ A1, A2, B4; đề xuất 27/10/2026)

Phân hệ tuỳ chọn `purchasing`. Phiếu nhận thay phiếu nhập `receipt` cũ ở mục 15 cho hàng mua từ NCC. Kiểu dữ liệu đầy đủ ở `FE/src/types/purchasing.ts`, máy trạng thái ở `FE/src/lib/machines/purchasing.ts`. Mọi thao tác ghi gửi `version`; lệch thì 409 `version_conflict` kèm `current`.

### 16.1 Quyền

| Quyền | Vai mẫu | Dùng cho |
|---|---|---|
| `purchasing.request.manage` | Kho, CEO | NCC; lập, gửi, rút đề nghị; đặt NCC; ghi kết quả giao thiếu |
| `purchasing.request.approve` | CEO | Duyệt, trả về, từ chối, loại dòng, đóng do giao thiếu, huỷ đề nghị đã duyệt; duyệt và gửi, trả về, huỷ phiếu trả NCC |
| `purchasing.receipt.manage` | Nhân viên kho, CEO | Lập, kiểm đếm, ghi sổ, huỷ phiếu nhận |
| `purchasing.return.manage` | Kho, CEO | Lập, gửi duyệt phiếu trả NCC; ghi kết quả từ NCC |

Xem danh sách và chi tiết: có ít nhất một quyền trên. Người duyệt khác: người duyệt đề nghị khác người lập; người ghi sổ phiếu nhận khác người lập đề nghị; người duyệt và gửi phiếu trả NCC (`approve_send`) khác người lập phiếu; người ghi kết quả trả NCC khác người gửi. Mọi bước này theo ngoại lệ tự duyệt ở mục 14.1. Vi phạm trả 409 `second_person_required` (mục 14.1).

### 16.2 Hợp đồng API

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/purchasing/suppliers` | xem | `search, active` | `Supplier[]` |
| GET | `/purchasing/suppliers/report` | xem | `from?, to?` (`yyyy-mm-dd` giờ Việt Nam, tính cả hai đầu; bỏ trống là không giới hạn; kỳ ngược 422 `errors.from`) | `SupplierReport[]` (mọi NCC kể cả đã ngừng giao dịch, xếp theo tên; chỉ tính phiếu đã ghi sổ trong kỳ; `defectRate` = (lỗi giữ + trả tại chỗ) / (đạt + lỗi giữ + trả tại chỗ), 0–1, `null` khi chưa giao gì) |
| POST, PUT | `/purchasing/suppliers`, `/purchasing/suppliers/:id` | `request.manage` | `SupplierInput` (+ `version` khi sửa) | `Supplier` |
| GET | `/purchasing/requests` | xem | `page, pageSize, search, status, supplierId` | `{ items: PurchaseRequestSummary[], total, page, pageSize }` |
| GET | `/purchasing/requests/:id` | xem | — | `PurchaseRequest` (dòng có `received, defective, outstanding, closedShort, excluded`) |
| POST | `/purchasing/requests` | `request.manage` | `PurchaseRequestInput` (`sourceReturnId` khi lập đề nghị bù hàng; chưa hỗ trợ tới B4, khác `null` trả 422 `errors.sourceReturnId`) | `PurchaseRequest` nháp |
| PUT | `/purchasing/requests/:id` | `request.manage` | `PurchaseRequestInput` + `version` (nháp hoặc bị trả về) | `PurchaseRequest` |
| POST | `/purchasing/requests/add-line` | `request.manage` | `{ requestId \| null, supplierId \| null, variantId, quantity }` | `PurchaseRequest` (cộng dồn khi trùng biến thể; `requestId = null` thì lập nháp mới) |
| POST | `/purchasing/requests/:id/lines/:lineId/exclude` | `request.approve` | `{ excluded, reason, version }` (chỉ khi chờ duyệt; `excluded: true` bắt buộc `reason`, thiếu thì 422 `reason_required`) | `PurchaseRequest` (dòng có `excludedReason`) |
| POST | `/purchasing/requests/:id/:action` | theo máy trạng thái | `{ version, reason?, expectedDeliveryDate?, supplierOrderCode? }`. Với `order`: `expectedDeliveryDate` (`yyyy-mm-dd`) **bắt buộc**, thiếu thì 422 `errors.expectedDeliveryDate`; `supplierOrderCode` (mã đơn bên NCC, ≤ 100 ký tự) tuỳ chọn (`25-vong-doi-ly-tuong.md` mục 3.2) | `PurchaseRequest` |
| GET | `/purchasing/product-drafts` | xem đề nghị (16.1), hoặc `catalog.product.manage` | `pending?` (mặc định `true`: chỉ bản chưa tạo sản phẩm), `page, pageSize` | `{ items: ProductDraftSummary[], … }`: hàng mới sắp về cần soạn, **không có giá nhập** (đoạn "Bản soạn trước" ở 16.3) |
| GET, PUT | `/purchasing/product-drafts/:id` | GET như trên; PUT `purchasing.request.manage` hoặc `catalog.product.manage` | PUT `{ description?, brand?, originCountry?, imageFileIds?, sizeChartFileId?, specs?, imageAxis?, optionImages?, variantDefaults?, variants?, version }` | `ProductDraft` |
| GET | `/purchasing/goods-receipts` | xem | `page, pageSize, search, status, requestId` | `{ items: GoodsReceiptSummary[], … }` |
| GET | `/purchasing/goods-receipts/:id` | xem | — | `GoodsReceipt` |
| POST | `/purchasing/goods-receipts` | `receipt.manage` | `{ requestId, deliveryMode: 'waiting' \| 'left', note, followsUpReceiptId? }` (`followsUpReceiptId` là phiếu `short` cùng đề nghị mà đợt này giao bù, chỉ để tham chiếu, `25` mục 4.1; đề nghị `ordered` hoặc `partially_received`, ngược lại 409 `invalid_transition` với `current` là trạng thái đề nghị; không thấy đề nghị thì 422 `errors.requestId`; không còn dòng chờ thì 409 `empty_document`) | `GoodsReceipt` đang kiểm, mỗi dòng đề nghị còn chờ một dòng với mọi số bằng 0 |
| PUT | `/purchasing/goods-receipts/:id` | `receipt.manage` | `GoodsReceiptUpdateInput` (`lines[].lineId` là id dòng đề nghị, dòng không gửi giữ số cũ; `lineId` lạ hoặc lặp thì 422 `errors["lines.i.lineId"]`; `attachmentIds` thay toàn bộ tệp đính kèm theo mục 14.3, không gửi thì giữ nguyên; tệp sai thì 422 `errors.attachments`, commerio-backend#212) | `GoodsReceipt` |
| POST | `/purchasing/goods-receipts/:id/short-resolution` | `request.manage` | `{ kind, followUpNumber?, note, version }` | `GoodsReceipt` |
| POST | `/purchasing/goods-receipts/:id/:action` | theo máy trạng thái | `{ version, reason? }` | `GoodsReceipt` |
| GET | `/purchasing/supplier-returns` | xem | `page, pageSize, search, status, supplierId` | `{ items: SupplierReturnSummary[], … }` |
| GET | `/purchasing/supplier-returns/:id` | xem | — | `SupplierReturn` |
| POST, PUT | `/purchasing/supplier-returns`, `/:id` | `return.manage` | `SupplierReturnInput` (dòng `quantity ≤ chờ xử lý`) | `SupplierReturn` |
| POST | `/purchasing/supplier-returns/:id/:action` | theo máy trạng thái | `{ version, reason?, refundAmount?, cancelDecision? }` | `SupplierReturn` |

### 16.3 Máy trạng thái

Đề nghị nhập: `draft → pending_approval` (submit) `→ approved` (approve, chốt giá; ~~tạo SKU cho dòng sản phẩm mới~~ kiểm lại dòng sản phẩm mới, không tạo SKU; đổi 22/11/2026) `→ ordered` (order, cộng "đang về") `→ partially_received / received` (hệ thống, theo phiếu nhận ghi sổ). Rút lại về nháp; trả về (`changes_requested`, bắt buộc lý do) rồi gửi lại; từ chối (lý do). Đóng đề nghị thiếu hàng **chỉ từ `partially_received`** (lý do; không còn phiếu đang kiểm, ngược lại `receipt_counting`; `25-vong-doi-ly-tuong.md` mục 3.2, chốt 02/11/2026: đề nghị `ordered` chưa nhận lần nào thì huỷ): phần còn chờ bị bỏ, "đang về" giảm. Huỷ: nháp, bị trả về, chờ duyệt thì không cần lý do; đã duyệt, đã đặt cần `request.approve` và lý do; có phiếu nhận thì `has_receipts`.

Bổ sung khi làm #108 (29/10/2026): gửi duyệt và gửi lại cần NCC đang giao dịch (422 `supplier_inactive`) và mọi dòng không bị loại có giá nhập > 0 (nháp được để 0; vi phạm trả 422 `validation_failed`, `errors["lines.i.unitCost"]`). Duyệt, trả về, từ chối: CEO hoặc khách thuê một người được tự làm với đề nghị mình lập (`self_approved`). Dòng sản phẩm mới theo `25-vong-doi-ly-tuong.md` mục 3.2, 5.4 (chốt 02/11/2026, thay cách "một sản phẩm một biến thể không thuộc tính"): `newProduct: { parentId: string | null, parentName: string | null, groupId, optionValues: Record<axis, value> }` (`groupId` thay `categoryId` 19/11/2026: nhóm hàng của cha mới; cha có sẵn bỏ qua). Response trả `newProduct` kèm `{ name, groupId, groupName }` (thay `categoryId`, `categoryName`, 19/11/2026). `parentId` là sản phẩm cha có sẵn (giá trị phân loại theo trục của cha đó); `parentId = null` thì `parentName` là tên sản phẩm cha mới, các dòng cùng `parentName` trong một đề nghị gộp thành **một** sản phẩm cha, trục phân loại lấy từ các dòng (tối đa 2 trục, 422 `too_many_axes`); thứ tự trục là thứ tự khoá trong `optionValues`, dòng đầu tiên của cha trước (quyết định thứ tự `{VAL}` trong SKU và thứ tự thuộc tính của cha), BE lưu giá trị phân loại theo đúng thứ tự đó (commerio-backend#243, 20/11/2026). Trùng tổ hợp giá trị trong cùng cha: 422 `errors["lines.i.newProduct.optionValues"]`; tên cha mới trùng sản phẩm đã có: 422 `errors["lines.i.newProduct.parentName"]`; đề nghị giữ nguyên trạng thái. ~~Khi duyệt~~ **Khi ghi sổ phiếu nhận lần đầu có đạt hoặc lỗi giữ > 0 của dòng** (đổi 22/11/2026, `25-vong-doi-ly-tuong.md` mục 4.2), mỗi dòng sinh một SKU (mã theo ~~quy tắc danh mục, mục 9.3~~ mẫu SKU của công ty ở `/catalog/settings`, 19/11/2026; SKU quá 50 ký tự thì 422 `errors["lines.<i>"]` "SKU sinh ra quá 50 ký tự, sửa mẫu SKU ở Cài đặt sản phẩm", đề nghị giữ nguyên trạng thái); cha mới sinh mã cha riêng. Lúc gửi duyệt và lúc duyệt BE vẫn kiểm trước các lỗi này (cùng mã lỗi, không tạo gì). Lỗi của dòng sản phẩm mới phát hiện lúc duyệt (dữ liệu đổi sau lúc lập: cha có sẵn vừa có SKU cùng tổ hợp, tên cha mới vừa bị dùng) có câu báo kèm "Trả về cho người lập sửa dòng này", đề nghị giữ nguyên trạng thái. **Bản soạn trước** (22/11/2026, Thành chọn; `29-luong-san-pham.md` bước 1; BE, FE acn-92): mỗi tên cha mới trong một đề nghị có đúng một bản soạn (`product.purchase_product_drafts`, `19`), BE tạo hoặc xoá theo dòng khi lưu đề nghị (`POST`, `PUT /purchasing/requests`); đổi tên cha mới ở nháp thì bản soạn của tên cũ bị xoá, FE hỏi trước khi lưu. Dòng thêm biến thể vào cha có sẵn không có bản soạn (sửa ở trang sản phẩm). `ProductDraft = { id, requestId, requestNumber, requestStatus, supplierName, expectedDeliveryDate, parentName, groupId, groupName, variants: { optionValues }[], description, brand, originCountry, images: { fileId, url }[], sizeChart: { fileId, url } | null, specs: SpecValue[], imageAxis: string | null /* tên trục */, optionImages: { axis, value, fileId, url }[], variantDefaults: VariantFacts, variants: ({ optionValues, variantId: string | null } & VariantFacts)[], readiness: { missing: string[] }, productId: string | null, version }`, `VariantFacts = { standardPrice?, targetNetPrice?, weightG?, lengthMm?, widthMm?, heightMm?, minQty? }` (luật từng số như `PATCH /catalog/products/:id/variants/:variantId` mục 17.2 và ngưỡng tồn mục 17.5). `variants` liệt kê **mọi** tổ hợp của cha mới trên đề nghị (theo dòng), số rỗng là dùng `variantDefaults`; `readiness.missing` tính như độ hoàn thiện mục 17.1 trên bản soạn, để biết soạn đủ chưa. `ProductDraftSummary` bỏ `images`, `specs`, `optionImages`, `variants`, giữ `readiness`. Không có giá nhập, số lượng, nên người có `catalog.product.manage` mà không có quyền nhập hàng nào (Admin theo vai mẫu 16.1) vẫn mở được. `PurchaseRequest` (GET chi tiết) thêm `productDrafts: ProductDraftSummary[]`, xếp theo vị trí dòng đầu tiên của mỗi cha trong `lines` (bản không còn dòng nào trỏ tới đứng cuối; thêm 22/11/2026, commerio-backend#557); `lines[].newProduct` thêm `draftId`. PUT: sửa được ở mọi trạng thái đề nghị chưa kết thúc (`draft` … `partially_received`), không cần duyệt lại vì không đổi giá, số lượng; đề nghị đã kết thúc thì 409 `draft_closed`. Trường cấp trên vắng là giữ nguyên; `variantDefaults` và từng phần tử `variants[]` (khoá theo `optionValues`, tổ hợp giá trị biến thể) **gộp theo từng ô**: ô vắng là giữ, ô `null` là xoá (ô của tổ hợp bị xoá thì dùng `variantDefaults`), không thay nguyên cả object, để sửa một ô không làm mất số đã soạn ở ô khác (21/11/2026, commerio-backend#547). Gửi `minQty: null` cũng là đổi ngưỡng tồn, cần `inventory.reorder.manage` như dưới. Cha đã tạo: phần sản phẩm (mọi trường trừ `variants`) trả 409 `draft_closed` kèm `productId`, sửa ở trang sản phẩm; `variants` của tổ hợp **chưa có SKU** (dòng chưa về hàng) vẫn sửa được tới khi SKU đó sinh ra, tổ hợp đã có SKU thì 422 `errors["variants.<i>"]` `variant_created`. `variants[].optionValues` phải là tổ hợp đang có trên dòng, không thì 422 theo ô; `imageAxis` là **tên** trục (trục của cha mới xếp theo thứ tự dòng, đổi thứ tự dòng thì số thứ tự trỏ sai), so tên trục theo chữ thường đã gộp khoảng trắng; `optionImages` theo luật ảnh phân loại của `POST /catalog/products` (mục 5.5), `axis` khác `imageAxis` thì 422 theo ô. Quyền theo ô như 17.5: gửi `minQty` (ở `variantDefaults` hoặc `variants`) khi thiếu `inventory.reorder.manage` thì 422 `errors["variantDefaults.minQty"]` hoặc `errors["variants.<i>.minQty"]`. Kiểm như `PUT /catalog/products/:id`: tệp `product_image` cùng công ty đã tải xong (422 `errors.imageFileIds`), tối đa 9 ảnh; `specs` theo mẫu nhóm `groupId` của dòng (mục 5.5), sai trả 422 theo ô. Ghi sổ phiếu nhận tạo cha mới thì chép phần sản phẩm (gồm `imageAxis`, ảnh theo giá trị) sang cha trong cùng giao dịch; mỗi SKU sinh ra (ở phiếu này hoặc phiếu sau) nhận giá, cân nặng, kích thước gói theo `variants` của tổ hợp, trống thì theo `variantDefaults`, và `minQty` ghi qua `applyReorderRule` của inventory (như sửa hàng loạt 17.5, giữ luật và nhật ký của ngưỡng tồn ở inventory); lúc chép không cần quyền của người ghi sổ vì hệ thống làm, nhật ký ghi người soạn. Ảnh, bảng kích cỡ hỏng hoặc đã mất thì bỏ; thông số không hợp mẫu nhóm lúc đó thì bỏ; mỗi phần bỏ ghi một dòng nhật ký của sản phẩm, không chặn ghi sổ. Chép xong đặt `product_id`, bản soạn chỉ còn đọc. Không có bản soạn là bình thường: sản phẩm vẫn `Chờ hoàn thiện`.

~~Sau khi duyệt~~ Sau lần ghi sổ phiếu nhận sinh ra cha (22/11/2026), `newProduct.parentId` của dòng cha mới là id sản phẩm cha vừa tạo (commerio-backend#243), `variantId` của dòng là SKU vừa sinh; trước đó `variantId = null`.

**Dòng sản phẩm mới khi ghi sổ phiếu nhận** (đổi 22/11/2026, `29-luong-san-pham.md` bước 2; chờ code, acn-92): phiếu nhận ghi sổ (`post`, `post_short`) tạo sản phẩm cha và SKU cho dòng sản phẩm mới có đạt + lỗi giữ > 0 **trong phiếu đó**, trước khi cộng tồn, cùng giao dịch, khoá dòng đề nghị (hai phiếu ghi sổ song song không tạo hai lần). Chỉ có hàng lỗi vẫn tạo, vì chờ xử lý và phiếu trả NCC cần SKU. Dòng không về thì không bao giờ tạo. Các dòng cùng cha mới ra một cha: phiếu đầu tạo cha, đồng thời đổi các dòng anh em chưa có hàng của cùng cha từ `new_parent_name` sang `new_parent_product_id` = cha vừa tạo (bỏ tên và nhóm, theo CHECK một cha); phiếu sau gắn SKU qua nhánh cha có sẵn. SKU đã tạo không gỡ, kể cả khi phiếu sau bị huỷ hay đề nghị đóng do giao thiếu. Xung đột lúc ghi sổ: cha có sẵn đã có SKU đúng tổ hợp (Admin vừa thêm tay) thì dùng SKU đó và ghi nhật ký; tên cha mới vừa bị sản phẩm khác dùng thì 409 `new_product_name_taken` ~~"Tên «X» vừa được dùng cho sản phẩm khác; đổi tên sản phẩm kia rồi ghi sổ lại"~~ "Tên «X» đã là tên của sản phẩm <mã cha>. Người có quyền sửa sản phẩm đổi tên sản phẩm đó, rồi nhập kho lại" (đổi 22/11/2026, kiểm người bán KB2 2.3: người nhập kho thường không có quyền sửa sản phẩm), kèm `errors["lines.<i>"]`, `productId` (sản phẩm đang giữ tên, dòng đầu) và `productIds: { "lines.<i>": productId }` để FE mở thẳng trang sản phẩm đó; phiếu giữ `counting`. Sản phẩm cha tạo lúc ghi sổ có **mô tả trống** (mô tả lên sàn); số phiếu chỉ ghi ở nhật ký `create` (`after.fromReceipt`), không vào ô Mô tả (KB2 2.5). `POST /purchasing/goods-receipts` lập phiếu gồm cả dòng sản phẩm mới chưa có SKU. Dòng phiếu `GoodsReceiptLine` (FE `src/types/purchasing.ts`): `variantId: string | null`, `sku: string | null` (null khi dòng sản phẩm mới chưa ghi sổ), `isNew: boolean` (dòng đề nghị là sản phẩm mới), `productName` là tên cha (mới hoặc có sẵn), `attributesLabel` ghép giá trị phân loại dự kiến; các trường số như cũ.

Phiếu nhận: `counting → matched` (post, chỉ khi không thiếu; ngược lại `has_shortage`), `counting → short` (post_short, khi thiếu > 0), `counting → cancelled` (lý do). Dòng: `thiếu = báo giao − đạt − lỗi giữ − trả tại chỗ`; `đạt + lỗi giữ + trả tại chỗ ≤ báo giao`, `đạt + lỗi giữ ≤ còn chờ` (`over_outstanding`); có thiếu, lỗi hoặc trả tại chỗ thì bắt buộc `reason`. Cách giao `driver_left` mà có lỗi giữ hoặc thiếu > 0 thì phiếu phải có ít nhất một tệp đính kèm (ảnh mở thùng, mục 14.3) trước khi ghi sổ; thiếu thì 422 `evidence_required` (`25-vong-doi-ly-tuong.md` mục 4.1). Ghi sổ: đạt vào tồn thực theo giá đề nghị, lỗi giữ vào chờ xử lý và sinh phiếu trả NCC nháp (ghi ở `followUps`), "đang về" giảm theo đạt + lỗi. `short → resolved` khi ghi kết quả: `follow_up` (số phiếu nhận khác, cùng đề nghị, chưa huỷ; sai thì `errors.followUpNumber`), `close_short` (cần `request.approve`, lý do; đóng do giao thiếu cả đề nghị), `supplier_wrong` (lý do). Ghi lần hai: 409 `resolution_recorded`.

Bổ sung khi làm #109 (29/10/2026): ghi sổ (`post`, `post_short`) cần người khác người lập **đề nghị**, trừ CEO và khách thuê một người (phiếu đánh dấu `self_approved`); phiếu chưa có dòng nào báo giao > 0 thì 409 `empty_document`; `đạt + lỗi giữ ≤ còn chờ` kiểm lại lúc ghi sổ, nên hai phiếu cùng nhận hết còn chờ thì phiếu ghi sổ sau nhận 422 `over_outstanding`. Ghi sổ xong đề nghị sang `partially_received` hoặc `received` (lịch sử nguồn hệ thống). Ghi kết quả giao thiếu `follow_up`, `supplier_wrong` là bước `resolve` (`short → resolved`) trong lịch sử phiếu. Tự Đã xử lý thiếu (`auto_resolve`, nguồn hệ thống): đề nghị nhận đủ thì mọi phiếu `short` của nó sang `resolved` với kết quả `follow_up` trỏ phiếu vừa ghi sổ; đề nghị bị đóng do giao thiếu (qua `POST /requests/:id/close_short` hoặc kết quả `close_short`, cùng một đường) thì kết quả `close_short`, ghi chú là lý do. Phiếu không ở `short` mà chưa có kết quả thì `short-resolution` trả 409 `invalid_transition`.

Phiếu trả NCC: `draft → pending_approval` (submit; cần NCC `supplier_required` và dòng `empty_document`) `→ sent` (approve_send, chờ xử lý giảm; NCC phải đang giao dịch, 422 `supplier_inactive`). Bổ sung khi làm commerio-backend#210 (06/11/2026): duyệt và gửi, trả về cần người khác người lập (phiếu hệ thống lập thì người gửi duyệt là người lập); ghi kết quả cần người khác người gửi; cả hai theo ngoại lệ tự duyệt mục 14.1. Lập tay, sửa: số lượng mỗi dòng không vượt chờ xử lý hiện có (422 theo dòng). Đề nghị bù hàng: `POST /requests` với `sourceReturnId` của phiếu `replaced` chưa có đề nghị bù, cùng NCC (sai thì 422 `errors.sourceReturnId`); `SupplierReturn.replacementRequest` trỏ đề nghị đó. Trả về nháp (lý do). Từ `sent`: `refunded` (record_refund, `refundAmount ≥ 1`), `replaced` (record_replaced; sau đó lập đề nghị bù hàng với `sourceReturnId`), `returned_to_us` (record_rejected, hàng quay lại chờ xử lý). Huỷ (`request.approve`, lý do, `cancelDecision: 'restock' | 'write_off'`, thiếu thì `cancel_decision_required`).

### 16.4 Mã lỗi mới

| Mã | HTTP | Khi nào |
|---|---|---|
| `all_lines_excluded` | 409 | Duyệt đề nghị mà mọi dòng đã bị loại |
| `has_receipts` | 409 | Huỷ đề nghị đã có phiếu nhận |
| `receipt_counting` | 409 | Đóng đề nghị thiếu hàng khi còn phiếu đang kiểm |
| `has_shortage` | 409 | Ghi sổ thường phiếu có thiếu |
| `no_shortage` | 409 | Ghi sổ báo giao thiếu (`post_short`) phiếu không thiếu |
| `empty_document` | 409 | Lập phiếu nhận khi đề nghị không còn dòng chờ; ghi sổ phiếu chưa có số báo giao; gửi duyệt đề nghị, phiếu trả không có dòng |
| `supplier_required` | 409 | Gửi duyệt phiếu trả chưa chọn NCC |
| `over_outstanding` | 422 | Đạt + lỗi giữ vượt còn chờ; `errors` theo dòng |
| `resolution_recorded` | 409 | Ghi kết quả giao thiếu lần hai |
| `refund_required` | 422 | Ghi hoàn tiền thiếu số tiền |
| `cancel_decision_required` | 422 | Huỷ phiếu trả không chọn cách xử lý hàng |
| `follow_up_invalid` | 422 | Số phiếu giao bù không hợp lệ |
| `supplier_inactive` | 422 | Gửi duyệt hoặc gửi lại khi NCC đã ngừng giao dịch (lúc lập, sửa thì là `validation_failed` với `errors.supplierId`) |
| `not_draft` | 409 | Sửa đề nghị không ở nháp hoặc bị trả về; sửa phiếu nhận không còn đang kiểm |
| `evidence_required` | 422 | Ghi sổ phiếu nhận `driver_left` có lỗi giữ hoặc thiếu mà chưa đính ảnh mở thùng |
| `too_many_axes` | 422 | Dòng sản phẩm mới làm sản phẩm cha quá 2 trục phân loại |
| `draft_closed` | 409 | Sửa bản soạn trước khi đề nghị đã kết thúc, hoặc sửa phần sản phẩm khi sản phẩm đã tạo (kèm `productId`) (22/11/2026) |
| `variant_created` | 422 | Sửa phần biến thể của bản soạn cho tổ hợp đã có SKU; sửa ở trang sản phẩm (22/11/2026) |
| `new_product_name_taken` | 409 | Ghi sổ phiếu nhận mà tên sản phẩm cha mới của một dòng vừa bị sản phẩm khác dùng (đổi 22/11/2026); kèm `productId`, `productIds` (mục 16.3) |

### 16.5 Nhắc việc

`GET /tasks` (mục 14.2) có năm loại của nhập hàng, quyền, mốc và thời hạn ở bảng mục 14.2 (commerio-backend#179): đề nghị chờ duyệt (`purchase_request.approve`), phiếu nhận đang kiểm quá 24 giờ (`goods_receipt.counting`), phiếu giao thiếu chưa ghi kết quả quá 7 ngày (`goods_receipt.short`), phiếu trả NCC đã gửi quá 14 ngày chưa có kết quả (`supplier_return.sent`), đề nghị đã đặt NCC quá ngày giao dự kiến chưa có phiếu nhận (`purchase_request.overdue`). Nhắc mọi phiếu đang kiểm, không riêng "người giao đã đi" (cập nhật 30/10/2026, theo 25 §4.1).

## 17. Trạng thái sản phẩm (FE#57, sơ đồ B1; đề xuất 27/10/2026)

Thay "xoá sản phẩm = lưu trữ" và "ngừng bán biến thể" ở mục 5 bằng trạng thái kinh doanh lưu trên từng SKU. Kiểu dữ liệu ở `FE/src/types/catalog.ts`, máy trạng thái ở `FE/src/lib/machines/product.ts`. Bỏ `DELETE /catalog/products/:id/variants/:variantId` và nghĩa cũ "DELETE = lưu trữ" của `DELETE /catalog/products/:id`; mã `last_variant`, `product_has_active_orders` không dùng nữa. `DELETE /catalog/products/:id?version=` chỉ còn nghĩa **xoá hẳn** sản phẩm mà mọi SKU đều `incomplete` và chưa xuất hiện ở chứng từ, listing nào (`25-vong-doi-ly-tuong.md` mục 5.1); ngược lại 409 `product_in_use`. Mỗi sản phẩm cha có mã `code` riêng, duy nhất trong công ty (`25` mục 5.4), trả ở `ProductDetail`, `ProductListItem` và nhật ký thao tác. Cách sinh (commerio-backend#204 D5): `renderSku(quy tắc danh mục, số {SEQ} của SKU đầu tiên, [])`, tức SKU đầu tiên bỏ phần `{VAL}`, không tiêu thêm số `{SEQ}` nào (bản xem trước SKU và bảng ví dụ mục 9 không đổi); sản phẩm một SKU không thuộc tính thì `code` trùng SKU; trùng mã đã có trong công ty (hai danh mục cùng quy tắc) thì thêm `-2`, `-3`… Không route nào sửa `code`. Sản phẩm có trước khi thêm cột lấy SKU của biến thể tạo sớm nhất, bỏ phần mã giá trị thuộc tính của chính biến thể đó, nên được phép lệch quy tắc hiện tại.

Sản phẩm cha không còn trạng thái lưu trữ riêng (bỏ `products.archived_at`, commerio-backend#204 PR 3): `status` của cha suy từ SKU (mục 17.1), không còn mã `product_archived`, sản phẩm mọi SKU đã lưu trữ vẫn sửa tên, mô tả, ảnh, thêm biến thể được. Tên sản phẩm không trùng (không phân biệt hoa thường) trên **mọi** sản phẩm của công ty, kể cả sản phẩm mọi SKU đã lưu trữ: trùng thì 409 `name_taken` (D4).

### 17.1 Ba lớp nhãn

| Lớp | Lưu hay tính | Giá trị |
|---|---|---|
| Độ hoàn thiện `readiness` | Tính | `incomplete` khi thiếu một trường bắt buộc chung của `25-vong-doi-ly-tuong.md` mục 5.2: tên, ít nhất 1 ảnh, ảnh phân loại đủ mọi giá trị đang dùng nếu đã có ảnh phân loại (ở cha); SKU, giá muốn bán, ngưỡng tồn, cân nặng, kích thước gói (ở SKU). Cha thiếu trường chung thì mọi SKU con `incomplete`. `missing` liệt kê phần thiếu (`name`, `image`, `variantImages`, `price`, `minQty`, `weight`, `dimensions`, `specs`). `specs` (thêm 21/11/2026, mục 5.5): cha thiếu giá trị của ít nhất một thông số `required` trong mẫu nhóm hiện tại; ô thiếu ở `ProductDetail.missingSpecFieldIds` (thông số là của cha). Tính lúc đọc, nên sửa mẫu nhóm làm đổi độ hoàn thiện của mọi sản phẩm trong nhóm mà không ghi gì. `variantImages` (commerio-backend#340): ảnh phân loại có một phần, tức là đã có ảnh cho ít nhất một giá trị của thuộc tính gắn ảnh đang được SKU chưa lưu trữ dùng mà còn giá trị đang dùng khác chưa có ảnh (mục 17.2 "Ảnh phân loại"). Chưa chọn thuộc tính gắn ảnh hoặc chưa có ảnh phân loại nào thì không tính là thiếu, SKU không `incomplete`; FE chỉ gợi ý nên thêm. Không chặn thao tác nào ngoài đẩy lên sàn (mục 18.5) |
| Trạng thái kinh doanh `businessStatus` | Lưu theo SKU | `selling`, `paused`, `discontinued`, `archived`. SKU mới luôn `selling`. `archivedAt` có giá trị khi `archived` |
| Hiện diện trên sàn `presence` | Tính từ listing chưa `delisted` của SKU, mọi gian hàng | Theo `25-vong-doi-ly-tuong.md` mục 5.1 (commerio-backend#204 D8, Thành sửa 16/11/2026), xét lần lượt: `live` nếu có listing `live`; không thì `error` nếu có listing `push_failed`, `rejected`, `platform_hold`; không thì `pending` nếu có listing `pushing`, `under_review`; còn lại `not_listed`. `hidden` không tính là `live` (SKU tạm ngừng thì nhãn chính đã là `paused`). Kèm `hasListingError` (có listing `push_failed`, `rejected`, `platform_hold`, **kể cả khi** đã có listing `live`) và `listingCount` (số listing chưa `delisted`) |

Nhãn chính `VariantMainLabel` của SKU có 7 giá trị: trạng thái kinh doanh khác `selling` thì lấy trạng thái đó (`archived`, `discontinued`, `paused`); `selling` thì lấy hiện diện (`live`, `error`, `pending`, `not_listed`). `error` là nhãn chính khi SKU đang bán không có listing `live` nào mà có listing lỗi. SKU `live` có listing lỗi ở gian hàng khác vẫn mang nhãn `live`; FE hiện thêm nhãn phụ "Listing lỗi" khi `hasListingError` (không đổi `error` thành `live` nữa). "Hết hàng" không phải trạng thái. Nhãn cha suy từ con: mọi SKU lưu trữ thì cha `status = archived` (suy ra, không lưu) và ẩn khỏi danh sách mặc định; có SKU `live` thì "Đang bán x/n", không thì nhãn của nhiều SKU nhất; `n` không tính SKU lưu trữ.

`ProductListItem` thêm và đổi:

| Trường | Nghĩa |
|---|---|
| `code` | mã sản phẩm cha |
| `variantCount` | số SKU chưa lưu trữ |
| `variantTotal` | số SKU, kể cả SKU đã lưu trữ |
| `labelCounts: Record<VariantMainLabel, number>` | số SKU theo nhãn chính, đủ 7 khoá, tính mọi SKU |
| `incompleteCount` | số SKU chưa lưu trữ đang `incomplete` |
| `errorCount` | số SKU chưa lưu trữ có `hasListingError`, kể cả SKU đang `live` (lỗi đếm riêng) |
| `status` | `archived` khi mọi SKU `archived`, ngược lại `active` (suy ra, không lưu) |

`ProductDetail` thêm `code`. `ProductVariant` thêm `businessStatus, readiness, missing, minQty, presence, hasListingError, listingCount, archiveBlockers`; `minQty` là ngưỡng tồn của inventory (mục 15), `null` là chưa đặt.

### 17.2 Hợp đồng API

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/catalog/products` | `product.view` | `status=active` (mặc định) là sản phẩm còn ít nhất một SKU chưa lưu trữ, `status=archived` là sản phẩm mọi SKU đã lưu trữ; thêm `businessStatus` (`selling`, `paused`, `discontinued`: có ít nhất một SKU ở trạng thái này; gửi `archived` thì 422); thêm `readiness` (`incomplete`: có ít nhất một SKU chưa lưu trữ đang `incomplete`, tức `incompleteCount > 0`; `ready`: mọi SKU chưa lưu trữ đều `ready`; giá trị khác 422 `errors.readiness`; 22/11/2026, `29-luong-san-pham.md` bước 3, lọc "Chờ hoàn thiện") | như cũ, mỗi dòng thêm các trường ở mục 17.1. Một trang dùng số câu truy vấn cố định, không theo số dòng |
| POST | `/catalog/products/:id/business-status` | `product.manage` | `{ action, variantIds? }` | `{ product: ProductDetail, applied: string[], skipped: { variantId, sku, code, reasons[] }[] }` |
| PATCH | `/catalog/products/:id/variants/:variantId` | `product.manage` | `{ version, standardPrice?, targetNetPrice?, weightG?, lengthMm?, widthMm?, heightMm? }` (số nguyên dương; `standardPrice`, `targetNetPrice` (giá muốn bán, số muốn thực nhận; đổi thì phát `catalog.variant_price_changed`) đồng; gửi `null` để xoá, bỏ trường là giữ). `weightG` 1–50.000 (gam), `lengthMm`, `widthMm`, `heightMm` 1–2.000 (mm), cùng trần với sửa hàng loạt (mục 17.5); vượt trần hoặc số lẻ thì 422 `errors.<ô>` (vd "Cân nặng tối đa 50 kg", "Chiều dài tối đa 2.000 mm", "Nhập số gam nguyên, vd 250"; commerio-backend#434). Ngưỡng tồn đặt ở mục 15 (`inventory.reorder.manage`). `version` là của SKU (`variants[].version`): sai thì 409 `version_conflict` kèm `current`; ghi được thì tăng `version` SKU, không đổi `version` sản phẩm. Không trường nào khác giá trị đang lưu thì không ghi, trả 200 bản hiện tại (gửi lại không bị 409). Không nhận `imageFileId`: ảnh phân loại đặt theo giá trị phân loại, không theo SKU (commerio-backend#340, chốt 18/11/2026; route `…/attribute-value-images` bên dưới); trường lạ trả 422. SKU còn listing chưa gỡ (US-SP-03 dòng 7, `25-vong-doi-ly-tuong.md` mục 5.1): gửi `null` cho `targetNetPrice`, `weightG`, `lengthMm`, `widthMm`, `heightMm` đang có giá trị thì 409 `listing_field_required` kèm `errors` theo trường, không ghi gì; gửi `null` cho ô đã trống vẫn 200 | `ProductDetail`. Thay bảng giá `/pricing` cũ (`19-mo-hinh-du-lieu.md` D9) |
| PUT | `/catalog/products/:id` | `product.manage` | như mục 5, thêm `imageAttributeId?` (`string \| null`; thuộc tính gắn ảnh, commerio-backend#340): bỏ trường là giữ, `null` là bỏ chọn, id là chọn hoặc đổi. Phải là một trục phân loại của sản phẩm; không phải trục, hoặc thuộc tính của công ty khác (trả như không tồn tại): 422 `errors.imageAttributeId` "Thuộc tính không phải trục phân loại của sản phẩm". Đổi sang thuộc tính khác hoặc `null` thì xoá mọi ảnh phân loại của thuộc tính cũ trong cùng giao dịch (không xoá tệp); FE hỏi xác nhận trước khi gửi ("Đổi thuộc tính gắn ảnh sẽ bỏ <n> ảnh phân loại đang có"). Thêm `originCountry?` (`string \| null`, mã nước ISO 3166-1 alpha-2, vd `VN`) và `brand?` (`string \| null`, tối đa 100 ký tự; null hoặc rỗng là không thương hiệu) (commerio-backend#340, chốt 18/11/2026): bỏ trường là giữ, `null` là xoá. Server cắt khoảng trắng hai đầu; `originCountry` viết hoa trước khi kiểm; chuỗi rỗng sau khi cắt lưu `null` cho cả `originCountry` và `brand`. Sai mã nước: 422 `errors.originCountry` "Mã nước không hợp lệ (2 chữ cái, vd VN)"; quá 100 ký tự: 422 `errors.brand` | Gửi `imageFileIds: []` khi sản phẩm còn ảnh và có SKU nào còn listing chưa gỡ: 409 `listing_field_required`, `errors.images` (US-SP-03 dòng 7) |
| PUT | `/catalog/products/:id/attribute-value-images/:attributeValueId` | `product.manage` | `{ fileId }`: tệp lấy bằng `POST /files/uploads` với `purpose: 'product_image'` như ảnh sản phẩm (JPG/PNG ≤ 1 MB, mục 5.2). Giá trị đã có ảnh thì thay, gỡ ảnh cũ không xoá tệp. Không nhận `version`, không tăng `version` sản phẩm (như P7, P13): gửi lại cùng tệp trả 200 bản hiện tại | `ProductDetail`. Sản phẩm không có hoặc của công ty khác: 404. Sản phẩm chưa chọn thuộc tính gắn ảnh: 422 `errors.attributeValueId` "Sản phẩm chưa chọn thuộc tính gắn ảnh". `attributeValueId` không phải giá trị của thuộc tính gắn ảnh, hoặc không SKU nào của sản phẩm (kể cả đã lưu trữ) mang giá trị đó: 422 `errors.attributeValueId` "Giá trị không thuộc thuộc tính gắn ảnh của sản phẩm". Tệp lỗi: 422 `errors.image`, câu như `errors.images` (P10): chưa tải xong, tệp của công ty khác hoặc không phải ảnh sản phẩm đều trả "Có ảnh chưa tải xong hoặc không thuộc công ty" (nguyên câu `fileProblem`, như V26; commerio-backend#340, chốt 18/11/2026) (không lộ tệp có tồn tại); `Ảnh <tên tệp> không phải JPG hoặc PNG`, `Ảnh <tên tệp> lớn hơn 1 MB` (tệp xin vé trước khi đổi luật; vé mới đã bị chặn ở `POST /files/uploads` bằng `file_type_not_allowed`, `file_too_large`, mục 5.3). Tệp gắn ở đây tính là đã gắn, việc dọn ảnh không gắn (P9) không xoá |
| DELETE | `/catalog/products/:id/attribute-value-images/:attributeValueId` | `product.manage` | — | `ProductDetail`. Gỡ ảnh của giá trị, không xoá tệp (như commerio-backend#303). Giá trị chưa có ảnh vẫn 200 bản hiện tại. Sản phẩm không có hoặc của công ty khác: 404 |
| DELETE | `/catalog/products/:id?version=` | `product.manage` | — | 204, **xoá hẳn**: chỉ khi mọi SKU `incomplete`, không SKU nào sinh từ đề nghị nhập, và không SKU nào đã dùng ở tồn kho (thẻ kho, dòng phiếu kho), nhập hàng (đề nghị nhập, phiếu nhận, phiếu trả NCC), đơn (dòng đơn, yêu cầu trả, dòng kiện, kiện trả không khớp), sàn (listing kể cả đã gỡ, ghép chờ duyệt, lần tính giá), ở mọi trạng thái; ngược lại 409 `product_in_use`. Sai `version` (của sản phẩm): 409 `version_conflict` kèm `current`. Xoá cùng một giao dịch biến thể, ảnh gắn (không xoá tệp), thông tin theo sàn, dòng ngưỡng tồn; ghi nhật ký `delete`. Lưu trữ dùng `business-status` (`archive`) |
| POST | `/catalog/products/:id/variants` | `product.manage` | như cũ | tổ hợp trùng SKU đã lưu trữ: 409 `variant_archived` kèm `variantId` (dùng Khôi phục, không bán lại ngầm) |

Màn hình (02/01/2027, Thành chốt): FE cho nhập cạnh gói hàng bằng **cm** (một số lẻ, tối đa 200), API và DB vẫn là mm. `standardPrice` không còn ô nhập trên FE (`29-luong-san-pham.md` mục 2); route vẫn nhận trường này.

Không có `variantIds` thì áp cho mọi SKU con: SKU không có thao tác này từ trạng thái hiện tại nằm trong `skipped` (`invalid_transition`), SKU bị chặn lưu trữ nằm trong `skipped` với `reasons`. Có đúng một `variantIds` mà không làm được thì trả lỗi như máy trạng thái khác: 409 `invalid_transition` hoặc 409 `archive_blocked` kèm `reasons`. Mỗi SKU đổi trạng thái ghi một dòng nhật ký `catalog.product_variants`.

**Ảnh phân loại** (commerio-backend#340, chốt 18/11/2026): lưu theo giá trị của một thuộc tính phân loại (thuộc tính gắn ảnh, ví dụ Màu), không theo SKU; áo 3 màu × 4 size có 3 ảnh. Lý do: TikTok chỉ cho gắn ảnh vào một sales attribute và bắt đủ ảnh cho mọi giá trị của nó (mô tả `sku_img` trong OAS Create Product: "You can attach images to only 1 type of sales attribute, and you must attach an image for each value of the chosen attribute."); Lazada chỉ nhận ảnh ở Variation1; lưu theo SKU thì hai SKU cùng màu có thể mang hai ảnh khác nhau, thêm size mới lại phải tải ảnh. Bảng ở `19-mo-hinh-du-lieu.md` mục 3.2 (`products.image_attribute_id`, `product_attribute_value_images`). Commerio không ép thuộc tính gắn ảnh phải là trục đầu; adapter Lazada tự đặt thuộc tính gắn ảnh thành Variation1 khi gửi (phần channel, commerio-backend#295).
- Bỏ một trục đang là thuộc tính gắn ảnh (chỉ làm được khi cha chưa có listing chưa `delisted`, xem khoá trục bên dưới): `image_attribute_id` về `null` và xoá mọi ảnh phân loại của sản phẩm trong cùng giao dịch, không xoá tệp.
- Đặt, thay, gỡ ảnh phân loại khi sản phẩm có listing chưa `delisted`: được, như sửa các trường chung khác của cha (`25-vong-doi-ly-tuong.md` mục 6.4 "Sửa trường chung của cha"). App không tự đẩy: ảnh mới lên sàn khi người dùng đưa nội dung lên bằng `update-content` (mục 18.3), listing theo đúng luật `update_content` (giữ `live` kèm `pendingRevision`, hoặc `request_review` khi sàn ngừng bán bản cũ để duyệt). Route này hiện chưa mang ảnh: mở rộng `update-content` để mang ảnh phân loại thuộc commerio-backend#295 (#293 đã đóng 17/11/2026; commerio-backend#340, chốt 18/11/2026); gửi ảnh phân loại khi đẩy mới thuộc commerio-backend#295. Gỡ ảnh làm ảnh phân loại còn một phần (còn giá trị khác có ảnh) thì SKU `incomplete` (`missing` có `variantImages`, mục 17.1) và lượt đẩy sau bị chặn `variant_images_missing` (mục 18.5) tới khi đủ ảnh hoặc gỡ hết ảnh phân loại.
- Chặn đẩy chỉ khi ảnh phân loại có một phần: TikTok báo `12052522` khi một số SKU có ảnh mà SKU khác không, không gửi ảnh nào thì vẫn tạo được; Lazada không bắt ảnh phân loại. Chưa chọn thuộc tính gắn ảnh hoặc chưa có ảnh phân loại nào thì không chặn, chỉ gợi ý nên thêm. Chặn hay không do adapter của sàn khai (sàn đòi đủ ảnh cho mọi giá trị khi thuộc tính đã có ảnh), service không gắn tên sàn (21/11/2026, mục 18.5 `variant_images_missing`).
- **Xuất xứ, thương hiệu** (commerio-backend#340, chốt 18/11/2026): thông tin sản phẩm dùng chung mọi sàn, người dùng điền một lần ở trang sản phẩm. Ghép SKU sàn tự điền xuất xứ, thương hiệu, mô tả, cân nặng và kích thước đóng gói khi các trường này đang trống, qua cổng `fillProductFacts` (mục 11.3; commerio-backend#497, thêm 20/11/2026; `25-vong-doi-ly-tuong.md` mục 6.4). `ProductDetail` thêm `originCountry: string | null` và `brand: string | null`. Adapter từng sàn đổi sang giá trị của sàn (Lazada `country_origin_hb`, `brand`: không thương hiệu thì gửi "No Brand"; TikTok thuộc tính "Quốc gia xuất xứ", `brand_id` qua Get Brands~~, Create Custom Brands: không thương hiệu thì bỏ trống `brand_id`~~: không khớp thương hiệu nào hoặc không thương hiệu thì bỏ trống `brand_id`; tạo thương hiệu riêng qua Create Custom Brands làm sau); phần đổi thuộc channel (~~commerio-backend#295~~ commerio-backend#400, chốt 18/11/2026: TikTok "Quốc gia xuất xứ" và Lazada `brand` bắt buộc ở các category đã đo, không ai đổi thì đẩy TikTok hỏng khi spec bỏ `tier = 'product'`), không làm ở #340.
- `ProductDetail` thêm `imageAttributeId: string | null` và `attributeValueImages: { attributeValueId, fileId, url }[]` (theo thứ tự giá trị trong thuộc tính; `url` rỗng khi máy chủ chưa cấu hình link ảnh, như `sizeChart`).
- `ProductVariant` thêm `image: { attributeValueId, fileId, url } | null`: suy từ giá trị của SKU ở thuộc tính gắn ảnh, `null` khi sản phẩm chưa chọn thuộc tính gắn ảnh hoặc giá trị đó chưa có ảnh. Hai SKU cùng giá trị luôn cùng ảnh. `GET /catalog/products/:id` và cổng `getVariants` (mục 11) trả cùng trường, để channel đẩy ảnh theo từng SKU như cũ (commerio-backend#295).
- Khoá trục: thêm, bớt, đổi tên trục của sản phẩm cha khi cha có listing chưa `delisted`, và chuyển SKU sang cha khác khi SKU có listing chưa `delisted`, trả 409 `axis_locked` (mục 17.4; `25-vong-doi-ly-tuong.md` mục 5.4 "Sửa cấu trúc"). Kiểm listing qua cổng của channel (mục 11), không đọc bảng của channel. Đổi tên giá trị phân loại vẫn được. Đổi tên thuộc tính ở cấp công ty (`PUT /catalog/attributes/:id`, mục 5.2) không trả `axis_locked`: cấu trúc phân loại không đổi, sàn nhận tên mới ở lần đẩy sau.

### 17.3 Máy trạng thái

| Thao tác | Từ | Đến | Việc kèm theo |
|---|---|---|---|
| `pause` | `selling`, `discontinued` | `paused` | Listing của SKU chuyển ẩn trên sàn |
| `unpause` | `paused` | `selling` | Listing hiện lại |
| `discontinue` | `selling`, `paused` | `discontinued` | Rời gợi ý nhập lại; từ `paused` thì listing hiện lại |
| `reactivate` | `discontinued` | `selling` | |
| `archive` | `discontinued` | `archived` | Gỡ mọi listing của SKU; chặn (`archive_blocked`) khi tồn thực, đang giữ, đang về hoặc chờ xử lý khác 0, hoặc còn đề nghị nhập chưa xong, phiếu nhận đang kiểm, phiếu trả NCC chưa có kết quả, phiếu kho nháp/chờ duyệt có SKU này, **đơn mở** (`unpaid`, `processing`; dòng đơn chưa huỷ hết; commerio-backend#204 D9) có SKU này, **yêu cầu trả đang mở**, hoặc listing đang `pushing` (`25-vong-doi-ly-tuong.md` mục 5.1) |
| `restore` | `archived` | `discontinued` | Giữ SKU cũ |
| (hệ thống) | `archived` | `discontinued` | Có hàng vào tồn thực hoặc chờ xử lý (khách trả, NCC bù); bật cờ Cần xử lý (cờ Cần xử lý chưa làm: chờ khung việc commerio-backend#209, commerio-backend#204 D6) |

Ghi song song khi lưu trữ (commerio-backend#204 D10, 16/11/2026): giao dịch lưu trữ khoá dòng tồn của SKU trước khi kiểm, nên ghi sổ kho không chen vào được; đơn, yêu cầu trả, listing chỉ kiểm tại thời điểm lưu trữ. Đơn về ngay sau khi lưu trữ thì SKU tự khôi phục khi có hàng vào (dòng "(hệ thống)").

Quy tắc liên phân hệ: `discontinued`, `archived` không vào gợi ý nhập lại (`belowMin = false`) và không thêm được vào đề nghị nhập (`errors.variantId = 'SKU đã ngừng nhập'`). `paused` vẫn nhập và giữ tồn bình thường.

### 17.4 Mã lỗi mới

| Mã | HTTP | Khi nào |
|---|---|---|
| `archive_blocked` | 409 | Lưu trữ một SKU còn tồn hoặc chứng từ mở; `reasons` liệt kê lý do |
| `variant_archived` | 409 | Thêm biến thể trùng tổ hợp của SKU đã lưu trữ |
| `product_in_use` | 409 | Xoá hẳn sản phẩm đã hoàn thiện hoặc đã có chứng từ, listing |
| `too_many_axes` | 422 | Sản phẩm cha quá 2 trục phân loại |
| `axis_locked` | 409 | Thêm, bớt, đổi tên trục phân loại của sản phẩm cha có listing chưa `delisted` (mọi gian hàng), hoặc chuyển SKU có listing chưa `delisted` sang cha khác (commerio-backend#340; `25-vong-doi-ly-tuong.md` mục 5.4). Không ghi gì. Đổi tên thuộc tính ở cấp công ty (`PUT /catalog/attributes/:id`) không trả mã này: cấu trúc phân loại không đổi, sàn nhận tên mới ở lần đẩy sau |
| `listing_field_required` | 409 | Xoá trống trường bắt buộc chung (`25-vong-doi-ly-tuong.md` mục 5.2) khi còn listing chưa gỡ (trạng thái khác `delisted`, mọi gian hàng): giá muốn bán, cân nặng, kích thước của SKU có listing (PATCH SKU, sửa hàng loạt §17.5); gỡ hết ảnh của sản phẩm có SKU nào còn listing (PUT). `errors` theo trường. Ngưỡng tồn chưa chặn (commerio-backend#204, review commerio-backend#345) |
| `too_many_rows` | 400 | `PATCH /catalog/variants/bulk` quá 200 dòng (§17.5) |

### 17.5 Sửa hàng loạt có gợi ý (commerio-backend#242, FE#155; US-SP-04)

Màn hình `/catalog` chế độ sửa bảng. Cả hai route cần `catalog.product.manage`. Gợi ý chỉ được tính và trả về, **không bao giờ tự lưu**.

| Method | Đường dẫn | Vào | Ra |
|---|---|---|---|
| GET | `/catalog/variants/bulk-edit` | `search` (SKU hoặc tên sản phẩm), `groupId`, `incomplete=true`, `page`, `pageSize` (mặc định 50, tối đa 200) | `{ items: BulkEditRow[], total, page, pageSize }` |
| PATCH | `/catalog/variants/bulk` | `{ rows: BulkRowInput[] }`, tối đa 200 dòng | 200 `{ saved: { variantId, version }[], failed: BulkFailure[] }` |
| POST, PUT | ~~`/catalog/categories[/:id]`~~ `/catalog/groups[/:id]`, `PUT /catalog/settings` (19/11/2026) | `suggest?` (cấu hình gợi ý, bên dưới) | `ProductGroup`, cài đặt công ty có `suggest` |

`GET` chỉ trả SKU chưa lưu trữ của sản phẩm chưa lưu trữ, sắp theo tên sản phẩm rồi thứ tự tạo. `incomplete=true`: còn ít nhất một ô giá muốn bán, cân nặng, dài, rộng, cao bỏ trống (ngưỡng tồn và giá chuẩn không tính).

```ts
interface BulkEditRow {
  variantId; productId; productName; sku;
  attributesLabel: string;        // "Trắng / L", rỗng khi SKU không có thuộc tính
  groupName: string;
  version: number;                // version của SKU (như PATCH §17.2)
  reorderVersion: number | null;  // version dòng tồn (§15); null khi chưa có dòng, gửi null hoặc 0
  current: { standardPrice; targetNetPrice; minQty; weightG; lengthMm; widthMm; heightMm }; // số nguyên | null
  source: { purchaseRequestNumber: string; supplierName: string | null; lastCost: number | null } | null;
  suggestions: Partial<Record<'standardPrice'|'targetNetPrice'|'minQty'|'weightG'|'lengthMm'|'widthMm'|'heightMm', { value: number; basis: string }>>;
}
```

- `source`: đề nghị nhập **đã duyệt** gần nhất (theo ngày lập, từ `approved` trở đi, bỏ dòng bị loại) có SKU; chưa từng nhập thì `null`. `lastCost` là `null` khi thiếu `inventory.cost.view`.
- `suggestions` chỉ có cho ô đang trống; `basis` là câu giải thích cách ra số (FE hiện khi rê chuột vào nhãn "gợi ý"). Thiếu `inventory.cost.view` thì `basis` không nêu giá nhập.
  - `targetNetPrice` (giá muốn bán, số muốn thực nhận): giá nhập × hệ số lãi, làm tròn **lên** theo bước làm tròn; mỗi giá trị lấy ở nhóm hàng của sản phẩm, nhóm để trống thì lấy ở cài đặt công ty (hàm `productSuggestConfig`, 19/11/2026), `basis` ghi nguồn ("theo công ty" hoặc "theo nhóm <tên>") (không đặt thì bước 1 đồng). 100.000 × 1,4 = 140.000. Thiếu giá nhập hoặc hệ số thì chép từ SKU anh em.
  - `minQty`: SKU có bán trong 30 ngày gần nhất (không tính đơn huỷ) thì `ceil(bán / 30 × reorderLeadDays) + reorderSafetyQty`; chưa bán thì `reorderDefaultQty`. Thiếu cấu hình cần cho nhánh đó thì không gợi ý.
  - `standardPrice`, `weightG`, `lengthMm`, `widthMm`, `heightMm`: chép từ SKU anh em cùng sản phẩm, lấy SKU sửa gần nhất đã có số ở ô đó (`basis` nêu SKU nguồn). Đề nghị nhập không gợi ý `standardPrice`.

```ts
interface BulkRowInput {
  variantId: string; version: number;     // version của SKU
  reorderVersion?: number | null;         // bắt buộc khi gửi minQty
  standardPrice?; targetNetPrice?;        // đồng, số nguyên dương hoặc null
  minQty?: number | null;                 // 0..1.000.000; cần inventory.reorder.manage
  weightG?;   // tối đa 50.000
  lengthMm?; widthMm?; heightMm?;         // tối đa 2.000
}
// chỉ gửi ô người dùng đã sửa hoặc đã nhận gợi ý; null là xoá giá trị; bỏ ô là giữ
interface BulkFailure {
  variantId: string;                      // '' khi dòng không có variantId
  code: 'validation_failed' | 'version_conflict' | 'not_found' | 'product_archived' | 'listing_field_required';
  message: string;
  errors?: { [field: string]: string };   // theo ô
}
```

- **Từng dòng một giao dịch.** Dòng lỗi không ghi gì (kể cả sự kiện), dòng khác vẫn ghi. Luôn 200 trừ lỗi toàn request (`too_many_rows` 400, `rows` rỗng hoặc không phải mảng 422, 401, 403).
- `version_conflict`: `version` của SKU sai; hoặc `reorderVersion` sai khi có `minQty` (kèm `errors.minQty`). `validation_failed`: số không hợp lệ, trường lạ (lỗi ở `errors.<ô>`, trường lạ ở `errors.row`), SKU lặp trong cùng lần lưu (`errors.variantId`), gửi `minQty` khi thiếu `inventory.reorder.manage` (`errors.minQty`). `listing_field_required`: dòng xoá trống giá muốn bán, cân nặng, kích thước của SKU còn listing chưa gỡ (§17.4), kèm `errors.<ô>`. Một ô sai làm cả dòng không ghi.
- Cách ghi giống `PATCH` một SKU (§17.2): chỉ ghi ô khác giá trị đang lưu, gửi lại đúng giá trị thì không ghi, không tăng `version`, `saved[].version` là `version` hiện tại của SKU. Ghi nhật ký thao tác từng SKU.
- Đổi `targetNetPrice` phát `catalog.variant_price_changed` (§11.2) cho từng SKU, mỗi SKU một sự kiện; đổi `standardPrice` không phát. `minQty` ghi vào ngưỡng tồn như `PUT /inventory/stock/:variantId/reorder-rule` (§15), `null` là bỏ ngưỡng.
- **Cấu hình gợi ý** (`suggest`, năm giá trị; đổi 19/11/2026: công ty đặt mặc định ở `/catalog/settings`, nhóm hàng ghi đè; `null` ở nhóm là theo công ty, `null` ở công ty là không gợi ý, riêng `priceRounding` null là bước 1 đồng): `marginCoefficient` (≥ 1, tối đa hai chữ số thập phân, 1,4 là lãi 40%), `priceRounding` (đồng, ≥ 1), `reorderLeadDays`, `reorderSafetyQty`, `reorderDefaultQty` (≥ 0). `POST` không gửi `suggest` thì cả năm là `null`; `PUT` không gửi `suggest` thì giữ nguyên. ~~gửi thì thay cả năm~~ Đổi 22/11/2026 (kiểm người bán KB2 2.10, commerio-backend#554): gửi `suggest` thì **trường vắng là giữ** (`POST`: chưa đặt), `null` là xoá; trước đây thiếu một trường là 422. `GET /catalog/groups`, `GET /catalog/settings` luôn trả `suggest`.
- Chưa làm (để sau): nhập từ file Excel theo mẫu (AC6 của US-SP-04); ~~chép danh mục sàn và thuộc tính sàn từ sản phẩm cha cùng danh mục gần nhất (chưa có route ghi `product_channel_specs`).~~ Bỏ 18/11/2026: category và attribute sàn chọn theo sản phẩm lúc đẩy, lưu ở `channel.product_specs` (mục 18.5); gợi ý category dùng API gợi ý của sàn ~~(chỉ)~~ và category công ty đã dùng gần đây (`recent` của `category-suggestions`, mục 18.5; thêm 19/11/2026); gợi ý theo sản phẩm tương tự làm sau.

## 18. Gian hàng và listing (FE#58, sơ đồ C1, C2; đề xuất 27/10/2026)

Thay trạng thái gian hàng ở mục 7 (`connected/expiring/deauthorized/disconnected`) và "đã đẩy / chưa đẩy" của listing bằng hai máy trạng thái. Kiểu dữ liệu ở `FE/src/types/shop.ts`, máy trạng thái và khác biệt theo sàn ở `FE/src/lib/machines/channel.ts`.

### 18.1 Gian hàng

#### Danh sách gian hàng và sàn kết nối được (29/10/2026, FE#99 / commerio-backend#163)

**Trạng thái:** đường dẫn và response danh sách gian hàng dưới đây được đối chiếu với router/OpenAPI BE hiện có. Endpoint danh sách sàn là phần mới của #163, **chưa triển khai** tại lúc đối chiếu. Cách FE lọc/phân trang bên dưới là **đề xuất chờ Thành (BE) và Khoa (FE) duyệt**, chưa thay thế quyết định đã duyệt khác.

Mọi đường dẫn trong bảng tính từ `/api/v1`, theo quy ước chung. Module `channel` được mount tại `/api/v1/channel`; không dùng `/api/v1/shops/platforms`.

| Method | Đường dẫn | Quyền | Response | Tình trạng |
|---|---|---|---|---|
| GET | `/channel/shops` | `channel.shop.view` | `{ items: Shop[] }`; toàn bộ gian hàng thuộc công ty trong token, gồm `connecting`, `active`, `needs_reauth`, `disconnected`; cũ trước | BE hiện có, schema `ShopList`. Không có `total`, `page`, `pageSize`; BE hiện không xử lý `search`, `platform`, `status` |
| GET | `/channel/shops/platforms` | `channel.shop.view` | `{ items: ShopPlatform[] }`, với `ShopPlatform = { platform: string, name: string, connectable: boolean, reason: string \| null, methods: ('oauth' \| 'token')[], capabilities: ShopCapabilities }` (`connectable`, `reason` theo 18.7.3; `ShopCapabilities` theo 18.4) | Có từ commerio-backend#163; `platform` là mã sàn BE hỗ trợ, không phải nhãn hiển thị. `capabilities` có từ commerio-backend#264 (#200). `connectable: false` và `reason` (18.7.3) có từ commerio-backend#284 (#200) |

Quy tắc endpoint mới theo phạm vi #163:

- ~~Chỉ trả sàn có adapter đã đăng ký **và** đủ cấu hình cho ít nhất một cách nối. Các mục trả về có `connectable: true`~~ (đổi 06/11/2026, 18.7.3: trả cả sàn chưa kết nối được, `connectable: false` kèm `reason`). FE vẫn kiểm cờ này trước khi cho kết nối.
- `methods` là các cách nối dùng được trên môi trường này, mỗi adapter tự khai theo chuẩn sàn của nó (`connectMethods()` của `MarketplaceAdapter`): `oauth` (`authorize-url` rồi `callback`), `token` (dán token lấy trên console của sàn, `POST /channel/shops/:platform/token`). Lazada: có key, secret thì có `token`; có thêm `LAZADA_REDIRECT_URL` thì có cả `oauth`. FE hiện nút theo `methods`, không viết cứng theo sàn.
- ~~Không có adapter đủ cấu hình thì trả **200 `{ items: [] }`**~~ (đổi 06/11/2026, 18.7.3: danh sách có thể không rỗng mà không mục nào `connectable: true`). Không trả khóa, token, secret hoặc URL nội bộ.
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
| (OAuth lần đầu) | — | `connecting` | `shop.connect` | Callback trả `created: true`; FE mở wizard thiết lập. Ghép gọi được (token đã có); chưa đẩy, chưa lấy đơn. Đẩy chỉ khi gian hàng `active` (409 `shop_not_active`; `25-vong-doi-ly-tuong.md` mục 6.3) |
| `finish_setup` | `connecting` | `active` | `shop.connect` | Xem 18.2 |
| `lose_auth` | `connecting`, `active` | `needs_reauth` | hệ thống | Refresh token thất bại, hết hạn uỷ quyền, hoặc sàn trả lỗi mất uỷ quyền khi gọi API (seller gỡ ứng dụng). Từ `connecting`: seller gỡ app khi đang thiết lập (commerio-backend#171). Việc cập nhật tồn lên sàn xếp hàng chờ (`pendingJobs`), listing chuyển `stockSync = pending` |
| `reconnect` | `needs_reauth`, `disconnected` | `active` | `shop.connect` | Dùng lại bản ghi cũ; chạy hàng chờ, lấy đơn từ `lastOrderSyncAt`. Listing gỡ do ngắt mà sản phẩm trên sàn vẫn còn: tạo **bản ghi listing mới** ở `live`, liên kết bản cũ (`delisted` vẫn là kết thúc, `25` mục 6.1). Callback trả `reconnect: { pulledFrom, relisted, jobsRun }` |
| `disconnect` | `connecting`, `active`, `needs_reauth` | `disconnected` | `shop.disconnect` | Kiểm trước, theo thứ tự: chuyển trạng thái hợp lệ, `version`, **không còn đơn chưa `completed` hoặc `cancelled`** (409 `shop_has_open_orders`, `25-vong-doi-ly-tuong.md` mục 6.1). Qua hết mới cập nhật tồn lên sàn 0 (khi `zeroStock: true`), rồi ngắt trong giao dịch khoá dòng gian hàng. Listing còn trên sàn chuyển `delisted` (đánh dấu gỡ do ngắt). Hàng chờ bỏ. Xoá token |
| `resume_setup` (chỉ BE) | `needs_reauth`, `disconnected` | `connecting` | `shop.connect` | Nối lại gian hàng ngắt hoặc mất uỷ quyền khi chưa thiết lập (chưa có `orderCutoffAt`; `active` bắt buộc có mốc này): về `connecting` để chạy thiết lập, callback trả `created: false`, `reconnect: null` (commerio-backend#103) |

"Sắp hết hạn" không còn là trạng thái: là nhãn phụ khi `active` và `tokenExpiringSoon` (BE tính, cách tính ở 18.4). Việc cần làm `shop.reauth` lấy gian hàng `needs_reauth` (quá hạn) hoặc sắp hết hạn (sắp đến hạn).

`Shop` thêm `orderCutoffAt` (thời điểm bắt đầu lấy đơn, null khi chưa thiết lập) và `pendingJobs`. `listingCount` chỉ đếm listing còn trên sàn.

### 18.2 Thiết lập lần đầu (commerio-backend#104)

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/shops/:id/setup` | `shop.connect` | | `{ suggestions: { externalSkuId, title, variantId, sku, available, platformStock }[], unmatchedRemote }`. ~~Gợi ý là SKU sàn có SKU người bán trùng SKU Commerio.~~ (đổi 06/11/2026, 18.7.5: gợi ý gồm mọi SKU người bán trên sàn, mỗi dòng có `match: 'sku' \| 'name' \| 'none'` và `score`). Gian hàng không ở `connecting`: 409 `invalid_transition` |
| POST | `/channel/shops/:id/setup` | `shop.connect` | `{ ~~externalSkuIds~~ decisions, openingStock: 'push' \| 'stocktake', returnWindowDays? }` (18.6.2; đổi 06/11/2026, 18.7.5: `decisions` thay `externalSkuIds`, `externalSkuIds` còn nhận tới hết đợt 2) | `{ shop, matched, stocktakeNumber }` |

Kiểm: `openingStock` hợp lệ; mọi ~~`externalSkuIds`~~ `decisions[].externalSkuId` còn trong gợi ý (đổi 06/11/2026, 18.7.5). Sai thì 422 với `errors` theo trường. Mỗi SKU chọn tạo listing `live` (listing có sẵn trên sàn). `push`: ~~đẩy số có thể bán ngay~~ đẩy giá ngay; số có thể bán đẩy sau lượt kéo đơn còn mở, để kiện chưa rời kho đã giữ hàng (đổi 06/11/2026, commerio-backend#198, 18.6.2). `stocktake`: ~~SKU có số trên sàn khác có thể bán giữ `stockSync = pending` và sinh một phiếu kiểm kê nháp (mục 15) gồm các SKU đó~~ sinh một phiếu kiểm kê nháp (mục 15) nguồn `shop_setup`, mỗi SKU đang bán một dòng như cổng `createOpeningStocktake` (mục 11.3), không giới hạn số dòng (đổi 09/11/2026: bỏ câu "chỉ SKU lệch số", cho khớp mục 11.3), số đếm điền sẵn bằng tồn thực; phiếu ghi sổ ~~thì cập nhật tồn lên sàn~~ và phân hàng xong thì mới cập nhật tồn lên sàn (18.6.11).

**Thời điểm bắt đầu lấy đơn `orderCutoffAt`** (~~commerio-backend#169~~ commerio-backend#198, theo `25` §6.1; chốt 02/11/2026). BE đặt, FE không gửi; FE cũ còn gửi thì BE bỏ qua. `GET /channel/shops/:id/setup` trả thêm `proposedCutoffAt` (mốc BE sẽ đặt nếu xác nhận ngay với `push`) và `firstShopOfCompany` (true thì bắt buộc kiểm kê đầu kỳ); FE chỉ hiện để người dùng xác nhận.
- `push`: mốc là lúc gọi route này.
- `stocktake`: mốc là thời điểm đếm của phiếu kiểm kê đầu kỳ (`stocktakeNumber`). Tới khi phiếu ghi sổ, gian hàng ở chế độ chờ kiểm kê lần đầu (`25` §6.1 bước 3); ghi sổ xong BE đặt lại `orderCutoffAt` theo thời điểm đếm.
- Thiết lập xong, BE kéo một lượt **đơn còn mở** (chưa bàn giao) bất kể ngày đặt, lọc theo trạng thái đơn của sàn chứ không theo mốc cập nhật. Kiện chưa bàn giao: giữ hàng. Kiện bàn giao trước mốc: chỉ lưu. Kiện bàn giao sau mốc: trừ tồn.
- Các lượt kéo sau bỏ đơn đặt trước mốc, trừ đơn đã có trong DB (đơn mở kéo ở lượt đầu vẫn nhận cập nhật).

### 18.3 Listing

`ChannelListing` thêm `status`, `rejectReason`, `pushError`, `pushAttempts`, `pendingRevision ({ status: 'auditing' | 'failed', rejectReason: string | null, at: string } | null`: bản sửa nội dung đang chờ sàn duyệt trong lúc listing vẫn `live`, commerio-backend#293; listing sang `hidden`, `platform_hold` thì giữ bản sửa vì sàn vẫn duyệt, sang `delisted` thì xoá), `categoryChange` (đổi category trên sàn, 18.5 `apply-category`, commerio-backend#467), `contentSource` (`'app' | 'platform'`: ai làm chủ tên, mô tả, ảnh của sản phẩm trên sàn; `app` khi app đẩy tạo, `platform` khi người bán tạo trên sàn rồi ghép tay hay ghép ở thiết lập, kể cả ghép SKU sàn vào listing lỗi đẩy; đẩy lại từ bản gỡ còn mã sàn, nối lại gian hàng giữ như bản cũ; commerio-backend#399), `hiddenBy ('platform' | 'zero_stock' | null)`, `outsideChange ({ kind: 'disabled' | 'price_changed', platformPrice: number | null, detectedAt: string } | null`: sàn đổi listing ngoài app, listing đang dừng bán chờ CEO quyết; `platformPrice` là giá gốc đọc được trên sàn khi `kind = 'price_changed'`, commerio-backend#360), `stockSync`, `priceSync` (`synced | pending | error`), `platformStock`. Chưa có bản ghi là `not_listed` (FE hiện "Chưa lên sàn").

| Thao tác | Từ | Đến | Ai |
|---|---|---|---|
| `push` | `not_listed` (tạo bản ghi mới), `push_failed`, `rejected`, `platform_hold` | `pushing` | `listing.manage`; gian hàng `active`; SKU `ready` (mục 17.1) và đủ trường của sàn. Chạy nền (pg-boss, mục 14.5) với khoá chống trùng theo listing. Listing `contentSource = 'platform'` đã có mã sàn: việc nền không gửi nội dung, ảnh; chỉ bật lại SKU trên sàn (sàn đang tắt), giá và tồn đẩy như sau khi ghép; kết quả theo trạng thái sàn (`live` → `live`, duyệt hay từ chối → `under_review`; sàn không còn SKU hoặc vẫn tắt → `push_failed`) (commerio-backend#399) |
| `take_over_content` | `live`, `platform_hold`, `rejected`, `push_failed` (chỉ `contentSource = 'platform'`, có mã sàn; không có `hidden`: 409 "Hiện lại listing trước khi ghi nội dung Commerio lên sàn") | `pushing` | `listing.manage` + vai trò CEO; route `take-over-content`. Việc nền ghi nội dung Commerio như đẩy lại; xong thì `contentSource = 'app'` (commerio-backend#399) |
| `take_over_failed` | `pushing` (lượt `take_over_content` xuất phát từ `live`) | `live` | hệ thống: sàn từ chối, hết lượt thử hoặc quá 30 phút; giữ `pushError`, `contentSource` vẫn `platform`, tồn và giá đánh `pending`. Lượt xuất phát từ trạng thái khác lỗi thì `fail` → `push_failed` như đẩy lại (commerio-backend#399) |
| `update_content` | `live` | giữ `live` | `listing.manage`; route `update-content` bên dưới. Theo trạng thái sàn trả về sau khi sửa: sàn vẫn bán bản cũ (TikTok `ACTIVATE`) thì giữ `live`, ghi `pendingRevision.status = 'auditing'`; sàn trả `PENDING` (ngừng bán bản cũ để duyệt) thì hệ thống chuyển tiếp `request_review`, không ghi `pendingRevision`. Lượt đồng bộ 15 phút đọc bản đang duyệt: qua duyệt, hoặc sàn báo không còn bản đang duyệt, thì xoá `pendingRevision`; trượt thì `pendingRevision.status = 'failed'` kèm `rejectReason` (sàn không nêu lý do thì câu mặc định như `reject`). Đang `auditing` hoặc `failed` gọi lại được: `pendingRevision` về `auditing`, `at` mới, `rejectReason` null. Đổi tồn, giá không đổi trạng thái, không đụng `pendingRevision` (`25-vong-doi-ly-tuong.md` mục 6.4; commerio-backend#293) |
| `request_review` | `live` | `under_review` | hệ thống, ngay sau `update_content` khi sàn ngừng bán bản cũ để duyệt bản sửa (trả `PENDING`). Lượt đồng bộ sau `approve` hoặc `reject` như listing mới đẩy |
| `go_live` / `send_review` | `pushing` | `live` / `under_review` | sàn; theo trạng thái sàn trả về sau khi tạo, không gắn cứng theo sàn: sàn báo đang bán thì `live`, đang duyệt thì `under_review` (`25-vong-doi-ly-tuong.md` mục 6.4). Tạo mới mà bước đọc lại trạng thái lỗi thì coi như đang duyệt (`send_review`), lượt đồng bộ sau `approve` hoặc `reject`; không giữ `pushing`, vì sản phẩm đã tạo trên sàn. Đẩy lại (sản phẩm đã có trên sàn) mà đọc lại lỗi tạm thì giữ `pushing`, việc nền thử lại theo 18.6.4 |
| `fail` | `pushing` | `push_failed` | sàn: lỗi vĩnh viễn, hoặc lỗi tạm thử 5 lần trong 30 phút vẫn hỏng |
| `match` | `push_failed` chưa có mã sàn | `live` | `channel.listing.match`; ghép tay SKU sàn chưa có listing (18.6.5) vào biến thể có lần đẩy hỏng (sàn có thể đã tạo sản phẩm dù báo lỗi, commerio-backend#346): dùng lại listing đó, ghi mã sàn và SKU người bán của SKU sàn, xoá `pushError`, chờ đẩy tồn và giá; không tạo listing mới. SKU người bán đổi mà đã có đơn mang SKU người bán cũ: người làm không phải CEO thì chờ CEO duyệt như đổi ghép (`pendingMapping.externalSkuId`), listing giữ `push_failed` tới khi duyệt |
| `reject` | `live`, `hidden` | `rejected` (kèm `rejectReason`) | sàn; sàn từ chối cả sản phẩm khi listing đang bán, đang ẩn (TikTok `FAILED` sau khi app bật lại sản phẩm, listing giữ `live` trong lúc duyệt lại). Mọi SKU cùng `externalProductId` đi cùng; bỏ cách ẩn. Bản sửa nội dung bị từ chối không qua cạnh này: sản phẩm vẫn `ACTIVATE` (TikTok Edit Product 202509: "the existing product stays live and remains unchanged"), listing giữ `live`, `pendingRevision.status = 'failed'` (commerio-backend#389) |
| `approve` / `reject` | `under_review` | `live` / `rejected` (kèm `rejectReason`) | sàn; duyệt theo sản phẩm nên mọi SKU cùng `externalProductId` đi cùng. Sàn trả trượt ngay sau khi tạo (TikTok `FAILED`) thì vẫn `send_review`, lượt đồng bộ sau `reject`; `fail` chỉ dành cho lỗi gọi sàn, không phải duyệt trượt |
| `hide` / `unhide` | `live` ↔ `hidden` | | hệ thống, theo trạng thái SKU (mục 17). Sàn tắt được theo SKU (`capabilities.hideBy = deactivate`: Lazada) thì tắt trên sàn, `hiddenBy = platform` (commerio-backend#224). Sàn không ẩn riêng phân loại (Shopee, TikTok) thì cập nhật tồn lên sàn 0, `hiddenBy = zero_stock`. Sàn tắt theo cả sản phẩm (TikTok, commerio-backend#224): mọi listing chưa gỡ cùng mã sản phẩm sàn đều do app ẩn (`hiddenBy = zero_stock`, không có `outsideChange`) thì tắt cả sản phẩm; `unhide` khi sản phẩm đang tắt thì bật sản phẩm sau khi mọi listing còn ẩn hay có SKU tạm ngừng của sản phẩm đã có tồn 0 trên sàn, không bật khi sản phẩm có listing có `outsideChange`. Sàn duyệt lại sau khi bật nhưng listing giữ `live`. `unhide` bỏ qua listing có `outsideChange` |
| `outside_hold` | `live` | `hidden` | sàn (lượt đồng bộ): sàn tắt SKU ngoài app (TikTok `SELLER_DEACTIVATED`, Lazada `inactive`) thì `outsideChange.kind = 'disabled'`, `hiddenBy = 'platform'`; giá gốc sàn khác `lastPushedPrice` thì `kind = 'price_changed'`, app tắt SKU trên sàn (không tắt riêng được thì tồn 0, `hiddenBy = zero_stock`). Listing `hidden` sẵn thì chỉ ghi `outsideChange`, giữ `hidden` |
| `outside_resolve` | `hidden` có `outsideChange` | `live` | `listing.manage` + vai trò CEO; route bên dưới. Xoá `outsideChange`, đẩy lại tồn |
| `hold` / `release` | `live`, `hidden` → `platform_hold` → `live` | | sàn (gỡ khoá không cần đẩy lại; người dùng cũng được đẩy lại từ `platform_hold`) |
| `delist` | mọi trạng thái còn trên sàn trừ `pushing` | `delisted` | `listing.manage`, hoặc sàn báo đã xoá sản phẩm (đồng bộ đọc `deleted`; áp cho mọi listing còn mã sàn, kể cả `rejected`, `push_failed`). `not_listed` chưa có bản ghi nên không gỡ. `delisted` là **kết thúc**: đẩy lại SKU này lên gian hàng đó tạo **bản ghi listing mới** ở `pushing` (ràng buộc duy nhất (gian hàng, SKU) chỉ áp cho listing chưa `delisted`, `25` mục 6.4). Ghép SKU sàn đã có listing sang biến thể còn listing `push_failed` chưa có mã sàn: listing lỗi đó tự `delist` trong cùng lần ghép (hoặc lúc CEO duyệt), lý do "Thay bằng ghép SKU sàn có sẵn". |

Sàn đổi listing ngoài app (đổi 17/11/2026, commerio-backend#360; `25-vong-doi-ly-tuong.md` mục 6.4): sàn tắt SKU (TikTok `SELLER_DEACTIVATED`, Lazada `inactive`) hoặc giá gốc trên sàn khác `lastPushedPrice` khi listing đang `live` thì `outside_hold`: listing sang `hidden`, có `outsideChange`, thôi đẩy số có thể bán. Giá khuyến mãi của sàn không tính là sửa giá. Không so giá khi sàn khoá giá do khuyến mãi, sàn không trả giá, hoặc lần đẩy **giá** thành công gần nhất chưa quá 15 phút (sàn có thể áp giá chậm). Lần đẩy chỉ có tồn không dời mốc này, nếu không SKU đổi tồn mỗi chu kỳ sẽ không bao giờ được so giá (commerio-backend#360, 20/11/2026). Sàn không tắt riêng SKU được (TikTok) thì app đưa tồn trên sàn về 0 (`hiddenBy = zero_stock`). Listing `hidden` do app ẩn thì giữ `hidden`, chỉ ghi `outsideChange` nếu giá bị sửa. CEO quyết bằng `POST …/outside-change/:action` hoặc gỡ bằng `delist`.

Hiện diện của SKU (mục 17.1) suy từ listing chưa `delisted`: `live` > `error` (`push_failed`, `rejected`, `platform_hold`) > `pending` (`pushing`, `under_review`) > `not_listed`; `hidden` không tính là `live`; `hasListingError` bật khi có listing lỗi kể cả lúc đã `live`. Cờ "Lệch tồn sàn" ở tồn kho (mục 15) là có listing còn trên sàn với `stockSync = error`.

**Tên trên sàn đã đổi** (commerio-backend#396). `ListingRow` và SKU sàn của `remote-products` (18.12; trước là phần tử `remote-skus`) thêm `remoteTitleChanged: { from, to, fromEn, toEn, detectedAt } | null`: listing chưa gỡ đã ghép mà tên trên sàn (hoặc tên tiếng Anh) trong bản sao SKU sàn khác tên lúc ghép; `from`/`fromEn` là tên lúc ghép, `to`/`toEn` là tên hiện tại, `detectedAt` là lần đọc bản sao đầu tiên thấy khác. Đổi lại như cũ thì cờ mất. Mốc tên đặt lại khi ghép, đổi ghép, CEO duyệt ghép, thiết lập gian hàng (tên trên sàn lúc đó), khi app đẩy (tạo, đẩy lại) hay `update-content` xong (tên app vừa gửi: chính app đổi tên trên sàn nên không bật cờ), và khi xác nhận bằng `acknowledge-title`. Cờ không dừng bán, không chặn đẩy tồn, giá: chỉ báo để CEO xem lại ghép. FE hiện nhãn "Tên trên sàn đã đổi" kèm hai tên và nút Xác nhận. Không có trên `ChannelListing`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/channel/shops/:id/disconnect` | `shop.disconnect` | `{ version, zeroStock }` | `Shop`. `zeroStock` khi gian hàng không gọi được sàn: 422 `zero_stock_unavailable` |
| DELETE | `/channel/shops/:id` | `shop.disconnect` + vai trò CEO | `{ confirm: "XOA", version }` | `ShopDeleteResult` (18.6.12). Chỉ gian hàng `disconnected` không có dữ liệu tiền (commerio-backend#398) |
| POST | `/channel/shops/:id/listings/:variantId/delist` | `listing.manage` | `{ version }` | `ChannelListing`. Sai trạng thái: 409 `invalid_transition` |
| POST | `/channel/shops/:id/listings/:listingId/update-content` | `listing.manage` | `{ version }` | `ChannelListing`. Đưa nội dung mới của sản phẩm lên sàn (`update_content` ở trên, commerio-backend#293). BE dựng nội dung từ catalog như lúc đẩy: tên, mô tả, thuộc tính bắt buộc của danh mục, kể cả thuộc tính điền từ hồ sơ công ty; không đổi ảnh, SKU, giá, tồn. Gọi sàn trong request, không chạy nền. Lỗi: listing không `live`: 409 `invalid_transition`; `version` cũ: 409 `version_conflict` kèm `current`; listing không gắn sản phẩm Commerio ("không quản tồn"): 409 `listing_unmanaged`; sản phẩm trên sàn có nhiều SKU: 409 `shared_remote_product`; ~~danh mục chưa ghép~~ sản phẩm chưa có spec của sàn: 409 `category_unmapped`; spec thiếu hoặc category đổi (18.5): 409 `spec_incomplete` (đổi 18/11/2026); sàn từ chối, kể cả ~~danh mục của sản phẩm trên sàn khác danh mục đã ghép~~ category của sản phẩm trên sàn khác category trong spec (`update-content` dùng Partial Edit, không đổi được category; đổi category bằng `apply-category`, 18.5, commerio-backend#467): 409 `marketplace_rejected` kèm câu sàn, listing không đổi; sàn lỗi tạm: 503 `marketplace_unavailable`; sàn chưa hỗ trợ (Lazada): 422 `marketplace_unsupported` |
| POST | `/channel/shops/:id/listings/:listingId/take-over-content` | `listing.manage` + vai trò CEO | `{ version }` | 202 `ChannelListing` (`pushing`). Ghi tên, mô tả, ảnh, danh mục, thuộc tính, giá của Commerio lên sản phẩm người bán đã ghép; nội dung đang có trên sàn mất, không hoàn tác (FE hỏi lại: "Ghi tên, mô tả, ảnh của Commerio lên sản phẩm này? Nội dung đang có trên sàn sẽ mất."). Ghi nhật ký thao tác. Lỗi: không phải CEO 403 `forbidden`; gian hàng chưa `active`, chờ kiểm kê, chờ phân hàng, hết token: 409 `shop_not_active`, `shop_awaiting_stocktake`, `shop_awaiting_allocation`, `shop_not_connected` (như `push`); listing `app`, chưa có mã sàn, `hidden`, trạng thái khác, đang có `outsideChange`: 409 `invalid_transition` kèm `current`; đang chờ duyệt ghép: 409 `mapping_pending`; `version` cũ: 409 `version_conflict` kèm `current`; sản phẩm trên sàn có nhiều SKU (theo bản sao SKU sàn): 409 `shared_remote_product`; thiếu dữ liệu để đẩy: 409 mã chặn của 18.5. `update-content` với listing `contentSource = 'platform'`: 409 `invalid_transition` kèm `current` ("Nội dung sản phẩm này là của người bán trên sàn; CEO dùng Ghi nội dung Commerio lên sàn"), kiểm trước khi gọi sàn (commerio-backend#399) |
| GET | ~~`/channel/shops/:id/remote-skus`~~ | `listing.match` | | **Bỏ 24/11/2026** (commerio-backend#565): thay bằng `GET /channel/shops/:id/remote-products` (18.12), phân trang theo sản phẩm sàn, cùng các trường của mỗi SKU sàn (`syncedAt`, `refresh`, `matchedVariantId`, `mode`, `listingId`, `listingVersion`, `pendingMapping`, `remoteTitleChanged`, `title`, `titleEn`) và nghĩa cũ của chúng. |
| POST | `/channel/shops/:id/remote-skus/refresh` | `listing.match` | | `{ syncedAt, refresh }` như `GET remote-products` (18.12; đổi 24/11/2026, trước là "Như `GET remote-skus`"). Nút Tải lại: lần đọc trọn trước còn trong 60 giây thì 200 trả bản sao, không gọi sàn. Không thì xếp lượt tải nền (đọc sản phẩm sửa từ lần trước rồi đọc trọn; mỗi gian hàng một lượt) và trả **202**, `refresh.status = 'running'`; đang có lượt chạy thì 202 không xếp thêm. Lỗi của sàn không trả ở đây mà ở `refresh.error` của `GET` (lượt tải thử lại một lần sau 30 giây trước khi ghi lỗi). Lần đọc trọn lỗi gần nhất chưa quá 10 phút: 429 `remote_skus_retry_later`, header `Retry-After` (giây), không xếp lượt. Gian hàng ngắt hoặc mất token: 409 `shop_not_connected`. Lượt tải tính hạn mức như thao tác bấm tay (18.6.8). Không còn trả 503 `remote_skus_busy` (commerio-backend#220 đợt 2; chạy nền từ commerio-backend#361) |
| POST | `/channel/shops/:id/listings/match` | `listing.match` | `{ externalSkuId, variantId \| null }` (`null` = "không quản tồn") | `ChannelListing`. SKU sàn chưa ghép: tạo listing `live`, không đẩy lại. Ghép sang "không quản tồn" hoặc đổi ghép đã có đơn dùng: người làm không phải CEO thì lưu `pendingMapping` và trả 202, chờ CEO duyệt (`25-vong-doi-ly-tuong.md` mục 11, US-GH-04); CEO làm thì áp luôn, ghi `selfApproved`. Ghép có hiệu lực (200, CEO duyệt, kể cả bấm lại ghép đã đúng) áp lên dòng **chưa ghép** của đơn đã nhận cùng gian hàng, cùng giao dịch (commerio-backend#237): dòng đơn và dòng kiện mang biến thể hoặc "không quản tồn", cờ `unmapped_sku` tắt; kiện chưa rời kho thử giữ hàng (kiện chỉ còn dòng "không quản tồn" sang `reserved` không qua kho); kiện đã rời kho trừ tồn bù đúng một lần (trừ kiện rời kho trước mốc kéo đơn, kiện đã hoàn, gian hàng chờ kiểm kê đầu kỳ); kiện đã giao chưa báo giao thì báo. Đổi ghép đã có đơn dùng (commerio-backend#237 PR 2; `25-vong-doi-ly-tuong.md` mục 8.1, E107) áp lên dòng **đã ghép** của đơn còn mở (`unpaid`, `processing`): kiện chưa đóng gói (`backordered`, `reserved`) nhả phần giữ theo biến thể cũ, giữ theo biến thể mới trong cùng giao dịch, thiếu hàng thì kiện về `backordered`; kiện đã đóng gói (`packed`, `awaiting_pickup`) giữ nguyên món cũ, dòng kiện mang `remapPending`, kiện bật `needs_open` với `openPurpose = remap`, mở kiện ra mới áp (mục 19.2); kiện đã rời kho, đã huỷ, đơn đã dừng giữ biến thể cũ (lệch thì phiếu kiểm kê). Đổi từ "không quản tồn" sang biến thể thì kiện chưa rời kho (kể cả đã đóng gói) nhận biến thể mới ngay, không phải dỡ kiện, vì trong hộp không có món nào theo ghép cũ. Dòng đơn đổi cùng dòng kiện: dòng của kiện chờ dỡ giữ ghép cũ tới khi kho mở kiện. Đổi về như cũ khi kiện còn đóng thì bỏ dấu. Bấm ghép lại đúng ghép hiện tại là cách áp cho đơn về trước đó. Lỗi khi áp: 500, listing và đơn không đổi. `channel.listing.match` là quyền riêng chỉ để ghép (CEO, Admin, Sale; Thành chốt 05/11/2026): không đẩy, gỡ hay đổi giá trên sàn, việc đó vẫn cần `listing.manage` |
| GET | `/channel/shops/:id/listings/match-preview` | `listing.match` | query `externalSkuId`, `variantId` | `{ platform: { stock: number, price| null, price: string | null, syncedAt }, app: { stock: number | null, price: string | null }, stockWillPush: boolean, stockHeldReason: 'shop_waiting_opening' | 'not_counted' | null, priceWillPush: boolean }`. Xem trước khi lưu ghép: đọc bản sao SKU sàn (`syncedAt` = giờ đọc SKU đó) và số của app, không gọi sàn, không ghi. `platform.price` là giá gốc trên sàn, null khi bản sao chưa có. `app.stock` null khi SKU chưa có số tồn; `stockWillPush` false khi `stockHeldReason` khác null, `stockHeldReason` xét gian hàng chờ kiểm kê lần đầu trước, rồi SKU chưa có số tồn (`25-vong-doi-ly-tuong.md` mục 6.4). FE gọi khi người dùng chọn một cặp trong hộp ghép, hiện bảng sàn và app trước nút Lưu (commerio-backend#460). SKU sàn không có trong bản sao: 422 `errors.externalSkuId` như `listings/match`; biến thể không thuộc công ty: 422 `errors.variantId` |
| POST | `/channel/shops/:id/listings/:listingId/mapping/:action` | `listing.manage` + vai trò CEO | `action` = `approve` \| `reject`; `{ version, reason? }` (`reject` bắt buộc lý do) | `ChannelListing`. Duyệt: áp ghép mới, rồi áp lên dòng chưa ghép của đơn đã nhận như `listings/match`. Đổi ghép đã có đơn dùng áp lên đơn đã nhận như `listings/match` (commerio-backend#237 PR 2) |
| POST | `/channel/shops/:id/listings/:listingId/acknowledge-title` | `listing.manage` | `{ version }` | `ChannelListing`. Xác nhận tên trên sàn đã đổi: mốc tên lúc ghép thành tên hiện tại trong bản sao (cả tên tiếng Anh), xoá `remoteTitleChanged`, tăng `version`, ghi nhật ký thao tác. Không gọi sàn, không đổi tên trong catalog. Không có cờ hoặc listing đang `pushing`: 409 `invalid_transition` kèm `current`; `version` cũ: 409 `version_conflict` kèm `current` (commerio-backend#396) |
| POST | `/channel/shops/:id/listings/:listingId/outside-change/:action` | `listing.manage` + vai trò CEO | `action` = `restore` \| `accept-price`; `{ version }` | `ChannelListing`. `restore`: đẩy lại giá app, bật SKU trên sàn, `hidden → live`. `accept-price`: lấy `outsideChange.platformPrice` làm giá ghi đè tay của listing (`priceSource = 'override'`), bật SKU, `hidden → live`; chỉ với `kind = 'price_changed'`. Gỡ dùng route `delist`. Không có `outsideChange`: 409 `invalid_transition`. `accept-price` với `kind = 'disabled'`: 409 `invalid_transition`. Giá sàn dưới giá thấp nhất: 422 `below_floor`. Sản phẩm đang tạm ngừng: `restore`, `accept-price` xoá `outsideChange` nhưng listing giữ `hidden`. Sàn tắt theo cả sản phẩm (TikTok): `restore` quyết cho mọi listing cùng sản phẩm có `outsideChange.kind = 'disabled'`; listing còn ẩn hay có SKU tạm ngừng trong sản phẩm được đẩy tồn 0 trước khi bật sản phẩm, đẩy 0 lỗi thì 409 `marketplace_rejected` và không bật |
| POST | `/channel/shops/:id/listings/push` | `listing.manage` | `{ variantIds }` (18.5) | thêm `status` vào từng kết quả. Thất bại theo dòng: `push_in_progress`, `price_missing` và các mã ở 18.5. Listing `platform_hold` đẩy lại được, không phải mã chặn (đổi 11/11/2026) |

Sàn giả lập (mục 14) thêm sự kiện: `shop.deauthorized`, `shop.outage` (bật/tắt lỗi tạm), `listing.push_timeout`, `listing.approved`, `listing.rejected` (chỉ Lazada, TikTok), `listing.hold`, `listing.release`. Sự kiện listing nhận `params.sku` (SKU Commerio hoặc SKU người bán), bỏ trống thì áp cho mọi listing hợp lệ.

### 18.4 Kết nối sàn thật và đồng bộ theo SKU (commerio-backend#103, #104; FE#73; đề xuất 28/10/2026)

Đường dẫn dùng `:platform` (`lazada`, sau này `shopee`, `tiktok`) theo adapter sàn ở #103. BE kiểm `:platform` theo danh sách adapter đã đăng ký, không theo danh sách viết cứng (commerio-backend#170). Sàn chưa có adapter, hoặc adapter chưa có năng lực đó: 422 `marketplace_unsupported` (mục 1.1 R9).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/shops` | `shop.view` | | `{ items: Shop[] }` (R6), cũ trước. Thay `Page<Shop>` của mock cũ |
| GET | `/channel/shops/:id` | `shop.view` | | `Shop` kèm `statusHistory` (R7). Công ty khác: 404 |
| PATCH | `/channel/shops/:id` | `shop.connect` | `{ version, returnWindowDays?, displayName? }` (`displayName` thêm 24/11/2026, commerio-backend#565) | `Shop`. 422 `validation_failed` (body: `returnWindowDays` số nguyên 1–60; `displayName` chuỗi 1–60 ký tự sau khi bỏ khoảng trắng hai đầu, hoặc `null` để về tên sàn; không trường lạ) → 404 → 409 `version_conflict` kèm `current` → 422 `errors.returnWindowDays` khi sàn `returnWindow = platform_status`. Mọi trạng thái gian hàng; ghi nhật ký thao tác (commerio-backend#362, thêm 17/11/2026) |
| GET | `/channel/shops/:platform/authorize-url` | `shop.connect` | | `{ url }`. `state` là token ký, hết hạn sau 10 phút, gắn công ty, người bấm và sàn (không lưu DB, không cần Redis). Query `shopId` (tuỳ chọn): FE gửi khi bấm Kết nối lại một gian hàng có sẵn, `state` mang theo `shopId` đó; không gửi khi Thêm gian hàng. Gian hàng công ty khác: 404. Gian hàng thuộc sàn khác `:platform`: cũng 404. `shopId` sai dạng (không phải uuid), rỗng hoặc gửi hai lần: 422 `validation_failed` `errors.shopId` (commerio-backend#398). Gian hàng đã ngắt (`disconnected`) vẫn nhận `shopId`: nút Kết nối lại có cả ở gian hàng đã ngắt. Không có `shopId` thì gian hàng nhận ra theo mã seller sàn trả về: seller đã có thì nối lại, chưa có thì tạo mới. FE chuyển trang sang `url` |
| POST | `/channel/shops/:platform/callback` | `shop.connect` | `{ state, params: Record<string, string> }` | 201 khi có gian hàng tạo mới, 200 khi chỉ nối lại: `{ shop: Shop, created: boolean, reconnect: { pulledFrom, relisted, jobsRun } \| null, shops: { shop, created, reconnect }[] }` như 18.1. `params` là mọi query trên URL callback trừ `state` (Lazada: `code`; Shopee: `code` kèm `shop_id` hoặc `main_account_id`), adapter tự đọc (commerio-backend#170). Một lần uỷ quyền có thể gắn nhiều gian hàng (tài khoản chính Shopee): `shops` đủ cả, `shop`/`created`/`reconnect` là của phần tử đầu. ~~FE mở wizard khi chỉ một gian hàng và `shop.status = connecting`; nhiều gian hàng thì về danh sách~~ (đổi 06/11/2026, 18.7.4: FE hiện màn kết quả, nhiều gian hàng là màn `multiple_shops`; người dùng bấm từ màn đó sang wizard hoặc về danh sách). `state` mang `shopId` (commerio-backend#398): BE đọc gian hàng đó trước khi đổi mã lấy token; gian hàng không còn (xoá giữa hai bước) thì 404, mã uỷ quyền chưa bị dùng. Sàn trả nhiều gian hàng mà có gian hàng đó thì nối tất cả như khi không có `shopId`; không có thì 409 `shop_mismatch`, `actual` là gian hàng đầu tiên sàn trả. Thứ tự lỗi: 422 `oauth_state_invalid` → 409 `company_mismatch` → 404 → (đổi mã) → 409 `shop_mismatch` → 409 `shop_connected_elsewhere`. Mỗi lần nối lại gian hàng đã có (qua `callback` hoặc `token`, mọi trạng thái trước) ghi một dòng nhật ký `update` `channel.shops` (M5): nhãn là tên gian hàng, `before`/`after` có `status`, `shopName`, `accessExpiresAt`, `refreshExpiresAt`, `after.connectedVia` là `oauth` hoặc `token`, không có token; tạo mới không ghi |
| POST | `/channel/shops/:platform/token` | `shop.connect` | `{ accessToken, refreshToken?, shopId? }` | Như `callback`. Nối bằng token lấy trên console của sàn: shop thử Lazada không có mật khẩu nên không đi OAuth được (`tich-hop-san/lazada.md` §2). Có `refreshToken` thì BE làm mới một lần để biết hạn; không có thì `accessExpiresAt`, `refreshExpiresAt` là null, hết hạn thì dán token mới (commerio-backend#103). `shopId` (tuỳ chọn, commerio-backend#398): FE gửi khi dán token ở nút Kết nối lại, không gửi khi Thêm gian hàng; kiểm như `authorize-url` trước khi gọi sàn (sai dạng, rỗng: 422 `errors.shopId`; không có, công ty khác, sàn khác: 404; đã ngắt vẫn nhận). Token ra seller khác gian hàng đó, hoặc ra nhiều gian hàng mà không có gian hàng đó: 409 `shop_mismatch` cùng dạng `expected`, `actual` như `callback`, không ghi gì, không log token. Gian hàng mất giữa lúc gọi sàn và lúc ghi: 404, không tạo dòng mới. Thứ tự lỗi: 422 → 404 → (gọi sàn) → 409 `shop_mismatch` → 409 `shop_connected_elsewhere` |

Trang FE `/channel/:platform/callback` là URL cố định sàn trả về, phải trùng Callback URL khai ở App Console (`LAZADA_REDIRECT_URL`). Trang này chuyển tiếp sang `/c/:companyId/channel/shops/oauth-callback/:platform` kèm nguyên query, và trang đó đọc `state`, `error` trên URL và gửi mọi query còn lại vào `params`, không tự chọn tham số theo sàn (FE#103). Có `error` (người dùng bấm từ chối trên sàn) thì FE báo và không gọi BE. Từ 06/11/2026 trang này hiện màn kết quả thay vì toast rồi chuyển trang (18.7.4). Seller ngoài whitelist của app (app in-house đang thử) bị Lazada chặn ngay trên trang uỷ quyền, không có `code`: BE không nhận được lỗi này nên không có mã `seller_not_whitelisted` (tài liệu Lazada "Seller authorization" FAQ Q2; `/auth/token/create` chỉ có lỗi `MissingParameter`, `IncompleteSignature`, `InvalidCode`).

Mã lỗi mới:

| HTTP | `code` | Khi nào | FE báo |
|---|---|---|---|
| 422 | `oauth_state_invalid` | `state` sai hoặc quá 10 phút | Phiên kết nối đã hết hạn, bấm Kết nối lại |
| 409 | `shop_connected_elsewhere` | Seller đang gắn (chưa ngắt) với công ty khác | Gian hàng này đã kết nối ở công ty khác |
| 409 | `shop_mismatch` | `state` (hoặc body `token`) có `shopId` nhưng mã seller sàn trả về khác gian hàng đó (đăng nhập nhầm tài khoản trên sàn, dán nhầm token). Kèm `expected`, `actual` (`{ name, externalShopId }`; `actual.name` null khi seller chưa có trong công ty). BE bỏ token vừa nhận, không đổi trạng thái gian hàng nào. Seller sàn trả đang gắn công ty khác cũng là `shop_mismatch` (`actual.name` null, không lộ tên gian hàng của công ty khác), không phải `shop_connected_elsewhere` | Bạn vừa đăng nhập `actual`, không phải `expected`. Đăng xuất trên sàn, đăng nhập đúng tài khoản rồi kết nối lại |
| 422 | `marketplace_unsupported` | `zeroStock: true` khi ngắt, trước khi #104 làm cập nhật tồn lên sàn | Chưa hỗ trợ cập nhật tồn lên sàn 0 khi ngắt |
| 409 | `shop_has_open_orders` | Ngắt gian hàng còn đơn chưa `completed` hoặc `cancelled` (`25` mục 6.1). Kèm `openOrders` (18.6.1) | Còn `openOrders` đơn chưa xong, đợi đơn xong rồi ngắt |
| 409 | `shop_not_disconnected` | Xoá gian hàng chưa `disconnected` (18.6.12). Kèm `current: Shop` | Chỉ xoá được gian hàng đã ngắt kết nối |
| 409 | `shop_has_finance_data` | Xoá gian hàng đã có dữ liệu tiền (18.6.12). Kèm `financeData` | Gian hàng đã có dữ liệu tiền (sổ tiền, đối soát, chứng từ), không xoá được |
| 409 | `shop_has_open_inspection` | Xoá gian hàng còn phiếu kiểm hàng hoàn nháp, chờ duyệt đã quét (18.6.12). Kèm `documents` | Gian hàng còn phiếu kiểm hàng hoàn chưa ghi sổ, ghi sổ xong mới xoá được |
| 409 | `shop_busy` | Xoá gian hàng khi việc nền của nó đang chạy quá 3 giây (18.6.12) | Gian hàng đang có việc nền chạy, thử lại sau ít phút |
| 409 | `shop_not_active` | Đẩy listing khi gian hàng chưa `active` | Hoàn tất thiết lập gian hàng trước khi đẩy |
| 409 | `marketplace_unauthorized` (thêm 17/11/2026, FE#250) | `callback`, `token`: sàn coi mã uỷ quyền hoặc token là sai, hết hạn hay đã dùng (Lazada `InvalidCode`, `IllegalAccessToken`, `IllegalRefreshToken`, `InvalidRefreshToken`; TikTok `105002`, `36009005`, `101000`, `36009004` khi câu nói về token). Kèm `platformCode`, `platformMessage`. Không gian hàng nào được nối | Theo bảng câu theo ngữ cảnh dưới đây (`connect`, `token`) |
| 409 | `marketplace_rejected` | `callback`, `token`: sàn từ chối vì lý do khác (TikTok mã uỷ quyền sai như "invalid auth code"; `platformCode: no_shop` khi lần uỷ quyền hoặc token không ra gian hàng nào; `missing_parameter` khi thiếu tham số adapter cần). Kèm `platformCode`, `platformMessage` (R9). Không gian hàng nào được nối | Theo bảng câu theo ngữ cảnh dưới đây |

**Câu FE theo ngữ cảnh cho lỗi sàn chung** (thêm 17/11/2026, FE#250). `marketplace_rejected` và `marketplace_unauthorized` (R9) dùng chung cho mọi lời gọi sàn nên FE chọn câu theo việc người dùng đang làm, không dùng một câu cho mọi màn. `platformMessage` là câu gốc của sàn: ở form dán token, màn kết quả kết nối và ô lỗi đẩy listing, FE hiện trong khối "Chi tiết từ sàn" thu gọn; ở toast và dòng lỗi khác, FE nối sau câu chính dạng "Sàn báo: …". Màn không có trong bảng dùng câu mặc định.

| `code` | Ngữ cảnh | FE báo |
|---|---|---|
| `marketplace_rejected` | Mặc định | Sàn từ chối thao tác này. |
| `marketplace_rejected`, `marketplace_unauthorized` | Kết nối qua uỷ quyền (`callback`) | Sàn không nhận lần uỷ quyền này. Liên kết uỷ quyền chỉ dùng được một lần trong vài phút; bấm Kết nối lại từ đầu. |
| `marketplace_rejected` với `platformCode: no_shop` | `callback`, `token` | Tài khoản này không có gian hàng nào trên sàn. Đăng nhập (hoặc lấy token) bằng tài khoản người bán có gian hàng. |
| `marketplace_rejected`, `marketplace_unauthorized` | Dán token (`token`), Lazada | Sàn từ chối token này. Kiểm tra lại token hoặc lấy token mới ở Lazada Open Platform → Testing Tools → API Explorer. |
| `marketplace_rejected`, `marketplace_unauthorized` | Dán token, TikTok | Sàn từ chối token này. Kiểm tra lại token hoặc lấy token mới ở TikTok Shop Partner Center → API Testing Tool. |
| `marketplace_rejected`, `marketplace_unauthorized` | Dán token, sàn khác | Sàn từ chối token này. Kiểm tra lại token hoặc lấy token mới trên trang nhà phát triển của sàn. |
| `marketplace_rejected` | Báo sàn sẵn sàng giao (`POST /fulfillment/packages/:id/ready`) | Sàn chưa nhận báo sẵn sàng giao của kiện này. Tải lại kiện để xem trạng thái trên sàn rồi thử lại. |
| `marketplace_rejected` | Đẩy listing (`POST /channel/shops/:id/listings/push`) | Sàn từ chối đẩy sản phẩm. |
| `marketplace_rejected` | Đọc SKU trên sàn (tải bản sao SKU sàn, gợi ý của thiết lập) | Sàn chưa trả được danh sách SKU. Thử lại sau ít phút. `platformCode: too_many_products`: Gian hàng quá 10.000 sản phẩm, sàn không cho đọc hết danh sách. |
| `marketplace_rejected` | Huỷ đơn, xử lý yêu cầu huỷ (mục 19.3) | Sàn không cho huỷ đơn này. |
| `marketplace_unauthorized` | Mặc định | Sàn từ chối quyền truy cập của gian hàng. Kết nối lại gian hàng rồi thử lại. |

Dán token mà gian hàng đang gắn công ty khác (409 `shop_connected_elsewhere`): FE hiện cùng màn kết quả `elsewhere` như khi nối qua uỷ quyền (18.7.4), không chỉ một dòng lỗi; bước hướng dẫn thứ hai nói dán token của đúng gian hàng thay cho đăng xuất trên sàn.

Lỗi đẩy listing (`pushError`, 18.6.4) chỉ có `code`, `message`: FE dịch các câu sàn hay gặp bằng cách khớp `message` (tên sản phẩm TikTok ngoài 25–255 ký tự, thiếu ảnh bảng kích cỡ, thiếu thuộc tính bắt buộc của danh mục), câu gốc để trong "Chi tiết từ sàn"; câu không khớp hiện như cũ.

`Shop` thêm `refreshExpiresAt` (ISO, null với sàn giả lập hoặc token dán tay), `tokenExpiringSoon` (boolean, BE tính), `region` (null được), `authExpiresAt` (ISO, null được: hạn uỷ quyền seller chọn trên sàn, Shopee 7–365 ngày; Lazada không có). `pendingJobs` là 0 tới khi có hàng chờ (#102). Một seller chỉ gắn một công ty tại một thời điểm; công ty khác nối được sau khi công ty đang gắn ngắt. Access token tự làm mới khi tới **ngưỡng adapter khai** (#102, commerio-backend#171; Lazada: còn dưới 24 giờ; Shopee: access chỉ sống 4 giờ). Lazada: refresh token hết hạn sau 50 ngày và không gia hạn được ("The refresh token cannot be refreshed using the RefreshAccessToken API", [Seller authorization introduction](https://open.lazada.com/apps/doc/doc?nodeId=10533&docId=108260), tra 03/11/2026), nên `refreshExpiresAt` là mốc phải kết nối lại; app ở trạng thái Testing có access token sống ngắn hơn, ngưỡng làm mới đo trên shop thử rồi ghi vào đây. Làm mới chạy trong khoá theo gian hàng, vì refresh token của một số sàn chỉ dùng được một lần. Nhãn "Sắp hết hạn" (`tokenExpiringSoon`) **tính theo hạn gần hơn trong `authExpiresAt`, `refreshExpiresAt`, còn dưới 3 ngày**; FE dùng trường BE trả, không tự tính. Tới hạn đó thì chỉ người dùng kết nối lại được.

`ShopPlatform` (18.1) và `Shop` thêm `capabilities: { listingReview: boolean, hideBy: 'deactivate' | 'zero_stock', splitLevel: 'unit' | 'sku' | 'none', returnWindow: 'days' | 'platform_status', productSpec: boolean, contentUpdate: boolean, repackOnReopen: boolean }` do adapter khai: `listingReview` là sàn duyệt listing trước khi bán, `hideBy` là cách ẩn listing; `splitLevel` là mức tách kiện sàn cho phép (Lazada `unit`: chọn từng dòng đơn vị khi đóng gói; TikTok VN `sku`: tách theo nhóm dòng; thử 03/11/2026, `tich-hop-san/lazada.md` mục 11, `tich-hop-san/tiktok.md`); `returnWindow` là cách biết hết hạn trả hàng (mục 19, Hoàn tất). Ba cờ sau (thêm 21/11/2026, audit "Thiết kế cho nhiều sàn") BE **suy từ hàm adapter có cài**, adapter không khai tay nên không lệch với code: `productSpec` là sàn có cây category và attribute (adapter có `categoryTree`), nên có thông tin sàn của sản phẩm và trang đẩy theo spec; `contentUpdate` là sửa được nội dung listing đang bán (adapter có `updateContent`, 18.3); `repackOnReopen` là mở kiện đã đóng gói thì sàn huỷ mã kiện cũ, đóng gói lại sẽ ra mã kiện và mã vận đơn mới (adapter có `repackPackage`). Sàn chưa có adapter (`ShopPlatform` khai sẵn) thì cả ba `false`. `Shop` thêm `returnWindowDays` (số nguyên, null được): bắt buộc khi `returnWindow = 'days'`, Admin nhập lúc thiết lập; sửa sau bằng `PATCH /channel/shops/:id` (gian hàng thiết lập trước khi bắt buộc có thể còn null, 18.7.2; commerio-backend#362). FE rẽ nhánh theo năng lực, không theo mã sàn (commerio-backend#170, FE#102).

`ChannelListing` thêm:
- `qcAlert: { reason: string, at: string } | null`: sàn báo lỗi QC (`GetQCAlertProducts`).
- `stockSyncError`, `priceSyncError`: lỗi lần đẩy gần nhất **của riêng SKU đó**. Đẩy theo lô, SKU lỗi không đánh lỗi cả lô. ~~`{ code: string, message: string, at: string } | null`, `message` là câu của sàn, FE hiện nguyên văn.~~ Cùng dạng `pushError` (18.6.4: `{ code, kind, message, target, variantId, platformCode, platformMessage, requestId, at } | null`), dịch bằng bảng lỗi của adapter (đổi 24/11/2026, commerio-backend#571). `message` là câu tiếng Việt cho người bán, câu của sàn nằm ở `platformMessage`. Lỗi do app giữ (`price_missing`, `stock_not_counted`, `orders_stale`, `variant_missing`) có `platformCode` và `platformMessage` null. `promotion_locked` là lỗi của sàn, có `platformCode` là mã gốc (Lazada 4170, TikTok 12052038, 12019045, 12052393, 12052165).

Lấy đơn (commerio-backend#105; 29/10/2026):

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/channel/shops/:id/orders/pull` | `shop.sync` | | `{ pulled, created, updated }`: số đơn có cập nhật mới đã lấy chi tiết, số đơn mới, số đơn đổi trạng thái, cờ hoặc kiện. Gian hàng chưa kết nối: 409 `shop_not_connected`; sàn lỗi tạm: 503 `marketplace_unavailable` (các đơn trước lỗi đã lưu) |
| POST | `/channel/orders/:orderId/pull` | `shop.sync` | | `{ updated }`: kéo lại một đơn sàn kèm hành trình kiện, bỏ qua bước so `updated_at`; `updated` là true khi đơn đổi trạng thái, cờ hoặc kiện (commerio-backend#611). Không có đơn: 404 `not_found`; đơn không đến từ sàn (`source` khác `marketplace`): 422 `order_not_from_marketplace`; gian hàng chưa kết nối: 409 `shop_not_connected`; sàn chưa hỗ trợ: 422 `marketplace_unsupported`; sàn lỗi tạm: 503 `marketplace_unavailable` |

BE tự kéo mỗi 5 phút, từ mốc `lastOrderSyncAt` (lần đầu: `orderCutoffAt` lúc thiết lập) lùi 2 phút; đơn đặt trước `orderCutoffAt` bỏ qua. Nút "Đồng bộ đơn" ở danh sách gian hàng, danh sách đơn và danh sách kiện gọi route này (thay `POST /channel/shops/:id/sync` chỉ có trong mock). Ở danh sách đơn và danh sách kiện, nút chạy cho gian hàng đang lọc, không lọc thì cho mọi gian hàng đang hoạt động. Xong thì làm mới gian hàng, đơn và kiện. Nút "Đồng bộ đơn" ở chi tiết đơn và chi tiết kiện gọi `POST /channel/orders/:orderId/pull`. Route này không đổi `lastOrderSyncAt` và không xét `orderCutoffAt`, vì đơn đã có trong app. Xong thì làm mới đơn và các kiện của đơn.

Không có webhook nhận đơn từ sàn: Lazada chỉ gửi push tới HTTPS có chứng chỉ OV hoặc EV, nhóm không xin được (commerio-backend#133, #135 đóng 31/10/2026). Đơn và trạng thái về bằng kéo định kỳ (`POST /channel/shops/:id/orders/pull` và vòng 5 phút, commerio-backend#105; chốt 04/11/2026, kể cả TikTok); đơn đổi thì đẩy lên FE qua SSE (mục 13). Mất uỷ quyền phát hiện khi gọi sàn bị từ chối.

### 18.5 Listing trên sàn thật (commerio-backend#104; FE#73; 28/10/2026)

Bản cơ bản cho luồng 3 (gom biến thể thay luật này ở mục 18.8.4, commerio-backend#295). Một SKU Commerio là một sản phẩm trên sàn, chưa dùng phân loại; SellerSku = SKU Commerio. Gọi sàn ngoài giao dịch: listing ghi `pushing` trước, gọi sàn, rồi ghi kết quả.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| ~~GET~~ | ~~`/channel/shops/:id/categories?search=`~~, ~~`/channel/shops/:id/categories/:externalId/attributes`~~, ~~`/channel/shops/:id/category-maps`~~; ~~PUT `/channel/shops/:id/category-maps/:categoryId`~~ | | | Bỏ 18/11/2026 cùng `channel.category_maps` (ghép danh mục Commerio → danh mục sàn, FE#146): thay bằng các route category và spec ở bảng "Category và attribute của sàn" bên dưới |
| GET | `/channel/shops/:id/listings` | `shop.view` | | `{ items: ListingRow[] }` (R6, thay mảng trần của mock): biến thể đang bán, `price` là giá đang bán theo 18.6.7; biến thể chưa lên sàn (chưa có listing, đã gỡ, `push_failed` chưa có giá ghi đè hay lần tính) là giá bộ lọc mà lần đẩy sẽ đăng (`priceSource: 'shop'`) khi gian hàng có phí và SKU có giá muốn bán, không thì giá chuẩn (`'standard'`, `null` khi chưa có giá; gian hàng chưa có phí thì giá này chỉ để xem, không đăng được, 18.9 R5) (commerio-backend#225, 20/11/2026), `thumbnailUrl` là ảnh đầu của sản phẩm như `GET /catalog/products` (mục 5.2), `null` khi sản phẩm chưa có ảnh. Trường thêm cho giá theo gian hàng: 18.6.7 |
| GET | `/channel/products/:productId/listings` | `shop.view` | | `{ items: ProductListingRow[] }` (commerio-backend#467, thêm 20/11/2026; trang sản phẩm, US-SP-11). `ProductListingRow = ListingRow & { shopId, shopName, platform }`: mỗi biến thể chưa lưu trữ của sản phẩm × mỗi gian hàng chưa `disconnected` của công ty, tính đúng như `GET /channel/shops/:id/listings` (giá, `specStatus`, `externalCategoryId`, `externalCategoryPath`, `categoryChange`, `remoteTitleChanged`; trường giá theo luật quyền giá vốn như route theo gian hàng). Xếp theo gian hàng (thứ tự của `GET /channel/shops`) rồi thứ tự biến thể. Biến thể chưa có listing ở gian hàng vẫn có dòng với `listing: null`. Sản phẩm không có hoặc của công ty khác: 404 `not_found`. Không ghi gì, không gọi sàn |
| POST | `/channel/shops/:id/listings/push` | `listing.manage` | `{ variantIds (1–20), imageUrls?: { [productId]: url[] } }`; `imageUrls` chỉ dùng tới khi commerio-backend#303 merge, sau đó BE bỏ qua (xem dưới) | `{ results: PushResult[] }`. Xem dưới. Đẩy chạy nền từ commerio-backend#219: 18.6.4 |
| POST | `/channel/shops/:id/listings/sync` | `shop.sync` | | 202 ~~`{ queued }`~~ `{ queued, runId }` (đổi 21/11/2026): xếp một lượt đồng bộ chạy nền (`channel.listing_sync`, mỗi gian hàng một lượt chờ); `queued = false` khi đã có lượt chờ. `runId` là lượt người bấm (`SyncRun`, dưới): lượt mới, hoặc lượt `queued` đang có của gian hàng chưa quá 30 phút (bấm hai lần ra cùng `runId`). Gian hàng không `active`: 409 `shop_not_connected`. Đua với việc đồng bộ đang nhận lượt mà chèn lại 5 lần vẫn không tạo được lượt: 503 `sync_run_busy` ("Đang có lượt đồng bộ khác, bấm lại sau ít giây"); FE báo câu này, không tự gọi lại (commerio-backend#570). ~~BE chưa phát sự kiện khi lượt chạy xong: FE tải lại listing ngay và thêm một lần sau khoảng 15 giây, người dùng có thể tự tải lại (commerio-backend#223, thay `{ checked, changed, pushed, errors }`).~~ FE hỏi lại `GET …/sync-runs/:runId` tới khi `done` hoặc `failed` (đổi 21/11/2026). Xem dưới |
| GET | `/channel/shops/:id/listings/sync-runs/:runId` | `shop.view` | | `SyncRun` (thêm 21/11/2026, dưới). Lượt của gian hàng khác, công ty khác, id sai dạng: 404 |
| GET | `/channel/shops/:id/listings/sync-runs/latest` | `shop.view` | | `SyncRun \| null` (thêm 21/11/2026): lượt người bấm gần nhất của gian hàng, để quay lại trang vẫn thấy kết quả. Chưa bấm lần nào: `null` |
| POST | `/channel/shops/:id/listings/:variantId/delist` | `listing.manage` | `{ version }` | `ChannelListing`. Tắt sản phẩm trên sàn rồi `delisted`. Sàn báo sản phẩm đã tắt sẵn thì vẫn `delisted`; sàn từ chối tắt (vd sản phẩm đang chờ duyệt) thì 409 `marketplace_rejected` kèm `platformMessage` (commerio-backend#359, thêm 17/11/2026) |
| GET, POST | `/channel/shops/:id/setup` | `shop.connect` | như 18.2 | như 18.2 và 18.6.2. `openingStock: 'stocktake'` được hỗ trợ từ commerio-backend#198 (bỏ 422 `errors.openingStock` cũ). ~~`unmatchedRemote` luôn 0 (không quét cả shop thử dùng chung)~~ (đổi 06/11/2026, 18.7.5: BE đọc hết SKU của gian hàng, `unmatchedRemote` = số dòng `match = 'none'`) |

Gian hàng không ở `connecting`/`active` hoặc không còn token: 409 `shop_not_connected`.

~~**Ghép danh mục.** Lazada cần danh mục lá và thuộc tính bắt buộc của danh mục. Ghép theo danh mục Commerio, lưu ở `channel.category_maps`. Thuộc tính có `defaultValue` gửi trống hoặc trùng `defaultValue` thì BE không lưu khoá đó vào map: lúc đẩy, BE lấy hồ sơ công ty hiện tại qua `responsibleOrgOf` (mục 11.3); giá trị người dùng nhập khi ghép thắng (commerio-backend#292). `product.product_channel_specs` (theo từng sản phẩm, `Documents/19`) chưa dùng: làm khi cần đặt danh mục riêng cho một sản phẩm.~~ (bỏ 18/11/2026, thay bằng đoạn dưới)

**Category và attribute của sàn** (Thành chốt 18/11/2026; thay ghép danh mục Commerio → danh mục sàn). Category sàn chọn **theo từng sản phẩm cha, lúc đẩy lên sàn**, không theo danh mục Commerio. Thông tin sàn của sản phẩm là **một bộ mỗi sàn** (`ProductSpec`, bảng `channel.product_specs`, `19` mục 3.3), mọi gian hàng của sàn dùng chung; việc đẩy, quyền category (TikTok) và trạng thái listing vẫn tính theo gian hàng. Trang đẩy có 4 bước: Category · Attributes · Variants · Xem lại & ảnh. Cây category và attribute của sàn là dữ liệu tham chiếu của nền tảng (`channel.platform_categories`, `channel.platform_category_attributes`, không theo công ty); trang "Danh mục & thuộc tính" có tab Commerio · Lazada · TikTok, tab sàn chỉ đọc (cây, attribute của leaf, sản phẩm của công ty đang dùng leaf đó). Xuất xứ, thương hiệu là cột của sản phẩm ở catalog (commerio-backend#340, mục 17.2), không nằm trong `ProductSpec`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/platforms/:platform/categories` | `shop.view` | `search?` (≥ 2 ký tự) hoặc `parentId?`; `shopId?` (thêm 19/11/2026): leaf có thêm `permission: 'available' \| 'invite_only' \| 'non_main_category' \| 'prohibited' \| null` của gian hàng đó, đọc `shop_category_permissions`, `null` là chưa kiểm (Lazada luôn `null`); gian hàng không thuộc công ty hoặc khác sàn: 404 | `{ items: PlatformCategory[], syncedAt: string \| null }`. `syncedAt`: lần đồng bộ cây gần nhất của sàn, `null` khi chưa đồng bộ lần nào; trả ở mọi lần gọi, không chỉ khi `items` rỗng (commerio-backend#400, chốt 18/11/2026). `PlatformCategory = { externalId, parentExternalId, name, path, pathIds, isLeaf, status: 'active' \| 'removed' }`. `search`: tìm trigram trên đường dẫn đã bỏ dấu, chữ thường (`path_search`), chỉ leaf `active`, tối đa 50, gần nhất trước. `parentId`: con trực tiếp, không gửi gì là cấp gốc. Đọc từ DB, không gọi sàn. Bảng chưa có dòng nào của sàn đó: `items: []` kèm `syncedAt: null` |
| GET | `/channel/platforms/:platform/categories/:externalId` | `shop.view` | `shopId?` (gian hàng đang mở trang đẩy) | `{ category: PlatformCategory & { sizeChartRule: 'required' \| 'optional' \| 'unsupported' \| null }, attributes: PlatformAttribute[], fetchedAt, stale: boolean, products: { productId, code, name, source }[] }`. `PlatformAttribute = { code, label, kind: 'sales' \| 'property', input: 'select' \| 'multiselect' \| 'text' \| 'number' \| 'date' \| 'image' \| 'cascade', options: { id, label }[], allowCustom, required, requiredWhen: { code, optionIds: string[] }[] \| null, isKey, tier: 'category' \| 'product' \| 'company', defaultValue: string \| null }`. `requiredWhen` (commerio-backend#400, chốt 18/11/2026): attribute bắt buộc khi có ít nhất một điều kiện đúng, điều kiện là attribute `code` chọn một trong `optionIds`; dựng từ TikTok `requirement_conditions` (`attribute_id` → `code`, `attribute_value_id` gom vào `optionIds`; OAS chỉ có `condition_type: VALUE_ID_MATCH`, chỉ áp cho attribute `PRODUCT_PROPERTY` không bắt buộc); không có điều kiện, và mọi attribute Lazada: `null`. Cùng dạng với cột `required_when` (`19` mục 3.3). Giấy phép riêng sàn (vd TikTok `102872` "Loại giấy phép", `103001` "Nơi cấp") là `tier = 'category'`, lưu trong spec theo sàn, không phải `product` (commerio-backend#400, chốt 18/11/2026). Lazada: BE bỏ khỏi attribute của leaf các ô nội dung app tự gửi từ catalog (`name`, `name_en`, `description`, `description_en`) và attribute `sku` không phải `sales`, nên spec không ghi đè được tên, mô tả sản phẩm (thêm 19/11/2026, commerio-backend#400). Attribute đọc từ bảng; chưa có hoặc `fetchedAt` quá 7 ngày thì BE gọi sàn ~~bằng token~~ ~~một gian hàng `active` của công ty trên sàn đó~~ ~~của gian hàng `shopId`, không gửi `shopId` thì gian hàng `active` đầu tiên của công ty trên sàn đó (đổi 18/11/2026: với TikTok attribute và quyền category có thể khác theo gian hàng)~~ (sàn cần token (TikTok) thì gọi bằng token của gian hàng `shopId`, không gửi `shopId` thì gian hàng `active` đầu tiên của công ty trên sàn đó; Lazada lấy attribute không cần token; commerio-backend#400, chốt 18/11/2026: đo được Lazada `/category/attributes/get` chạy chỉ với chữ ký app) (cùng lúc hỏi luật bảng kích cỡ, commerio-backend#347), ghi bảng rồi trả. Mỗi lần lấy thay cả tập attribute của leaf (attribute sàn đã bỏ thì xoá). Gọi sàn lỗi mà bảng còn bản cũ: trả bản cũ, `stale: true`; chưa có bản nào: 503 `marketplace_unavailable`; ~~công ty không có gian hàng `active` của sàn đó mà phải gọi sàn~~ sàn cần token mà công ty không có gian hàng `active` của sàn đó, phải gọi sàn: 409 `shop_not_connected` (chỉ với sàn cần token, commerio-backend#400). `tier = 'company'` mang `defaultValue` lấy từ hồ sơ công ty qua `responsibleOrgOf` (mục 11.3; TikTok `101489`, `101490`, commerio-backend#292); attribute khác `defaultValue: null`. `products`: sản phẩm của công ty có spec trỏ tới leaf này (đọc `product_specs`, RLS). Không phải leaf: 422 `category_not_leaf` |
| POST | `/channel/platforms/:platform/categories/sync` | `shop.sync` | | 202 `{ queued }`: xếp một lượt đồng bộ cây category của sàn (việc nền `channel.category_sync`, mỗi sàn một lượt chờ; việc này cũng chạy mỗi đêm). Lazada lấy cây không cần token; TikTok bắt `shop_cipher` nên việc nền mượn token của gian hàng theo thứ tự: (1) gian hàng `active` cũ nhất trên sàn; (2) gian hàng `shopId` mà việc mang theo (gian hàng vừa nối, `connecting`); (3) gặp lỗi uỷ quyền thì thử gian hàng kế theo thứ tự, hết gian hàng thì `failed`. Body tuỳ chọn `{ shopId? }` (thêm 24/11/2026, review commerio-backend#582): gian hàng của công ty, cùng sàn, không thì 404 `not_found`; việc mang `shopId` đó vào bước (2), để nút "Thử lại" của wizard mượn được token của gian hàng đang thiết lập khi sàn chưa có gian hàng `active` nào. Lượt mang `shopId` có khoá chờ riêng theo gian hàng, không gộp vào lượt thường đang chờ. Chỉ tính trần chung của app (không tính hạn mức công ty nào, 18.6.8) (commerio-backend#400, chốt 18/11/2026; đổi 24/11/2026: ~~mượn token của gian hàng TikTok `active` cũ nhất … không có gian hàng TikTok nào thì bỏ lượt và ghi log~~, vì gian hàng của khách thuê đầu tiên ở `connecting` suốt onboarding nên sẽ không bao giờ có cây). `queued = false` khi đã có lượt chờ. Category sàn bỏ thì `status = 'removed'`, không xoá; spec đang trỏ tới category đó sang `categoryStatus = 'removed'` |
| GET | `/channel/shops/:shopId/category-suggestions` | `listing.manage` | `productId` | `{ items: { externalId, path, permission: 'available' \| 'invite_only' \| 'non_main_category' \| 'prohibited' \| null, usedByCompany: boolean }[], recent: { externalId, path, productCount, permission }[], cached: boolean }` (`usedByCompany`, `recent` thêm 19/11/2026: `recent` là category trong spec của công ty trên sàn này, gộp theo category, xếp lần sửa spec gần nhất, tối đa 5, bỏ category `removed` và category đã có trong `items`; `permission` như `items`): gợi ý của sàn theo tên và ảnh đầu của sản phẩm, gọi bằng token của gian hàng. **Thêm 21/11/2026 (mục 18.8):** `group: { externalId, path, productCount, permission }[]`: category trong spec trên sàn này của các sản phẩm **cùng nhóm hàng** với sản phẩm đang đẩy, gộp theo category, xếp `productCount` giảm dần rồi lần sửa spec gần nhất, tối đa 5, bỏ category `removed` và category đã có trong `items`; `productCount` không đếm chính sản phẩm đang đẩy; `recent` bỏ thêm category đã có trong `group`. FE xếp ba nguồn: `items` (sàn gợi ý), `group` (cùng nhóm đã dùng), `recent` (công ty dùng gần đây), rồi tìm cây. Đọc DB, không gọi sàn; `group` và `recent` vẫn trả khi không gọi được sàn: tên ngắn hơn luật của sàn, sản phẩm chưa có ảnh (sàn cần ảnh), sàn lỗi sau một lần gọi lại. Các trường hợp này trả 200 với `items: []` kèm `suggestError: { code: 'product_name_too_short' \| 'images_missing' \| 'marketplace_unavailable', message, min? }`, thay cho 422 `product_name_too_short`, 422 `images_missing`, 503 `marketplace_unavailable` ở trên, để người dùng còn chọn từ hai nguồn kia (18.8.5). Gian hàng không `active` vẫn 409 `shop_not_connected`. Lazada `GetCategorySuggestion` (`product_name` + `image_url`): tối đa 5, đúng thứ tự sàn trả; Lazada không đoán được (mã `701`): `items: []`. TikTok `Recommend Category` (`product_title`, `category_version: v2`): 1 leaf, kèm `permission` theo `permission_statuses` (BE ghi luôn vào `shop_category_permissions`); Lazada `permission: null`. Cache Redis 7 ngày theo (sàn, tên, ảnh) (`19` mục 3.3) (làm ở issue hạ tầng Redis, không thuộc commerio-backend#400; chưa có Redis thì gọi sàn mỗi lần, `cached: false`; chốt 18/11/2026). ~~TikTok: tên sản phẩm dưới 25 ký tự (sàn trả `12052051`): 422 `product_name_too_short` kèm `min: 25`, BE kiểm trước, không gọi sàn. Lazada: sản phẩm chưa có ảnh: 422 `images_missing`. Sàn trả `unavailable` hay lỗi tạm: BE gọi lại một lần, vẫn lỗi thì 503 `marketplace_unavailable`.~~ (đổi 21/11/2026 thành `suggestError`, xem đoạn "Thêm 21/11/2026" của ô này; BE vẫn kiểm luật trước, không gọi sàn, và vẫn gọi lại một lần khi sàn lỗi tạm) Gian hàng không `active`: 409 `shop_not_connected`. Gợi ý theo sản phẩm tương tự (mô hình AI) làm sau |
| GET | `/channel/products/:productId/specs/:platform` | `shop.view` | | `{ spec: ProductSpec \| null, missing: { code, label, reason: 'required' \| 'required_when' \| 'axis_unmapped' \| 'category_changed' \| 'category_removed' }[] }`. `ProductSpec = { productId, platform, externalCategoryId, categoryPath, categoryStatus: 'ok' \| 'changed' \| 'removed', attributes: Record<code, value>, axisMap: Record<attributeId, code \| '__custom'>, valueMap: Record<attributeValueId, optionId>, source: 'push' \| 'match', version, updatedAt }`. Giá trị trong `attributes` (commerio-backend#400, chốt 18/11/2026): `Record<code, string \| string[]>`; attribute `input = 'select'`/`'multiselect'` lưu mã lựa chọn (`optionId`, là `options[].id`), `text`/`number`/`date` lưu chuỗi, `cascade` lưu `path` tới cấp `leaf = true` (route `cascade` dưới; thêm 19/11/2026), `allowCustom = true` cho phép chuỗi ngoài `options`. BE nhận cả nhãn khi chép (spec chép từ ghép danh mục cũ mang nhãn tiếng Việt, sản phẩm Lazada đọc lúc ghép mang nhãn tiếng Anh): so theo mã, rồi nhãn, rồi nhãn tiếng Anh của sàn, không phân biệt hoa thường; `PUT` lưu lại thành mã. `missing` tính lúc đọc theo attribute hiện tại của leaf: attribute bắt buộc (kể cả bắt buộc theo điều kiện) chưa có giá trị, trục phân loại của sản phẩm chưa ánh xạ, category đổi hay bị bỏ. Chưa có spec: `spec: null`, `missing: []`. Thêm 20/11/2026 (commerio-backend#497): `remote: { shopId, shopName, readAt, originCountry, brand, description, sizeChartUrl, imageUrls, variants: { variantId, weightG, lengthMm, widthMm, heightMm }[] } | null` là bản sàn đang ghi ở lần đọc gần nhất (ghép SKU), null khi chưa đọc từ sàn; trang sản phẩm so với giá trị của catalog để hiện "Sàn đang ghi: … [Dùng giá trị này]". Hai gian hàng đọc cùng lúc: khoá hàng spec, bản có `readAt` sau ghi sau. `ProductSpec` thêm `fieldSources: Record<code, 'push' \| 'match' \| 'user'>`: nguồn của từng attribute trong `attributes` (đẩy, đọc từ sàn khi ghép, người dùng sửa ở trang sản phẩm hoặc trang đẩy), để tab sàn của trang sản phẩm gắn nhãn từng ô |
| PUT | `/channel/products/:productId/specs/:platform` | `listing.manage` | `{ externalCategoryId, attributes, axisMap, valueMap, version \| null }` (`null` khi tạo mới) | `{ spec, missing }` như `GET`. Kiểm: `externalCategoryId` là leaf `active` (422 `errors.externalCategoryId`); attribute bắt buộc và bắt buộc theo điều kiện có giá trị, giá trị nằm trong `options` khi `allowCustom = false` (422 `errors["attributes.<code>"]`); `axisMap` chỉ trỏ tới sales attribute của leaf hoặc `__custom`, mỗi trục của sản phẩm một khoá (422 `errors["axisMap.<attributeId>"]`). **Hai trục trỏ cùng một mã là thuộc tính biến thể ghép (18.8.3)**, chỉ nhận khi đích nhận chữ ghép (18.8.3 "Đích ghép được"; ~~hoặc `__custom` khi adapter có `customAxisName`~~). `__custom` không tính là đích ghép: nhiều trục cùng `__custom` vẫn là các thuộc tính biến thể riêng (tên tự đặt), không 422; đích không nhận chữ ghép thì 422 `errors["axisMap.<attributeId>"]` "Thuộc tính biến thể {label} của {sàn} không nhận chữ ghép, không ghép được". `valueMap` chỉ trỏ tới `options` của sales attribute đã ánh xạ (thiếu khoá thì lúc đẩy gửi custom value); giá trị thuộc trục ghép không có khoá trong `valueMap` (422 `errors["valueMap.<attributeValueId>"]`) (commerio-backend#568). Chỉ lưu attribute `tier = 'category'` (giấy phép riêng sàn như TikTok `102872`, `103001` cũng là `tier = 'category'`; commerio-backend#400, chốt 18/11/2026); attribute `tier = 'company'` gửi trống hoặc trùng `defaultValue` thì không lưu (lúc đẩy lấy hồ sơ công ty hiện tại), giá trị người dùng nhập khác `defaultValue` thắng (commerio-backend#292); attribute `tier = 'product'` (xuất xứ, thương hiệu) bỏ qua, catalog giữ. Lưu xong `source = 'push'`, `categoryStatus = 'ok'`. `version` cũ: 409 `version_conflict` kèm `current`; tạo mới mà đã có spec: 409 `version_conflict`. Attribute của leaf chưa có hoặc `fetchedAt` quá 7 ngày: BE lấy từ sàn như route chi tiết leaf rồi mới kiểm (TikTok dùng token gian hàng TikTok `active` đầu tiên của công ty; Lazada không cần token); sàn lỗi mà bảng còn bản cũ thì kiểm theo bản cũ; chưa có bản nào: 503 `marketplace_unavailable`; TikTok mà công ty không có gian hàng `active` và chưa có bản nào: 409 `shop_not_connected` (commerio-backend#400, chốt 18/11/2026) |
| POST | `/channel/products/:productId/specs/:platform/apply-category` | `listing.manage`; nhóm có listing `contentSource = 'platform'` thì thêm vai trò CEO (như `take-over-content`) | `{ version }` (version của spec) | 202 `{ items: { shopId, shopName, externalProductId, listingIds, fromCategoryId, fromCategoryPath, toCategoryId, toCategoryPath, code: string \| null }[] }`: mỗi dòng là một sản phẩm trên sàn sẽ đổi category; `code = null` là đã xếp việc, `shop_not_connected` là gian hàng không `active` hoặc hết token, không xếp việc. Xem "Đổi category trên sàn" dưới bảng (commerio-backend#467, thêm 20/11/2026) |
| GET | `/channel/platforms/:platform/categories/:externalId/cascade` | `listing.manage` | `code`, `path?`, `shopId?` | `{ prop: { id, label, required } \| null, items: { id, label, leaf }[] }`: giá trị cấp kế của attribute `input = 'cascade'` (Lazada propCascade, `GetNextCascadeProp`), gọi sàn, không lưu bảng. `path` là chuỗi các cấp đã chọn theo định dạng `path` của `GetNextCascadeProp`; `leaf = true` là cấp cuối. API này cần token của gian hàng Lazada (khác cây và attribute): không có gian hàng Lazada đang hoạt động thì 409 `shop_not_connected`. Sàn khác: 422 `marketplace_unsupported` (sửa 19/11/2026 theo tài liệu Lazada, commerio-backend#400) |

**Trạng thái spec trên dòng listing** (thêm 19/11/2026, commerio-backend#400). `ListingRow` thêm `specStatus: 'complete' | 'incomplete' | 'missing'`: spec của sản phẩm với sàn của gian hàng; `missing` khi chưa có spec, `incomplete` khi `missing` của spec (route `GET …/specs/:platform`) khác rỗng. FE dùng trường này để hiện nút Bổ sung thông tin sàn, không gọi spec từng sản phẩm.

**Đường dẫn category theo id và category trên sàn của listing** (commerio-backend#467, thêm 20/11/2026). `PlatformCategory.pathIds: string[]`: `externalId` từ gốc tới chính category, cùng thứ tự với `path`; trả ở mọi route trả `PlatformCategory` (list, detail), đọc từ bảng cây đã đồng bộ, không gọi sàn. FE dùng để bộ chọn dạng cột mở sẵn đúng nhánh của category đang chọn. `ListingRow.externalCategoryId: string | null`: category của listing trên sàn (`listings.external_category_id`), `null` khi chưa có listing hoặc chưa biết category; FE so với `externalCategoryId` của spec để biết listing lệch category. `ListingRow.externalCategoryPath: string | null`: đường dẫn (`path`) của `externalCategoryId` trên listing, tra trong cây của sàn; `null` khi listing chưa có category hoặc category chưa có trong cây đã đồng bộ. FE dùng để hiện "Trên {sàn} đang ở: …" ở trang đẩy và khối đổi category, không tra cây theo id.

**Ghép SKU đọc category của sàn.** Ghép SKU sàn vào biến thể (thiết lập 18.2, `listings/match` 18.3) mà sản phẩm chưa có spec của sàn đó: channel đọc sản phẩm trên sàn (Lazada `GetProductItem`: `primary_category`, `attributes`; TikTok Get Product: `category_chains`, `product_attributes`) và lưu spec `source = 'match'`, attribute chưa khớp `options` thì để thiếu cho `missing`. Đã có spec thì không ghi đè, chỉ ghi `listings.external_category_id`. Ghép không chờ spec: thiếu spec không chặn ghép, chỉ chặn đẩy mới.

**Sửa category của spec nguồn ghép** (commerio-backend#467, Thành chốt 20/11/2026). Spec `source = 'match'` sửa được như spec `push` (route `PUT` ở bảng trên). Lưu spec chỉ đổi dữ liệu trong app, không gọi sàn. Đổi category lên sàn bằng route `apply-category`; attribute không thuộc category mới không lưu được (đã có: 422 `errors["attributes.<code>"]` với khoá lạ), FE bỏ chúng khỏi bản nháp khi đổi category.

**Đổi category trên sàn** (`apply-category`). BE chọn các listing của sản phẩm trên sàn này (mọi gian hàng của sàn): chưa `delisted`, trạng thái `live` hoặc `hidden`, có `externalProductId`, `externalCategoryId` khác `externalCategoryId` của spec. Gộp theo (gian hàng, `externalProductId`): mỗi nhóm một việc nền `channel.category_apply`, không gọi sàn trong request. Áp cho mọi `contentSource`: việc này chỉ đổi category và attribute, không đụng tên, mô tả, ảnh, SKU, giá, tồn của người bán (`25-vong-doi-ly-tuong.md` mục 6.4). Ngoại lệ duy nhất: sản phẩm trên sàn chưa có bảng size mà category mới bắt buộc thì gửi bảng size của app (không gửi thì sàn từ chối); FE nói rõ điều này trong hộp xác nhận.

Lỗi trước khi xếp việc, không gọi sàn: chưa có spec 409 `category_unmapped`; spec `categoryStatus` khác `ok` hoặc `missing` khác rỗng 409 `spec_incomplete`; `version` cũ 409 `version_conflict` kèm `current`; không listing nào lệch category 409 `category_in_sync`; category mới có `sizeChartRule = 'required'` mà sản phẩm chưa có bảng size trong app 409 `size_chart_missing`; còn listing của sản phẩm đang `categoryChange.status = 'queued'` 409 `category_change_in_progress`; adapter của sàn chưa đổi được category 422 `marketplace_unsupported` (Lazada và TikTok đều đổi được từ 20/11/2026, commerio-backend#467). Gian hàng của một nhóm không `active` hoặc hết token thì nhóm đó không xếp việc, dòng trả về kèm `code = 'shop_not_connected'`. Category là nội dung của người bán (`25-vong-doi-ly-tuong.md` mục 6.4: "Nội dung (tên, mô tả, ảnh, danh mục) vẫn là của người bán … trừ khi CEO chọn ghi đè"): trong các nhóm sẽ xếp việc có listing `contentSource = 'platform'` mà người gọi không phải CEO thì 403 `forbidden` ("Chỉ CEO đổi được category của sản phẩm người bán tự đăng trên sàn"), không xếp nhóm nào; listing nguồn app chỉ cần `listing.manage`. FE ẩn nút "Đổi category trên {sàn}" với người không phải CEO khi có listing `platform`, hiện câu trên (thêm 20/11/2026, commerio-backend#467).

**Việc nền TikTok** (OAS `EditProduct`, PUT `/product/202509/products/{product_id}`: "All inputs, including blanks, in the request payload will overwrite existing values … it is strongly recommended to retrieve the latest product data using Get Product and submit the complete data when editing"; Partial Edit không có `category_id`). Đọc Get Product, dựng body từ chính dữ liệu đọc được: tên, mô tả, ảnh, mọi SKU (mã, `seller_sku`, giá, tồn, sales attribute), kích thước, cân nặng, thương hiệu, bảng size, cách giao, COD, chứng nhận, video giữ nguyên; chỉ thay `category_id` bằng category của spec và `product_attributes` bằng attribute của spec (cộng bảng size theo ngoại lệ trên). Không đổi trạng thái bán: Edit Product (`save_mode = LISTING`) đăng lại sản phẩm, sản phẩm người bán đang tắt (`SELLER_DEACTIVATED`) thành `ACTIVATE` (gọi thật 20/11/2026 trên shop thử, request_id `2026112017530477A4AD0A7268C20A23EF`), nên sản phẩm đang tắt trước khi sửa thì việc nền tắt lại ngay sau PUT (Deactivate Products); tắt lại lỗi thì `categoryChange.status = 'mismatch'` kèm câu "bật lại sản phẩm đang tắt và chưa tắt lại được; tắt trên Seller Center". Lỗi tạm thử lại như đẩy (18.6.4: tối đa 5 lần, giãn cách tăng dần); lỗi vĩnh viễn ghi `categoryChange.status = 'failed'` kèm câu sàn.

**Việc nền Lazada** (`UpdateProduct` `/product/update`, commerio-backend#488): đọc `GetProductItem`, gửi chỉ `ItemId`, `PrimaryCategory` (category của spec), `Attributes` (attribute của spec cộng `delivery_option_*` đang có) và `Skus.Sku[{ SkuId }]` của mọi SKU; không gửi tên, mô tả, ảnh, giá, tồn, `Status` nên sàn giữ nguyên. Đọc lại và so như TikTok: số SKU, `SellerSku`, `price`, `special_price` từng SKU, số ảnh. SKU đang tắt trước khi sửa (hoặc mọi SKU khi listing app đang ẩn) mà sau khi sửa bị bật thì tắt lại từng SKU (`DeactivateProduct`); tắt lỗi thì `mismatch` như TikTok. Sản phẩm sang `Pending QC` thì coi như bản sửa đang duyệt. Gọi thật 20/11/2026 trên shop thử (sản phẩm đang tắt): sàn đổi ngay, không qua duyệt, SKU vẫn tắt, giá và ảnh giữ nguyên, attribute của category cũ bị sàn bỏ. Sản phẩm đang bán (gọi thật 20/11/2026) cũng đổi ngay, SKU vẫn bán. Vì sàn áp ngay, việc nền ghi `primary_category` đọc lại vào `listings.external_category_id`, không ghi bản sửa `auditing`; `primary_category` khác category gửi lên thì `mismatch` (commerio-backend#491, #494).

Sàn nhận bản sửa: TikTok gửi bản mới đi duyệt, bản cũ vẫn bán trong lúc duyệt (OAS: "If the audit passes, v2 is published to the shop, otherwise, the existing product stays live and remains unchanged (keeping v1)"). Listing ghi `pendingRevision.status = 'auditing'` như `update_content` (18.3), lượt đồng bộ theo dõi bản đang duyệt như hiện có; qua duyệt thì lượt đồng bộ category (dưới) ghi `externalCategoryId` mới. Sau khi gửi, việc nền đọc lại Get Product (`return_under_review_version=true`) và so với lần đọc trước: số SKU, `seller_sku`, giá từng SKU, số ảnh. Lệch thì `categoryChange.status = 'mismatch'`, `message` liệt kê chỗ lệch (vd "Sau khi đổi category, TikTok còn 2/3 SKU: thiếu AO-DEN-XL"), không im lặng.

`ChannelListing` và `ListingRow` thêm `categoryChange: { status: 'queued' | 'failed' | 'mismatch', toCategoryId, toCategoryPath, code: string | null, message: string | null, attempts, at } | null`: `queued` khi đã xếp việc, chưa xong; sàn nhận và không lệch thì về `null` (trạng thái duyệt nằm ở `pendingRevision`); `failed`, `mismatch` giữ tới lần `apply-category` sau. FE theo dõi `queued` như `pushing` (18.6.4: gọi lại mỗi 5 giây, tối đa 30 phút). `failed`, `mismatch` vào "Cần xử lý" của gian hàng (18.7.2, `categoryChangeIssues`).

**Đồng bộ category của listing.** Lượt đồng bộ listing (dưới) đọc category của sản phẩm trên sàn: khác `listings.external_category_id` thì cập nhật cột này; listing đó trước khi đổi có category trùng spec (là nguồn của spec) thì spec sang `categoryStatus = 'changed'`. Đẩy tồn, giá không bị chặn bởi `categoryStatus`; đẩy mới, đẩy lại SKU do app tạo (`contentSource = 'app'`) và `update-content` chặn bằng `spec_incomplete` tới khi người dùng lưu lại spec (`PUT` đặt `categoryStatus = 'ok'`). Đẩy lại SKU người bán (`contentSource = 'platform'`) chỉ bật lại trên sàn, không gửi nội dung (18.3), nên không xét spec (`category_unmapped`, `spec_incomplete`, `category_not_permitted`; thêm 19/11/2026).

**Quyền category theo gian hàng (TikTok).** `shop_category_permissions` ghi từ gợi ý và từ lần kiểm trước khi đẩy; category không `available` với gian hàng thì dòng đẩy của gian hàng đó báo `category_not_permitted`, gian hàng khác cùng sàn vẫn đẩy được.

**Đồng bộ category khi nối gian hàng** (thêm 24/11/2026, Thành chốt làm nền, không thành bước của onboarding). Khi có gian hàng mới tạo ở `connecting` (OAuth hoặc token), BE xếp hai việc **sau khi giao dịch nối gian hàng commit** (qua outbox, sự kiện gian hàng mới nối). Không xếp trong cùng giao dịch: việc nền lỗi hay sàn chưa hỗ trợ không được làm hỏng lần nối.
1. **Cây của sàn** (dữ liệu dùng chung, không theo công ty). Adapter không khai `categoryTree` thì bỏ qua, ghi trạng thái `unsupported`, không ném lỗi. Route `POST /channel/platforms/:platform/categories/sync` vẫn trả 422 `marketplace_unsupported` như hiện tại (`backend/src/modules/channel/channel/service/category-sync.ts:49`); nhánh tự động không đi qua route đó. Sàn đã có cây (`syncedAt` khác null) thì không xếp, kể cả cây cũ (lượt đêm lo). Chưa có thì xếp `channel.category_sync`, việc mang `shopId` của gian hàng vừa nối, mượn token theo thứ tự ở route sync phía trên.
2. **Quyền category của gian hàng**, chỉ sàn có quyền theo gian hàng (adapter khai `categoryPermissionsPerShop`; hiện chỉ TikTok): việc nền mới `channel.shop_category_permissions_sync` đọc cây bằng token của chính gian hàng, ghi mọi leaf vào `shop_category_permissions`. Lượt kiểm trước khi đẩy (TTL) giữ nguyên.

**Lưu trạng thái** (để route dưới đọc, không đọc bảng của pg-boss): cây ở `channel.marketplaces` thêm `category_sync_state` (`idle | queued | running | failed | unsupported`), `category_sync_error text null`, `category_sync_at`. Quyền theo gian hàng ở `channel.shops` thêm `category_permissions_state` (`ready | queued | running | failed`), `category_permissions_error`, `category_permissions_checked_at`. Việc nền đặt `running` khi bắt đầu; xong thì `idle` (cây) hoặc `ready` (quyền); hết số lần thử thì `failed` kèm lỗi đã chuẩn hoá (không chứa token).

`GET /channel/shops/:id/category-sync` (`shop.view`) → `{ tree: { state: 'ready' | 'queued' | 'running' | 'failed' | 'unsupported', syncedAt: string | null, leafCount: number, error: string | null }, permissions: { state: 'ready' | 'queued' | 'running' | 'failed', checkedAt: string | null, availableCount: number, error: string | null } | null }`. `tree.state = 'ready'` khi `idle` và `syncedAt` khác null. Sàn `idle` mà `syncedAt` null (lượt đầu bị mất, hoặc sàn có trước bước này) thì `tree.state = 'failed'`, `error` "Chưa có cây category của sàn. Bấm Thử lại để đồng bộ." (thêm 24/11/2026, Thành chốt). `permissions = null` khi sàn không có quyền theo gian hàng (Lazada). `unsupported`: wizard ghi "Sàn này chưa hỗ trợ đọc category; chọn danh mục tay ở bước 4". Wizard hiện khối này ở bước 3 và 4: "Đang tải category {tên sàn}…", "Đã tải {leafCount} category, gian hàng được bán {availableCount}", lỗi thì có nút "Thử lại": lỗi của cây gọi lại route sync kèm `shopId` của gian hàng đang thiết lập (~~gọi lại route sync~~, đổi 24/11/2026: không kèm `shopId` thì gian hàng `connecting` không cho mượn token, lượt thử lại luôn `failed`); lỗi của quyền gọi `POST /channel/shops/:id/category-permissions/refresh` (dưới). FE gọi lại mỗi 3 giây khi có `queued`/`running`, như 18.7.7. Việc này không chặn bước nào: cây chưa có thì `suggestedGroupId` là `null`.

`POST /channel/shops/:id/category-permissions/refresh` (`shop.sync`; thêm 24/11/2026, Thành chốt, theo luật "lỗi phải chỉ chỗ sửa") → 202, cùng hình `GET /channel/shops/:id/category-sync`. Xếp lại `channel.shop_category_permissions_sync` cho gian hàng (một lượt chờ mỗi gian hàng; đã có lượt chờ thì không xếp thêm), đặt `permissions.state = 'queued'`; không gọi sàn trong request. Lỗi theo thứ tự: gian hàng không của công ty 404; sàn không có quyền theo gian hàng 422 `marketplace_unsupported`; gian hàng không ở `connecting`/`active` hoặc hết token 409 `shop_not_connected` kèm `current`. Gian hàng chưa từng có lượt đọc quyền (nối trước bước này) mà chưa có dữ liệu quyền thì `permissions.state = 'failed'`, `error` chỉ tới nút "Thử lại".

Cây category: Lazada là một cây theo quốc gia của endpoint, không cần token. TikTok: OAS ghi "Retrieve the list of product categories available for your shop" và bắt `shop_cipher`; MVP chỉ có shop local VN nên giả định một cây VN dùng chung, **chưa xác minh** với shop cross-border hoặc vùng khác (tra 24/11/2026).

**Ánh xạ category sàn sang danh mục chuẩn** (thêm 24/11/2026; dữ liệu chuẩn dùng chung, mục 5.6). Bảng `channel.platform_category_group_maps`: `platform`, `external_category_id` (thường là category cấp 1; ghi thêm cấp sâu hơn khi một nhánh cấp 1 phải chia sang nhiều danh mục), `group_id` (danh mục chuẩn, `product_groups.company_id` null). **Không khoá ngoại chéo schema**, như `spec_field_mappings.field_id` (`19-mo-hinh-du-lieu.md` dòng 135). Migration lấy id bằng `SELECT id FROM product.product_groups WHERE company_id IS NULL AND lower(name) = lower('<tên danh mục chuẩn>')` (tên nền tảng là unique, `19` dòng 78), không ghi cứng UUID vì id của dòng nền tảng sinh lúc migration dữ liệu chuẩn chạy. Đổi tên hoặc bỏ danh mục chuẩn cũng chỉ bằng migration, nên migration đó sửa luôn bảng này. Lúc đọc, `group_id` không còn dòng thì coi như không ánh xạ (`suggestedGroupId = null`). Khoá `(platform, external_category_id)`. **Một bản cho mọi công ty**, không `company_id`, không RLS, chỉ đổi bằng migration như dòng nền tảng của 5.6. Thêm sàn mới chỉ là thêm dòng của `platform` đó.
- Tra: đi từ leaf lên gốc theo `pathIds`, lấy dòng sâu nhất có trong bảng.
- Bảng thuộc `channel` vì chứa mã của sàn (`19` D12: "mã sàn chỉ channel đọc ghi"). channel trả `groupId`; catalog không đọc bảng này.
- Danh mục của công ty không có trong bảng: công ty không tự ánh xạ trong MVP, chỉ chọn tay ở bước Danh mục sản phẩm.
- Dữ liệu ban đầu: 27 danh mục chuẩn "26 sát danh mục cấp 1 của các sàn cộng "Khác"" (mục 5.6), nên mỗi category cấp 1 của Lazada VN và TikTok VN ánh xạ được một danh mục. Nhánh không tương ứng thì không ghi dòng, không ánh xạ vào "Khác". Danh sách dòng soạn khi làm issue, nguồn là cây đã đồng bộ trên staging.
- Chỉ là **gợi ý một chiều** lúc tạo sản phẩm từ SKU sàn (18.7.5); khi đẩy, category sàn vẫn chọn theo từng sản phẩm (`25-vong-doi-ly-tuong.md` dòng 279).

**Đẩy.** Ảnh: lần đầu đẩy một sản phẩm, BE tự lấy ảnh đã tải lên của sản phẩm (`images[]` của mục 5.2, theo thứ tự), đưa lên sàn và giữ URL trên sàn cho lần sau; FE không phải gửi ảnh trong request (đổi 11/11/2026, thay `imageUrls`). Phần BE tự lấy ảnh cần commerio-backend#303 (catalog lưu ảnh): tới khi #303 merge, BE vẫn nhận `imageUrls` như cũ (`{ [productId]: url[] }`, lần đầu đẩy phải gửi); từ khi #303 merge, BE lấy ảnh của sản phẩm (tối đa 8 ảnh đầu) và bỏ qua `imageUrls` FE cũ còn gửi, không báo lỗi. Sản phẩm chưa có ảnh thì dòng đó `images_missing`. Điều kiện ảnh của sàn: JPG hoặc PNG, tối thiểu 330×330, tối đa 1 MB, tối đa 8 ảnh. Ảnh sản phẩm ở danh mục: JPG, PNG, tối đa 1 MB, tối đa 9 ảnh (mục 5.3, P8); ảnh không đạt điều kiện sàn thì dòng đẩy báo `marketplace_rejected` kèm câu của sàn. Sàn cho bán ngay (Lazada trả `item_status: Active`, gọi thật 28/10) thì `pushing → live` (`go_live`), không thì `under_review`. `PushResult.code` theo dòng: **Bảng kích cỡ** (TikTok, commerio-backend#347): sản phẩm quần áo, giày dép bắt buộc `size_chart`; BE đưa ảnh bảng kích cỡ của sản phẩm (mục 5.2) lên sàn với mục đích `SIZE_CHART_IMAGE` mỗi lượt đẩy rồi gửi `size_chart.image.uri` trong Create Product, Edit Product. Danh mục sàn `unsupported` thì không gửi. Sàn chưa có quy tắc này (Lazada) thì bỏ qua.

| `code` | Khi nào |
|---|---|
| `not_found` | Biến thể không có hoặc ngừng bán |
| `push_in_progress` | Như 18.3 |
| `already_listed` | Listing của SKU ở gian hàng này đang `under_review`, `live` hoặc `hidden`: giá, tồn cập nhật bằng `sync`. Listing `live` sửa nội dung bằng `update_content` (route `update-content`, 18.3, commerio-backend#293); `under_review`, `hidden` chưa sửa được nội dung. Listing `push_failed`, `rejected`, `platform_hold` thì đẩy lại được, không trả mã này (commerio-backend#219) |
| `price_missing` | Chưa có giá chuẩn |
| `below_floor` | Giá theo bộ lọc giá của gian hàng (18.6.7) có thực nhận dưới giá thấp nhất (`25` mục 6.2) (thêm 17/11/2026, commerio-backend#225) |
| `category_unmapped` | ~~Danh mục chưa ghép với danh mục sàn~~ (đổi nghĩa 18/11/2026) Sản phẩm chưa có spec của sàn (chưa chọn category sàn cho sản phẩm, `ProductSpec` ở trên). FE báo: Chưa chọn category {sàn} cho sản phẩm |
| `spec_incomplete` | (thêm 18/11/2026) Spec của sàn còn `missing` (attribute bắt buộc, kể cả bắt buộc theo điều kiện; trục phân loại chưa ánh xạ) hoặc `categoryStatus` khác `ok`. `message` liệt kê nhãn còn thiếu. FE báo: Thông tin {sàn} của sản phẩm còn thiếu: {message} Readiness (18.10) tách mỗi attribute thiếu thành một `Blocker` (24/11/2026, commerio-backend#564) |
| `category_not_permitted` | (thêm 18/11/2026) TikTok: category của spec không `available` với gian hàng này (`shop_category_permissions`); chỉ chặn gian hàng đó. FE báo: Gian hàng chưa được bán category này. Xin quyền trên Seller Center hoặc đổi category |
| `dimensions_missing` | Thiếu cân nặng hoặc kích thước gói (sàn bắt buộc) |
| `images_missing` | Listing chưa có ảnh trên sàn và sản phẩm chưa có ảnh nào đã tải lên (mục 5.2); trước khi commerio-backend#303 merge: chưa có ảnh trên sàn và không gửi `imageUrls` |
| `variant_images_missing` | Ảnh phân loại có một phần (`missing` có `variantImages`, mục 17.1): chỉ khi đã có ảnh cho ít nhất một giá trị đang dùng của thuộc tính gắn ảnh mà còn giá trị đang được SKU chưa lưu trữ dùng chưa có ảnh; `message` ~~"Sàn bắt buộc ảnh cho mọi giá trị của <thuộc tính>: còn thiếu <giá trị>"~~ "Sàn bắt buộc ảnh cho mọi giá trị của <thuộc tính>: thêm ảnh cho <giá trị> rồi đăng lại" (nhiều giá trị nối bằng `, `; đổi 21/11/2026). Lý do: TikTok báo `12052522` khi một số SKU có ảnh mà SKU khác không (`tich-hop-san/tiktok.md`). Chưa có ảnh phân loại nào thì không chặn. Chặn ở request như `images_missing`: mã theo dòng trong `PushResult` (FE hiện cạnh dòng biến thể), không phải 422 cả request. ~~Áp cho mọi sàn.~~ Chỉ chặn ở gian hàng mà adapter khai sàn đòi đủ ảnh phân loại (cờ adapter, không lộ ra API; hiện TikTok có, Lazada không), sàn không đòi thì không chặn và lượt đẩy không gửi ảnh phân loại nào khi còn thiếu. Việc nền kiểm lại trước khi gọi sàn (ảnh bị gỡ sau request): listing `push_failed`, `pushError.code = 'variant_images_missing'`, cùng câu (đổi 21/11/2026). Phần chặn này ở push-block của channel làm ở commerio-backend#295, cùng việc gửi `sku_img`; commerio-backend#340 chỉ làm `missing.variantImages` ở độ hoàn thiện (mục 17.1) (commerio-backend#340, chốt 18/11/2026) |
| `size_chart_missing` | Danh mục sàn bắt buộc bảng kích cỡ (~~`CategoryMap.sizeChartRule = 'required'`~~ `sizeChartRule = 'required'` của category trong spec, cột `platform_categories.size_chart_rule`; đổi 18/11/2026) mà sản phẩm chưa có ảnh bảng kích cỡ (mục 5.2, `sizeChart`). Chặn ở request như `images_missing`; ~~ghép cũ~~ category chưa có quy tắc thì việc nền kiểm lại và ghi `pushError.code = 'size_chart_missing'`, listing `push_failed` (commerio-backend#347) |
| `platform_product_ambiguous` | (thêm 21/11/2026, KB3) Biến thể chưa có trên gian hàng mà các biến thể anh em cùng sản phẩm cha đang nằm ở **nhiều** sản phẩm trên sàn (người bán đã tách trên sàn; dòng `shop_products` `origin = match`). App không tự tạo sản phẩm sàn mới. `message` "Biến thể anh em đang nằm ở N sản phẩm trên sàn; chọn sản phẩm cần thêm vào" kèm các mã sản phẩm sàn (nối bằng `, `). Biến thể anh em ở đúng **một** sản phẩm sàn thì thêm phân loại vào sản phẩm đó (`addVariants`, 18.8.4); chưa ở sản phẩm nào thì tạo mới. Chọn sản phẩm sàn trên màn Đăng là việc chờ (`29-luong-san-pham.md` mục 6) |
| `category_in_sync` | `apply-category` (thêm 20/11/2026, commerio-backend#467), 409: không listing nào của sản phẩm trên sàn này lệch category với spec ("Sản phẩm trên {sàn} đã ở đúng category này") |
| `category_change_in_progress` | `apply-category`, 409: sản phẩm còn việc đổi category chưa xong (`categoryChange.status = 'queued'`) |
| `size_chart_missing` | `apply-category`, 409: category mới bắt buộc bảng size mà sản phẩm chưa có bảng size trong app |
| `listing_unmanaged` | Chỉ ở `update-content` (18.3), 409: listing không gắn sản phẩm Commerio ("không quản tồn"), không có nội dung để đưa lên |
| `shared_remote_product` | `update-content` (18.3), 409: sản phẩm trên sàn có nhiều SKU (nhiều listing chưa gỡ cùng `externalProductId`, hoặc sàn trả hơn một SKU); sửa nội dung từng SKU chưa hỗ trợ. `take-over-content` (18.3), cũng 409: bản sao SKU sàn có hơn một SKU cùng sản phẩm, ghi nội dung sẽ đổi mọi SKU (commerio-backend#399) |
| `marketplace_rejected` | Sàn từ chối; `message` là câu của sàn; listing `push_failed` |
| `marketplace_unavailable` | Sàn lỗi tạm; listing `push_failed`, `pushAttempts + 1` |
| `shop_not_eligible` | Chỉ có ở `pushError`, không có ở `PushResult` (thêm 17/11/2026, commerio-backend#305). TikTok: gian hàng chưa đủ điều kiện đăng bán (Check Listing Prerequisites, vd chưa có kho trả hàng, tài khoản ngân hàng); việc nền kiểm trước khi tạo sản phẩm, không tạo; `message` nối lý do của sàn; listing `push_failed` |
| `listing_check_failed` | Chỉ có ở `pushError`, không có ở `PushResult` (thêm 17/11/2026, commerio-backend#305). TikTok: Check Product Listing báo sản phẩm sai luật sàn (vd tiêu đề ngoài 25–255 ký tự, thiếu thuộc tính bắt buộc, kể cả thuộc tính bắt buộc theo điều kiện); việc nền kiểm trước khi tạo sản phẩm, không tạo; `message` là `<mã sàn>: <câu sàn>` nối bằng `; `; listing `push_failed` |

**Đồng bộ.** Đọc trạng thái sàn chỉ theo SellerSku của công ty: duyệt → `approve`, từ chối → `reject` kèm `rejectReason`, khoá → `hold`, gỡ khoá → `release`; listing kẹt `pushing` quá 30 phút → `fail`. Rồi đẩy giá đang bán (18.6.7: ghi đè tay > giá theo gian hàng đã xác nhận > giá chuẩn) và số có thể bán của listing có `stockSync`/`priceSync` khác `synced` hoặc giá đang bán khác `lastPushedPrice`, theo lô 20; lỗi ghi vào `stockSyncError`/`priceSyncError` của đúng SKU. Sự kiện `fulfillment.allocation_done` (mục 11.2; thay `inventory.stock_changed` từ commerio-backend#223, để chia hàng xong mới đẩy) đẩy số có thể bán mới của các SKU trong sự kiện lên mọi listing đã có trên sàn (`under_review`, `live`, `hidden`, `platform_hold`) qua việc nền, đọc số mới nhất lúc chạy (`25-vong-doi-ly-tuong.md` mục 6.5, chốt 02/11/2026). Listing vừa sang `live` cũng đẩy ngay. Lỗi thì `stockSync = pending`, lần `sync` sau đẩy bù. `sync` chạy định kỳ 15 phút (mục 14.5) theo thứ tự của `25` mục 6.5: lấy đơn mới trước, rồi đọc tồn sàn; sàn cao hơn app đẩy giảm ngay, sàn thấp hơn app đợi lần sau, lệch lặp lại bật cờ Lệch tồn (`stockSync = error`).

**Ngắt kèm `zeroStock`.** Cập nhật tồn lên sàn 0 cho listing còn trên sàn trước khi ngắt; không gọi được sàn: 422 `zero_stock_unavailable`, chưa ngắt (thay `marketplace_unsupported` ở 18.4).

`ChannelListing` thêm `stockSyncError`, `priceSyncError` (~~`{ code, message, at } | null`~~ cùng dạng ở mục `ListingRow`, `| null`; đổi 24/11/2026, commerio-backend#571), `qcAlert` (luôn `null`, chưa đọc QC), `lastPushedAt`, `lastPushedPrice`; `externalProductId`, `externalSkuId`, `sellerSku` null được (listing đang đẩy lần đầu).

**Kết quả lượt đồng bộ** (thêm 21/11/2026, Thành duyệt; thiết kế `.claude/issues/trang-san-pham-tab/design/v2.html` Màn 2). Mỗi lần bấm Đồng bộ là một lượt (`channel.listing_sync_runs`); lượt định kỳ 15 phút không ghi lượt, nhưng lượt người bấm có thể chạy chung việc với lượt định kỳ đang chờ. Việc đồng bộ bắt đầu thì nhận mọi lượt `queued` của gian hàng (`running`), xong thì ghi kết quả cho các lượt đó.

`SyncRun = { id, shopId, status: 'queued' | 'running' | 'done' | 'failed', requestedAt, startedAt: string | null, finishedAt: string | null, progress: { processed: number, total: number | null }, succeeded: number, failed: number, errors: SyncRunError[], error: { code, message } | null }`.
- `progress.total`: số listing lượt này phải đẩy (tồn hoặc giá, như `pushDue`); `null` khi đang đọc trạng thái trên sàn (chưa biết); lượt `done` không còn `null` (không có listing nào phải đẩy thì `0`). `processed` tăng sau mỗi lô đẩy (tối đa 20 listing, gom theo sản phẩm sàn) đã ghi xong, nên FE hiện "12 / 20 SKU". `total` có thể **giảm** giữa lượt: listing bị sửa đồng thời (lệch `version` lúc ghi kết quả) bị bỏ khỏi lượt, không tính vào `succeeded`, `failed`, và trừ khỏi `total`, để `processed` vẫn tới `total` khi xong. FE không giả định `total` chỉ tăng (commerio-backend#570).
- `succeeded`: listing đẩy xong không lỗi. `failed`: listing lỗi hoặc bị giữ trong lượt: sàn từ chối, không có kết quả, chưa có giá (`price_missing`), chưa có số tồn (`stock_not_counted`), đơn chưa cập nhật (`orders_stale`), sàn khoá do khuyến mãi (`promotion_locked`), không đọc được số có thể bán (`variant_missing`). `succeeded + failed = processed`.
- `errors`: mỗi listing lỗi một dòng, tối đa 200 dòng (số đủ ở `failed`). `SyncRunError = { listingId, variantId: string | null, productId: string | null, productName: string | null, attributesLabel: string | null, sku: string | null, code, message, platformMessage: string | null, at, fix: SyncFix | null }`; `sku` là SKU người bán của listing; `productId`, `productName`, `attributesLabel` để FE ghi "Áo thun · Đen / L: …" và mở `/catalog/products/:productId` đúng biến thể khi dòng lỗi không nằm trong trang đang xem (thêm 21/11/2026, FE đề nghị); ~~`message` của sàn để nguyên văn~~ `message` luôn là câu tiếng Việt cho người bán ~~do app viết (vd "Sàn từ chối cập nhật tồn")~~, dịch bằng bảng lỗi của adapter, trùng với câu ở `stockSyncError`/`priceSyncError` của listing (đổi 24/11/2026, commerio-backend#571); `platformMessage` là câu sàn trả để nguyên văn, `null` khi lỗi do app giữ (chưa có giá, chưa có số tồn, đơn chưa cập nhật). `SyncRunError` thêm `platformCode: string | null`, `kind`, `target: BlockerTarget | null` (cùng nghĩa `pushError`, 18.6.4) để FE mở đúng chỗ sửa.
- `SyncFix` (chỗ sửa, `CLAUDE.md` gốc "Lỗi phải chỉ chỗ sửa"): `'variant_price'` (mở Thông tin SKU, ô Giá muốn thực nhận) cho `price_missing`; `'stocktake'` (tạo phiếu kiểm kê) cho `stock_not_counted`; `'platform'` (sửa trên trang người bán của sàn) cho `promotion_locked`; `'shop_reconnect'` (kết nối lại gian hàng) cho lỗi cả lượt do mất uỷ quyền; còn lại `null` (`orders_stale` tự hết khi lượt lấy đơn chạy trọn; ~~lỗi của sàn hiện câu sàn trả~~ lỗi của sàn: `fix` null, FE mở chỗ sửa theo `target` khi có; đổi 24/11/2026, commerio-backend#571).
- `error`: lỗi cả lượt (sàn lỗi cả lô, mất uỷ quyền `marketplace_unauthorized`, gian hàng ngắt `shop_not_connected`), `status = 'failed'`; người dùng bấm lại. Lượt `queued` hoặc `running` quá 30 phút (việc mất, worker chết) trả `failed` kèm `error.code = 'run_stale'`, câu "Quá 30 phút chưa có kết quả, bấm Đồng bộ lại". `GET` tính lúc đọc, không ghi. Lượt `running` quá 30 phút chỉ được `GET` tính ra `failed`, `POST` không ghi lại (việc nền có thể vẫn đang chạy); POST vẫn tạo lượt mới vì chỉ dùng lại lượt `queued`. `POST …/listings/sync` gặp lượt `queued` quá 30 phút thì ghi hẳn lượt đó thành `failed` `run_stale` (đặt `startedAt`, `finishedAt`) rồi tạo lượt mới, không trả lại `runId` cũ (commerio-backend#570).

`ListingRow` thêm `lastSyncFailedAt: string | null` (thêm 21/11/2026): giờ lần đẩy lỗi hoặc bị giữ gần nhất của listing (`at` mới hơn trong `stockSyncError`, `priceSyncError` còn hiệu lực), `null` khi không có lỗi. `lastPushedAt` vẫn là lần đẩy **thành công** gần nhất; FE ghi "Đồng bộ thành công gần nhất: {lastPushedAt}" và, khi có, "lần thử {lastSyncFailedAt} lỗi".

Lazada (gọi thật 28/10/2026, `tich-hop-san/lazada.md`): đổi giá, tồn phải gửi `ItemId` + `SkuId` (Lazada đã bỏ `SellerSku` ở API này); lỗi nghiệp vụ sản phẩm cũng mang `type: ISP`.

### 18.6 Chốt hợp đồng chức năng sàn, đợt 1–5 (commerio-backend#198–#227, FE#135, FE#145; 05/11/2026)

**Trạng thái:** Thành soạn, Khoa duyệt 05/11/2026 (Documents#69). Phần này bổ sung 18.1–18.5 cho các issue sàn đang mở; chỗ nào 18.1–18.5 viết khác thì theo 18.6. Mỗi tiểu mục ghi đợt mà BE trả được trên staging.

**Luật chuyển tiếp.** Merge `main` là deploy staging, BE và FE không lên cùng lúc. Trong một đợt BE merge trước và chỉ **thêm** trường, route, mã lỗi; body cũ FE đang gửi vẫn nhận tới khi PR FE của đợt đó merge, rồi BE mới bỏ. FE sửa `FE/src/types/shop.ts` và handler MSW theo 18.6 trước khi dựng màn, tên trường trùng schema Zod của BE.

#### 18.6.1 Ngắt gian hàng (commerio-backend#207; đợt 1)

`POST /channel/shops/:id/disconnect` `{ version, zeroStock }` kiểm theo thứ tự, dừng ở lỗi đầu tiên:

1. 404 `not_found` (gian hàng công ty khác hoặc không có).
2. 409 `invalid_transition` (gian hàng đã `disconnected`).
3. 409 `version_conflict` kèm `current`.
4. 409 `shop_has_open_orders`: còn đơn của gian hàng chưa `completed` hoặc `cancelled`. Problem body thêm `openOrders: number` (≥ 1). Kiểm trong giao dịch có khoá dòng gian hàng, nên đơn về giữa chừng không lọt.
5. Qua hết mới đẩy tồn 0 khi `zeroStock: true`; không gọi được sàn: 422 `zero_stock_unavailable`, chưa ngắt.

Gian hàng `connecting` chưa có `orderCutoffAt` không có đơn nên luôn qua bước 4. FE: câu báo "Còn {openOrders} đơn chưa xong. Đợi các đơn hoàn tất hoặc huỷ rồi ngắt", kèm link tới trang Đơn bán lọc theo gian hàng: `/c/:companyId/sales/orders?shopId=<id>`. Trang Đơn bán đọc `shopId` từ query và gửi sang `GET /sales/orders` (FE làm trong đợt 1). Body chưa có `openOrders` (BE chưa lên commerio-backend#207) thì FE báo câu không có số: "Còn đơn chưa xong. Đợi các đơn hoàn tất hoặc huỷ rồi ngắt".

#### 18.6.2 Thiết lập lần đầu (commerio-backend#198, #200; đợt 2)

`GET /channel/shops/:id/setup` → `{ suggestions, unmatchedRemote, nameMatchSkipped, proposedCutoffAt, firstShopOfCompany }`:

- `proposedCutoffAt` (ISO): mốc BE sẽ đặt nếu xác nhận ngay với `push`. FE chỉ hiện, không cho sửa.
- `nameMatchSkipped` (boolean): `true` khi BE bỏ ghép theo tên vì gian hàng quá lớn (số SKU sàn chưa ghép × số biến thể còn lại vượt 1 000 000, hoặc hơn 50 000 cặp giống nhau qua ngưỡng) hoặc so tên quá 10 giây. Khi đó dòng không trùng SKU đều `match: 'none'`. FE báo "Gian hàng nhiều SKU, Commerio chỉ gợi ý theo SKU; hãy chọn biến thể cho các dòng còn lại" (thêm 06/11/2026, commerio-backend#198: so tên là phép so từng cặp, không dùng được index, nên phải có trần).
- `firstShopOfCompany` (boolean): ~~công ty chưa có phiếu kiểm kê đầu kỳ nào ghi sổ~~ công ty chưa có gian hàng nào thiết lập xong, tức có `orderCutoffAt` mà không chờ kiểm kê (đổi 06/11/2026, Thành chốt khi làm commerio-backend#198: BE chỉ đọc `channel.shops`, không hỏi inventory). Gian hàng đã ngắt vẫn tính là đã thiết lập xong. `true` thì FE chỉ cho chọn `stocktake`.

`POST /channel/shops/:id/setup` `{ ~~externalSkuIds~~ decisions, openingStock: 'push' | 'stocktake', returnWindowDays?: number | null }` → `{ shop, matched, stocktakeNumber: string | null }` (đổi 06/11/2026, 18.7.5: `decisions` thay `externalSkuIds`, `externalSkuIds` còn nhận tới hết đợt 2):

- `orderCutoffAt` trong body: BE bỏ qua, không báo lỗi.
- `firstShopOfCompany = true` mà gửi `push`: 422 `errors.openingStock` ("Gian hàng đầu tiên của công ty phải kiểm kê đầu kỳ").
- Công ty đang chờ phiếu kiểm kê đầu kỳ của một gian hàng khác ghi sổ: cả `push` lẫn `stocktake` đều 422 `errors.openingStock` ("Công ty đang chờ phiếu kiểm kê đầu kỳ {number} ghi sổ"). Mỗi công ty chỉ một phiếu đầu kỳ chờ cùng lúc; hai lần thiết lập đua nhau thì lần sau nhận cùng lỗi (thêm 06/11/2026, commerio-backend#198).
- `stocktake` khi inventory chưa có `createOpeningStocktake` (commerio-backend#245): 501 `not_implemented` kèm `issue`, `owner`; BE không ghi gì, gian hàng vẫn `connecting` (thêm 06/11/2026). Công ty mới vì thế chưa thiết lập được tới khi #245 xong.
- `stocktake` mà công ty không có biến thể chưa lưu trữ nào: `createOpeningStocktake` lập phiếu 0 dòng và ghi sổ ngay trong cùng giao dịch (người lập, người duyệt là Hệ thống, nhật ký ghi "phiếu đầu kỳ rỗng, không có biến thể"). Phát `inventory.stocktake_posted` như phiếu thường, nên chuỗi sau ghi sổ chạy đủ (đặt lại `orderCutoffAt` theo thời điểm đếm, kéo lại đơn còn mở, phân hàng, đẩy tồn; 18.6.11). Response `stocktakeNumber` vẫn có. Luật `empty_document` giữ nguyên cho phiếu người dùng lập (đổi 24/11/2026). Lý do: phiếu 0 dòng không gửi duyệt được (`empty_document`), nên người bán bỏ qua mọi SKU sàn và chưa có sản phẩm sẽ kẹt ở bước Tồn đầu kỳ của onboarding, gian hàng cũng chờ kiểm kê lần đầu mãi. Phiếu rỗng không đổi tồn, nên Hệ thống ghi sổ không vi phạm luật người duyệt khác người lập.
- Phiếu kiểm kê (cả phiếu đầu kỳ lẫn phiếu lập tay): số đếm chưa nhập là `null` (`StockDocLine.counted = null`), BE không điền sẵn 0 hay tồn thực. `PUT /inventory/documents/:id` giữ ô trống là `null`, không đổi thành 0. Gửi duyệt hoặc ghi sổ khi còn dòng `null`: 422 `validation_failed` kèm `errors["lines.<i>.counted"]` ("Nhập số đếm, đếm không thấy thì ghi 0"), không đổi trạng thái (đổi 24/11/2026, commerio-backend#569). Dòng chưa đếm có `quantity` (chênh lệch) 0, không phải âm tồn sổ: chưa đếm là chưa biết, và phiếu còn dòng `null` không gửi duyệt được (commerio-backend#575). Lý do: số điền sẵn không phân biệt "đếm được 0" với "chưa đếm", người bán bấm gửi duyệt là ghi sổ số chưa đếm.
- Phiếu kiểm kê đầu kỳ (nguồn `shop_setup`) thêm hai trường trên mỗi dòng (thêm 24/11/2026, FE#468, `24-flow-mvp-moi.md` mục 6.1 bước 4: cột "Tồn trên sàn", nút "Điền theo tồn sàn"):
  - `StockDocLine.platformStock: number | null`: tồn trên sàn của biến thể ở gian hàng của phiếu, đọc từ bản sao SKU sàn (`remote_skus`, 18.12) lúc trả phiếu; biến thể liên kết nhiều SKU sàn của gian hàng đó thì cộng lại; không liên kết SKU sàn nào thì `null`. Chỉ để tham khảo khi đếm, không vào phép tính chênh lệch. Phiếu không phải đầu kỳ luôn `null`.
  - `StockDocLine.countSource: 'manual' | 'platform' | null`: nguồn số đếm. `null` khi `counted = null`. `PUT /inventory/documents/:id` nhận `countSource` theo dòng: FE gửi `'platform'` khi điền bằng nút "Điền theo tồn sàn", `'manual'` khi người dùng gõ số; thiếu thì BE ghi `'manual'` cho dòng có số. `'platform'` mà `counted` khác `platformStock` lúc ghi (bản sao SKU sàn vừa đồng bộ lại trong lúc đếm, hoặc người dùng sửa số) thì BE ghi `'manual'`, không trả 422. Phiếu không phải đầu kỳ: `PUT` bỏ qua `countSource`, luôn ghi `null`. Giữ sau khi ghi sổ để màn Kho lọc "dòng theo tồn sàn" khi kiểm kê lại.

  Không thêm route mới; FE không tự ghép số từ danh sách SKU sàn.
- `returnWindowDays`: số nguyên 1–60, **bắt buộc** khi `shop.capabilities.returnWindow = 'days'` (Lazada), thiếu hoặc ngoài khoảng thì 422 `errors.returnWindowDays`; sàn `days` gửi `null` cũng là thiếu (commerio-backend#362). Sàn `platform_status` (TikTok) thì BE bỏ qua trường này và lưu `null`. FE hiện ô này theo `capabilities`, không theo mã sàn.
- Cả hai chế độ: gian hàng sang `active`, `orderCutoffAt` khác null. Với `push`, mốc là lúc gọi route. Với `stocktake`, mốc tạm là lúc gọi route, ghi sổ phiếu thì BE đặt lại bằng thời điểm đếm.
- Thiết lập xong BE xếp một việc nền kéo **đơn còn mở** bất kể ngày đặt (18.2). Response không chờ việc này; đơn hiện dần ở trang Đơn bán.
- Trần đơn còn mở (thêm 06/11/2026, commerio-backend#198): biến môi trường `OPEN_ORDER_PULL_MAX` (số nguyên dương). Không đặt thì không giới hạn, đúng `25` mục 6.1. Có đặt thì đơn đặt từ mốc vẫn về đủ; với đơn đặt trước mốc, BE đọc hết danh sách đơn mở của sàn rồi chỉ kéo về N đơn **đặt mới nhất**, đơn cũ hơn không về app, kiện của chúng không giữ hàng. Số đơn bỏ qua trả ở `Shop.setup.openOrdersSkipped` (0 khi không cắt). FE hiện cạnh bước `open_orders`: "Bỏ qua {n} đơn còn mở cũ hơn; hàng của các đơn này chưa được giữ". Staging đặt 200 vì shop thử Lazada dùng chung có hơn 3700 đơn mở.
- Với `push`, lúc thiết lập BE chỉ đẩy giá; số có thể bán đẩy ở lượt đồng bộ ngay sau khi lượt kéo đơn còn mở xong, để kiện chưa rời kho đã giữ hàng trước (thêm 06/11/2026, commerio-backend#198). Chậm hơn "đẩy ngay" vài giây tới vài phút. Lượt đơn còn mở hỏng thì `Shop.lastError` bắt đầu bằng "Lượt kéo đơn còn mở chưa xong", pg-boss chạy lại; tới khi xong thì chưa đẩy tồn.

**Chờ kiểm kê lần đầu** (`25` mục 6.1 bước 3). `Shop` thêm `openingStocktake: { documentId, number, status } | null`, `status` theo máy trạng thái phiếu kho mục 15.3: thường là `draft`, `pending`, `rejected`; ~~`posted`, `cancelled` chỉ thấy trong khoảng ngắn trước khi BE xử lý sự kiện phiếu~~ `rejected`, `cancelled` giữ nguyên tới khi lập lại phiếu (18.6.11), vì hai trạng thái này không phát sự kiện; `posted` chỉ thấy trong khoảng ngắn trước khi BE xử lý sự kiện phiếu (commerio-backend#198 phần 2; đổi 09/11/2026), trừ khi bước chốt lỗi lặp lại (18.6.11, đổi 11/11/2026). Phiếu không còn đọc được (`openingStocktakeStatusOf` không trả id) thì BE báo `cancelled`, để FE hiện nút lập lại như 18.6.11 (commerio-backend#368, thêm 17/11/2026). Khác null nghĩa là gian hàng `active` nhưng đang chờ phiếu kiểm kê đầu kỳ ghi sổ: không cập nhật tồn lên sàn, không đối chiếu tồn, không giữ hàng; đơn và kiện vẫn kéo về và lưu. Phiếu ghi sổ thì BE đặt `openingStocktake = null`, đổi `orderCutoffAt`, đặt lại `open_orders_pulled_at`, ~~chạy phân hàng rồi bật cập nhật tồn~~ gọi `settleOpeningStocktake` của fulfillment (mục 11.3) trong chính giao dịch thoát chờ kiểm kê: kiện đã bàn giao từ thời điểm đếm trừ tồn trước, phần còn lại mới phân cho kiện chưa bàn giao, rồi phát `fulfillment.allocation_done` có `cause` trùng phiếu. Lượt kéo đơn còn mở theo mốc mới (thêm 09/11/2026) được xếp lại và chạy nền sau khi giao dịch commit, không gọi sàn trong giao dịch (đổi 11/11/2026, theo 18.6.11). Gian hàng chờ phân hàng tới khi channel nhận sự kiện đó, lúc ấy mới bật cập nhật tồn (đổi 09/11/2026, 18.6.11; thứ tự gọi đổi 11/11/2026 theo Documents#97). Trong lúc chờ kiểm kê, `POST …/listings/push` trả 409 `shop_awaiting_stocktake`; trong lúc chờ phân hàng hoặc lượt kéo đơn còn mở chưa xong thì 409 `shop_awaiting_allocation` (18.6.11). FE hiện thanh báo trên trang gian hàng, link tới phiếu `documentId`; phiếu `rejected` hoặc `cancelled` thì thanh báo có nút "Lập lại phiếu kiểm kê" (18.6.11).

#### 18.6.3 Kết nối và năng lực sàn (commerio-backend#200, #217; đợt 2 với Lazada, đợt 4 với TikTok)

- Callback nhận `{ state, params }` như 18.4. Tới khi phần kết nối của FE#135 merge, BE vẫn nhận `{ code, state }` cũ và coi như `params = { code }`.
- `capabilities` theo sàn:

| Sàn | `listingReview` | `hideBy` | `splitLevel` | `returnWindow` | `productSpec` | `contentUpdate` | `repackOnReopen` |
|---|---|---|---|---|---|---|---|
| `lazada` | `true` | `deactivate` | `unit` | `days` | `true` | `false` | `true` |
| `tiktok` | `true` | `zero_stock` | `sku` | `platform_status` | `true` | `true` | `false` |

- TikTok trong `GET /channel/shops/platforms`: `{ platform: 'tiktok', name: 'TikTok Shop', connectable: true, methods }`. Có `TIKTOK_APP_KEY`, `TIKTOK_APP_SECRET` thì có `token`; có thêm `TIKTOK_SERVICE_ID`, `TIKTOK_REDIRECT_URL` thì có cả `oauth`.
- TikTok qua `token`: `POST /channel/shops/tiktok/token` `{ accessToken, refreshToken }`, dán token sinh ở Partner Center ("Generate test access token"). BE gọi Get Authorized Shops để lấy gian hàng và `cipher`, nên một token có thể ra nhiều gian hàng trong `shops[]`. Staging nối test seller bằng cách này.
- TikTok qua `oauth`: trang FE `/channel/tiktok/callback` (trùng Redirect URL khai trong app), gửi nguyên query (`code`, `app_key`, `locale`, `shop_region`) vào `params`. Uỷ quyền bấm từ Partner Center không có `state` của Commerio: FE không gọi BE, báo "Hãy bấm Kết nối TikTok trong Commerio, không uỷ quyền từ Partner Center". Thiếu `state` mà vẫn gửi lên thì BE trả 422 `oauth_state_invalid`. Có `error=auth_denied` thì FE báo người dùng đã từ chối và không gọi BE.
- `Shop.region` với TikTok là `shop_region` của sàn (`VN`).

#### 18.6.4 Đẩy listing chạy nền (commerio-backend#219; đợt 3)

`POST /channel/shops/:id/listings/push` không gọi sàn trong request nữa: kiểm, xếp việc `channel.listing_push`, trả ngay.

Lỗi của cả request, trước mọi dòng: 409 `shop_not_active` (gian hàng chưa `active`), 409 `shop_awaiting_stocktake` (18.6.2), 409 `shop_awaiting_allocation` (chờ phân hàng hoặc lượt kéo đơn còn mở chưa xong, 18.6.11; thêm 09/11/2026), 409 `shop_not_connected` (hết token).

`PushResult = { variantId, listingId: string | null, status: ListingStatus | null, code: string | null, message: string | null }`. Dòng được xếp việc: `status = 'pushing'`, `code = null`. Dòng bị chặn: `code` theo bảng 18.5 (`not_found`, `push_in_progress`, `mapping_pending`, `already_listed`, `fee_not_configured` (18.9 R5), `price_missing`, `below_floor`, `category_unmapped`, `spec_incomplete`, `category_not_permitted` (hai mã sau thêm 18/11/2026), `dimensions_missing`, `images_missing`, `variant_images_missing`, `size_chart_missing`, `platform_product_ambiguous` (thêm 21/11/2026)) hoặc `sku_not_ready` (SKU chưa `ready`, mục 17.1). Mỗi dòng trả **một** `code`, kiểm theo thứ tự: `not_found` → `push_in_progress` → `mapping_pending` → `already_listed` → `fee_not_configured` → các mã dữ liệu (thứ tự trong nhóm như câu dưới) → `below_floor` sau cùng (giá theo bộ lọc, rồi giá gõ tay) (commerio-backend#570). Trong nhóm mã dữ liệu, mã cụ thể (`images_missing`, `variant_images_missing`, `dimensions_missing`, `category_unmapped`, `spec_incomplete`, `category_not_permitted`) trả trước `sku_not_ready` (`variant_images_missing` và thứ tự này làm ở commerio-backend#295, cùng việc gửi `sku_img`; commerio-backend#340 chỉ làm `missing.variantImages` ở độ hoàn thiện, chốt 18/11/2026); `status` là trạng thái listing hiện có, `null` nếu chưa có bản ghi. Từ 24/11/2026 (commerio-backend#564, #566): ~~mã và thứ tự lấy từ hàm readiness của 18.10, `code` là mã của `Blocker` đầu tiên của dòng,~~ các mã chặn lấy từ hàm readiness của 18.10; `code` chọn trong các `Blocker` của dòng theo thứ tự ưu tiên của `push` ở trên (commerio-backend#570), **không** phải `Blocker` đầu tiên theo thứ tự hiển thị của 18.10 (đổi 24/11/2026, review Documents#248). `PushResult` thêm `blockers: Blocker[] | null` đủ các mục của dòng, giữ thứ tự hiển thị của 18.10 (`null` khi được xếp việc). Ví dụ: dòng thiếu cả cấu hình phí lẫn ảnh có `code = 'fee_not_configured'`, còn `blockers` liệt kê mục ảnh trước mục phí. `push_in_progress`: đã có việc cho cùng (sản phẩm cha, gian hàng, phiên bản dữ liệu).

Lỗi của sàn không còn nằm trong `PushResult`: việc nền thử lại lỗi tạm tối đa 5 lần, giãn cách tăng dần; lỗi vĩnh viễn hoặc quá 30 phút vẫn `pushing` thì listing sang `push_failed`. `ChannelListing.pushError: { code, kind, message, target, variantId, platformCode, platformMessage, requestId, at } | null` ghi lỗi lần cuối (thêm `kind`, `target`, `variantId`, `platformCode`, `platformMessage`, `requestId` 24/11/2026, commerio-backend#567, xem "Dịch lỗi đẩy của sàn" dưới đây; `code` là mã nội bộ đã dịch, không dịch được thì `marketplace_rejected` hoặc `marketplace_unavailable`, `message` là câu tiếng Việt cho người bán, ~~`message` là câu của sàn~~; `shop_not_eligible` (TikTok: gian hàng chưa đủ điều kiện đăng bán theo Check Listing Prerequisites; `message` nối lý do của sàn; sửa trên Seller Center) hoặc `listing_check_failed` (TikTok: Check Product Listing báo sản phẩm sai luật sàn, vd tiêu đề ngoài 25–255 ký tự, thiếu thuộc tính bắt buộc; `message` là `<mã sàn>: <câu sàn>` nối bằng `; `), việc nền kiểm trước khi tạo sản phẩm mới, đẩy lại sản phẩm đã có trên sàn không kiểm (commerio-backend#305); `shop_not_connected` khi gian hàng ngắt trước hoặc trong lúc việc chạy; `sku_exists_on_platform` khi sàn đã có sản phẩm mang SellerSku này mà không phải do lần gọi tạo trước của chính listing này (sàn tạo lệch quá 5 phút so với lần gọi tạo gần nhất của listing, listing chưa từng gọi tạo, hoặc sàn không cho biết giờ tạo): sản phẩm của người bán, app không ghi gì lên sàn, `message` "SKU <SellerSku> đã có trên <sàn> (<tên trên sàn>). Dùng Ghép SKU thay vì đẩy." (commerio-backend#399; sản phẩm tạo trong 5 phút quanh lần gọi tạo trước là do lần đó tạo dù sàn báo lỗi, app ghi nội dung như #346); mã chặn của 18.5 (`not_found`, `sku_not_ready`, `price_missing`, `category_unmapped`, `dimensions_missing`, `images_missing`) khi dữ liệu đổi giữa lúc xếp việc và lúc chạy, vì việc nền kiểm lại), `pushAttempts` đếm số lần đã thử.

**Dịch lỗi đẩy của sàn** (commerio-backend#567, FE#462; 24/11/2026).
- Trước đây BE lưu câu sàn trả làm `message` và FE dịch bằng bảng regex theo câu chữ (`FE/src/features/channel/listingPush.ts` `PUSH_ERROR_TRANSLATIONS`). Lazada: adapter ghép `message` ngoài cùng với `detail[].field`, `detail[].message` và **bỏ** `detail[].code`; `platformCode` là mã ngoài cùng. Chữ "E500: Create product failed" là câu `message` của chính Lazada cho mã 4110, app không gắn. Nay bảng dịch chuyển về BE, FE chỉ hiện.
- Mỗi adapter khai ~~`pushErrorMap: PushErrorRule[]`~~ `errorMap: PlatformErrorRule[]` (đổi tên 24/11/2026 theo code commerio-backend#567, vì bảng dùng chung cho đăng, đẩy tồn, đẩy giá); service không gắn tên sàn, thêm sàn là thêm adapter kèm bảng. `PlatformErrorRule = { platformCode: string | RegExp, field?: string, code, kind, message, target?, ops? }`. `ops?: ('push' | 'stock' | 'price')[]`, mặc định `['push']`: luật chỉ áp cho thao tác có trong danh sách, để mã khoá giá do khuyến mãi không bị dịch nhầm khi đăng sản phẩm (thêm 24/11/2026, commerio-backend#571: một bảng dùng chung cho đăng, đẩy tồn, đẩy giá). Adapter giữ lỗi có cấu trúc: Lazada `detail[] { field, code, message }`, TikTok `code`, `message`; khớp theo mã chi tiết trước (Lazada `detail[].code`), rồi mã ngoài cùng.
- `kind`: `data` (dữ liệu sản phẩm sàn không nhận, người bán sửa được trong app), `platform` (sàn từ chối vì lý do ngoài dữ liệu: gian hàng chưa đủ điều kiện, category bị khoá, lỗi nội bộ của sàn), `connection` (lỗi tạm, mất uỷ quyền). `shop_not_eligible` là `platform`, `listing_check_failed` là `data`, `marketplace_unavailable` là `connection`.
- `target`: cùng kiểu `BlockerTarget` của 18.10 (vd `{ kind: 'variant_field', field: 'weight' }`), `variantId` là biến thể của dòng lỗi (suy từ SKU người bán); `null` khi không suy được. Không có trong bảng mà Lazada có `detail[].field` khớp một attribute của spec thì vẫn suy `spec_attribute`.
- `platformCode`, `platformMessage`: mã và câu gốc của sàn để tra (Lazada lấy `detail[].code`, `detail[].message`, không lấy 4110/"E500" làm mã). FE hiện `message` và nút sửa theo `target` ở dòng chính, mã gốc trong "Chi tiết từ sàn".
- Mã chưa có trong bảng: `code` chung (`marketplace_rejected`), `message` "{tên sàn} không nhận sản phẩm: {platformMessage}", ghi log mức `warn` `push_error_unmapped` kèm `platform`, `platformCode`, `platformMessage`, `requestId` (không ghi token), và đếm metric `channel_push_error_unmapped_total{platform}` để bổ sung bảng. Lỗi đẩy tồn, giá chưa có trong bảng: `marketplace_rejected`, câu "{tên sàn} không nhận cập nhật tồn: {platformMessage}" (hoặc "giá"); metric thêm nhãn `op`, log `push_error_unmapped` có trường `op` (thêm 24/11/2026, commerio-backend#571).
- Lỗi `data`, `platform` không bao giờ là HTTP 5xx ở API của app; chỉ nằm trong `pushError` và `PushResult`.
- Bảng khởi đầu (soạn đủ khi làm issue, nguồn: `pushError` thật trên staging, bảng regex FE hiện có, tài liệu sàn):

| Sàn | `platformCode` | `code` | `kind` | `message` | `target` |
|---|---|---|---|---|---|
| lazada | `BIZ_CHECK_MEASURE_PROP_TEXT_INVALID` | `attribute_value_invalid` | data | Giá trị của thuộc tính {nhãn} phải là số kèm đơn vị, vd 500 g | `spec_attribute` (mã attribute trong câu sàn), hoặc `axis` nếu attribute đó là trục của sản phẩm |
| lazada | `BIZ_CHECK_PACKAGE_WEIGHT_BY_KG_INVALID` | `weight_out_of_range` | data | Cân nặng kiện hàng phải từ 0,001 đến 300 kg theo sàn | `variant_field` `weight` |
| lazada | `BIZ_CHECK_CAT_PROP_MANDATORY` | `attribute_required` | data | Thiếu {nhãn attribute} bắt buộc của category | `spec_attribute` |
| lazada | `BIZ_CHECK_SALEPROP_ATTRIBUTE_INVALID` | `axis_unmapped` | data | Thuộc tính biến thể {tên} không có trong category này | `axis` (18.8.3: tên thuộc tính biến thể không có trong khai báo `variation` gửi kèm; ~~tên tự đặt bị Lazada từ chối~~, sửa 24/11/2026, commerio-backend#572) |
| tiktok | `12052522` | `variant_images_missing` | data | Sàn bắt buộc ảnh cho mọi giá trị của {thuộc tính} | `product_field` `variantImages` |

Trạng thái `pushing` và sự kiện đã có: listing vào `pushing` lúc xếp việc, `channel.listing_sync_changed` phát khi vào `pushing` và khi ra `live`, `under_review`, `push_failed` (13.2). FE#462 nghe sự kiện này để làm mới dòng, đọc lại listing để lấy `pushError` (payload không mang lỗi). `stockSyncError`, `priceSyncError`, `SyncRunError` (18.5) dịch bằng cùng bảng của adapter khi làm (đổi tên `pushErrorMap` thành `errorMap`), `SyncFix` giữ nguyên cho các mã nó đang phủ.

Tạo sản phẩm mới mà sàn đã có đúng một SKU còn trên sàn cùng SellerSku (lần đẩy trước đã tạo dù báo lỗi, gặp Lazada "E500: Create product failed" 16/11/2026, commerio-backend#346): nhận về SKU đó và ghi nội dung, giá của app lên như đẩy lại, không tạo thêm; tồn đẩy ở lượt đồng bộ. SKU đó đang thuộc listing chưa gỡ khác, hoặc sàn có nhiều SKU còn trên sàn (chưa xoá) cùng SellerSku: `push_failed` `marketplace_rejected` kèm câu chỉ ghép tay.

**FE theo dõi** (R12): còn dòng `status = 'pushing'` trong `GET /channel/shops/:id/listings` thì gọi lại mỗi 5 giây; hết dòng `pushing`, hoặc đã gọi 30 phút, thì dừng. Tab trình duyệt bị ẩn thì tạm ngừng gọi, hiện lại thì gọi ngay một lần rồi tiếp tục chu kỳ. Khi SSE (commerio-backend#216) có sự kiện listing thì thay việc gọi lại bằng sự kiện.

Gỡ rồi đẩy lại cùng SKU: BE tạo bản ghi listing mới; `ListingRow` luôn trỏ tới listing chưa `delisted` mới nhất của SKU ở gian hàng đó; SKU chỉ còn listing đã gỡ thì trỏ listing gỡ mới nhất (FE hiện nút Đẩy lại, BE giữ được mã sàn và `contentSource` để đẩy lại đúng sản phẩm cũ: sản phẩm app tạo thì ghi lại nội dung app; sản phẩm người bán (`platform`) thì chỉ bật lại, không đổi tên, mô tả, ảnh; commerio-backend#399). Gỡ listing đang `pushing`: 409 `invalid_transition`.

#### 18.6.5 Ghép SKU tay (commerio-backend#220; đợt 4)

- Quyền `channel.listing.match` (CEO, Admin, Sale) cho `remote-products`, `sku-links` (18.12) và `listings/match`. FE ẩn hoặc hiện nút Ghép theo quyền này; nút Đẩy, Gỡ, đổi giá theo `channel.listing.manage`.
- `ChannelListing` thêm `pendingMapping: { variantId: string | null, externalSkuId: string | null, requestedBy: { id, name }, requestedAt } | null` (`variantId: null` là "không quản tồn"; `externalSkuId` là SKU sàn chờ ghép vào listing lỗi đẩy chưa có mã sàn, null khi đổi ghép thường).
- `listings/match`: 200 khi ghép SKU sàn chưa ghép, hoặc CEO làm (áp luôn, `statusHistory` ghi `selfApproved: true`). 202 khi người làm không phải CEO mà ghép sang "không quản tồn" hoặc đổi ghép đã có đơn; body là `ChannelListing` có `pendingMapping`. Listing đang có `pendingMapping`: 409 `mapping_pending`.
- Biến thể có listing `push_failed` chưa có mã sàn (commerio-backend#346): ghép SKU sàn chưa có listing vào biến thể đó thì dùng lại listing lỗi (thao tác `match`, 18.3), 200; đổi SKU người bán mà đã có đơn mang SKU người bán cũ thì người không phải CEO nhận 202, CEO duyệt mới ghi mã sàn. Ghép SKU sàn đã có listing sang biến thể đó thì listing lỗi tự gỡ (18.3 `delist`). Biến thể có listing `pushing`: 409 `invalid_transition`. Câu 422 "Biến thể đã ghép SKU sàn khác của gian hàng này" chỉ còn khi listing kia đã có mã sàn. SKU sàn đang chờ duyệt ghép vào listing lỗi: ghép SKU đó lần nữa 409 `mapping_pending`; `remote-products` (18.12) hiện SKU đó là đang chờ duyệt.
- `mapping/:action`: người gọi không phải CEO 403 `forbidden`; không có `pendingMapping` 409 `invalid_transition`; `version` lệch 409 `version_conflict`; `reject` thiếu `reason` 422 `errors.reason`.
- `version_conflict` của `listings/match` và `mapping/:action` kèm `current` (listing mới nhất, null khi không còn).
- `listings/match` và `sku-links` kiểm SKU sàn trên bản sao (`remote_skus`): mã SKU sàn không có trong lần đồng bộ gần nhất thì 422 `errors.externalSkuId` ("bấm Tải lại rồi ghép"). Đơn về cùng lúc với lần ghép không lọt bước CEO duyệt (BE khoá gian hàng trước khi kiểm đơn).
- Gỡ listing (tay, sàn xoá, ngắt gian hàng) bỏ luôn `pendingMapping`, ghi lần từ chối lý do "Listing đã gỡ"; dòng chỉ chờ duyệt "không quản tồn" thì xoá. Nối lại gian hàng đưa lên lại cả ghép "không quản tồn" đã duyệt, giữ người duyệt cũ.
- Bản sao SKU sàn làm mới: đọc trọn khi mở trang lần đầu, nút Tải lại, bước gợi ý của thiết lập, mỗi ngày một lần; sau lượt Đồng bộ listing, tối đa mỗi giờ một lần, đọc sản phẩm sửa từ lần trước (Lazada `update_after`, TikTok `update_time_ge`). SKU vừa thêm trên sàn hiện trong vòng một giờ, cần ngay thì bấm Tải lại (chạy nền, FE hỏi lại tới khi xong; commerio-backend#361); SKU xoá trên sàn ở Lazada rời bản sao ở lần đọc trọn. Mọi lời gọi tính vào hạn mức gọi sàn trong ngày.
- Lần đọc trọn chỉ thay bản sao khi sàn trả đủ danh sách (đọc ít hơn tổng sàn báo thì lỗi). Lượt định kỳ lỗi thì thử lại sau 1 giờ, rồi 2, 4, … tối đa 24 giờ; nút Tải lại vẫn đọc ngay. Sàn trả rỗng trong khi bản sao còn SKU thì giữ bản sao tới lần đọc trọn sau. Tiêu đề có nhãn biến thể đã lưu không bị thay bằng tiêu đề thiếu nhãn.

#### 18.6.6 Đồng bộ tồn, giá, ẩn hiện (commerio-backend#223, #224, #226; đợt 4, TikTok đợt 5)

Nhãn FE trên trang listing, chỉ đọc trường BE trả. Chữ theo FE main (FE#312 gộp tồn và giá thành một dòng đồng bộ; sửa theo FE ngày 20/11/2026, commerio-backend#223):

| Điều kiện | Nhãn |
|---|---|
| `stockSync = 'error'` | Lệch tồn: sàn {platformStock} (sàn thấp hơn app hai lượt đối chiếu liền, hoặc đã đẩy đúng số mà sàn vẫn cao hơn) |
| `stockSyncError` khác null | Đồng bộ tồn lỗi, tooltip là `stockSyncError.message` kèm giờ |
| `priceSyncError` khác null | Đồng bộ giá lỗi (thường do sàn đang khuyến mãi), tooltip là `priceSyncError.message` kèm giờ |
| `priceSync = 'pending'` | Dòng đồng bộ dưới nhãn trạng thái: "Chờ đồng bộ giá mới, sàn đang {lastPushedPrice}"; cùng chờ tồn thì "Chờ đồng bộ giá (sàn đang {lastPushedPrice}) và tồn" |
| `status = 'hidden'` và `hiddenBy = 'zero_stock'` | Tạm ẩn (đặt tồn 0) |
| `outsideChange.kind = 'disabled'` | Bị tắt trên Seller Center · chờ CEO |
| `outsideChange.kind = 'price_changed'` | Giá bị sửa trên Seller Center: {platformPrice} · chờ CEO |

**Kho của gian hàng trên sàn** (commerio-backend#430, chốt 19/11/2026): MVP một kho, app chỉ quản kho bán mặc định của người bán trên sàn (`25` mục 6.5); kho khác người bán dùng việc riêng, app không đọc, không đẩy, không nhận đơn xuất từ đó. Trang gian hàng hiện đủ các kho, không cho chọn.

| Method | Đường dẫn | Quyền | Response |
|---|---|---|---|
| GET | `/channel/shops/:id/warehouses` | `channel.shop.view` | `{ items: { code, name, address: string \| null, kind: 'sales' \| 'return', isDefault: boolean, managed: boolean }[] }`. Gọi sàn mỗi lần (Lazada GetWarehouseBySellerId). `managed`: kho app quản (đúng một kho, hoặc không kho nào khi sàn chưa có kho bán). Sàn chỉ một kho bán (TikTok): `items: []`. Lỗi: 404 gian hàng; 409 `shop_not_connected`, `marketplace_rejected`; 503 `marketplace_unavailable` |

`priceSync` trả `pending` cả khi cột lưu `synced` mà giá đang bán khác `lastPushedPrice` (đổi giá chuẩn, xác nhận giá gian hàng), tính lúc đọc (commerio-backend#360).

Gian hàng `needs_reauth`: việc đẩy giữ lại, listing ở `stockSync = 'pending'`, `Shop.pendingJobs` đếm số việc đang giữ. **Đơn chưa cập nhật** (gian hàng mất uỷ quyền, hoặc 15 phút chưa có lượt lấy đơn nào chạy xong trọn; `19` cột `orders_pulled_ok_at`): số có thể bán của SKU có listing trên gian hàng đó chỉ có thể cao hơn số thật, nên BE không đẩy **tăng** tồn của SKU đó lên bất kỳ gian hàng nào của công ty BE chỉ so với số sàn **vừa đọc** trong cùng lượt, không so với `platformStock` (số app gửi lần trước; sàn chưa lấy đơn có thể đã bán bớt nên số thật trên sàn thấp hơn số đó). Vì vậy tồn của SKU đó chỉ được đẩy trong lượt đối chiếu có đọc sàn, và chỉ khi số mới không lớn hơn số vừa đọc; đọc sàn lỗi thì không đẩy. Việc đẩy theo sự kiện (`channel.stock_push`, không đọc sàn) không đẩy tồn SKU đó. Nhánh đối chiếu "sàn cao hơn thì đẩy giảm" vẫn đi; nhánh "sàn thấp hơn" (đẩy tăng, Lệch tồn) bỏ qua. Đẩy sản phẩm mới và đẩy lại sản phẩm thì gửi tồn 0. Listing bị giữ ở `stockSync = 'pending'` kèm `stockSyncError.code = 'orders_stale'`, câu nêu tên gian hàng và mốc lấy đơn xong gần nhất. `Shop` trả `ordersStale` (boolean), `ordersPulledOkAt` (ISO, null được) và `orderPullError` (câu `Kéo đơn lỗi: …` của lượt kéo đơn định kỳ gần nhất, null khi lượt sau chạy trọn) để FE hiện nhãn "Đơn chưa cập nhật". Giá vẫn đẩy. Lấy đơn xong trọn thì BE tự đẩy lại tồn cho mọi gian hàng (`25` E28; commerio-backend#223). `hide`, `unhide` là bước hệ thống theo trạng thái SKU, không có route cho người dùng.

**Chưa có số tồn** (commerio-backend#460, `25-vong-doi-ly-tuong.md` mục 6.4, 6.5): SKU chưa có thẻ kho tăng tồn thực và chưa nằm trên phiếu kiểm kê đã ghi sổ thì BE không đẩy tồn, không đối chiếu tồn mọi listing của SKU đó (không ghi `platformStock`, không bật Lệch tồn). Listing ở `stockSync = 'pending'` kèm `stockSyncError.code = 'stock_not_counted'`, FE hiện nhãn "Chưa có số tồn". Mã này thắng `orders_stale`. Listing ẩn bằng tồn 0 vẫn được gửi 0. Giá vẫn đẩy. Có phiếu nhận hoặc phiếu kiểm kê ghi sổ thì lượt sau đẩy như thường.

#### 18.6.7 Giá theo gian hàng (commerio-backend#225; đợt 5)

`ListingRow` thêm:

- `shopPrice: number | null`: giá niêm yết do bộ lọc giá tính cho gian hàng (`25` mục 6.2).
- `priceSource: 'standard' | 'shop' | 'override' | null`: giá chuẩn, giá theo bộ lọc, giá ghi đè tay.
- `pendingPrice: number | null`, `configVersionId: string | null`: giá mới chờ xác nhận và phiên bản cấu hình sinh ra nó. Có giá chờ khi đổi giá muốn bán, kích hoạt cấu hình phí, thuế, lãi tối thiểu, hoặc khi giá vốn tăng làm giá đang trên sàn cho thực nhận dưới giá thấp nhất (đề xuất giá mới theo `25` mục 6.2: thực nhận mục tiêu là giá muốn bán, hoặc giá thấp nhất nếu cao hơn; commerio-backend#225).
- `belowFloor: boolean | null`: giá đang bán dưới giá thấp nhất; `null` khi chưa có giá vốn. Người không có `inventory.cost.view` vẫn thấy cờ này nhưng không thấy giá vốn và giá thấp nhất (R4).
- `netReceived: number | null`: thực nhận mỗi món theo giá đang bán, `giá × (1 − tổng phí %) − phí cố định mỗi món` (`25` mục 6.2); `null` khi gian hàng chưa có phí đang áp dụng (thêm 17/11/2026, commerio-backend#225).
- **SKU chưa lên sàn** (chưa có listing, listing `delisted`, hoặc `push_failed` không có giá ghi đè tay; thêm 22/11/2026, `29-luong-san-pham.md` bước 4): "giá đang bán" ở ba trường `netReceived`, `belowFloor`, `feeWarning` là **giá bộ lọc lần đăng sẽ gửi** (`firstPushCalculations`); `price` của dòng cũng là giá đó. Hai ngoại lệ: gian hàng chưa có cấu hình phí thì ba trường `null` (và lần đăng bị chặn, 18.9 R5); SKU chưa có giá muốn bán thì `price` rơi về giá chuẩn và ba trường tính từ giá chuẩn. Số mặc định này có sẵn ở `GET` listings; `POST /channel/products/:productId/price-quote` (18.9 R1) chỉ dùng cho giá người bán gõ thử.
- `feeWarning: 'over_50' | null`: tổng phí và thuế của gian hàng trên 50%; tổng từ 100% trở lên thì không tính giá, listing giữ giá chuẩn (thêm 17/11/2026, commerio-backend#225).

Ghi đè tay (`25` mục 6.2 bước 6) (thêm 17/11/2026, commerio-backend#225): `PUT /channel/shops/:id/listings/:listingId/price` (`channel.listing.manage`), body `{ version, price: number | null }` (`version` của listing; `null` bỏ ghi đè), trả `ChannelListing`. Giá ghi đè vẫn qua bước 5: thực nhận dưới giá thấp nhất trả 422 `below_floor`.

Giá trên sàn là `lastPushedPrice` (18.5). Trang giá chờ xác nhận dùng `GET /channel/listings/pending-prices` và `POST /channel/listings/:id/confirm-price` (mục 21.4). Sàn từ chối giá thì giữ giá cũ, ghi `priceSyncError`.

#### 18.6.8 Hạn mức gọi sàn theo công ty (commerio-backend#215; đợt 3)

- Phần của công ty trong ngày (giờ Việt Nam) = `max(CHANNEL_COMPANY_MIN_CALLS, trần chung × số gian hàng active của công ty trên sàn đó / tổng gian hàng active trên sàn đó)`. `CHANNEL_COMPANY_MIN_CALLS` mặc định 500. Trần chung vẫn là `LAZADA_DAILY_CALL_LIMIT` (14.5); TikTok là `TIKTOK_DAILY_CALL_LIMIT` (thêm 15/11/2026, commerio-backend#215). Gian hàng đang `connecting` (chưa thiết lập xong) không tính vào tỷ lệ; công ty đang lên gian hàng đầu tiên chỉ có `CHANNEL_COMPANY_MIN_CALLS`. Làm mới token chỉ tính vào trần chung, không tính phần công ty (thêm 15/11/2026, commerio-backend#215).
- Giới hạn năng lực: mỗi gian hàng `active` cần khoảng 384 lượt việc nền mỗi ngày (kéo đơn 5 phút = 288, đồng bộ 15 phút = 96, chưa tính đọc dòng đơn, đẩy tồn, bản sao SKU). Phần tỷ lệ chỉ đủ khi trần chung chia tổng gian hàng active ≥ 384; với trần Lazada 9000, quá khoảng 23 gian hàng active toàn app thì việc nền chạm trần trước khi hết ngày; khi đó phải xin nâng hạn mức hoặc giãn lịch (thêm 15/11/2026, commerio-backend#215).
- Thao tác bấm tay dừng khi công ty đã dùng 90% phần của mình; việc nền chạy tới 100%, hết thì thử lại sau.
- Thao tác bấm tay bị chặn trả 503 `marketplace_unavailable` kèm `platformCode`: `company_call_limit` (hết phần của công ty) hoặc `daily_call_limit` (hết trần chung). FE báo "Hôm nay đã hết lượt gọi sàn cho thao tác tay. Việc tự động vẫn chạy và sẽ đồng bộ sau".
- TikTok giới hạn theo từng API chứ không theo ngày; luật đếm ghi ở `tich-hop-san/tiktok.md` khi làm commerio-backend#226. Mã trả về cho FE giống Lazada.

#### 18.6.9 Uỷ quyền và kết nối lại (commerio-backend#201; đợt 3)

Không thêm trường ngoài 18.4 (`authExpiresAt`, `refreshExpiresAt`, `tokenExpiringSoon`, `reconnect`). FE hiện nhãn "Sắp hết hạn" theo `tokenExpiringSoon` và nút Kết nối lại cho gian hàng `needs_reauth`, `disconnected`. Sale, Kho gọi `authorize-url` hoặc `callback`: 403 `forbidden`.

#### 18.6.10 Mã lỗi mới của 18.6

| HTTP | `code` | Khi nào | FE báo |
|---|---|---|---|
| 409 | `shop_has_open_orders` (thêm `openOrders`; thêm `orders` ở 18.7.8) | 18.6.1 | Còn {openOrders} đơn chưa xong. Đợi các đơn hoàn tất hoặc huỷ rồi ngắt |
| 409 | `shop_awaiting_stocktake` | Đẩy listing khi gian hàng chờ kiểm kê đầu kỳ | Ghi sổ phiếu kiểm kê đầu kỳ trước khi đẩy sản phẩm |
| 409 | `shop_awaiting_allocation` (thêm 09/11/2026), kèm `waitingFor: 'open_orders' \| 'allocation'` | 18.6.11. Đẩy listing khi lượt kéo đơn còn mở chưa xong (`open_orders`) hoặc phiếu đầu kỳ đã ghi sổ mà chưa phân hàng xong (`allocation`) | `open_orders`: Đang kéo đơn còn mở về. Đẩy sản phẩm sau khi lượt này xong. `allocation`: Đang chia hàng cho các kiện sau kiểm kê. Đẩy sản phẩm sau khi chia xong |
| 503 | `sync_run_busy` (thêm 24/11/2026, commerio-backend#570) | `POST …/listings/sync`: đua với việc đồng bộ đang nhận lượt, chèn lại 5 lần vẫn không tạo được lượt (rất hiếm) | Đang có lượt đồng bộ khác, bấm lại sau ít giây |
| 409 | `shop_not_awaiting_stocktake` (thêm 09/11/2026) | 18.6.11. Lập lại phiếu khi gian hàng không chờ kiểm kê đầu kỳ | Gian hàng không còn chờ phiếu kiểm kê đầu kỳ |
| 409 | `opening_stocktake_open` (thêm 09/11/2026), kèm `number`, `status` | 18.6.11. Lập lại phiếu khi phiếu hiện tại còn `draft` hoặc `pending` | Phiếu {number} vẫn đang mở. Sửa hoặc duyệt phiếu này |
| 409 | `mapping_pending` | Ghép lại listing đang chờ CEO duyệt | Listing này đang chờ CEO duyệt ghép |
| 422 | `below_floor` (thêm 17/11/2026, commerio-backend#360) | Nhận giá sàn mà thực nhận dưới giá thấp nhất (`25` mục 6.2) | Giá trên sàn thấp hơn giá thấp nhất. Đẩy lại giá app hoặc gỡ listing |
| 503 | `marketplace_unavailable` + `platformCode: company_call_limit` | 18.6.8 | Như 18.6.8 |
| (dòng) | `sku_not_ready` | `PushResult.code`, SKU chưa `ready` | SKU chưa đủ điều kiện bán (xem trạng thái sản phẩm) |
| (pushError) | `shop_not_eligible` (thêm 17/11/2026, commerio-backend#305) | 18.6.4. TikTok: gian hàng chưa đủ điều kiện đăng bán | Gian hàng TikTok chưa đủ điều kiện đăng bán: {message}. Hoàn tất trên Seller Center rồi đẩy lại |
| (pushError) | `listing_check_failed` (thêm 17/11/2026, commerio-backend#305) | 18.6.4. TikTok: sản phẩm sai luật sàn | TikTok từ chối sản phẩm: {message}. Sửa sản phẩm hoặc ~~ghép danh mục~~ thông tin TikTok của sản phẩm (category, attribute; đổi 18/11/2026) rồi đẩy lại |

#### 18.6.11 Chờ phân hàng và lập lại phiếu kiểm kê đầu kỳ (commerio-backend#198 phần 2, #199 phần b; Thành chốt 09/11/2026)

Bốn quyết định của Thành ngày 09/11/2026, từ mục "Còn chờ quyết" của PR commerio-backend#289 (https://github.com/DA-EC-System/commerio-backend/pull/289).

**Chờ phân hàng.** Phiếu kiểm kê đầu kỳ ghi sổ thì gian hàng thoát chờ kiểm kê (18.6.2) và sang chờ phân hàng. Thoát chờ phân hàng khi channel nhận `fulfillment.allocation_done` có `cause = { type: 'stocktake', documentId }` với `documentId` trùng phiếu đầu kỳ vừa ghi sổ của gian hàng (mục 11.2). Channel giữ `documentId` của phiếu tới khi thoát chờ phân hàng, vì `openingStocktake` đã về null. Sự kiện không có `cause`, hoặc `cause` của phiếu khác, không làm thoát chờ. Sự kiện này do `settleOpeningStocktake` phát (mục 11.3): channel gọi hàm trong chính giao dịch thoát chờ kiểm kê, sau khi đặt `openingStocktake = null`; hàm lỗi thì cả giao dịch rollback, gian hàng vẫn chờ kiểm kê và lượt xử lý `inventory.stocktake_posted` chạy lại. Hàm luôn phát, kể cả khi `variantIds` rỗng, nên gian hàng không kẹt vì SKU đếm khớp sổ hay SKU không có kiện. Bước chốt lỗi và giao dịch rollback thì consumer Kafka `channel-opening-stocktake` thử lại 3 lần (chờ 1 s, 5 s, 30 s, mục 10.6 dòng V39); vẫn lỗi thì sự kiện vào topic `commerio.inventory.dlq`. Đây không phải việc pg-boss nên không hiện ở trang việc lỗi (mục 14.5, `/jobs/dead`), Admin không chạy lại được trên app: người vận hành sửa nguyên nhân rồi phát lại bằng `replay-dlq.ts` (`src/modules/core/platform/service/outbox/replay-dlq.ts`) từ dòng lệnh. Trong lúc đó phiếu ở `posted` mà gian hàng vẫn chờ kiểm kê: FE hiện thanh báo "Đang xử lý phiếu kiểm kê, quá lâu thì liên hệ quản trị nền tảng", không có nút lập lại (đổi 11/11/2026).

**Chạy lại lượt đơn còn mở.** Cùng giao dịch thoát chờ kiểm kê, BE đặt `orderCutoffAt` bằng thời điểm đếm, đặt lại `open_orders_pulled_at = null`, gọi `settleOpeningStocktake` (đoạn trên) và xếp lại lượt kéo đơn còn mở (18.2) theo mốc mới (lượt này chạy nền sau khi giao dịch commit); gian hàng không `active` thì xếp khi nối lại. Lý do: mốc dời từ lúc thiết lập lên thời điểm đếm, mà vòng kéo định kỳ bỏ đơn đặt trước mốc chưa có trong DB, nên đơn đặt giữa lúc thiết lập và lúc đếm chưa kéo về (hết hạn mức gọi sàn, gian hàng `needs_reauth`) sẽ mất nếu không chạy lại. Đơn đã có thì bỏ qua. Bước `open_orders` của 18.7.7 quay về `running`. Đẩy tồn lần đầu cần cả hai: lượt kéo đơn còn mở theo mốc mới đã xong, và đã thoát chờ phân hàng (bước `allocate` của 18.7.7 `done`).

**Đẩy listing tay khi đang giữ tồn.** `POST /channel/shops/:id/listings/push` khi gian hàng đang chờ phân hàng, hoặc lượt kéo đơn còn mở chưa xong (cả chế độ `push`, 18.6.2): 409 `shop_awaiting_allocation`, problem body thêm `waitingFor: 'open_orders' | 'allocation'` (lượt đơn mở chưa xong thì `open_orders`, dù đang chờ phân hàng). BE không đẩy sản phẩm với tồn 0, không xếp việc. Thứ tự kiểm: `shop_not_active`, `shop_awaiting_stocktake`, `shop_awaiting_allocation`, `shop_not_connected`.

**Lập lại phiếu kiểm kê đầu kỳ.** Phiếu đầu kỳ bị từ chối (`rejected`) hoặc huỷ (`cancelled`) thì gian hàng vẫn chờ kiểm kê, vì hai trạng thái này là trạng thái cuối và không phát sự kiện (mục 15.3). Máy trạng thái phiếu kho không đổi; channel lập phiếu mới qua cổng `createOpeningStocktake` (mục 11.3).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/channel/shops/:id/opening-stocktake` | `shop.connect` | (không có body) | `{ shop, stocktakeNumber }` |

- Chỉ hợp lệ khi gian hàng `active`, `openingStocktake` khác null, và phiếu hiện tại ở `rejected`, `cancelled` hoặc không còn (`openingStocktakeStatusOf` không trả id này).
- BE làm dưới khoá dòng gian hàng: đọc trạng thái phiếu, gọi `createOpeningStocktake(shopId, { actorId })`, thay `openingStocktake` bằng phiếu mới (`status = 'draft'`), ghi một dòng nhật ký. `orderCutoffAt` giữ mốc tạm; phiếu mới ghi sổ thì đặt lại theo thời điểm đếm của phiếu mới (18.6.2).
- Phiếu mới cũng mỗi SKU đang bán một dòng, không giới hạn số dòng (mục 11.3).
- Lỗi:
  - Gian hàng không `active`: 409 `shop_not_active`.
  - `openingStocktake = null` (chưa từng chờ kiểm kê, hoặc phiếu đã ghi sổ), hoặc phiếu hiện tại đã `posted` mà BE chưa xử lý `inventory.stocktake_posted`: 409 `shop_not_awaiting_stocktake`.
  - Phiếu hiện tại còn `draft` hoặc `pending`: 409 `opening_stocktake_open`, problem body thêm `number`, `status`.
  - Hai lần gọi đua: lần sau thấy phiếu mới ở `draft` nên nhận 409 `opening_stocktake_open`.
- FE: thanh báo chờ kiểm kê (18.6.2) có nút "Lập lại phiếu kiểm kê" khi `openingStocktake.status` là `rejected` hoặc `cancelled`, chỉ hiện cho người có `shop.connect`. Thành công thì cập nhật gian hàng theo `shop` trả về và link tới phiếu mới. Bước `opening_stock` của 18.7.7 vẫn `pending`.

#### 18.6.12 Xoá gian hàng đã ngắt (commerio-backend#398, thêm 19/11/2026)

`DELETE /channel/shops/:id` body `{ confirm: "XOA", version }`. Quyền `channel.shop.disconnect` **và** vai trò CEO (như duyệt ghép SKU), kiểm trước body: không đủ là 403 trước 422. `confirm` khác đúng chuỗi `XOA` (kể cả `xoa`, `XOA ` có khoảng trắng) hoặc thiếu: 422 `validation_failed`, `errors.confirm` = "Gõ đúng XOA để xác nhận xoá". Kiểm theo thứ tự, dừng ở lỗi đầu tiên:

1. 404 `not_found` (không có, công ty khác, id sai dạng).
2. 409 `shop_not_disconnected` kèm `current: Shop`: chỉ xoá gian hàng `disconnected` (token đã xoá, lịch việc đã bỏ, listing đã gỡ theo luồng ngắt 18.6.1).
3. 409 `version_conflict` kèm `current: Shop`.
4. 409 `shop_has_finance_data` kèm `financeData: { ledgerEntries, ledgerPackageLines, settlementStatements, settlementBatches, orderSettlements, documents, payments }` (số dòng theo nhóm, đếm theo `shop_id` hoặc đơn của gian hàng). `orderSettlements` chỉ đếm trạng thái tiền khác `none`; `documents` là hoá đơn, phiếu thu, phiếu chi của đơn; `payments` là trạng thái tiền, mã thanh toán, giao dịch cổng của đơn. Có nhóm > 0 thì không xoá gì (sổ tiền chỉ thêm, MVP).
5. 409 `shop_has_open_inspection` kèm `documents: { id, number }[]`: còn phiếu kiểm hàng hoàn (`KT`) nháp hoặc chờ duyệt đã cộng chờ xử lý (kho đã quét). Thẻ kho chỉ thêm nên không xoá được phiếu đó; kho ghi sổ phiếu rồi xoá lại (review commerio-backend#398).

Việc nền của gian hàng (làm mới token, tải lại SKU sàn) giữ khoá quá 3 giây: 409 `shop_busy`, thử lại sau.

Xoá trong một giao dịch, dưới khoá phiên `channel.token:<id>` và `channel.remote_skus:<id>` và khoá dòng gian hàng: kiện của đơn (kiện còn giữ hàng thì nhả, số Đang giữ giảm, tồn thực không đổi, không ghi thẻ kho), kiện trả lạc gắn yêu cầu trả của gian hàng, đơn, dòng đơn, ảnh minh chứng gắn vào yêu cầu trả (`core.attachments`, commerio-backend#437; tệp `core.files` giữ lại), yêu cầu trả, dòng yêu cầu trả, trạng thái tiền `none`, phiên bản cấu hình phí của gian hàng, số liệu theo ngày của gian hàng, kênh hộp thư của gian hàng (hội thoại, tin nhắn, ghi chú, nhãn gắn), listing, lần tính giá, đơn gốc, SKU sàn, thư báo uỷ quyền, gian hàng.

Quyết định (Khang chốt 19/11/2026 khi viết plan):

- Phiếu kho thuộc gian hàng: `shop_id` của gian hàng, kiểm kê đầu kỳ (`source_type = 'shop_setup'`), phiếu theo kiện, yêu cầu trả, kiện trả lạc của gian hàng, hoặc `order_id` thuộc đơn của gian hàng. Nháp, chờ duyệt: xoá (trừ phiếu đã có thẻ kho trỏ tới: chặn bằng `shop_has_open_inspection`). Trạng thái khác: giữ, `shop_id` = null, thêm ghi chú "Gian hàng <tên> đã xoá"; `source_id`, `order_id` giữ nguyên (trỏ tới chứng từ đã xoá). **Cần Bình duyệt.**
- Không xoá: `core.state_transitions`, `core.audit_logs` (chỉ thêm, giữ làm nhật ký), thẻ kho, `channel.api_usage`, `channel.webhook_events`, `channel.category_maps`.
- Nhật ký: một dòng `core.audit_logs` `delete` `channel.shops`, nhãn là tên gian hàng, không `operation`; `before` = `{ shopName, platform, externalShopId, status }`, `after` = `ShopDeleteResult`.
- Việc pg-boss còn chờ của gian hàng đã xoá tự bỏ qua, không vào trang việc lỗi. Chưa phát `channel.shop_deleted` (PR riêng).
- Nối lại cùng seller sau khi xoá tạo gian hàng mới, thiết lập lại từ đầu.

`ShopDeleteResult` (200):

```ts
interface ShopDeleteResult {
  deleted: {
    orders: number; orderLines: number; returnRequests: number; returnRequestLines: number;
    packages: number; packageLines: number; returnParcels: number;
    listings: number; priceCalculations: number; rawOrders: number; remoteSkus: number;
    stockDocuments: number;   // phiếu kho nháp, chờ duyệt đã xoá
    configVersions: number; orderSettlements: number; messageChannels: number;
  };
  detached: { stockDocuments: number };  // phiếu kho giữ lại, đã cắt shop_id
}
```

Bỏ `reportRows` ngày 20/11/2026 (commerio-backend#333): bảng `insight.daily_channel_summary` đã xoá, không còn số liệu theo ngày của gian hàng để dọn.

FE (FE#297): nút Xoá ở gian hàng tab Đã ngắt, hộp xác nhận bắt gõ `XOA`, báo lại số dòng đã xoá.

### 18.7 Bổ sung đợt 2 theo Test_UI (FE#163, FE#188; commerio-backend#200, #198; 06/11/2026)

**Trạng thái:** Thành chốt 06/11/2026. Phần này thêm vào 18.1–18.6 những trường, mã lỗi và luật mà màn gian hàng của Test_UI cần. Chỗ nào 18.1–18.6 viết khác thì theo 18.7; mỗi chỗ đổi ghi rõ câu cũ. Luật chuyển tiếp của 18.6 vẫn áp: BE chỉ thêm, body cũ FE đang gửi vẫn nhận tới khi PR FE của đợt 2 merge. Đường dẫn giữ `/channel/shops`, không đổi sang `/marketplace/shops` như Test_UI.

#### 18.7.1 Số liệu trên bảng gian hàng (PR phần 18.7 của commerio-backend#200: PR #284)

`Shop` thêm sáu trường (24/11/2026 thêm bốn trường cuối bảng, commerio-backend#565), trả ở cả `GET /channel/shops` và `GET /channel/shops/:id` (và mọi chỗ trả `Shop`):

| Trường | Kiểu | Nghĩa |
|---|---|---|
| `pendingOrderCount` | `number` | Số đơn của gian hàng chưa `completed` hoặc `cancelled`. Cùng cách đếm với `openOrders` của 18.6.1 |
| `orders7d` | `number` | Số đơn khách đặt trong 7 ngày gần nhất, theo `placedAt` của đơn (lúc đặt trên sàn, không phải lúc app nhận đơn), tính lùi 7 × 24 giờ từ lúc gọi |
| `statusChangedAt` | `string` (ISO) | Lần đổi `status` gần nhất. Gian hàng chưa đổi lần nào thì bằng `createdAt` |
| ~~`feeConfigVersion`~~ `feeConfigId` | `string \| null` | `id` của cấu hình phí đang áp dụng (`active`) của gian hàng (mục 21.4); `null` khi chưa có. FE dẫn tới `/finance/configs/:id`. Đổi 09/12/2026: bỏ `feeConfigVersion` (`number`, luôn `null`) vì không có số phiên bản theo gian hàng (`FinanceConfig.version` là số khoá lạc quan); app chưa có người dùng nên không giữ tên cũ |
| `walletMismatch` | `boolean` | Thêm 11/11/2026 (commerio-backend#251). Lần đối soát xong gần nhất có số của gian hàng ra lệch ví. Cách suy ở mục 21.3 |
| `walletDiff` | `string \| null` | Thêm 11/11/2026. Số lệch ví của lần đó; `null` khi gian hàng chưa có lần đối soát xong nào có số (mục 21.3) |
| `unlinkedSkuCount` | `number` | Thêm 24/11/2026 (commerio-backend#565). Số SKU trong bản sao SKU sàn chưa có listing chưa gỡ và không chờ duyệt, bằng `counts.unlinked` của `GET remote-products` (18.12). Có ở mọi trạng thái gian hàng, kể cả sau thiết lập (`setup.unmatchedCount` chỉ có tới 24 giờ sau thiết lập). FE hiện ở bảng gian hàng, bấm vào mở tab "Chưa liên kết" |
| `displayName` | `string \| null` | Thêm 24/11/2026 (commerio-backend#565). Tên người dùng đặt ở trang Gian hàng (`PATCH /channel/shops/:id`), không đặt trong wizard. `null` thì FE hiện `shopName` (tên sàn trả, ghi đè mỗi lần nối lại; shop sandbox TikTok có tên dạng `SANDBOX_VN…`). Mọi chỗ FE hiện tên gian hàng dùng `displayName ?? shopName` |
| `ordersPulledOkAt` | `string \| null` | Có trong code từ commerio-backend#223, ghi vào hợp đồng 24/11/2026. Giờ bắt đầu của lượt lấy đơn gần nhất chạy xong trọn (`19` cột `orders_pulled_ok_at`; định kỳ hoặc nút "Đồng bộ đơn"). FE ghi "Đồng bộ đơn gần nhất" bằng trường này, **không** dùng `lastOrderSyncAt` (con trỏ kéo đơn, 18.4 "BE tự kéo mỗi 5 phút, từ mốc `lastOrderSyncAt`": lượt kéo đơn còn mở sau thiết lập cố ý không đẩy con trỏ này, nên gian hàng có đơn mà vẫn hiện "Chưa đồng bộ") |
| `openOrdersPulledAt` | `string \| null` | Thêm vào API 24/11/2026 (cột có sẵn `open_orders_pulled_at`). Lượt kéo đơn còn mở sau thiết lập xong lúc nào. `ordersPulledOkAt` null mà trường này có thì FE ghi "Đã lấy đơn đang xử lý lúc {giờ}, chờ lượt đồng bộ đầu tiên"; cả hai null thì "Chưa đồng bộ" |

#### 18.7.2 Tìm, lọc và "Cần xử lý" (FE tự lọc; BE chỉ thêm `walletMismatch`)

FE tự tìm, lọc trạng thái và đếm trên `{ items }`, như đề xuất 1 của 18.1. Một công ty có ít gian hàng nên BE không thêm query.

"Cần xử lý" là gian hàng thoả một trong sáu điều kiện:
- `status = 'needs_reauth'`;
- `status = 'active'` và `tokenExpiringSoon = true`;
- `status = 'connecting'`;
- `walletMismatch = true` (mục 21.3; thêm 11/11/2026);
- `status = 'active'`, `capabilities.returnWindow = 'days'` và `returnWindowDays = null`: nhãn "Chưa nhập số ngày hạn trả", mở ô sửa (`PATCH /channel/shops/:id`; commerio-backend#362, thêm 17/11/2026).
- `categoryChangeIssues > 0`: số listing của gian hàng có `categoryChange.status` là `failed` hoặc `mismatch` (18.5, `apply-category`); nhãn "Đổi category trên sàn chưa xong", mở danh sách listing lọc theo cờ này (`Shop.categoryChangeIssues: number`, commerio-backend#467, thêm 20/11/2026).

Năm nhóm hiển thị của Test_UI suy từ `status` và `tokenExpiringSoon`. "Sắp hết hạn" vẫn không phải trạng thái (18.1):

| Nhóm Test_UI | `status` | `tokenExpiringSoon` |
|---|---|---|
| Hoạt động (`ok`) | `active` | `false` |
| Sắp hết hạn (`exp`) | `active` | `true` |
| Đang thiết lập (`setup`) | `connecting` | bỏ qua |
| Cần kết nối lại (`deauth`) | `needs_reauth` | bỏ qua |
| Đã ngắt (`off`) | `disconnected` | bỏ qua |

#### 18.7.3 Sàn chưa mở được (PR phần 18.7 của commerio-backend#200: PR #284)

`GET /channel/shops/platforms` trả thêm sàn chưa kết nối được, để FE hiện sàn đó ở trạng thái mờ kèm lý do.

`ShopPlatform` thêm:
- `connectable: boolean` (trước đây luôn `true`);
- `reason: string | null`: câu cho người đọc khi `connectable: false`, ví dụ "Shopee chưa cấp quyền API cho ứng dụng sinh viên". `null` khi `connectable: true`;
- sàn `connectable: false` có `methods: []`. `capabilities` vẫn có mặt (R4); FE không đọc khi `connectable: false`.

Luật:
- Sàn có adapter đủ cấu hình cho ít nhất một cách nối: `connectable: true`, như cũ.
- Sàn có adapter mà thiếu cấu hình trên môi trường này: `connectable: false`, `reason` nói môi trường chưa cấu hình kết nối sàn đó.
- Sàn chưa có adapter mà BE vẫn muốn hiện: `connectable: false`, `reason` do BE khai. Sàn `mock` không trả. Hiện có một sàn:
  - `shopee`: "Shopee chưa cấp quyền API cho ứng dụng sinh viên".
- TikTok có adapter từ commerio-backend#285 (#217, 07/11/2026), nên theo hai luật đầu (Thành chốt 06/11/2026: MVP gồm TikTok). Thứ tự trả về: sàn có adapter theo thứ tự đăng ký (`lazada`, `tiktok`), rồi sàn chưa có adapter.
- Vẫn không trả khoá, token, secret, URL nội bộ, tên biến môi trường.

**Đổi ở 18.1:** câu "Chỉ trả sàn có adapter đã đăng ký **và** đủ cấu hình cho ít nhất một cách nối. Các mục trả về có `connectable: true`" thay bằng: trả cả sàn chưa kết nối được, với `connectable: false`. Câu "Không có adapter đủ cấu hình thì trả 200 `{ items: [] }`" thay bằng: danh sách có thể không rỗng mà không mục nào `connectable: true`. Câu báo rỗng của đề xuất 3 ở 18.1 hiện khi không mục nào `connectable: true`.

#### 18.7.4 Màn kết quả uỷ quyền (`company_mismatch`: commerio-backend#264; `previousStatus`, `remoteSkuCount`: PR phần 18.7 của commerio-backend#200: PR #284; `remoteProductCount`: commerio-backend#297)

Mỗi phần tử `{ shop, created, reconnect }` trong `shops[]` của `POST /channel/shops/:platform/callback` và `POST /channel/shops/:platform/token` thêm:
- `previousStatus: ShopStatus | null`: trạng thái gian hàng ngay trước lần nối này. `null` khi `created: true`.
- `remoteProductCount: number | null`: số sản phẩm người bán có trên sàn lúc nối, không tính sản phẩm đã xoá trên sàn. Nghĩa cố định cho mọi sàn, sàn nào cũng trả. BE lấy bằng tổng sàn trả sẵn, không đọc hết danh sách (Lazada: `total_products` của GetProducts, `filter=all`; TikTok: `total_count` của Search Products `status: ALL` trừ `total_count` của `status: DELETED`, vì `ALL` có tính sản phẩm đã xoá, `tich-hop-san/tiktok.md`). Sàn trả thành công mà không có trường tổng vì gian hàng không có sản phẩm (Lazada bỏ `total_products`) thì là 0. `null` chỉ khi BE chưa đọc được: adapter của sàn chưa có cách đếm, sàn báo lỗi (hết hạn mức gọi, sàn không trả lời) hoặc đọc quá 10 giây. BE không trả 0 thay cho lỗi, vì 0 trông như gian hàng rỗng thật; việc đếm lỗi không chặn việc nối.
- `remoteSkuCount: number | null`: số phân loại người bán có trên sàn lúc nối. Phân loại là SKU của sàn; sản phẩm không chia phân loại tính là 1. Không tính phân loại của sản phẩm đã xoá. Nghĩa cố định cho mọi sàn. `null` khi BE chưa biết: sàn không trả tổng số phân loại và BE chưa đọc hết danh sách (Lazada lúc nối luôn `null`; TikTok `null` khi tổng sản phẩm của gian hàng, kể cả sản phẩm đã xoá, vượt một trang (100)), hoặc khi `remoteProductCount` là `null`. BE không suy số phân loại từ số sản phẩm. Số phân loại đầy đủ có ở bước ghép của thiết lập (18.7.5), khi BE đọc hết danh sách.
- FE hiện hai số bằng một cụm, không rẽ nhánh theo sàn: có cả hai thì "305 sản phẩm · 812 phân loại"; `remoteSkuCount` là `null` thì "305 sản phẩm"; `remoteProductCount` là `null` thì "—" (màn nhiều gian hàng thì bỏ cả cụm). (Đổi 07/11/2026, review commerio-backend#284; đổi 11/11/2026, commerio-backend#297: tách thành hai số có nghĩa cố định, thay cho một số có nghĩa tuỳ sàn.)

`shop`, `created`, `reconnect` ở gốc response vẫn là của `shops[0]` (18.4). Gốc response không thêm ba trường này (`previousStatus`, `remoteProductCount`, `remoteSkuCount`); FE đọc từ `shops[]`.

FE chọn màn kết quả theo bảng:

| Màn Test_UI | Điều kiện | Ghi chú |
|---|---|---|
| `connected` | `created: true` | Một gian hàng mới, mở wizard thiết lập khi `shop.status = 'connecting'` |
| `already_connected` | `created: false` (khi đó `previousStatus` luôn khác null) | Hạn mới ở `shop.refreshExpiresAt`, `shop.authExpiresAt`. `previousStatus` phân biệt: `active`, `connecting` là gian hàng đang nối sẵn; `needs_reauth`, `disconnected` là nối lại (`reconnect` khác null khi gian hàng đã thiết lập) |
| `multiple_shops` | `shops.length > 1` | Kiểm trước hai dòng trên. Liệt kê từng phần tử theo hai dòng trên |
| `wrong_account` | 409 `shop_mismatch` (18.4, đã có) | Hiện `expected`, `actual` |
| `wrong_company` | 409 `company_mismatch` (mới) | Hiện `expected`, `actual` |
| `expired` | 422 `oauth_state_invalid` | |
| `denied` | URL callback có `error` | FE không gọi BE (18.4) |

**`company_mismatch`.** `state` ký hợp lệ nhưng công ty trong `state` khác công ty đang mở trong access token (người dùng đổi công ty ở tab khác giữa lúc bấm Kết nối và lúc sàn trả về). Problem body kèm `expected`, `actual`, mỗi cái là `{ id, name }`: `expected` là công ty trong `state`, `actual` là công ty trong token. BE trả 409 trước khi đổi mã lấy token, không nhận token nào, không ghi gian hàng nào. Trước đây trường hợp này trả 422 `oauth_state_invalid`; `state` sai chữ ký, quá 10 phút, khác người bấm hoặc khác sàn vẫn là 422 `oauth_state_invalid`.

**Đổi ở 18.4:** FE không còn toast rồi chuyển trang sau callback. Trang `/c/:companyId/channel/shops/oauth-callback/:platform` hiện màn kết quả theo bảng trên; từ màn đó người dùng bấm sang wizard hoặc về danh sách.

#### 18.7.5 Thiết lập: gợi ý ghép và quyết định từng SKU (commerio-backend#198; bản nháp, danh mục theo sản phẩm sàn đổi 24/11/2026)

`GET /channel/shops/:id/setup`: mỗi phần tử `suggestions` thêm:

| Trường | Kiểu | Nghĩa |
|---|---|---|
| `match` | `'sku' \| 'name' \| 'none'` | `sku`: SKU người bán trùng SKU Commerio. `name`: tên gần giống. `none`: không tìm được |
| `score` | `number \| null` | Độ giống tên, 0..1, chỉ có khi `match = 'name'`; còn lại `null` |
| `variantId` | `string \| null` | Biến thể gợi ý. `null` khi `match = 'none'` |

`sku`, `available` cũng `null` khi `match = 'none'` (không có biến thể để đọc). `title`, `platformStock` luôn có.

`title` (thêm 09/11/2026, commerio-backend#282; kiểu không đổi): sản phẩm một SKU là tên sản phẩm. Sản phẩm nhiều SKU là `<tên sản phẩm> - <giá trị thuộc tính bán hàng>` (vd "Áo thun - Trắng, M") khi sàn cho đọc thuộc tính, không thì `<tên sản phẩm> - <SKU người bán>` (SKU người bán trống thì mã SKU sàn). FE hiện nguyên chuỗi, không tách. Dòng dùng SKU người bán làm nhãn không được gợi ý theo tên; dòng có thuộc tính chỉ được gợi ý theo tên khi các giá trị thuộc tính trùng nhãn biến thể Commerio.

Thêm 09/11/2026 (commerio-backend#282; BE chỉ thêm trường):

| Trường | Kiểu | Nghĩa |
|---|---|---|
| `imageUrl` | `string \| null` | URL ảnh đầu tiên của sản phẩm trên sàn (Lazada: sản phẩm không có ảnh thì ảnh của SKU). Chỉ để hiện, FE không lưu (URL ảnh TikTok có tham số ký, có thể hết hạn) |
| `status` | `'live' \| 'review' \| 'rejected' \| 'hold' \| 'inactive'` | Trạng thái sản phẩm trên sàn đã chuẩn hoá, cùng cách adapter chuẩn hoá khi đồng bộ listing. `live` đang bán, `review` chờ sàn duyệt, `rejected` sàn từ chối, `hold` sàn khoá, `inactive` người bán tắt hoặc nháp. SKU đã xoá không có trong `suggestions` nên không có `deleted` |

Nguồn theo sàn:
- TikTok: `imageUrl` là `main_images[0].urls[0]` của `GET /product/202309/products/{product_id}` (Search Products 202502 không trả ảnh). BE đọc tối đa 50 sản phẩm mỗi lần mở thiết lập, sản phẩm nhiều SKU trước (cần nhãn biến thể), rồi sản phẩm một SKU theo thứ tự sàn trả. `null` khi: sản phẩm thứ 51 trở đi, sản phẩm `FREEZE` (Get Product không trả), sàn từ chối đọc hay lỗi tạm, sản phẩm không có ảnh. `status` từ `products[].status` của Search Products 202502 (`ACTIVATE`, `PENDING`, `FAILED`, `FREEZE`, `PLATFORM_DEACTIVATED`, `SELLER_DEACTIVATED`, `DRAFT`) kèm `skus[].status_info` (SKU `DEACTIVATED` của sản phẩm `ACTIVATE`: người bán tắt là `inactive`, sàn tắt là `hold`); bảng đổi ở `tich-hop-san/tiktok.md` mục 2.5.
- Lazada: `imageUrl` là URL khác rỗng đầu tiên của `products[].images` trong `GET /products/get` BE đang gọi (không thêm lời gọi); sản phẩm không có ảnh thì ảnh đầu của `skus[].Images` của SKU đó; không có thì `null`. `status` từ `products[].status`, `subStatus`, `rejectReason`: `Active` → `live`, `Pending QC` → `review`, có `rejectReason` mà chưa `Active` → `rejected`, `Suspended` hoặc `subStatus` có `Lock` → `hold`, còn lại (`InActive`…) → `inactive`.
- Hoàn tất bằng `decisions` (POST) không đọc ảnh; ảnh chỉ có ở `GET`.

FE: hiện `imageUrl` là ảnh nhỏ đầu dòng, `null` hay ảnh lỗi tải thì ô trống; `status` khác `live` thì hiện nhãn trạng thái để người dùng biết SKU chưa bán được.

Cách ghép:
- `sku` thắng `name`. SKU nào không trùng thì so tên sản phẩm trên sàn với tên sản phẩm kèm nhãn biến thể của Commerio bằng `similarity()` của `pg_trgm`, lấy biến thể giống nhất, chỉ nhận khi `score ≥ 0.4`. Chưa có extension `pg_trgm` trong DB: BE thêm bằng migration.
- Biến thể đã ghép listing khác của gian hàng này không được gợi ý.
- `suggestions` gồm mọi SKU người bán đọc được trên sàn, kể cả `none`. `unmatchedRemote` = số dòng `none`. **Đổi ở 18.5:** bỏ câu "`unmatchedRemote` luôn 0 (không quét cả shop thử dùng chung)"; BE đọc hết danh sách SKU của gian hàng.

**Phần tử quyết định** (đổi 24/11/2026, thay `{ externalSkuId, variantId | null, create? }`; định nghĩa một lần ở đây, nháp thiết lập và `POST /channel/shops/:id/sku-links` (18.12) dùng chung): `Decision = { externalSkuId: string, action: 'link' | 'create' | 'skip' | 'unmanaged', variantId: string | null }`.
- `link`: liên kết vào `variantId` (bắt buộc, biến thể người dùng chọn, có thể khác gợi ý). `create`: tạo SKU kho từ SKU sàn rồi liên kết (luật ở dưới). `unmanaged`: tạo listing "không quản tồn", cùng luật và cùng hiệu ứng với gian hàng đã hoạt động (`listings/match` với `variantId: null`, 18.3: người hoàn tất không phải CEO thì listing chờ CEO duyệt, CEO thì áp luôn). `skip`: không tạo listing. `variantId` là `null` với mọi `action` khác `link`.
- SKU trong bản sao SKU sàn mà nháp không có phần tử nào: lúc hoàn tất coi như `skip`. `skip` ghi rõ chỉ để FE hiện "đã bỏ qua" khác "chưa quyết".
- ~~`POST /channel/shops/:id/setup` nhận thêm `decisions: { externalSkuId: string, variantId: string | null, create?: boolean }[]`: `variantId` … `null` là bỏ qua; SKU không có trong `decisions` coi như bỏ qua.~~
- ~~Giữ `externalSkuIds` cũ tới hết đợt 2, theo luật chuyển tiếp của 18.6: BE chỉ thêm trường, body cũ FE đang gửi vẫn nhận tới khi PR FE của đợt 2 merge, rồi BE mới bỏ. Gửi cả `externalSkuIds` và `decisions`: 422 `errors.decisions`.~~
- Mỗi dòng kiểm: `externalSkuId` có trong bản sao SKU sàn của gian hàng (~~có trong `suggestions`~~); `variantId` thuộc công ty, chưa ghép listing khác của gian hàng này và không lặp trong cùng `decisions`. Sai thì 422 với `errors["decisions.<i>"]` (`<i>` là vị trí trong mảng, theo cách nối khoá của C1).

**Tạo SKU kho từ SKU sàn** (thêm 20/11/2026; Thành duyệt sản phẩm không bắt buộc ở onboarding, mục 23):
- `GET`: mỗi phần tử `suggestions` thêm `canCreate: boolean` và `cannotCreateReason`. `canCreate = true` khi SKU sàn có SKU người bán, SKU đó dài tối đa 50 ký tự, chưa là mã của biến thể nào trong công ty (kể cả biến thể lưu trữ), và người xem có quyền `catalog.product.manage`. Dòng có gợi ý theo tên (`match = 'name'`) vẫn tạo được, vì gợi ý theo tên chỉ là đoán; dòng `match = 'sku'` luôn `false` vì SKU đã có. `cannotCreateReason` có khi và chỉ khi `canCreate = false`: `no_seller_sku` (FE ghi "Sàn chưa có SKU người bán. Đặt SKU trên sàn rồi Tải lại"), `sku_too_long`, `sku_taken` (chọn liên kết thay vì tạo), `no_permission` (thiếu `catalog.product.manage`).
- Quyền: route giữ `channel.shop.connect`; có dòng `create` thì cần thêm `catalog.product.manage`, thiếu thì 403 (tạo SKU kho không đi vòng qua quyền của catalog).
- Dòng `action: 'create'` (~~`{ externalSkuId, variantId: null, create: true }`~~) là tạo SKU kho rồi ghép. ~~Body thêm `createGroupId: string`~~ Body thêm `createGroups: { externalProductId: string, groupId: string }[]`. Mỗi sản phẩm sàn có dòng `create` có đúng một phần tử: danh mục sản phẩm cho sản phẩm cha sắp tạo (sản phẩm cha bắt buộc có danh mục). Bỏ `createGroupId` (đổi 24/11/2026, Thành chốt: hàng trong một gian hàng khác nhau, một danh mục cho cả lô là sai).
- BE tạo trong cùng giao dịch hoàn tất, trước khi ghép: các dòng `create` cùng sản phẩm trên sàn (`externalProductId`) thành **một** sản phẩm cha, mỗi dòng một biến thể. Tên sản phẩm: tên trên sàn (Lazada `attributes.name`, TikTok `products[].title`); trùng tên sản phẩm đã có trong công ty thì thêm ` (<SKU người bán đầu tiên>)`. Mã cha là SKU người bán đầu tiên; trùng mã cha đã có thì thêm `-2`, `-3`. Mã SKU biến thể là SKU người bán (giữ nguyên chữ hoa thường). Sản phẩm nhiều biến thể có một trục "Phân loại"; giá trị là nhãn biến thể: TikTok `skus[].sales_attributes[].value_name` nối ", "; Lazada (không có thuộc tính bán trong `/products/get`) thì là SKU người bán; nhãn trùng trong một sản phẩm thì cũng là SKU người bán. Giá chuẩn: giá niêm yết trên sàn (`price` của SKU sàn), trống thì để trống. Giá muốn bán: tính ngược từ giá sàn theo cấu hình phí của gian hàng, `giá sàn × (1 − tổng %) − phí cố định mỗi món` (công thức thực nhận, 25 §6.2), chọn số sao cho bộ lọc giá chạy lại ra đúng giá sàn (cần thì tới 0,01 đồng; giá sàn không nằm trên bậc làm tròn thì lấy số nhỏ nhất cho giá ≥ giá sàn); gian hàng chưa có cấu hình phí thì để trống. Tạo SKU không tính là đổi giá: không phát `catalog.variant_price_changed`, không sinh giá chờ xác nhận. Ảnh: ảnh sản phẩm trên sàn, đọc lại sàn lúc hoàn tất, theo cùng luật điền trường trống khi ghép (6.4 của 25). Không tạo tồn: số đếm vào phiếu kiểm kê đầu kỳ (gian hàng đầu tiên) như mọi SKU đã ghép. Mỗi sản phẩm tạo ghi nhật ký, người làm là người hoàn tất, kèm gian hàng nguồn.
- Kiểm thêm, sai thì 422 `errors["decisions.<i>"]`: dòng `create` phải có `variantId: null`; `canCreate` của SKU sàn đó là `true`; SKU người bán chưa là mã của biến thể nào trong công ty (đã có thì người dùng chọn liên kết; SKU tạo từ gian hàng khác cũng vậy, BE không tạo trùng); hai dòng `create` không cùng SKU người bán. Lỗi 422 `errors["createGroups.<i>"]` khi: `externalProductId` lặp, hoặc không có dòng `create` nào; danh mục không thuộc công ty hoặc là danh mục chuẩn đã ẩn (danh mục chuẩn và danh mục của công ty đều được). Sản phẩm sàn có dòng `create` mà thiếu trong `createGroups`: 422 `errors.createGroups`.
- Kết quả: `matched` tính cả SKU vừa tạo; thêm `created: number` (số biến thể tạo).

**Sản phẩm sàn, category, danh mục gợi ý** (thêm 24/11/2026). Bước Liên kết SKU sàn và Danh mục sản phẩm đọc `GET /channel/shops/:id/remote-products` (18.12), gom theo `externalProductId`. Mỗi sản phẩm sàn (`RemoteProduct`) có:

| Trường | Kiểu | Nghĩa |
|---|---|---|
| `externalProductId` | `string` | Sản phẩm trên sàn của SKU này; FE gom biến thể theo trường này ở bước 3, 4 |
| `externalCategoryId` | `string \| null` | Category lá của sản phẩm trên sàn, lưu ở cột `remote_skus.external_category_id` (`19` mục 3.3). Ghi lúc upsert bản sao khi API danh sách trả category (Lazada `primary_category` của `/products/get`); sàn không trả trong danh sách (TikTok Search Products) thì ghi khi BE gọi Get Product (`category_chains`, phần tử cuối; tối đa 50 sản phẩm mỗi lần mở, như ảnh); còn lại `null` |
| `externalCategoryPath` | `string \| null` | Đường dẫn của `externalCategoryId` trong cây category của sàn đã đồng bộ (vd "Thời trang nữ > Áo > Áo thun"), cùng cách tính với `ListingRow.externalCategoryPath`; không gọi sàn; category chưa có trong cây hoặc chưa biết category: `null` |
| `suggestedGroupId` | `string \| null` | Danh mục gợi ý, tra bảng ánh xạ ở 18.5 (`platform_category_group_maps`) theo `externalCategoryId` và `pathIds` của cây đã đồng bộ. Không ánh xạ được, cây chưa có, hoặc danh mục gợi ý đã bị công ty ẩn: `null`, FE để ô trống bắt chọn |

Đọc category từ sàn lúc hoàn tất đã có sẵn (18.5: "Lazada `GetProductItem`: `primary_category` … TikTok Get Product: `category_chains`").

**Bản nháp thiết lập** (thêm 24/11/2026, Thành chốt). `PUT /channel/shops/:id/setup/draft`, quyền như `POST /setup` (`channel.shop.connect`; có dòng `create` thì thêm `catalog.product.manage`). Body `{ openingStock?, returnWindowDays?, confirm?: 'link_skus' | 'assign_groups' | 'stock_sync', draftVersion }` → `{ draft, draftVersion }`. `decisions` và `createGroups` ghi qua `POST /channel/shops/:id/sku-links` (18.12), cũng cần `channel.shop.connect` khi gian hàng `connecting`, dùng chung `draftVersion` (`setup_draft_version`) với route này.
- `draft = { decisions: Decision[], createGroups, openingStock, returnWindowDays, baseline: string[] | null, confirmed: { link_skus: string | null, assign_groups: string | null, stock_sync: string | null } }`; mỗi trạng thái xác nhận là mốc ISO hoặc `null`. `baseline`: tập `externalSkuId` của bản sao SKU sàn lúc xác nhận `link_skus` (đặt cùng mốc; ~~xoá cùng mốc~~ khi SKU sàn đổi chỉ xoá mốc, giữ `baseline` tới lần xác nhận lại `link_skus`; sửa tay dữ liệu bước 3 thì xoá cả `baseline`; đổi 03/12/2026).
- Không có `confirm`: chỉ lưu, kiểm kiểu. (`sku-links` kiểm `externalSkuId` có trong bản sao SKU sàn.)
- `confirm` (FE gửi khi bấm Tiếp): kiểm phần của bước đó theo luật của `POST`. `link_skus`: mọi dòng `decisions` hợp lệ, xét **mọi** SKU của gian hàng chứ không chỉ trang đang xem (bỏ qua cũng là quyết định; 0 SKU liên kết vẫn xác nhận được). `assign_groups`: mọi sản phẩm sàn có dòng `create` có danh mục. `stock_sync`: có `openingStock`, có `returnWindowDays` khi sàn cần. Sai thì 422 như `POST`, không đặt mốc.
- Đổi dữ liệu của một bước thì xoá mốc xác nhận của bước đó và các bước sau, dù ghi qua route này hay qua `sku-links`. `decisions` là dữ liệu của `link_skus`, `createGroups` của `assign_groups`, `openingStock` và `returnWindowDays` của `stock_sync`. Ví dụ: đã xác nhận cả ba bước rồi quay lại bước 3, đổi một dòng sang `create`. Mốc `link_skus`, `assign_groups`, `stock_sync` đều về `null`; người dùng bấm Tiếp lại từ bước 3. Chỉ đổi danh mục ở bước 4 thì `link_skus` giữ, `assign_groups` và `stock_sync` về `null`.
- Mỗi lần ghi nháp (route này hoặc `sku-links`), BE bỏ phần tử `createGroups` của sản phẩm sàn không còn dòng `create` nào, trong cùng giao dịch. Nhờ vậy luật "phần tử `createGroups` không có dòng `create`" của `POST` không bao giờ hỏng ở bước hoàn tất.
- Không có dòng `create` khi xác nhận `link_skus`: BE đặt luôn mốc `assign_groups`.
- **SKU sàn đổi so với nháp.** Nơi ghi bản sao SKU sàn (`channel.remote_skus`, 18.3; ~~ghi khi `GET /setup` đọc sàn hoặc đồng bộ SKU sàn~~ ghi khi đọc trọn hoặc đọc theo giờ sửa: bước Liên kết SKU sàn, nút Tải lại, việc nền; đổi 03/12/2026), trong cùng giao dịch: bỏ phần tử `decisions` của SKU không còn trên sàn (và phần tử `createGroups` hết dòng `create`). Khi nháp đã có `baseline` (đã xác nhận `link_skus`), so tập SKU mới với `baseline` (~~với `decisions`~~: quyết định chỉ có một phần, SKU chưa quyết không phải SKU mới); khác thì xoá mốc từ `link_skus` trở đi ~~(và `baseline`)~~, giữ `baseline` để `draft.changed` báo được SKU nào đổi; xác nhận lại `link_skus` thì ghi `baseline` mới (đổi 03/12/2026: xoá `baseline` ngay thì `changed` không bao giờ có giá trị). Chưa có `baseline` thì không xoá mốc nào. `GET /setup` trả `draft.changed: { removed: string[], added: string[] } | null` (`removed` = `baseline` − hiện tại, `added` = hiện tại − `baseline`; `null` khi chưa có `baseline` hoặc không khác) để FE báo "Sàn có {n} SKU mới, {m} SKU đã xoá; kiểm lại bước Liên kết SKU sàn". `GET /onboarding` chỉ đọc nháp đã lưu, không gọi sàn.
- `GET /channel/shops/:id/setup` trả `{ proposedCutoffAt, firstShopOfCompany, draft, draftVersion }` (`draft` chưa có thì `null`, `draftVersion` khi đó là 0; thêm `draftVersion` 24/11/2026, Thành chốt: FE cần số này cho lần ghi nháp đầu); bỏ `suggestions`, `unmatchedRemote`, `nameMatchSkipped` (sang `GET remote-products`, 18.12). ~~`GET /setup` vẫn đọc sàn và ghi bản sao SKU sàn như cũ.~~ `GET /setup` chỉ đọc DB, không gọi sàn (đổi 03/12/2026: đọc trọn shop lớn quá 15 giây FE chờ, gặp trên staging với gian hàng Lazada thật).
- Lưu ở `channel.shops.setup_draft jsonb`, `setup_draft_version int`.
- Vòng đời nháp: giữ khi gian hàng `connecting` sang `needs_reauth` rồi `resume_setup` về `connecting` (cùng gian hàng, cùng SKU). Xoá khi ngắt gian hàng (`disconnect`), kể cả ngắt rồi nối lại cùng gian hàng (người dùng đã bỏ lần thiết lập đó). Xoá khi hoàn tất thiết lập.
- Lỗi: gian hàng không ở `connecting`: 409 `invalid_transition` kèm `current` (gian hàng `needs_reauth` không sửa được nháp, phải Kết nối lại trước; `sku-links` ghi nháp cùng mã). Sai `draftVersion`: 409 `version_conflict` kèm `current: { draft, draftVersion }` (thêm `current` 24/11/2026, Thành chốt; cùng hình ở `sku-links`, 18.12), FE thay nháp đang giữ bằng bản này.

**`POST /channel/shops/:id/setup` ghi từ nháp** (đổi 24/11/2026, thay body ở 18.2, 18.6.2, 18.7.5). Body chỉ còn `{ draftVersion: number }`. BE đọc nháp đã lưu, cần đủ ba mốc `link_skus`, `assign_groups`, `stock_sync` (thiếu: 409 `setup_draft_incomplete` kèm `missing`). `draftVersion` khác `setup_draft_version`: 409 `version_conflict`. SKU sàn lấy từ bản sao `remote_skus` (18.3), không gọi sàn; chưa có bản sao: 409 `remote_skus_not_synced`, BE xếp lượt tải nền (đổi 03/12/2026). Gian hàng chưa có cấu hình phí đang áp dụng: 409 `fee_not_configured` kèm `shopId`, `target: { kind: 'shop', field: 'fee_config' }` (nằm thẳng ở thân lỗi, không bọc trong `details`). BE kiểm lại điều kiện bán của sàn (18.7.12); có mục `ok = false`: 409 `shop_not_ready_to_sell` kèm `shopId`, `checks` (chỉ các mục hỏng); sàn lỗi (`error` khác null) thì không chặn. Thứ tự kiểm: `invalid_transition` → `setup_draft_incomplete` → `version_conflict` → `remote_skus_not_synced` → luật 422 → `fee_not_configured` → `shop_not_ready_to_sell` (thêm 09/12/2026; áp cho mọi gian hàng, kể cả nối sau onboarding). Rồi chạy toàn bộ luật trên nội dung nháp (`decisions` theo phần tử quyết định ở trên, kể cả `unmanaged`; `createGroups`, `openingStock`, `returnWindowDays`), lỗi 422 như cũ với khoá trường của nháp. Không còn hai nguồn: FE không gửi lại lựa chọn. Trang `/channel/shops/:id/setup` của gian hàng thứ hai trở đi cũng đi qua nháp. Bỏ `externalSkuIds`, `decisions`, `openingStock`, `returnWindowDays`, `createGroups` khỏi body `POST` (app chưa có người dùng, không giữ body cũ).

**Xem trước tồn.** ~~Dùng `platformStock` và `available` đã có. Số "sau khi đẩy" là `available`. FE tự đếm SKU lệch (`platformStock ≠ available`) trên các dòng có `variantId`.~~ Dùng `platformStock`, `available` của `RemoteSkuRow` (18.12; `GET /setup` không còn `suggestions`). Dòng `create` có `available = null`, FE tính là 0. FE tự đếm SKU lệch (`platformStock ≠ available`) trên các dòng có quyết định `link` hoặc `create`. Gian hàng đầu tiên (`firstShopOfCompany`) chỉ kiểm kê đầu kỳ, nên cột cuối là "Giữ {platformStock} tới khi kiểm kho xong", không phải `available` (đổi 24/11/2026, FE#468).

#### 18.7.6 Mốc kéo đơn: không cho chọn (`push`: commerio-backend#264; `stocktake`: commerio-backend#198)

Wizard **không** có lựa chọn "Từ bây giờ / Từ 7 ngày trước / Từ 30 ngày trước". FE chỉ hiện `proposedCutoffAt` để người dùng xác nhận, như đã chốt ở 18.6.2. Test_UI sửa theo. Từ commerio-backend#264, `POST /setup` không nhận `orderCutoffAt` (gửi thì bỏ qua) và đặt mốc là lúc gọi; `proposedCutoffAt` và mốc theo thời điểm đếm của `stocktake` làm ở commerio-backend#198.

Lý do: mốc đúng chỉ có một, là lúc chốt tồn (lúc thiết lập với `push`, thời điểm đếm với `stocktake`). Ví dụ: kho đếm lúc 10:00 ngày 06/11. Kiện K bàn giao cho đơn vị vận chuyển ngày 03/11, nên hàng của K đã rời kho và không có trong số đếm. Nếu mốc lùi 7 ngày về 30/10, K thành "kiện bàn giao sau mốc" và theo `25-vong-doi-ly-tuong.md` mục 8.1 bị trừ tồn thêm lần nữa: tồn app thấp hơn kho thật. Đơn còn mở đặt trước mốc vẫn về nhờ lượt kéo đơn còn mở (18.2), không cần lùi mốc.

#### 18.7.7 Tiến độ thiết lập (commerio-backend#198)

`Shop` thêm `setup`:

```ts
setup: {
  steps: {
    key: 'match' | 'opening_stock' | 'open_orders' | 'allocate' | 'push_stock', // 'allocate' thêm 09/11/2026
    status: 'pending' | 'running' | 'done' | 'failed' | 'blocked',
    blockedBy: string | null,
  }[],
  unmatchedCount: number,
} | null
```

| Bước | Nghĩa | Trạng thái |
|---|---|---|
| `match` | Ghép listing lúc `POST /setup` | `pending` trước `POST /setup`, `done` sau |
| `opening_stock` | Phiếu kiểm kê đầu kỳ ghi sổ. Chỉ có khi `openingStock = 'stocktake'`; chế độ `push` không có bước này trong `steps` | `pending` khi `openingStocktake` khác null (phiếu chờ người lập, người duyệt; hoặc phiếu `rejected`, `cancelled` chờ lập lại, 18.6.11), `done` khi phiếu ghi sổ (`openingStocktake` về null) |
| `open_orders` | Lượt kéo đơn còn mở sau thiết lập (18.2, 18.6.2) | `running` khi việc nền đang chờ hoặc đang chạy, `done` khi xong (BE lưu `open_orders_pulled_at`), `failed` khi việc nền hết số lần thử. Phiếu đầu kỳ ghi sổ thì BE đặt lại `open_orders_pulled_at` và chạy lại lượt này theo mốc mới (18.6.11), nên bước quay về `running` (thêm 09/11/2026) |
| `allocate` | Phân hàng sau khi phiếu kiểm kê đầu kỳ ghi sổ (18.6.11). Chỉ có khi `openingStock = 'stocktake'`, nằm giữa `open_orders` và `push_stock` (thêm 09/11/2026, commerio-backend#198 phần 2) | `blocked` (`blockedBy: 'opening_stock'`) khi `openingStocktake` khác null; `running` khi đang chờ `fulfillment.allocation_done` có `cause` trùng phiếu; `done` khi đã nhận sự kiện đó |
| `push_stock` | Lượt đẩy tồn đầu tiên lên sàn sau thiết lập | `blocked` khi bước trước chưa xong; `running` khi việc đẩy đang chạy; `done` khi xong (listing lỗi riêng vẫn hiện ở `stockSyncError`); `failed` khi việc hết số lần thử |

- `blockedBy`: khoá của bước đang chặn (`opening_stock`, `open_orders`, `allocate`; thêm `allocate` 09/11/2026), xét theo thứ tự đó, hoặc mã issue chưa làm theo 18.7.9 (ví dụ `commerio-backend#206`). `null` khi không `blocked`.
- `unmatchedCount`: số SKU sàn chưa ghép, đếm lúc đọc từ bản sao SKU sàn (`remote_skus`, 18.12), gồm SKU người dùng chọn bỏ qua; SKU chỉ chờ duyệt "không quản tồn" tính là chưa ghép. Giảm dần khi ghép tay (commerio-backend#220 đợt 2).
- `setup = null` khi gian hàng thiết lập trước commerio-backend#198, hoặc mọi bước đã `done` quá 24 giờ.
- `pending` là chờ người làm, FE không gọi lại vì nó. `running` là việc nền đang chạy.

FE gọi lại `GET /channel/shops/:id` mỗi 3 giây khi còn bước `running`; hết bước `running` hoặc đã gọi 30 phút thì dừng. Tab trình duyệt bị ẩn thì tạm ngừng, hiện lại thì gọi ngay một lần rồi tiếp tục (như 18.6.4).

Tên khớp plan commerio-backend#198: cột `open_orders_pulled_at` (đẩy tồn chỉ chạy sau lượt kéo đơn còn mở), trường `openingStocktake` (18.6.2). Bước kiểm kê đặt là `opening_stock` cho khớp tên lựa chọn `openingStock`. Cột BE dùng để biết `push_stock` xong thuộc BE, không thuộc hợp đồng.

#### 18.7.8 Ngắt gian hàng còn đơn (PR phần 18.7 của commerio-backend#200: PR #284)

Problem body 409 `shop_has_open_orders` (18.6.1) thêm `orders: { id, code, externalOrderId }[]`: tối đa 20 đơn chưa xong, cũ nhất trước. Vẫn giữ `openOrders` (tổng số, có thể lớn hơn 20). FE liệt kê `orders`, mỗi dòng link tới chi tiết đơn, và giữ link "xem tất cả" của 18.6.1.

`hideListings` (ẩn listing trên sàn khi ngắt) để đợt 4 (commerio-backend#224). Body `POST /channel/shops/:id/disconnect` chưa nhận trường này.

#### 18.7.9 Chức năng chưa làm vì chờ issue khác (`issue`, `owner` của 501: commerio-backend#198; 501 của `stocktake` và `notices` trên kiện: commerio-backend#198)

**Có người bấm.** BE trả 501 `not_implemented`, problem body thêm `issue` (mã issue đầy đủ, ví dụ `commerio-backend#245`) và `owner` (tên người phụ trách, ví dụ `Bình`). FE bắt chung mọi 501, hiện "Chức năng này chưa làm xong: thuộc <issue> (<owner>)". Body thiếu `issue` hoặc `owner` thì FE hiện "Chức năng này chưa làm xong".

BE: `notImplemented(fn, issue)` ở BE `src/shared/errors/app-error.ts` hiện chỉ ghi issue vào `detail`. Đổi thành `notImplemented(fn, issue, owner)` và đưa `issue`, `owner` vào phần mở rộng của Problem Details. Chỗ gọi cũ (`#111`, và `UC-PF-09` là mã use case chứ không phải mã issue) sửa theo khi đụng tới. `owner` là tên thành viên nhóm, chỉ dùng trong giai đoạn phát triển; khách thuê không cần thấy, bỏ trước khi phát hành.

Ví dụ: `POST /channel/shops/:id/setup` với `openingStock: 'stocktake'` khi commerio-backend#245 chưa có cổng `createOpeningStocktake`: 501 `{ code: 'not_implemented', issue: 'commerio-backend#245', owner: 'Bình' }`, gian hàng vẫn `connecting`.

**Việc chạy ngầm, không có người bấm.** Không ném lỗi. Kiện (`Package`, `PackageSummary`, mục 19.2) thêm `notices: { code: 'not_implemented', issue: string, owner: string, message: string }[]`, mảng rỗng khi không có (R4). FE hiện mỗi phần tử thành nhãn trên kiện, tooltip là `message`.

Ví dụ: kéo đơn về khi `reserve` còn là bản tạm (commerio-backend#206, Khang). Kiện ở `backordered` kèm `{ code: 'not_implemented', issue: 'commerio-backend#206', owner: 'Khang', message: 'Chưa giữ hàng được cho kiện này' }`.

#### 18.7.10 Để sau

| Yêu cầu của Test_UI | Issue | Đợt |
|---|---|---|
| Gia hạn token cho gian hàng đang chạy; số đơn kéo được sau khi nối lại | commerio-backend#201 | 3 |
| Số SKU lệch tồn khi nối lại | commerio-backend#223 | 4 |
| Danh sách lần kéo đơn bị giữ (hiện có `pendingJobs`) | FE#145 | 3 |
| `hideListings` khi ngắt | commerio-backend#224 | 4 |
| Gửi quản trị nền tảng khi gian hàng đang thuộc công ty khác | chưa có | chưa xếp |
| So sánh gian hàng | chưa có | chưa xếp |
| Sàn mô phỏng | chưa có | chưa xếp |

#### 18.7.11 Mã lỗi mới của 18.7

| HTTP | `code` | Khi nào | FE báo |
|---|---|---|---|
| 409 | `company_mismatch` | 18.7.4. Kèm `expected`, `actual` (`{ id, name }`) | Bạn bắt đầu kết nối ở công ty `expected.name` nhưng đang mở `actual.name`. Chuyển sang `expected.name` rồi kết nối lại |
| 409 | `shop_has_open_orders` (thêm `orders`) | 18.7.8 | Như 18.6.1, kèm danh sách đơn |
| 501 | `not_implemented` | 18.7.9. Kèm `issue`, `owner` | Chức năng này chưa làm xong: thuộc <issue> (<owner>) |
| 422 | `validation_failed` với `errors.decisions`, `errors["decisions.<i>"]` | 18.7.5 | Câu theo ô |
| 409 | `remote_skus_not_synced` | 18.7.5. `POST /setup` khi chưa có bản sao SKU sàn; BE đã xếp lượt tải nền (thêm 03/12/2026) | Commerio đang tải danh sách SKU trên sàn. Mở bước này, chờ tải xong rồi bấm Hoàn tất lại; nút tới bước Liên kết SKU sàn |
| 409 | `fee_not_configured` | 18.7.5. `POST /setup` khi gian hàng chưa có cấu hình phí đang áp dụng; kèm `shopId`, `target` (thêm 09/12/2026) | Gian hàng {tên} chưa có cấu hình phí. Nút tới bước Phí sàn |
| 409 | `shop_not_ready_to_sell` | 18.7.12. Kèm `shopId`, `checks` (thêm 09/12/2026) | Gian hàng {tên} chưa đủ điều kiện bán trên sàn: {message từng mục}. Nút mở `fixUrl` và nút "Kiểm tra lại" |

#### 18.7.12 Điều kiện bán của sàn (thêm 09/12/2026)

`Shop` thêm (trả ở `GET /channel/shops/:id` và mọi chỗ trả `Shop`):

```
sellingReadiness: {
  checkedAt: string;   // ISO
  checks: { code: 'shop_not_eligible' | 'no_warehouse'; ok: boolean; message: string; fixUrl: string | null }[];
  error: { message: string } | null;
} | null
```

- Adapter sàn có `checkSellingReadiness(shop)` → `{ checks }`; mỗi sàn tự khai mục của mình, thêm sàn chỉ thêm adapter.
- TikTok: `shop_not_eligible` (Check Listing Prerequisites; `message` nối lý do của sàn) và `no_warehouse` (danh sách kho không có kho). `fixUrl` là trang Seller Center tương ứng.
- Lazada: `checks = []` (adapter chưa có mục kiểm nào).
- `null`: chưa kiểm lần nào. `error` khác null: lời gọi sàn lỗi; FE cảnh báo kèm nút "Kiểm tra lại", **không chặn**. Chỉ mục `ok = false` mới chặn hoàn tất thiết lập (18.7.5).
- Kiểm khi: nối hoặc nối lại xong (việc nền), `POST /channel/shops/:id/readiness/recheck` (quyền `channel.shop.connect`, chạy ngay, trả `Shop`), và lúc `POST /setup`. Lưu ở `channel.shops.selling_readiness` (`19`).

### 18.8 Thông số tự điền khi đẩy, ghép trục, gom biến thể (đề xuất 21/11/2026, chờ Thành duyệt)

Nguồn: Thành chốt hướng 21/11/2026 (`.claude/issues/thong-so-san-pham/README.md`). Thông số của catalog ở mục 5.5; bảng ở `19-mo-hinh-du-lieu.md` mục 3.3. Mọi luật dưới khoá theo `platform` và đi qua adapter; không route, cột hay câu chữ nào gắn tên một sàn. Phần ghi "chờ `tich-hop-san/`" lấy từ kết quả gọi thử sàn thật, chưa có thì chưa chốt.

#### 18.8.1 Ánh xạ thông số sang sàn

Ánh xạ thuộc cấu hình sản phẩm của công ty, nên đọc theo quyền `catalog.product.view` và sửa theo quyền `catalog.group.manage`, giống mẫu nhóm. Route nằm ở channel vì nội dung là mã của sàn.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/platforms/:platform/spec-mappings` | `catalog.product.view` | | `{ items: SpecMapping[] }`, mỗi thông số của công ty một dòng. `SpecMapping = { fieldId, codes: { attributeCode, attributeLabel, priority, options: { optionId, platformOptionId: string \| null, platformLabel: string \| null }[] }[], suggestions: { attributeCode, attributeLabel, options: { optionId, platformOptionId, platformLabel }[] }[] }`. `codes` (đã lưu) xếp theo `priority`. `suggestions` được **tính lúc đọc** (xem dưới), không lưu |
| PUT | `/channel/platforms/:platform/spec-mappings/:fieldId` | `catalog.group.manage` | `{ codes: { attributeCode, options: { optionId, platformOptionId \| null }[] }[] }`. Thứ tự mảng là `priority`; `[]` là bỏ ánh xạ | `SpecMapping`. Thay cả tập mã của thông số trên sàn đó. Thông số `text`/`number`/`date` không có `options`. Lỗi 422: mã trùng trong mảng, hoặc mã đã ánh xạ cho thông số khác (`errors["codes.<i>.attributeCode"]`, mỗi mã của sàn chỉ nhận từ một thông số); `platformOptionId` không có trong lựa chọn gộp của mã (`errors["codes.<i>.options.<j>"]`) |
| GET | `/channel/platforms/:platform/axis-mappings` | `catalog.product.view` | | Ánh xạ thuộc tính phân loại của công ty sang sales attribute của sàn (18.8.3 nguồn 2): `{ items: { attributeId, platformKind, codes: { attributeCode, attributeLabel, priority }[], defaultCodes: string[] }[] }`. `defaultCodes` là danh sách mặc định theo `platformKind` mà adapter khai (nguồn 3), chỉ đọc |
| PUT | `/channel/platforms/:platform/axis-mappings/:attributeId` | `catalog.group.manage` | `{ codes: { attributeCode }[] }`. Thứ tự là `priority`; `[]` là bỏ | Như dòng của GET. Mã phải là sales attribute đã gặp ở ít nhất một leaf của sàn: 422 `errors["codes.<i>.attributeCode"]` |
| GET | `/channel/platforms/:platform/attribute-catalog` | `catalog.product.view` | `search` ≥ 2 ký tự, `kind?` (`sales` / `property`) | `{ items: { code, label, kind, input, options: { id, label }[] }[] }`: attribute đã gặp trong các leaf đã lấy của sàn, gộp theo `code` (lựa chọn gộp, bỏ trùng), tối đa 50. Đọc DB, không gọi sàn. Dùng làm nguồn cho ô chọn mã khi ánh xạ. Không trả số leaf: bảng attribute leaf dùng chung mọi công ty, đếm leaf sẽ lộ công ty khác đã mở category nào |

**Hai tầng** (22/11/2026, mục 5.6; cố vấn chốt qua acn-f9):
- Thông số nền tảng có ánh xạ cấp mã nền tảng; thuộc tính nền tảng có `axis_mappings` hoặc danh sách mặc định của adapter. Cả hai chỉ đổi bằng migration.
- Công ty ánh xạ cấp mã cho thông số và thuộc tính của mình. Công ty ánh xạ được lựa chọn riêng của mình, kể cả lựa chọn riêng nằm trong thông số nền tảng.
- `GET …/spec-mappings`: mỗi dòng và mỗi phần tử `options[]` có `scope` và `editable`. `GET …/axis-mappings`: mỗi dòng có `scope` và `editable`. `editable` là việc công ty sửa được: dòng thông số nền tảng có `editable: false` ở cấp mã, nhưng lựa chọn riêng của công ty trong dòng đó có `editable: true`.
- `PUT …/spec-mappings/:fieldId` với thông số nền tảng:
  - Tập `codes` khác tập mã đang có (thêm, bớt, đổi thứ tự): 403 `platform_managed`.
  - Gửi đúng tập mã đang có: chỉ ghi ánh xạ của các lựa chọn riêng của công ty.
  - Có phần tử cho lựa chọn nền tảng mà khác ánh xạ nền tảng: 403 `platform_managed`.
- `PUT …/axis-mappings/:attributeId` với thuộc tính nền tảng: 403 `platform_managed`.
- Lúc đẩy, thông số và lựa chọn đọc ánh xạ của đúng tầng của nó. Lựa chọn công ty chưa ánh xạ: gửi nhãn khi attribute nhận giá trị tự gõ, không thì `missing`.

**Gợi ý ánh xạ** được tính lúc đọc `GET …/spec-mappings` và không ghi DB. BE so tên thông số với `label` của các attribute `property` đã có trong `platform_category_attributes` của sàn (bỏ dấu, chữ thường, bỏ khoảng trắng thừa). Mã trùng tên, chưa có trong `codes` và chưa ánh xạ cho thông số khác thì vào `suggestions`; lựa chọn được ghép theo nhãn. Người dùng bấm lưu thì gợi ý mới thành `codes`.

Không ghi gợi ý vào DB vì hai lý do. Thứ nhất, bảng attribute leaf dùng chung mọi công ty, chỉ được làm mới mỗi 7 ngày, và được ghi ngoài `withCompany` (`19-mo-hinh-du-lieu.md` mục 2), nên ghi gợi ý lúc lấy leaf sẽ sót công ty mở leaf sau. Thứ hai, gợi ý người dùng đã bỏ sẽ bị ghi lại.

Ánh xạ mặc định của thông số seed nằm trong dữ liệu của adapter (mục 5.5, cổng `seedSpecMappings`), mã lấy từ `research.md` mục 3.

#### 18.8.2 Thứ tự tự điền

Với mỗi attribute không phải `sales` của leaf, giá trị lúc đọc (`GET …/specs/:platform`) và lúc đẩy được lấy theo thứ tự dưới, dừng ở nguồn đầu tiên có giá trị:

1. **Ghi đè** của người dùng: `product_specs.attributes[code]`, áp cho mọi attribute, kể cả thương hiệu, xuất xứ (E179).
2. **Thông số catalog** qua ánh xạ: thương hiệu, xuất xứ (adapter `productFields`, như hiện nay) và `product_spec_values`. Luật chi tiết ngay dưới danh sách này.
3. **Hồ sơ công ty**: attribute `tier = 'company'` (`responsibleOrgOf`, mục 11.3).
4. **Mặc định của sàn** do adapter khai (vd thương hiệu trống thì dùng `defaultBrand` nếu adapter có).

Luật của bước 2:
- **Chọn mã.** Với mỗi thông số có giá trị, lấy mã ánh xạ có `priority` nhỏ nhất mà leaf có. Mỗi mã chỉ nhận từ một thông số; CSDL ép bằng unique `(company_id, platform, attribute_code)`, `19-mo-hinh-du-lieu.md` mục 3.3, nên không có hoà giữa hai thông số.
- **Đổi lựa chọn.** Lựa chọn đổi qua `spec_option_mappings` của đúng mã đó. Lựa chọn chưa ánh xạ, hoặc không nằm trong `options` của leaf (tập lựa chọn đổi theo leaf), thì gửi nhãn khi attribute `allowCustom`, không thì coi như trống.
- **Không gửi chữ lạ dù sàn nhận.** Lazada `singleSelect` nhận và lưu nguyên mọi chuỗi (tên tiếng Việt, `en_name`, id, chữ bất kỳ) mà không báo lỗi (Documents#214 mục 2b). Vì vậy `allowCustom` lấy theo khai báo của attribute (TikTok `is_customizable`, Lazada `enumInput` / `multiEnumInput`), không theo việc sàn có từ chối hay không.
- **Ngôn ngữ và định dạng.** Adapter gửi nhãn lựa chọn theo ngôn ngữ đã đọc attribute (Lazada `name` theo `language_code`). Định dạng nhiều lựa chọn do adapter lo: Lazada nhận chuỗi nối bằng dấu phẩy, gửi mảng JSON thì lỗi `E500`.
- **`multiselect` vào attribute chọn một:** gửi lựa chọn đứng đầu theo `spec_field_options.position`.
- **`number` vào attribute có lựa chọn:** adapter chọn lựa chọn khớp số, kể cả lựa chọn dạng khoảng (vd "10001-15000 mAh") dùng `unit` của thông số; không khớp thì để trống.
- **`date`:** adapter đổi sang định dạng của sàn. TikTok `103000` là chữ tự do và sàn không kiểm; đề xuất gửi `DD/MM/YYYY`, chưa có tài liệu sàn. Attribute ngày của Lazada chưa đo.
- **Phạm vi ánh xạ.** Ánh xạ trỏ được tới mọi attribute không phải `sales`, kể cả `tier = 'category'` (giấy phép riêng sàn). Attribute `tier = 'company'` vẫn lấy từ hồ sơ công ty.

Nguồn của các luật trên: `.claude/issues/thong-so-san-pham/research.md` P2, P3, P6, P9 và Documents#214 mục 2b.

Một hàm `resolveSpecAttributes(product, spec, leaf, adapter)` ở channel thay `specFallbacks` và phần chọn giá trị trong `pushAttributes` (`service/product-specs.ts`). Đường thương hiệu, xuất xứ đang có trở thành một trường hợp của bước 2, không dựng đường thứ hai. Thông số đọc qua cổng mới của catalog `getProductSpecs(productIds)` (mục 11.3), không đọc bảng của catalog. Dòng ánh xạ mà thông số hay lựa chọn đã bị xoá thì bỏ qua (mục 5.5, sự kiện dọn).

**Thay đổi ở route spec** (mục 18.5, ghi đè các dòng `GET`, `PUT …/specs/:platform` ở đó):
- `GET` thêm:
  - `resolved: Record<code, { value: string | string[], source: 'override' | 'catalog' | 'company' | 'default', fieldId: string | null }>`. `value` theo cùng quy ước với `attributes` (mục 18.5): attribute `select`/`multiselect` là id lựa chọn của sàn khi khớp, nhãn khi là giá trị tự gõ; `text`/`number`/`date` là chuỗi đã đổi sang định dạng gửi sàn. `resolved` có cả attribute thương hiệu, xuất xứ (mã adapter khai ở `productFields`): giá trị từ cột `brand`, `origin_country` của sản phẩm có `source: 'catalog'`, `fieldId: null`; thương hiệu trống mà adapter có `defaultBrand` thì `source: 'default'` (thêm 21/11/2026);
  - `suggestedAxisMap`, `suggestedValueMap` (18.8.3; có cả khi chưa có spec);
  - `variantCapabilities: { maxAxes, customAxisName, salesRequired: string[], combineTarget: string | null, maxValueLength: number | null, maxAxisValues: number | null, maxAxisNameLength: number | null } | null` (18.8.3; `maxAxisNameLength` thêm 24/11/2026, commerio-backend#572: số ký tự tối đa của tên thuộc tính biến thể tự đặt, Lazada 50, TikTok 20, `null` khi sàn không giới hạn; `combineTarget`, `maxValueLength`, `maxAxisValues` thêm 24/11/2026, commerio-backend#568: `combineTarget` là mã sales attribute BE đề xuất để ghép khi sản phẩm có nhiều thuộc tính biến thể hơn `maxAxes`, `null` khi leaf không có đích ghép được; FE#459 dùng cho nút "Gộp thành 1 thuộc tính biến thể"), để FE ẩn lựa chọn "Tên tự đặt" khi sàn không nhận và hiện số thuộc tính biến thể tối đa theo leaf, thay câu ghi cứng theo sàn (thêm 21/11/2026, commerio-backend#448).
- `GET` nhận `categoryId?` (thêm 21/11/2026): có thì `suggestedAxisMap`, `suggestedValueMap`, `variantCapabilities` tính theo leaf đó, không lưu gì (người dùng vừa chọn leaf ở bước 1, spec chưa lưu); không có thì theo leaf của spec đã lưu; không có leaf nào thì ba trường `null`. Leaf chưa lấy attribute thì BE lấy như `PUT` (gọi sàn ngoài giao dịch); không phải leaf dùng được: 422 `errors.categoryId`.
- `missing` tính trên `resolved`: attribute bắt buộc đã có nguồn catalog thì không thiếu. `reason` thêm `sales_required` và `axis_shape` (18.8.6).
- `ProductSpec.attributes` chỉ còn phần ghi đè. `fieldSources` giữ nguyên (`push` / `match` / `user`) và chỉ nói nguồn của từng ghi đè; nguồn đã tính của mọi ô nằm ở `resolved.source`.
- `PUT` vẫn nhận `attributes`, nhưng nay là **toàn bộ tập ghi đè**: khoá không gửi là không ghi đè, giá trị trùng giá trị của nguồn 2–4 thì không lưu. Hệ quả có chủ ý: ghi đè chỉ tồn tại khi khác catalog; người dùng đặt trùng giá trị catalog hôm nay, mai catalog đổi thì sàn đi theo catalog.
- Kiểm bắt buộc của `PUT` chạy trên `resolved` sau khi áp ghi đè, không trên riêng `attributes`.
- `axisMap` trỏ tới sales attribute của leaf; `__custom` chỉ nhận khi adapter có `customAxisName` (18.8.3), không thì 422 `errors["axisMap.<attributeId>"]`.
- Bỏ câu "attribute `tier = 'product'` bỏ qua". Thương hiệu, xuất xứ ghi đè riêng sàn được; giá trị gốc vẫn ở catalog.
- Muốn không gửi một attribute mà catalog tự điền lên riêng một sàn thì chưa có cách: MVP không có ghi đè "để trống".

Tab sàn của trang sản phẩm hiện nhãn nguồn từng ô và nút "Về giá trị Commerio" (bỏ ghi đè).

**Chiều ngược khi ghép SKU** (commerio-backend#497): khi đọc sản phẩm trên sàn, attribute nào có ánh xạ mà thông số của sản phẩm đang trống thì được điền vào `product_spec_values` qua cổng `fillProductFacts` (mở rộng, mục 11.3).
- Lựa chọn đổi ngược qua `spec_option_mappings`; không khớp thì bỏ, không tạo lựa chọn mới.
- Attribute không có ánh xạ thì ghi vào `product_specs.attributes` như hiện nay.
- Không ghi đè giá trị đã có.

Spec đang có: migration dời các khoá trong `product_specs.attributes` trùng giá trị của nguồn 2–4 ra khỏi `attributes`. Không mất dữ liệu, vì giá trị vẫn đọc được qua `resolved`.

#### 18.8.3 Ghép trục phân loại

Nguồn đo: `tich-hop-san/goi-thu-bien-the-thong-so.md` (gọi sàn thật 21/11/2026, Documents#214) mục 3. Trục phải ánh xạ theo sàn, không suy ra từ tên.

**Luật thuộc tính biến thể của sàn là năng lực của adapter**, không ghi cứng, gom ở một hàm: `variantCapabilities(leafAttributes) → { maxAxes, customAxisName: boolean, maxAxisNameLength: number | null, salesRequired: string[], addVariant: boolean }`; danh sách mã chuẩn theo kind để riêng, tĩnh: `standardSalesAttributes`.
- `maxAxes`: TikTok 3, Lazada 2, cả hai là hằng số (~~Lazada bằng số sale prop của leaf (leaf áo thun 7930: 2)~~; sửa 24/11/2026, commerio-backend#572: leaf 10100415 có 3 sale prop vẫn bị từ chối thuộc tính biến thể thứ ba, `VARIATION_SIZE_LIMIT` "The Size Limit is: 2", request_id `0babf4c817955174720854441`; tài liệu Lazada "Custom sales attributes", https://open.lazada.com/apps/doc/doc?docId=120259, sửa 19/07/2024, truy cập 24/11/2026, cũng ghi tối đa 2). Tài liệu đó cho `Variation3`, `Variation4` ở "rất ít" category nhưng không API nào cho biết category nào: Commerio cố ý không hỗ trợ. Sản phẩm trong app có tối đa 2 thuộc tính biến thể nên không vượt `maxAxes` của hai sàn hiện có. Leaf có ít sale prop hơn số thuộc tính biến thể của sản phẩm thì thuộc tính biến thể còn lại lên sàn bằng tên tự đặt (`customAxisName`). **Thuộc tính biến thể ghép** (commerio-backend#568) giữ làm luật chung cho sàn hoặc leaf có `maxAxes` nhỏ hơn số thuộc tính biến thể của sản phẩm, hoặc khi người bán tự chọn ghép. ~~Leaf có ít sale prop hơn số trục của sản phẩm (Lazada có leaf chỉ một sale prop) thì đẩy bằng thuộc tính biến thể ghép, hoặc đổi leaf.~~ ~~leaf có ít sale prop hơn số trục của sản phẩm thì chưa đẩy được lên leaf đó.~~

**Thuộc tính biến thể ghép** (commerio-backend#568, 24/11/2026). Nhiều trục của sản phẩm trỏ cùng một mã trong `axisMap` thì lúc đẩy gộp thành **một** thuộc tính biến thể của sàn. Catalog không đổi: sản phẩm vẫn giữ trục, SKU, mã SKU, ảnh phân loại như cũ; gian hàng khác (spec của sàn khác) vẫn đẩy đủ trục.
- Giá trị: nhãn giá trị các trục ghép theo thứ tự trục của sản phẩm (`position`), nối bằng `" - "`, ví dụ "Đỏ - S". Trùng nhãn một lựa chọn của đích (bỏ dấu, chữ thường) thì gửi lựa chọn đó; không thì gửi chữ.
- Đích ghép được: sales attribute nhận chữ: `allowCustom = true` và `input` là `select`, `multiselect` hoặc `text` (Lazada `enumInput`, `multiEnumInput`, `text`). Attribute kiểu `number`, `date` không ghép được dù `allowCustom` (Lazada numeric: leaf 14972 Gia cầm tươi chỉ có sale prop `weight` numeric, nên `combineTarget = null`; ghép chữ "Đỏ - S" vào ô số sàn sẽ từ chối). Nguồn: tài liệu Lazada "Get category attributes", https://open.lazada.com/apps/doc/doc?nodeId=30717&docId=120946, truy cập 24/11/2026)~~, hoặc `__custom` khi adapter có `customAxisName` (TikTok)~~. Đích `singleSelect`, `multiSelect` thì không.
- `combineTarget`: hàm chung trên attribute của leaf, không gắn tên sàn: sale prop bắt buộc ghép được trước, rồi sale prop ghép được đầu tiên; không có thì `null` (~~không có thì `__custom` nếu `customAxisName`~~; đổi 24/11/2026, Thành chốt).
- `__custom` không bao giờ là đích ghép, `combineTarget` không bao giờ trả `__custom`: trên TikTok mỗi trục `__custom` là một thuộc tính bán hàng riêng do người bán đặt tên, gộp chúng lại là đổi cấu trúc sản phẩm đang bán.
- Giới hạn theo adapter: `maxValueLength` (Lazada 20 ký tự, TikTok 50), `maxAxisValues` (Lazada 50 giá trị mỗi trục, TikTok `null`). Nguồn: Lazada "Custom sales attributes" (https://open.lazada.com/apps/doc/doc?nodeId=30712&docId=120259, `VARIATION_OPTION_LENGTH_LIMIT`, `OPTIONS_SIZE_LIMIT`, truy cập 24/11/2026); TikTok OAS Create Product `skus.sales_attributes.value_name` ≤ 50 ký tự. Vượt thì `missing[].reason` `axis_value_too_long`, `axis_too_many_values`, chặn đẩy (18.8.6, 18.10).
- Số trục so với `maxAxes` đếm theo **đích khác nhau** trong `axisMap`, không theo số trục của sản phẩm; mỗi trục `__custom` tính là một đích riêng.
- Ảnh: thuộc tính gắn ảnh (17.2) nằm trong nhóm ghép thì thuộc tính biến thể ghép là thuộc tính gắn ảnh; mỗi giá trị ghép mang ảnh của giá trị thuộc tính gắn ảnh ("Đỏ - S", "Đỏ - M" cùng ảnh Đỏ). Lazada chỉ nhận ảnh trên thuộc tính biến thể thứ nhất (`Variation1`; thiếu thì `VARIATION_IMAGE_MUST_SET_VARIATION1`, request_id `2140fd6c17955176904316832`): adapter tự đưa thuộc tính gắn ảnh lên thứ nhất khi gửi, thứ tự trong sản phẩm không đổi. Lazada không nhận ảnh khi thuộc tính biến thể là sale prop `size` chuẩn (`VARIATION_CATEGORY_SIZE_IMAGE`, request_id `212e3a4217955177206397292`): đích ghép là `size` thì không gửi ảnh.
- Đọc ngược từ sàn (ghép SKU) vẫn theo `seller_sku` (18.8.4), không tách giá trị ghép.
- `customAxisName`: cả hai sàn nhận tên thuộc tính biến thể tự đặt. TikTok sinh id mới cho tên đó. Lazada nhận khi khai báo bằng khoá chữ thường `variation.variationN { name, customize: true, options }` (tài liệu "Custom sales attributes", docId 120259; đo 24/11/2026, commerio-backend#572: leaf 9145 tạo được thuộc tính biến thể "Phần", request_id `21412a8b17955171484212824`). Sale prop chuẩn gửi `customize: false`, kể cả giá trị ngoài danh sách lựa chọn ("Đỏ - S", "Tím than" đều nhận). Gửi `customize: true` cho sale prop chuẩn thì sàn biến nó thành thuộc tính biến thể tự đặt tên "color_family" (request_id `d742e42a17955176689262638`). ~~Lazada chỉ nhận sale prop leaf khai (`is_sale_prop = 1`), tên tự đặt bị từ chối `BIZ_CHECK_SALEPROP_ATTRIBUTE_INVALID`.~~ Lỗi đó do adapter cũ gửi khoá viết hoa `Variation`, `Variation1`. **Suy luận** (Lazada không ghi): khi không thấy khai báo chữ thường, sàn dựng thuộc tính biến thể từ khoá `saleProp` của SKU, nên sale prop chuẩn vẫn qua còn tên tự đặt bị từ chối. Dấu hiệu: sàn tự đưa thuộc tính gắn ảnh lên thứ nhất (request_id `2101563f17955176929774850`) và báo mã lỗi khác khi quá 2 thuộc tính biến thể (`BIZ_CHECK_TOTAL_SALE_PROP_MAX_ITEMS`, request_id `21016cce17955174738444453`).
- `maxAxisNameLength`: số ký tự (code point) tối đa của tên thuộc tính biến thể tự đặt. Lazada 50: đo 24/11/2026, tên 51 ký tự bị từ chối "The Length Limit is: 50" (request_id `2140eb3617955178893987671`), tên 50 ký tự tiếng Việt (134 byte) được nhận (request_id `2140fd0517955178901147725`); tài liệu docId 120259 ghi 15 là cũ. TikTok 20: OAS Create Product 202309 `sales_attributes[].name` "Max length: 20 characters". Tên dài hơn thì `missing` lý do `axis_name_too_long`, chỉ xét thuộc tính biến thể `__custom`.
- `salesRequired`: sale prop bắt buộc của leaf (Lazada `is_mandatory = 1`, 3/97 leaf quét được; TikTok không có). Thiếu thì `missing` lý do `sales_required`.

**Nguồn của `axisMap[attributeId]`**, theo thứ tự, dừng ở nguồn đầu tiên có mã mà leaf có trong sales attribute:
1. Ghi đè của sản phẩm: `product_specs.axis_map` người dùng chọn ở bước Variants.
2. Ánh xạ trục của công ty: bảng `channel.axis_mappings` (`19` mục 3.3; cùng hình dạng với `spec_field_mappings`: `(attribute_id, platform, attribute_code, priority)`), cho thuộc tính tự tạo như "Dung lượng pin" → Lazada `powerbank_capacity`.
3. Mặc định theo `attributes.platform_kind`: adapter khai `standardSalesAttributes: Record<PlatformKind, string[]>` (`PlatformKind` = `color`, `size`, `volume`, `flavor`; danh sách theo thứ tự ưu tiên vì sale prop đổi theo leaf, `.claude/issues/thong-so-san-pham/research.md` P4): Lazada `color` → `color_family`, `size` → `size`, `volume` → `volume`, `flavor` → `flavor`; TikTok `color` → `100000`, `size` → `100007`, `100001` (chăn ga), `volume` → `100089` "Thông số", `flavor` → `100092`. TikTok `100000`, `100007` đã đo khi tạo sản phẩm thật (Documents#214 mục 1.1); mã còn lại theo research, **chưa đo khi tạo sản phẩm**: adapter test trên shop thử trong DoD của commerio-backend#295.

   **Đổi 22/11/2026 (23 kind, `21` mục 5.7):** `PlatformKind` là 23 kind của catalog. Mặc định theo thứ tự ưu tiên (lấy mã đầu tiên leaf có và chưa trục nào dùng; không có thì TikTok `__custom`, Lazada `axis_unmapped`). Nguồn: phản hồi thật của Lazada `GetCategoryAttributes` (`attribute_type = sku`, `is_sale_prop = 1`) và TikTok Get Category Attributes 202309 (`type = SALES_PROPERTY`) trên shop thử, đọc ngày 21/11/2026, gồm khoảng 100 leaf (`.claude/issues/luong-san-pham/anh-xa-bien-the-san.md`, cache `channel.platform_category_attributes` trên staging). Mã sale prop là dữ liệu của sàn, tài liệu chính thức không liệt kê; trống là leaf đã đo không có sale prop cùng nghĩa.

   | Kind | Lazada | TikTok |
   |---|---|---|
   | `color` | `color_family` | `100000` |
   | `size` | `size`, `clothing_size`, `Toy_Size`, `basic_size` | `100007`, `100001` |
   | `shoe_size`, `bra_size` | `size` | `100007` |
   | `age` | | `100103` |
   | `ring_size` | `ring_size` | `100070`, `100007` |
   | `storage` | `storage_capacity_new`, `Storage_Size` | `100027`, `100090` |
   | `version` | `Variation` | |
   | `screen_size` | `display_size_tv`, `smartwear_size` | |
   | `connector` | `cable_connection`, `wear_acc_connectivity` | |
   | `length` | `cable_length`, `Length_(m)`, `curtain_length` | |
   | `battery_capacity` | `powerbank_capacity` | |
   | `voltage` | `input_voltage` | |
   | `power` | `power_consumption` | |
   | `volume` | `volume`, `capacity` | `100089`, `100042` |
   | `weight` | `pet_food_size`, `weight` | `100089` |
   | `flavor` | `flavor`, `pets_flavor` | `100092`, `100081` |
   | `scent` | `scent`, `fragrance_family`, `Baby_scent` | `100009` |
   | `pack` | `Units_(per_Bundle)`, `units_hb`, `units`, `diaper_pack_size`, `number_of_pieces` | `100089` |
   | `diaper_size` | `size_diaper`, `size` | `100007` |
   | `bed_size` | `bedding_size_2`, `mattress_size`, `size` | `100001`, `100007` |
   | `style` | | |
   | `compatible_model` | `compatibility_by_model` | |

   TikTok `100089` "Thông số" dùng chung cho `volume`, `weight`, `pack`: sản phẩm hai trục cùng rơi vào mã này thì trục sau lấy mã kế trong danh sách hoặc `__custom`. Thêm kind hoặc mã: sửa hằng của adapter, không cần migration.
4. Không có mã nào: `customAxisName` thì `__custom` (gửi tên trục của công ty); không thì `missing` lý do `axis_unmapped`, chặn đẩy trước khi gọi sàn (Lazada mỗi lần chỉ báo một lỗi).

`valueMap`: chỉ có nghĩa khi sales attribute có lựa chọn sẵn (Lazada có hàng trăm, TikTok `values: []`); ghép theo nhãn (bỏ dấu, chữ thường), không khớp thì gửi chữ của công ty (Lazada enumInput nhận chữ ngoài lựa chọn; TikTok `value_name`). BE dựng `axisMap`, `valueMap` khi tạo spec (lần lưu đầu ở trang đẩy và `spec-from-match`); `GET …/specs/:platform` trả thêm `suggestedAxisMap`, `suggestedValueMap` khi chưa có spec; bỏ việc FE tự đoán (`specDraft.ts defaultAxisMap`). Sửa gốc lỗi "Tên tự đặt" (`spec-from-match.ts:126` ghi `__custom` cho mọi trục).

**Chiều ngược khi ghép SKU** (`spec-from-match`): TikTok trả id trục do sàn sinh cho trục tự đặt (không có trong Get Attributes), nên ghép trục sàn với trục của sản phẩm theo ánh xạ (mã có sẵn, nguồn 1–3) trước, rồi theo tên trục; Lazada ghép theo `name` của sale prop. Sản phẩm sinh từ SKU sàn (commerio-backend#500) có trục "Phân loại" tự đặt: giữ `__custom` (trên Lazada thành `axis_unmapped` tới khi người dùng chọn sale prop).

#### 18.8.4 Gom biến thể (commerio-backend#295)

Theo `25-vong-doi-ly-tuong.md` mục 5.4: một sản phẩm cha là **một sản phẩm trên sàn** mỗi gian hàng, mỗi SKU là một phân loại. Hiện mỗi SKU là một sản phẩm sàn (`channel/CLAUDE.md` mục Đẩy; staging: `AO-0001-DEN` → `1738600497425450513`, `AO-0002-TRANG` → `1738602030059587089`). Đo trên cả hai sàn (Documents#214 mục 3.1): một sản phẩm sàn chứa nhiều SKU, mỗi SKU một `sku_id` do sàn sinh; sửa giá, tồn theo `sku_id` chỉ đổi đúng SKU đó, nên đường đẩy giá, tồn theo từng SKU hiện có giữ nguyên.

Hướng chung cho mọi sàn:
- **Lần đẩy đầu** của một cha lên một gian hàng: một lời gọi tạo sản phẩm mang mọi SKU đã chọn làm phân loại; trục theo `axisMap` (18.8.3; nhiều trục cùng đích thì ghép), giá trị khớp lựa chọn theo nhãn (`valueMap` chỉ dùng để gợi ý và kiểm lúc lưu; trục ghép không có `valueMap`; sửa 24/11/2026, commerio-backend#568: đẩy không đọc `valueMap`, ~~giá trị theo `valueMap`~~), ảnh theo **một** trục (thuộc tính gắn ảnh, mục 17.2; cả hai sàn chỉ nhận ảnh trên một trục). Adapter chuyển: TikTok `sku_img` theo giá trị, bắt đủ ảnh cho mọi giá trị nếu đã gắn (thiếu thì không gửi ảnh trục, sàn vẫn nhận); Lazada `hasImage` ở trục, nhân ảnh của giá trị ra `Sku.Images` từng SKU cùng giá trị.
- **Định danh**: sàn trả danh sách SKU kèm `seller_sku`; adapter trả `{ externalProductId, skus: { sellerSku, externalSkuId }[] }`, app ghép theo `seller_sku`, **không theo vị trí** (Lazada đổi thứ tự `sku_list`). Mọi listing của lần đẩy ghi cùng `external_product_id` (câu chốt Q1: cùng `shop_product_id`).
- `NewProduct` của adapter đổi thành một sản phẩm nhiều SKU: `{ title, description, categoryId, attributes, images, salesAttributes: { code \| null, name, values: { optionId \| null, label, imageUrl? }[] }[], skus: { sellerSku, price, quantity, values: string[], weightG, dims }[] }`. Tiêu đề là tên sản phẩm cha (bỏ `productName - attributesLabel`).
- Kiểm trước khi gọi sàn (`missing`, mục 18.5): mọi SKU cùng bộ trục; số đích khác nhau trong `axisMap` ≤ `maxAxes`; giá trị trục ghép trong `maxValueLength`, số giá trị trong `maxAxisValues` (commerio-backend#568; ~~số trục ≤ `maxAxes`~~); `salesRequired` đủ; ảnh trục đủ nếu gắn. Nhiều SKU thì phải có trục (TikTok `12052241`).
- Kết quả theo từng SKU: sàn nhận một phần thì listing SKU đó `push_failed`, SKU khác theo kết quả của nó; khoá idempotency theo lần đẩy của cha.
- **SKU bị chặn ở lần đẩy đầu** (thiếu trường riêng, dưới giá thấp nhất; `25-vong-doi-ly-tuong.md` mục 6.3): adapter có `addVariant` thì bỏ phân loại đó, đẩy các SKU còn lại, SKU kia đẩy sau; adapter không có `addVariant` thì chặn cả cha trên gian hàng đó tới khi mọi SKU chọn đều đẩy được, vì SKU bị bỏ không thêm lại được.
- **SKU đẩy sau** khi cha đã có sản phẩm trên gian hàng: thêm phân loại vào sản phẩm sẵn có, id SKU cũ giữ nguyên. Đo ở `tich-hop-san/goi-thu-bien-the-thong-so.md` mục 2c (21/11/2026): cả hai sàn làm được, nên `variantCapabilities().addVariant = true` cho Lazada và TikTok; `variant_add_unsupported` chỉ còn cho sàn sau này khai không hỗ trợ. Adapter `addVariants(token, externalProductId, skus)`:
  - TikTok: `POST /product/202509/products/{id}/partial_edit` chỉ `skus`, gửi lại **mọi** SKU cũ (`id`, `seller_sku`, giá, tồn theo kho đọc từ Get Product, `sales_attributes [{id, value_id}]`, `sku_img` trên trục ảnh) cộng SKU mới (`value_name`). SKU thiếu trong mảng bị sàn xoá. Giá trị mới trên trục ảnh bắt buộc `sku_img` (`12052522`). Mọi lần đổi SKU về duyệt lại (`AUDITING`), trong lúc duyệt Get Product trả bản cũ: listing SKU mới `under_review` tới khi đồng bộ thấy SKU đó live.
  - Lazada: UpdateProduct không thêm được (`4216` "skuId is a mandatory field"). Gọi `POST /product/create` với `Product.AssociatedSku` = **`sku_id` số** của một SKU sẵn có trong item, `Skus` chỉ SKU mới (kèm `Images` nếu item dùng ảnh theo SKU, `FC_IC_SKU_IMAGE_001`), và khai báo thuộc tính biến thể bằng khoá chữ thường `variation.variationN { name, customize, options }` chỉ với giá trị mới (thêm 24/11/2026, commerio-backend#572: không khai báo thì item có thuộc tính biến thể tự đặt bị từ chối `BIZ_CHECK_SALEPROP_ATTRIBUTE_INVALID` "Phần is not found in the variation label", request_id `d742e42a17955177348851472`; có khai báo thì được nhận, request_id `21012a9617955177478925660`). **Bẫy**: truyền `item_id` vào `AssociatedSku` thì sàn không báo lỗi mà tạo item mới; adapter chỉ nhận `sku_id` và kiểm `item_id` trả về đúng item gốc, khác thì xoá item lạ và báo `rejected`. Không duyệt lại.
- **Gỡ SKU** (gỡ listing, lưu trữ SKU) khi sản phẩm sàn còn SKU khác đang bán: `removeVariants(token, externalProductId, externalSkuIds)`. TikTok gửi lại `skus` không có SKU đó (cùng partial_edit, có duyệt lại); Lazada `POST /product/remove` với `sku_id_list` `SkuId_<item_id>_<sku_id>` (UpdateProduct bỏ SKU không xoá). SKU cuối cùng thì tắt cả sản phẩm như `delist` hiện nay.
- **Ẩn một SKU** của sản phẩm nhiều SKU (tạm ngừng, sàn đổi ngoài app): không tắt cả sản phẩm. Đi qua `capabilities.hideBy`: `zero_stock` (TikTok) đặt tồn 0 cho SKU đó; `deactivate` (Lazada) tắt riêng SKU. Tắt cả sản phẩm chỉ khi mọi SKU đều ẩn (như `togglesByProduct` hiện nay).
- **Dữ liệu đang có** (mỗi SKU một sản phẩm sàn; cả sản phẩm người bán đăng trên sàn từ trước rồi ghép SKU): không tự gom. `GET /channel/products/:productId/listings` thêm `separateProducts: { shopId, platform, productCount }[]`: mỗi gian hàng mà các listing chưa gỡ của sản phẩm nằm ở hơn một sản phẩm sàn (`productCount` = số `external_product_id` khác nhau, chỉ khi > 1). FE hiện "N SKU đang là N sản phẩm riêng trên {sàn}" kèm nút "Gom thành một sản phẩm".
- `POST /channel/shops/:shopId/products/:productId/regroup` (body `{}`, quyền `channel.listing.manage` rồi chỉ CEO vì gỡ sản phẩm người bán đã đăng, như `take-over-content`): kiểm theo thứ tự 404 gian hàng, sản phẩm → 409 `shop_not_active`, `shop_not_connected` → 409 `nothing_to_regroup` (`productCount` ≤ 1) → 409 `invalid_transition` kèm `current` khi có listing của sản phẩm trên gian hàng đang `pushing`, có `outsideChange` hay ghép chờ duyệt → 409 `push_blocked` kèm `rows: { variantId, code }[]` (mã chặn của `pushBlock` và `missing` của spec, như đẩy). Hợp lệ: xếp `channel.product_regroup` cùng giao dịch, trả 202 `{ queued: true }`. Việc nền: tạo **một** sản phẩm nhiều phân loại cho mọi SKU đang có listing chưa gỡ (đường tạo của lần đẩy đầu, bỏ bước chống trùng SellerSku vì sản phẩm lẻ vẫn mang các SKU đó; Lazada nhận seller sku trùng giữa hai item, đo ở mục 2c ca L2g), rồi gỡ các sản phẩm lẻ (TikTok Delete Products, Lazada RemoveProduct). Tạo trước, gỡ sau để người mua không gặp lúc hết hàng. Listing cũ `delisted` (lý do "Gom thành một sản phẩm"), listing mới `replaces_listing_id` trỏ listing cũ, `content_source = 'app'`, `shop_product_id` của dòng `shop_products` `origin = 'app'` mới. Tạo lỗi thì không gỡ gì, listing cũ giữ nguyên, lỗi ghi lên `shop_products` mới (`status = failed`); gỡ sản phẩm lẻ lỗi thì phía app vẫn ghi listing cũ `delisted`, lượt sau thử gỡ lại, Cần xử lý tới khi sàn xác nhận đã xoá.

#### 18.8.5 Gợi ý category khi tên ngắn

Đo (Documents#214 mục 1.3, 2.3): TikTok Recommend nhận `product_title` 25–255 **ký tự** (đếm ký tự, không đếm byte), `description`, `images`; thứ tự tín hiệu tên > mô tả > ảnh; mô tả giúp khi tên chung chung nhưng **không gỡ được luật 25 ký tự**. Lazada nhận `product_name` (không giới hạn) và `image_url` bắt buộc khác rỗng, ảnh không ảnh hưởng kết quả, không nhận mô tả.

- Adapter `suggestCategories(token, { name, description, imageUrl })`; adapter gửi phần sàn nhận (TikTok thêm `description`). Luật đầu vào khai ở `suggestionRules` như hiện nay.
- Tên ngắn hơn `minNameLength`: **không tự ghép tên** (tên ghép không phải tên thật, gợi ý dễ lệch); route trả `items: []` kèm `suggestError: { code: 'product_name_too_short', min }` thay vì 422, và vẫn trả `group`, `recent` (mục 18.5). Màn category dựa vào category cùng nhóm hàng đã dùng và tìm cây; có link "Sửa tên sản phẩm".

#### 18.8.6 Mã lỗi mới

| HTTP | `code` | Khi nào |
|---|---|---|
| 409 | `code_taken` | Mã thông số trùng (mục 5.5). `in_use`, `name_taken` dùng lại mã ở mục 5.3 |
| 409 | `variant_add_unsupported` | Đẩy thêm SKU vào sản phẩm sàn sẵn có mà adapter khai không hỗ trợ (18.8.4; Lazada, TikTok đều hỗ trợ, đo 21/11/2026) |
| 409 | `nothing_to_regroup` | Gom lại khi các listing của sản phẩm trên gian hàng chỉ nằm ở một sản phẩm sàn (18.8.4) |
| 409 | `push_blocked` | Gom lại khi có SKU bị chặn đẩy; `rows: { variantId, code }[]` (18.8.4) |
| — | `missing[].reason` thêm `sales_required` (sale prop bắt buộc của leaf chưa có thuộc tính biến thể nào ánh xạ tới), `axis_limit` (số thuộc tính biến thể vượt `maxAxes` của leaf; tách khỏi `axis_shape` 24/11/2026, commerio-backend#564, 18.10), `axis_shape` (các SKU khác bộ thuộc tính biến thể, nhiều SKU mà không có thuộc tính biến thể), `axis_value_too_long` (giá trị của thuộc tính biến thể ghép dài hơn `maxValueLength`; `label` "Giá trị “{giá trị}” dài {n} ký tự, {sàn} nhận tối đa {maxValueLength}"), `axis_too_many_values` (thuộc tính biến thể ghép có {n} giá trị, {sàn} nhận tối đa {maxAxisValues}) (hai mã trên thêm 24/11/2026, commerio-backend#568), `axis_name_too_long` (tên thuộc tính biến thể tự đặt dài hơn `maxAxisNameLength`; `label` "Tên thuộc tính biến thể “{tên}” dài {n} ký tự, {sàn} nhận tối đa {max}", `target` trỏ tới thuộc tính biến thể trong catalog; thêm 24/11/2026, commerio-backend#572) | 18.8.3, 18.8.4; `GET …/specs/:platform` và `specStatus` của listing |
| 422 | `validation_failed` với `errors["specs.<i>"]`, `errors.axisAttributeIds`, `errors["fields.<i>.fieldId"]`, `errors["options.<i>"]`, `errors.unit`, `errors["codes.<i>.attributeCode"]`, `errors["codes.<i>.options.<j>"]`, `errors["axisMap.<attributeId>"]` | Mục 5.5, 18.8.1, 18.8.2 |

### 18.9 Đăng sản phẩm và liên kết SKU ngoài thiết lập (đề xuất 22/11/2026, `29-luong-san-pham.md` bước 4, 5; FE acn-72, BE acn-f9)

**R1. Tính thử giá.** `POST /channel/products/:productId/price-quote`, quyền `listing.manage` (không cần quyền xem finance: BE chỉ trả số đã tính). Dùng ở bước xem trước khi đăng: sửa giá niêm yết thì thấy thực nhận ngay (`25-vong-doi-ly-tuong.md` mục 6.2).
- Body `{ items: [{ shopId, variantId, listPrice? }] }`, tối đa 200 dòng. Thiếu `listPrice` thì BE tính giá niêm yết từ giá muốn bán theo `25` mục 6.2, đúng giá lần đăng sẽ dùng. `variantId` không thuộc `:productId`: 422 `errors["items.N.variantId"]`; gian hàng không thuộc công ty: 404.
- Trả mỗi dòng `{ shopId, variantId, listPrice, netReceived, belowFloor, feeWarning, feeConfigId, blocked: { code } | null, marginPct? }`, cùng nghĩa với `ListingRow` (18.6.7). Phí và thuế % FE tự tính: `(listPrice − netReceived) / listPrice`. **Không trả giá thấp nhất** (suy ra được giá vốn, mà route chỉ cần `listing.manage`; `GET` listings cũng không trả). Người gọi thiếu `inventory.cost.view` (vai trò tuỳ biến có `listing.manage` mà không xem giá vốn) nhận `belowFloor: null` và `marginPct: null`, theo luật R4 như `cogs`, `profit` (sửa 21/11/2026): route nhận giá tuỳ ý, nên cờ `belowFloor` trả cho mọi giá gõ thử cho phép dò ra giá thấp nhất rồi suy ra giá vốn (lỗi lộ giá vốn từng là việc ưu tiên, #242). Một request không được có hai dòng cùng (`shopId`, `variantId`): 422 `errors["items.N.variantId"]`. `belowFloor: null` thì FE không hiện cảnh báo giá thấp; BE vẫn chặn đăng dưới giá thấp nhất (`below_floor` khi đăng), câu lỗi không nêu con số. Chưa có từng khoản phí (`breakdown`): `price-filter` hiện chỉ tính tổng; màn cần từng khoản thì thêm sau. `blocked.code`: `price_missing`, `fee_config_invalid` (có sẵn), `fee_not_configured` (mới: gian hàng chưa có cấu hình phí, ba trường số `null`).
- Không ghi gì; chỉ dùng cho giá người bán gõ thử, số mặc định đã có ở `GET` listings (`ListingRow`, 18.6.7). FE gọi lại khi người bán sửa (debounce).
- `POST /channel/shops/:id/listings/push` thêm `listPrices?: { [variantId]: number }`. Giá người bán gõ là **giá ghi đè tay** (`25` mục 6.2 bước 6, cột `listings.manual_price`): BE kiểm lại giá thấp nhất (`below_floor`, 422 theo dòng) như `PUT .../listings/:listingId/price` (18.6.7): giá ghi đè áp ngay khi đăng, **không** thành giá chờ xác nhận (`pendingPrice`), không cần người duyệt. Sau khi đăng, lần tính lại giá theo phí **không** tự đổi giá này cho tới khi người bán bỏ ghi đè; màn hình phải nói rõ điều đó.

**R2. Liên kết SKU ngoài thiết lập gian hàng** (lấy lại logic `GET /channel/shops/:id/setup`, 18.7.5). **Thay bằng 18.12 từ 24/11/2026** (commerio-backend#565): danh sách phân trang theo sản phẩm sàn, một lệnh `sku-links` cho liên kết và tạo hàng loạt, dùng chung với thiết lập. Ba gạch dưới giữ để tra lịch sử.
- ~~`GET /channel/shops/:id/remote-skus` thêm mỗi dòng `suggestion: { variantId, sku, productName, match: 'sku' | 'name', score } | null`, `canCreate`, `cannotCreateReason`, tính cho trang đang trả về bằng chung hàm gợi ý của `/setup`. Gợi ý `match: 'name'` chỉ là gợi ý, FE không tự chọn sẵn. Liên kết hàng loạt chỉ gom sẵn các cặp `match: 'sku'`.~~
- ~~`POST /channel/shops/:id/listings/match-bulk` `{ pairs: { externalSkuId, variantId }[] }` (≤ 100). Mỗi cặp một giao dịch riêng, thành công được một phần: HTTP 200 kể cả khi có cặp lỗi, trả theo từng cặp `matched` | `pending` (chờ CEO duyệt, như 202 của `listings/match`) | `{ code }` (mã lỗi của `listings/match`). Hai cặp trùng `externalSkuId` trong cùng request: 422 `errors["pairs.N.externalSkuId"]`, không ghi cặp nào.~~
- ~~`POST /channel/shops/:id/remote-skus/:externalSkuId/create-variant` `{ groupId }`: tạo SKU kho từ SKU sàn rồi liên kết, cùng luật dòng `create: true` của `POST /setup` (SKU người bán làm mã; SKU sàn không có SKU người bán thì 422; trùng SKU kho đã có thì liên kết vào SKU đó, `25` mục 6.1).~~

**R3. Tồn sẽ đẩy ở bước xem trước khi đăng** (Thành chốt 21/11/2026, câu 4 bản phác `dang-sp-lien-ket.html`; `25-vong-doi-ly-tuong.md` mục 6.3 "tồn sẽ đẩy"). `ListingRow` (18.6.7) của `GET /channel/products/:productId/listings` và `GET /channel/shops/:id/listings` thêm:
- `stockToPush: number | null`: số tồn lần đẩy tồn tới sẽ gửi cho SKU này ở gian hàng này, tính bằng đúng hàm đẩy tồn (`25` mục 6.4), không gọi sàn. `null` khi chưa đẩy được tồn.
- `stockHeldReason: 'shop_waiting_opening' | 'not_counted' | null`: cùng nghĩa, cùng thứ tự xét với `listings/match-preview` (18.3). Khác `null` thì `stockToPush` là `null`.
- FE hiện cột "Tồn sẽ đẩy"; `null` thì ghi lý do theo `stockHeldReason`. Không chặn đăng: đăng xong, tồn đẩy khi hết lý do giữ.

**R4. Trường sẽ điền ngược khi liên kết** (Thành chốt 21/11/2026, câu 6 bản phác; `29-luong-san-pham.md` bước 5: "app điền ngược các trường đang trống của sản phẩm từ sàn: xuất xứ, thương hiệu, mô tả, cân nặng, kích thước"). `GET /channel/shops/:id/listings/match-preview` (18.3) thêm:
- `fillBack: { field: 'originCountry' | 'brand' | 'description' | 'weight' | 'dimensions' | 'platformSpec', value: string | null }[]`: các trường lưu cặp này sẽ ghi vào sản phẩm trong app, vì trường đó ở app đang trống còn trên sàn có giá trị. Không ghi gì. BE gọi sàn đọc chi tiết sản phẩm sàn của SKU (cùng lời gọi việc nền đọc category, thương hiệu, mô tả, kích thước sau khi liên kết, mục 18.5), một lần cho mỗi sản phẩm sàn, giữ kết quả trong tiến trình khoảng 10 phút; bộ nhớ đệm chỉ là tối ưu, nhiều pod hay khởi động lại thì gọi lại (sửa 21/11/2026: bản sao SKU sàn chỉ có tiêu đề, giá, tồn, nên không đọc được thương hiệu, mô tả, cân nặng trước khi liên kết; cố vấn chốt gọi sàn). Lời gọi tính vào hạn mức ngày như bấm tay; log ghi request_id của sàn.
- `fillBackError: { code, message } | null`: đọc sàn không được (`marketplace_unavailable`, `daily_call_limit`, `company_call_limit`, `shop_not_connected`, `marketplace_unsupported`, `marketplace_rejected`). Khi đó `fillBack` vẫn liệt kê các trường app đang trống với `value: null` (sẽ điền nếu sàn có), preview vẫn trả 200 và liên kết không bị chặn. FE hiện "Chưa đọc được sản phẩm trên sàn: …".
- `value` là chữ hiển thị: tên nước, thương hiệu, 100 ký tự đầu của mô tả, "250 g", "30 × 20 × 5 cm". `platformSpec` (sản phẩm chưa có thông tin sàn này: lưu category và attribute đọc từ sàn, mục "Ghép SKU đọc category của sàn" ở 18.5) có `value` là đường dẫn category.
- `weight`, `dimensions` xét theo biến thể của cặp. Trường app đã có giá trị thì không nằm trong mảng: ghép không ghi đè.
- Mảng rỗng khi không có gì để điền. FE hiện "Sẽ điền ngược vào sản phẩm: …" trong hộp liên kết, nhãn trường do FE giữ.

**R5. Chặn đăng khi gian hàng chưa có cấu hình phí** (Thành chốt 22/11/2026 câu 5 của `.claude/issues/luong-san-pham/tra-phi-san.md`; kiểm người bán KB2 2.12). Không có phí đang áp dụng thì không tính được thực nhận và giá thấp nhất (`25-vong-doi-ly-tuong.md` mục 6.2), nên đăng giá chuẩn có thể bán dưới giá vốn mà không cờ nào báo.
- `POST /channel/shops/:id/listings/push`: SKU chưa có listing, listing `delisted`, hoặc `push_failed` mà nội dung do app soạn (`contentSource = 'app'`; lần đăng đầu, đăng lại sau gỡ) mà gian hàng chưa có cấu hình phí đang áp dụng thì dòng đó lỗi `fee_not_configured` (409 theo dòng, cùng chỗ `below_floor`), câu "Gian hàng <tên> chưa có cấu hình phí. Soạn cấu hình phí và chờ CEO duyệt rồi đăng". Giá ghi đè tay (`listPrices`) cũng bị chặn vì cũng không kiểm được giá thấp nhất. Không gọi sàn. `push_failed` mà nội dung của người bán trên sàn (`contentSource = 'platform'`, listing còn mã sàn) và `rejected` không bị chặn: đẩy lại chỉ bật lại sản phẩm đã có trên sàn, như liên kết SKU (commerio-backend#570).
- Không chặn: liên kết SKU (`listings/match`, `sku-links` (18.12; trước là `match-bulk`, `create-variant`), `POST /setup`: hàng đã bán trên sàn, giá đẩy như hiện nay), đẩy tồn, đẩy lại nội dung hoặc giá của listing đang bán, đẩy lại listing `push_failed` có `contentSource = 'platform'` (commerio-backend#570).
- `price-quote` (R1) giữ `blocked: { code: 'fee_not_configured' }`; FE hiện câu trên ở bước xem trước, nút đăng không tính SKU của gian hàng đó.

### 18.10 Readiness đăng theo gian hàng (commerio-backend#564; FE#458, FE#459; 24/11/2026)

**Một luật, một hàm.** Trước đây ba chỗ báo ba con số khác nhau cho cùng một sản phẩm: rail trang sản phẩm đọc `missing` của catalog (17.1), tab sàn cộng `missing` của spec với khoảng thiếu do FE tự tính, trình đăng tự tính lại. BE tính readiness của một biến thể ở một gian hàng bằng **một** hàm. Hàm gộp `pushBlock()` hiện có với các mã đang kiểm rải bên ngoài: `below_floor`, `platform_product_ambiguous`, `fee_not_configured` (đúng điều kiện và câu của commerio-backend#559, không viết lại), `axis_limit`. Ba nơi dùng cùng hàm này: route dưới đây, kiểm trước khi đăng hàng loạt (18.11), và `POST /channel/shops/:id/listings/push` (18.6.4). Không nơi nào tự viết lại luật. FE không tự tính mục chặn của sàn; `missing` của catalog vẫn là độ hoàn thiện chung của sản phẩm (17.1).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/products/:productId/readiness` | `shop.view` | `shopId?` (chỉ một gian hàng) | `{ items: ShopReadiness[] }`: mỗi gian hàng chưa `disconnected` một phần tử, thứ tự như `GET /channel/shops`. Không ghi, không gọi sàn. Sản phẩm không có hoặc của công ty khác: 404 `not_found`; `shopId` không thuộc công ty hoặc đã ngắt: 404 |

`ShopReadiness = { shopId, shopName, platform, status: 'ready' | 'blocked', counts: { ready, blocked, listed }, category: CategoryState, blockers: Blocker[], variants: { variantId, status: 'ready' | 'blocked' | 'listed', blockerCodes: string[] }[] }`
- `listed`: biến thể đã có listing chưa gỡ ở trạng thái không cần đăng (`live`, `hidden`, `under_review`, `pushing`); không tính vào đăng được hay bị chặn. `counts.ready + counts.blocked + counts.listed` bằng số biến thể chưa lưu trữ.
- `status = 'ready'` khi còn ít nhất một biến thể đăng được và không có mục chặn cả sản phẩm.
- `blockers`: mỗi mục thiếu **một phần tử**, gom các biến thể bị cùng mục. Số "Còn N mục" của trình đăng, badge "Thiếu N" của tab sàn và rail đều là `blockers.length` của gian hàng đó. Thứ tự cố định: mục của sản phẩm theo sàn (category, attribute, thuộc tính biến thể), rồi mục của SKU, rồi mục của gian hàng.

`Blocker = { code, label, scope: 'shop' | 'platform' | 'common', target: BlockerTarget, variantIds: string[] }`
- `label`: câu ngắn cho người bán, BE dựng; FE không tự dựng lại. Chữ theo `29-luong-san-pham.md` mục 2: nói "thuộc tính biến thể", không nói "trục" (sửa cả câu hiện có ở `specMissing`: "Sản phẩm có N trục, category này nhận tối đa M" thành "Sản phẩm có N thuộc tính biến thể, category này nhận tối đa M").
- `variantIds` rỗng khi mục chặn cả sản phẩm.
- `scope`: `common` là mục không theo sàn, lặp ở **mọi** gian hàng (giá, cân nặng và kích thước gói, ảnh sản phẩm, SKU tạm ngừng); `platform` là mục của thông tin sàn, chung cho mọi gian hàng cùng sàn (category, attribute, thuộc tính biến thể, ảnh phân loại, bảng kích cỡ); `shop` là mục riêng của gian hàng (cấu hình phí, quyền category, giá dưới giá thấp nhất). FE dùng `scope` để nói "Thiếu cân nặng: chặn đăng ở mọi gian hàng" thay vì lặp như lỗi riêng của từng sàn. Ví dụ: cân nặng hiện chặn mọi gian hàng (`dimensions_missing` trong `pushBlock`), không theo luật của sàn nào.

`BlockerTarget` chỉ chỗ sửa (luật "Lỗi phải chỉ chỗ sửa"):

| `kind` | Trường kèm | Chỗ sửa trên FE |
|---|---|---|
| `category` | — | Tab sàn của trang sản phẩm: mở hộp chọn category tại chỗ (`CategoryPickerDialog`, FE#466), không đưa sang trình đăng |
| `spec_attribute` | `attributeCode` | Tab sàn của trang sản phẩm, ô attribute đó |
| `axis` | `attributeId?` | Tab sàn, phần ánh xạ thuộc tính biến thể |
| `variant_field` | `field`: `price` \| `weight` \| `dimensions` | Thông tin SKU của biến thể đầu trong `variantIds`, ô đó |
| `product_field` | `field`: `images` \| `variantImages` \| `sizeChart` \| `name` | Trang sản phẩm, khối đó |
| `shop` | `field`: `fee_config` \| `category_permission` | Trang gian hàng, cấu hình phí; hoặc Seller Center (link ngoài) cho quyền category |
| `platform_product` | `externalProductIds` | Hộp chọn sản phẩm sàn (18.8.4) |
| `listing` | `listingId` (`string \| null`) | Dòng listing ở trang Listing & giá (mã theo trạng thái listing: `not_found`, `push_in_progress`, `mapping_pending`, `already_listed`; `scope = 'shop'`). `listingId` null khi chưa có listing (`not_found` của biến thể đã lưu trữ hay không còn) |

**`Blocker.code`:** mã theo trạng thái listing (`not_found`, `push_in_progress`, `mapping_pending`, `already_listed`; chỉ ở `push`, `push-preview`, readiness tính các listing này là `listed`), mã gom biến thể (`axis_shape`, `axis_unmapped`, `target.kind = 'axis'`, `scope = 'platform'`; kiểm khi spec không còn `missing`; `axis_unmapped` một nghĩa: trục của sản phẩm sàn không nhận, dùng chung cho #566, #567), các mã chặn ở 18.5 và 18.6.4 (`sku_not_ready`, `price_missing`, `below_floor`, `category_unmapped`, `spec_incomplete`, `category_not_permitted`, `dimensions_missing`, `images_missing`, `variant_images_missing`, `size_chart_missing`, `platform_product_ambiguous`, `fee_not_configured`), cộng:
- `spec_incomplete` tách theo attribute: mỗi attribute thiếu một `Blocker` (`target.kind = 'spec_attribute'`), không gộp một dòng. Số mục khớp số ô phải điền.
- `axis_limit`: sản phẩm có nhiều thuộc tính biến thể hơn `maxAxes` của category đang chọn (18.8.3); `label` "Category {path} chỉ nhận {maxAxes} thuộc tính biến thể, sản phẩm có {n}", `target.kind = 'category'`. Cách sửa: **gộp thành 1 thuộc tính biến thể** khi `variantCapabilities.combineTarget` khác `null` (`PUT …/specs/:platform` với mọi trục trỏ `combineTarget`, 18.8.3, commerio-backend#568; không đổi catalog nên không vướng khoá trục), hoặc đổi category. Bỏ bớt thuộc tính biến thể ở catalog chỉ làm được khi cha chưa có listing (khoá trục 17.2). `missing[].reason` của spec cũng đổi tương ứng (18.8.6).
- `axis_unmapped_required`: sale prop bắt buộc của leaf chưa có thuộc tính biến thể nào ánh xạ tới (`missing[].reason = 'sales_required'`), `target.kind = 'axis'`.

**`CategoryState = { state: 'chosen' | 'suggested' | 'none', externalCategoryId, path, source: 'push' | 'match' | 'group' | 'recent' | null, maxAxes: number | null, combinable: boolean | null }`** (Thành chốt 24/11/2026):
- `chosen`: sản phẩm đã có `product_specs` của sàn. `source = 'push'` khi người dùng lưu ở tab sàn hoặc trình đăng; `source = 'match'` khi BE đọc category của sàn lúc ghép SKU hoặc lúc tạo sản phẩm từ SKU sàn (thiết lập, `sku-links`; 18.5 "Ghép SKU đọc category của sàn"). Cả hai đều là `chosen`. Spec `match` ghi bằng việc nền, nên vài giây đầu sau khi liên kết có thể còn `none`; FE làm mới khi nhận `channel.listing_sync_changed`.
- `suggested`: chưa có spec, có gợi ý. Lấy theo thứ tự, **không gọi sàn**: `group` (category của sản phẩm cùng nhóm hàng), rồi `recent` (công ty dùng gần đây), như hai nguồn cùng tên của `category-suggestions`. Không lấy gợi ý của sàn: route gợi ý gọi sàn mỗi lần, chưa có bản lưu đệm (`cached` luôn `false`), mà readiness không gọi sàn; gợi ý của sàn chỉ hiện ở hộp chọn category. Category gợi ý **vẫn chặn** (`category_unmapped`) tới khi người dùng chốt (lưu spec bằng `PUT …/specs/:platform`). FE không tự chọn sẵn gợi ý như đã chọn: hiện "Gợi ý: {path}" kèm nút "Dùng category này".
- `none`: chưa có spec, không có gợi ý.

**`maxAxes`** là năng lực của adapter (`variantCapabilities`, 18.8.3), luật chung không gắn tên sàn: adapter khai hằng số (TikTok 3, Lazada 2), hoặc tính theo leaf (~~Lazada đếm attribute `kind = 'sales'` của leaf~~; sửa 24/11/2026, commerio-backend#572, 18.8.3). `null` khi attribute của leaf chưa lấy về, ở mọi sàn (adapter tính từ attribute leaf; tính với leaf rỗng sẽ sai, vd Lazada ra 0). `PlatformCategory` (cây, 18.5) và phần tử `items`, `group`, `recent` của `category-suggestions` thêm `maxAxes` cùng luật, tính lúc đọc từ `platform_category_attributes`, không gọi sàn khi liệt kê. FE: `maxAxes` khác `null` và nhỏ hơn số thuộc tính biến thể của sản phẩm thì làm mờ category đó, ghi "Chỉ nhận {maxAxes} thuộc tính biến thể", trừ khi category đó ghép được: `combinable` (thêm vào `PlatformCategory`, phần tử gợi ý và `CategoryState` cùng chỗ với `maxAxes`; `true` khi leaf có đích ghép theo 18.8.3, `null` khi chưa lấy attribute; commerio-backend#568). Ghép được thì không làm mờ, ghi "Nhận 1 thuộc tính biến thể, Commerio ghép {tên các thuộc tính biến thể}". `null` thì vẫn cho chọn; route chi tiết leaf lấy attribute rồi trả `maxAxes`, FE kiểm lại.

**Sự kiện:** không thêm. FE làm mới readiness khi nhận `channel.listing_sync_changed` của sản phẩm đang mở, và sau khi tự ghi (lưu spec, sửa SKU, sửa sản phẩm). **Bảng:** không thêm; `suggested` tính lúc đọc.

### 18.11 Kiểm trước khi đăng hàng loạt (commerio-backend#566, FE#461; 24/11/2026)

"Đăng bán N SKU" ở trang Listing & giá trước đây gửi thẳng `push` rồi mới báo lỗi từng dòng. Nay có bước xem trước, dùng cùng luật với trình đăng (18.10).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/channel/shops/:id/listings/push-preview` | `listing.manage` | `{ variantIds: string[], listPrices?: { [variantId]: number } }` (≤ 200; cùng body với `push`) | `{ rows: PushPreviewRow[], summary: { ready, blocked } }`. Không ghi, không gọi sàn |

`PushPreviewRow = { variantId, productId, productName, attributesLabel, sku, status: 'ready' | 'blocked', blockers: Blocker[], listPrice, rounding: PriceRounding | null, stockToPush, stockHeldReason, netReceived, feePct, feeConfigId }`
- `status`, `blockers`: từ hàm readiness của 18.10. Hai lối đăng (trình 3 bước, đăng hàng loạt) khác kết quả là lỗi. Kiểm thêm phần gom biến thể (`axis_shape`, `axis_unmapped`) mà trước đây chỉ chạy trong việc nền.
- Giá, thực nhận, phí: cùng hàm với `price-quote` (18.9 R1); luật ẩn `belowFloor` theo quyền giá vốn giữ nguyên. Người gọi thiếu `inventory.cost.view`: `push-preview` và `price-quote` **không** trả mục chặn `below_floor` (route nhận giá gõ tùy ý, trả mục này là cho dò ra giá thấp nhất rồi suy ra giá vốn); dòng đó có thể hiện `ready`. `push` vẫn chặn `below_floor` như cũ, câu lỗi không nêu con số. `feePct = (listPrice − netReceived) / listPrice`. `stockToPush`, `stockHeldReason` như 18.9 R3.
- `PriceRounding = { step, ending, before, after }`: giá trước và sau khi làm tròn theo `roundStep`, `roundEnding` của cấu hình phí đang áp. Ví dụ `{ step: 10000, ending: null, before: 1234567, after: 1240000 }`, FE ghi "Làm tròn lên bậc 10.000đ: 1.234.567 → 1.240.000". `null` khi giá gõ tay (`listPrices`, không làm tròn) hoặc chưa tính được giá. Cùng trường thêm vào `price-quote` (18.9 R1) và `ListingRow` (18.6.7), để bước 3 của trình đăng ghi được lý do.
- **Lệnh đăng chỉ nhận dòng đã qua kiểm.** `POST …/listings/push` chạy lại hàm readiness cho từng dòng lúc nhận (dữ liệu có thể đổi sau khi xem trước); dòng bị chặn trả lỗi theo dòng như 18.6.4, kèm `blockers`; dòng khác vẫn xếp việc. Không dùng token xem trước. `push` giữ trần 20 biến thể mỗi request (mỗi dòng xếp một việc gọi sàn); FE gửi nhiều lô sau khi xem trước.
- Lỗi cả request: gian hàng chưa `active`, chờ kiểm kê, chờ phân hàng, hết token: 409 như `push` (18.6.4). `variantIds` rỗng hoặc quá 200: 422 `errors.variantIds`.


### 18.12 Liên kết SKU sàn: danh sách gom theo sản phẩm sàn, quyết định hàng loạt (commerio-backend#565, FE#460; thay 18.9 R2 và `GET remote-skus`; dùng chung cho bước Liên kết SKU sàn của thiết lập lần đầu, 18.7.5; 24/11/2026)

Một bộ API cho hai nơi (Thành chốt 24/11/2026): tab "Chưa liên kết" của trang Listing & giá và bước 3, 4 của wizard thiết lập (`24-flow-mvp-moi.md` mục 6.1) đọc cùng một danh sách, ghi bằng cùng một lệnh. Chỉ khác **cách ghi**, BE chọn theo trạng thái gian hàng, FE không gửi cờ chế độ:
- Gian hàng `connecting` (đang thiết lập): ghi vào bản nháp thiết lập (`setup_draft`, 18.7.5). Bấm "Hoàn tất thiết lập" (`POST /setup`) mới tạo listing, tạo SKU kho.
- Gian hàng `active`: áp ngay (tạo listing, tạo SKU kho), theo luật của `listings/match` (18.3, 18.6.5).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/channel/shops/:id/remote-products` | `listing.match` | `status?` (`unlinked` mặc định, `linked`, `pending`, `all`), `search?` (≥ 2 ký tự), `decision?` (chỉ gian hàng `connecting`: `create`, `link`, `skip`, `unmanaged`, `none`), `page` (mặc định 1), `pageSize` (mặc định 20, tối đa 50) | `{ items: RemoteProduct[], total, page, pageSize, counts: { unlinked, linked, pending }, totals: { create, link, skip, unmanaged, none, drifted, matched, platformStockSum, availableSum }, syncedAt, refresh, nameMatchSkipped }` |
| POST | `/channel/shops/:id/sku-links` | `listing.match`; gian hàng `connecting` (ghi nháp) thì thêm `channel.shop.connect`; có dòng `create` thì thêm `catalog.product.manage` (thiếu quyền nào: 403) | `{ items?: SkuLinkInput[] (≤ 200), groups?: { externalProductId, groupId }[] (≤ 200), draftVersion? }`; `draftVersion` bắt buộc khi gian hàng `connecting` | `active`: `{ results: SkuLinkResult[] }`. `connecting`: `{ draft, draftVersion, results }` |

**Danh sách (`GET remote-products`).**
- Đọc bản sao SKU sàn (`remote_skus`, `19` mục 3.3), không gọi sàn. Chưa có bản sao thì xếp lượt tải nền và trả `items: []`, `syncedAt: null`. `syncedAt`, `refresh` giữ nghĩa cũ của `GET remote-skus` (lần đọc trọn gần nhất; lượt tải `idle`, `running`, `failed`, `refresh_stale`, `retryAfterSeconds`; FE hỏi lại tới khi khác `running`; commerio-backend#361). Nút Tải lại vẫn là `POST …/remote-skus/refresh`.
- **Phân trang theo sản phẩm sàn**, không theo SKU: một trang là `pageSize` sản phẩm sàn, mỗi sản phẩm kèm **đủ** SKU con khớp bộ lọc, để biến thể cùng sản phẩm không bị cắt sang trang sau (FE đang gom trong trang, `FE/src/features/channel/remoteGroups.ts`). `total` là số sản phẩm sàn khớp lọc. `counts` đếm **SKU** của cả gian hàng, không theo `search`, cho tab và bảng gian hàng. Xếp theo tên sản phẩm sàn rồi `externalProductId`.
- `totals` đếm **SKU** khớp **cả bộ lọc** (`status`, `search`, `decision`), không theo trang, để bước 5 của wizard hiện "612 SKU lệch / 628 khớp" mà FE không phải lật hết trang (Thành chốt 24/11/2026). `create`, `link`, `skip`, `unmanaged`, `none`: số SKU theo lựa chọn trong nháp thiết lập, chỉ gian hàng `connecting` và người gọi có `channel.shop.connect`; còn lại `null`. `drifted`, `matched`: SKU có `available` khác `null` (hoặc dòng `create`, tính `available` = 0 như FE), so `platformStock` với `available`: khác là `drifted`, bằng là `matched`; SKU `available` `null` không vào hai số này. `platformStockSum`: tổng `platformStock` của mọi SKU khớp lọc, `null` khi không có SKU nào; `availableSum`: tổng `available` của các SKU có `available` (dòng `create` tính 0, cùng tập với `drifted` + `matched`), `null` khi không SKU nào có; bước 5 hiện "Tổng tồn trên sàn X, có thể bán ở Commerio Y" từ hai số này (Thành chốt 24/11/2026). Số có thể bán đọc qua cổng `availableOf` của inventory lúc gọi, như `available` của từng dòng.
- `status`: `unlinked` là SKU chưa có listing chưa gỡ và không chờ duyệt; `linked` là SKU có listing chưa gỡ (`mapped` hoặc `unmanaged`); `pending` là SKU chỉ có yêu cầu chờ CEO duyệt "không quản tồn". Sản phẩm sàn có SKU khớp thì vào trang, chỉ kèm SKU khớp.
- `search`: tên sản phẩm sàn (`title`, `titleEn`), SKU người bán, mã SKU sàn, mã sản phẩm sàn; so trên chuỗi đã bỏ dấu, chữ thường.
- `RemoteProduct = { externalProductId, title, titleEn, imageUrl, externalCategoryId, externalCategoryPath, suggestedGroupId, skus: RemoteSkuRow[] }`. `externalCategoryPath: string | null`: đường dẫn (`path`) của `externalCategoryId` tra trong cây category của sàn đã đồng bộ, như `ListingRow.externalCategoryPath` (18.5); không gọi sàn; `null` khi chưa có `externalCategoryId` hoặc category chưa có trong cây. Cột "Category trên sàn" ở bước 4 của wizard đọc trường này. `imageUrl`, `externalCategoryId` đọc từ bản sao (cột `remote_skus.image_url`, `external_category_id`, `19` mục 3.3; lấy theo SKU đầu của sản phẩm sàn). `externalCategoryId` ghi lúc upsert bản sao khi API danh sách trả category (Lazada `primary_category` của `/products/get`); sàn không trả trong danh sách (TikTok Search Products) thì ghi khi BE gọi Get Product (`category_chains`, phần tử cuối; tối đa 50 sản phẩm mỗi lần mở, như ảnh); còn lại `null`. `imageUrl` cùng luật. `suggestedGroupId`: danh mục gợi ý qua bảng ánh xạ category sàn → danh mục chuẩn (`platform_category_group_maps`, 18.5 "Ánh xạ category sàn sang danh mục chuẩn"); `null` tới khi bảng đó có trong code (việc BE của onboarding) và khi không ánh xạ được.
- `RemoteSkuRow = { externalSkuId, sellerSku, title, titleEn, variantLabel, platformStock, available, matchedVariantId, mode, listingId, listingVersion, pendingMapping, remoteTitleChanged, suggestion, canCreate, cannotCreateReason, decision }`. Các trường trùng tên với `GET remote-skus` cũ giữ nguyên nghĩa (`pendingMapping` cùng hình `ChannelListing.pendingMapping`: CEO tìm yêu cầu chờ duyệt ở đây để gọi `mapping/approve|reject`). `variantLabel`: nhãn biến thể sàn trả (giá trị thuộc tính bán, vd "Đỏ, M"), `null` khi sàn không có; lưu ở bản sao từ 24/11/2026. Lazada: ghép giá trị `saleProp` của SKU theo thứ tự khoá sàn trả, nối ", " (GetProducts trả `skus[].saleProp`, đo 24/11/2026, request_id `2101420d17955141664017514`; GetProducts không có `variation` nên không biết thứ tự Variation1, Variation2); SKU không có `saleProp` thì `null` và không được gợi ý theo tên. `decision`: chỉ gian hàng `connecting` và chỉ khi người gọi có `channel.shop.connect` (không có thì `null`), lựa chọn đang có trong nháp `{ action, variantId, groupId } | null` (`groupId` lấy từ `createGroups` của sản phẩm sàn). `available: number | null`: số có thể bán ở Commerio của biến thể mà dòng đang trỏ tới. Đó là `matchedVariantId` khi SKU đã liên kết, hoặc `decision.variantId` khi nháp chọn `link` (gian hàng `connecting`). Dòng `create`, `skip`, `unmanaged`, hoặc chưa quyết thì `null`. FE coi dòng `create` là 0 vì SKU kho chưa có (thêm 24/11/2026, FE#468 bước 5).
- `suggestion = { variantId, sku, productName, match: 'sku' | 'name', score, confidence: 'high' | 'medium' | 'low' } | null`, tính cho các SKU chưa liên kết **của trang đang trả** bằng lõi gợi ý chung với thiết lập: trùng SKU người bán trước (`confidence: 'high'`, `score: null`), rồi giống tên (pg_trgm, ngưỡng 0,4; `score ≥ 0,7` là `medium`, còn lại `low`). Tên so trên chuỗi đã bỏ dấu, chữ thường, gồm tên sản phẩm cộng `variantLabel` ở cả hai phía. SKU của sản phẩm sàn nhiều SKU mà không có `variantLabel` thì không gợi ý theo tên (tên không nói màu, cỡ nào; như 18.7.5). Không gợi ý theo barcode: catalog chưa có barcode, làm sau khi có cột. `nameMatchSkipped` như 18.7.5. Gợi ý `name` chỉ là gợi ý, FE không tự chọn sẵn; nút "Chấp nhận gợi ý chắc chắn" của FE chỉ gom các dòng `confidence: 'high'`.
- Gian hàng `needs_reauth`, `disconnected` vẫn đọc được bản sao (không gọi sàn).

**Ghi (`POST sku-links`).** `SkuLinkInput` là phần tử quyết định `Decision` của 18.7.5: `{ externalSkuId, action: 'link' | 'create' | 'skip' | 'unmanaged', variantId: string | null }` (`variantId` chỉ khác `null` khi `link`). Luật từng `action` như 18.7.5, tóm tắt:
- `link`: liên kết vào `variantId` (bắt buộc).
- `create`: tạo SKU kho từ SKU sàn rồi liên kết. Các SKU `create` cùng `externalProductId` thành **một** sản phẩm cha nhiều biến thể, cùng luật dòng `create` của thiết lập (18.7.5: tên, mã cha, trục "Phân loại", giá, ảnh; SKU người bán làm mã; `canCreate = false` thì 422 dòng đó với `cannotCreateReason`).
- `skip`: chỉ gian hàng `connecting`, ghi rõ "bỏ qua". Gian hàng `active` gửi `skip`: 422 `errors["items.<i>.action"]`.
- `unmanaged`: "không quản tồn" (như `variantId: null` của `listings/match`).

`groups` gán danh mục sản phẩm cho sản phẩm cha sắp tạo, theo sản phẩm sàn, cùng hình `createGroups` của 18.7.5. Danh mục chuẩn chưa ẩn hoặc danh mục của công ty; sai thì 422 `errors["groups.<i>.groupId"]`. `externalProductId` lặp trong `groups`, hoặc `externalSkuId` lặp trong `items`: 422, không ghi dòng nào.

**Gian hàng `active` (áp ngay).**
- Mọi sản phẩm sàn có dòng `create` trong request phải có phần tử trong `groups`; thiếu thì 422 `errors.groups` kèm `externalProductIds`, không ghi dòng nào.
- Mỗi dòng `link`, `unmanaged` một giao dịch; các dòng `create` cùng sản phẩm sàn chung **một** giao dịch (một dòng lỗi thì cả nhóm lỗi, không tạo sản phẩm thiếu biến thể). Thành công một phần, HTTP 200.
- Luật từng dòng như `listings/match`: đổi ghép đã có đơn dùng, hoặc sang "không quản tồn", người làm không phải CEO thì chờ CEO duyệt (`pending`); áp lên dòng đơn chưa ghép cùng giao dịch (commerio-backend#237); `listing_unmanaged`, `mapping_pending`, `errors.externalSkuId` khi SKU sàn không có trong bản sao ("bấm Tải lại rồi liên kết").
- Tạo thêm biến thể vào sản phẩm đã tạo trước: dòng `create` mà SKU anh em cùng sản phẩm sàn đã liên kết vào **một** sản phẩm kho có đúng một trục thì thêm biến thể vào sản phẩm đó, không tạo cha mới (như `parentId` của `create-variant` cũ). Anh em liên kết vào nhiều sản phẩm kho khác nhau: dòng lỗi `platform_product_split` ("SKU cùng sản phẩm sàn đang thuộc nhiều sản phẩm kho; liên kết tay").
- `SkuLinkResult = { externalSkuId, result: 'linked' | 'pending' | 'created' | 'error', variantId, productId, code, message }`. Liên kết có hiệu lực phát `channel.listing_sync_changed` như `listings/match`; tạo SKU kho xếp việc đọc category và thông tin sàn (`source = 'match'`, 18.5) như ghép.

**Gian hàng `connecting` (ghi nháp).** Ghi `items` vào `decisions`, `groups` vào `createGroups` của `setup_draft` (18.7.5), không tạo listing, không tạo sản phẩm, không phát sự kiện.
- Kiểm từng dòng như `PUT /setup/draft` không có `confirm`: kiểu, `externalSkuId` có trong bản sao, `variantId` thuộc công ty. `results[].result` là `saved` hoặc `error`. Dòng lỗi không ghi, dòng khác vẫn ghi.
- Mỗi lần ghi bỏ phần tử `createGroups` của sản phẩm sàn không còn dòng `create` (luật chung của nháp, 18.7.5), nên đổi một dòng `create` sang `link`, `skip` không để lại danh mục mồ côi.
- Ghi `items` thì xoá mốc xác nhận `link_skus`, `assign_groups`, `stock_sync`; chỉ ghi `groups` thì giữ `link_skus`, xoá `assign_groups`, `stock_sync` (luật "đổi một bước thì xoá mốc của bước đó và các bước sau", 18.7.5). Gửi lại đúng giá trị đang có thì không tính là đổi.
- `draftVersion` là `setup_draft_version` (dùng chung với `PUT /setup/draft`); sai thì 409 `version_conflict` kèm `current: { draft, draftVersion }` (như `PUT /setup/draft`, 18.7.5). Trả `draft` mới và `draftVersion` mới.
- Xác nhận bước vẫn ở `PUT /setup/draft` (`confirm: 'link_skus'` kiểm **mọi** SKU của gian hàng, không chỉ trang đang xem); hoàn tất vẫn chỉ đọc nháp (`POST /setup { draftVersion }`).

**Lỗi chung:** gian hàng `needs_reauth` chưa hoàn tất thiết lập (ghi nháp): 409 `invalid_transition` kèm `current`, cùng mã với `PUT /setup/draft` (18.7.5). Gian hàng `needs_reauth` đã hoạt động, hoặc `disconnected`: 409 `shop_not_connected`. Gian hàng `active` gửi `draftVersion`: bỏ qua. Gian hàng không của công ty: 404.

**Bỏ** (app chưa có người dùng, không giữ route cũ): `GET /channel/shops/:id/remote-skus` (thay bằng `remote-products`), `POST …/listings/match-bulk`, `POST …/remote-skus/:externalSkuId/create-variant` (18.9 R2). Giữ `POST …/listings/match` và `match-preview` cho hộp liên kết một SKU có xem trước; luật một dòng của `sku-links` gọi cùng hàm.

**Bảng gian hàng.** `Shop` thêm `unlinkedSkuCount`, `displayName`; ghi `ordersPulledOkAt`, `openOrdersPulledAt` vào hợp đồng (18.7.1).


## 19. Đơn bán và kiện (FE#59, sơ đồ D1, D2; đề xuất 27/10/2026)

Thay enum đơn 9 trạng thái cũ, lô nhặt và xuất kho theo đơn bằng hai máy trạng thái: đơn 4 trạng thái, kiện là đơn vị giữ hàng, đóng gói, bàn giao, giao. Bỏ route `/fulfillment/orders`, `/fulfillment/batches*`, `/sales/orders/:id/delivery`. Kiểu dữ liệu ở `FE/src/types/{sales,fulfillment}.ts`, bảng chuyển và luật suy ra ở `FE/src/lib/machines/order.ts`.

### 19.1 Đơn

| Thao tác | Từ | Đến | Ai | Điều kiện |
|---|---|---|---|---|
| ~~`confirm`~~ | ~~`unpaid`~~ | ~~`processing`~~ | ~~`sales.order.create`~~ | ~~Chỉ đơn COD không phải đơn sàn: sai thì 409 `not_allowed_for_source` / `payment_required`. Thiếu hàng vẫn xác nhận, kiện ở `backordered`~~ Bỏ 11/11/2026: đơn tạo tay ngoài MVP (`27-user-story.md` US-DH-17) |
| `pay` | `unpaid` | `processing` | hệ thống | Sàn báo đã trả |
| `complete` | `processing` | `completed` | hệ thống | Xem `completionBlocker` dưới đây; mọi kiện đã `cancelled` thì chặn `all_packages_cancelled` |
| `cancel` | `unpaid`, `processing` | `cancelled` | `sales.order.cancel`, bắt buộc `reason` | Không phải đơn sàn (`not_allowed_for_source`); chưa kiện nào rời kho (`already_handed_over`) |
| `platform_cancel` | `unpaid`, `processing` | `cancelled` | sàn | |
| `auto_cancel` | `processing` | `cancelled` | hệ thống | Đơn không phải đơn sàn, có kiện, mọi kiện đều đã `cancelled` và mọi món đã huỷ (guard `packages_not_cancelled`); lý do "Mọi kiện đã huỷ", `sales.order_cancelled` `by: seller`. Đơn sàn mọi kiện huỷ, mọi món huỷ (kể cả cờ Đang huỷ đã mở xong mọi kiện) đi `platform_cancel`, lý do lấy từ dòng hoặc "Sàn huỷ đơn"; đơn sàn còn món chưa huỷ nằm ngoài mọi kiện thì giữ `processing` (`25-vong-doi-ly-tuong.md` mục 8.2; commerio-backend#236) |

`Order` thêm: `flags[]` (`needs_attention, unmapped_sku, cancel_requested, cancelling, platform_cancelled, due_soon, overdue, return_requested, cod_mismatch`; `due_soon`: còn kiện chưa bàn giao, còn ≤ 25% thời gian tới `shipBy`; `overdue` (thêm 17/11/2026, FE#252): còn kiện chưa bàn giao mà đã qua `shipBy`; hai cờ không cùng lúc, `25-vong-doi-ly-tuong.md` mục 8.2; bỏ `shop_disconnected` vì không cho ngắt gian hàng còn đơn mở, mục 18.1), `stage` (giai đoạn hiển thị, suy ra), `outcome` (`full | partial | none`, khi hoàn tất), `completionBlocker` (`packages_open | all_packages_cancelled | return_window | return_requested | cod_unconfirmed | null`; `all_packages_cancelled`: có kiện và mọi kiện đã huỷ, đơn không hoàn tất mà chờ việc nền huỷ, commerio-backend#236), `returnWindowEndsAt`, `rawMarketplaceStatus`, `shipBy`, `cancelInitiators` (`(buyer | seller | platform)[]`, những người đã huỷ món của đơn, không trùng, thứ tự `buyer`, `seller`, `platform`; **suy ra** từ `cancelInitiator` của dòng đã huỷ (`cancelledQty > 0`) mà adapter đã chuẩn hoá, không lưu ở đơn; khách huỷ một món, sàn huỷ món kia thì `[buyer, platform]`; chưa món nào huỷ, hay sàn không ghi người huỷ, thì `[]`. Sale huỷ trên sàn hay đồng ý khách xin huỷ: người huỷ vào dòng khi sàn báo huỷ món. `cancelReason` cấp đơn: Sale huỷ trên sàn là lý do Sale chọn, Sale đồng ý khách xin huỷ cả đơn là lý do khách ghi trên món chưa huỷ (không có thì "Khách xin huỷ"); sàn huỷ cả đơn mà đơn chưa có lý do thì lấy từ dòng đã huỷ: **mọi** dòng đã huỷ cùng một lý do khác rỗng thì lý do đó, không dòng nào ghi người lẫn lý do thì "Sàn huỷ đơn", còn lại (nhiều lý do, có dòng không lý do) `null`, lý do ở từng dòng; huỷ một phần món không ghi lý do cấp đơn; sàn xác nhận huỷ không ghi đè lý do đã có; sửa theo test đêm 18/11/2026, DH-B06, commerio-backend#417), `packages: PackageSummary[]`. Dòng đơn sàn thêm `externalSku`, `cancelledQty` (số lượng đã huỷ của dòng, 0..`quantity`; còn món chưa huỷ thì `subtotal`, hai khoản giảm, `total` chỉ tính dòng chưa huỷ hết, mọi món đã huỷ thì tính theo mọi món, huỷ cùng lúc hay lần lượt như nhau; phí ship giữ nguyên; commerio-backend#417), `cancelledAt` (lúc sàn báo huỷ món, null khi chưa huỷ hay huỷ trước commerio-backend#417; chi tiết đơn: đơn huỷ hết món hiện "Giá trị lúc đặt · Đã huỷ, không thu tiền", đơn huỷ một phần hiện "Còn thu … (đã huỷ …)", mục Lịch sử xen dòng huỷ món theo `cancelledAt` để người xem biết vì sao tiền lúc đặt khác tiền còn thu), `untracked: boolean` (ghép "không quản tồn": không giữ, không trừ tồn; commerio-backend#237); `variantId = null` và `untracked = false` (chưa ghép) thì cờ `unmapped_sku`. Bỏ `isShortStock` và cột `available` ở dòng.

**Thông tin đơn sàn** (commerio-backend#260, chốt 05/11/2026, đo trên payload thật Lazada `/order/get`, `/order/items/get` cùng ngày). Tiền là số nguyên đồng. Đơn tạo tay, hộp thư: các trường lấy từ sàn (`externalOrderId`, `recipientName`, `platformPaymentMethod`, `buyerNote`, phí ship gốc và hai khoản giảm, `ward`, `postCode`, mọi trường sàn của dòng và kiện) là `null`; `itemsPreview`, `totalQty` có ở mọi đơn có dòng, `attributesLabel` theo biến thể.

- `OrderSummary` thêm:
  - `externalOrderId: string | null`: mã đơn trên sàn.
  - `recipientName: string | null`: tên người nhận (sàn đã che một phần), chỉ khi là đơn sàn (`source = marketplace`) và chưa gắn khách (`customer = null`); đơn tạo tay, hộp thư luôn `null`.
  - `platformPaymentMethod: string | null`: phương thức khách trả trên sàn, giá trị gốc (`COD`, `MIXEDCARD`…). `paymentMethod` giữ nghĩa cũ (`prepaid | cod` của đơn tự bán, đơn sàn `null`), không nhận giá trị sàn. Bộ lọc `GET /sales/orders?paymentMethod=` vẫn gồm đơn sàn: `cod` là đơn tự bán COD và đơn sàn thu hộ (`orders.is_cod`), `prepaid` là đơn tự bán trả trước và đơn sàn không thu hộ.
  - `itemsPreview: { productName, attributesLabel, thumbnailUrl, quantity } | null`: dòng đầu của đơn; `totalQty`: tổng số lượng mọi dòng (`lineCount` đã có).
- `Order` thêm: `buyerNote: string | null` (ghi chú của khách), `shippingFeeOriginal`, `shippingFeeDiscountSeller`, `shippingFeeDiscountPlatform` (`number | null`). `shippingAddress` thêm `ward: string | null` (phường) và `postCode: string | null`. Địa chỉ mới còn hai cấp (tỉnh, phường); Lazada che số nhà, đường và không trả tỉnh riêng, nên `shippingAddress` không có `province`, `district`. Phường chỉ nằm ở `ward`, không lặp trong chuỗi `address`. API không trả `raw` (khoá gốc của sàn lưu trong `orders.shipping_address`): `shippingAddress` chỉ có `name, phone, address, ward, postCode`.
- `Order.lines[]` thêm:
  - `thumbnailUrl: string | null` (ảnh SKU trên sàn); `attributesLabel` giữ `string`: thuộc tính sàn trả (`variation`), không có thì của biến thể đã ghép, không có nữa thì `''`.
  - `externalSkuId`, `externalShopSku`, `externalProductId` (Lazada `sku_id`, `shop_sku`, `product_id`): định danh ổn định phía sàn.
  - `paidPrice`, `taxAmount` (`number | null`): khách trả cho dòng, thuế trong giá.
  - `cancelReason`, `cancelReasonDetail`, `reverseOrderId`, `returnStatus` (`string | null`, giá trị gốc của sàn).
  - `cancelInitiator: 'buyer' | 'seller' | 'platform' | null` và `cancelKind: 'cancellation' | 'return' | 'refund' | 'failed_delivery' | null`: adapter chuẩn hoá từ Lazada `cancel_return_initiator` (`<loại>-<người>`: `customer` → `buyer`, `seller` → `seller`, `internal` → `platform`; `cancellation-failed Delivery` là `failed_delivery`, không ai huỷ, `cancelInitiator = null`; `null-null` và giá trị lạ → `null`).
- `PackageSummary` thêm `shipmentProvider` (đơn vị vận chuyển sàn trả, vd "Drop-off: J&T VN, Delivery: J&T VN"), `shippingProviderType` (`standard`, `seller_own_fleet`…), `promisedShippingAt` (ISO, null khi sàn không trả).
- Kéo lại đơn đã có thì cập nhật các trường trên; chỉ trường này đổi thì không phát `sales.order_status_changed`, không tính vào số "đơn cập nhật" của `POST /channel/shops/:id/orders/pull`.
- Sàn trả `null` cho trường đã có giá trị thì **giữ giá trị đã lưu**, như nhau ở đơn, dòng và kiện (sàn bỏ trường ở một lần trả không có nghĩa là trường đã bị xoá). Chuỗi tiền sai dạng thì ghi `null` và log cảnh báo, không làm hỏng việc nhận đơn.
- Kéo lại mà thông tin đổi thật thì `version` của đơn, dòng, kiện **tăng** dù không phát sự kiện: người đang mở đơn và thao tác với `version` cũ nhận 409 `version_conflict` kèm `current`, là đúng vì họ đang xem thông tin cũ; FE tải lại đơn rồi cho thao tác tiếp. Không có gì đổi (kể cả sàn trả `null` cho trường đã lưu) thì `version` đứng yên.
- Đơn kéo trước khi có các trường này được kéo lại một lần sau khi deploy (migration `keo-lai-don-truoc-0017`: xoá mốc cập nhật của đơn thô thiếu thông tin hoặc còn lặp phường trong `address`, và mốc kéo của gian hàng có đơn như vậy, lượt kéo sau đọc lại từ mốc thiết lập).
- Không lưu, không trả: `recipient_info` (`identify_no`, `passport_no`, `detail_address`), `tax_code`, `national_registration_number`, `branch_number`, `address_billing`, `digital_delivery_info` (dữ liệu cá nhân của người mua, Nghị định 13/2023).

**Giai đoạn** (`stageOf`): huỷ, hoàn tất giữ nguyên; `unmapped` khi có cờ; `unpaid` thì `awaiting_confirmation` (COD người bán) hoặc `awaiting_payment`; cờ Đang huỷ thì `cancelling`; có kiện `lost`, `delivery_failed`, `returning` thì hiện trạng thái đó; mọi kiện đã dừng thì `awaiting_completion`; còn lại là trạng thái của kiện chậm nhất. FE hiện kèm "x/y kiện đã giao".

**Hoàn tất** (`25-vong-doi-ly-tuong.md` mục 8.2): (1) mọi kiện dừng (`delivered, returned, lost, cancelled`) và **có ít nhất một kiện không `cancelled`** (mọi kiện huỷ thì đơn không hoàn tất, `completionBlocker = all_packages_cancelled`: việc nền khép đơn sang `cancelled` khi mọi món đã huỷ, đơn sàn `platform_cancel`, đơn khác `auto_cancel`); (2) có kiện `delivered` thì đã **hết hạn trả hàng của sàn**, tính từ kiện giao sau cùng (`returnWindowEndsAt`, theo `capabilities.returnWindow` của sàn, mục 18.4: `days` thì bằng mốc giao của kiện giao sau cùng cộng `Shop.returnWindowDays` đọc lúc kiểm (gian hàng chưa nhập số ngày, gian hàng không tìm thấy hay đơn không có gian hàng: 7 ngày; Admin đổi số ngày thì áp cho mọi đơn chưa hoàn tất, commerio-backend#236); `platform_status` thì là lúc app thấy sàn báo đơn kết thúc (`COMPLETED`, hay `CANCELLED` khi kiện đã giao; mốc `update_time` của đơn trên sàn, ghi một lần), null tới lúc đó: đơn có kiện đã giao chờ tới khi sàn báo, không có hạn dự phòng theo ngày (commerio-backend#236 PR 2). Lazada là `days`: API không trả hạn trả, mốc giao lấy ở `/logistic/order/trace` dòng `detail_type: delivered`, `event_time`. TikTok là `platform_status`: đơn sang `COMPLETED`, "no further returns or refunds are allowed"; mốc giao là `delivery_time`. Thử 03/11/2026, `tich-hop-san/`); (3) không còn yêu cầu trả đang mở (`requested`, `awaiting_return`, `received`; `refund_only` không tính là mở, mục 20); (4) kiện tự giao có thu COD đã được người duyệt khác xác nhận. Kết quả tính trên kiện chưa huỷ. Chi tiết đơn: đơn `processing` trả `returnWindowEndsAt` tính như trên (null khi chưa kiện nào giao, hay sàn `platform_status` chưa báo); đơn đã hoàn tất trả hạn đã lưu lúc hoàn tất, không tính lại khi gian hàng đổi số ngày; đơn `unpaid`, đơn đã huỷ trả null. Đơn về muộn đã ở trạng thái kết thúc trên sàn thì lập thẳng `completed` hoặc `cancelled` (`25` mục 8.1). Đơn `completed` có kiện đổi trạng thái sau đó (sàn báo lại kiện đã thất lạc, người dùng báo tìm thấy kiện) giữ `completed` (không đổi `returnWindowEndsAt`), `outcome` tính lại theo kiện hiện tại; kiện thật sự mở lại thì đơn bật `needs_attention` kèm ghi chú "Kiện <mã> đổi <trước> → <sau> sau khi đơn hoàn tất" (không đè ghi chú của việc khác; commerio-backend#236).

**Huỷ**: kiện `reserved`/`backordered` huỷ ngay và nhả hàng; kiện đã đóng gói (`packed`, `awaiting_pickup`) gắn cờ `needs_open`, `openPurpose = cancel`, đơn mang cờ `cancelling` tới khi mở hết rồi mới sang `cancelled`. Cờ `cancelling` chỉ cho huỷ cả đơn (`25-vong-doi-ly-tuong.md` mục 8.2): lệnh huỷ cả đơn đã gửi lên sàn còn chờ sàn huỷ mọi món (sàn mới huỷ một phần món thì vẫn chờ; sàn từ chối phần còn lại thì cờ giữ tới khi đơn dừng), hoặc sàn đã huỷ cả đơn mà còn kiện chờ mở để huỷ. "Sàn đã huỷ cả đơn": mọi dòng đã huỷ, hoặc đơn mang cờ `platform_cancelled` (sàn huỷ mọi món khi có kiện đã rời kho: dòng của kiện đó giữ `cancelledQty = 0`, đơn vẫn Đang huỷ tới khi kho mở kiện còn đóng); suy ra lúc đọc, không lưu. Huỷ một phần món (mục 8.3 Huỷ dòng) không bật cờ ở đơn: chỉ kiện chờ mở mang cờ, đơn chạy tiếp, Sale vẫn huỷ được phần còn lại (commerio-backend#417). Đơn đã trả trước sang Chờ hoàn tiền (mục 21.2).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/sales/orders` | `sales.order.view` | thêm `stage`, `flag`; `status` nhận 4 giá trị mới | `Page<OrderSummary>` |
| ~~POST~~ | ~~`/sales/orders`~~ | ~~`sales.order.create`~~ | ~~giữ như hiện tại~~ | ~~`Order`; tạo một kiện mặc định, giữ hàng ngay nếu đủ, không thì `backordered` (không còn 409 `insufficient_stock`)~~ Bỏ 11/11/2026: đơn tạo tay ngoài MVP (`27-user-story.md` US-DH-17) |
| ~~POST~~ | ~~`/sales/orders/:id/confirm`~~ | ~~`sales.order.create`~~ | ~~`{ version }`~~ | ~~`Order`~~ Bỏ 11/11/2026: đơn tạo tay ngoài MVP (`27-user-story.md` US-DH-17) |
| POST | `/sales/orders/:id/cancel` | `sales.order.cancel` | `{ version, reason }` (≤ 500 ký tự) | `{ order, pendingOpen }` (số kiện chờ mở). Đơn đang huỷ: 409 `invalid_transition` |

### 19.2 Kiện

`Package`: `id, code (KH-000001), order { id, code, status }, source, shop, customerName, status, flags[] (needs_open, needs_attention, cancel_requested, lost_reported, label_error, cod_unconfirmed, pickup_unconfirmed; ba cờ sau theo `25-vong-doi-ly-tuong.md` mục 8.2: Lỗi lấy mã vận đơn, Chờ xác nhận COD, Sàn chưa xác nhận lấy hàng sau 24 giờ kể từ lúc kho quét bàn giao; `pickup_unconfirmed` suy từ `pickup_confirmed_at` null, không lưu; `cancel_requested`: đơn của kiện có khách đang xin huỷ, chờ Sale trả lời, chỉ khi kiện chưa bàn giao (`backordered` … `awaiting_pickup`), suy từ cờ `cancel_requested` của đơn, không lưu; kiện chưa báo sàn sẵn sàng giao được, commerio-backend#239 KH-B07), flagNote, openPurpose (`cancel | edit | resplit | stocktake | remap`; `stocktake` thêm ở commerio-backend#238: kiểm kê đếm thiếu hàng trong kiện; `remap` thêm ở commerio-backend#237 PR 2: đổi ghép SKU, kho dỡ kiện, mở ra là áp ghép mới), selfDelivery, paymentMethod, paymentStatus, trackingCode, platformPackageCode, shipBy, lines[] { id, variantId, untracked, sku, productName, attributesLabel, externalSku, quantity, pendingDropQty, remapPending } (dòng đã ghép: `sku`, `productName`, `attributesLabel` là của biến thể app mà dòng kiện đang giữ, `25-vong-doi-ly-tuong.md` mục 8.1 "Dòng kiện lưu SKU app tại lúc giữ hàng" (biến thể app không có thuộc tính thì `attributesLabel` lấy nhãn phân loại của sàn để kho vẫn phân biệt được); dòng chưa ghép hoặc "không quản tồn": của sàn; `externalSku`: SKU sàn, null với đơn tạo tay; `untracked` như dòng đơn mục 19.1; `id`: id dòng kiện, dùng cho `pack`; sửa theo test đêm 18/11/2026, TRA-B01, KH-B06) (`pendingDropQty` 0..`quantity`: phần chờ bỏ vì sàn đã huỷ món của kiện đã đóng gói, kho bỏ ra khi mở kiện, mục `open` bên dưới; 0 khi không chờ bỏ; thêm ở commerio-backend#205) (`remapPending`: món trong hộp còn theo ghép SKU cũ, kho mở kiện để áp ghép mới; chỉ `true` khi kiện còn đóng (`packed`, `awaiting_pickup`); thêm ở commerio-backend#237 PR 2), totalQty (`quantity` và `totalQty` là số đang nằm trong kiện, gồm cả phần chờ bỏ), shipmentProvider, shippingProviderType, promisedShippingAt (trường vận chuyển sàn trả, mục 19.1, commerio-backend#260), handedOverAt, handoverSource (`scan | marketplace | forced | before_cutoff`: kho quét, sàn báo, bàn giao bắt buộc khi thiếu hàng, rời kho trước mốc kéo đơn; null khi kiện chưa rời kho), pickupConfirmedAt (lúc sàn xác nhận đơn vị vận chuyển đã lấy; kiện sàn báo rời kho thì bằng `handedOverAt`; null khi chưa xác nhận hoặc chưa rời kho; hai trường thêm ở commerio-backend#199), deliveredAt, deliveredBy, lostReport { by, at, claimCode }, replaces { id, code, status } | null (kiện cũ mà kiện này thay khi sàn chia lại kiện, commerio-backend#238; `replaces.status` là `packed`/`awaiting_pickup` thì kiện này đang chờ kho mở kiện cũ, FE hiện "Chờ mở kiện <code>"), createdAt, version`, chi tiết thêm `statusHistory` (mục 14).

| Thao tác | Từ | Đến | Ai | Ghi chú |
|---|---|---|---|---|
| `hold` / `reclaim` | `backordered` ↔ `reserved` | | hệ thống | Có thể bán tăng thì chia cho kiện thiếu (hạn sớm, về trước), giữ nguyên kiện; tồn thực giảm thì lấy lại phần giữ của kiện chưa đóng gói, đơn chưa trả trước |
| `pack` | `reserved` | `packed` | `fulfillment.order.process` | Đơn phải `processing` (`order_not_processing`); số quét khớp từng dòng (`scan_mismatch`) |
| `mark_ready` | `packed` | `awaiting_pickup` | `fulfillment.order.process` | Không áp kiện tự giao (`self_delivery`). Sinh mã vận đơn, đơn sàn có mã kiện sàn. Mã vận đơn: Lazada có từ lúc `pack`; TikTok app đọc từ sàn ngay sau khi báo giao (Get Package Detail), sàn chưa cấp thì lượt kéo đơn điền (commerio-backend#239, test đêm 18/11/2026, KH-B02) |
| `hand_over` | `awaiting_pickup` | `in_transit` | `fulfillment.order.process` | Phiếu xuất theo kiện, tồn thực giảm đúng một lần, nhả Đang giữ; hoá đơn lập ở lần bàn giao đầu của đơn |
| `undo_handover` | `in_transit` | `awaiting_pickup` | `fulfillment.handover.revert` (CEO), bắt buộc lý do | Chỉ khi kiện vào `in_transit` do **kho quét** (`handoverSource = scan`), sàn chưa xác nhận lấy và hàng còn ở kho; ngược lại 409 `handover_confirmed_by_platform`; FE ẩn nút khi `handoverSource` khác `scan` hoặc đã có `pickupConfirmedAt`. Phiếu đảo, hàng giữ lại cho kiện. Đơn có cờ Đang huỷ hoặc Sàn đã huỷ thì tự tạo việc Dỡ kiện về kệ (`25` mục 8.3) |
| `open` / `open_cancel` | `packed`, `awaiting_pickup` | `reserved` / `cancelled` | `fulfillment.order.process` | `open_cancel` khi kiện chờ mở để huỷ hoặc đơn đã/đang huỷ; nhả hàng. Kiện có dòng chờ bỏ (món sàn huỷ, `pending_drop_qty > 0`, commerio-backend#205): `open` nhả phần giữ của các dòng đó rồi bỏ khỏi kiện, kiện về `reserved` với phần còn lại; mọi dòng chờ bỏ thì đi `open_cancel`, **không gọi repack** trên sàn (sàn đã huỷ gói); đơn đang huỷ mà mọi món đã huỷ, không còn kiện sống thì sang `cancelled` (`platform_cancel`, như lượt kéo đơn). Kiện chờ mở vì kiểm kê (`openPurpose = stocktake`, commerio-backend#238): `open` gỡ cờ cùng lần, kiện về `reserved`, rồi lượt phân hàng lấy lại phần giữ nếu tồn thực vẫn nhỏ hơn đang giữ (kiện về `backordered`). Kiện `awaiting_pickup` chỉ khi có cờ `needs_open` (không cờ: 409 `invalid_transition`), không gọi repack, giữ vận đơn (commerio-backend#238 PR 3, mục bổ sung bên dưới). Kiện chờ mở để chia lại (`openPurpose = resplit`): mọi món đã chuyển đi thì `open_cancel`, không gọi repack; còn món (sàn giữ mã cũ) thì gọi repack như kiện sửa; kiện thay của cùng đơn giữ hàng trước kiện `backordered` khác, `open_cancel` không khép đơn. Kiện đơn sàn (mọi mục đích, trừ `open_cancel`): áp ghép SKU hiện hành cho dòng lệch, dòng mới không giữ được thì kiện về `backordered`, mở vẫn thành công (commerio-backend#237 PR 2, mục bổ sung bên dưới) |
| `replaced` | `packed`, `awaiting_pickup` | `cancelled` | hệ thống (sàn) | Sàn chia lại kiện: kiện thay đã được ĐVVC lấy trước khi kho dỡ kiện cũ, kiện cũ hết dòng (phần giữ đã chuyển sang kiện thay, `25` mục 8.1; commerio-backend#238) |
| `self_deliver` | `packed` | `self_delivering` | `fulfillment.delivery.update` | Chỉ kiện tự giao (`carrier_delivery`); hàng rời kho như bàn giao |
| `deliver` | `in_transit`, `self_delivering`, `delivery_failed` | `delivered` | `fulfillment.delivery.update` | Đơn sàn: `not_allowed_for_source` |
| `fail` | `in_transit`, `self_delivering` | `delivery_failed` | `fulfillment.delivery.update`, bắt buộc lý do | như trên |
| `redeliver` | `delivery_failed` | `in_transit` / `self_delivering` | `fulfillment.delivery.update` | Chọn nhánh theo `selfDelivery` |
| `return` | `in_transit`, `delivery_failed`, `self_delivering` | `returning` | `fulfillment.delivery.update` | như trên |
| `receive_return` | `returning` | `returned` | `fulfillment.order.process` | Mã quét là mã kiện hoặc mã vận đơn (`package_mismatch`); chờ xử lý tăng theo số quét, sinh phiếu kiểm hàng hoàn (mục 15) |
| `lose` | `in_transit`, `delivery_failed`, `returning`, `self_delivering` | `lost` | `fulfillment.order.process`, người duyệt khác (ngoại lệ tự duyệt mục 14.1) | Hai bước: báo (mã khiếu nại) rồi người khác xác nhận; kiện tự giao còn phải khác người đi giao (chưa làm, chờ route `self-deliver`). Không từ `awaiting_pickup`: kiện chưa bàn giao mà mất đi `lose_on_unload` |
| `lose_on_unload` (trước 15/11/2026 ghi `lose_unfound`; đổi theo máy FE và bộ ca) | `packed`, `awaiting_pickup` | `lost` | `fulfillment.order.process`, người duyệt khác (ngoại lệ tự duyệt mục 14.1) | Chỉ khi Dỡ kiện về kệ mà không tìm thấy kiện và sàn không báo đã lấy: kiện phải đang có cờ `needs_open` (409 `not_awaiting_open`). Dùng chung `report-lost`, `confirm-lost`; xác nhận thì ghi **bàn giao kiện** trước (trừ tồn một lần, `handoverSource = scan`), rồi `lost` (`25` mục 8.3) |
| `platform_lost` | `in_transit`, `self_delivering`, `delivery_failed`, `returning` | `lost` | sàn | Sàn xác nhận thất lạc: không cần người duyệt khác (`lost_source = marketplace`) |
| `platform_in_transit` / `platform_deliver` (trước 15/11/2026 ghi chung `platform_revive`) | `lost`, `returning` | `in_transit` / `delivered` | sàn | Chỉ khi trạng thái hiện tại do **người chuyển tay** (ngược lại giữ nguyên, cờ `needs_attention`, mã guard `status_from_platform`); áp xong bật cờ `needs_attention` trên kiện. Đơn đã `completed` giữ nguyên, bật cờ Cần xử lý |
| `found` | `lost` | `returned` | `fulfillment.order.process` | Như `receive_return`: chờ xử lý tăng theo số quét, sinh phiếu kiểm hàng hoàn |

Sàn đẩy trạng thái kiện: chuyển có trong bảng thì áp; nhảy tới trên đường chính `reserved → packed → awaiting_pickup → in_transit → delivered` thì áp và bù tồn một lần (`stock_deducted`). Sàn báo đã giao cho ĐVVC mà kiện chưa giữ đủ (`backordered`): thử giữ trước; không đủ thì **bàn giao bắt buộc** (trừ tồn, tồn thực có thể âm, cờ Tồn âm, `25` mục 8.4). Lý do huỷ của sàn là "giao không thành công" hoặc "trả về người gửi" thì kiện sang `returning`, không `cancelled` (`25` mục 8.4). Còn lại gắn cờ `needs_attention`.

Bổ sung ở commerio-backend#358 (17/11/2026):
- Lazada `confirmed` (khách xác nhận đã nhận hàng, hoặc hết hạn bảo đảm) tính như `delivered`.
- Kiện có cả món `delivered` (gồm `confirmed`) lẫn món `returned` thì là `delivered`: món `returned` lúc đó là khách trả sau khi nhận, đi theo yêu cầu trả (mục 20).

Bổ sung ở commerio-backend#238, mở kiện do kiểm kê (15/11/2026):
- Phiếu kiểm kê đếm thấp hơn hàng đang nằm trong kiện đã đóng (`25` mục 7.4), hoặc kiện đã đóng không giữ được hàng sau phiếu đầu kỳ: kiện bật cờ `needs_open` với `openPurpose = stocktake`, vào tab `needs_open`. Trước đó là cờ `needs_attention` kèm ghi chú "Dỡ kiện về kệ…"; kiện gắn trước ngày này còn mang dạng cũ tới khi cờ gỡ.
- Kiện đang chờ mở vì lý do khác giữ mục đích cũ. Sàn huỷ cả kiện đang chờ mở vì kiểm kê: mục đích đổi sang `cancel`, mọi dòng chờ bỏ, kho mở ra là `open_cancel` (như kiện chờ mở để sửa, commerio-backend#205). Sàn huỷ một món của kiện đó: giữ mục đích `stocktake`, cờ không tự gỡ khi tồn đủ (kiện còn dòng chờ bỏ, lượt phân hàng không giữ hàng cho nó); kho mở kiện thì bỏ dòng chờ bỏ và gỡ cờ cùng lần.
- Cờ tự gỡ, không cần kho thao tác: kiện giữ lại được hàng; hoặc mọi SKU kiện đang giữ có tồn thực không còn nhỏ hơn đang giữ; hoặc kiện rời nhóm đã đóng (bàn giao, sàn báo rời kho, huỷ). Hai cách đầu không áp khi kiện đang có báo thất lạc chờ xác nhận (`lostReport` khác null): cờ, người báo và mã khiếu nại giữ nguyên tới khi người thứ hai xử lý báo cáo (`confirm-lost`) hoặc kho mở kiện, vì báo thất lạc cần người thứ hai duyệt.
- ~~Kiện `awaiting_pickup` mang cờ này chưa mở được (`open` trả 409 `invalid_transition`) tới khi làm phần sàn chia lại kiện của commerio-backend#238.~~ (mở được từ commerio-backend#238 PR 3, mục bổ sung dưới.)

Bổ sung ở commerio-backend#238, sàn chia lại kiện (PR 3, 18/11/2026; `25` mục 8.1, 8.3):
- `open`, `open_cancel` nhận kiện `awaiting_pickup` **khi có cờ `needs_open`** (mọi mục đích); không cờ vẫn 409 `invalid_transition`. Kiện `awaiting_pickup` mở còn món: về `reserved`, giữ `platformPackageCode`, `trackingCode`, `carrier`; `pack` lần sau không gọi đóng gói của sàn, không ghi đè ba trường đó; `ready` không gọi báo sẵn sàng của sàn, chỉ `packed → awaiting_pickup` (dùng lại vận đơn cũ, in lại nhãn). Sàn đổi mã kiện của kiện đó thì bỏ giữ vận đơn, đóng gói lại gọi sàn như thường.
- Kiện có cờ `needs_open` không báo sẵn sàng (`ready`: 409 `awaiting_open`) và không quét bàn giao (`hand-over`: `failed[].code = awaiting_open`): mở kiện trước. Kiện chờ thay cũng vậy, kể cả khi sàn đã đẩy nó sang `packed`/`awaiting_pickup`: mở kiện cũ trước (hàng còn trong kiện cũ). Nhóm gói có kiện chờ thay: `ready` 409 `package_group_not_ready`. Kiểm sau `version` và máy trạng thái.
- Sàn chia lại kiện đã đóng: kiện cũ giữ nguyên trạng thái, vẫn giữ hàng, các món chuyển đi thành dòng chờ bỏ, cờ `needs_open` với `openPurpose = resplit`. Mục đích mở: `resplit` thắng `edit`, `stocktake`; `cancel` thắng `resplit` (sàn huỷ cả kiện, hay huỷ cả đơn khi mọi món đã sang kiện thay: đơn mang cờ `cancelling` tới khi kho mở kiện cũ). Kiện mới theo sàn mang `replaces`, ở `backordered`, chưa giữ phần hàng còn trong kiện cũ tới khi kho mở kiện cũ (sàn báo kiện mới đã đóng gói thì kiện mới theo trạng thái sàn); món của kiện mới lấy từ kiện chưa đóng thì giữ ngay. Mở kiện cũ: mọi dòng chờ bỏ thì `open_cancel` (không gọi repack), đơn không khép; còn món (sàn giữ mã cũ cho phần còn lại) thì gọi repack như kiện sửa, trừ kiện giữ vận đơn; kiện thay giữ hàng ngay.
- Sàn báo kiện rời kho khi còn cờ `needs_open` (kho chưa dỡ): cờ gỡ; mục đích `cancel`, `edit`, `resplit` thì bật `needs_attention` với ghi chú "Sàn báo kiện rời kho khi còn chờ dỡ kiện về kệ" (đã có Cần xử lý thì giữ ghi chú cũ), `stocktake` gỡ im. Bàn giao trừ mọi món của kiện, kể cả món chờ bỏ.
- Sàn chia lại kiện đã bàn giao: kiện bật `needs_attention` với ghi chú "Sàn chia lại kiện đã bàn giao". Phần sàn chia lại mà app không tự xử lý (kiện đã bàn giao, sàn gộp món vào mã kiện cũ, một món ở hai mã kiện): đơn bật Cần xử lý với ghi chú "Sàn chia lại kiện, app chưa tự xử lý được" (trước đây "Sàn chia lại kiện khác lần trước", bật cả khi app tự xử lý được).

Bổ sung ở commerio-backend#237 PR 2, đổi ghép SKU đã có đơn dùng (19/11/2026; `25` mục 8.1, E107; mục 18.3 `listings/match`):
- Kiện đã đóng gói khi đổi ghép: dòng kiện, dòng đơn giữ ghép cũ, dòng mang `remapPending`, kiện bật `needs_open` với `openPurpose = remap` (kiện đang chờ mở `stocktake` thì đổi sang `remap`; đang `cancel`, `edit`, `resplit` thì giữ mục đích, dấu trên dòng giữ việc đổi ghép). Kiện đi như mọi kiện có cờ: tab `needs_open`, `ready` 409 `awaiting_open`, quét bàn giao `awaiting_open`, `open` nhận cả `awaiting_pickup` (giữ vận đơn), không là ứng viên phân hàng (không giữ biến thể mới cho hộp còn món cũ).
- Thứ tự mục đích: `cancel` thắng mọi mục đích; `resplit` thắng `edit`, `remap`, `stocktake`; `remap` thắng `stocktake`; `edit` không thay và không bị `remap` thay. Mục đích khác bị gỡ mà kiện còn đóng và còn dòng `remapPending` (vd kiện thay được lấy trước khi dỡ kiện cũ): mục đích thành `remap`, không gỡ cờ.
- Đổi ghép về như cũ khi kiện còn đóng: bỏ dấu của dòng đó; không còn dòng nào có dấu thì mục đích `remap` thành `stocktake` và xếp lượt phân hàng, lượt phân hàng gỡ cờ khi đủ điều kiện như kiện kiểm kê (không gỡ khi còn dòng chờ bỏ hay báo thất lạc chờ xác nhận).
- Sàn báo kiện rời kho khi còn `remap`: như `cancel`, `edit`, `resplit` (gỡ cờ, bật `needs_attention` "Sàn báo kiện rời kho khi còn chờ dỡ kiện về kệ"); trừ tồn theo biến thể cũ, dòng giữ ghép cũ.
- `open` kiện đơn sàn (có cờ hay không): so dòng sống với ghép SKU hiện hành của gian hàng, áp phần lệch (nhả biến thể cũ, giữ biến thể mới, ghi dòng kiện và dòng đơn), gỡ cờ `remap`, xoá mọi dấu (`open_cancel` cũng xoá dấu); SKU mà ghép hiện hành là chưa ghép (listing đã gỡ, chỉ còn ghép chờ duyệt) thì dòng giữ ghép đang có. Dòng chờ thay của kiện thay (#238) giữ ghép cũ tới khi hết chờ, rồi bấm ghép lại để áp. Lịch sử kiện thêm dòng `remap` (lý do "Mở kiện: áp ghép SKU …") sau `open`. Đổi ghép làm đổi dấu của kiện giữa lúc mở thì `open` trả 409 `version_conflict`.
- Lịch sử kiện ghi `remap` (`from = to`) khi đổi ghép chạm kiện; kiện đã đóng chỉ đánh dấu thì lý do kết thúc bằng ": chờ dỡ kiện". `remap` không phải thao tác người dùng gọi.

Bổ sung ở commerio-backend#238 (15/11/2026):
- Kiện trước bàn giao (`backordered` … `awaiting_pickup`) mà sàn báo `lost`: xử lý như nhảy cóc, bù bàn giao (trừ tồn một lần, không đủ hàng thì bàn giao bắt buộc) rồi `lost`, `lost_source = marketplace`, phát `package_shipped` và `package_lost`. Thay câu "vẫn gắn cờ" ở mục bổ sung của #199 phần c bên dưới.
- Sàn báo mất ghi lịch sử `platform_lost`; kho đã báo trước thì `package_lost` mang mã khiếu nại của kho.
- Các cột thất lạc của kiện chỉ có nghĩa khi kiện đang chờ xác nhận hoặc đang `lost`: kiện rời `lost` (sàn kéo lại, `found`) thì xoá; kiện sang trạng thái không còn báo mất được (`delivered`, `returned`, `reserved`, `cancelled`) thì báo cáo đang treo bị xoá, `lostReport` về null. Hồ sơ nằm ở `statusHistory` (`reason` = "Mã khiếu nại …", `selfApproved`).
- `lostReport` trả `{ by: { id, name }, at, claimCode }` khi kiện có báo cáo; chi tiết đơn của sales chưa điền `by.name`.

Bổ sung ở commerio-backend#199 phần c (10/11/2026):
- Kiện trước bàn giao (`backordered` … `awaiting_pickup`) mà sàn báo `delivery_failed` hoặc `returning`: bù bàn giao (trừ tồn một lần, không đủ hàng thì bàn giao bắt buộc) rồi áp, phát `package_shipped` và (nếu `delivery_failed`) `package_delivery_failed`. ~~Sàn báo `lost` từ trước bàn giao vẫn gắn cờ.~~ (đổi ở commerio-backend#238: bù bàn giao rồi `lost`.)
- Sàn báo hoàn xong (Lazada `shipped_back_success`, `returned`) thì kiện ở `returning` chờ kho quét (`receive-return`); không tự sang `returned`, không phiếu kiểm hàng hoàn. Kiện đã `returned` (kho quét trước) thì bỏ qua sàn báo hoàn trễ, không cờ.
- Lazada nhận biết giao không thành qua `cancel_return_initiator = cancellation-failed Delivery` của món (`cancelKind = 'failed_delivery'`): kiện đã rời kho sang `returning`; mọi món của đơn như vậy thì đơn giữ trạng thái, bật cờ `platform_cancelled`, không huỷ.
- Mốc `handed_over_at`, `pickup_confirmed_at`, `delivered_at` và lý do giao thất bại lấy theo hành trình của sàn khi có (Lazada `/logistic/order/trace`), không thì là giờ đồng bộ.

Bổ sung ở commerio-backend#205 (14/11/2026, tách kiện; spec ở repo backend `docs/superpowers/specs/2026-11-14-205-tach-kien-design.md`):
- Body `split`: `parts` 1–20 phần, mỗi phần 1–200 dòng, `variantId` không lặp trong một phần, `quantity` nguyên dương. Mỗi phần thành một kiện mới mang mã kiện app mới; kiện cũ giữ phần còn lại. Chọn dòng theo thứ tự dòng của kiện; đơn tay có dòng số lượng lớn hơn 1 thì chuyển một phần dòng.
- Lỗi theo trường (422 `validation_failed`): `errors["parts.<i>.<j>.variantId"]` "SKU không có trong kiện"; `errors["parts.<i>.<j>.quantity"]` "Vượt số lượng trong kiện" (tính tổng qua các phần); `errors.parts` "Kiện cũ phải còn ít nhất một món" (dòng chưa ghép SKU ở lại kiện cũ và được tính là món).
- Thứ tự kiểm: kiện có (404, kể cả công ty khác, id sai dạng) → trạng thái (409 `package_sealed`, hoặc `invalid_transition` kèm `current`) → `version` (409 `version_conflict` kèm `current`) → `splitLevel` (`none`: 422) → `parts` (422) → riêng `sku`: đơn đã có từ hai kiện chưa huỷ (422 `split_not_supported`), dòng thiếu mã đơn hay mã món sàn (409 `item_not_packable`) → gọi sàn.
- Hàng đã giữ đi theo dòng, không gọi cổng tồn: kiện `reserved` tách ra thì mọi kiện con `reserved`, tổng đang giữ của SKU không đổi, không phát `allocation_done`. Kiện `backordered` tách ra thì chạy lượt phân hàng cho SKU của các kiện con: kiện đủ hàng sang `reserved` (mũi tên `hold`), phát `allocation_done`. Gian hàng chờ kiểm kê đầu kỳ vẫn tách được, các kiện con không giữ hàng.
- Tách không là mũi tên của máy trạng thái: kiện mới ghi lịch sử `create` (người tách, lý do "Tách từ <mã kiện cũ>") và phát `package_status_changed` với `from: null`; kiện cũ ghi `split` với `from = to`, lý do liệt kê mã kiện mới.
- `sku` (TikTok): gọi sàn một lần, nhóm đầu là phần ở lại kiện cũ, rồi từng kiện mới theo thứ tự `parts`; mã kiện sàn trả về ghi lên kiện cũ và các kiện mới theo thứ tự đó. Bước ghi sau khi sàn đã tách không so `version` (lượt kéo đơn vừa cập nhật vận đơn không làm lỡ lần ghi); kiện đã đóng gói hoặc đổi dòng trong lúc gọi sàn thì 409 `version_conflict` và kiện cũ bật Cần xử lý "Sàn đã tách kiện, app chưa ghi được: kiểm lại kiện trên sàn". Chỉ tách khi kiện là kiện chưa huỷ duy nhất của đơn, tới khi thử trên shop thử cho thấy sàn nhận nhóm chỉ phủ một phần đơn.
- `unit` (Lazada) và đơn tay: không gọi sàn, kiện mới không có mã kiện sàn. Lượt kéo đơn gom món chưa có mã kiện sàn theo kiện app đang chứa món, nên cách chia của app giữ nguyên, không bật "Sàn chia lại kiện"; món của hai kiện app về chung một mã kiện sàn thì vẫn bật.
- Dãy mã kiện `KH-` có thể có lỗ khi bước ghi lỗi (mã xin trước bước ghi).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/fulfillment/packages` | `fulfillment.order.process` | `tab` (`backordered, reserved, packed, awaiting_pickup, shipping, delivery_failed, returning, needs_open`; mặc định `reserved`), `search` (mã kiện, mã đơn, mã vận đơn), `source`, `shopId`, phân trang | `Page<PackageSummary> & { counts: Record<tab, number> }`. Tab `reserved` chỉ gồm kiện của đơn `processing`; sắp theo `ship_by` tăng dần, null cuối, rồi mã kiện; `counts` theo `search`, `source`, `shopId`, không theo `tab` |
| GET | `/fulfillment/packages/:id` | `fulfillment.order.process` | | `Package` |
| GET | `/fulfillment/pick-list` | `fulfillment.order.process` | `ids` (UUID phân cách bằng dấu phẩy, 1..200, không trùng), bỏ trống lấy tối đa 500 kiện tab Cần đóng gói | `{ items: { variantId: uuid hoặc null, untracked, sku, productName, attributesLabel, quantity, packageCount }[], packageCount, truncated }`. Gộp dòng đã ghép theo biến thể (SKU, tên, thuộc tính của biến thể app), dòng chưa ghép hoặc "không quản tồn" theo SKU sàn. Bỏ qua mã kiện không có trong công ty |
| POST | `/fulfillment/packages/:id/pack` | `fulfillment.order.process` | `{ version, lines: { variantId, quantity }[], untrackedLines?: { lineId, quantity }[] }` | `Package`; dòng "không quản tồn" cũng phải quét đủ (`lineId` là `Package.lines[].id`); lệch thì 422 `scan_mismatch`, `errors["lines.<variantId>"]` hoặc `errors["untrackedLines.<lineId>"]` |
| POST | `/fulfillment/packages/:id/ready` | `fulfillment.order.process` | `{ version }` | `Package`. Kiện có cờ `needs_open`, hay kiện chờ thay (`replaces.status` là `packed`/`awaiting_pickup`): 409 `awaiting_open` (commerio-backend#238). Đơn của kiện, hay đơn của kiện cùng nhóm gói, có cờ `cancel_requested` (khách đang xin huỷ): 409 `cancel_requested`, kiểm trước khi gọi sàn; sàn báo khách đang xin huỷ khi app chưa kịp thấy cờ (TikTok `21042061`) cũng 409 `cancel_requested`. Cả hai không bật cờ `label_error` (commerio-backend#239, KH-B07). Kiện giữ vận đơn sau khi mở không gọi sàn |
| POST | `/fulfillment/packages/hand-over` | `fulfillment.order.process` | `{ packages: { id, version }[] }` (1..50) | `{ handedOver: { id, code, issue: { id, number } \| null }[], failed: { packageId, code, detail }[] }`; từng kiện riêng, kiện lỗi không chặn kiện khác. `issue` là phiếu `XK`; null khi kiện chưa có dòng nào ghép SKU (trừ khi ghép muộn), hoặc khi kiện thuộc gian hàng chờ kiểm kê đầu kỳ (hoãn trừ tới khi phiếu đầu kỳ ghi sổ; thêm 09/11/2026, commerio-backend#199 phần b). `failed[].code`: `not_found, version_conflict, already_handed_over, invalid_transition, awaiting_open, internal_error` (`awaiting_open`: kiện có cờ `needs_open` hay kiện chờ thay, mở kiện (cũ) trước; commerio-backend#238) |
| POST | `/fulfillment/packages/:id/undo-handover` | `fulfillment.handover.revert` | `{ version, reason }` | `Package` |
| POST | `/fulfillment/packages/:id/open` | `fulfillment.order.process` | `{ version }` | `Package`. Nhận kiện `packed`, và kiện `awaiting_pickup` có cờ `needs_open` (commerio-backend#238; không cờ: 409 `invalid_transition`). Kiện chưa giữ đủ hàng thì thử giữ lại (422 `insufficient_stock`, 409 `shop_awaiting_stocktake`) |
| POST | `/fulfillment/packages/:id/split` | `fulfillment.order.process` | `{ version, parts: { variantId, quantity }[][] }` | `Order`. Chỉ kiện `reserved`/`backordered` (đã đóng gói: 409 `package_sealed`); kiện cũ còn ít nhất một món; dòng chưa ghép SKU ở lại kiện cũ; kiện mới mang theo hàng đã giữ. Đơn sàn theo `capabilities.splitLevel` (mục 18.4): `unit` (Lazada) chỉ chia trong app, mỗi kiện đóng gói riêng trên sàn; `sku` (TikTok VN) gọi sàn tách trước, phần chia tách đôi cùng một SKU thì 422 `split_not_supported`, sàn từ chối thì 422 kèm câu của sàn, đơn đã có từ hai kiện chưa huỷ thì 422 `split_not_supported`, dòng thiếu mã món sàn thì 409 `item_not_packable`, bước ghi sau khi sàn đã tách không so `version`; `none` thì 422 `split_not_supported` (US-DH-19; chi tiết ở khối "Bổ sung ở commerio-backend#205" trên bảng) |
| POST | `/fulfillment/packages/:id/self-deliver` | `fulfillment.delivery.update` | `{ version }` | `Package` |
| POST | `/fulfillment/packages/:id/delivery` | `fulfillment.delivery.update` | `{ version, action: deliver \| fail \| redeliver \| return, reason? }` | `Package` |
| POST | `/fulfillment/packages/:id/receive-return` | `fulfillment.order.process` | `{ version, code, lines?: { variantId, quantity }[] }`; `code` 1..100: mã kiện hoặc mã vận đơn, không phân biệt hoa thường; `lines` là số kho quét từng món lúc nhận, tuỳ chọn trong giai đoạn chuyển tiếp (mục 15.3; đổi 11/11/2026) | `Package`; kiện sang `returned`, phát `package_returned`. BE gộp `lines` với dòng kiện đã ghép SKU (món vắng: `scanned = 0`; món ngoài kiện: `expected = 0`) rồi gọi `receiveBack` (mục 11.1) kèm người quét: chờ xử lý tăng ngay theo số quét, phiếu kiểm hàng hoàn `KT` nháp có sẵn số quét. Mã không khớp: 422 `package_mismatch` (`errors.code`); kiện không ở `returning` (kể cả quét lần hai): 409 `invalid_transition`; lỗi `lines` theo bảng ở mục 15.3 |
| POST | `/fulfillment/packages/:id/report-lost` | `fulfillment.order.process` | `{ version, claimCode }` (1 đến 100 ký tự sau khi cắt khoảng trắng; ngoài khoảng: 422 `validation_failed`) | `Package` (trạng thái giữ nguyên, cờ `lost_reported`, `lostReport`). Thứ tự kiểm: 404 → trạng thái không báo mất được: 409 `invalid_transition` (kèm `current`) → kiện `packed`, `awaiting_pickup` không có cờ `needs_open`: 409 `not_awaiting_open` → đã báo: 409 `already_reported` → 409 `version_conflict` |
| POST | `/fulfillment/packages/:id/confirm-lost` | `fulfillment.order.process` | `{ version }` | `Package` ở `lost`. Thứ tự kiểm: 404 → chưa báo: 409 `not_reported` → máy trạng thái (`lose` hoặc `lose_on_unload` theo trạng thái): 409 `invalid_transition`, 409 `not_awaiting_open`, cùng người báo: 409 `second_person_required` (trừ ngoại lệ tự duyệt mục 14.1) → 409 `version_conflict`. Phát `fulfillment.package_lost` |
| POST | `/fulfillment/packages/:id/found` | `fulfillment.order.process` | `{ version, lines?: { variantId, quantity }[] }`; `lines` như `receive-return` (đổi 11/11/2026) | `Package`. BE gộp `lines` với dòng kiện rồi gọi `receiveBack` như `receive-return`. Lỗi `lines` theo bảng ở mục 15.3 |

Mọi route kiện kiểm `version` (409 `version_conflict` kèm `current`) và trả 409 `invalid_transition` khi sai trạng thái, như mục 14. Mã lỗi mới FE đã có câu báo: `already_handed_over, order_not_processing, self_delivery, carrier_delivery, scan_mismatch, package_mismatch, package_sealed, already_reported, not_reported, package_group_not_ready`. Lỗi 409 `package_group_not_ready` có `detail` liệt kê các kiện trong nhóm chưa sẵn sàng. Mới (02/11/2026): `handover_confirmed_by_platform` (409, huỷ bàn giao nhầm khi sàn đã xác nhận lấy hoặc kiện không vào `in_transit` do kho quét).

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
| GET | `/sales/orders/:id/cancel-reasons` | `sales.order.cancel` | | `{ items: { id: string, label: string }[] }`. BE gọi validate của sàn với mọi món chưa huỷ (không gửi món sàn đã huỷ); sàn không cho huỷ thì 409 `marketplace_rejected` kèm `platformMessage`. Đơn đang có cờ `cancelling`: 409 `invalid_transition`, không gọi sàn (commerio-backend#417). Đơn tay: 422 `not_allowed_for_source` |
| POST | `/sales/orders/:id/platform-cancel` | `sales.order.cancel` | `{ version, reasonId }` | `{ order, pendingOpen }` như 19.1. Gửi huỷ mọi món chưa huỷ. Đơn mang cờ `cancelling` tới khi sàn huỷ mọi món (còn kiện đã đóng gói thì tới khi kho mở hết). Đơn đang có cờ `cancelling` (lệnh huỷ đang chờ, hay sàn đã huỷ cả đơn mà còn kiện chờ mở): 409 `invalid_transition`, không gọi sàn (commerio-backend#417). `reasonId` không có trong danh sách: 422 `errors.reasonId` |
| POST | `/sales/orders/:id/cancel-request` | `sales.order.cancel` | `{ version, decision: 'accept' \| 'reject', rejectReasonId? }` | `Order`. Chỉ khi đơn có cờ `cancel_requested` (khách xin huỷ), không thì 409 `invalid_transition`. `accept`: món khách xin huỷ (dòng chưa huỷ có `cancelInitiator = buyer`) phủ mọi món chưa huỷ, hay sàn không ghi món nào (TikTok VN chỉ huỷ cả đơn), thì đi như huỷ (cờ `cancelling`, `cancelReason` là lý do khách); khách chỉ xin huỷ một phần món (Lazada huỷ theo món) thì là huỷ dòng (`25-vong-doi-ly-tuong.md` mục 8.3): chỉ bỏ cờ `cancel_requested`, không `cancelling`, không `cancelReason` (commerio-backend#417). `reject` bỏ cờ. Đơn TikTok bắt buộc `rejectReasonId` khi `reject` (thiếu: 422 `errors.rejectReasonId`); đơn Lazada bỏ qua trường này (thêm 13/11/2026, commerio-backend#227). Id lý do không còn trong danh sách sàn thì sàn từ chối, trả 409 `marketplace_rejected`; FE chỉ gửi id lấy từ danh sách vừa tải (thêm 15/11/2026, commerio-backend#227) |
| GET | `/sales/orders/:id/cancel-reject-reasons` | `sales.order.cancel` | | `{ items: { id, label }[] }` (giống `cancel-reasons`; sửa 15/11/2026, commerio-backend#227): lý do từ chối huỷ do sàn quy định, dùng cho `rejectReasonId` ở dòng trên (thêm 13/11/2026, commerio-backend#227). 409 `invalid_transition` khi đơn không có yêu cầu huỷ của người mua đang chờ; 422 `not_allowed_for_source` với đơn tạo tay; 409 `marketplace_rejected` khi sàn không cho từ chối (thêm 15/11/2026, commerio-backend#227) |
| PUT | `/sales/orders/:id/invoice-number` | `sales.order.create` | `{ version, invoiceNumber }` (≤ 50 ký tự) | `Order` |
| GET | `/fulfillment/packages/:id/carriers` | `fulfillment.order.process` | | `{ items: { code, name, isDefault }[] }`. Kiện đơn tay, kiện TikTok hoặc Lazada tự chọn nhà vận chuyển (`TFS`): `{ items: [] }` |
| GET | `/fulfillment/packages/documents` | `fulfillment.order.process` | `ids` (phẩy, 1..50), `kind` (`awb`) | Một tệp PDF gộp nhiều kiện, gian hàng và sàn (mục 1.1 R10). In được kiện có mã kiện sàn **và** mã vận đơn (sàn đã cấp vận đơn), không xét trạng thái: Lazada từ lúc đóng gói, TikTok sau khi báo giao. Kiện thiếu một trong hai: 409 `document_not_ready`, `detail` liệt kê mã kiện, không gọi sàn. Kiện người bán tự giao của Lazada (SOF): 409 `document_not_supported` (commerio-backend#239, smoke 19/11/2026, KH-B03) |

Thay đổi kiểu dữ liệu:
- `Order` thêm `invoiceNumber: string | null`. `rawMarketplaceStatus` (đã có) là giá trị gốc của sàn, ví dụ `ready_to_ship`, `lost_by_3pl`; chỉ để hiện (R11).
- `Package` thêm `carrier: { code, name } | null`.
- `POST /fulfillment/packages/:id/pack` thêm `carrierCode`. Đơn sàn cần nhà vận chuyển mà thiếu: 422 `errors.carrierCode`.
- `open` chỉ gọi đóng gói lại (repack) với kiện `packed` đã có `platformPackageCode` và sàn hỗ trợ, không giữ vận đơn (kể cả kiện mở để chia lại mà còn món). Kiện `awaiting_pickup` giữ vận đơn theo `25` §8.3 (E115), luồng dỡ kiện ở commerio-backend#238 (mục bổ sung PR 3 ở bảng thao tác kiện).

Mã lỗi sàn đổi sang mã app (R8), đều 409:

| `code` | `platformCode` | FE báo |
|---|---|---|
| `package_status_not_allowed` | Lazada `700000`; TikTok `21023059`, `21042102` | Sàn không cho thao tác ở trạng thái hiện tại của kiện, tải lại để xem trạng thái mới |
| `item_not_packable` | `700026` | Có món sàn không cho đóng gói (đã huỷ hoặc đang xin huỷ) |
| `rts_package_not_found` | `30012` | Sàn không thấy kiện để báo sẵn sàng giao, đóng gói lại rồi thử lại. App chưa có mã kiện sàn (TikTok đơn còn chờ sàn duyệt) cũng trả mã này, không gọi sàn: "Sàn chưa cấp mã kiện cho đơn này (đơn còn chờ sàn duyệt). Bấm Kéo đơn ngay rồi thử lại" (FE hiện `detail`; TRA-B06) |
| `document_not_ready` | TikTok `21042104`, `21023035`, `11034037` | Kiện chưa có mã kiện sàn, chưa được báo giao hoặc ĐVVC đang tạo tệp. Nếu sàn đang tạo tệp, thử lại sau ít phút |
| `cancel_requested` | TikTok `21042061` (báo sẵn sàng giao) | Khách đang xin huỷ đơn, chờ Sale trả lời yêu cầu huỷ |
| `document_not_supported` | Lazada `50008`, chỉ ở in vận đơn (`50008` có thể là mã chung "không hỗ trợ thao tác" nên không đổi ở pack, RTS, repack) | Sàn không cấp vận đơn cho kiện người bán tự giao (SOF), in phiếu giao của shop |

## 20. Yêu cầu trả (FE#60, sơ đồ D3; đề xuất 28/10/2026)

Yêu cầu trả gắn với dòng đơn và kiện đã giao; trả một phần được, đơn đã hoàn tất vẫn nhận yêu cầu. Đơn sàn: yêu cầu do sàn đẩy về (Shopee Returns API, Lazada reverse order), không lập tay. Đơn tạo tay: Sale lập tay (ngoài MVP, `27-user-story.md` mục 7; route `POST /returns` giữ cho sau MVP). Yêu cầu còn mở (`requested`, `awaiting_return`, `received`) thì đơn mang cờ `return_requested` và chưa hoàn tất.

Quyền mới: `sales.return.view` (Sale, Kho), `sales.return.process` (Sale). Quét nhận hàng trả dùng `fulfillment.order.process`. Giá vốn giảm theo phần bán lại chỉ trả về khi có `inventory.cost.view`, không có thì `null`.

Loại yêu cầu `kind: 'return' | 'refund'` (có ở `ReturnRequestSummary` và `ReturnRequest`; ghi 08/12/2026 theo code đã có từ commerio-backend#202, FE#502): `return` là khách gửi trả hàng rồi mới hoàn tiền; `refund` là chỉ hoàn tiền, khách giữ hàng (Lazada `request_type = ONLY_REFUND`, TikTok `return_type = REFUND`). Yêu cầu `refund` không có bước chấp nhận trả hàng: ở `requested` chỉ có `refund_only` (hoàn tiền) hoặc `reject` (từ chối hoàn tiền). FE ẩn nút theo cùng điều kiện ở bảng dưới, không chờ BE báo lỗi.

| Thao tác | Từ | Sang | Quyền / điều kiện | Ghi chú |
|---|---|---|---|---|
| `accept` | `requested` | `awaiting_return` | `sales.return.process`; chỉ yêu cầu `kind = 'return'` (`kind = 'refund'`: 409 `refund_only_request`) | Sàn: `ACCEPTED` |
| `reject` | `requested` | `rejected` | `sales.return.process`, bắt buộc lý do | Sàn: `SELLER_DISPUTE`. Yêu cầu `kind = 'refund'` là từ chối hoàn tiền, lý do theo danh sách `refuse-refund` (mục 20.1) |
| `refund_only` | `requested` | `refund_only` | `sales.return.process` | Hoàn tiền, khách giữ hàng |
| `platform_reopen` | `rejected` | `awaiting_return` | `sales.return.process`, chỉ yêu cầu từ sàn (`not_marketplace`) | Ghi nhận sàn xử cho khách (JUDGING) |
| `platform_refund` | `rejected` | `refund_only` | như trên | |
| `receive` | `awaiting_return` | `received` | `fulfillment.order.process` | Qua quét nhận; chờ xử lý tăng theo số quét, sinh phiếu kiểm hàng hoàn (mục 15) với `source = { type: 'return_request' }`. Khách gửi trả **nhiều kiện**: kiện đầu đưa yêu cầu sang `received`; kiện sau quét thêm vào phiếu kiểm hàng hoàn còn nháp của yêu cầu, phiếu đã ghi sổ thì đi như kiện không khớp (`25-vong-doi-ly-tuong.md` mục 9). Kiện sau không gọi `POST /returns/receive` (yêu cầu đã `received`: 409 `return_not_awaiting`): kho tăng `scanned` trên phiếu nháp bằng `PUT /inventory/documents/:id`, chờ xử lý đổi đúng phần chênh (đổi 11/11/2026) |
| `no_show` | `awaiting_return` | `closed` (`closeResult = no_show`) | `sales.return.process`, bắt buộc lý do | Không hoàn tiền |
| `close` | `received` | `closed` (`closeResult = inspected`) | hệ thống | Khi phiếu kiểm hàng hoàn ghi sổ; ghi `resellQty` |
| `buyer_cancel` | `requested`, `awaiting_return` | `closed` (`closeResult = buyer_cancelled`) | hệ thống (sàn) | Khách rút hoặc sàn tự đóng; không đổi tồn |

Tiền: `refundAmount` = Σ số trả × đơn giá; `refunded` đúng khi `refund_only`, hoặc khi đóng do kiểm hàng hoàn. Sàn có bước đồng ý hoàn tiền sau kiểm hàng (Lazada, TikTok) thì chỉ đúng khi sàn xác nhận đã hoàn tiền (Lazada: mọi dòng đơn ngược `REFUND_PENDING` hoặc `REFUND_SUCCESS`; TikTok: `return_status` `RETURN_OR_REFUND_REQUEST_SUCCESS` hoặc `RETURN_OR_REFUND_REQUEST_COMPLETE`); lúc đó mới phát `sales.return_refunded` (Thành chốt 24/11/2026, commerio-backend#437). `resellCost` = Σ min(bán lại, số trả) × giá vốn bình quân lúc lập yêu cầu. Phí trả hàng của sàn ghi ở sổ thu chi (mục 21). Sổ chỉ ghi hoàn tiền (`customer_refund`) tới mức doanh thu đã ghi của các dòng trả; vượt thì phần dư không ghi và yêu cầu bật `needsAttention` (`25-vong-doi-ly-tuong.md` mục 10.1, E174; commerio-backend#355).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/returns` | `sales.return.view` | `status`, `search` (mã yêu cầu, mã đơn, tên khách, mã vận đơn chiều về, mã đơn sàn; hai mã sau thêm 08/12/2026, commerio-backend#363), `source`, `orderId`, `sort` (`created` mặc định: mới tạo trước; `respond_by`: hạn trả lời gần nhất trước, không có hạn xếp sau; thêm 20/11/2026, commerio-backend#392), phân trang | `Page<ReturnRequestSummary> & { counts: Record<ReturnStatus, number> & { unmatched } }` |
| GET | `/returns/:id` | `sales.return.view` | | `ReturnRequest` (dòng kèm kiện, `inspection`, `money`, `statusHistory`) |
| GET | `/returns/returnable` | `sales.return.process` | `orderId` | `ReturnableLine[]`: đã giao trừ phần đã nằm ở yêu cầu khác (bị từ chối, khách rút thì không tính) |
| POST | `/returns` | `sales.return.process` | `{ orderId, reason, lines: { variantId, quantity }[] }` | `ReturnRequest` (201). Đơn sàn: 422 `marketplace_return`; vượt: 422 `return_exceeds_delivered`, `errors["lines.<i>.quantity"]` |
| POST | `/returns/:id/:action` | theo bảng | `{ version, reason? }`; `action` ∈ `accept, reject, refund-only, platform-reopen, platform-refund, no-show` | `ReturnRequest`; sai trạng thái 409 `invalid_transition`; lệch `version` 409 `version_conflict` kèm `current` |
| POST | `/returns/receive` | `fulfillment.order.process` | `{ code, note?, lines?: { variantId, quantity }[] }`: `code` là mã yêu cầu, mã vận đơn chiều về, mã đơn hoặc mã đơn sàn; `lines` là số kho quét từng món lúc nhận, món chưa xác định được SKU thì không đưa vào. Mã khớp yêu cầu ở `awaiting_return` thì `lines` **bắt buộc** (hết giai đoạn chuyển tiếp, commerio-backend#363): thiếu thì 422 `validation_failed` `errors.lines`, không lập phiếu; `[]` là chưa nhận được món nào (phiếu kiểm ghi thiếu cả). Kiện nhận như kiện không khớp thì vẫn tuỳ chọn (mục 15.3; đổi 11/11/2026, 08/12/2026) | `{ kind: 'matched', request }` hoặc `{ kind: 'unmatched', parcel }`. Khớp yêu cầu: BE gộp `lines` với dòng yêu cầu (món vắng: `scanned = 0`; món ngoài yêu cầu: `expected = 0`) rồi gọi `receiveBack` (mục 11.1) kèm người quét: chờ xử lý tăng ngay theo số quét, phiếu kiểm hàng hoàn nháp có sẵn số quét. Không khớp: lưu kiện và dòng của nó, gọi `receiveBack` nguồn `unmatched_parcel` (đoạn dưới bảng). Mã khớp yêu cầu mà không yêu cầu nào ở `awaiting_return` (đổi 20/11/2026, theo `25-vong-doi-ly-tuong.md` mục 9): có yêu cầu `received` (phiếu kiểm hàng hoàn còn nháp) thì 409 `return_not_awaiting` kèm `current`, kho quét thêm vào phiếu nháp; yêu cầu ở `requested`, `rejected`, `refund_only` hoặc `closed` thì nhận như kiện không khớp (`{ kind: 'unmatched', parcel }`), ghi chú kiện nêu mã và trạng thái yêu cầu. Yêu cầu sau đó sang `awaiting_return` (người bán chấp nhận, sàn phân xử lại) thì gắn kiện bằng `attach`. Lỗi `lines` theo bảng ở mục 15.3. Không khớp: luôn lập phiếu, chưa rõ SKU thì phiếu không dòng. Yêu cầu chưa ghép SKU mà không quét món nào: 422 `validation_failed` `errors.lines` (12/11/2026) |
| GET | `/returns/unmatched` | `sales.return.view` | `status` (`open, attached, dismissed`) | `UnmatchedParcel[]` |
| POST | `/returns/unmatched/:id/attach` | `fulfillment.order.process` | `{ version, returnRequestId }` | `UnmatchedParcel`; yêu cầu sang `received` không quét lại; phiếu kiểm hàng hoàn của kiện chuyển sang nguồn là yêu cầu (`receiveBack` nguồn `return_request` kèm `meta.fromUnmatchedParcelId`, `expected` theo dòng yêu cầu, `scanned` theo dòng của kiện), không cộng chờ xử lý lần hai (đã cộng lúc nhận kiện; đổi 11/11/2026). Phiếu của kiện đã ghi sổ: không đổi số, phát `inventory.return_inspected` theo đơn của yêu cầu để yêu cầu đóng. Phiếu của kiện đã huỷ hoặc bị từ chối: lập phiếu mới cho yêu cầu (12/11/2026, commerio-backend#202). Yêu cầu chưa ở `awaiting_return`: 409 `return_not_awaiting`. Kiện đã xử lý: 409 `parcel_resolved` |
| POST | `/returns/unmatched/:id/dismiss` | `fulfillment.order.process` | `{ version, reason }` | `UnmatchedParcel`. Hàng đã cộng lúc nhận vẫn ở chờ xử lý; phiếu kiểm hàng hoàn của kiện vẫn mở để kho xử lý (bán lại, hỏng, trả NCC) (đổi 11/11/2026) |

Kiện không khớp nằm ở khu chờ xử lý và sinh việc `return.unmatched` (hạn 24 giờ, nhóm Giao vận). Yêu cầu mới sinh việc `return.requested` (hạn 2 ngày).

Nhận kiện không khớp (đổi 11/11/2026; `25-vong-doi-ly-tuong.md` mục 9): kho nhận vào chờ xử lý kèm cờ Cần xử lý. Món đã rõ SKU (có trong `lines`) cộng chờ xử lý ngay lúc nhận theo số quét: BE lưu dòng vào `unmatched_return_parcel_lines` (`19-mo-hinh-du-lieu.md`) và gọi `receiveBack` nguồn `{ type: 'unmatched_parcel', id }`, mọi dòng `expected = scanned` (đổi 11/11/2026: kiện lạ không có số dự kiến để so, phiếu không có phần thiếu nên không đòi người duyệt khác, kho ghi sổ được ngay), sinh phiếu kiểm hàng hoàn nháp. Món chưa rõ SKU không đưa vào `lines`, chưa cộng; cộng khi kho ghi SKU thực nhận trên phiếu. `UnmatchedParcel` thêm `lines: { variantId, quantity }[]` và `inspection: { documentId, number } | null`. Gắn vào yêu cầu (`attach`) và bỏ qua (`dismiss`) theo bảng trên.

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
- `reject` bắt buộc `reasonId` thay cho `reason`. `reasonId` lấy từ `GET /returns/:id/reasons` với `action = reject` khi yêu cầu `kind = 'return'`, `action = refuse-refund` khi `kind = 'refund'`; lý do không có trong danh sách đúng loại: 422 `errors.reasonId` (ghi 08/12/2026, FE#502). Lý do có `requiresImage` mà thiếu ảnh: 422 `errors.attachmentIds`.
- Không thêm action `confirm-delivery`. BE báo sàn theo bước của sàn: sàn có bước "đã nhận" riêng (Lazada `confirmDelivery`) thì báo lúc quét nhận khớp yêu cầu (`POST /returns/receive`); sàn coi "đã nhận" là đồng ý hoàn tiền (TikTok `APPROVE_RECEIVED_PACKAGE`) thì báo sau khi phiếu kiểm hàng hoàn ghi sổ, phiếu có khiếu nại thì không báo và yêu cầu bật `needsAttention` (commerio-backend#392). FE#75 bỏ nút riêng.

`ReturnRequestSummary` thêm `respondBy: string | null` (20/11/2026, commerio-backend#392): hạn người bán phải trả lời của sàn (ISO), `null` khi không chờ người bán (khác `requested`) hoặc sàn không trả hạn. FE hiện trên danh sách và chi tiết, nhắc khi còn dưới 24 giờ.

`ReturnRequestSummary` thêm `returnTrackingCode: string | null` (mã vận đơn chiều về in trên kiện khách gửi trả, trước đây chỉ có ở chi tiết) và `order.externalOrderId: string | null` (mã đơn trên sàn, null với đơn tạo tay) (08/12/2026, commerio-backend#363). Màn quét nhận hàng trả tìm yêu cầu theo mọi mã `POST /returns/receive` nhận: mã yêu cầu, mã vận đơn chiều về, mã đơn, mã đơn sàn; khớp thì bảng hiện các món của yêu cầu với số quét từ 0.

`ReturnRequest` thêm:
- `platform: { reverseStatus, ofcStatus, disputeInProgress: boolean, returnTo: 'warehouse' | 'merchant' | null, respondBy: string | null } | null`, `null` với yêu cầu tạo tay. Giá trị gốc của sàn, chỉ để hiện (R11). `respondBy` (thêm 19/11/2026, commerio-backend#392): hạn người bán phải trả lời của sàn (ISO), `null` khi sàn không chờ người bán hoặc không trả hạn (TikTok trả hạn của sàn; Lazada đọc `sla` của dòng đơn ngược khi yêu cầu còn chờ người bán, commerio-backend#436).
- `rejectReason: { id, label } | null`, `attachments: Attachment[]` (mục 14.3).
- `needsAttention: boolean` (thêm 17/11/2026, commerio-backend#355): cờ Cần xử lý của yêu cầu (cột `return_requests.needs_attention`), bật khi sàn báo hoàn tiền vượt doanh thu đã ghi của các dòng trả (mục 11.3 `flagReturnForReview`).

Yêu cầu huỷ của khách (đơn ngược loại huỷ) **không** vào bảng yêu cầu trả: đơn mang cờ `cancel_requested`, xử lý ở mục 19.3.

## 21. Tiền theo sổ dòng (D4; commerio-backend#116, #117, #118; FE#76, #78, #79) — ĐỀ XUẤT CHỐT 28/10/2026, chờ Khoa xác nhận

Thay mục 12 cũ (hoá đơn, đối soát). Bản nháp dựng từ bản mẫu `Test_UI/site/vd/d41-so-tien.js` … `d44-cau-hinh.js` và `25-vong-doi-ly-tuong.md` §10. Bản đề xuất chốt (Bình, 28/10/2026) đổi tên trường, enum theo CSDL đã duyệt (`19` §3.5, bảng `finance.ledger_entries`, `order_settlements`, `settlement_batches`, `config_versions`) và dùng quyền đã có trong `catalog.ts`. Khoa xác nhận thì bỏ dòng "chờ Khoa xác nhận". Mọi số tiền theo mục 1.1 R2.

**Đổi so với bản nháp:** enum `kind` của sổ, `kind` và `status` của cấu hình theo CSDL; bỏ `code` của dòng sổ, lần đối soát, phiên bản cấu hình (bảng không có số chứng từ, FE hiện theo loại, gian hàng, ngày); không thêm quyền mới, quyền xem theo cách mục 16.1; thêm `withdrawal` vào enum sổ (migration ở #117).

### 21.0 Quyền

| Quyền (đã có) | Vai mẫu | Dùng cho |
|---|---|---|
| `finance.config.manage` | CEO, Admin | Soạn, sửa, chạy thử, gửi duyệt, huỷ phiên bản cấu hình |
| `finance.config.approve` | CEO | Duyệt, trả về, từ chối phiên bản cấu hình |
| `finance.settlement.resolve` | CEO, Admin | Chạy kéo quyết toán, chấp nhận khoản lệch trong ngưỡng, khớp dòng với sao kê ngân hàng |
| `finance.settlement.approve` | CEO | Duyệt chấp nhận khoản lệch vượt ngưỡng |
| `report.dashboard.export` | CEO, Admin | Xuất sổ thu chi ra tệp |

Xem sổ thu chi, lãi theo đơn, trạng thái tiền, lần đối soát, cấu hình, cảnh báo thuế: có ít nhất một quyền `finance.config.*`, `finance.settlement.*` hoặc `finance.invoice.view`. Giá vốn (`cogs`, `cogs_reversal`, lãi gộp) chỉ trả khi có `inventory.cost.view`; thiếu thì là `null` và dòng giá vốn không có trong danh sách (R4).

### 21.1 Sổ thu chi (D4.1)

`LedgerLine`: `id, kind, amount, estimated, replacesId, replacedBy, occurredOn, shopId, orderId, orderCode, packageId, returnRequestId, configVersionId, txnId, externalOrderId, flags, source: { type, id } | null, reason, createdAt, bankMatch: { bankRef, by, at } | null`. `externalOrderId` là mã đơn sàn của khoản quyết toán; `flags` có `unknown_order` khi có mã đơn sàn mà đơn không có trong app (E140: dòng của gian hàng, không lập đơn mới; commerio-backend#250).

- `amount` có dấu: tiền vào dương, ra âm. `occurredOn` là ngày (`YYYY-MM-DD`), không phải thời điểm.
- `replacesId`, `replacedBy`: cặp ở bảng nối `ledger_replacements`; `replacedBy` null khi chưa thay hoặc khi dòng chỉ được thay theo nguồn (sàn quyết toán gộp cả kiện). `estimated` của `cogs`, `cogs_reversal` luôn `false`; `filter=actual` gồm cả giá vốn (thêm 13/11/2026, commerio-backend#231). `txnId`: mã giao dịch sàn của dòng quyết toán, chỉ có ở dòng thực tế.
- `source.type` ∈ `package, return_request, supplier_return, goods_receipt, settlement_batch, manual` (`goods_receipt` thêm 17/11/2026, commerio-backend#357).
- `bankMatch` lưu ở bảng riêng (sổ chỉ thêm, không cập nhật dòng; #117).

`kind` ∈ `revenue, platform_subsidy, shipping_income, shipping_cost, fee_fixed, fee_transaction, fee_service, fee_optional, fee_per_item, withholding_tax, customer_refund, return_fee, lost_compensation, penalty, cogs, cogs_reversal, ads, opex, supplier_payment, supplier_refund, cod_collected, withdrawal, adjustment`. `fee_per_item` là phí cố định mỗi món (`perItemFee` × số món của kiện, `25` mục 6.2). `cogs`, `cogs_reversal` không phải tiền mặt, không cộng vào thực nhận. `withdrawal` là chuyển từ ví sàn về ngân hàng, không vào lãi.

Dòng chỉ thêm, không sửa: số thực tế về thì thêm dòng thực tế và ghi cặp (thực tế, ước tính) vào bảng nối, kể cả khi dòng ước tính ghi sau (thêm 13/11/2026, commerio-backend#231); sai thì thêm dòng `adjustment` (bắt buộc `reason`).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/ledger` | xem | `filter` (`all, estimated, actual, replaced`), `kind`, `shopId`, `orderId`, `from`, `to`, phân trang | `Page<LedgerLine> & { totals: { receivable, platformBalance, withdrawn, committedPurchase } }`; `committedPurchase` là `null` khi BE chưa tính, FE hiện "Chưa tính" thay vì 0 ₫ |
| GET | `/finance/orders/profits` | xem | `from`, `to` (ngày giao), `shopId?`, `costMissing?`, `belowFloor?`, phân trang | `{ items: { orderId, code, shopId, deliveredAt, net, cogs, gross, marginPct, estimated, costMissing, belowFloor }[], totals: { net, cogs, gross, grossSettled, grossEstimated }, total, page, pageSize }`. `grossSettled`, `grossEstimated`: phần `gross` của đơn `estimated = false` và `true`, cộng lại bằng `gross`, `null` như `gross`; FE hiện nhãn "Ước tính" cạnh lãi của đơn `estimated` (thêm 03/12/2026, Thành chốt). `totals` tính trên toàn bộ kết quả lọc, không chỉ trang (`25-vong-doi-ly-tuong.md` mục 10.2: lãi theo đơn). `marginPct` = lãi gộp / thực nhận (%), `null` khi thực nhận ≤ 0 hoặc người xem không có `inventory.cost.view`. `deliveredAt` (ngày giao) = ngày kiện đầu tiên của đơn giao xong. `belowFloor` là cờ Dưới giá thấp nhất thực tế (`25-vong-doi-ly-tuong.md` mục 10.2), cùng nghĩa với tham số lọc `belowFloor`; người không có `inventory.cost.view` vẫn thấy cờ này nhưng không thấy giá vốn, như listing (mục 18.6.7) (thêm 13/11/2026, commerio-backend#231) |
| GET | `/finance/skus/profits` | xem | `from`, `to`, `shopId?`, phân trang | `{ items: { variantId, sku, productName, soldQty, net, cogs, gross, marginPct, costMissing }[], totals, total, page, pageSize, excludedOrders }` (lãi theo SKU, `25` mục 10.2). `excludedOrders`: số đơn bị loại vì có kiện giao mà thiếu dòng hàng; làm tròn theo phần dư lớn nhất trong đơn, tổng các SKU của một đơn bằng lãi theo đơn; đơn có doanh thu dòng hàng 0 gom vào dòng `variantId` null; hoàn tiền chia cho mọi SKU của đơn (chưa có D3 theo dòng hàng) (thêm 15/11/2026, commerio-backend#231). `variantId`, `sku`, `productName` null cho dòng chưa ghép SKU (gộp một dòng); `from`, `to` là ngày giao của dòng hàng; thực nhận của đơn chia theo tỷ lệ doanh thu dòng hàng, `cogs_reversal` chia theo giá vốn; `totals: { net, cogs, gross }` tính trên toàn bộ kết quả lọc; xếp `net` giảm dần; `cogs`, `gross`, `marginPct` null khi không có `inventory.cost.view` (thêm 13/11/2026, commerio-backend#231) |
| GET | `/finance/orders/:orderId/profit` | xem | | `{ net, cogs, gross, estimated: boolean, costMissing: boolean, lines: LedgerLine[] }`. Chỉ tính phần đã giao. `costMissing`: có dòng kiện đã giao không có giá vốn (kiện bàn giao trước thời điểm bắt đầu lấy đơn, §11.2), `cogs` và `gross` thiếu phần đó |
| GET | `/finance/tax-warnings` | xem | | `{ regime, items: { milestone, ytdRevenue, over: boolean }[] }`, mốc 500 triệu và 3 tỷ, cảnh báo từ 90%. Mốc lấy từ phiên bản `tax_rules` đang áp dụng |
| GET | `/finance/ledger/export` | một quyền xem tiền (như `/finance/ledger`) và `report.dashboard.export` | `from`, `to` (`yyyy-mm-dd`, gồm hai đầu, tối đa 366 ngày), `format` (`misa`, mặc định) | Tệp `.xlsx` theo mẫu nhập "Chứng từ nghiệp vụ khác" của MISA AMIS Kế toán, `Content-Disposition: attachment; filename="so-misa-<from>-<to>.xlsx"`; lỗi là Problem Details JSON (R10). Luật ở đoạn "Xuất sổ cho MISA" dưới bảng |
| GET | `/finance/cash-forecast` | xem | `from`, `to` (ngày; mặc định hôm nay tới 30 ngày sau), `shopId?` | `{ inflow: { date, amount, orderCount }[], outflow: { date, amount, source: 'supplier_request' \| 'ads' \| 'opex' }[], totals: { inflow, outflow, net } }` (`25` mục 10.6; đề xuất 04/11/2026, chốt khi làm). Ngày tiền về dự kiến = hết hạn trả (mục 19, Hoàn tất) + chu kỳ quyết toán của gian hàng |

**Xuất sổ cho MISA** (commerio-backend#232, Thành chốt 24/11/2026). MISA chỉ nhập tệp Excel, mỗi tệp một loại chứng từ, chỉ thêm, không sửa, từ chối số chứng từ trùng; mẫu thật chỉ tải được trong ứng dụng, nên tên cột lấy theo trang trợ giúp của MISA và đổi theo mẫu thật khi có.
- Sheet "Chứng từ nghiệp vụ khác", cột: Ngày hạch toán, Ngày chứng từ (ngày `occurredOn`), Số chứng từ, Diễn giải, Diễn giải (hạch toán), TK Nợ, TK Có, Số tiền (luôn dương), Đối tượng Nợ, Đối tượng Có. Mỗi dòng sổ một chứng từ; doanh thu, hoàn tiền người mua của doanh nghiệp thêm dòng thuế GTGT đầu ra cùng số chứng từ (`outputVatPct` áp ở ngày của dòng). Số chứng từ `CM` + 16 ký tự đầu của id dòng sổ: xuất lại cùng kỳ ra cùng số, MISA từ chối số đã nhập nên không nhập hai lần.
- Chỉ dòng không bao giờ đổi: dòng thực tế và giá vốn (cùng lọc `actual`). Dòng ước tính, kể cả điều chỉnh hồi tố ước tính, sẽ bị số quyết toán thay nên không xuất; doanh thu vào MISA ở ngày quyết toán. Người thiếu `inventory.cost.view` nhận tệp không có dòng giá vốn (R4).
- TK Nợ, TK Có theo bản `account_map` (21.4) đang áp ngày `to`: mỗi loại dòng ghi qua một cặp vai trò, số dương (tiền vào) là (Nợ, Có), số âm đổi bên. Khoản của sàn đối ứng `platformReceivable`; phí sàn, vận chuyển, phí hàng hoàn, quảng cáo vào `sellingExpense` (vận chuyển người mua trả ghi giảm); doanh thu, trợ giá, hoàn tiền người mua vào `revenue`; thuế sàn khấu trừ `withheldTax`; bồi thường thất lạc, điều chỉnh `otherIncome`; phạt `otherExpense`; rút tiền `bank`; giá vốn (`inventory`, `cogs`); chi vận hành (`bank`, `adminExpense`); trả, nhận hoàn NCC (`bank`, `supplierPayable`); COD tự giao (`cash`, `customerReceivable`).
- Mỗi gian hàng là một đối tượng công nợ, ghi ở bên `platformReceivable`: mã `shopObjects[shopId]` của bản `account_map`, không khai thì `<SÀN>-<mã gian hàng trên sàn>` (vd `LAZADA-1001`); gian hàng đã xoá khỏi hệ thống mà còn dòng sổ cũ thì `SHOP-` + 8 ký tự đầu của id. Sheet thứ hai "Danh mục đối tượng" (Mã đối tượng, Tên đối tượng) liệt kê gian hàng có trong tệp, kế toán nhập vào danh mục của MISA trước.
- Lỗi: loại hình ngày `to` không phải `company` 409 `export_not_supported` (hộ kinh doanh, cá nhân ghi sổ đơn, `25` mục 10.5); dòng 0 đồng không có trong tệp (MISA không nhận chứng từ 0 đồng); chưa có bản `account_map` đang áp 409 `account_map_missing`; hơn 50.000 dòng 422 `export_too_large`; sai `from`, `to`, `format` 422 `errors` theo ô.

### 21.2 Trạng thái tiền của đơn (D4.2)

`OrderPayment`: `orderId, orderCode, shopId, status, estimatedTotal, settledTotal, diff (lệch tính từ lần chốt gần nhất), threshold { abs, pct, resolveLimit }, needsCeoApproval: boolean, ceoApproval { by, at } | null, resolved { by, at, reason, selfApproved } | null, feeConfigAuthor { id, name } | null, flags, version, statusHistory`. `flags` có `tax_mismatch` khi tổng thuế khấu trừ sàn trừ trong quyết toán khác tổng app ước tính từ 1 đồng (E135; số sàn trừ là số thật; commerio-backend#250).

| Thao tác | Từ | Đến | Ai |
|---|---|---|---|
| `first_delivered` | `none` | `pending` | hệ thống, kiện đầu tiên giao xong |
| `settle` / `mismatch` | `pending` | `settled` / `mismatch` | hệ thống, sau lô quyết toán |
| `late_adjust` | `settled` | `mismatch` | hệ thống, lệch luỹ kế vượt ngưỡng |
| `cancelled_charged` | `none` | `mismatch` | hệ thống, sàn thu tiền đơn đã huỷ. Đơn chưa huỷ mà quyết toán về trước khi app thấy kiện giao (E139, commerio-backend#247): ghi dòng thực tế, giữ `none`; kiện đầu tiên giao xong (`first_delivered`) thì xét `settled`/`mismatch` ngay theo số đã quyết toán |
| `resolve` | `mismatch` | `resolved` | `finance.settlement.resolve`, bắt buộc lý do, khác người soạn cấu hình phí đang áp dụng cho gian hàng (409 `second_person_required`), trừ ngoại lệ tự duyệt (mục 14.1: người soạn là CEO hoặc công ty một người thì tự chốt được, ghi `resolved.selfApproved` và `statusHistory[].selfApproved`; commerio-backend#249). Lệch vượt `resolveLimit`: người không có `finance.settlement.approve` cần CEO duyệt trước (409 `ceo_approval_required`); CEO tự chốt được, không cần bước duyệt |
| `new_adjust` | `resolved` | `mismatch` | hệ thống |

`ceo-approve` không đổi trạng thái (vẫn `mismatch`), chỉ ghi người duyệt; người duyệt khác người chốt sau đó (CHECK `order_settlements_approver`; người duyệt tự chốt thì bỏ dấu duyệt). Lệch chưa vượt `resolveLimit` thì `ceo-approve` trả 409 `approval_not_needed`; đơn không ở `mismatch` thì 409 `invalid_transition`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/payments` | xem | `status`, `shopId`, phân trang | `Page<OrderPayment> & { counts }` |
| GET | `/finance/payments/:orderId` | xem | | `OrderPayment` kèm `lines: LedgerLine[]` |
| POST | `/finance/payments/:orderId/resolve` | `finance.settlement.resolve` | `{ version, reason }` | `OrderPayment` |
| POST | `/finance/payments/:orderId/ceo-approve` | `finance.settlement.approve` | `{ version }` | `OrderPayment` |

`OrderSummary` và `Order` (mục 19) thêm `paymentStatus` của sổ (`none, pending, settled, mismatch, resolved`), không chặn trạng thái đơn. Đơn `mismatch` thêm cờ `payment_mismatch`. Cờ này không lọc ở danh sách đơn: `GET /sales/orders?flag=payment_mismatch` trả 422; muốn xem đơn lệch thì vào Tài chính › Trạng thái thanh toán (`/finance/payments?status=mismatch`) (thêm 13/11/2026, commerio-backend#234).

### 21.3 Đối soát (D4.3)

`SettlementRun` (bảng `settlement_batches`): `id, shopId, source (api, file), fileId, from, to, status (running, done, failed), lineCount, duplicates, walletDiff, error, createdBy, createdAt`. `walletDiff` = số dư cuối kỳ sàn báo trừ `platformBalance` của sổ (null khi sàn không trả kỳ quyết toán), khác 0 là lệch ví. Mốc kéo của gian hàng chỉ tiến khi lô `done`; chạy lại bỏ trùng theo `txnId` (unique `external_transaction_id`), `duplicates` đếm số dòng bỏ.

Chạy nền (commerio-backend#248, E142): mở lần chạy là gửi việc `finance.settlement_run` (pg-boss, thử 3 lần, mỗi lần tối đa 10 phút). Lượt chưa cuối lỗi thì lần chạy giữ `running` và việc thử lại; lượt cuối lỗi thì lần chạy `failed` kèm `error`, việc hiện ở trang việc nền lỗi (mục 14.5); Admin chạy lại việc đó thì lần `failed` chạy tiếp nếu vẫn là lần mới nhất của gian hàng. Lần `running` không cập nhật quá 1 giờ (tiến trình chết qua mọi lượt) thì lần mở sau đánh nó `failed` và mở lần mới, không trả 409.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/settlement-runs` | xem | `shopId`, phân trang | `Page<SettlementRun>` |
| POST | `/finance/settlement-runs` | `finance.settlement.resolve` | `{ shopId, fileId? }`. `fileId` (tệp báo cáo tải từ Seller Center) dùng khi gian hàng đã ngắt; **MVP chưa làm**: 422 `file_import_unsupported` | 202 `SettlementRun` ở `running` (R12). Đang có lần chạy: 409 `settlement_running`; gian hàng không thuộc công ty: 404 |
| GET | `/finance/bank-matching` | xem | `kind` (`withdrawal, supplier_refund, supplier_payment, lost_compensation`; `supplier_payment` thêm 17/11/2026, commerio-backend#357), `matched` | `Page<LedgerLine>` |
| POST | `/finance/ledger/:id/bank-match` | `finance.settlement.resolve` | `{ bankRef }` | `LedgerLine`. Đã khớp: 409 `already_matched`; dòng ước tính hoặc loại khác bốn loại trên: 422 `not_bank_matchable` |

`Shop` thêm `walletMismatch: boolean` và `walletDiff: string | null`, trả ở `GET /channel/shops`, `GET /channel/shops/:id` và mọi chỗ trả `Shop` (làm trong MVP, đổi 11/11/2026). Cả hai suy từ lần chạy `done` gần nhất của gian hàng có `walletDiff` khác null, không lưu ở gian hàng: `walletDiff` là `walletDiff` của lần đó (`null` khi gian hàng chưa có lần nào như vậy); `walletMismatch = true` khi `walletDiff` khác null và khác 0. Cờ bật khi một lần chạy `done` ra lệch, tắt khi một lần `done` sau có `walletDiff = 0`; lần `running`, `failed` và lần `done` có `walletDiff = null` (sàn không trả kỳ quyết toán) không đổi cờ, gian hàng giữ giá trị của lần `done` gần nhất có số. "Gần nhất" xếp theo ngày cuối kỳ quyết toán (`to`) giảm dần, bằng nhau thì theo `createdAt`: chạy lại một kỳ cũ sau kỳ mới không đổi cờ của kỳ mới hơn (đổi 11/11/2026). Channel đọc qua cổng `walletDiffOf` (mục 11.3). FE hiện nhãn "Lệch ví" trên dòng gian hàng, link tới `/finance/settlements` của gian hàng đó; gian hàng có `walletMismatch = true` vào nhóm "Cần xử lý" (18.7.2).

### 21.4 Phiên bản cấu hình (D4.4)

`FinanceConfig`: `id, kind, shopId (chỉ fee), payload, sourceTemplate: { id, platform, shopType, version } | null (bản dựng từ biểu phí mẫu, 21.6), effectiveFrom, effectiveTo, supersedesId, isCorrection, retroactiveFrom, status, statusReason, createdBy, approvedBy, selfApproved, dryRun { at, rows: { shopId, shopName, feePct, taxPct, listingsRepriced, belowFloor }[], profit30: { now, next } } | null, version, statusHistory`. Ngày là `YYYY-MM-DD`.

`kind` ∈ `fee, tax_regime, tax_rules, mismatch_threshold, min_margin, account_map`. `payload` theo `kind` (Zod kiểm):
- `fee` → `{ fixedPct, transactionPct, servicePct, optionalPct, returnFee, perItemFee?, roundStep?, roundEnding?, categoryRates? }`. Ba trường `perItemFee`, `roundStep`, `roundEnding` cho bộ lọc giá (`25` mục 6.2 bước 2, 4): phí cố định mỗi món, bậc và đuôi làm tròn giá, số đồng nguyên, mặc định 0, 1000, 0; đuôi nhỏ hơn bậc (thêm 17/11/2026, commerio-backend#225)
  - **Hoa hồng theo category sàn** (Thành chốt 22/11/2026 câu 2 của `.claude/issues/luong-san-pham/tra-phi-san.md`; hai sàn tính hoa hồng, phí cố định theo ngành): `categoryRates?: { externalCategoryId: string, path: string, fixedPct: number }[]` (tối đa 500, không trùng `externalCategoryId`; `externalCategoryId` là mã category của sàn của gian hàng, `channel.platform_categories`, sai: 422 `errors["payload.categoryRates.<i>.externalCategoryId"]`; `path` chép lúc lưu để đọc được khi sàn đổi cây). Một dòng áp cho category đó và mọi category con; category của SKU khớp nhiều dòng thì lấy dòng **gần nhất** (tổ tiên sâu nhất). Không khớp dòng nào thì dùng `fixedPct` (hoa hồng mặc định của gian hàng). Chỉ hoa hồng chia theo danh mục; `transactionPct`, `servicePct`, `optionalPct`, `perItemFee`, `returnFee` tính chung cho gian hàng.
  - Category của SKU ở gian hàng: `listings.external_category_id` khi đã lên sàn, không thì category của thông tin sàn của sản phẩm (`channel.product_specs`, 18.5); chưa có thì dùng `fixedPct`. Bộ lọc giá (`25` mục 6.2), `price-quote` (18.9 R1), lần tính giá, phí ước tính ghi sổ khi kiện `delivered` (`25` mục 10.2) cùng dùng một hàm chọn tỷ lệ.
  - `dryRun.rows[].feePct` là tổng phí % theo `fixedPct` mặc định; thêm `categoryCount` (số dòng `categoryRates`).
- `tax_regime` → `{ regime: 'company' | 'household' | 'individual' }`
- `tax_rules` → `{ vatPct, pitPct, outputVatPct, milestones: number[] }`. `vatPct`, `pitPct`: thuế khoán của hộ kinh doanh tính trên doanh thu. `outputVatPct`: thuế suất GTGT đầu ra của doanh nghiệp; doanh thu không thuế = giá bán / (1 + `outputVatPct`/100) (`25-vong-doi-ly-tuong.md` mục 10.2, chốt 02/11/2026). Sổ thu chi ghi đủ giá bán (gồm GTGT); GTGT đầu ra chỉ trừ khi tính lãi, vì sàn trả tiền theo giá bán gồm GTGT, sổ ghi đủ thì số ước tính khớp quyết toán (thêm 13/11/2026, commerio-backend#230). ~~Chờ GVHD trả lời câu hỏi thuế (`19` §7) về số cụ thể~~ Số do từng công ty nhập ở bước 1 của thiết lập ban đầu (`24-flow-mvp-moi.md` mục 6.1), nền tảng không có số mặc định (sửa 09/12/2026)
- `mismatch_threshold` → `{ abs, pct, resolveLimit }`
- `min_margin` → `{ pct }`
- `account_map` → `{ accounts: { platformReceivable, customerReceivable, revenue, outputVat, otherIncome, sellingExpense, adminExpense, otherExpense, withheldTax, cogs, inventory, bank, cash, supplierPayable }, shopObjects?: { [shopId]: string } }` (commerio-backend#232, thêm 24/11/2026): số hiệu tài khoản chi tiết (3–10 chữ số, sai: 422 `errors["payload.accounts.<vai trò>"]`) cho xuất sổ MISA (21.1); `shopObjects` là mã đối tượng riêng của gian hàng (1–30 ký tự chữ không dấu, số, `.`, `-`, `_`). Cấp công ty, không gắn gian hàng; không hồi tố, không ảnh hưởng giá. Không có mặc định của nền tảng: FE gợi ý số theo TT200 (1388, 131, 5111, 33311, 711, 6418, 6428, 811, 3339, 632, 1561, 1121, 1111, 331) khi soạn bản đầu, công ty sửa theo danh mục tài khoản của mình.

Máy trạng thái (khớp enum `config_status`):

| Thao tác | Từ | Đến | Quyền | Ghi chú |
|---|---|---|---|---|
| `submit` | `draft` | `pending_approval` | `finance.config.manage` | Chưa chạy thử: 422 `dry_run_required` |
| `request_changes` | `pending_approval` | `draft` | `finance.config.approve` | Khác người soạn, bắt buộc lý do |
| `approve` | `pending_approval` | `scheduled` | `finance.config.approve` | Khác người soạn (409 `second_person_required`; CEO tự duyệt được, ghi `selfApproved`). Ngày hiệu lực đã qua thì sang thẳng `active` và ghi điều chỉnh hồi tố |
| `reject` | `pending_approval` | `rejected` | `finance.config.approve` | Bắt buộc lý do |
| `cancel` | `draft`, `pending_approval`, `scheduled` | `cancelled` | `finance.config.manage` | Chỉ trước ngày hiệu lực (409 `config_already_effective`) |
| `activate` | `scheduled` | `active` | hệ thống | Việc nền, đúng ngày hiệu lực; phát `finance.fee_config_activated` |
| `supersede` | `active` | `superseded` | hệ thống | Khi bản sau cùng ô có hiệu lực; `effectiveTo` = ngày trước đó. Tên theo `25-vong-doi-ly-tuong.md` mục 10.4 (đổi từ `expire`/`expired` ngày 02/11/2026) |

Trùng ngày hiệu lực với bản khác cùng ô (công ty, loại, gian hàng) mà không phải bản sửa lỗi: 409 `config_overlap`. Chạy thử không ghi sổ; `listingsRepriced`, `belowFloor` là `null` tới khi C2 (#104) có giá theo sàn. BE #118 làm theo bản đề xuất này (`createdBy`, `approvedBy` dạng `{ id, name }`, thêm `createdAt`).

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/configs` | xem | `kind`, `shopId`, `status`, phân trang | `Page<FinanceConfig>` |
| GET | `/finance/configs/:id` | xem | | `FinanceConfig` |
| POST | `/finance/configs` | `finance.config.manage` | `{ kind, shopId?, payload, effectiveFrom, supersedesId?, isCorrection?, retroactiveFrom?, templateId? }`. `templateId` (chỉ `kind = fee`, thêm 22/11/2026): biểu phí mẫu đã chọn (21.6), chỉ để ghi `sourceTemplate`; `payload` vẫn bắt buộc (FE chép số từ mẫu, người bán sửa rồi gửi). Mẫu khác sàn của gian hàng: 422 `errors.templateId` | `FinanceConfig` (201, `draft`) |
| PUT | `/finance/configs/:id` | `finance.config.manage` | `{ version, payload, effectiveFrom }` | `FinanceConfig`; chỉ `draft` |
| POST | `/finance/configs/:id/dry-run` | `finance.config.manage` | `{ version }` | `FinanceConfig` có `dryRun`; không ghi sổ |
| POST | `/finance/configs/:id/:action` | theo máy trạng thái | `{ version, reason? }`; `action` ∈ `submit, approve, request-changes, reject, cancel` | `FinanceConfig` |
| GET | `/channel/listings/pending-prices` | `channel.listing.manage` | `shopId`, phân trang | `Page<{ listing: ChannelListing, shopId, variantId, price, pendingPrice, belowFloor, netReceived, feeWarning, configVersionId }>`: `price` là giá đang bán, `belowFloor` và `netReceived` là của giá chờ; không trả giá vốn |
| POST | `/channel/listings/:id/confirm-price` | `channel.listing.manage` | `{ version }` (`version` của listing) | `ChannelListing`. Giá chờ thành giá đang bán (`priceSource = 'shop'`), bỏ giá ghi đè tay, `priceSync = pending`. Không có bản chờ: 409 `invalid_transition`. Bản chờ dưới giá thấp nhất: 422 `below_floor` (thêm 17/11/2026, commerio-backend#225) |

Bản sửa lỗi (`isCorrection`, bắt buộc `supersedesId`) chỉ thay một bản đang áp dụng hoặc đã hết hiệu lực, chưa có bản sửa lỗi khác (422 `invalid_correction_target`; bản đang chờ hiệu lực thì huỷ rồi soạn bản mới), và phải cùng ngày hiệu lực với bản bị sửa (422 `correction_date_mismatch`). Kiểm lúc tạo, sửa nháp, gửi duyệt, duyệt (thêm 13/11/2026, commerio-backend#230).

**Tạo nhanh** (thêm 09/12/2026). `POST /finance/configs/quick`, quyền `finance.config.manage`. Vào `{ kind, shopId?, payload, templateId? }`; `kind` ∈ `fee, tax_regime, tax_rules` (`shopId`, `templateId` như `POST /finance/configs`). Trong **một giao dịch**, BE đi đúng các bước của máy trạng thái ở trên, không ghi thẳng `status`: tạo `draft` với `effectiveFrom` = hôm nay (giờ Việt Nam) → chạy thử → `submit` → nếu người gọi duyệt được thì `approve` (ngày hiệu lực là hôm nay nên sang thẳng `active`). Mỗi bước ghi lịch sử trạng thái và nhật ký như gọi tay.
- Duyệt được: có `finance.config.approve` **và** được tự duyệt (CEO, hoặc công ty một người; ghi `selfApproved`). Không thì dừng ở `pending_approval`, trả 201 bình thường, không trả 409 `second_person_required`. Wizard thiết lập ban đầu chỉ cho CEO làm bước thuế, phí (mục 23), nên trong wizard luôn sang `active`; người khác gọi ngoài wizard thì bản chờ CEO duyệt như thường.
- Ô đã có bản `active` từ ngày khác: bản mới thay bản cũ từ hôm nay như duyệt thường. Ô đã có bản `active` cùng ngày: tạo bản sửa lỗi của bản đó (luật sửa lỗi ở trên); bản đó đã có bản sửa lỗi thì 409 `config_overlap`.
- Ô có bản `pending_approval`: `payload` (và `templateId`) giống bản đó thì trả 201 với chính bản chờ duyệt, không tạo bản mới (gọi lại an toàn); khác thì 409 `config_pending` kèm `current`.
- Ra: `FinanceConfig` (201). `payload` sai: 422 theo ô như `POST /finance/configs`.
- `tax_rules` vẫn cần đủ bốn trường: FE gửi 0 cho ô không hỏi theo loại hình (doanh nghiệp: `vatPct = pitPct = 0`; hộ, cá nhân: `outputVatPct = 0`) và `milestones: []`.

Sự kiện nội bộ `finance.fee_config_activated` cho C2 tính lại giá; không đi qua SSE.

### 21.5 Số liệu trang Tổng quan (`/report/*`; commerio-backend#333, 20/11/2026)

Đọc thẳng `finance.ledger_entries` mỗi lần gọi, không có bảng dựng sẵn (bảng `insight.daily_channel_summary` đã xoá, `19-mo-hinh-du-lieu.md` mục 3.6). Cùng luật với mục 21.1:

- chỉ lấy dòng còn hiệu lực: dòng ước tính được tính tới khi có dòng thực tế thay nó;
- mốc ngày là `occurredOn` của dòng;
- bỏ hẳn khoản ngoài lãi bán hàng: `opex`, `supplier_payment`, `supplier_refund`, `cod_collected`, `withdrawal`, `ads`;
- tiền là số nguyên đồng, mang dấu như sổ (khoản ra âm, nên `cogs` và các phí âm).

Thành chốt 20/11/2026.

Quyền: `report.dashboard.view` (phân hệ Báo cáo tắt thì 403 `module_disabled`). `cogs`, `profit` chỉ trả khi có `inventory.cost.view`, thiếu thì là `null` (R4).

`ReportFigures`:

| Trường | Cách tính |
|---|---|
| `revenue` | Doanh thu thuần: Σ dòng `revenue` + `customer_refund` |
| `net` | Thực nhận (`25-vong-doi-ly-tuong.md` mục 10.1): Σ dòng còn lại, trừ `cogs`, `cogs_reversal` (không phải tiền mặt) |
| `cogs` | Σ dòng `cogs` + `cogs_reversal` |
| `profit` | Lãi gộp = `net` + `cogs` (`cogs` mang dấu âm) |
| `estimated` | `true` khi trong phạm vi còn dòng ước tính chưa bị thay. FE gắn nhãn "Ước tính" cho `profit` |
| `profitSettled` | Lãi gộp của các đơn đã quyết toán (mọi dòng tiền của đơn là thực tế), gồm giá vốn của các đơn đó; dòng không gắn đơn tính theo cờ ước tính của chính dòng. `null` như `profit`. Thêm 03/12/2026 (Thành chốt) |
| `profitEstimated` | Lãi gộp của các đơn còn dòng ước tính chưa bị thay. `profitSettled + profitEstimated = profit`. FE hiện hai dòng "Đã quyết toán", "Ước tính" dưới `profit`. `null` như `profit` |
| `cashCollected` | Phần `net` từ dòng thực tế (sàn đã quyết toán) |
| `platformFee` | Σ dòng `fee_fixed`, `fee_transaction`, `fee_service`, `fee_optional`, `fee_per_item` |
| `shippingFee` | Σ dòng `shipping_cost` + `shipping_income` |
| `paymentFee` | 0 (sàn không tách phí thanh toán khỏi phí giao dịch) |
| `feesPending` | Bằng `estimated`, giữ cho bên gọi cũ |

GTGT đầu ra chưa trừ khỏi `revenue`, `net`, `profit`, cùng cách tính với `/finance/orders/profits`. Khi lãi theo đơn trừ GTGT (commerio-backend#231) thì trang này đổi theo.

| Method | Đường dẫn | Vào | Ra |
|---|---|---|---|
| GET | `/report/overview` | `from?`, `to?` (`YYYY-MM-DD`, mặc định 30 ngày tới hôm nay theo giờ VN, tối đa 366 ngày) | `{ from, to, asOf, ...ReportFigures }` |
| GET | `/report/daily` | như trên, `source?`, `shopId?` | `{ from, to, asOf, items: (ReportFigures & { day })[] }`, đủ mọi ngày trong khoảng (ngày không có dòng là 0) |
| GET | `/report/shops` | như trên | `{ from, to, asOf, items: (ReportFigures & { source, shop })[], total: ReportFigures }` |
| GET | `/report/export` | `report` ∈ `overview, shops, daily`, như trên; thêm quyền `report.dashboard.export` | CSV UTF-8 có BOM (R10) |
| GET | `/report/self-approvals` | xem mục 14.1 | không đổi |

- `asOf`: lúc ghi dòng sổ mới nhất trong khoảng (không tính dòng ngoài lãi bán hàng); `null` khi khoảng không có dòng nào.
- `source`: `marketplace` khi dòng có gian hàng, `manual` khi không có. `inbox` luôn rỗng vì sổ không tách đơn hộp thư. Mọi loại dòng còn lại đều là khoản của gian hàng, nên thực tế chỉ có `marketplace`.
- Trang `/reports` ngoài MVP (`27-user-story.md` mục 8.1). Vì vậy `/report/shops`, `/report/export` và lọc `source`/`shopId` giữ hình dạng response, chưa có màn dùng.

### 21.6 Biểu phí mẫu của nền tảng (Thành chốt 22/11/2026 câu 3 của `.claude/issues/luong-san-pham/tra-phi-san.md`)

Không sàn nào có API trả biểu phí của gian hàng trước khi có đơn (tra 21/11/2026, cùng file). Nền tảng soạn **một bộ biểu phí mẫu dùng chung** cho mọi công ty, theo sàn và loại shop, lấy từ trang chính sách công khai của sàn. Mẫu chỉ là **gợi ý**: người bán chọn loại shop, FE chép số vào form cấu hình phí, người bán sửa, gửi duyệt, CEO duyệt mới thành cấu hình (21.4); ở bước Phí sàn của thiết lập, CEO lưu là áp dụng luôn qua lệnh tạo nhanh (21.4, thêm 09/12/2026). Không tự áp, không tự đổi cấu hình đã duyệt khi mẫu đổi. Thuế, phí của khách thuê vẫn là của khách thuê; mẫu là dữ liệu chuẩn dùng chung (bảng `finance.fee_templates`, `19`), công ty không sửa mẫu.

`FeeTemplate`: `{ id, platform, shopType, shopTypeLabel, payload, sources: { title, url, updatedAt }[], effectiveFrom, note, version, updatedAt }`.
- `platform`: mã sàn (`channel.marketplaces`). `shopType`: mã loại shop do nền tảng đặt (`standard`, `mall`; thêm sàn mới chỉ thêm dữ liệu), `shopTypeLabel` là chữ hiển thị theo sàn (vd "Shop thường", "Mall", "LazMall"). Unique (`platform`, `shopType`).
- `payload`: cùng hình dạng `fee` của 21.4, kể cả `categoryRates`. `sources`: trang chính sách đã dùng, ngày cập nhật ghi trên trang. `effectiveFrom`: ngày hiệu lực của biểu phí sàn. `note`: điều mẫu không biểu diễn (ưu đãi shop mới, giảm phí giao dịch theo bậc quảng cáo, trần Voucher Xtra), FE hiện cạnh form.
- Ưu đãi shop mới không đưa vào số của mẫu (hết ưu đãi thì giá tính thấp); ghi ở `note`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/finance/fee-templates` | `finance.config.manage` hoặc `finance.config.approve` | `platform?` | `{ items: FeeTemplate[] }`, xếp theo `platform`, `shopType` |
| GET | `/platform/fee-templates` | quản trị nền tảng (`is_platform_admin`) | | `{ items: FeeTemplate[] }` |
| POST | `/platform/fee-templates` | quản trị nền tảng | `{ platform, shopType, shopTypeLabel, payload, sources, effectiveFrom, note }` | `FeeTemplate` (201). Trùng (`platform`, `shopType`): 409 `template_exists`; `platform` không có: 422 `errors.platform`; `payload` sai luật 21.4: 422 theo ô |
| PUT | `/platform/fee-templates/:id` | quản trị nền tảng | `{ shopTypeLabel, payload, sources, effectiveFrom, note, version }` | `FeeTemplate`, tăng `version`; sai `version`: 409 `version_conflict` kèm `current`. Nhật ký `update` `finance.fee_templates` |

Khi sàn đổi phí (TikTok đổi hoa hồng 3 lần trong 2026; Lazada báo trước 20 ngày), quản trị nền tảng sửa mẫu. Gian hàng có cấu hình dựng từ mẫu cũ (`sourceTemplate.version` nhỏ hơn `version` của mẫu) thì `GET /finance/configs` trả thêm `templateOutdated: true` ở bản `active`, FE nhắc "Biểu phí mẫu đã đổi ngày …, xem lại cấu hình". Dữ liệu ban đầu do migration ghi: TikTok shop thường, Mall, số theo nguồn ở `25` mục 10.2 "Phí tham khảo". ~~Lazada shop thường, LazMall~~ Lazada chưa có mẫu (sửa 22/11/2026, commerio-backend#561): không có trang chính thức ghi tỷ lệ phí xử lý đơn, phí cố định chỉ có trong tệp theo ngành; quản trị nền tảng thêm qua `POST /platform/fee-templates` khi có số. `sources[].url` chỉ nhận `http`, `https`.

## 22. Nhập sản phẩm từ file bằng AI (commerio-backend#121; FE#77) — NHÁP, David chốt

David (BE) và Khoa (FE) sửa trực tiếp mục này khi thiết kế màn hình xong, bỏ chữ NHÁP khi chốt.

`ProductImport`: `id, code (NF-000001), fileName, status (uploaded, parsing, review, committed, failed, cancelled), progress { done, total } | null, error: string | null, groups: ImportGroup[], unprocessed: ImportSourceRow[], stats { products, skus, lowConfidence, aiInferred, missingImages }, version, statusHistory`.

- `ImportGroup`: `id, action ('create' | 'update'), existingProductId, name, group { appId } | null (nhóm hàng; tên cũ `category`, 19/11/2026), axes: string[], images: Attachment[], skus: ImportSku[]`. Bỏ `category.lazadaId` và `missingAttributes` (thuộc tính Lazada còn thiếu) ngày 18/11/2026: category và attribute của sàn chọn theo từng sản phẩm lúc đẩy lên sàn, lưu ở `channel.product_specs` (mục 18.5), nhập từ file chỉ gợi ý danh mục Commerio.
- `ImportSku`: `id, action, existingVariantId, sku, axisValues: Record<string, string>, price, cost, stock, barcode, images: Attachment[], fields: Record<string, ImportField>, skipped: boolean`.
- `ImportField`: `{ value, source: string | null (ví dụ "Sheet1!B12"), raw: string | null (ô gốc), confidence: number (0..1), aiInferred: boolean }`. FE tô ô khi `confidence < 0.7` hoặc `aiInferred`.

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| POST | `/catalog/imports` | `catalog.product.manage` | multipart `file` (CSV, XLSX, TXT ≤ 5 MB) hoặc `{ text }` | 202 `ProductImport` ở `parsing` (R12). Loại tệp khác: 422 `unsupported_file_type` |
| GET | `/catalog/imports` | `catalog.product.manage` | `status`, phân trang | `Page<ProductImportSummary>` |
| GET | `/catalog/imports/:id` | `catalog.product.manage` | | `ProductImport` |
| PATCH | `/catalog/imports/:id/groups/:groupId` | `catalog.product.manage` | `{ version, … }` (sửa trường, ảnh, hành động) | `ProductImport`; chỉ ở `review` |
| POST | `/catalog/imports/:id/groups/merge` / `split` | `catalog.product.manage` | `{ version, groupIds }` / `{ version, groupId, skuIds }` | `ProductImport` |
| POST | `/catalog/imports/:id/:action` | `catalog.product.manage` | `{ version }`; `action` ∈ `retry, cancel, commit` | `ProductImport`. `commit` trả thêm `{ created, updated, stocktakeNumber, purchaseRequestCode }` |

Mã lỗi: `unsupported_file_type`, `import_budget_exceeded` (vượt giới hạn chi phí AI một lần nhập), `import_not_in_review`. Tiến độ đọc file: FE gọi lại `GET` chi tiết mỗi 2 giây khi `parsing`, hoặc nghe `catalog.import_status_changed` (mục 13.2, khi chốt).

## 23. Thiết lập ban đầu (commerio-backend#461, US-CT-12, US-CT-13; 20/11/2026, đổi 24/11/2026)

| Method | Đường dẫn | Quyền | Vào | Ra |
|---|---|---|---|---|
| GET | `/onboarding` | Mọi thành viên đã chọn công ty; mỗi mục lọc theo quyền riêng | — | `{ items: OnboardingItem[], done: number, total: number, completedAt: string \| null, next: { key: string, mine: boolean } \| null, mustWizard: boolean }` |
| POST | `/onboarding/complete` | Quyền của mục bắt buộc đầu tiên (`platform.company.manage`, như `company_profile`), không thì 403 `forbidden` | — | `{ completedAt: string }` |

`OnboardingItem = { key, done: boolean, optional: boolean, ref: { type: 'shop' | 'stock_document', id } | null }`. `key` theo bảng dưới, thứ tự cố định: ~~bốn~~ ~~bảy~~ tám mục bắt buộc theo thứ tự làm, rồi ba mục tuỳ chọn (đổi 24/11/2026; thêm `fee_config` 09/12/2026). `done`, `total` chỉ đếm các mục bắt buộc (`optional: false`) đã lọc theo quyền. Response thêm `completedAt: string | null` (ISO, `core.companies.onboarding_completed_at`, chung cho cả công ty) và `next: { key: string, mine: boolean } | null`. `next.key` là mục bắt buộc chưa xong đầu tiên của công ty theo thứ tự bảng, **không lọc theo quyền**; `mine` là người gọi có quyền với mục đó. Mọi mục bắt buộc đã xong thì `next = null`. `mustWizard: boolean` do BE tính:
- `true` khi `completedAt = null`, `total > 0`, và (`next.mine`, hoặc `next = null` mà người gọi có quyền gọi `POST /onboarding/complete`).
- `false` trong mọi trường hợp khác. `total = 0` (người không thấy mục bắt buộc nào, vd Sale) thì luôn `false`.

FE:
- `mustWizard`: đưa mọi route công ty về `/welcome`. Có `next` thì đứng ở bước đó; `next = null` thì đứng ở trang "Sẵn sàng bán", chờ `POST /onboarding/complete`.
- `completedAt = null` mà không `mustWizard`: không ép; đầu trang có dải "Công ty đang thiết lập".
- `completedAt` khác null: không ép; dải "Tiếp tục thiết lập" ở Tổng quan, ẩn khi `done === total`.
- Mỗi mục bắt buộc là một bước trên thanh bước. Mục tuỳ chọn là bảng "Việc nên làm thêm" ở Tổng quan (US-CT-12, US-CT-13).

`mine` của `opening_stock` tính theo trạng thái phiếu đầu kỳ. Chưa có phiếu, phiếu nháp, bị từ chối hoặc huỷ chờ lập lại: quyền `inventory.receipt.create` (Nhân viên kho, CEO). Phiếu chờ duyệt: quyền `inventory.document.approve` (CEO). Nhân viên kho gửi duyệt xong thì ra khỏi wizard (dải "Công ty đang thiết lập"), không bị giữ chờ CEO duyệt; CEO vào app thì bị đưa về bước 8 để duyệt.

Bước 8 trong wizard (Thành chốt 02/01/2027): người được tự duyệt (mục 14.1) có đủ quyền lập và duyệt phiếu thì bấm "Xác nhận tồn đầu kỳ" là ghi sổ ngay (`/confirm`, mục 15.2), không có bước gửi duyệt. Bảng đếm có cột Ngưỡng tồn không bắt buộc cho người ghi sổ được và có `inventory.reorder.manage`. Ghi sổ xong wizard đứng lại ở bước này để hiện kết quả và lịch sử phiếu; bấm Tiếp mới sang "Sẵn sàng bán". Cùng phiếu đó mở ở màn Kho thì vẫn gửi duyệt rồi duyệt.

Lý do của "bước chưa xong đầu tiên": nếu ép mọi người có quyền một mục chưa xong, Nhân viên kho (có `inventory.receipt.create`, vai trò có sẵn ở BE `backend/src/modules/core/access/domain/catalog.ts:205-212`) sẽ bị giữ trong wizard suốt lúc CEO còn làm bước 1–7.

| `key` | Quyền để thấy | Xong khi | `ref` khi chưa xong | FE dẫn tới |
|---|---|---|---|---|
| `company_profile` | `platform.company.manage` và `finance.config.approve` (đổi 09/12/2026) | `core.companies.address` khác null **và** có cấu hình `tax_regime` đang áp dụng **và** có cấu hình `tax_rules` đang áp dụng (đổi 09/12/2026) | `null` | `/admin/company`; phần thuế ở `/finance/configs` |
| `connect_shop` | `channel.shop.connect` | Có gian hàng chưa `disconnected` | ~~`null`~~ gian hàng đang thiết lập, kể cả khi đã xong (để FE đọc `sellingReadiness`, 18.7.12; đổi 09/12/2026); không có thì `null` | `/channel/shops` |
| `link_skus` (thêm 24/11/2026) | `channel.shop.connect` | Có gian hàng đã hoàn tất thiết lập; hoặc nháp của gian hàng đang thiết lập đã xác nhận bước `link_skus` | gian hàng đang thiết lập, không có thì `null` | bước Liên kết SKU sàn |
| `assign_groups` (thêm 24/11/2026) | `channel.shop.connect` | Có gian hàng đã hoàn tất thiết lập; hoặc nháp đã xác nhận bước `assign_groups` (nháp không có dòng `create` thì BE tự xác nhận cùng lúc với `link_skus`) | gian hàng đang thiết lập, không có thì `null` | bước Danh mục sản phẩm |
| `stock_sync` (thêm 24/11/2026) | `channel.shop.connect` | Có gian hàng đã hoàn tất thiết lập; hoặc nháp đã xác nhận bước `stock_sync` | gian hàng đang thiết lập, không có thì `null` | bước Đồng bộ tồn lần đầu |
| `fee_config` (thêm 09/12/2026) | `finance.config.approve` | Có gian hàng đã hoàn tất thiết lập; hoặc gian hàng đang thiết lập có cấu hình phí đang áp dụng | gian hàng đang thiết lập, không có thì `null` | bước Phí sàn; sau onboarding: bước Phí sàn của `/channel/shops/:id/setup` |
| `order_cutoff` (là `setup_shop` cũ, đổi tên 24/11/2026) | `channel.shop.connect` | Có gian hàng đã hoàn tất thiết lập (`order_cutoff_at` khác null) | gian hàng đang thiết lập, không có thì `null` | bước Đồng bộ đơn từ thời điểm nào (nút "Hoàn tất thiết lập") |
| `opening_stock` | `inventory.receipt.create` | Đã có phiếu kiểm kê đầu kỳ (`is_opening`) `posted`; hoặc không có phiếu đầu kỳ đang mở mà đã có dòng thẻ kho (tồn vào qua phiếu nhận); hoặc phiếu đầu kỳ rỗng đã ghi sổ (công ty không có biến thể nào lúc hoàn tất thiết lập, mục 18.6.2) | phiếu đầu kỳ chưa ghi sổ, không có thì `null` | `/inventory/documents/:id`, `ref` null thì `/inventory/documents/new?type=stocktake` |
| `first_product` (tuỳ chọn, đổi 20/11/2026) | `catalog.product.manage` | Có variant chưa lưu trữ | `null` | `/catalog/products/new` |
| `invite_staff` (tuỳ chọn) | `identity.account.manage` | Có thành viên `active` không mang vai trò CEO, hoặc có lời mời (link mời, yêu cầu tham gia) chưa thu hồi | `null` | `/admin/staff` |
| `enable_report` (tuỳ chọn, thêm 20/11/2026) | `platform.module.manage` | Phân hệ `report` đang bật (đọc từ ngữ cảnh công ty của người gọi, không cổng mới) | `null` | `/admin/modules` |

**~~Bốn~~ Năm mục thiết lập gian hàng** (`link_skus`, `assign_groups`, `stock_sync`, `fee_config`, `order_cutoff`; `fee_config` thêm 09/12/2026; thay `setup_shop`, đổi 24/11/2026, Thành chốt). "Gian hàng đang thiết lập" là gian hàng cũ nhất chưa có `order_cutoff_at` và đang ở `connecting` hoặc `needs_reauth`. Lấy cả `needs_reauth` để mất uỷ quyền giữa wizard không làm mất bước đang làm: FE thấy `ref` có trạng thái `needs_reauth` thì hiện "Kết nối lại". Cả năm mục đều xong khi công ty đã có gian hàng hoàn tất thiết lập. Đổi tên `setup_shop` thành `order_cutoff` vì giờ đây là bước cuối của thiết lập; app chưa có người dùng nên không giữ tên cũ. Khi `completedAt = null`, cột "FE dẫn tới" của mọi mục bắt buộc là bước tương ứng của `/welcome`. Khi dẫn từ dải ở Tổng quan thì `company_profile`, `connect_shop`, `opening_stock` vẫn tới trang cũ (`/admin/company`, `/channel/shops`, `/inventory/documents/:id`), năm mục thiết lập gian hàng tới `/channel/shops/:id/setup`.

**Hoàn tất onboarding** (thêm 24/11/2026, Thành chốt). Màn cuối wizard "Sẵn sàng bán" có nút "Vào Tổng quan", gọi `POST /onboarding/complete`.
- BE tính lại mọi mục bắt buộc của công ty, **không lọc theo quyền**. Còn mục chưa xong: 409 `onboarding_incomplete` kèm `missing: string[]` (các `key` còn thiếu, theo thứ tự bảng), không ghi gì. FE đưa về bước đầu tiên trong `missing`.
- Đủ thì gọi cổng `markOnboardingCompleted()` của platform (core, mục 11.3): `UPDATE core.companies SET onboarding_completed_at = now() WHERE id = $1 AND onboarding_completed_at IS NULL`. Trả 200 `{ completedAt }`.
- Gọi lại khi đã ghi: 200 với `completedAt` cũ, không đổi gì, không kiểm lại các mục (một mục đảo lại sau khi hoàn tất không làm lỗi lời gọi này).
- Ghi nhật ký `onboarding.completed` (người làm là người gọi) **chỉ khi `UPDATE` đổi đúng một dòng**. Hai lời gọi đua nhau thì chỉ một dòng nhật ký; lời gọi thua đọc lại `completedAt` rồi trả 200.

FE: `mustWizard` với `next = null` thì `/welcome` đứng ở trang "Sẵn sàng bán". Tới khi gọi `POST` thành công vẫn ép về `/welcome`. Quyền gọi chọn theo mục đầu tiên để người được giữ ở trang "Sẵn sàng bán" luôn bấm được nút. `GET` không có tác dụng phụ: gọi lại, prefetch hay cache đều có thể ghi nhầm. Không đặt cờ ở lệnh ghi sổ phiếu đầu kỳ, vì inventory sẽ phải biết các mục của channel và core.

**Ngữ nghĩa**

- Không lưu cờ theo từng mục: `done` mỗi lần gọi tính lại từ dữ liệu (như `/tasks`, mục 14.2). Bản nháp thiết lập gian hàng (18.7.5) là dữ liệu người dùng nhập, không phải cờ của mục 23. Mục đã xong rồi bị đảo lại (xoá hết sản phẩm, ngắt mọi gian hàng) thì hiện lại là chưa xong.
- **Ngoại lệ có chủ đích: `completedAt`** (đổi 24/11/2026, Thành chốt). Chỉ đặt qua `POST /onboarding/complete`, đặt một lần, không bao giờ xoá. `GET /onboarding` không ghi gì. Lý do: onboarding ép người dùng vào wizard. Nếu chỉ suy từ dữ liệu, công ty đang bán mà ngắt hết gian hàng để nối lại sẽ bị khoá khỏi toàn bộ app (kể cả Đơn bán, Kho) tới khi thiết lập lại. Cờ này chỉ quyết định có ép hay không; `done` của từng mục vẫn suy từ dữ liệu.
- Quyền là quyền có hiệu lực: quyền của phân hệ đang tắt không tính (mục 13.2). Kênh bán là phân hệ lõi từ #459 nên hai mục gian hàng luôn áp dụng.
- Route không gắn mã quyền `report.*`: Báo cáo là phân hệ tuỳ chọn, gắn vào đó thì công ty tắt Báo cáo sẽ nhận 403 `module_disabled` (`shared/auth/authorize.ts:25`).
- Bước thuế (`company_profile`) và Phí sàn (`fee_config`) chỉ CEO làm (quyền `finance.config.approve`), lưu qua lệnh tạo nhanh (21.4) nên áp dụng ngay; wizard không có trạng thái chờ duyệt (Thành chốt 09/12/2026). `connect_shop` có `ref` là gian hàng đang thiết lập kể cả khi đã xong, để FE đọc `sellingReadiness` (18.7.12). Hai mục đọc cấu hình qua cổng finance `activeConfigState` (mục 11.3), không join chéo schema.
- Mỗi mã chặn đăng của channel (18.10) khai báo phạm vi sửa `setupScope`: `company`, `shop` hoặc `product`. Một test đơn vị (CI) báo lỗi khi mã phạm vi `company` hoặc `shop` không có mục bắt buộc nào lo; insight onboarding xuất danh sách `key` cho test đọc. Mã phạm vi `product` sửa ở trang sản phẩm, không thành bước. Tên `setupScope` để khỏi trùng `Blocker.scope` của 18.10 (nghĩa khác) (thêm 09/12/2026).
- BE đặt ở module con mới `insight/onboarding` (thêm vào `insightModules`), đọc chéo qua các cổng ở mục 11.3, gọi song song trong một `withCompany`. Không bảng mới. Một cột mới `core.companies.onboarding_completed_at timestamptz null` (migration); insight ghi qua cổng mới `markOnboardingCompleted()` của platform (core), mục 11.3.
- Không phát sự kiện SSE riêng. FE tải lại `onboarding` khi vào Tổng quan, và khi nhận sự kiện làm mới nhóm `tasks` (mục 13.2).

**Lỗi:** 401 thiếu token, 403 token chưa chọn công ty (như mọi route công ty). Không có lỗi riêng.
