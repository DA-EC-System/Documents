# Khảo sát bốn cổng thanh toán: VNPay, MoMo, ZaloPay, VietQR

Đề bài chốt bốn cổng (`docs/00-de-tai.md`). Câu hỏi phải trả lời trước khi viết dòng code nào: một nhóm hai sinh viên, không có pháp nhân, không có mã số thuế, có lấy được môi trường test của cả bốn nơi không.

Khảo sát ngày 22/09/2026. Phần lớn kết luận dưới đây lấy từ việc gọi thật vào endpoint sandbox chứ không phải đọc tài liệu rồi suy ra. Chỗ nào chưa gọi được thì có ghi rõ.

## 1. Bảng kết luận

| Cổng | Cách lấy khoá test | Cần pháp nhân | Webhook | Kết quả gọi thử 22/09/2026 |
|---|---|---|---|---|
| VNPay | điền form 5 trường, khoá gửi qua email | không | IPN URL | endpoint `paymentv2` trả HTTP 302 |
| MoMo | khoá mẫu in sẵn trong tài liệu | không, nếu dùng khoá mẫu | `ipnUrl` | `resultCode: 0`, trả về `payUrl` |
| ZaloPay | `app_id` mẫu in sẵn trong tài liệu | không | `callback_url` | `return_code: 1` với cả hai `app_id` |
| VietQR.io | không cần khoá | không | không có | ảnh PNG 72839 byte, API bank trả 65 ngân hàng |

Cả bốn đều dùng được. Mức độ vất vả thì khác nhau nhiều.

## 2. VNPay

Form đăng ký sandbox nằm ở `sandbox.vnpayment.vn/devreg`. Tôi đọc mã nguồn form: đúng năm ô, gồm tên website, địa chỉ URL, email, mật khẩu, mã xác nhận. Không ô nào hỏi mã số thuế hay giấy phép kinh doanh. Sinh viên đăng ký được.

Sau khi đăng ký, VNPay gửi email hai giá trị: `vnp_TmnCode` định danh website và `vnp_HashSecret` để ký dữ liệu. Luồng thanh toán là redirect trình duyệt sang `https://sandbox.vnpayment.vn/paymentv2/vpcpay.html` kèm tham số đã ký HMAC-SHA512. Khách trả tiền xong, VNPay gọi về hai đường: Return URL cho trình duyệt, IPN URL cho server. Chỉ IPN mới được tin.

Thẻ test nội địa NCB:

| Số thẻ | Kịch bản |
|---|---|
| 9704198526191432198 | thành công |
| 9704195798459170488 | không đủ số dư |
| 9704192181368742 | thẻ chưa kích hoạt |
| 9704193370791314 | thẻ bị khoá |
| 9704194841945513 | thẻ hết hạn |

Tên chủ thẻ `NGUYEN VAN A`, ngày phát hành `07/15`, OTP `123456`. Thẻ quốc tế có bản 3DS và bản không 3DS, ví dụ VISA `4456530000001005`, CVC `123`, hết hạn `12/26`.

Tài liệu VNPay ghi rõ môi trường test của các ngân hàng khác đã đóng vì nối quá lâu. Chỉ danh sách thẻ trên chạy được.

Điểm trừ: tài liệu nằm rải ở nhiều trang con và một số URL cũ trả 404. Không có SDK chính chủ cho Node.js, chỉ có mã mẫu cộng đồng cùng plugin cho OpenCart, VirtueMart.

## 3. MoMo

Có hai con đường, chênh nhau rất xa.

Đường chính thức đi qua cổng doanh nghiệp `business.momo.vn`, gọi là M4B. Hồ sơ gồm ba phần: thông tin tài khoản, thông tin pháp lý và kinh doanh, giấy tờ khác. Phần pháp lý là chỗ nhóm sinh viên tắc. Quy trình sau đó có năm bước, trong đó MoMo phải duyệt kết quả test của mình trước khi cấp khoá production.

Đường thứ hai: MoMo in sẵn bộ khoá mẫu trong tài liệu và trong kho mã mẫu của họ. Tôi gọi thử ngày 22/09/2026 vào `https://test-payment.momo.vn/v2/gateway/api/create`, `partnerCode` là `MOMO`, ký HMAC-SHA256. Kết quả:

