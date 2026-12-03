/* =====================================================================================
   KhoaHoc_BoNgay_v37.sql
   -------------------------------------------------------------------------------------
   MỤC ĐÍCH
       BỎ HẲN 2 cột ngày khỏi bảng dbo.KhoaHoc:
           • NgayBatDau
           • NgayKetThuc

   LÝ DO
       Khóa học là KHUÔN MẪU dùng lại cho nhiều lớp. Ngày khai giảng và ngày kết thúc
       thuộc về TỪNG LỚP (LopHoc.NgayBatDau / LopHoc.NgayKetThucDuKien).
       Trước đây 2 cột này gây mâu thuẫn: khóa ghi khai giảng 27/11 nhưng lớp lại mở
       08/11 — không có ràng buộc nào chặn.

   ⚠ AN TOÀN — ĐỌC TRƯỚC KHI CHẠY
       1. SAO LƯU database trước (menu "Sao lưu & phục hồi" trong WinForms, hoặc
          chuột phải database → Tasks → Back Up…).
       2. Script IN RA toàn bộ giá trị 2 cột trước khi xoá (để đối chiếu nếu cần).
       3. Nếu 2 cột đang được object khác dùng (view, computed column, index) thì
          SQL Server sẽ BÁO LỖI và tự huỷ — khi đó xử lý object đó rồi chạy lại.
       4. Chạy nhiều lần vô hại: cột nào đã bị xoá thì bỏ qua.

   THỨ TỰ TRIỂN KHAI
       1) Chạy script này.
       2) Build & chạy lại API (entity đã bỏ 2 thuộc tính).
       3) Build & chạy lại WinForms.
   ===================================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;

USE QuanLyTrungTamNgoaiNgu;
GO

PRINT N'=====================================================================';
PRINT N'  v37 — BỎ CỘT NgayBatDau / NgayKetThuc KHỎI BẢNG KhoaHoc';
PRINT N'=====================================================================';

/* -------------------------------------------------------------------------------------
   1. IN GIÁ TRỊ HIỆN TẠI (để đối chiếu / khôi phục tay nếu cần)
   ------------------------------------------------------------------------------------- */
IF COL_LENGTH('dbo.KhoaHoc', 'NgayBatDau') IS NOT NULL
   AND COL_LENGTH('dbo.KhoaHoc', 'NgayKetThuc') IS NOT NULL
BEGIN
    PRINT N'--- 1. GIÁ TRỊ NGÀY ĐANG LƯU TRONG KhoaHoc ---';

    EXEC (N'SELECT MaKhoaHoc, TenKhoaHoc, NgayBatDau, NgayKetThuc FROM dbo.KhoaHoc ORDER BY MaKhoaHoc;');
END
ELSE
    PRINT N'--- 1. Hai cột ngày đã được bỏ từ trước ---';

PRINT N'';

/* -------------------------------------------------------------------------------------
   2. KIỂM TRA PHỤ THUỘC — object nào đang dùng 2 cột này
      ⚠ SQL Server 2012 (11.x) KHÔNG có cột sys.sql_expression_dependencies.referenced_minor_name
        → dùng 3 cách kiểm tra tương thích mọi phiên bản: module (view/proc/function),
          computed column và index.
   ------------------------------------------------------------------------------------- */
PRINT N'--- 2. OBJECT ĐANG THAM CHIẾU 2 CỘT (rỗng là an toàn) ---';

PRINT N'   2a. View / Function / Procedure / Trigger có nhắc tới 2 cột:';

SELECT o.name AS DoiTuong, o.type_desc AS Loai
FROM sys.sql_modules AS m
INNER JOIN sys.objects AS o ON o.object_id = m.object_id
WHERE m.definition LIKE N'%NgayBatDau%'
   OR m.definition LIKE N'%NgayKetThuc%';

PRINT N'   2b. Computed column liên quan:';

SELECT OBJECT_NAME(c.object_id) AS Bang, c.name AS Cot, c.definition AS DinhNghia
FROM sys.computed_columns AS c
WHERE c.object_id = OBJECT_ID(N'dbo.KhoaHoc')
   OR c.definition LIKE N'%NgayBatDau%'
   OR c.definition LIKE N'%NgayKetThuc%';

PRINT N'   2c. Index đang chứa 2 cột:';

SELECT i.name AS TenIndex, OBJECT_NAME(i.object_id) AS Bang
FROM sys.indexes AS i
INNER JOIN sys.index_columns AS ic
        ON ic.object_id = i.object_id
       AND ic.index_id = i.index_id
WHERE i.object_id = OBJECT_ID(N'dbo.KhoaHoc')
  AND ic.column_id IN (COLUMNPROPERTY(OBJECT_ID(N'dbo.KhoaHoc'), N'NgayBatDau',  'ColumnId'),
                       COLUMNPROPERTY(OBJECT_ID(N'dbo.KhoaHoc'), N'NgayKetThuc', 'ColumnId'));

