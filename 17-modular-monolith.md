# Quyết định kiến trúc: Modular Monolith trên Node.js và PostgreSQL

Chốt ngày 13/10/2026 (Thành). Tài liệu này thay quyết định microservices Java/Spring Boot đang viết trong Phần 3 báo cáo (`report/sections/cong-nghe.tex`, bản trên `main` repo Report ngày 13/10/2026).

## 1. Quyết định

| Hạng mục | Trước | Sau |
|---|---|---|
| Kiến trúc | 10 microservices, mỗi dịch vụ một database | **Modular monolith**: một mã nguồn, 19 module, mỗi module chia bốn lớp |
| Ngôn ngữ, framework | Java 25, Spring Boot 4.1 | **Node.js 24 LTS, Express 5, TypeScript** (đúng đề bài) |
| Kiểm chứng đầu vào | Bean Validation | **Zod 4** (đúng đề bài) |
| Cơ sở dữ liệu | PostgreSQL 18, mỗi dịch vụ một database | **PostgreSQL 18, một database, mỗi module một schema**. Đề bài ghi MongoDB, xem lý do ở mục 3 |
| Sự kiện | Kafka + outbox + saga | **Giữ Kafka + outbox**. Bỏ saga |
| Cổng vào | Spring Cloud Gateway | Bỏ. Ingress đưa vào tiến trình `api`; kiểm JWT, giới hạn tần suất, danh sách khoá là middleware Express |
| Tiến trình chạy | 10 Deployment | **Một Docker image, ba tiến trình**: `api`, `worker`, `realtime` |

## 2. Module

Mỗi phân hệ là một module (chốt 13/10/2026, bỏ cách gom 15 phân hệ thành 10 nhóm theo giao dịch, vì mọi module đã chung một giao dịch PostgreSQL). Identity tách thành `identity`, `staff`, `access` (không đặt tên `auth` vì Supabase đã có sẵn schema `auth`; đổi 16/10/2026); thêm `audit` và `files`. Tổng 19 module, mỗi module một schema cùng tên. Tên `platform` giữ nguyên.

| Module | Phân hệ | Dữ liệu |
|---|---|---|
| `platform` | Platform | Công ty, phân hệ đang bật, trạng thái khoá công ty |
| `identity` | Identity | Mật khẩu băm, liên kết Google, refresh token |
| `staff` | Identity | Tài khoản nhân viên, thư mời, công ty nhân viên làm việc, khoá tài khoản |
| `access` | Identity | Vai trò có sẵn và tuỳ biến, quyền chi tiết, vai trò của nhân viên. Mọi module kiểm quyền qua đây |
| `audit` | Platform | Nhật ký thao tác |
| `files` | Dùng chung | Thông tin tệp; nội dung ở SeaweedFS/S3 |
| `catalog` | Catalog | Danh mục, thuộc tính, sản phẩm, biến thể, quy tắc SKU |
| `pricing` | Pricing | Bảng giá chuẩn, giá theo kênh |
| `inventory` | Inventory | Tồn, giữ hàng, phiếu nhập/xuất/nhập hoàn, giá vốn, ngưỡng tồn. Nơi duy nhất đổi số tồn |
| `purchasing` | Purchasing | Nhà cung cấp, đơn mua, đợt nhận hàng |
| `sales` | Sales | Đơn hàng, kênh nguồn, hồ sơ khách hàng |
| `fulfillment` | Fulfillment | State Machine trạng thái giao, lịch sử, lô nhặt/đóng gói |
| `finance` | Finance | Hoá đơn, phiếu thu, phiếu chi, khoản thu chưa khớp, đối soát |
| `payment` | Payment | Mã thanh toán, giao dịch, trạng thái thanh toán của đơn, cấu hình cổng |
| `channel` | Channel | Gian hàng, token, ghép SKU, dữ liệu gốc sàn. Không đổi tồn |
| `inbox` | Inbox | Hội thoại, tin nhắn, nhãn, ghi chú |
| `notification` | Notification | Không có |
| `assistant` | Assistant | Tài liệu nội bộ, vector |
| `report` | Report | Bảng dựng từ sự kiện |

`platform` quản lý các công ty dùng hệ thống; `channel` quản lý các sàn mà công ty bán hàng. `inventory` giữ sổ tồn; `channel` chỉ đọc số khả dụng để đẩy lên sàn và chuyển đơn sàn cho `sales`.

Luật ranh giới:

1. Module khác chỉ được import từ `modules/<tên>/index.ts` (API công khai của module). Không import thẳng repository hay domain của module khác. `dependency-cruiser` kiểm luật này trong CI.
2. Repository của module chỉ truy vấn schema của chính nó. Không join chéo schema. Cần dữ liệu module khác thì gọi hàm trong API công khai của module đó.
3. Nghiệp vụ cần nhiều module trong **một giao dịch** (xác nhận đơn + giữ tồn, nhận hàng + tăng tồn, webhook + phiếu thu) chạy trong một transaction PostgreSQL. Transaction và ngữ cảnh công ty đi theo yêu cầu qua `AsyncLocalStorage`, nên module được gọi tự dùng chung transaction của bên gọi.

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

- `worker` đẩy tồn lên sàn, dựng bảng số liệu cho Report, gửi email. Các việc này gọi API ngoài, chậm và có thể lỗi, không được chạy trong yêu cầu HTTP.
- `realtime` chạy nhiều bản sao giữ kết nối SSE; mỗi bản sao phải nhận mọi sự kiện.
- Report nhận sự kiện làm tín hiệu để tính lại bảng số liệu. Đổi cách tính thì dựng lại bằng cách tính lại từ dữ liệu gốc, không phát lại Kafka (đổi 18/10/2026, `Documents/21` D7: dòng outbox và Kafka chỉ giữ 7 ngày).

Kafka đáp ứng cả ba: bền vững, consumer group riêng cho mỗi bản sao `realtime`, giữ thứ tự theo khoá (mã đơn, mã biến thể). Outbox vẫn cần để sự kiện không mất khi giao dịch đã commit.

Thư viện: `@confluentinc/kafka-javascript`, client chính thức của Confluent, dựa trên librdkafka, API tương thích KafkaJS. Ghi chú từ tài liệu: pnpm/Yarn mới hỗ trợ thử nghiệm, nên image build bằng npm.

## 5. Hệ quả

- **KT-13 đổi nghĩa**: không còn "nhất quán giữa các dịch vụ" mà là "nhất quán giữa giao dịch và xử lý bất đồng bộ" (sự kiện sang `worker`, `realtime` có thể mất, lặp, sai thứ tự). Saga không còn.
- **Bỏ** Spring Cloud Gateway, Resilience4j giữa dịch vụ, mỗi dịch vụ một database.
- **Giữ**: Redis (bộ đệm, giới hạn gọi sàn, khoá đẩy tồn, danh sách khoá), SeaweedFS/S3, SSE, Prometheus, Grafana, Tempo, Loki, Kubernetes, Cypress.

## 6. Thư viện đề xuất (thay phần Spring)

| Việc | Trước | Sau |
|---|---|---|
| Truy cập dữ liệu, migration | Spring Data JPA, Flyway | Drizzle ORM, drizzle-kit |
| Tiền | `BigDecimal` | `decimal.js` |
| OpenAPI | springdoc-openapi | `@asteasolutions/zod-to-openapi` (sinh từ schema Zod) |
| Lỗi tập trung | `@RestControllerAdvice` | middleware lỗi Express, Problem Details (RFC 9457) |
| JWT, OAuth2 Google | Spring Security | `jose` (kiểm ID token Google bằng JWKS của Google). Bỏ thư viện OpenID client vì không làm luồng chuyển hướng OAuth2 (`Documents/21` A6). Sửa 21/10/2026 (#7) |
| Email | JavaMailSender | `nodemailer` (SMTP: Gmail ở staging, Mailpit ở máy dev). Thêm 21/10/2026 (#7) |
| Mã xác thực hai lớp | — | TOTP RFC 6238 tự viết bằng `node:crypto`, không thêm thư viện. Thêm 21/10/2026 (#7) |
| Gọi API ngoài: timeout, retry, circuit breaker | Resilience4j | `cockatiel` |
| AI | Spring AI | AI SDK (`ai`, `@ai-sdk/openai`) |
| Unit test | JUnit 6, Mockito | Vitest |
| Integration test | Testcontainers (Java) | Testcontainers for Node, Supertest |
| Số liệu, vết | Actuator, Micrometer | `prom-client`, OpenTelemetry JS, `pino` |
| Ranh giới module | (không có) | `dependency-cruiser` |

## 7. Nguồn

- Confluent, "Introducing Confluent's JavaScript Client for Apache Kafka", https://www.confluent.io/blog/introducing-confluent-kafka-javascript/, truy cập 13/10/2026
- Confluent, "confluent-kafka-javascript", https://docs.confluent.io/platform/current/clients/confluent-kafka-javascript/docs/index.html, truy cập 13/10/2026
- PostgreSQL, "Row Security Policies", https://www.postgresql.org/docs/current/ddl-rowsecurity.html, truy cập 13/10/2026