```json
{"partnerCode":"MOMO","amount":50000,"resultCode":0,
 "message":"Thành công.","payUrl":"https://test-payment.momo.vn/v2/gateway/pay?t=..."}
```

Sandbox sống và mở. Để test đầu cuối thì cần app MoMo Test riêng, không phải app thật. Tạo tài khoản bằng số điện thoại 10 chữ số bất kỳ, OTP mặc định `0000` hoặc `000000`, mật khẩu `000000`. Nạp tiền giả bằng cách liên kết thẻ nội địa dạng `9704 05XX XXXX XXXX`.

Thẻ test của MoMo phân theo đuôi số: `0018` thành công, `0026` thẻ khoá, `0034` không đủ số dư, `0042` quá hạn mức. Thẻ tín dụng `5200 0000 0000 1096` thành công có OTP, `4111 1111 1111 1111` thành công không cần OTP.

Tài liệu MoMo là bộ tốt nhất trong bốn cổng. Có trang riêng cho từng phương thức, có mã mẫu C#, Ruby, Python, Node.js, PHP, Java trong kho `momo-wallet/payment`.

Cảnh báo khi tra cứu: gõ "MoMo sandbox" ra rất nhiều kết quả của MTN MoMo, một nhà mạng châu Phi trùng tên. Cổng Việt Nam là `developers.momo.vn`, do M_Service vận hành. Hai bên không liên quan gì nhau.

## 4. ZaloPay

ZaloPay công bố thẳng `app_id` cùng `key1` và `key2` trong trang bắt đầu, kèm câu giải thích rằng dùng để trải nghiệm tích hợp mà chưa cần đăng ký. Tôi gọi thử `https://sb-openapi.zalopay.vn/v2/create` với hai bộ khoá lưu hành phổ biến. Cả hai trả `return_code: 1` kèm `order_url` và `zp_trans_token`.

Chữ ký là HMAC-SHA256 trên chuỗi nối bằng dấu sổ đứng, thứ tự `app_id`, `app_trans_id`, `app_user`, `amount`, `app_time`, `embed_data`, `item`. Sai thứ tự là hỏng, không có thông báo gợi ý.

Một ràng buộc dễ vấp: `app_trans_id` bắt buộc theo dạng `yymmdd_xxxx`. Ngày trong mã giao dịch phải khớp ngày hiện tại.

Muốn có tài khoản sandbox riêng thì nhắn số điện thoại và email vào nhóm chat hỗ trợ để ZaloPay tạo hộ, rồi đăng nhập `sbmc.zalopay.vn` lấy khoá và khai báo callback. Không phải ký hợp đồng ở bước này. Trước khi lên production thì phải nộp ứng dụng cho bộ phận QC của ZaloPay chạy kiểm thử.

Tài liệu ZaloPay có một khuyết điểm thật: tồn tại song song `developers.zalopay.vn`, `developer.zalopay.vn` và `docs.zalopay.vn`, mỗi nơi lại có bản `v1` và `v2`. Nội dung các bản không giống nhau. Phải bám một bản và ghi lại đang dùng bản nào.

Điểm cộng lớn: ZaloPay khuyến nghị sẵn cách chống mất callback, chủ động hỏi lại trạng thái đơn mỗi phút cho tới khi nhận được callback hoặc hết hạn thanh toán. Đây đúng là thứ mục 6 của `docs/03-thiet-ke-kien-truc.md` đang cần.

## 5. VietQR

Chỗ này có hai dịch vụ khác hẳn nhau nhưng tên gần giống, rất dễ nhầm.

`vietqr.io` bán bộ công cụ tạo mã. Mức Public Access cho gọi ngay, không đăng ký, không khoá. Tôi gọi `img.vietqr.io` với số tài khoản bất kỳ: HTTP 200, trả về ảnh PNG 72839 byte. Gọi `api.vietqr.io/v2/banks` trả danh sách 65 ngân hàng kèm mã BIN.

