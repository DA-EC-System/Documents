# Quyết định kiến trúc: Modular Monolith trên Node.js và PostgreSQL

> **30/10/2026:** module con `payment` (cổng thanh toán), `inbox` (hội thoại), `assistant` (trợ lý AI) còn trong code nhưng ngoài MVP ([27-user-story.md](27-user-story.md) mục 7); không làm thêm. Bỏ dòng TOTP (xác thực hai lớp ngoài MVP).

Chốt ngày 13/10/2026 (Thành). Tài liệu này thay quyết định microservices Java/Spring Boot đang viết trong Phần 3 báo cáo (`report/sections/cong-nghe.tex`, bản trên `main` repo Report ngày 13/10/2026). Sửa 28/10/2026: 6 module lớn, mỗi module lớn một schema (mục 1, 2, 5).

## 1. Quyết định

| Hạng mục | Trước | Sau |
|---|---|---|
| Kiến trúc | 10 microservices, mỗi dịch vụ một database | **Modular monolith**: một mã nguồn, 6 module lớn gồm ~~18~~ 19 module con (thêm `onboarding`, commerio-backend#461; cập nhật 22/11/2026 theo code `main`), mỗi module con chia bốn lớp |
| Ngôn ngữ, framework | Java 25, Spring Boot 4.1 | **Node.js 24 LTS, Express 5, TypeScript** (đúng đề bài) |
| Kiểm chứng đầu vào | Bean Validation | **Zod 4** (đúng đề bài) |
| Cơ sở dữ liệu | PostgreSQL 18, mỗi dịch vụ một database | **PostgreSQL ~~18~~ 17, một database, mỗi module lớn một schema** (cập nhật 22/11/2026: staging chạy Supabase PostgreSQL 17; máy dev và CI dùng ảnh `pgvector/pgvector:pg17` từ commerio-backend#527). Đề bài ghi MongoDB, xem lý do ở mục 3 |
| Sự kiện | Kafka + outbox + saga | **Giữ Kafka + outbox**. Bỏ saga |
| Cổng vào | Spring Cloud Gateway | Bỏ. Ingress đưa vào tiến trình `api`; kiểm JWT, giới hạn tần suất, danh sách khoá là middleware Express |
| Tiến trình chạy | 10 Deployment | **Một Docker image, ba tiến trình**: `api`, `worker`, `realtime` |

## 2. Module

Sửa 28/10/2026: gom 19 module thành **6 module lớn**, mỗi module lớn gồm các module con và **một schema PostgreSQL cùng tên** (`Documents/19` D1). Bỏ module con `pricing` (`Documents/19` D9): giá chuẩn là cột của SKU, giá niêm yết theo sàn nằm ở `channel`. Bản 13/10/2026 (19 module, mỗi module một schema) xem lịch sử git của file này.

Lịch sử tách module: mỗi phân hệ là một module (13/10/2026). Identity tách thành `identity`, `staff`, `access` (không đặt tên `auth` vì Supabase đã có sẵn schema `auth`; đổi 16/10/2026); thêm `audit` và `files`. Tên `platform` giữ nguyên.

| Module lớn (schema) | Module con | Dữ liệu |
|---|---|---|
| `core` | `platform` | Công ty, phân hệ đang bật, trạng thái khoá công ty, outbox, lịch sử chuyển trạng thái dùng chung |
| | `identity` | Mật khẩu băm, liên kết Google, refresh token |
| | `staff` | Tài khoản nhân viên, thư mời, công ty nhân viên làm việc, khoá tài khoản |
| | `access` | Vai trò có sẵn và tuỳ biến, quyền chi tiết, vai trò của nhân viên. Mọi module kiểm quyền qua đây |
| | `audit` | Nhật ký thao tác |
| | `files` | Thông tin tệp, tệp đính kèm chứng từ; nội dung ở Cloudflare R2 (API S3) |
| | `notification` | Không có bảng |
| `product` | `catalog` | Danh mục, thuộc tính, sản phẩm, SKU và trạng thái kinh doanh, quy tắc SKU |
| | `inventory` | Tồn theo SKU, thẻ kho, phiếu kho (kiểm kê, xuất huỷ, chuyển chờ xử lý, kiểm hàng hoàn, xuất theo kiện), giá vốn, ngưỡng tồn. Nơi duy nhất đổi số tồn |
| | `purchasing` | Nhà cung cấp, đề nghị nhập, phiếu nhận, phiếu trả NCC |
| `order` | `sales` | Đơn hàng, kênh nguồn, hồ sơ khách hàng, yêu cầu trả |
| | `fulfillment` | Kiện: giữ hàng, đóng gói, bàn giao, giao, hoàn |
| `finance` | `finance` | Sổ thu chi, trạng thái tiền của đơn, đối soát quyết toán, phiên bản cấu hình phí và thuế, hoá đơn, phiếu thu, phiếu chi |
| | `payment` | (ngoài MVP) Mã thanh toán, giao dịch, trạng thái thanh toán của đơn tự bán, cấu hình cổng |
| `channel` | `channel` | Gian hàng, token, listing (kiêm ghép SKU), lần tính giá theo sàn, dữ liệu gốc sàn. Không đổi tồn |
| | `inbox` | (ngoài MVP) Hội thoại, tin nhắn, nhãn, ghi chú |
| `insight` | `assistant` | (ngoài MVP) Tài liệu nội bộ, vector |
| | `report` | Bảng dựng từ sự kiện |
| | `onboarding` | Danh sách việc thiết lập ban đầu của công ty (commerio-backend#461, `21` mục 23). Không có bảng: đọc chéo core, product, channel qua cổng công khai (thêm 22/11/2026 theo code `main`); đặt `core.companies.onboarding_completed_at` qua cổng của platform (thêm 24/11/2026, `21` mục 11.3, 23) |

`platform` quản lý các công ty dùng hệ thống; `channel` quản lý các sàn mà công ty bán hàng. `inventory` giữ sổ tồn; `channel` chỉ đọc số có thể bán để đẩy lên sàn và chuyển đơn sàn cho `sales`.

Luật ranh giới:

1. Module lớn khác chỉ được import từ `modules/<lớn>/index.ts` (API công khai của module lớn). Trong cùng module lớn, module con gọi nhau qua `modules/<lớn>/<con>/index.ts`. Không import thẳng repository hay domain của module con khác. `dependency-cruiser` kiểm luật này trong CI.
2. Repository truy vấn schema của module lớn chứa nó: được join sang bảng của module con khác **trong cùng module lớn**, không join sang schema của module lớn khác. Cần dữ liệu module lớn khác thì gọi hàm trong API công khai của module lớn đó.
3. Nghiệp vụ cần nhiều module trong **một giao dịch** (bàn giao kiện + trừ tồn, ghi sổ phiếu nhận + tăng tồn, webhook + phiếu thu) chạy trong một transaction PostgreSQL. Transaction và ngữ cảnh công ty đi theo yêu cầu qua `AsyncLocalStorage`, nên module được gọi tự dùng chung transaction của bên gọi.
4. Module lớn chỉ gọi module lớn **cùng lớp hoặc lớp thấp hơn**, để đồ thị gọi không vòng: lớp 1 `core`; lớp 2 `product`; lớp 3 `order`; lớp 4 `finance`; lớp 5 `channel`, `insight`. Cần hàm của module lớn lớp trên thì nhận qua `ModuleContext` do `src/wiring.ts` dựng. `dependency-cruiser` kiểm bằng hằng `LAYERS`.

## 3. Vì sao PostgreSQL thay MongoDB

Đề bài ghi MongoDB. Nhóm đổi vì các ràng buộc nghiệp vụ dưới đây cần tính năng mà PostgreSQL có sẵn:

- Cô lập công ty (KT-01): Row-Level Security chặn ở tầng cơ sở dữ liệu. MongoDB không có tính năng tương đương; lọc `companyId` chỉ nằm ở mã ứng dụng.
- Tồn không âm khi giữ hàng đồng thời (KT-03): khoá dòng `SELECT … FOR UPDATE` và ràng buộc `CHECK`.
- Webhook lặp không sinh hai phiếu thu (KT-06): ràng buộc `UNIQUE` trong cùng giao dịch ghi phiếu thu.
- Tiền chính xác đến đồng (KT-07): kiểu `numeric`.
- Dữ liệu khác cấu trúc (KT-08): `jsonb` vẫn giữ được ưu điểm của dạng document.
- RAG cho trợ lý (KT-10): pgvector, không cần thêm hệ thống lưu vector.

**Cần GVHD đồng ý bằng văn bản** (nhận xét giả lập GVHD, `report/draft/nhan-xet-gvhd-gd1.md` mục A.1).

## 4. Vì sao vẫn giữ Kafka

Monolith không có nghĩa là một tiến trình. `api` ghi dữ liệu; `worker` và `realtime` phải phản ứng:

- `worker` cập nhật tồn lên sàn, dựng bảng số liệu cho Report, gửi email. Các việc này gọi API ngoài, chậm và có thể lỗi, không được chạy trong yêu cầu HTTP.
- `realtime` chạy nhiều bản sao giữ kết nối SSE; mỗi bản sao phải nhận mọi sự kiện.
- Report nhận sự kiện làm tín hiệu để tính lại bảng số liệu. Đổi cách tính thì dựng lại bằng cách tính lại từ dữ liệu gốc, không phát lại Kafka (đổi 18/10/2026, `Documents/21` D7: dòng outbox và Kafka chỉ giữ 7 ngày).

Kafka đáp ứng cả ba: bền vững, consumer group riêng cho mỗi bản sao `realtime`, giữ thứ tự theo khoá (mã đơn, mã biến thể). Outbox vẫn cần để sự kiện không mất khi giao dịch đã commit.

Thư viện: `@confluentinc/kafka-javascript`, client chính thức của Confluent, dựa trên librdkafka, API tương thích KafkaJS. Ghi chú từ tài liệu: pnpm/Yarn mới hỗ trợ thử nghiệm, nên image build bằng npm.

## 5. Hệ quả

- **KT-13 đổi nghĩa**: không còn "nhất quán giữa các dịch vụ" mà là "nhất quán giữa giao dịch và xử lý bất đồng bộ" (sự kiện sang `worker`, `realtime` có thể mất, lặp, sai thứ tự). Saga không còn.
- **Bỏ** Spring Cloud Gateway, Resilience4j giữa dịch vụ, mỗi dịch vụ một database.
- **Join trong module lớn được phép** (sửa 28/10/2026): module con cùng module lớn chung một schema, nên nghiệp vụ trải nhiều bảng của một module lớn (đề nghị nhập + phiếu nhận + tồn, đơn + kiện) viết bằng một truy vấn. Ranh giới cứng chỉ còn giữa các module lớn.
- **Giữ**: SSE, Prometheus, Grafana, Tempo, Loki, Kubernetes, Playwright (E2E, thay Cypress từ FE#101). Hiện trạng 22/11/2026: `backend/deploy/` mới dựng Prometheus, Grafana, Alertmanager; **Tempo (trace) và Loki (log) chưa dựng**, vẫn giữ ý định.
- **Kho tệp là Cloudflare R2, thay SeaweedFS** (sửa 11/11/2026, commerio-backend#212): gọi qua API S3, chỉ dùng gói miễn phí (10 GB lưu trữ, 1 triệu thao tác ghi, 10 triệu thao tác đọc mỗi tháng, không tính băng thông ra). Không tự chạy kho trên VPS: máy staging 4 GB đã chật RAM, tệp nằm chung ổ với k3s (ổ dùng quá 85% thì k3s xoá image), một máy là một bản sao duy nhất; MinIO bản cộng đồng đã bị archive (25/4/2026). Ảnh sản phẩm ở bucket công khai gắn tên miền riêng (có cache của Cloudflare); đính kèm chứng từ ở bucket riêng, chỉ xem qua link ký sẵn. Máy dev và staging dùng chung bucket, tách bằng tiền tố tên tệp (`dev/`, `staging/`). R2 không có trần chi phí cứng (cảnh báo ngân sách chỉ gửi email, trễ khoảng một ngày), nên backend tự chặn: trần tổng dung lượng `STORAGE_QUOTA_BYTES` (mặc định 8 GiB), cỡ tệp ký vào URL, không gọi `ListObjects`.
- **Thêm pg-boss cho việc nền** (commerio-backend#102, `19-mo-hinh-du-lieu.md` mục 3.8, `21-hop-dong-api-fe-be.md` mục 14.5): việc gọi sàn theo lịch (lấy đơn, đồng bộ listing, làm mới token) cần lịch chạy, thử lại giãn cách, hàng việc lỗi giữ 30 ngày cho Admin chạy lại và khoá chống chạy đôi. Kafka không sẵn có các thứ đó; pg-boss nằm trong PostgreSQL nên gửi việc được trong cùng giao dịch ghi dữ liệu. Kafka vẫn chở sự kiện (mục 4).
- **Hoãn Redis** tới khi cần bộ đệm (`21` V35). Các việc từng định cho Redis làm bằng PostgreSQL: hạn mức gọi sàn ở `channel.api_usage`; khoá cập nhật tồn lên sàn và khoá relay bằng `pg_try_advisory_xact_lock` (`21` D6); `state` OAuth là token có chữ ký (`21` mục 18.4). Bớt một dịch vụ phải chạy và giám sát trên VPS.

## 6. Thư viện đề xuất (thay phần Spring)

| Việc | Trước | Sau |
|---|---|---|
| Truy cập dữ liệu, migration | Spring Data JPA, Flyway | Drizzle ORM, drizzle-kit |
| Tiền | `BigDecimal` | `decimal.js` |
| OpenAPI | springdoc-openapi | `@asteasolutions/zod-to-openapi` (sinh từ schema Zod) |
| Lỗi tập trung | `@RestControllerAdvice` | middleware lỗi Express, Problem Details (RFC 9457) |
| JWT, OAuth2 Google | Spring Security | `jose` (kiểm ID token Google bằng JWKS của Google). Bỏ thư viện OpenID client vì không làm luồng chuyển hướng OAuth2 (`Documents/21` A6). Sửa 21/10/2026 (#7) |
| Email | JavaMailSender | `nodemailer` (SMTP: Gmail ở staging, Mailpit ở máy dev). Thêm 21/10/2026 (#7) |
| Kho tệp | (SeaweedFS) | `@aws-sdk/client-s3`, `@aws-sdk/s3-request-presigner` gọi Cloudflare R2 (URL PUT ký sẵn). Thêm 11/11/2026 (commerio-backend#212) |
| Gọi API ngoài: timeout, retry, circuit breaker | Resilience4j | `cockatiel` |
| Gộp tệp PDF (vận đơn) | (không có) | `pdf-lib`. Thêm 13/11/2026 (commerio-backend#239) |
| AI | Spring AI | AI SDK (`ai`, `@ai-sdk/openai`) |
| Unit test | JUnit 6, Mockito | Vitest |
| Integration test | Testcontainers (Java) | Testcontainers for Node, Supertest |
| Số liệu, vết | Actuator, Micrometer | `prom-client`, OpenTelemetry JS, `pino` |
| Ranh giới module | (không có) | `dependency-cruiser` |

## 7. Nguồn

- Confluent, "Introducing Confluent's JavaScript Client for Apache Kafka", https://www.confluent.io/blog/introducing-confluent-kafka-javascript/, truy cập 13/10/2026
- Confluent, "confluent-kafka-javascript", https://docs.confluent.io/platform/current/clients/confluent-kafka-javascript/docs/index.html, truy cập 13/10/2026
- PostgreSQL, "Row Security Policies", https://www.postgresql.org/docs/current/ddl-rowsecurity.html, truy cập 13/10/2026
