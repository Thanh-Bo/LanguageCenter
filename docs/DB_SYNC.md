# 🔄 Đồng bộ database cho cả nhóm

Mục tiêu: mọi máy trong nhóm có **cùng schema + cùng dữ liệu** với máy đã push code.

> ⚠️ **3 thứ KHÔNG nằm trong git** (đã bị `.gitignore` chặn) — mỗi máy phải tự tạo:
> `appsettings.Development.json` · User Secrets (`Jwt:Key`) · database `QuanLyTrungTamNgoaiNgu`
>
> ✅ Database thì **đã có sẵn trong repo** dưới dạng script: `database/backup file 2.sql`.

---

## Cách làm

### 1. Xoá toàn bộ dữ liệu + schema

Mở **`database/Drop_ToanBo_Schema_Data.sql`** trong SSMS:

1. Đổi `DECLARE @CheDo nvarchar(10) = N'THU';` → `N'XOA'`
2. `F5`

→ Xoá sạch view / procedure / function / khoá ngoại / 32 bảng (giữ lại database trống).

### 2. Chạy file dữ liệu đầy đủ

Mở **`database/backup file 2.sql`** → `F5`.

File chứa **schema + toàn bộ dữ liệu + tài khoản** (sinh bằng SSMS → *Tasks → Generate Scripts*,
`Types of data to script = Schema and data`). Đầu file có guard `IF DB_ID(...) IS NULL CREATE DATABASE`
nên máy chưa có database vẫn chạy được.

Đợi 1–3 phút. Xong thì kiểm tra:

```sql
USE QuanLyTrungTamNgoaiNgu;
SELECT 'TaiKhoan' t, COUNT(*) n FROM dbo.TaiKhoan
UNION ALL SELECT 'HocVien',   COUNT(*) FROM dbo.HocVien
UNION ALL SELECT 'LopHoc',    COUNT(*) FROM dbo.LopHoc
UNION ALL SELECT 'CaHoc',     COUNT(*) FROM dbo.CaHoc
UNION ALL SELECT 'DangKyHoc', COUNT(*) FROM dbo.DangKyHoc
UNION ALL SELECT 'HocPhi',    COUNT(*) FROM dbo.HocPhi
UNION ALL SELECT 'DiemSo',    COUNT(*) FROM dbo.DiemSo
UNION ALL SELECT 'DiemDanh',  COUNT(*) FROM dbo.DiemDanh
ORDER BY t;
```

> Máy **chưa có database** thì bỏ qua bước 1 — chạy thẳng `backup file 2.sql` là đủ
> (guard tự tạo database rỗng rồi dựng schema + dữ liệu).

---

## Bắt buộc trên MỌI máy — cấu hình & khoá JWT

### 1. `appsettings.Development.json`

```powershell
cd backend\LanguageCenter.Api
copy appsettings.Development.sample.json appsettings.Development.json
```

Sửa `Server=` cho đúng instance SQL của máy (`localhost\SQLEXPRESS` với bản Express).

### 2. `Jwt:Key` (mỗi máy một khoá riêng)

```powershell
cd backend\LanguageCenter.Api
dotnet user-secrets set "Jwt:Key" "<CHUỖI_BASE64_64_BYTE>"
```

Sinh khoá:

```powershell
[Convert]::ToBase64String((1..64 | ForEach-Object { [byte](Get-Random -Maximum 256) }))
```

---

## Checklist

| # | Việc | Kiểm tra |
|---|---|---|
| 1 | SQL Server chạy | SSMS connect `localhost\SQLEXPRESS` |
| 2 | Đã chạy `Drop_ToanBo_Schema_Data.sql` (`XOA`) rồi `backup file 2.sql` | `SELECT COUNT(*) FROM dbo.TaiKhoan;` > 0 |
| 3 | Có `appsettings.Development.json` | file tồn tại trong `backend/LanguageCenter.Api/` |
| 4 | Có `Jwt:Key` | `dotnet user-secrets list` |
| 5 | API chạy | `http://localhost:5204/health/database` → `Healthy` |
| 6 | Đăng nhập được | `ADMIN001` + mật khẩu đã dùng |
| 7 | Web chạy | `cd web\HUITLINGO` → `npm install` → `npm run dev` |
| 8 | WinForms chạy | `dotnet run --project winforms\LanguageCenter.WinForms` |

---

## Khi nào phải sinh lại `backup file 2.sql`

Sau khi sửa dữ liệu quan trọng (thêm lớp / giáo viên / học viên mẫu, đổi đầu điểm…):

1. Tắt API + WinForms
2. Chuột phải DB → **Tasks → Generate Scripts**
3. *Choose Objects*: **Script entire database and all database objects**
4. *Set Scripting Options*: **Save to file**, encoding **Unicode (UTF-8 with signature)**, bấm **Advanced**:
   `Types of data to script` = **Schema and data** · `Script for Server Version` = **SQL Server 2012** · `Script Statistics` = **False**
5. Thay khối `CREATE DATABASE ... FILENAME = N'...'` ở đầu file bằng:

```sql
USE [master]
GO
IF DB_ID(N'QuanLyTrungTamNgoaiNgu') IS NULL
    CREATE DATABASE [QuanLyTrungTamNgoaiNgu];
GO
USE [QuanLyTrungTamNgoaiNgu]
GO
```

6. Lưu đè `database/backup file 2.sql`

---

