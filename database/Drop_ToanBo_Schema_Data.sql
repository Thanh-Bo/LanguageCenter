/* =====================================================================================
   Drop_ToanBo_Schema_Data.sql
   -------------------------------------------------------------------------------------
   MỤC ĐÍCH
       Xoá SẠCH database: TOÀN BỘ dữ liệu + TOÀN BỘ đối tượng schema
       (view → procedure → function → khoá ngoại → table), tuỳ chọn xoá luôn DATABASE.

       Dùng để:
         • "Về 0" trước khi chạy file Generate Scripts (Schema + Data) để KIỂM CHỨNG
           file đó dựng lại được từ đầu.
         • Dọn database rác trên máy khác.

   ⚠ CẢNH BÁO
       • KHÔNG THỂ HOÀN TÁC. Chạy trên ĐÚNG database ghi ở mục USE bên dưới.
       • Phải TẮT API / WinForms trước khi xoá (kết nối đang mở sẽ chặn DROP DATABASE).
       • SAO LƯU trước: WinForms → "Sao lưu & phục hồi" → "Sao lưu ngay".

   CÁCH CHẠY
       1. Để @CheDo = N'THU'  → F5: chỉ LIỆT KÊ những gì sẽ bị xoá, không xoá gì.
       2. Đổi thành @CheDo = N'XOA' → F5: xoá thật.
       3. Muốn xoá luôn database (không chỉ các đối tượng):
              @XoaCaDatabase = 1
          → sau đó phải tự tạo lại DB trống rồi mới chạy script dựng schema.
   ===================================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;

USE QuanLyTrungTamNgoaiNgu;
GO

BEGIN TRY
    /* -----------------------------------------------------------------------------
       0. THAM SỐ
       ----------------------------------------------------------------------------- */
    DECLARE @CheDo         nvarchar(10) = N'THU';   -- N'THU' | N'XOA'
    DECLARE @XoaCaDatabase bit          = 0;        -- 1 = DROP DATABASE (nguy hiểm)

    /* -----------------------------------------------------------------------------
       1. LIỆT KÊ HIỆN TRẠNG
       ----------------------------------------------------------------------------- */
    PRINT N'--- Đối tượng hiện có trong database ---';

    SELECT N'VIEW'      AS [Loại], COUNT(*) AS [Số lượng] FROM sys.views      WHERE is_ms_shipped = 0
    UNION ALL
    SELECT N'PROCEDURE',           COUNT(*) FROM sys.procedures               WHERE is_ms_shipped = 0
    UNION ALL
    SELECT N'FUNCTION',            COUNT(*) FROM sys.objects WHERE type IN ('FN','IF','TF') AND is_ms_shipped = 0
    UNION ALL
    SELECT N'FOREIGN KEY',         COUNT(*) FROM sys.foreign_keys
    UNION ALL
    SELECT N'TABLE',               COUNT(*) FROM sys.tables                   WHERE is_ms_shipped = 0;

    PRINT N'--- Danh sách bảng sẽ bị xoá ---';

    SELECT t.name AS [Bảng], SUM(p.[rows]) AS [Số dòng]
    FROM sys.tables AS t
    INNER JOIN sys.partitions AS p
            ON p.object_id = t.object_id AND p.index_id IN (0, 1)
    WHERE t.is_ms_shipped = 0
    GROUP BY t.name
    ORDER BY t.name;

    IF @CheDo <> N'XOA'
    BEGIN
        PRINT N'';
        PRINT N'*** CHẾ ĐỘ THỬ — chưa xoá gì. Đổi @CheDo = N''XOA'' rồi chạy lại.';
        RETURN;
    END

    /* -----------------------------------------------------------------------------
       2. XOÁ ĐỐI TƯỢNG (1 transaction)
       ----------------------------------------------------------------------------- */
    BEGIN TRANSACTION;

    DECLARE @sql nvarchar(max);

    -- 2a. VIEW (phải xoá trước bảng để không còn object trỏ tới bảng đã mất)
    SET @sql = N'';

    SELECT @sql = @sql
                + N'DROP VIEW ' + QUOTENAME(SCHEMA_NAME(v.schema_id)) + N'.' + QUOTENAME(v.name)
                + N';' + CHAR(13) + CHAR(10)
    FROM sys.views AS v
    WHERE v.is_ms_shipped = 0;

    IF LEN(@sql) > 0 EXEC sys.sp_executesql @sql;

    -- 2b. PROCEDURE
    SET @sql = N'';

    SELECT @sql = @sql
                + N'DROP PROCEDURE ' + QUOTENAME(SCHEMA_NAME(p.schema_id)) + N'.' + QUOTENAME(p.name)
                + N';' + CHAR(13) + CHAR(10)
    FROM sys.procedures AS p
    WHERE p.is_ms_shipped = 0;

    IF LEN(@sql) > 0 EXEC sys.sp_executesql @sql;

    -- 2c. FUNCTION
    SET @sql = N'';

    SELECT @sql = @sql
                + N'DROP FUNCTION ' + QUOTENAME(SCHEMA_NAME(o.schema_id)) + N'.' + QUOTENAME(o.name)
                + N';' + CHAR(13) + CHAR(10)
    FROM sys.objects AS o
    WHERE o.type IN ('FN', 'IF', 'TF')
      AND o.is_ms_shipped = 0;

    IF LEN(@sql) > 0 EXEC sys.sp_executesql @sql;

    -- 2d. KHOÁ NGOẠI (bỏ hết để không phụ thuộc thứ tự xoá bảng)
    SET @sql = N'';

    SELECT @sql = @sql
                + N'ALTER TABLE '
                + QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id)) + N'.'
                + QUOTENAME(OBJECT_NAME(fk.parent_object_id))
                + N' DROP CONSTRAINT ' + QUOTENAME(fk.name)
                + N';' + CHAR(13) + CHAR(10)
    FROM sys.foreign_keys AS fk;

    IF LEN(@sql) > 0 EXEC sys.sp_executesql @sql;

    -- 2e. TABLE
    SET @sql = N'';

    SELECT @sql = @sql
                + N'DROP TABLE ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) + N'.' + QUOTENAME(t.name)
                + N';' + CHAR(13) + CHAR(10)
    FROM sys.tables AS t
    WHERE t.is_ms_shipped = 0;

    IF LEN(@sql) > 0 EXEC sys.sp_executesql @sql;

    COMMIT TRANSACTION;

    PRINT N'';
    PRINT N'*** ĐÃ XOÁ toàn bộ đối tượng + dữ liệu trong database.';

    /* -----------------------------------------------------------------------------
       3. (TUỲ CHỌN) XOÁ LUÔN DATABASE — phải chạy ngoài transaction của DB hiện tại
       ----------------------------------------------------------------------------- */
    IF @XoaCaDatabase = 1
    BEGIN
        PRINT N'*** Đang xoá DATABASE QuanLyTrungTamNgoaiNgu...';

        EXEC sys.sp_executesql N'
            USE master;
            ALTER DATABASE QuanLyTrungTamNgoaiNgu SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
            DROP DATABASE QuanLyTrungTamNgoaiNgu;';

        PRINT N'*** ĐÃ XOÁ DATABASE. Tạo lại bằng:  CREATE DATABASE QuanLyTrungTamNgoaiNgu;';
    END

    /* -----------------------------------------------------------------------------
       4. XÁC NHẬN
       ----------------------------------------------------------------------------- */
    PRINT N'';
    PRINT N'--- Kiểm tra lại ---';

    SELECT (SELECT COUNT(*) FROM sys.tables      WHERE is_ms_shipped = 0) AS [Bảng còn lại],
           (SELECT COUNT(*) FROM sys.views       WHERE is_ms_shipped = 0) AS [View còn lại],
           (SELECT COUNT(*) FROM sys.procedures  WHERE is_ms_shipped = 0) AS [Procedure còn lại],
           (SELECT COUNT(*) FROM sys.foreign_keys)                        AS [FK còn lại];
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
    BEGIN
        ROLLBACK TRANSACTION;
    END

    PRINT N'';
    PRINT N'*** LỖI — đã ROLLBACK: ' + ERROR_MESSAGE();
    THROW;
END CATCH
GO
