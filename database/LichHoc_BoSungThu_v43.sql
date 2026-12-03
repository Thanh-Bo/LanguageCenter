/* =====================================================================================
   LichHoc_BoSungThu_v43.sql
   -------------------------------------------------------------------------------------
   MỤC ĐÍCH
       1. TÌM các lớp khai 2 thứ học (LopHoc.ThuBuoi1 / ThuBuoi2) nhưng bảng LichHoc
          CHỈ có 1 dòng (hoặc thiếu 1 trong 2 thứ).
       2. BỔ SUNG dòng lịch còn thiếu bằng cách COPY phòng học + giờ của lịch đã có
          của chính lớp đó.
       3. Chặn tái phát: tạo UNIQUE INDEX (lọc) để một lớp không có 2 lịch ĐANG ÁP DỤNG
          trùng cùng một thứ.

   VÌ SAO CẦN
       • Lớp 2 buổi/tuần nhưng thiếu dòng lịch cho thứ thứ 2 → các ca của thứ đó có
         CaHoc.MaLichHoc = NULL: không lọc được theo lịch, màn "Lịch học tuần" chỉ hiện
         1 thời khoá biểu, form ca học chỉ có 1 lựa chọn lịch.
       • Ngày sinh ca vẫn đúng (lấy từ LopHoc.ThuBuoi1/2) nhưng liên kết lịch bị mất.
       Từ v43, backend cũng tự bổ sung dòng lịch khi "Sinh ca học" / "Thêm ca học",
       script này chỉ để DỌN dữ liệu cũ.

   ⚠ LƯU Ý
       • Chạy nhiều lần vô hại (chỉ chèn dòng còn thiếu).
       • Lớp CHƯA có lịch nào → KHÔNG tự đoán phòng, script bỏ qua và liệt kê ra để
         bạn khai báo tay ở màn "Lịch học tuần".
       • UNIQUE INDEX chỉ áp cho dòng có TrangThai <> N'Ngừng áp dụng'. Nếu sau này cần
         đổi giờ giữa kỳ cho CÙNG một thứ: đặt dòng cũ thành N'Ngừng áp dụng' rồi thêm
         dòng mới.
   ===================================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;

USE QuanLyTrungTamNgoaiNgu;
GO

PRINT N'=====================================================================';
PRINT N'  v43 — BỔ SUNG DÒNG LỊCH HỌC CÒN THIẾU THEO 2 THỨ CỦA LỚP';
PRINT N'=====================================================================';

/* -------------------------------------------------------------------------------------
   1. KIỂM TRA TRƯỚC KHI SỬA
   ------------------------------------------------------------------------------------- */
PRINT N'--- 1. LỚP KHAI 2 THỨ NHƯNG THIẾU DÒNG LỊCH ---';

SELECT l.MaLopHoc,
       l.MaLop,
       l.TenLop,
       ThuBuoi1 = l.ThuBuoi1,
       ThuBuoi2 = l.ThuBuoi2,
       SoLichDangApDung = (SELECT COUNT(*)
                           FROM dbo.LichHoc AS lh
                           WHERE lh.MaLopHoc = l.MaLopHoc
                             AND lh.TrangThai <> N'Ngừng áp dụng')
FROM dbo.LopHoc AS l
WHERE l.ThuBuoi1 IS NOT NULL
  AND l.ThuBuoi2 IS NOT NULL
  AND l.ThuBuoi1 <> l.ThuBuoi2
  AND (
        NOT EXISTS (SELECT 1 FROM dbo.LichHoc AS lh
                    WHERE lh.MaLopHoc = l.MaLopHoc
                      AND lh.TrangThai <> N'Ngừng áp dụng'
                      AND lh.ThuTrongTuan = l.ThuBuoi1)
     OR NOT EXISTS (SELECT 1 FROM dbo.LichHoc AS lh
                    WHERE lh.MaLopHoc = l.MaLopHoc
                      AND lh.TrangThai <> N'Ngừng áp dụng'
                      AND lh.ThuTrongTuan = l.ThuBuoi2)
      )
ORDER BY l.MaLop;

PRINT N'';

/* -------------------------------------------------------------------------------------
   2. BỔ SUNG DÒNG LỊCH CÒN THIẾU
      - Mẫu (phòng + giờ) = dòng lịch ĐANG ÁP DỤNG đầu tiên của chính lớp đó.
      - NgayApDungTu = LopHoc.NgayBatDau.
   ------------------------------------------------------------------------------------- */
