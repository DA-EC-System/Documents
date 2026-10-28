# Danh sách biểu đồ của báo cáo và phân công

> Nguồn: đề bài (`docs/00` dòng 25), khung báo cáo (`docs/06`), báo cáo `report/main.tex` (13/10/2026), quyết định kiến trúc (`docs/17`), design pattern (`docs/16`), phân công gói (`docs/14` mục 1). Soạn 13/10/2026.
> Phân công chốt ngày 13/10/2026 (Thành).

## 1. Hiện trạng

Báo cáo đang có Phần 1–4. Phân tích yêu cầu, Thiết kế, Hiện thực, Kiểm thử–triển khai, Tổng kết còn comment trong `main.tex`.

Đã có:
- kiến trúc tổng thể (TikZ, `sections/cong-nghe.tex`), **phải vẽ lại** theo `docs/17`: một image, ba tiến trình `api`, `worker`, `realtime`, không còn API Gateway;
- 12 biểu đồ Use Case (`assets/uc/`); gói SF phải vẽ lại theo `docs/15`;
- ERD bản nháp (`assets/erd/`): 8 hình chi tiết, 1 hình tổng quát, DBML bảng chính và mở rộng (`docs/19`).

## 2. Biểu đồ cần có, theo phần của báo cáo

| Phần / mục | Diagram | Số hình | Đề bài bắt buộc | Nội dung |
|---|---|---|---|---|
| 2. Giải pháp → Hướng giải pháp | Activity có swimlane: quy trình nghiệp vụ | 4 | Không; phục vụ bước "khảo sát quy trình" của đề bài | Bán hàng → thu tiền (đơn hộp thư, đơn tạo tay); Mua hàng → nhập kho; Xử lý đơn sàn; Đối soát tiền sàn |
| 2. Giải pháp → Các phân hệ chức năng | Package diagram | 1 | Không | 6 module lớn, các module con và chiều phụ thuộc theo lớp (`docs/17` mục 2, sửa 28/10/2026) |
| 3. Công nghệ → Kiến trúc tổng thể | Kiến trúc tổng thể | 1 (vẽ lại) | | Theo `docs/17` |
| 4. Use Case | Use Case tổng quát + 11 gói | đã có | **Có** | SF vẽ lại theo `docs/15` |
| 4. Use Case → đặc tả UC-SF-05 | Activity | 1 | Không | Đơn không đủ hàng, nhiều nhánh. UC-SF-03, UC-PF-10 trỏ về activity ở Phần 2, không vẽ lại |
| 5. Phân tích yêu cầu | DFD mức 0 (ngữ cảnh) | 1 | **Có** | Hệ thống là một tiến trình; tác nhân ngoài theo `docs/14` mục 2.2 |
| | DFD mức 1 | 1 | **Có** | Mỗi module lớn một tiến trình, kho dữ liệu ứng với schema của module lớn (6 schema) |
| | DFD mức 2 | 2 (+1 nếu kịp) | **Có** | Bán hàng và duyệt đơn; Kết nối sàn; (Thanh toán) |
| | State diagram | 3 | Không; đề bài nêu "State Machine" | Đơn hàng, phiếu xuất, hoá đơn |
| 6. Thiết kế | ERD theo module lớn | 6 (bản nháp 8 hình theo 19 module cũ phải vẽ lại) | **Có** | Mỗi module lớn (một schema) một hình ở `report/assets/erd/`; thiết kế dữ liệu ở `docs/19` (viết lại 28/10/2026) |
| | ERD tổng | 1 (đã có bản nháp) | **Có** | Bảng chính và quan hệ chính, không có cột |
| | Class diagram cho pattern | 4 | Không | `docs/16` dòng #1, #4, #8, #9 |
| | Sequence diagram | 6 | Không | Nhận đơn sàn; Thanh toán qua cổng; Duyệt đơn → xuất kho; Đẩy tồn lên sàn; Tạo đơn từ hội thoại; Middleware (`docs/16` #11) |
| 8. Kiểm thử và triển khai | Deployment diagram | 1 | Không; đề bài yêu cầu Docker, K8s, giám sát | 3 tiến trình, PostgreSQL, Redis, Kafka, Ingress, Prometheus, Grafana |
| | CI/CD và Git Flow | 1 | Không | Bỏ nếu báo cáo dài |

REST API Spec (OpenAPI) và UI Design System là sản phẩm bắt buộc nhưng không phải biểu đồ, không nằm trong danh sách này.

## 3. Phân công

Nguyên tắc: biểu đồ thuộc gói nào thì người giữ gói đó vẽ (`docs/14` mục 1); biểu đồ chung toàn hệ thống giao Thành.

**ERD đã xong bản nháp** (Thành, 13/10/2026): 8 hình chi tiết, 1 hình tổng quát, 2 bản DBML (`docs/19`). Việc còn lại về ERD chỉ là soát (mã S), không tính vào số hình phải vẽ.

### Soát ERD (làm trước, ưu tiên 1)

| # | Người | Hình cần soát | Quyết định cần xác nhận (`docs/19` mục 2) |
|---|---|---|---|
| S1 | Thành | `nen-tang`, `tro-ly-bao-cao` | D2–D5, D25–D26 |
| S2 | Khoa | `san-pham-gia`, `kho-mua-hang`, `ban-hang` | D6–D16 |
| S3 | Khang | `thanh-toan`, `tai-chinh`, `kenh` | D11, D12, D17–D24 |
| S4 | Thành | `tong-quat` và hai bản DBML, sau S1–S3 | D1 (cả nhóm) |

### Thành (PI, NO, AI, RP, thanh toán + phần chung)

| # | Biểu đồ | Phần | Ưu tiên |
|---|---|---|---|
| T1 | DFD mức 0 | 5 | 1 |
| T2 | DFD mức 1 | 5 | 1 |
| T3 | DFD mức 2: Thanh toán (chuyển từ Khang) | 5 | 1 |
| T4 | Package diagram 6 module lớn | 2 | 2 |
| T5 | Vẽ lại kiến trúc tổng thể theo `docs/17` | 3 | 2 |
| T7 | Sequence: middleware xác thực → phân quyền → kiểm dữ liệu (`docs/16` #11) | 6 | 4 |
| T8 | Deployment diagram | 8 | 5 |
| T9 | CI/CD và Git Flow (tuỳ chọn) | 8 | 5 |
| G7 | Class: Strategy + Factory cổng thanh toán (`docs/16` #9, chuyển từ Khang) | 6 | 4 |
| G9 | Sequence: Thanh toán qua cổng (chuyển từ Khang) | 6 | 4 |

### Khoa (CP, IN, PU, SF)

| # | Biểu đồ | Phần | Ưu tiên |
|---|---|---|---|
| K1 | DFD mức 2: Bán hàng và duyệt đơn | 5 | 1 |
| K2 | State: đơn hàng (dùng chung cho `docs/16` #8) | 5 | 2 |
| K3 | State: phiếu xuất | 5 | 2 |
| K4 | Activity: Mua hàng → nhập kho | 2 | 3 |
| K5 | Activity: UC-SF-05 đơn không đủ hàng | 4 | 3 |
| K6 | Class: State của đơn hàng (`docs/16` #8) | 6 | 4 |
| K7 | Sequence: Duyệt đơn → xuất kho | 6 | 4 |
| K8 | Sequence: Đẩy tồn lên sàn (`docs/16` #2) | 6 | 4 |
| K9 | Sequence: Tạo đơn từ hội thoại (chuyển từ Khang; dựng `Order` bằng Builder, `docs/16` #7) | 6 | 4 |

Ngoài biểu đồ: sửa các đặc tả UC-SF lệch quy tắc nghiệp vụ ở `docs/19` mục 4 trước khi vẽ K1, K2, vì hai hình này dùng đúng tên trạng thái của QT-25.

### Khang (PF, CH, IB)

| # | Biểu đồ | Phần | Ưu tiên |
|---|---|---|---|
| G1 | DFD mức 2: Kết nối sàn | 5 | 1 |
| G2 | State: hoá đơn | 5 | 2 |
| G3 | Activity: Xử lý đơn sàn | 2 | 3 |
| G4 | Activity: Đối soát tiền sàn | 2 | 3 |
| G5 | Class: Adapter + Abstract Factory nhiều sàn (`docs/16` #1) | 6 | 4 |
| G6 | Class: Template Method webhook (`docs/16` #4) | 6 | 4 |
| G8 | Sequence: Nhận đơn sàn | 6 | 4 |
| T6 | Activity: Bán hàng → thu tiền (chuyển từ Thành) | 2 | 3 |

Số hình phải vẽ: Thành 10 (T9 tuỳ chọn), Khang 8, Khoa 9. Ngày 16/10/2026 chuyển G7, G9 sang Thành vì Thành làm thanh toán; T6 sang Khang. So với bản trước: ERD chuyển thành việc soát; Khang chuyển DFD mức 2 Thanh toán cho Thành và sequence Tạo đơn từ hội thoại cho Khoa.

### Issue trên GitHub (repo `Report`, nhãn `biểu đồ`)

| Issue | Người | Gồm |
|---|---|---|
| Report#33 | Thành | S1, S4 |
| Report#34 | Thành | T1, T2, T3 |
| Report#35 | Thành | T4, T5, T8, T9 |
| Report#36 | Thành | G7, G9, T7 |
| Report#37 | Khang | S3, G1 |
| Report#38 | Khang | G2, G3, G4, T6 |
| Report#39 | Khang | G5, G6, G8 |
| Report#40 | Khoa | S2, K1 |
| Report#41 | Khoa | K2, K3, K4, K5 |
| Report#42 | Khoa | K6, K7, K8, K9 |

## 4. Thứ tự và phụ thuộc

| Ưu tiên | Nhóm | Lý do |
|---|---|---|
| 1 | Soát ERD, DFD | Đề bài bắt buộc; ERD là cơ sở để viết migration |
| 2 | State, package, kiến trúc | State đơn hàng dùng ở cả SRS lẫn pattern #8 |
| 3 | Activity | Phần khảo sát nghiệp vụ |
| 4 | Class, sequence | Khi thiết kế chi tiết |
| 5 | Deployment, CI/CD | Khi dựng Docker, K8s |

Phụ thuộc phải giữ:
- **T2 trước K1, G1, T3.** DFD mức 2 phải cân bằng với tiến trình cha ở mức 1: luồng vào, ra của tiến trình cha bằng tổng luồng của các tiến trình con.
- **S1–S3 trước S4.** Sửa ERD module nào thì sửa luôn ERD tổng. Sửa bằng file `.json` rồi chạy `node build_erd.mjs <file>.json`, không sửa tay `.drawio`; chạy thêm `node build_dbml.mjs` để DBML khớp.
- **Kho dữ liệu trong DFD khớp với schema trong ERD.** Đặt tên kho theo tên schema của module lớn (`D-order`, `D-product`…) để dò chéo được.
- **K2 trước K6.** Class diagram của pattern State dùng đúng danh sách trạng thái ở state diagram.

## 5. Quy ước vẽ

- Công cụ: skill `drawio-academic-skills`, giống biểu đồ Use Case.
- Lưu `.drawio` và `.png` trong `report/assets/<loại>/`: `dfd/`, `erd/`, `state/`, `activity/`, `sequence/`, `class/`, `deploy/`, `arch/`.
- Tên file theo mã task và nội dung, ví dụ `report/assets/state/k2-don-hang.drawio`.
- DFD dùng một bộ ký hiệu cho cả báo cáo (Yourdon/DeMarco hoặc Gane–Sarson); chốt ở T1.
- Nhãn trên hình bằng tiếng Việt; tên lớp, bảng, cột bằng tiếng Anh theo quy ước `CLAUDE.md`.
