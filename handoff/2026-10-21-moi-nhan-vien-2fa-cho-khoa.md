# Handoff cho Khoa: mời nhân viên bằng link, xác thực hai lớp (#7)

> Khang gửi Khoa, 21/10/2026. Hợp đồng nằm ở [`21-hop-dong-api-fe-be.md`](../21-hop-dong-api-fe-be.md) mục 2.1 (2FA), 3.1 (nhân viên, mời, tham gia), 10.9 (V46–V52). **Thành đã chốt 21/10/2026**: FE làm mock trước được, nối API thật sau khi BE merge. Thiết kế chi tiết: `commerio-backend/docs/superpowers/specs/2026-10-21-moi-nhan-vien-google-2fa-design.md`.

## 1. Đổi gì so với bản 16/10

| Trước | Bây giờ |
|---|---|
| Admin nhập email, BE gửi thư mời kèm mật khẩu tạm (`POST /identity/staff`, I2) | **Bỏ.** Admin chọn vai trò, bấm tạo link, tự copy gửi (Zalo, chat…). Người nhận tự xác minh email bằng OTP, tự đặt mật khẩu, rồi chờ Admin duyệt (I10–I12) |
| Đăng nhập Google liên kết theo email, không tự tạo tài khoản (A6) | Giữ nguyên: Google **chỉ đăng nhập** tài khoản đã có, không dùng để đăng ký hay tham gia công ty. Thêm 503 `google_unavailable` (A4) |
| Không có 2FA | Mọi tài khoản nhập mã 6 số từ app Authenticator sau khi đăng nhập (A9) |

`/identity/staff` (danh sách, đổi vai trò, khoá, mở khoá) giữ đường dẫn như I1; hình dạng `StaffMember` ở mục 3.1.

## 2. Màn hình

### FE#2: Đăng nhập

- `POST /identity/login` hoặc `/identity/google` trả `{ mfaRequired: true, mfaToken }` (không có `accessToken`) → màn nhập mã: ô 6 số, link "Dùng mã khôi phục" → `POST /identity/login/2fa { mfaToken, code }` hoặc `{ mfaToken, recoveryCode }`. Thành công trả như `/login`.
  - 401 `two_factor_invalid`: báo mã sai, cho nhập lại.
  - 401 `unauthorized`: `mfaToken` quá 5 phút, đưa về màn đăng nhập.
  - 429: sai 5 lần trong 15 phút, báo thử lại sau.
- Tài khoản chưa thiết lập 2FA: đăng nhập vẫn 200, nhưng API ngoài danh sách V10 (kể cả `select-company`) trả 403 `two_factor_setup_required` → màn thiết lập:
  1. `POST /identity/2fa/setup` → `{ secret, otpauthUrl }`. Vẽ QR từ `otpauthUrl` ở FE (BE không trả ảnh), hiện `secret` làm setup key cho người không quét được.
  2. Người dùng nhập mã từ app → `POST /identity/2fa/confirm { code }` → `{ recoveryCodes }` (2 mã). Hiện mã khôi phục **một lần**, bắt người dùng xác nhận đã lưu.
  3. Gọi `POST /identity/refresh` để lấy token không còn cờ, rồi đi tiếp như bình thường. Bước confirm đã đặt cookie refresh mới (mọi phiên khác bị đăng xuất), trình duyệt tự gửi cookie đó.
- Mất điện thoại và hết mã khôi phục: hiện hướng dẫn liên hệ quản trị nền tảng (reset ở `POST /platform/accounts/:accountId/2fa/reset`).

### FE#3: Nhân viên

- Bỏ dialog mời theo email.
- Nút **Tạo link mời**: chọn vai trò (`GET /identity/roles`, bỏ CEO) → `POST /identity/invitations { roleIds }` → hiện link, nút copy, hạn 72 giờ. Link **chỉ trả lần này**, đóng dialog là không xem lại được; mất link thì tạo link khác.
- Tab **Chờ duyệt**: `GET /identity/invitations?status=pending`. Mỗi dòng: họ tên, email, vai trò, `submittedAt`, nhãn "đã có tài khoản" khi `existingAccount`, cảnh báo khi `outdated` (có vai trò đã bị xoá). Hai nút **Có** / **Không** → `POST /identity/invitations/:id/approve` hoặc `/reject` với `{ version }`.
  - 409 `version_conflict`: người khác đã xử lý, tải lại dòng (`current`).
  - 409 `invitation_outdated`: vai trò đã bị xoá; gợi ý bấm Không rồi tạo link mới.
  - 409 `already_member`, `email_taken`, 403 `permission_not_held`: hiện thông điệp, không làm gì thêm.
