# Đề tài đồ án chuyên ngành

**Phát triển Hệ thống Thương mại Điện tử Doanh nghiệp** — *Enterprise E-commerce Platform*

> Nhận đề tài ngày 19/09/2026. Tài liệu này chép **nguyên văn** đề bài và là **nguồn chân lý về phạm vi**. Mâu thuẫn giữa tài liệu này và bất kỳ tài liệu nào khác trong `docs/` thì lấy tài liệu này làm chuẩn.
>
> GVHD dự kiến: **ThS. Nguyễn Tuấn Khôi** (mail xin tham gia gửi 19/09/2026, chưa có phản hồi). Nhóm dự kiến: **Nguyễn Công Thành**, **Nguyễn Chí Duy Khang**.

---

## 1. Mô tả (nguyên văn)

Đề tài "Phát triển Hệ thống Thương mại Điện tử Doanh nghiệp" hướng tới việc xây dựng một giải pháp phần mềm toàn diện, đáp ứng nhu cầu chuyển đổi số và tối ưu hóa vận hành cho các doanh nghiệp bán lẻ hiện đại. Trong bối cảnh thị trường trực tuyến đòi hỏi sự thích ứng liên tục, một nền tảng có kiến trúc module linh hoạt, hiệu năng cao và khả năng mở rộng tốt là yếu tố then chốt để doanh nghiệp bứt phá và duy trì lợi thế cạnh tranh.

Mục tiêu cốt lõi của dự án là phát triển một ứng dụng web fullstack hoàn chỉnh, bao quát toàn bộ chuỗi cung ứng và quy trình bán hàng. Hệ thống cung cấp các phân hệ quản trị chuyên sâu bao gồm: quản lý danh mục và biến thể sản phẩm, kiểm soát kho vận chặt chẽ (phiếu nhập/xuất, cảnh báo ngưỡng tồn kho), giỏ hàng, và hệ thống duyệt đơn (Fulfillment) tự động hóa dựa trên State Machine. Đồng thời, dự án giải quyết triệt để bài toán tài chính thông qua module quản lý hóa đơn, chứng từ thu chi và tích hợp trực tiếp các cổng thanh toán phổ biến như VNPay, MoMo, ZaloPay và VietQR.

Về mặt công nghệ, dự án ứng dụng các bộ công cụ tiên tiến mang tiêu chuẩn công nghiệp. Frontend được tối ưu hóa với Next.js 16, React 19 và TailwindCSS, đảm bảo tốc độ tải trang và trải nghiệm mượt mà. Backend được thiết kế bằng Node.js/Express và TypeScript theo kiến trúc 4 lớp chuẩn Enterprise, kết hợp cơ sở dữ liệu MongoDB và bộ đệm Redis. Hệ thống thiết lập cơ chế bảo mật nghiêm ngặt với xác thực OAuth2/JWT và phân quyền chi tiết theo vai trò (Role-Based Access Control) cho Admin, Sale và Khách hàng.

Điểm nổi bật của đề tài là việc tích hợp các công nghệ nâng cao như Trợ lý AI hỗ trợ tư vấn tức thời và hệ thống thông báo thời gian thực (Websocket/SSE). Hơn nữa, dự án đảm bảo tính ổn định cao thông qua quy trình kiểm thử tự động (Unit Test, E2E) và được đóng gói, triển khai hạ tầng mạnh mẽ qua Docker, Kubernetes. Các công cụ giám sát vận hành (Prometheus, Grafana) cũng được áp dụng để theo dõi "sức khỏe" hệ thống.

Nhìn chung, đề tài cung cấp một hệ sinh thái thương mại điện tử trọn vẹn, không chỉ nâng tầm trải nghiệm mua sắm của người dùng cuối mà còn là công cụ quản trị đắc lực, sẵn sàng chịu tải và vận hành trong môi trường doanh nghiệp thực tế.

## 2. Yêu cầu (nguyên văn)

Để hiện thực hóa mục tiêu phát triển Hệ thống Thương mại Điện tử Doanh nghiệp một cách toàn diện, quá trình thực hiện dự án được chia thành các nhóm nhiệm vụ cụ thể và liên kết chặt chẽ với nhau. Bước đầu tiên mang tính chất nền tảng là tiến hành khảo sát và phân tích chuyên sâu các quy trình nghiệp vụ kinh doanh. Từ đó, tiến hành xây dựng tài liệu Đặc tả yêu cầu phần mềm (SRS) hoàn chỉnh, bao gồm việc thiết kế chi tiết các biểu đồ Use Case, luồng dữ liệu (DFD), sơ đồ thực thể kết hợp (ERD), cũng như tài liệu REST API Spec theo chuẩn mực OpenAPI/Swagger. Song song với đó, hệ thống UI Design System được thiết kế nhằm đảm bảo tính đồng nhất và tối ưu hóa trải nghiệm người dùng trên toàn hệ thống.