PRINT N'--- 2. BỔ SUNG DÒNG LỊCH CÒN THIẾU ---';

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @daTao TABLE (MaLopHoc int, ThuTrongTuan tinyint);

    ;WITH MauLich AS (
        SELECT lh.MaLopHoc,
               lh.MaPhongHoc,
               lh.GioBatDau,
               lh.GioKetThuc,
               rn = ROW_NUMBER() OVER (PARTITION BY lh.MaLopHoc ORDER BY lh.MaLichHoc)
        FROM dbo.LichHoc AS lh
        WHERE lh.TrangThai <> N'Ngừng áp dụng'
    ),
    ThieuLich AS (
        SELECT l.MaLopHoc,
               l.NgayBatDau,
               Thu = t.Thu
        FROM dbo.LopHoc AS l
        CROSS APPLY (VALUES (l.ThuBuoi1), (l.ThuBuoi2)) AS t(Thu)
        WHERE l.ThuBuoi1 IS NOT NULL
          AND l.ThuBuoi2 IS NOT NULL
          AND l.ThuBuoi1 <> l.ThuBuoi2
          AND t.Thu IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM dbo.LichHoc AS lh
                          WHERE lh.MaLopHoc = l.MaLopHoc
                            AND lh.TrangThai <> N'Ngừng áp dụng'
                            AND lh.ThuTrongTuan = t.Thu)
    )
    INSERT INTO dbo.LichHoc
        (MaLopHoc, MaPhongHoc, ThuTrongTuan, GioBatDau, GioKetThuc, NgayApDungTu, NgayApDungDen, TrangThai)
    OUTPUT inserted.MaLopHoc, inserted.ThuTrongTuan INTO @daTao (MaLopHoc, ThuTrongTuan)
    SELECT t.MaLopHoc,
           m.MaPhongHoc,
           t.Thu,
           m.GioBatDau,
           m.GioKetThuc,
           t.NgayBatDau,
           NULL,
           N'Hoạt động'
    FROM ThieuLich AS t
    INNER JOIN MauLich AS m
            ON m.MaLopHoc = t.MaLopHoc
           AND m.rn = 1;

    DECLARE @soDong int = (SELECT COUNT(*) FROM @daTao);

    COMMIT TRANSACTION;

    PRINT N'  ✔ Đã bổ sung ' + CAST(@soDong AS nvarchar(10)) + N' dòng lịch học.';

    IF @soDong > 0
    BEGIN
        SELECT MaLopHoc, ThuTrongTuan
        FROM @daTao
        ORDER BY MaLopHoc, ThuTrongTuan;
    END
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    PRINT N'  ✘ LỖI: ' + ERROR_MESSAGE() + N' (dòng ' + CAST(ERROR_LINE() AS nvarchar(10)) + N')';
    THROW;
END CATCH;
GO

/* -------------------------------------------------------------------------------------
   3. LỚP CHƯA CÓ LỊCH NÀO — khai báo tay ở màn "Lịch học tuần"
   ------------------------------------------------------------------------------------- */
PRINT N'--- 3. LỚP CHƯA CÓ LỊCH ĐỊNH KỲ (không tự đoán phòng) ---';

SELECT l.MaLopHoc, l.MaLop, l.TenLop, l.ThuBuoi1, l.ThuBuoi2, l.NgayBatDau
FROM dbo.LopHoc AS l
WHERE NOT EXISTS (SELECT 1 FROM dbo.LichHoc AS lh WHERE lh.MaLopHoc = l.MaLopHoc)
ORDER BY l.MaLop;

PRINT N'';

/* -------------------------------------------------------------------------------------
   4. CHẶN TÁI PHÁT — mỗi lớp chỉ 1 lịch ĐANG ÁP DỤNG cho mỗi thứ
   ------------------------------------------------------------------------------------- */
PRINT N'--- 4. UNIQUE INDEX (MaLopHoc, ThuTrongTuan) CHO LỊCH ĐANG ÁP DỤNG ---';

IF EXISTS (
    SELECT 1
    FROM dbo.LichHoc
    WHERE TrangThai <> N'Ngừng áp dụng'
    GROUP BY MaLopHoc, ThuTrongTuan
    HAVING COUNT(*) > 1
)
BEGIN
    PRINT N'  ! Đang có lịch TRÙNG (cùng lớp + cùng thứ) — CHƯA tạo index.';
    PRINT N'    Xem các dòng trùng bên dưới, đặt dòng không dùng thành N''Ngừng áp dụng'' rồi chạy lại.';

    SELECT MaLopHoc, ThuTrongTuan, SoDong = COUNT(*)
    FROM dbo.LichHoc
    WHERE TrangThai <> N'Ngừng áp dụng'
    GROUP BY MaLopHoc, ThuTrongTuan
    HAVING COUNT(*) > 1
    ORDER BY MaLopHoc, ThuTrongTuan;
END
ELSE IF EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'UX_LichHoc_Lop_Thu'
      AND object_id = OBJECT_ID(N'dbo.LichHoc')
)
BEGIN
    PRINT N'  = Index UX_LichHoc_Lop_Thu đã tồn tại, bỏ qua.';
END
ELSE
BEGIN
    CREATE UNIQUE INDEX UX_LichHoc_Lop_Thu
        ON dbo.LichHoc (MaLopHoc, ThuTrongTuan)
        WHERE TrangThai <> N'Ngừng áp dụng';

    PRINT N'  ✔ Đã tạo UNIQUE INDEX UX_LichHoc_Lop_Thu (lọc theo TrangThai).';
END
GO

/* -------------------------------------------------------------------------------------
   5. KẾT QUẢ SAU KHI SỬA
   ------------------------------------------------------------------------------------- */
PRINT N'--- 5. LỊCH ĐỊNH KỲ HIỆN CÓ (mỗi lớp nên có 2 dòng) ---';

SELECT l.MaLop,
       l.TenLop,
       ThuBuoi1 = l.ThuBuoi1,
       ThuBuoi2 = l.ThuBuoi2,
       ThuTrongTuan = lh.ThuTrongTuan,
       lh.GioBatDau,
       lh.GioKetThuc,
       TenPhong = p.TenPhong,
       lh.TrangThai
FROM dbo.LopHoc AS l
LEFT JOIN dbo.LichHoc AS lh ON lh.MaLopHoc = l.MaLopHoc
LEFT JOIN dbo.PhongHoc AS p ON p.MaPhongHoc = lh.MaPhongHoc
ORDER BY l.MaLop, lh.ThuTrongTuan;

PRINT N'=== HOÀN TẤT v43 ===';
GO
