# Handoff cho Khoa: hợp đồng API FE–BE đã chốt

> Thành gửi Khoa, 16/10/2026. Bản chốt đầy đủ: [`21-hop-dong-api-fe-be.md`](../21-hop-dong-api-fe-be.md). Từ nay file 21 là hợp đồng API giữa FE và BE, mock FE khớp theo file này. Muốn đổi gì thì sửa file 21 trước rồi mới sửa code.

## 1. BE đồng ý gần hết

53 điểm trong `can-chot-voi-be.md` đều đã có kết luận, đa số là đồng ý theo đề xuất của FE. Có 10 điểm đồng ý một phần hoặc chốt khác:

| # | Chốt |
|---|---|
| C1, C2 | Theo FE: lỗi kiểm dữ liệu trả 422, `errors` dạng `{ "ceo.email": "…" }`, có trường `code` viết gạch dưới. BE giữ thêm `type: /problems/<code>` |
| C4 | Đụng bản ghi của công ty khác thì trả **404**, không phải 403. RLS không thấy bản ghi đó nên coi như không tồn tại. 403 chỉ dùng khi thiếu quyền |
| A1, A2 | Refresh token nằm trong cookie `HttpOnly`. Access token trả trong body, FE **chỉ giữ trong bộ nhớ, không lưu localStorage**. Tải lại trang thì gọi `POST /identity/refresh` |
| A3, M1 | Đường dẫn BE theo dạng `/api/v1/<module>/…`, nên `/auth/*` đổi thành `/identity/*`, `/company/modules` đổi thành `/platform/modules`. Các nhóm khác giữ nguyên |
| A6 | Google: FE lấy ID token bằng Google Identity Services rồi gửi `POST /identity/google`. Không làm luồng chuyển hướng OAuth2 |
| G1 | API trả giá là số nguyên đồng như FE đề xuất. Database vẫn để `numeric(18,2)` |
| K8 | `/inventory/returns` cần có đơn hàng nên BE làm ở P4. Tới lúc đó FE giữ mock |

## 2. Phần đã chốt thêm

- **Mục 8, danh mục quyền:** 44 mã quyền cho P1 đến P6, kèm quyền của 4 vai trò có sẵn (CEO, Admin, Sale, Kho). Mã FE đang dùng giữ nguyên. Chỉ có `fulfillment.order.approve` tách thành `fulfillment.order.process` và `fulfillment.delivery.update`; màn P4 chưa làm nên chưa ảnh hưởng.
- **Mục 9, bộ ví dụ SKU:** 19 ví dụ sinh từ chính `src/utils/sku.ts`. FE và BE cùng viết test theo bảng này.

## 3. BE đã sửa

- Định dạng lỗi theo C1, C2: [commerio-backend PR #41](https://github.com/DA-EC-System/commerio-backend/pull/41).
- ERD thêm `attribute_values.code` (mã giá trị sửa được, tránh hai giá trị trùng mã sau khi cắt), `stock_issues.kind` (`manual`/`order`), `note` và `created_by` cho phiếu nhập/xuất, `pricelists.shop_id` unique: [Report PR #31](https://github.com/DA-EC-System/Report/pull/31). Ghi là D27–D30 trong [`19-mo-hinh-du-lieu.md`](../19-mo-hinh-du-lieu.md).
- Báo cáo Phần 3 sửa đoạn lưu token và đăng nhập Google cho khớp: [Report PR #32](https://github.com/DA-EC-System/Report/pull/32).
- Mỗi issue backend và FE liên quan đã ghi mục hợp đồng cần theo.
- Swagger đã có ([PR #40](https://github.com/DA-EC-System/commerio-backend/pull/40)). Khi chạy backend, mở `/api/docs` để xem API, file `/api/openapi.json` dùng để sinh type.

## 4. Khoa cần sửa ở FE

- [ ] Đặt `VITE_API_BASE_URL=/api/v1`; đổi `/auth/*` thành `/identity/*`, `/company/modules` thành `/platform/modules` (A3, M1)
- [ ] Access token chỉ giữ trong bộ nhớ, bỏ localStorage. Axios bật `withCredentials: true`; tải lại trang thì gọi `POST /identity/refresh` (A1, A2)
- [ ] Bản ghi của công ty khác giờ trả 404, không phải 403: kiểm lại chỗ FE đang bắt 403 (C4)
- [ ] Nút Google dùng Google Identity Services, gửi ID token lên `POST /identity/google` (A6)
- [ ] Viết test cho `src/utils/sku.ts` theo bảng ở mục 9 (P1)
- [ ] Đổi mã quyền trong `src/utils/permissions.ts` và mock theo mục 8. Khi có BE thì lấy danh mục từ `GET /identity/permissions` (I4)
- [ ] Sửa mock cho khớp các điểm trên, để lúc nối API thật không phải sửa thêm

Ngoài ra, nhờ Khoa review giúp [Report PR #31](https://github.com/DA-EC-System/Report/pull/31) (ERD) và [#32](https://github.com/DA-EC-System/Report/pull/32) (Phần 3).

Chỗ nào chưa hợp lý thì ghi thẳng vào file 21, đánh trạng thái `Chờ BE`, Thành xem lại.