`vietqr.vn` cùng `api.vietqr.vn` là dịch vụ đối soát. Phải đăng ký tại `vietqr.vn/merchant/request` với đầy đủ thông tin doanh nghiệp và phải liên kết một tài khoản ngân hàng. Bù lại có bộ API đủ: Get Token, Generate VietQR Code, Transaction Sync, Refund, cùng một Test Callback để giả lập thanh toán thành công. Tài liệu ghi thông tin tích hợp mặc định là môi trường Test.

Khác biệt phải nắm: ảnh QR chỉ chứa lệnh chuyển khoản. Tự nó không báo cho hệ thống biết tiền đã về. Muốn tự động thì cần một bên đọc biến động số dư, đó là việc của `vietqr.vn` hoặc Casso. Không có bên đó thì đây là luồng chuyển khoản tay.

## 6. Việc phải làm trong đồ án

Ba cổng đầu có webhook thật nên nối thẳng vào `PaymentTransaction`. VietQR ở mức miễn phí thì không, nên nó rơi vào nhánh Sale xác nhận tay. Trạng thái `pending_payment` ở mục 5 của `docs/03-thiet-ke-kien-truc.md` đã chừa sẵn chỗ cho nhánh này. Không cần sửa thiết kế.

Chữ ký khác nhau ở cả ba nơi. VNPay dùng HMAC-SHA512 trên query string đã sắp xếp. MoMo dùng HMAC-SHA256 trên chuỗi `key=value` nối bằng dấu và. ZaloPay dùng HMAC-SHA256 trên chuỗi nối bằng dấu sổ đứng. Adapter từng cổng phải giấu hết khác biệt này sau interface bốn hàm đã mô tả ở mục 6 tài liệu 03.

Thứ tự nên làm: VNPay trước, vì form đăng ký nhẹ nhất và bảng thẻ test đầy đủ nhất. Rồi ZaloPay, vì khoá có sẵn. MoMo thứ ba. VietQR cuối, vì nó không cần chữ ký và chỉ là sinh ảnh.

Việc còn treo: nộp form `devreg` của VNPay để lấy `vnp_TmnCode` thật của nhóm. Tôi chưa nộp, mới chỉ đọc cấu trúc form.

## 7. Về các giá trị test chép trong tài liệu này

Quy ước ở `CLAUDE.md` cấm commit khoá cổng thanh toán. Tài liệu này chỉ chép số thẻ test và `partnerCode`, đều do nhà cung cấp công bố công khai và đều vô giá trị ngoài sandbox.

Các `secretKey` mẫu của MoMo cùng `key1`, `key2` mẫu của ZaloPay thì cố tình không chép vào đây. Lấy trực tiếp từ nguồn 5 và nguồn 8 khi cần. Khoá thật của nhóm khi có vẫn phải nằm trong `.env`, và `.env.example` chỉ để tên biến.

## Nguồn

Truy cập ngày 22/09/2026.

1. VNPAY. Đăng ký Merchant môi trường test. https://sandbox.vnpayment.vn/devreg/
2. VNPAY. Thông tin thẻ test. https://sandbox.vnpayment.vn/apis/vnpay-demo/
3. VNPAY. Trang tài liệu API. https://sandbox.vnpayment.vn/apis/
4. MoMo. Integration Procedures. https://developers.momo.vn/v3/docs/payment/onboarding/integration-process/
5. MoMo. Test Instructions. https://developers.momo.vn/v3/docs/payment/onboarding/test-instructions/
6. MoMo. Merchant Profile. https://developers.momo.vn/v3/docs/payment/onboarding/merchant-profile/
7. MoMo. Kho mã mẫu. https://github.com/momo-wallet/payment
8. ZaloPay. Bắt đầu. https://developers.zalopay.vn/v1/start/
9. ZaloPay. Hướng dẫn tích hợp cổng website. https://developers.zalopay.vn/docs/gateway/guide.html
10. VietQR.io. Trang chủ dịch vụ. https://www.vietqr.io/en/
11. VietQR API. Tổng quan. https://api.vietqr.vn/

Mục 9 lấy qua phần tóm tắt kết quả tìm kiếm, chưa mở trực tiếp. Các mục còn lại đã mở.

Kết quả gọi API trong tài liệu này sinh từ script chạy tại chỗ, không lưu vào repo.
