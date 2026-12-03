/* =====================================================================================
   DuLieuDemo_v45.sql
   -------------------------------------------------------------------------------------
   MỤC ĐÍCH
       Dựng lại một bộ DỮ LIỆU DEMO CHỈNH CHU cho buổi thuyết trình:
         • 3 nhân viên (học vụ / tư vấn / kế toán) + 3 giáo viên (2 Việt, 1 nước ngoài)
           + 2 trợ giảng
         • 10 học viên + 3 phụ huynh
         • 3 chương trình → 7 cấp độ → 4 khóa học (mỗi khóa 20 buổi có nội dung thật)
         • 3 đầu điểm mỗi khóa: Chuyên cần 10% · Giữa kỳ 30% · Cuối kỳ 60%
         • 4 phòng học + 5 kỳ nghỉ (2027)
         • 3 lớp học: 2 lớp đang học (đã qua ~10 buổi), 1 lớp chuẩn bị mở
         • Lịch học tuần, phân công giảng dạy, TOÀN BỘ ca học (đã dời ngày lễ)
         • 10 đăng ký học + phiếu học phí (nhiều mức thanh toán) + thanh toán + biên nhận
         • Điểm danh các buổi đã diễn ra + điểm chuyên cần/giữa kỳ cho lớp IELTS
         • 3 thông báo + 2 chương trình ưu đãi

   ĐIỀU KIỆN CHẠY
       • Database đã ở trạng thái "sạch": KHÔNG còn lớp học nào.
         Chạy `Reset_DuLieu_v42.sql` (chế độ XOA) trước nếu chưa.
       • Danh mục (Chương trình/Cấp độ/Khóa học/Nội dung/Đầu điểm) sẽ được DỰNG LẠI.
         Muốn giữ danh mục hiện có: đổi @XoaDanhMucCu = 0.

   CÁCH CHẠY
       SSMS → File → Open → Execute (F5).
       Chạy thử không ghi dữ liệu: đổi @CheDo = N'THU' rồi Execute (mọi thứ ROLLBACK).

   LƯU Ý
       • Mật khẩu của MỌI tài khoản demo = mật khẩu của ADMIN001
         (mặc định dev: LanguageCenter@2026).
       • Toàn bộ nằm trong 1 transaction: lỗi giữa đường → ROLLBACK, không rác dữ liệu.
       • Script KHÔNG xoá tài khoản admin. Chỉ thêm dữ liệu demo.
   ===================================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;

USE QuanLyTrungTamNgoaiNgu;
GO

BEGIN TRY
    SET DATEFIRST 1;   -- 1 = Thứ Hai ... 7 = Chủ Nhật
    SET NOCOUNT ON;

    /* ---------------------------------------------------------------------------------
       0. THAM SỐ
       --------------------------------------------------------------------------------- */
    DECLARE @CheDo         nvarchar(10) = N'XOA';  -- N'XOA' = ghi thật | N'THU' = rollback
    DECLARE @XoaDanhMucCu  bit          = 1;       -- 1 = dựng lại danh mục từ đầu

    /* ---------------------------------------------------------------------------------
       1. KIỂM TRA ĐIỀU KIỆN
       --------------------------------------------------------------------------------- */
    IF OBJECT_ID(N'dbo.LopHoc', N'U') IS NULL
    BEGIN
        ;THROW 50145, N'Không tìm thấy bảng dbo.LopHoc — kiểm tra database đang trỏ tới.', 1;
    END

    IF EXISTS (SELECT 1 FROM dbo.LopHoc)
    BEGIN
        ;THROW 50146, N'Database đang có lớp học. Hãy chạy Reset_DuLieu_v42.sql (XOA) trước, rồi chạy lại script này.', 1;
    END

    DECLARE @matKhauHash nvarchar(500) =
        (SELECT TOP 1 MatKhauHash FROM dbo.TaiKhoan WHERE TenDangNhap = N'ADMIN001');

    IF @matKhauHash IS NULL
    BEGIN
        ;THROW 50147, N'Không tìm thấy tài khoản ADMIN001 để lấy mật khẩu mẫu.', 1;
    END

    DECLARE @tkAdmin int = (SELECT MaTaiKhoan FROM dbo.TaiKhoan WHERE TenDangNhap = N'ADMIN001');

    DECLARE @vtQuanTri  int = (SELECT MaVaiTro FROM dbo.VaiTro WHERE LTRIM(RTRIM(TenVaiTro)) = N'Quản trị viên');
    DECLARE @vtHocVu    int = (SELECT MaVaiTro FROM dbo.VaiTro WHERE LTRIM(RTRIM(TenVaiTro)) = N'Nhân viên học vụ');
    DECLARE @vtTuVan    int = (SELECT MaVaiTro FROM dbo.VaiTro WHERE LTRIM(RTRIM(TenVaiTro)) = N'Nhân viên tư vấn');
    DECLARE @vtKeToan   int = (SELECT MaVaiTro FROM dbo.VaiTro WHERE LTRIM(RTRIM(TenVaiTro)) = N'Nhân viên kế toán');
    DECLARE @vtGiaoVien int = (SELECT MaVaiTro FROM dbo.VaiTro WHERE LTRIM(RTRIM(TenVaiTro)) = N'Giáo viên');
    DECLARE @vtTroGiang int = (SELECT MaVaiTro FROM dbo.VaiTro WHERE LTRIM(RTRIM(TenVaiTro)) = N'Trợ giảng');
    DECLARE @vtHocVien  int = (SELECT MaVaiTro FROM dbo.VaiTro WHERE LTRIM(RTRIM(TenVaiTro)) = N'Học viên');

    IF @vtHocVu IS NULL OR @vtTuVan IS NULL OR @vtKeToan IS NULL
       OR @vtGiaoVien IS NULL OR @vtTroGiang IS NULL OR @vtHocVien IS NULL
    BEGIN
        ;THROW 50148, N'Bảng VaiTro thiếu vai trò bắt buộc (học vụ / tư vấn / kế toán / giáo viên / trợ giảng / học viên).', 1;
    END

    DECLARE @homNay date = CAST(GETDATE() AS date);

    BEGIN TRANSACTION;

    /* ---------------------------------------------------------------------------------
       2. DANH MỤC — dựng lại
       --------------------------------------------------------------------------------- */
    PRINT N'--- 2. Danh mục ---';

    IF @XoaDanhMucCu = 1
    BEGIN
        DELETE FROM dbo.NoiDungBaiHoc;
        DELETE FROM dbo.LoaiDiem;
        DELETE FROM dbo.KhoaHoc;
        DELETE FROM dbo.CapDo;
        DELETE FROM dbo.ChuongTrinh;
    END

    -- 2a. Chương trình
    IF NOT EXISTS (SELECT 1 FROM dbo.ChuongTrinh WHERE TenChuongTrinh = N'IELTS Intensive')
        INSERT INTO dbo.ChuongTrinh (TenChuongTrinh, NhomDoiTuong, DoTuoiTu, DoTuoiDen, MucTieu, MoTa, TrangThai)
        VALUES (N'IELTS Intensive', N'Học sinh THPT & sinh viên', 15, 25,
                N'Đạt IELTS 5.0 – 6.5 sau 2 khóa',
                N'Lộ trình 2 khóa, mỗi khóa 20 buổi. Buổi lẻ do giáo viên nước ngoài phụ trách, buổi chẵn do giáo viên Việt Nam.',
                N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.ChuongTrinh WHERE TenChuongTrinh = N'Tiếng Anh Thiếu nhi')
        INSERT INTO dbo.ChuongTrinh (TenChuongTrinh, NhomDoiTuong, DoTuoiTu, DoTuoiDen, MucTieu, MoTa, TrangThai)
        VALUES (N'Tiếng Anh Thiếu nhi', N'Trẻ em 6 – 11 tuổi', 6, 11,
                N'Hoàn thành khung Cambridge Starters → Movers → Flyers',
                N'Chương trình 3 cấp độ, chú trọng phản xạ nghe – nói và trò chơi ngôn ngữ.',
                N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.ChuongTrinh WHERE TenChuongTrinh = N'Tiếng Anh Giao tiếp')
        INSERT INTO dbo.ChuongTrinh (TenChuongTrinh, NhomDoiTuong, DoTuoiTu, DoTuoiDen, MucTieu, MoTa, TrangThai)
        VALUES (N'Tiếng Anh Giao tiếp', N'Người đi làm', 18, 45,
                N'Tự tin giao tiếp trong công việc hằng ngày',
                N'Luyện tình huống thực tế: gọi điện, đặt lịch, xử lý phàn nàn, phỏng vấn.',
                N'Hoạt động');

    DECLARE @ctIELTS    int = (SELECT MaChuongTrinh FROM dbo.ChuongTrinh WHERE TenChuongTrinh = N'IELTS Intensive');
    DECLARE @ctThieuNhi int = (SELECT MaChuongTrinh FROM dbo.ChuongTrinh WHERE TenChuongTrinh = N'Tiếng Anh Thiếu nhi');
    DECLARE @ctGiaoTiep int = (SELECT MaChuongTrinh FROM dbo.ChuongTrinh WHERE TenChuongTrinh = N'Tiếng Anh Giao tiếp');

    -- 2b. Cấp độ
    IF NOT EXISTS (SELECT 1 FROM dbo.CapDo WHERE MaChuongTrinh = @ctIELTS AND TenCapDo = N'IELTS Foundation')
        INSERT INTO dbo.CapDo (MaChuongTrinh, KyHieuCapDo, TenCapDo, ThuTu, DieuKienDauVao, KetQuaDauRa, ThoiLuongDuKienTuan, TrangThai)
        VALUES (@ctIELTS, N'B1', N'IELTS Foundation', 1,
                N'Trình độ A2 trở lên', N'IELTS 4.0 – 4.5', 12, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.CapDo WHERE MaChuongTrinh = @ctIELTS AND TenCapDo = N'IELTS 5.0+')
        INSERT INTO dbo.CapDo (MaChuongTrinh, KyHieuCapDo, TenCapDo, ThuTu, DieuKienDauVao, KetQuaDauRa, ThoiLuongDuKienTuan, TrangThai)
        VALUES (@ctIELTS, N'B2', N'IELTS 5.0+', 2,
                N'Hoàn thành IELTS Foundation', N'IELTS 5.0 – 6.5', 12, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.CapDo WHERE MaChuongTrinh = @ctThieuNhi AND TenCapDo = N'Starters')
        INSERT INTO dbo.CapDo (MaChuongTrinh, KyHieuCapDo, TenCapDo, ThuTu, DieuKienDauVao, KetQuaDauRa, ThoiLuongDuKienTuan, TrangThai)
        VALUES (@ctThieuNhi, N'Pre-A1', N'Starters', 1,
                N'Biết bảng chữ cái', N'Cambridge Starters', 10, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.CapDo WHERE MaChuongTrinh = @ctThieuNhi AND TenCapDo = N'Movers')
        INSERT INTO dbo.CapDo (MaChuongTrinh, KyHieuCapDo, TenCapDo, ThuTu, DieuKienDauVao, KetQuaDauRa, ThoiLuongDuKienTuan, TrangThai)
        VALUES (@ctThieuNhi, N'A1', N'Movers', 2,
                N'Hoàn thành Starters', N'Cambridge Movers', 10, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.CapDo WHERE MaChuongTrinh = @ctThieuNhi AND TenCapDo = N'Flyers')
        INSERT INTO dbo.CapDo (MaChuongTrinh, KyHieuCapDo, TenCapDo, ThuTu, DieuKienDauVao, KetQuaDauRa, ThoiLuongDuKienTuan, TrangThai)
        VALUES (@ctThieuNhi, N'A2', N'Flyers', 3,
                N'Hoàn thành Movers', N'Cambridge Flyers', 10, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.CapDo WHERE MaChuongTrinh = @ctGiaoTiep AND TenCapDo = N'Giao tiếp Sơ cấp')
        INSERT INTO dbo.CapDo (MaChuongTrinh, KyHieuCapDo, TenCapDo, ThuTu, DieuKienDauVao, KetQuaDauRa, ThoiLuongDuKienTuan, TrangThai)
        VALUES (@ctGiaoTiep, N'A2', N'Giao tiếp Sơ cấp', 1,
                N'Trình độ A1', N'Giao tiếp A2', 8, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.CapDo WHERE MaChuongTrinh = @ctGiaoTiep AND TenCapDo = N'Giao tiếp Trung cấp')
        INSERT INTO dbo.CapDo (MaChuongTrinh, KyHieuCapDo, TenCapDo, ThuTu, DieuKienDauVao, KetQuaDauRa, ThoiLuongDuKienTuan, TrangThai)
        VALUES (@ctGiaoTiep, N'B1', N'Giao tiếp Trung cấp', 2,
                N'Hoàn thành Sơ cấp', N'Giao tiếp B1', 8, N'Hoạt động');

    -- 2c. Khóa học
    DECLARE @cdIELTSFdn int = (SELECT MaCapDo FROM dbo.CapDo WHERE MaChuongTrinh = @ctIELTS    AND TenCapDo = N'IELTS Foundation');
    DECLARE @cdStarters int = (SELECT MaCapDo FROM dbo.CapDo WHERE MaChuongTrinh = @ctThieuNhi AND TenCapDo = N'Starters');
    DECLARE @cdMovers   int = (SELECT MaCapDo FROM dbo.CapDo WHERE MaChuongTrinh = @ctThieuNhi AND TenCapDo = N'Movers');
    DECLARE @cdGtSoCap  int = (SELECT MaCapDo FROM dbo.CapDo WHERE MaChuongTrinh = @ctGiaoTiep AND TenCapDo = N'Giao tiếp Sơ cấp');

    IF NOT EXISTS (SELECT 1 FROM dbo.KhoaHoc WHERE MaCapDo = @cdIELTSFdn AND TenKhoaHoc = N'IELTS Foundation 1')
        INSERT INTO dbo.KhoaHoc (MaCapDo, TenKhoaHoc, NoiDung, SoBuoi, TongSoGio, HocPhiCoBan, TrangThai)
        VALUES (@cdIELTSFdn, N'IELTS Foundation 1', N'Khóa nền tảng IELTS: làm quen 4 kỹ năng và format đề thi.', 20, 40, 6500000, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.KhoaHoc WHERE MaCapDo = @cdStarters AND TenKhoaHoc = N'Starters 1')
        INSERT INTO dbo.KhoaHoc (MaCapDo, TenKhoaHoc, NoiDung, SoBuoi, TongSoGio, HocPhiCoBan, TrangThai)
        VALUES (@cdStarters, N'Starters 1', N'Khóa đầu tiên của lộ trình Cambridge cho trẻ 6 – 11 tuổi.', 20, 40, 3600000, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.KhoaHoc WHERE MaCapDo = @cdMovers AND TenKhoaHoc = N'Movers 1')
        INSERT INTO dbo.KhoaHoc (MaCapDo, TenKhoaHoc, NoiDung, SoBuoi, TongSoGio, HocPhiCoBan, TrangThai)
        VALUES (@cdMovers, N'Movers 1', N'Khóa nâng tiếp sau Starters, luyện 4 kỹ năng theo khung A1.', 20, 40, 4200000, N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.KhoaHoc WHERE MaCapDo = @cdGtSoCap AND TenKhoaHoc = N'Giao tiếp Sơ cấp 1')
        INSERT INTO dbo.KhoaHoc (MaCapDo, TenKhoaHoc, NoiDung, SoBuoi, TongSoGio, HocPhiCoBan, TrangThai)
        VALUES (@cdGtSoCap, N'Giao tiếp Sơ cấp 1', N'Khóa giao tiếp nền tảng cho người đi làm.', 20, 40, 3900000, N'Hoạt động');

    DECLARE @khIELTS    int = (SELECT MaKhoaHoc FROM dbo.KhoaHoc WHERE MaCapDo = @cdIELTSFdn AND TenKhoaHoc = N'IELTS Foundation 1');
    DECLARE @khStarters int = (SELECT MaKhoaHoc FROM dbo.KhoaHoc WHERE MaCapDo = @cdStarters AND TenKhoaHoc = N'Starters 1');
    DECLARE @khMovers   int = (SELECT MaKhoaHoc FROM dbo.KhoaHoc WHERE MaCapDo = @cdMovers   AND TenKhoaHoc = N'Movers 1');
    DECLARE @khGiaoTiep int = (SELECT MaKhoaHoc FROM dbo.KhoaHoc WHERE MaCapDo = @cdGtSoCap AND TenKhoaHoc = N'Giao tiếp Sơ cấp 1');

    -- 2d. Nội dung 20 buổi
    DECLARE @Topic TABLE (Khoa varchar(20) NOT NULL, SoBuoi int NOT NULL, TieuDe nvarchar(200) NOT NULL,
                          PRIMARY KEY (Khoa, SoBuoi));

    INSERT INTO @Topic (Khoa, SoBuoi, TieuDe) VALUES
    ('IELTS',  1, N'Giới thiệu format IELTS & chiến lược học'),
    ('IELTS',  2, N'Listening Section 1 — Form completion'),
    ('IELTS',  3, N'Listening Section 2 — Multiple choice'),
    ('IELTS',  4, N'Reading — Skimming & scanning'),
    ('IELTS',  5, N'Reading — True / False / Not Given'),
    ('IELTS',  6, N'Writing Task 1 — Biểu đồ cột'),
    ('IELTS',  7, N'Writing Task 1 — Biểu đồ đường'),
    ('IELTS',  8, N'Writing Task 2 — Cấu trúc bài luận'),
    ('IELTS',  9, N'Writing Task 2 — Mở bài & kết bài'),
    ('IELTS', 10, N'Speaking Part 1 — Chủ đề quen thuộc'),
    ('IELTS', 11, N'Speaking Part 2 — Mô tả & kể chuyện'),
    ('IELTS', 12, N'Ôn tập giữa khóa & kiểm tra thử'),
    ('IELTS', 13, N'Listening Section 3 — Matching'),
    ('IELTS', 14, N'Listening Section 4 — Note completion'),
    ('IELTS', 15, N'Reading — Matching headings'),
    ('IELTS', 16, N'Writing Task 1 — Process & Map'),
    ('IELTS', 17, N'Writing Task 2 — Opinion essay'),
    ('IELTS', 18, N'Speaking Part 3 — Thảo luận mở rộng'),
    ('IELTS', 19, N'Luyện đề tổng hợp (Mini test)'),
    ('IELTS', 20, N'Thi cuối khóa — IELTS Mock Test'),

    ('STARTERS',  1, N'Hello! Greetings & Names'),
    ('STARTERS',  2, N'Numbers 1–20 & Age'),
    ('STARTERS',  3, N'Colours & Classroom Objects'),
    ('STARTERS',  4, N'My Family'),
    ('STARTERS',  5, N'Body Parts & Face'),
    ('STARTERS',  6, N'Animals at the Zoo'),
    ('STARTERS',  7, N'Food & Drinks'),
    ('STARTERS',  8, N'Toys & Games'),
    ('STARTERS',  9, N'Ôn tập 1 & trò chơi từ vựng'),
    ('STARTERS', 10, N'Kiểm tra giữa khóa (Listening & Speaking)'),
    ('STARTERS', 11, N'My House & Rooms'),
    ('STARTERS', 12, N'Clothes & Weather'),
    ('STARTERS', 13, N'Actions & Daily Routines'),
    ('STARTERS', 14, N'At School'),
    ('STARTERS', 15, N'Transport & Places'),
    ('STARTERS', 16, N'Sports & Hobbies'),
    ('STARTERS', 17, N'Ôn tập 2 & luyện nói theo cặp'),
    ('STARTERS', 18, N'Story time — Pre A1 Readers'),
    ('STARTERS', 19, N'Luyện đề Starters (Mini test)'),
    ('STARTERS', 20, N'Thi cuối khóa Starters'),

    ('MOVERS',  1, N'My Day — Present Simple'),
    ('MOVERS',  2, N'Describing People & Appearance'),
    ('MOVERS',  3, N'Comparatives — Bigger, Taller'),
    ('MOVERS',  4, N'Past Simple — Regular Verbs'),
    ('MOVERS',  5, N'Past Simple — Irregular Verbs'),
    ('MOVERS',  6, N'Places in Town & Directions'),
    ('MOVERS',  7, N'Shopping & Money'),
    ('MOVERS',  8, N'Health & The Body'),
    ('MOVERS',  9, N'Ôn tập 1 & luyện nghe'),
    ('MOVERS', 10, N'Kiểm tra giữa khóa (Reading & Writing)'),
    ('MOVERS', 11, N'Future Plans — Going to'),
    ('MOVERS', 12, N'Holidays & Travel'),
    ('MOVERS', 13, N'Weather & Seasons'),
    ('MOVERS', 14, N'Festivals & Celebrations'),
    ('MOVERS', 15, N'Present Continuous'),
    ('MOVERS', 16, N'Ôn tập 2 & luyện nói'),
    ('MOVERS', 17, N'Reading Short Texts'),
    ('MOVERS', 18, N'Writing a Short Message'),
    ('MOVERS', 19, N'Luyện đề Movers (Mini test)'),
    ('MOVERS', 20, N'Thi cuối khóa Movers'),

    ('GIAOTIEP',  1, N'Introductions & Small Talk'),
    ('GIAOTIEP',  2, N'Talking about Work'),
    ('GIAOTIEP',  3, N'Daily Routines & Time'),
    ('GIAOTIEP',  4, N'Making Requests Politely'),
    ('GIAOTIEP',  5, N'Ordering Food & Drinks'),
    ('GIAOTIEP',  6, N'Asking for Directions'),
    ('GIAOTIEP',  7, N'Shopping & Bargaining'),
    ('GIAOTIEP',  8, N'Making Appointments'),
    ('GIAOTIEP',  9, N'Ôn tập 1 & role-play'),
    ('GIAOTIEP', 10, N'Kiểm tra giữa khóa (Speaking)'),
    ('GIAOTIEP', 11, N'Talking about the Past'),
    ('GIAOTIEP', 12, N'Making Plans & Invitations'),
    ('GIAOTIEP', 13, N'Describing Experiences'),
    ('GIAOTIEP', 14, N'At the Airport & Hotel'),
    ('GIAOTIEP', 15, N'Handling Problems & Complaints'),
    ('GIAOTIEP', 16, N'Giving Opinions'),
    ('GIAOTIEP', 17, N'Phone Conversations'),
    ('GIAOTIEP', 18, N'Job Interview Basics'),
    ('GIAOTIEP', 19, N'Ôn tập 2 & thuyết trình ngắn'),
    ('GIAOTIEP', 20, N'Thi cuối khóa (Speaking & Listening)');

    DECLARE @Khoa TABLE (Khoa varchar(20) PRIMARY KEY, MaKhoaHoc int NOT NULL, SoBuoi int NOT NULL);

    INSERT INTO @Khoa (Khoa, MaKhoaHoc, SoBuoi) VALUES
        ('IELTS',    @khIELTS,    20),
        ('STARTERS', @khStarters, 20),
        ('MOVERS',   @khMovers,   20),
        ('GIAOTIEP', @khGiaoTiep, 20);

    -- Xoá nội dung cũ của 4 khóa này (chạy lại vẫn an toàn)
    DELETE FROM dbo.NoiDungBaiHoc
     WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);

    INSERT INTO dbo.NoiDungBaiHoc (MaKhoaHoc, SoBuoi, TieuDe, NoiDung, MucTieu, LoaiBuoi)
    SELECT k.MaKhoaHoc,
           t.SoBuoi,
           t.TieuDe,
           NULL,
           NULL,
           CASE WHEN t.SoBuoi = 12 THEN N'Kiểm tra'
                WHEN t.SoBuoi = 20 THEN N'Buổi thi'
                ELSE N'Buổi học' END
    FROM @Topic t
    INNER JOIN @Khoa k ON k.Khoa = t.Khoa;

    -- 2e. Đầu điểm (10% + 30% + 60% = 100%)
    DELETE FROM dbo.LoaiDiem
     WHERE MaKhoaHoc IN (SELECT MaKhoaHoc FROM @Khoa);

    INSERT INTO dbo.LoaiDiem (MaKhoaHoc, TenLoaiDiem, TrongSo, DiemToiDa, ThuTu, TrangThai)
    SELECT k.MaKhoaHoc, d.TenLoaiDiem, d.TrongSo, 10, d.ThuTu, N'Hoạt động'
    FROM @Khoa k
    CROSS JOIN (VALUES (N'Chuyên cần', CAST(10 AS decimal(5,2)), 1),
                       (N'Kiểm tra giữa kỳ', CAST(30 AS decimal(5,2)), 2),
                       (N'Thi cuối kỳ', CAST(60 AS decimal(5,2)), 3)) AS d (TenLoaiDiem, TrongSo, ThuTu);

    /* ---------------------------------------------------------------------------------
       3. PHÒNG HỌC
       --------------------------------------------------------------------------------- */
    PRINT N'--- 3. Phòng học ---';

    IF NOT EXISTS (SELECT 1 FROM dbo.PhongHoc WHERE MaPhong = N'P101')
        INSERT INTO dbo.PhongHoc (MaPhong, TenPhong, ViTri, SucChua, ThietBi, TrangThai)
        VALUES (N'P101', N'Phòng 101', N'Tầng 1 — dãy A', 20, N'Máy chiếu, bảng trắng, điều hoà', N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.PhongHoc WHERE MaPhong = N'P102')
        INSERT INTO dbo.PhongHoc (MaPhong, TenPhong, ViTri, SucChua, ThietBi, TrangThai)
        VALUES (N'P102', N'Phòng 102', N'Tầng 1 — dãy A', 20, N'Máy chiếu, loa, bảng trắng', N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.PhongHoc WHERE MaPhong = N'P201')
        INSERT INTO dbo.PhongHoc (MaPhong, TenPhong, ViTri, SucChua, ThietBi, TrangThai)
        VALUES (N'P201', N'Phòng 201', N'Tầng 2 — dãy B', 25, N'Máy chiếu, bảng tương tác', N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.PhongHoc WHERE MaPhong = N'P202')
        INSERT INTO dbo.PhongHoc (MaPhong, TenPhong, ViTri, SucChua, ThietBi, TrangThai)
        VALUES (N'P202', N'Phòng 202', N'Tầng 2 — dãy B', 25, N'Máy chiếu, bảng trắng', N'Hoạt động');

    /* ---------------------------------------------------------------------------------
       4. NGÀY LỄ
       --------------------------------------------------------------------------------- */
    PRINT N'--- 4. Ngày lễ ---';

    IF NOT EXISTS (SELECT 1 FROM dbo.NgayLe WHERE TenNgayLe = N'Tết Dương lịch')
        INSERT INTO dbo.NgayLe (Ngay, DenNgay, TenNgayLe, GhiChu)
        VALUES ('2027-01-01', NULL, N'Tết Dương lịch', NULL);

    IF NOT EXISTS (SELECT 1 FROM dbo.NgayLe WHERE TenNgayLe = N'Tết Nguyên Đán')
        INSERT INTO dbo.NgayLe (Ngay, DenNgay, TenNgayLe, GhiChu)
        VALUES ('2027-02-05', '2027-02-11', N'Tết Nguyên Đán', NULL);

    IF NOT EXISTS (SELECT 1 FROM dbo.NgayLe WHERE TenNgayLe = N'Giỗ Tổ Hùng Vương')
        INSERT INTO dbo.NgayLe (Ngay, DenNgay, TenNgayLe, GhiChu)
        VALUES ('2027-04-16', NULL, N'Giỗ Tổ Hùng Vương', NULL);

    IF NOT EXISTS (SELECT 1 FROM dbo.NgayLe WHERE TenNgayLe = N'Ngày Giải phóng miền Nam')
        INSERT INTO dbo.NgayLe (Ngay, DenNgay, TenNgayLe, GhiChu)
        VALUES ('2027-04-30', '2027-05-01', N'Ngày Giải phóng miền Nam', NULL);

    IF NOT EXISTS (SELECT 1 FROM dbo.NgayLe WHERE TenNgayLe = N'Quốc khánh')
        INSERT INTO dbo.NgayLe (Ngay, DenNgay, TenNgayLe, GhiChu)
        VALUES ('2027-09-02', NULL, N'Quốc khánh', NULL);

    /* ---------------------------------------------------------------------------------
       5. NHÂN SỰ — nhân viên + giáo viên + trợ giảng
       --------------------------------------------------------------------------------- */
    PRINT N'--- 5. Nhân sự ---';

    INSERT INTO dbo.TaiKhoan (MaVaiTro, TenDangNhap, MatKhauHash, Email, TrangThaiTaiKhoan)
    SELECT x.MaVaiTro, x.TenDangNhap, @matKhauHash, x.Email, N'Hoạt động'
    FROM (VALUES
            (N'NVHV001', @vtHocVu,    N'nvhv001@huitlingo.edu.vn'),
            (N'NVTV001', @vtTuVan,    N'nvtv001@huitlingo.edu.vn'),
            (N'NVKT001', @vtKeToan,   N'nvkt001@huitlingo.edu.vn'),
            (N'GV001',   @vtGiaoVien, N'gv001@huitlingo.edu.vn'),
            (N'GV002',   @vtGiaoVien, N'gv002@huitlingo.edu.vn'),
            (N'GV003',   @vtGiaoVien, N'gv003@huitlingo.edu.vn'),
            (N'TG001',   @vtTroGiang, N'tg001@huitlingo.edu.vn'),
            (N'TG002',   @vtTroGiang, N'tg002@huitlingo.edu.vn')
         ) AS x (TenDangNhap, MaVaiTro, Email)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan t WHERE t.TenDangNhap = x.TenDangNhap);

    INSERT INTO dbo.NhanVien (MaNhanVien, HoTen, NgaySinh, GioiTinh, SoDienThoai, Email, DiaChi, ChucVu, NgayVaoLam, TrangThaiLamViec)
    SELECT x.MaNhanVien, x.HoTen, x.NgaySinh, x.GioiTinh, x.SoDienThoai, x.Email, N'TP. Hồ Chí Minh', x.ChucVu, x.NgayVaoLam, N'Đang làm việc'
    FROM (VALUES
            (N'NVHV001', N'Nguyễn Thị Hồng Vân', CAST('1992-04-18' AS date), N'Nữ',  N'0903111222', N'nvhv001@huitlingo.edu.vn', N'Nhân viên học vụ',  CAST('2021-03-01' AS date)),
            (N'NVTV001', N'Trần Quốc Bảo',       CAST('1995-09-02' AS date), N'Nam', N'0903333444', N'nvtv001@huitlingo.edu.vn', N'Nhân viên tư vấn',  CAST('2022-06-15' AS date)),
            (N'NVKT001', N'Lê Thị Kim Ngân',     CAST('1990-12-11' AS date), N'Nữ',  N'0903555666', N'nvkt001@huitlingo.edu.vn', N'Nhân viên kế toán', CAST('2020-01-06' AS date))
         ) AS x (MaNhanVien, HoTen, NgaySinh, GioiTinh, SoDienThoai, Email, ChucVu, NgayVaoLam)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.NhanVien n WHERE n.MaNhanVien = x.MaNhanVien);

    INSERT INTO dbo.GiaoVien (MaGiaoVien, HoTen, NgaySinh, GioiTinh, SoDienThoai, Email, DiaChi, LoaiGiaoVien, ChuyenMon, GhiChuBangCap, SoNamKinhNghiem, NgayVaoLam, TrangThai)
    SELECT x.MaGiaoVien, x.HoTen, x.NgaySinh, x.GioiTinh, x.SoDienThoai, x.Email, N'TP. Hồ Chí Minh',
           x.LoaiGiaoVien, x.ChuyenMon, x.GhiChuBangCap, x.SoNam, x.NgayVaoLam, N'Đang làm việc'
    FROM (VALUES
            (N'GV001', N'Nguyễn Thị Mai Anh', CAST('1991-07-21' AS date), N'Nữ',  N'0912111333', N'gv001@huitlingo.edu.vn',
             N'Giáo viên', N'IELTS, Tiếng Anh giao tiếp', N'IELTS 8.0 (2023); TESOL (2020)', 6, CAST('2021-08-01' AS date)),
            (N'GV002', N'Trần Văn Hùng',       CAST('1988-02-14' AS date), N'Nam', N'0912222444', N'gv002@huitlingo.edu.vn',
             N'Giáo viên', N'Cambridge, Tiếng Anh thiếu nhi', N'CELTA (2019); Cambridge TKT (2021)', 9, CAST('2019-05-01' AS date)),
            (N'GV003', N'David Miller',        CAST('1985-11-30' AS date), N'Nam', N'0912333555', N'gv003@huitlingo.edu.vn',
             N'Giáo viên nước ngoài', N'IELTS Speaking & Listening', N'BA Linguistics; CELTA', 12, CAST('2018-09-01' AS date)),
            (N'TG001', N'Phạm Thu Trang',      CAST('1999-05-07' AS date), N'Nữ',  N'0912444666', N'tg001@huitlingo.edu.vn',
             N'Trợ giảng', N'Hỗ trợ lớp IELTS & Giao tiếp', N'Chứng chỉ TESOL trợ giảng', 2, CAST('2024-02-01' AS date)),
            (N'TG002', N'Vũ Minh Khoa',        CAST('2000-10-19' AS date), N'Nam', N'0912555777', N'tg002@huitlingo.edu.vn',
             N'Trợ giảng', N'Hỗ trợ lớp thiếu nhi', N'Chứng chỉ trợ giảng Cambridge', 1, CAST('2025-01-15' AS date))
         ) AS x (MaGiaoVien, HoTen, NgaySinh, GioiTinh, SoDienThoai, Email, LoaiGiaoVien, ChuyenMon, GhiChuBangCap, SoNam, NgayVaoLam)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.GiaoVien g WHERE g.MaGiaoVien = x.MaGiaoVien);

    /* ---------------------------------------------------------------------------------
       6. PHỤ HUYNH & HỌC VIÊN
       --------------------------------------------------------------------------------- */
    PRINT N'--- 6. Phụ huynh & học viên ---';

    INSERT INTO dbo.PhuHuynh (HoTen, SoDienThoai, Email, DiaChi, NgheNghiep)
    SELECT x.HoTen, x.SoDienThoai, x.Email, N'TP. Hồ Chí Minh', x.NgheNghiep
    FROM (VALUES
            (N'Nguyễn Văn Thành', N'0987111222', N'ph1@example.com', N'Kinh doanh'),
            (N'Trần Thị Lan',     N'0987333444', N'ph2@example.com', N'Giáo viên'),
            (N'Lê Hoàng Phúc',    N'0987555666', N'ph3@example.com', N'Kỹ sư')
         ) AS x (HoTen, SoDienThoai, Email, NgheNghiep)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.PhuHuynh p WHERE p.SoDienThoai = x.SoDienThoai);

    DECLARE @ph1 int = (SELECT MaPhuHuynh FROM dbo.PhuHuynh WHERE SoDienThoai = N'0987111222');
    DECLARE @ph2 int = (SELECT MaPhuHuynh FROM dbo.PhuHuynh WHERE SoDienThoai = N'0987333444');
    DECLARE @ph3 int = (SELECT MaPhuHuynh FROM dbo.PhuHuynh WHERE SoDienThoai = N'0987555666');

    INSERT INTO dbo.TaiKhoan (MaVaiTro, TenDangNhap, MatKhauHash, Email, TrangThaiTaiKhoan)
    SELECT x.MaVaiTro, x.TenDangNhap, @matKhauHash, x.Email, N'Hoạt động'
    FROM (VALUES
            (N'HV001', @vtHocVien, N'hv001@huitlingo.edu.vn'),
            (N'HV002', @vtHocVien, N'hv002@huitlingo.edu.vn'),
            (N'HV003', @vtHocVien, N'hv003@huitlingo.edu.vn'),
            (N'HV004', @vtHocVien, N'hv004@huitlingo.edu.vn'),
            (N'HV005', @vtHocVien, N'hv005@huitlingo.edu.vn'),
            (N'HV006', @vtHocVien, N'hv006@huitlingo.edu.vn'),
            (N'HV007', @vtHocVien, N'hv007@huitlingo.edu.vn'),
            (N'HV008', @vtHocVien, N'hv008@huitlingo.edu.vn'),
            (N'HV009', @vtHocVien, N'hv009@huitlingo.edu.vn'),
            (N'HV010', @vtHocVien, N'hv010@huitlingo.edu.vn')
         ) AS x (TenDangNhap, MaVaiTro, Email)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TaiKhoan t WHERE t.TenDangNhap = x.TenDangNhap);

    INSERT INTO dbo.HocVien (MaHocVien, MaPhuHuynh, HoTen, NgaySinh, GioiTinh, SoDienThoai, Email, DiaChi,
                             MoiQuanHePhuHuynh, HoTenCha, HoTenMe, MucTieuHocTap, TrinhDoHienTai,
                             TrangThaiHocTap, NgayNhapHoc)
    SELECT x.MaHocVien, x.MaPhuHuynh, x.HoTen, x.NgaySinh, x.GioiTinh, x.SoDienThoai, x.Email, N'TP. Hồ Chí Minh',
           N'Cha/Mẹ', x.HoTenCha, x.HoTenMe, x.MucTieu, x.TrinhDo, x.TrangThai, x.NgayNhapHoc
    FROM (VALUES
            (N'HV001', @ph1, N'Nguyễn Hoàng Nam', CAST('2008-03-15' AS date), N'Nam', N'0931112222', N'hv001@huitlingo.edu.vn',
             N'Nguyễn Văn Thành', NULL, N'Đạt IELTS 6.0 để xét tuyển đại học', N'A2', N'Đang học', CAST('2026-10-28' AS date)),
            (N'HV002', @ph1, N'Nguyễn Thị Ngọc Diệp', CAST('2008-08-22' AS date), N'Nữ', N'0931113333', N'hv002@huitlingo.edu.vn',
             N'Nguyễn Văn Thành', NULL, N'Cải thiện 4 kỹ năng IELTS', N'A2', N'Đang học', CAST('2026-10-28' AS date)),
            (N'HV003', @ph2, N'Trần Minh Khang', CAST('2007-12-05' AS date), N'Nam', N'0931114444', N'hv003@huitlingo.edu.vn',
             NULL, N'Trần Thị Lan', N'Đạt IELTS 5.5', N'B1', N'Đang học', CAST('2026-10-29' AS date)),
            (N'HV004', @ph2, N'Trần Gia Hân', CAST('2009-01-19' AS date), N'Nữ', N'0931115555', N'hv004@huitlingo.edu.vn',
             NULL, N'Trần Thị Lan', N'Làm quen IELTS', N'A1', N'Đang tư vấn', NULL),
            (N'HV005', @ph3, N'Lê Bảo Long', CAST('2017-06-11' AS date), N'Nam', N'0931116666', N'hv005@huitlingo.edu.vn',
             N'Lê Hoàng Phúc', NULL, N'Hoàn thành Cambridge Starters', N'Pre-A1', N'Đang học', CAST('2026-10-29' AS date)),
            (N'HV006', @ph3, N'Lê Khánh Linh', CAST('2018-02-27' AS date), N'Nữ', N'0931117777', N'hv006@huitlingo.edu.vn',
             N'Lê Hoàng Phúc', NULL, N'Hoàn thành Cambridge Starters', N'Pre-A1', N'Đang học', CAST('2026-10-29' AS date)),
            (N'HV007', @ph3, N'Lê Anh Tuấn', CAST('2017-09-30' AS date), N'Nam', N'0931118888', N'hv007@huitlingo.edu.vn',
             N'Lê Hoàng Phúc', NULL, N'Hoàn thành Cambridge Starters', N'Pre-A1', N'Đang học', CAST('2026-10-30' AS date)),
            (N'HV008', @ph1, N'Nguyễn Đức Duy', CAST('2016-04-08' AS date), N'Nam', N'0931119999', N'hv008@huitlingo.edu.vn',
             N'Nguyễn Văn Thành', NULL, N'Chuyển tiếp lên Cambridge Movers', N'A1', N'Đang học', CAST('2026-11-20' AS date)),
            (N'HV009', @ph2, N'Trần Thảo Vy', CAST('2016-11-16' AS date), N'Nữ', N'0932221111', N'hv009@huitlingo.edu.vn',
             NULL, N'Trần Thị Lan', N'Luyện Cambridge Movers', N'A1', N'Đang học', CAST('2026-11-20' AS date)),
            (N'HV010', @ph3, N'Lê Minh Quân', CAST('2016-07-03' AS date), N'Nam', N'0932222222', N'hv010@huitlingo.edu.vn',
             N'Lê Hoàng Phúc', NULL, N'Luyện Cambridge Movers', N'A1', N'Đang tư vấn', NULL)
         ) AS x (MaHocVien, MaPhuHuynh, HoTen, NgaySinh, GioiTinh, SoDienThoai, Email, HoTenCha, HoTenMe, MucTieu, TrinhDo, TrangThai, NgayNhapHoc)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HocVien h WHERE h.MaHocVien = x.MaHocVien);

    /* ---------------------------------------------------------------------------------
       7. LỚP HỌC
       --------------------------------------------------------------------------------- */
    PRINT N'--- 7. Lớp học ---';

    INSERT INTO dbo.LopHoc (MaLop, TenLop, MaKhoaHoc, MaNhanVienHocVu,
                            NgayBatDau, NgayKetThucDuKien, GioBatDau, GioKetThuc,
                            ThuBuoi1, ThuBuoi2, SiSoToiDa, TrangThai)
    VALUES (N'IELTS-A01', N'IELTS Foundation 1 — A01', @khIELTS, N'NVHV001',
            '2026-11-02', '2027-01-20', CAST('18:00' AS time), CAST('20:00' AS time),
            2, 4, 18, N'Đang học');

    INSERT INTO dbo.LopHoc (MaLop, TenLop, MaKhoaHoc, MaNhanVienHocVu,
                            NgayBatDau, NgayKetThucDuKien, GioBatDau, GioKetThuc,
                            ThuBuoi1, ThuBuoi2, SiSoToiDa, TrangThai)
    VALUES (N'STARTERS-A01', N'Starters 1 — A01', @khStarters, N'NVHV001',
            '2026-11-03', '2027-01-26', CAST('17:30' AS time), CAST('19:30' AS time),
            3, 5, 16, N'Đang học');

    INSERT INTO dbo.LopHoc (MaLop, TenLop, MaKhoaHoc, MaNhanVienHocVu,
                            NgayBatDau, NgayKetThucDuKien, GioBatDau, GioKetThuc,
                            ThuBuoi1, ThuBuoi2, SiSoToiDa, TrangThai)
    VALUES (N'MOVERS-A01', N'Movers 1 — A01', @khMovers, N'NVHV001',
            '2026-12-05', '2027-02-21', CAST('08:00' AS time), CAST('10:00' AS time),
            6, 7, 16, N'Chuẩn bị mở');

    /* ---------------------------------------------------------------------------------
       8. LỊCH HỌC TUẦN + PHÂN CÔNG GIẢNG DẠY
       --------------------------------------------------------------------------------- */
    PRINT N'--- 8. Lịch học & phân công ---';

    INSERT INTO dbo.LichHoc (MaLopHoc, MaPhongHoc, ThuTrongTuan, GioBatDau, GioKetThuc, NgayApDungTu, NgayApDungDen, TrangThai)
    SELECT l.MaLopHoc, p.MaPhongHoc, l.ThuBuoi1, l.GioBatDau, l.GioKetThuc, l.NgayBatDau, NULL, N'Hoạt động'
    FROM dbo.LopHoc l
    INNER JOIN dbo.PhongHoc p
            ON p.MaPhong = CASE l.MaLop WHEN N'IELTS-A01' THEN N'P101'
                                        WHEN N'STARTERS-A01' THEN N'P102'
                                        ELSE N'P201' END
    WHERE l.MaLop IN (N'IELTS-A01', N'STARTERS-A01', N'MOVERS-A01')
      AND l.ThuBuoi1 IS NOT NULL;

    INSERT INTO dbo.LichHoc (MaLopHoc, MaPhongHoc, ThuTrongTuan, GioBatDau, GioKetThuc, NgayApDungTu, NgayApDungDen, TrangThai)
    SELECT l.MaLopHoc, p.MaPhongHoc, l.ThuBuoi2, l.GioBatDau, l.GioKetThuc, l.NgayBatDau, NULL, N'Hoạt động'
    FROM dbo.LopHoc l
    INNER JOIN dbo.PhongHoc p
            ON p.MaPhong = CASE l.MaLop WHEN N'IELTS-A01' THEN N'P101'
                                        WHEN N'STARTERS-A01' THEN N'P102'
                                        ELSE N'P201' END
    WHERE l.MaLop IN (N'IELTS-A01', N'STARTERS-A01', N'MOVERS-A01')
      AND l.ThuBuoi2 IS NOT NULL;

    INSERT INTO dbo.PhanCongGiangDay (MaLopHoc, MaGiaoVien, VaiTroPhanCong, NgayBatDau, NgayKetThuc, TrangThai, GhiChu)
    SELECT l.MaLopHoc, x.MaGiaoVien, x.VaiTro, l.NgayBatDau, NULL, N'Đang phân công', NULL
    FROM dbo.LopHoc l
    CROSS JOIN (VALUES (N'IELTS-A01',    N'GV001',   N'Giáo viên chính'),
                       (N'IELTS-A01',    N'GV003',   N'Giáo viên nước ngoài'),
                       (N'IELTS-A01',    N'TG001',   N'Trợ giảng'),
                       (N'STARTERS-A01', N'GV002',   N'Giáo viên chính'),
                       (N'STARTERS-A01', N'GV003',   N'Giáo viên nước ngoài'),
                       (N'STARTERS-A01', N'TG002',   N'Trợ giảng'),
                       (N'MOVERS-A01',   N'GV002',   N'Giáo viên chính'),
                       (N'MOVERS-A01',   N'GV003',   N'Giáo viên nước ngoài'),
                       (N'MOVERS-A01',   N'TG001',   N'Trợ giảng')
               ) AS x (MaLop, MaGiaoVien, VaiTro)
    WHERE l.MaLop = x.MaLop;

    /* ---------------------------------------------------------------------------------
       9. SINH CA HỌC (dời ngày lễ, buổi lẻ = GV nước ngoài, buổi chẵn = GV Việt)
       --------------------------------------------------------------------------------- */
    PRINT N'--- 9. Ca học ---';

    DECLARE @Lop TABLE
    (
        MaLop     varchar(30)  NOT NULL PRIMARY KEY,
        MaLopHoc  int          NOT NULL,
        MaKhoaHoc int          NOT NULL,
        Thu1      tinyint      NOT NULL,
        Thu2      tinyint      NOT NULL,
        NgayBD    date         NOT NULL,
        GioBD     time(0)      NOT NULL,
        MaPhong   int          NOT NULL,
        GVChinh   varchar(20)  NOT NULL,
        GVNN      varchar(20)  NOT NULL,
        TG        varchar(20)  NOT NULL
    );

    INSERT INTO @Lop (MaLop, MaLopHoc, MaKhoaHoc, Thu1, Thu2, NgayBD, GioBD, MaPhong, GVChinh, GVNN, TG)
    SELECT l.MaLop,
           l.MaLopHoc,
           l.MaKhoaHoc,
           l.ThuBuoi1,
           l.ThuBuoi2,
           l.NgayBatDau,
           CAST(l.GioBatDau AS time(0)),
           p.MaPhongHoc,
           CASE l.MaLop WHEN N'IELTS-A01' THEN N'GV001' ELSE N'GV002' END,
           N'GV003',
           CASE l.MaLop WHEN N'STARTERS-A01' THEN N'TG002' ELSE N'TG001' END
    FROM dbo.LopHoc l
    INNER JOIN dbo.PhongHoc p
            ON p.MaPhong = CASE l.MaLop WHEN N'IELTS-A01' THEN N'P101'
                                        WHEN N'STARTERS-A01' THEN N'P102'
                                        ELSE N'P201' END
    WHERE l.MaLop IN (N'IELTS-A01', N'STARTERS-A01', N'MOVERS-A01');

    DECLARE @maLop      varchar(30),
            @maLopHoc   int,
            @maKhoaHoc  int,
            @thu1       tinyint,
            @thu2       tinyint,
            @ngayBD     date,
            @gioBD      time(0),
            @maPhong    int,
            @gvChinh    varchar(20),
            @gvNN       varchar(20),
            @tg         varchar(20);

    DECLARE @maLichLe   int,
            @maLichChan int,
            @doLech     int,
            @soBuoi     int,
            @buoi       int,
            @ngayBDau   date,
            @ngay       date,
            @soNgayDoi  int,
            @ngayCuoi   date,
            @maNoiDung  int,
            @tieuDe     nvarchar(200),
            @loaiBuoi   nvarchar(30),
            @noiDungCa  nvarchar(300),
            @trangThai  nvarchar(50);

    DECLARE curLop CURSOR LOCAL FAST_FORWARD FOR
        SELECT MaLop, MaLopHoc, MaKhoaHoc, Thu1, Thu2, NgayBD, GioBD, MaPhong, GVChinh, GVNN, TG
        FROM @Lop
        ORDER BY MaLop;

    OPEN curLop;
    FETCH NEXT FROM curLop INTO @maLop, @maLopHoc, @maKhoaHoc, @thu1, @thu2, @ngayBD, @gioBD, @maPhong, @gvChinh, @gvNN, @tg;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @maLichLe   = MIN(MaLichHoc) FROM dbo.LichHoc WHERE MaLopHoc = @maLopHoc AND ThuTrongTuan = @thu1;
        SELECT @maLichChan = MIN(MaLichHoc) FROM dbo.LichHoc WHERE MaLopHoc = @maLopHoc AND ThuTrongTuan = @thu2;

        SET @doLech = ((CAST(@thu2 AS int) - CAST(@thu1 AS int)) + 7) % 7;

        SELECT @soBuoi = SoBuoi FROM dbo.KhoaHoc WHERE MaKhoaHoc = @maKhoaHoc;
        IF ISNULL(@soBuoi, 0) = 0 SET @soBuoi = 20;

        -- Ngày của buổi 1 = thứ @thu1 đầu tiên tính từ ngày bắt đầu lớp
        SET @ngayBDau = @ngayBD;
        WHILE DATEPART(weekday, @ngayBDau) <> @thu1
            SET @ngayBDau = DATEADD(day, 1, @ngayBDau);

        SET @buoi      = 1;
        SET @soNgayDoi = 0;
        SET @ngayCuoi  = NULL;

        WHILE @buoi <= @soBuoi
        BEGIN
            SET @ngay = DATEADD(day,
                                ((@buoi - 1) / 2) * 7
                                + CASE WHEN @buoi % 2 = 1 THEN 0 ELSE @doLech END
                                + @soNgayDoi,
                                @ngayBDau);

            -- Dời +7 ngày nếu rơi vào kỳ nghỉ (lặp lại cho kỳ nghỉ dài như Tết)
            WHILE EXISTS (SELECT 1 FROM dbo.NgayLe
                           WHERE @ngay >= Ngay AND @ngay <= ISNULL(DenNgay, Ngay))
            BEGIN
                SET @ngay      = DATEADD(day, 7, @ngay);
                SET @soNgayDoi = @soNgayDoi + 7;
            END

            SELECT @maNoiDung = NULL, @tieuDe = NULL, @loaiBuoi = NULL;

            SELECT @maNoiDung = MaNoiDung, @tieuDe = TieuDe, @loaiBuoi = LoaiBuoi
            FROM dbo.NoiDungBaiHoc
            WHERE MaKhoaHoc = @maKhoaHoc AND SoBuoi = @buoi;

            SET @noiDungCa = N'Buổi ' + CAST(@buoi AS nvarchar(10))
                             + ISNULL(N' — ' + @tieuDe, N'');

            SET @trangThai =
                CASE
                    WHEN @ngay < @homNay THEN N'Đã hoàn thành'
                    WHEN @ngay > @homNay THEN N'Chưa diễn ra'
                    WHEN CAST(GETDATE() AS time) < CAST(@gioBD AS time) THEN N'Chưa diễn ra'
                    WHEN CAST(GETDATE() AS time) >= CAST(DATEADD(hour, 2, CAST(@gioBD AS datetime)) AS time)
                         THEN N'Đã hoàn thành'
                    ELSE N'Đang diễn ra'
                END;

            INSERT INTO dbo.CaHoc (MaLopHoc, MaLichHoc, MaPhongHoc, MaGiaoVienThucTe, MaTroGiangThucTe,
                                   NgayHoc, GioBatDau, GioKetThuc, NoiDungBaiHoc, MaNoiDung, SoBuoi,
                                   LoaiBuoi, TrangThai, LyDoThayDoi)
            VALUES (@maLopHoc,
                    CASE WHEN @buoi % 2 = 1 THEN @maLichLe ELSE @maLichChan END,
                    @maPhong,
                    CASE WHEN @buoi % 2 = 1 THEN @gvNN ELSE @gvChinh END,
                    @tg,
                    @ngay, @gioBD, CAST(DATEADD(hour, 2, CAST(@gioBD AS datetime)) AS time),
                    @noiDungCa, @maNoiDung, @buoi,
                    ISNULL(@loaiBuoi, N'Buổi học'), @trangThai, NULL);

            SET @ngayCuoi = @ngay;
            SET @buoi = @buoi + 1;
        END

        IF @ngayCuoi IS NOT NULL
            UPDATE dbo.LopHoc SET NgayKetThucDuKien = @ngayCuoi WHERE MaLopHoc = @maLopHoc;

        FETCH NEXT FROM curLop INTO @maLop, @maLopHoc, @maKhoaHoc, @thu1, @thu2, @ngayBD, @gioBD, @maPhong, @gvChinh, @gvNN, @tg;
    END

    CLOSE curLop;
    DEALLOCATE curLop;

    /* ---------------------------------------------------------------------------------
       10. ĐĂNG KÝ HỌC + HỌC PHÍ + THANH TOÁN + BIÊN NHẬN
       --------------------------------------------------------------------------------- */
    PRINT N'--- 10. Đăng ký học & học phí ---';

    DECLARE @DK TABLE
    (
        MaHV    varchar(20)  NOT NULL,
        MaLop   varchar(30)  NOT NULL,
        DaDong  decimal(18,2) NOT NULL,
        NgayDK  datetime     NOT NULL
    );

    INSERT INTO @DK (MaHV, MaLop, DaDong, NgayDK) VALUES
        (N'HV001', N'IELTS-A01',    6500000, '2026-10-28T09:15:00'),
        (N'HV002', N'IELTS-A01',    6500000, '2026-10-28T10:40:00'),
        (N'HV003', N'IELTS-A01',    3000000, '2026-10-29T14:05:00'),
        (N'HV004', N'IELTS-A01',          0, '2026-11-30T08:30:00'),
        (N'HV005', N'STARTERS-A01', 3600000, '2026-10-29T16:20:00'),
        (N'HV006', N'STARTERS-A01', 3600000, '2026-10-29T16:45:00'),
        (N'HV007', N'STARTERS-A01', 1500000, '2026-10-30T09:00:00'),
        (N'HV008', N'MOVERS-A01',   4200000, '2026-11-20T11:10:00'),
        (N'HV009', N'MOVERS-A01',   4200000, '2026-11-20T15:25:00'),
        (N'HV010', N'MOVERS-A01',         0, '2026-12-01T10:00:00');

    INSERT INTO dbo.DangKyHoc (MaHocVien, MaKhoaHoc, MaLopHoc, MaLopDuKien, MaNhanVienTuVan, MaUuDai,
                               NgayDangKy, LichHocMongMuon, HocPhiGoc, SoTienGiam, NgayXepLop,
                               TrangThaiDangKy, GhiChu)
    SELECT d.MaHV,
           l.MaKhoaHoc,
           CASE WHEN d.DaDong >= k.HocPhiCoBan THEN l.MaLopHoc ELSE NULL END,
           l.MaLopHoc,
           N'NVTV001',
           NULL,
           d.NgayDK,
           CASE l.MaLop WHEN N'IELTS-A01' THEN N'Tối 2-4-6'
                        WHEN N'STARTERS-A01' THEN N'Chiều 3-5'
                        ELSE N'Cuối tuần' END,
           k.HocPhiCoBan,
           0,
           CASE WHEN d.DaDong >= k.HocPhiCoBan THEN DATEADD(day, 1, d.NgayDK) ELSE NULL END,
           CASE WHEN d.DaDong >= k.HocPhiCoBan THEN N'Đã xếp lớp' ELSE N'Chờ xử lý' END,
           NULL
    FROM @DK d
    INNER JOIN dbo.LopHoc l  ON l.MaLop = d.MaLop
    INNER JOIN dbo.KhoaHoc k ON k.MaKhoaHoc = l.MaKhoaHoc;

    INSERT INTO dbo.HocPhi (MaDangKy, SoTienGoc, SoTienGiam, SoTienDaDong, HanThanhToan, TrangThaiHocPhi, NgayTao, DaAn)
    SELECT dk.MaDangKy,
           dk.HocPhiGoc,
           0,
           d.DaDong,
           DATEADD(day, 10, CAST(dk.NgayDangKy AS date)),
           CASE WHEN d.DaDong <= 0 THEN N'Chưa thanh toán'
                WHEN d.DaDong >= dk.HocPhiSauGiam THEN N'Đã thanh toán'
                ELSE N'Thanh toán một phần' END,
           dk.NgayDangKy,
           0
    FROM dbo.DangKyHoc dk
    INNER JOIN dbo.LopHoc l ON l.MaLopHoc = dk.MaLopDuKien
    INNER JOIN @DK d        ON d.MaHV = dk.MaHocVien AND d.MaLop = l.MaLop;

    INSERT INTO dbo.ThanhToan (MaHocPhi, MaNhanVienKeToan, SoTien, NgayThanhToan, PhuongThucThanhToan,
                               MaGiaoDich, LoaiGiaoDich, TrangThai, GhiChu)
    SELECT hp.MaHocPhi,
           N'NVKT001',
           d.DaDong,
           DATEADD(day, 2, dk.NgayDangKy),
           CASE WHEN d.DaDong >= dk.HocPhiSauGiam THEN N'Chuyển khoản' ELSE N'Tiền mặt' END,
           N'DEMO-' + d.MaHV,
           N'Thu tiền',
           N'Thành công',
           CASE WHEN d.DaDong >= dk.HocPhiSauGiam THEN N'Thu đủ học phí'
                ELSE N'Thu đợt 1' END
    FROM dbo.DangKyHoc dk
    INNER JOIN dbo.LopHoc l  ON l.MaLopHoc = dk.MaLopDuKien
    INNER JOIN @DK d         ON d.MaHV = dk.MaHocVien AND d.MaLop = l.MaLop
    INNER JOIN dbo.HocPhi hp ON hp.MaDangKy = dk.MaDangKy
    WHERE d.DaDong > 0;

    INSERT INTO dbo.BienNhan (MaThanhToan, MaNhanVienLap, SoBienNhan, NgayLap, SoTienXacNhan, NoiDung, TrangThai)
    SELECT tt.MaThanhToan,
           N'NVKT001',
           N'BN' + CONVERT(varchar(8), tt.NgayThanhToan, 112)
                 + RIGHT(N'000' + CAST(ROW_NUMBER() OVER (ORDER BY tt.MaThanhToan) AS varchar(10)), 3),
           tt.NgayThanhToan,
           tt.SoTien,
           N'Biên nhận thu học phí',
           N'Đã phát hành'
    FROM dbo.ThanhToan tt
    WHERE tt.MaGiaoDich LIKE N'DEMO-%';

    /* ---------------------------------------------------------------------------------
       11. ĐIỂM DANH cho các buổi đã diễn ra
       --------------------------------------------------------------------------------- */
    PRINT N'--- 11. Điểm danh ---';

    INSERT INTO dbo.DiemDanh (MaCaHoc, MaHocVien, TrangThaiDiemDanh, ThoiGianDiemDanh, MaTaiKhoanThucHien, GhiChu)
    SELECT c.MaCaHoc,
           dk.MaHocVien,
           CASE WHEN c.SoBuoi IN (3, 7) AND dk.MaHocVien = N'HV003' THEN N'Vắng có phép'
                WHEN c.SoBuoi = 9     AND dk.MaHocVien = N'HV001' THEN N'Đi trễ'
                ELSE N'Có mặt' END,
           CAST(c.NgayHoc AS datetime) + CAST(c.GioBatDau AS datetime),
           @tkAdmin,
           NULL
    FROM dbo.CaHoc c
    INNER JOIN dbo.DangKyHoc dk
            ON dk.MaLopHoc = c.MaLopHoc
           AND dk.TrangThaiDangKy IN (N'Đã xếp lớp', N'Hoàn thành')
    WHERE c.TrangThai = N'Đã hoàn thành';

    /* ---------------------------------------------------------------------------------
       12. ĐIỂM SỐ — lớp IELTS buổi 1..11 đã học
       --------------------------------------------------------------------------------- */
    PRINT N'--- 12. Điểm số ---';

    DECLARE @lopIELTS int = (SELECT MaLopHoc FROM dbo.LopHoc WHERE MaLop = N'IELTS-A01');

    DECLARE @Diem TABLE (MaHV varchar(20) NOT NULL, TenLoaiDiem nvarchar(150) NOT NULL,
                         Diem decimal(6,2) NOT NULL, NhanXet nvarchar(1000) NULL);

    INSERT INTO @Diem (MaHV, TenLoaiDiem, Diem, NhanXet) VALUES
        (N'HV001', N'Chuyên cần',           10.0, N'Đi học đầy đủ, tích cực phát biểu.'),
        (N'HV002', N'Chuyên cần',            9.0, N'Nghỉ 1 buổi có phép.'),
        (N'HV003', N'Chuyên cần',            7.0, N'Nghỉ 2 buổi, cần sắp xếp thời gian tốt hơn.'),
        (N'HV001', N'Kiểm tra giữa kỳ',      8.0, N'Listening tốt, cần cải thiện Writing Task 2.'),
        (N'HV002', N'Kiểm tra giữa kỳ',      6.5, N'Cần luyện thêm Reading dạng True/False/Not Given.'),
        (N'HV003', N'Kiểm tra giữa kỳ',      4.5, N'Cần ôn lại cấu trúc bài luận.');

    INSERT INTO dbo.DiemSo (MaDangKy, MaLoaiDiem, MaGiaoVien, Diem, NhanXet, TrangThaiKetQua,
                            LanKiemTra, MaCaHoc, NgayCham)
    SELECT dk.MaDangKy,
           ld.MaLoaiDiem,
           N'GV001',
           x.Diem,
           x.NhanXet,
           CASE WHEN x.Diem >= 5 THEN N'Đạt' ELSE N'Không đạt' END,
           1,
           NULL,
           GETDATE()
    FROM @Diem x
    INNER JOIN dbo.DangKyHoc dk ON dk.MaHocVien = x.MaHV AND dk.MaLopHoc = @lopIELTS
    INNER JOIN dbo.LoaiDiem ld  ON ld.MaKhoaHoc = dk.MaKhoaHoc AND ld.TenLoaiDiem = x.TenLoaiDiem;

    /* ---------------------------------------------------------------------------------
       13. THÔNG BÁO + ƯU ĐÃI
       --------------------------------------------------------------------------------- */
    PRINT N'--- 13. Thông báo & ưu đãi ---';

    DECLARE @lopStarters int = (SELECT MaLopHoc FROM dbo.LopHoc WHERE MaLop = N'STARTERS-A01');
    DECLARE @tkHV003     int = (SELECT MaTaiKhoan FROM dbo.TaiKhoan WHERE TenDangNhap = N'HV003');

    INSERT INTO dbo.ThongBao (MaTaiKhoanGui, MaTaiKhoanNhan, MaLopHoc, TieuDe, NoiDung, LoaiThongBao, ThoiGianGui, TrangThai)
    VALUES (@tkAdmin, NULL, @lopIELTS,
            N'Lịch nghỉ Tết Dương lịch',
            N'Trung tâm nghỉ ngày 01/01/2027. Buổi học rơi vào ngày này sẽ được dời sang tuần kế tiếp, lịch cụ thể giáo viên sẽ thông báo trên lớp.',
            N'Lịch học', DATEADD(day, -2, GETDATE()), N'Đã gửi');

    INSERT INTO dbo.ThongBao (MaTaiKhoanGui, MaTaiKhoanNhan, MaLopHoc, TieuDe, NoiDung, LoaiThongBao, ThoiGianGui, TrangThai)
    VALUES (@tkAdmin, NULL, @lopStarters,
            N'Nhắc nộp học phí đợt 1',
            N'Phụ huynh vui lòng hoàn tất học phí trước buổi học thứ 10 để bé được giữ chỗ trong lớp.',
            N'Học phí', DATEADD(day, -1, GETDATE()), N'Đã gửi');

    INSERT INTO dbo.ThongBao (MaTaiKhoanGui, MaTaiKhoanNhan, MaLopHoc, TieuDe, NoiDung, LoaiThongBao, ThoiGianGui, TrangThai)
    VALUES (@tkAdmin, @tkHV003, NULL,
            N'Nhắc hoàn tất học phí lớp IELTS-A01',
            N'Hiện tại phiếu học phí của bạn còn thiếu 3.500.000đ. Vui lòng liên hệ phòng kế toán để hoàn tất.',
            N'Học phí', GETDATE(), N'Đã gửi');

    IF NOT EXISTS (SELECT 1 FROM dbo.UuDai WHERE TenUuDai = N'Học viên cũ — giảm 10%')
        INSERT INTO dbo.UuDai (TenUuDai, LoaiGiamGia, GiaTriGiam, SoKhoaHocToiThieu, NgayBatDau, NgayKetThuc, Poster, MoTa, TrangThai)
        VALUES (N'Học viên cũ — giảm 10%', N'Phần trăm', 10, 2, '2026-11-01', '2027-06-30',
                NULL, N'Áp dụng cho học viên đã hoàn thành từ 2 khóa trở lên.', N'Hoạt động');

    IF NOT EXISTS (SELECT 1 FROM dbo.UuDai WHERE TenUuDai = N'Đóng đủ 1 lần — giảm 500.000đ')
        INSERT INTO dbo.UuDai (TenUuDai, LoaiGiamGia, GiaTriGiam, SoKhoaHocToiThieu, NgayBatDau, NgayKetThuc, Poster, MoTa, TrangThai)
        VALUES (N'Đóng đủ 1 lần — giảm 500.000đ', N'Số tiền', 500000, 1, '2026-11-01', '2027-06-30',
                NULL, N'Giảm trực tiếp khi thanh toán toàn bộ học phí ngay lần đầu.', N'Hoạt động');

    /* ---------------------------------------------------------------------------------
       14. BÁO CÁO
       --------------------------------------------------------------------------------- */
    PRINT N'';
    PRINT N'--- Số dòng đã tạo ---';

    SELECT N'Tài khoản'          AS [Bảng], COUNT(*) AS [Số dòng] FROM dbo.TaiKhoan WHERE TenDangNhap NOT LIKE N'ADMIN%'
    UNION ALL SELECT N'Nhân viên',        COUNT(*) FROM dbo.NhanVien
    UNION ALL SELECT N'Giáo viên',        COUNT(*) FROM dbo.GiaoVien
    UNION ALL SELECT N'Học viên',         COUNT(*) FROM dbo.HocVien
    UNION ALL SELECT N'Phụ huynh',        COUNT(*) FROM dbo.PhuHuynh
    UNION ALL SELECT N'Chương trình',     COUNT(*) FROM dbo.ChuongTrinh
    UNION ALL SELECT N'Cấp độ',           COUNT(*) FROM dbo.CapDo
    UNION ALL SELECT N'Khóa học',         COUNT(*) FROM dbo.KhoaHoc
    UNION ALL SELECT N'Nội dung buổi',    COUNT(*) FROM dbo.NoiDungBaiHoc
    UNION ALL SELECT N'Đầu điểm',         COUNT(*) FROM dbo.LoaiDiem
    UNION ALL SELECT N'Phòng học',        COUNT(*) FROM dbo.PhongHoc
    UNION ALL SELECT N'Ngày lễ',          COUNT(*) FROM dbo.NgayLe
    UNION ALL SELECT N'Lớp học',          COUNT(*) FROM dbo.LopHoc
    UNION ALL SELECT N'Lịch học tuần',    COUNT(*) FROM dbo.LichHoc
    UNION ALL SELECT N'Phân công',        COUNT(*) FROM dbo.PhanCongGiangDay
    UNION ALL SELECT N'Ca học',           COUNT(*) FROM dbo.CaHoc
    UNION ALL SELECT N'Đăng ký học',      COUNT(*) FROM dbo.DangKyHoc
    UNION ALL SELECT N'Học phí',          COUNT(*) FROM dbo.HocPhi
    UNION ALL SELECT N'Thanh toán',       COUNT(*) FROM dbo.ThanhToan
    UNION ALL SELECT N'Biên nhận',        COUNT(*) FROM dbo.BienNhan
    UNION ALL SELECT N'Điểm danh',        COUNT(*) FROM dbo.DiemDanh
    UNION ALL SELECT N'Điểm số',          COUNT(*) FROM dbo.DiemSo
    UNION ALL SELECT N'Thông báo',        COUNT(*) FROM dbo.ThongBao
    UNION ALL SELECT N'Ưu đãi',           COUNT(*) FROM dbo.UuDai;

    PRINT N'';
    PRINT N'--- Lớp học ---';

    SELECT l.MaLop                AS [Mã lớp],
           l.TenLop               AS [Tên lớp],
           k.TenKhoaHoc           AS [Khóa học],
           l.TrangThai            AS [Trạng thái],
           l.NgayBatDau           AS [Khai giảng],
           l.NgayKetThucDuKien    AS [Kết thúc dự kiến],
           (SELECT COUNT(*) FROM dbo.CaHoc c WHERE c.MaLopHoc = l.MaLopHoc) AS [Số buổi],
           (SELECT COUNT(*) FROM dbo.DangKyHoc d
             WHERE d.MaLopHoc = l.MaLopHoc AND d.TrangThaiDangKy IN (N'Đã xếp lớp', N'Hoàn thành')) AS [Sĩ số]
    FROM dbo.LopHoc l
    INNER JOIN dbo.KhoaHoc k ON k.MaKhoaHoc = l.MaKhoaHoc
    ORDER BY l.NgayBatDau;

    /* ---------------------------------------------------------------------------------
       15. CHỐT
       --------------------------------------------------------------------------------- */
    IF @CheDo = N'XOA'
    BEGIN
        COMMIT TRANSACTION;
        PRINT N'';
        PRINT N'*** ĐÃ COMMIT — dữ liệu demo đã được ghi.';
        PRINT N'*** Mật khẩu mọi tài khoản demo = mật khẩu ADMIN001.';
        PRINT N'*** Hãy ĐÓNG và CHẠY LẠI API + WinForms để thấy dữ liệu mới.';
    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION;
        PRINT N'';
        PRINT N'*** CHẾ ĐỘ THỬ — đã ROLLBACK, KHÔNG ghi dữ liệu nào.';
    END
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