Khi bản thiết kế hoàn thiện, nhiệm vụ tiếp theo là thiết lập kiến trúc nền tảng (Base Architecture) với các tiêu chuẩn công nghiệp. Ở phía Backend, hệ thống được thiết kế theo mô hình 4 lớp chuẩn Enterprise, cấu hình quản lý lỗi tập trung và kiểm chứng dữ liệu bằng Zod. Phía Frontend được thiết lập vững chắc bằng Next.js 16, React 19 cùng TailwindCSS v4. Toàn bộ quy trình phát triển được chuẩn hóa thông qua mô hình Git Flow và sử dụng Docker Compose để đồng bộ hóa các dịch vụ cơ sở dữ liệu cốt lõi như MongoDB và Redis.

Trọng tâm của đề tài nằm ở nhiệm vụ lập trình và phát triển các phân hệ nghiệp vụ. Trước hết là thiết lập cơ chế xác thực bảo mật OAuth2/JWT và phân quyền chi tiết theo vai trò (RBAC) cho người quản trị, nhân viên bán hàng và khách hàng. Kế đến, dự án tiến hành xây dựng các module quản trị danh mục sản phẩm, biến thể, lưu trữ hình ảnh, và thiết lập luồng quản lý kho bãi với tính năng cảnh báo tồn kho tự động. Đặc biệt, nghiệp vụ xử lý đơn hàng đòi hỏi việc xây dựng một State Machine phức tạp để quản lý chặt chẽ vòng đời của quy trình duyệt đơn và giao hàng. Đồng thời, nhiệm vụ tích hợp phân hệ tài chính được thực hiện nhằm kiểm soát hóa đơn, chứng từ thu chi, kết hợp cùng các cổng thanh toán trực tuyến phổ biến như VNPay, MoMo, ZaloPay và VietQR để tự động hóa luồng dòng tiền.

Để nâng cao giá trị thực tiễn, dự án còn thực hiện nhiệm vụ nghiên cứu và tích hợp các công nghệ nâng cao như hệ thống thông báo thời gian thực (Websocket/SSE) và ứng dụng Trợ lý AI để tối ưu dịch vụ tư vấn khách hàng. Cuối cùng, hệ thống sẽ trải qua quá trình kiểm thử tự động nghiêm ngặt (Unit Test, E2E Test), tối ưu hóa bộ đệm và hiệu năng. Sản phẩm hoàn thiện được đóng gói bằng Docker, triển khai lên hạ tầng Kubernetes và tích hợp hệ thống giám sát vận hành Prometheus, Grafana, khép lại bằng việc nghiệm thu và hoàn thiện quyển báo cáo tổng kết chỉn chu nhất.

## 3. Tài liệu tham khảo (theo đề bài)

1. Vercel. (2026). *Next.js Documentation*. Vercel Inc.
2. Meta. (2026). *React Documentation*. Meta Platforms, Inc.
3. Microsoft. (2026). *The TypeScript Handbook*. Microsoft Corporation.
4. Fowler, M. (2002). *Patterns of Enterprise Application Architecture*. Addison-Wesley Professional.
5. Shannon, C., & Chodorow, K. (2023). *MongoDB: The Definitive Guide*, 4th Edition. O'Reilly Media.
6. Burns, B., Beda, J., Hightower, K., & Evenson, L. (2022). *Kubernetes: Up and Running*, 3rd Edition. O'Reilly Media.
7. Laudon, K. C., & Traver, C. G. (2024). *E-Commerce 2024: Business, Technology and Society*, 18th Edition. Pearson.
8. Parecki, A. (2018). *OAuth 2.0 Simplified*. Lulu.com.
9. Richardson, C. (2018). *Microservices Patterns: With examples in Java*. Manning Publications.
10. Volz, J. (2023). *Prometheus: Up & Running*, 2nd Edition. O'Reilly Media.
11. Banks, A., & Porcello, E. (2020). *Learning React: Modern Patterns for Developing React Apps*. O'Reilly Media.
12. Holmes, S., & Harrop, C. (2019). *Getting MEAN with Mongo, Express, Angular, and Node*, 2nd Edition. Manning Publications.
13. Turnbull, J. (2022). *The Docker Book: Containerization is the new virtualization*. James Turnbull.
14. Freeman, A. (2023). *Pro Next.js with React, TypeScript, and Tailwind CSS*. Apress.
15. Evans, E. (2003). *Domain-Driven Design: Tackling Complexity in the Heart of Software*. Addison-Wesley Professional.
16. Martin, R. C. (2008). *Clean Code: A Handbook of Agile Software Craftsmanship*. Prentice Hall.
17. Newman, S. (2019). *Building Microservices: Designing Fine-Grained Systems*, 2nd Edition. O'Reilly Media.
18. Mozilla Developer Network (MDN). (2026). *HTTP Status Codes and Web Security Protocols*. Mozilla Foundation.
19. Redis Ltd. (2026). *Redis Documentation and Caching Strategies*. Redis.
20. Cypress.io. (2026). *Cypress End-to-End Testing Documentation*. Cypress.io.

