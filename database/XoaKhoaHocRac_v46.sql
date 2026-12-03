/* =====================================================================================
   XoaKhoaHocRac_v46.sql
   -------------------------------------------------------------------------------------
   MỤC ĐÍCH
       Xoá HẲN một (hoặc vài) khóa học rác, kể cả mọi dữ liệu con:
         Nội dung buổi · Đầu điểm · Lớp · Lịch học · Ca học · Phân công
         Đăng ký học · Học phí · Thanh toán · Biên nhận · Điểm số · Điểm danh · Thông báo

       (Nút "Xoá" trên web chặn vì khóa còn Nội dung buổi học / Loại điểm —
        đây chính là script gỡ chặn đó.)

   CÁCH DÙNG
       1. Sửa @TimKhoa ở dưới (mặc định bắt mọi khóa có tên chứa 'fsdag').
          Chạy được cả theo mã: đổi thành  WHERE MaKhoaHoc = 18
       2. Chạy ở chế độ THU trước để xem sẽ xoá những gì.
       3. Đổi sang XOA rồi chạy lại.

   AN TOÀN
       • Một transaction: lỗi giữa đường → ROLLBACK.
       • Xoá đúng thứ tự khoá ngoại, KHÔNG tắt kiểm tra FK.
       • Không đụng tới Chương trình / Cấp độ.
   ===================================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;

USE QuanLyTrungTamNgoaiNgu;
GO

BEGIN TRY
    /* -----------------------------------------------------------------------------
       0. THAM SỐ
       ----------------------------------------------------------------------------- */
    DECLARE @CheDo nvarchar(10) = N'THU';   -- N'THU' = xem trước | N'XOA' = xoá thật

    DECLARE @Khoa TABLE (MaKhoaHoc int NOT NULL PRIMARY KEY);

    INSERT INTO @Khoa (MaKhoaHoc)
    SELECT MaKhoaHoc
    FROM dbo.KhoaHoc
    WHERE TenKhoaHoc LIKE N'%fsdag%';   -- ← đổi điều kiện ở đây nếu cần

    IF NOT EXISTS (SELECT 1 FROM @Khoa)
    BEGIN
        PRINT N'*** Không tìm thấy khóa học nào khớp điều kiện — không làm gì.';
        RETURN;
    END

    /* -----------------------------------------------------------------------------
       1. XEM TRƯỚC
       ----------------------------------------------------------------------------- */
    PRINT N'--- Khóa học sẽ xoá ---';

    SELECT MaKhoaHoc AS [Mã khóa], TenKhoaHoc AS [Tên khóa học], TrangThai AS [Trạng thái]
    FROM dbo.KhoaHoc
    WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);

    PRINT N'--- Dữ liệu liên quan ---';

    SELECT N'Nội dung buổi' AS [Loại],
           COUNT(*)         AS [Số dòng]
    FROM dbo.NoiDungBaiHoc WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa)
    UNION ALL
    SELECT N'Đầu điểm', COUNT(*) FROM dbo.LoaiDiem
     WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa)
    UNION ALL
    SELECT N'Lớp học', COUNT(*) FROM dbo.LopHoc
     WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa)
    UNION ALL
    SELECT N'Đăng ký học', COUNT(*) FROM dbo.DangKyHoc
     WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);

    /* -----------------------------------------------------------------------------
       2. XOÁ (con → cha)
       ----------------------------------------------------------------------------- */
    BEGIN TRANSACTION;

    DECLARE @Lop TABLE (MaLopHoc int NOT NULL PRIMARY KEY);
    INSERT INTO @Lop (MaLopHoc)
    SELECT MaLopHoc FROM dbo.LopHoc WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);

    DECLARE @Ca TABLE (MaCaHoc int NOT NULL PRIMARY KEY);
    INSERT INTO @Ca (MaCaHoc)
    SELECT MaCaHoc FROM dbo.CaHoc WHERE MaLopHoc IN (SELECT MaLopHoc FROM @Lop);

    DECLARE @Dk TABLE (MaDangKy int NOT NULL PRIMARY KEY);
    INSERT INTO @Dk (MaDangKy)
    SELECT MaDangKy FROM dbo.DangKyHoc
    WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa)
       OR MaLopHoc IN (SELECT MaLopHoc FROM @Lop)
       OR MaLopDuKien IN (SELECT MaLopHoc FROM @Lop);

    DECLARE @Hp TABLE (MaHocPhi int NOT NULL PRIMARY KEY);
    INSERT INTO @Hp (MaHocPhi)
    SELECT MaHocPhi FROM dbo.HocPhi WHERE MaDangKy IN (SELECT MaDangKy FROM @Dk);

    DECLARE @Tt TABLE (MaThanhToan int NOT NULL PRIMARY KEY);
    INSERT INTO @Tt (MaThanhToan)
    SELECT MaThanhToan FROM dbo.ThanhToan WHERE MaHocPhi IN (SELECT MaHocPhi FROM @Hp);

    -- 2a. Tầng sâu nhất
    DELETE FROM dbo.BienNhan    WHERE MaThanhToan IN (SELECT MaThanhToan FROM @Tt);
    DELETE FROM dbo.ThanhToan   WHERE MaThanhToan IN (SELECT MaThanhToan FROM @Tt);
    DELETE FROM dbo.DiemSo      WHERE MaDangKy    IN (SELECT MaDangKy    FROM @Dk);
    DELETE FROM dbo.DiemSo      WHERE MaCaHoc     IN (SELECT MaCaHoc     FROM @Ca);
    DELETE FROM dbo.HocPhi      WHERE MaHocPhi    IN (SELECT MaHocPhi    FROM @Hp);
    DELETE FROM dbo.DiemDanh    WHERE MaCaHoc     IN (SELECT MaCaHoc     FROM @Ca);

    -- 2b. Ca học / lịch / phân công / thông báo
    DELETE FROM dbo.CaHoc               WHERE MaLopHoc IN (SELECT MaLopHoc FROM @Lop);
    DELETE FROM dbo.LichHoc             WHERE MaLopHoc IN (SELECT MaLopHoc FROM @Lop);
    DELETE FROM dbo.PhanCongGiangDay    WHERE MaLopHoc IN (SELECT MaLopHoc FROM @Lop);
    DELETE FROM dbo.ThongBao            WHERE MaLopHoc IN (SELECT MaLopHoc FROM @Lop);

    -- 2c. Đăng ký → lớp
    DELETE FROM dbo.DangKyHoc WHERE MaDangKy IN (SELECT MaDangKy FROM @Dk);
    DELETE FROM dbo.LopHoc    WHERE MaLopHoc IN (SELECT MaLopHoc FROM @Lop);

    -- 2d. Con của khóa học
    DELETE FROM dbo.NoiDungBaiHoc WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);
    DELETE FROM dbo.LoaiDiem      WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);

    -- 2e. Khóa học
    DELETE FROM dbo.KhoaHoc WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);

    /* -----------------------------------------------------------------------------
       3. CHỐT
       ----------------------------------------------------------------------------- */
    IF @CheDo = N'XOA'
    BEGIN
        COMMIT TRANSACTION;
        PRINT N'';
        PRINT N'*** ĐÃ XOÁ.';
    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT N'';
        PRINT N'*** CHẾ ĐỘ THỬ — đã ROLLBACK, chưa xoá gì. Đổi @CheDo = N''XOA'' rồi chạy lại.';
    END

    PRINT N'--- Khóa học còn lại ---';

    SELECT MaKhoaHoc AS [Mã khóa], TenKhoaHoc AS [Tên khóa học]
    FROM dbo.KhoaHoc
    ORDER BY MaKhoaHoc;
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
