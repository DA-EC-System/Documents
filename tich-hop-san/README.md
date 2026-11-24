# Tích hợp sàn

Mỗi sàn một file ghi cách dùng API thật: [`lazada.md`](lazada.md), [`tiktok.md`](tiktok.md). So sánh hai sàn về gom biến thể, sale prop bắt buộc, gợi ý category (gọi thật 21/11/2026): [`goi-thu-bien-the-thong-so.md`](goi-thu-bien-the-thong-so.md). Ghép SKU sàn hàng loạt (việc FE/BE, 24/11/2026): [`ghep-sku-hang-loat.md`](ghep-sku-hang-loat.md). Mẫu thiết kế: `16` bài toán 1, 3, 4. Hợp đồng FE–BE: `21` §18.

## Mục tiêu

Thêm sàn = một file adapter và một dòng ở registry (`BE src/modules/channel/channel/service/marketplaces/index.ts`). Code ngoài adapter, cả FE, không rẽ nhánh theo mã sàn: điểm khác nhau giữa các sàn đi qua kiểu dữ liệu chung, `capabilities` và `MarketplaceError`.

## Checklist thêm sàn

1. **Tài liệu sàn**: thêm `tich-hop-san/<sàn>.md` theo khuôn `lazada.md` (app, uỷ quyền, ký request, API đã gọi được, push, giới hạn).
2. **Adapter** (`marketplaces/<sàn>.ts`) cài `MarketplaceAdapter`:
   - `name`, `connectMethods()` (OAuth hay dán token, `21` §18.1).
   - `capabilities`: sàn có duyệt listing trước khi bán không, ẩn listing bằng tắt hay bằng tồn 0, tách kiện tới mức nào (`splitLevel`), biết hết hạn trả bằng số ngày hay bằng trạng thái sàn (`returnWindow`) (`21` §18.4). FE chỉ đọc trường này.
   - Uỷ quyền: `authorizeUrl`, `exchangeCode(params)` đọc đủ tham số sàn trả trên URL callback (thiếu thì `MarketplaceError` `rejected` `missing_parameter`), trả **danh sách** gian hàng (`ShopConnection[]`, một lần uỷ quyền có thể gắn nhiều shop, mỗi shop một `TokenSet`). Token dán tay đi qua `connectWithToken({ accessToken, refreshToken })`, trả cùng kiểu; adapter tự quyết có làm mới token không. `TokenSet` điền `authExpiresAt` nếu sàn có hạn uỷ quyền.
   - Token là **chuỗi mờ do adapter tự định dạng**: app chỉ mã hoá, lưu, giải mã rồi trả nguyên cho adapter. Sàn cần bí mật theo gian hàng ngoài token (TikTok `cipher`) thì adapter gói vào chuỗi token, không thêm cột hay tham số (commerio-backend#200).
   - Ngưỡng làm mới token và refresh token có dùng lại được không (`21` §18.4).
   - Lấy đơn: adapter tự giữ con trỏ lật trang và tự chia cửa sổ thời gian nếu sàn giới hạn (`25` §8.1). Thêm hàm lấy đơn còn mở cho thiết lập lần đầu (`21` §18.2).
   - Chuẩn hoá trạng thái đơn, kiện, listing về mã chung (`25` §4, §8).
   - Quyết toán: mỗi khoản điền `kind` (loại sổ) từ tên phí của sàn; khoản không nhận ra để null, finance ghi `adjustment` (`25` §10.3).
   - Push (`PushCapable`), chỉ khi app nhận được push của sàn đó (Lazada thì không, `lazada.md` mục 8): xác minh chữ ký, chuẩn hoá tin, khoá chống trùng; tin huỷ uỷ quyền và sắp hết uỷ quyền đổi về loại tin chung.
   - Lỗi sàn đổi về `MarketplaceError` (`unavailable`, `unauthorized`, `rejected`, `unsupported`).
3. **Registry**: một dòng ở `index.ts`.
4. **DB**: ~~thêm giá trị vào enum `channel.marketplace` và `order.channel_kind` (`19`), cần migration~~ một migration `INSERT INTO channel.marketplaces (code) VALUES ('<mã>')` cùng PR adapter (`19` mục 3.3, đổi 21/11/2026). Không còn enum sàn.
5. **Env**: app key, secret, URL callback trong `backend/.env.example` (không commit secret thật).
6. **Mock**: sàn giả lập hoặc WireMock cho test; MSW ở FE khai `capabilities` của sàn.
7. **Test hợp đồng adapter**: chạy bộ ca dùng chung (chuẩn hoá trạng thái, lật trang khi danh sách đổi, lỗi `MarketplaceError`) với adapter mới: viết một harness cho `describeAdapterContract` (`BE test/unit/modules/channel/channel/service/marketplaces/adapter-contract.ts`, mẫu ở `contract-lazada.test.ts`). Ca của năng lực tuỳ chọn (`listOrders`, `getOrder`) bỏ qua khi adapter chưa có hàm đó.
8. **FE**: không cần sửa. Nhãn sàn lấy `name` từ `/channel/shops/platforms`; sàn chưa có nhãn hiện mã sàn.

Các việc còn thiếu để checklist trên đúng hoàn toàn: commerio-backend#168–#172, FE#102, FE#103.

## Trạng thái từng sàn

Cập nhật 28/10/2026.

| Sàn | Trạng thái | File |
|---|---|---|
| **Lazada** | Gọi được API bằng shop thử region VN: shop, sản phẩm, danh mục, đơn, vận chuyển, trả hàng, tài chính | [`lazada.md`](lazada.md) |

## Quy ước file sàn

- Mỗi sàn một file `<sàn>.md`. Thêm sàn mới thì thêm file và một dòng vào bảng trên.
- Thứ tự mục trong file sàn: app của nhóm → shop thử và token → cách gọi API → đơn thử → đối chiếu với `25` → lỗi hay gặp → API đã gọi được → nguồn.
- Mục "API đã gọi được" chỉ ghi API đã gọi thật và nhận kết quả thành công, kèm ngày gọi. API mới đọc tài liệu thì ghi riêng là "chưa gọi thử".
- Không ghi App Secret, token, mật khẩu. Những thứ đó nằm trong `backend/.env`.
