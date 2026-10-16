# ERD: DBML và script SQL

Sinh từ spec ERD ở repo Report (`assets/erd/*.json`). **Không sửa tay** các file ở đây; sửa spec bên Report rồi chạy lại. Quyết định dữ liệu ở `19-mo-hinh-du-lieu.md`.

| File | Dùng để |
|---|---|
| `commerio-core.dbml` | Dán vào dbdiagram.io: 47 bảng chính |
| `commerio-mo-rong.dbml` | Dán vào dbdiagram.io: 20 bảng của phân hệ tuỳ chọn, kèm bảng chính rút gọn |
| `supabase-core.sql` | Tạo nhanh các bảng chính trên một database Postgres/Supabase để xem dữ liệu (chạy trước) |
| `supabase-mo-rong.sql` | Bảng phân hệ tuỳ chọn (chạy sau, cần core) |

Database thật của backend tạo bằng migration drizzle trong `commerio-backend`. Không chạy script SQL này lên database của backend hay database staging, vì drizzle sẽ báo bảng đã tồn tại.

## Sinh lại

Trong thư mục `assets/erd` của repo Report:

```
node build_dbml.mjs <đường dẫn tới Documents>/erd
node build_sql.mjs <đường dẫn tới Documents>/erd
```
