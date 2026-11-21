# ERD: DBML và script SQL

Sinh từ mô hình dữ liệu ở repo Report (`assets/erd/model.json`), mô hình này lại sinh từ snapshot drizzle của backend. **Không sửa tay** các file ở đây; đổi `schema.ts` ở backend rồi chạy lại. Thiết kế dữ liệu ở `19-mo-hinh-du-lieu.md`. Số bảng theo `19` mục 3.7 là 82 (thêm `channel.api_usage`, commerio-backend#102); hai file dưới còn 81 bảng tới khi sinh lại từ backend sau khi nhánh #102 merge.

> **Đã cũ (ghi 22/11/2026):** hai file dưới sinh lúc app có 82 bảng; code `main` có 99 bảng (`backend/db/SCHEMA.md` V132), 100 khi commerio-backend#526 merge. Chưa sinh lại từ repo Report. Tra số bảng, cột, ràng buộc ở `backend/db/SCHEMA.md` và `backend/db/schema/<schema>.md`.


| File | Dùng để |
|---|---|
| `commerio.dbml` | Dán vào dbdiagram.io: 82 bảng của 6 schema (`core`, `product`, `order`, `finance`, `channel`, `insight`), enum, khoá ngoại thật và tham chiếu logic giữa module con trong cùng module lớn (chú thích `// logic`) |
| `commerio.sql` | Tạo nhanh 82 bảng trên một database Postgres/Supabase sạch để xem dữ liệu: enum, khoá chính, duy nhất, khoá ngoại, CHECK như migration của backend; không có RLS, quyền, seed |

Database thật của backend tạo bằng migration drizzle trong `commerio-backend`. Không chạy script SQL này lên database của backend hay database staging.

## Sinh lại

Trong thư mục `assets/erd` của repo Report:

```
node from_snapshot.mjs <đường dẫn tới commerio-backend>
node build_dbml.mjs <đường dẫn tới Documents>/erd
node build_sql.mjs <đường dẫn tới Documents>/erd
```