- Danh sách nhân viên, đổi vai trò, khoá, mở khoá: bảng ở mục 3.1. CEO và chính mình thì ẩn nút (BE trả 403 `protected_account`).

### Trang mới `/tham-gia`

Link dạng `<PUBLIC_WEB_URL>/tham-gia#<token>`. Token nằm sau `#` nên không gửi lên server khi mở trang. Nên xoá phần `#…` khỏi thanh địa chỉ (`history.replaceState`) ngay sau khi đọc.

1. `POST /identity/join/check { token }` → tên công ty, hạn link. 410 `invitation_invalid`: link sai hoặc hết hạn. 409 `invitation_used`: link đã dùng.
2. Form email, họ tên → `POST /identity/join/otp` → 202. Hiện ô nhập mã, nút "Gửi lại" khoá 60 giây (429 có `Retry-After`).
3. `POST /identity/join/verify { token, email, code }` → `{ registrationToken, next, twoFactorRequired }`.
   - 422 `errors.code`: mã sai, hết hạn hoặc đã sai 5 lần (xin mã mới).
   - 409 `already_member`: email đã là thành viên công ty này, mời đăng nhập.
   - 422 `errors.email`: email không dùng được.
4. Nhánh `next = 'set_password'` (email mới):
   1. Ô mật khẩu và nhập lại (quy tắc A5).
   2. Chỉ khi `twoFactorRequired`: thiết lập 2FA `POST /identity/join/2fa/setup { registrationToken }` → QR, setup key → `POST /identity/join/2fa/confirm { registrationToken, code }` → hiện 2 mã khôi phục. Hệ thống tắt 2FA thì bỏ bước này (gọi vào sẽ 409 `two_factor_disabled`).
   3. `POST /identity/join/complete { registrationToken, password, confirmPassword }`.
5. Nhánh `next = 'sign_in'` (đã có tài khoản ở công ty khác):
   1. Ô mật khẩu của tài khoản đó → `complete { registrationToken, password }`. Sai mật khẩu: 422 `errors.password`.
   2. `twoFactorRequired` là `true` thì tài khoản đã bật 2FA: hiện thêm ô mã từ app, gửi kèm `totpCode`. Sai mã: 422 `errors.totpCode`.
6. Thành công `{ status: 'pending' }` → màn "Đã gửi yêu cầu, chờ Admin duyệt". BE không gửi thư báo kết quả; người được mời đăng nhập thử sau khi Admin duyệt.

Ở bất kỳ bước nào sau `verify`, 410 `registration_expired` (quá 30 phút) thì đưa về bước 2 xin mã lại.

## 3. Lưu ý cho interceptor

`/join/*` không bao giờ trả 401. Trong các API mới, chỉ `/login/2fa` trả 401, giống `/login`. Interceptor không cần thêm ngoại lệ, chỉ cần xử lý `/login/2fa` như `/login`.

## 4. Mock MSW cần đổi

- Bỏ handler `POST /identity/staff`.
- Thêm: `POST /identity/invitations`, `GET /identity/invitations`, `POST /identity/invitations/:id/approve`, `/reject`, sáu API `/identity/join/*`, `/identity/login/2fa`, `/identity/2fa/setup`, `/identity/2fa/confirm`.
- `/identity/login`, `/identity/google`: thêm một tài khoản mẫu trả `mfaRequired`, một tài khoản chưa thiết lập để thử 403 `two_factor_setup_required`.
- Mã lỗi mới: `invitation_invalid` (410), `invitation_used` (409), `invitation_outdated` (409), `registration_expired` (410), `two_factor_invalid` (401), `two_factor_setup_required` (403), `two_factor_already_enabled` (409), `google_unavailable` (503).

## 5. QA nghiệm thu

Danh sách AC ở spec mục 11: AC-A1..A6 (Google), AC-B1..B7 (nhân viên), AC-C1..C20 (mời, tham gia), AC-D1..D11 (2FA). Trên staging, thư OTP gửi qua Gmail; ở máy dev, thư hiện trong Mailpit (`http://localhost:8025`).