PRINT N'   2d. CHECK constraint tham chiếu 2 cột (sẽ bị bỏ cùng):';

SELECT cc.name AS TenConstraint, cc.definition AS DinhNghia
FROM sys.check_constraints AS cc
WHERE cc.parent_object_id = OBJECT_ID(N'dbo.KhoaHoc')
  AND (cc.definition LIKE N'%NgayBatDau%' OR cc.definition LIKE N'%NgayKetThuc%');

PRINT N'';
GO

/* -------------------------------------------------------------------------------------
   3. XOÁ CỘT
   ------------------------------------------------------------------------------------- */
BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.KhoaHoc', N'U') IS NULL
    BEGIN
        THROW 50040, N'Không tìm thấy bảng dbo.KhoaHoc. Kiểm tra database đang trỏ tới.', 1;
    END

    -- 3a. Bỏ MỌI DEFAULT constraint trên 2 cột (nếu có).
    DECLARE @lenhDefault nvarchar(max) = N'';

    SELECT @lenhDefault = @lenhDefault
                        + N'ALTER TABLE dbo.KhoaHoc DROP CONSTRAINT ' + QUOTENAME(dc.name) + N';' + CHAR(13) + CHAR(10)
    FROM sys.default_constraints AS dc
    INNER JOIN sys.columns AS c
            ON c.object_id = dc.parent_object_id
           AND c.column_id = dc.parent_column_id
    WHERE dc.parent_object_id = OBJECT_ID(N'dbo.KhoaHoc')
      AND c.name IN (N'NgayBatDau', N'NgayKetThuc');

    IF LEN(@lenhDefault) > 0
    BEGIN
        EXEC sys.sp_executesql @lenhDefault;
        PRINT N'  - Đã bỏ DEFAULT constraint trên 2 cột ngày';
    END

    -- 3b. Bỏ CHECK constraint tham chiếu 2 cột — ví dụ CK_KhoaHoc_Ngay
    --     (NgayKetThuc >= NgayBatDau). Rule này hết ý nghĩa khi 2 cột bị xoá.
    DECLARE @lenhCheck nvarchar(max) = N'';

    SELECT @lenhCheck = @lenhCheck
                      + N'ALTER TABLE dbo.KhoaHoc DROP CONSTRAINT ' + QUOTENAME(cc.name) + N';' + CHAR(13) + CHAR(10)
    FROM sys.check_constraints AS cc
    WHERE cc.parent_object_id = OBJECT_ID(N'dbo.KhoaHoc')
      AND (cc.definition LIKE N'%NgayBatDau%' OR cc.definition LIKE N'%NgayKetThuc%');

    IF LEN(@lenhCheck) > 0
    BEGIN
        EXEC sys.sp_executesql @lenhCheck;
        PRINT N'  - Đã bỏ CHECK constraint liên quan tới 2 cột ngày';
    END

    IF COL_LENGTH('dbo.KhoaHoc', 'NgayBatDau') IS NOT NULL
    BEGIN
        ALTER TABLE dbo.KhoaHoc DROP COLUMN NgayBatDau;
        PRINT N'  - Đã bỏ cột NgayBatDau';
    END
    ELSE
        PRINT N'  = NgayBatDau đã không còn, bỏ qua';

    IF COL_LENGTH('dbo.KhoaHoc', 'NgayKetThuc') IS NOT NULL
    BEGIN
        ALTER TABLE dbo.KhoaHoc DROP COLUMN NgayKetThuc;
        PRINT N'  - Đã bỏ cột NgayKetThuc';
    END
    ELSE
        PRINT N'  = NgayKetThuc đã không còn, bỏ qua';

    COMMIT TRANSACTION;

    PRINT N'  ✔ ĐÃ CẬP NHẬT SCHEMA KhoaHoc.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT N'  ✘ LỖI: ' + ERROR_MESSAGE() + N' (dòng ' + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
    THROW;
END CATCH;
GO

/* -------------------------------------------------------------------------------------
   4. KIỂM TRA — không còn cột ngày nào
   ------------------------------------------------------------------------------------- */
PRINT N'--- 3. CỘT HIỆN CÓ CỦA dbo.KhoaHoc ---';

SELECT c.name AS Cot,
       t.name AS KieuDuLieu,
       CASE WHEN c.max_length = -1 THEN N'MAX'
            ELSE CAST(c.max_length AS nvarchar(10)) END AS DoDai,
       c.is_nullable AS ChoPhepNull
FROM sys.columns c
JOIN sys.types t ON t.user_type_id = c.user_type_id
WHERE c.object_id = OBJECT_ID(N'dbo.KhoaHoc')
ORDER BY c.column_id;

PRINT N'=== HOÀN TẤT v37 ===';
GO