> Danh mục này do đề bài đưa, chưa kiểm tra từng mục. Mục 1, 2, 3, 18, 19, 20 là tài liệu trực tuyến, khi trích dẫn phải ghi URL và ngày truy cập. Bản tiếng Anh của đề bài dùng cùng danh mục này.

---

## 4. Bản tiếng Anh (nguyên văn)

### Title

Enterprise E-commerce Platform

### Description

The project 'Developing an Enterprise E-commerce Platform' aims to build a comprehensive software solution that meets the demands of digital transformation and operational optimization for modern retail businesses. In the context of an online market that requires continuous adaptation, a platform with a flexible modular architecture, high performance, and excellent scalability is a key factor for businesses to break through and maintain a competitive edge.

The core objective of the project is to develop a complete full-stack web application encompassing the entire supply chain and sales process. The system provides in-depth management modules, including: product catalog and variant management, strict inventory control (inbound/outbound receipts, low stock alerts), a shopping cart, and an automated order approval (Fulfillment) system based on a State Machine. Simultaneously, the project thoroughly solves the financial aspect through an invoice and payment receipt management module, integrating directly with popular payment gateways such as VNPay, MoMo, ZaloPay, and VietQR.

Technologically, the project applies advanced, industry-standard toolsets. The frontend is optimized with Next.js 16, React 19, and Tailwind CSS, ensuring fast page load speeds and a seamless user experience. The backend is designed using Node.js/Express and TypeScript following a standard 4-layer Enterprise architecture, combined with a MongoDB database and Redis caching. The system establishes a strict security mechanism with OAuth2/JWT authentication and detailed Role-Based Access Control (RBAC) for Admins, Sales Representatives, and Customers.

A highlight of the project is the integration of advanced technologies such as an AI Assistant for real-time consultation and a real-time notification system (Websocket/SSE). Furthermore, the project ensures high stability through automated testing processes (Unit Test, E2E) and is robustly packaged and deployed via Docker and Kubernetes. System observability tools (Prometheus, Grafana) are also implemented to monitor system 'health'.

Overall, the project provides a complete e-commerce ecosystem that not only elevates the shopping experience for end-users but also serves as a powerful management tool, ready to handle high loads and operate reliably in real-world enterprise environments.

### Requirements

To comprehensively realize the objective of developing the Enterprise E-commerce Platform, the project implementation process is divided into specific, closely interconnected task groups. The foundational first step involves conducting an in-depth survey and analysis of business workflows. Based on this, a complete Software Requirements Specification (SRS) is developed, which includes the detailed design of Use Case diagrams, Data Flow Diagrams (DFD), Entity-Relationship Diagrams (ERD), and REST API documentation adhering to OpenAPI/Swagger standards. Concurrently, a UI Design System is designed to ensure visual consistency and optimize the user experience across the entire system.

Once the design phase is finalized, the subsequent task is to establish the base architecture using industry standards. On the backend, the system is structured following a standard 4-layer Enterprise architecture, configured with centralized error handling and data validation utilizing Zod. The frontend is solidly built with Next.js 16, React 19, and TailwindCSS v4. The entire development workflow is standardized through the Git Flow model, utilizing Docker Compose to synchronize core database services such as MongoDB and Redis for the local environment.

The core of the project lies in the programming and development of business modules. Initially, a secure OAuth2/JWT authentication mechanism and detailed Role-Based Access Control (RBAC) are established for administrators, sales representatives, and customers. Next, the project focuses on building modules for managing product catalogs, variants, and media storage, alongside setting up inventory workflows equipped with automated low-stock alerts. In particular, order processing requires the implementation of a complex State Machine to strictly manage the lifecycle of order approvals and fulfillment. Simultaneously, the financial module integration is executed to systematically control invoices and payment receipts, combined with popular online payment gateways such as VNPay, MoMo, ZaloPay, and VietQR to automate the cash flow process.

To enhance its practical value, the project also undertakes the research and integration of advanced technologies, including a real-time notification system (Websocket/SSE) and an AI Assistant to optimize customer consulting services. Finally, the system will undergo rigorous automated testing (Unit Tests, E2E Tests), caching optimization, and performance tuning. The finished product is packaged using Docker, deployed on a Kubernetes infrastructure, and integrated with operational observability tools like Prometheus and Grafana, concluding with final project acceptance and the completion of a polished graduation report.
