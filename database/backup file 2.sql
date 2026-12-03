USE [master]
GO

-- Tạo database nếu máy đích chưa có (không phụ thuộc đường dẫn .mdf/.ldf)
IF DB_ID(N'QuanLyTrungTamNgoaiNgu') IS NULL
    CREATE DATABASE [QuanLyTrungTamNgoaiNgu];
GO

USE [QuanLyTrungTamNgoaiNgu]
GO
/****** Object:  Table [dbo].[BangCap]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BangCap](
	[MaBangCap] [int] IDENTITY(1,1) NOT NULL,
	[MaGiaoVien] [varchar](20) NOT NULL,
	[TenBangCap] [nvarchar](150) NOT NULL,
	[ChuyenNganh] [nvarchar](200) NULL,
	[CoSoDaoTao] [nvarchar](255) NULL,
	[NamTotNghiep] [int] NULL,
	[SoBang] [nvarchar](100) NULL,
	[NgayCap] [date] NULL,
	[TepMinhChung] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaBangCap] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BienNhan]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BienNhan](
	[MaBienNhan] [int] IDENTITY(1,1) NOT NULL,
	[MaThanhToan] [int] NOT NULL,
	[MaNhanVienLap] [varchar](20) NOT NULL,
	[SoBienNhan] [varchar](50) NOT NULL,
	[NgayLap] [datetime2](7) NOT NULL,
	[SoTienXacNhan] [decimal](18, 2) NOT NULL,
	[NoiDung] [nvarchar](500) NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaBienNhan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CaHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CaHoc](
	[MaCaHoc] [int] IDENTITY(1,1) NOT NULL,
	[MaLopHoc] [int] NOT NULL,
	[MaLichHoc] [int] NULL,
	[MaPhongHoc] [int] NOT NULL,
	[MaGiaoVienThucTe] [varchar](20) NULL,
	[MaTroGiangThucTe] [varchar](20) NULL,
	[NgayHoc] [date] NOT NULL,
	[GioBatDau] [time](7) NOT NULL,
	[GioKetThuc] [time](7) NOT NULL,
	[NoiDungBaiHoc] [nvarchar](max) NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
	[LyDoThayDoi] [nvarchar](500) NULL,
	[LoaiBuoi] [nvarchar](30) NOT NULL,
	[SoBuoi] [int] NULL,
	[MaNoiDung] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[MaCaHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CapDo]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CapDo](
	[MaCapDo] [int] IDENTITY(1,1) NOT NULL,
	[MaChuongTrinh] [int] NOT NULL,
	[KyHieuCapDo] [varchar](30) NULL,
	[TenCapDo] [nvarchar](150) NOT NULL,
	[ThuTu] [int] NOT NULL,
	[DieuKienDauVao] [nvarchar](1000) NULL,
	[KetQuaDauRa] [nvarchar](1000) NULL,
	[ThoiLuongDuKienTuan] [int] NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaCapDo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CauHoiKhaoSat]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CauHoiKhaoSat](
	[MaCauHoi] [int] IDENTITY(1,1) NOT NULL,
	[MaKhaoSat] [int] NOT NULL,
	[NoiDungCauHoi] [nvarchar](1000) NOT NULL,
	[LoaiCauHoi] [nvarchar](100) NOT NULL,
	[ThuTu] [int] NOT NULL,
	[BatBuoc] [bit] NOT NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaCauHoi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CauTraLoiKhaoSat]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CauTraLoiKhaoSat](
	[MaCauTraLoi] [int] IDENTITY(1,1) NOT NULL,
	[MaPhanHoiKhaoSat] [int] NOT NULL,
	[MaCauHoi] [int] NOT NULL,
	[GiaTriDanhGia] [decimal](5, 2) NULL,
	[NoiDungTraLoi] [nvarchar](2000) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaCauTraLoi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ChungChi]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ChungChi](
	[MaChungChi] [int] IDENTITY(1,1) NOT NULL,
	[MaGiaoVien] [varchar](20) NOT NULL,
	[TenChungChi] [nvarchar](150) NOT NULL,
	[LoaiChungChi] [nvarchar](100) NULL,
	[DonViCap] [nvarchar](255) NULL,
	[KetQua] [nvarchar](100) NULL,
	[SoChungChi] [nvarchar](100) NULL,
	[NgayCap] [date] NULL,
	[NgayHetHan] [date] NULL,
	[TepMinhChung] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaChungChi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ChuongTrinh]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ChuongTrinh](
	[MaChuongTrinh] [int] IDENTITY(1,1) NOT NULL,
	[TenChuongTrinh] [nvarchar](200) NOT NULL,
	[NhomDoiTuong] [nvarchar](200) NULL,
	[DoTuoiTu] [int] NULL,
	[DoTuoiDen] [int] NULL,
	[MucTieu] [nvarchar](1000) NULL,
	[MoTa] [nvarchar](max) NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaChuongTrinh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DangKyHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DangKyHoc](
	[MaDangKy] [int] IDENTITY(1,1) NOT NULL,
	[MaHocVien] [varchar](20) NOT NULL,
	[MaKhoaHoc] [int] NOT NULL,
	[MaLopHoc] [int] NULL,
	[MaNhanVienTuVan] [varchar](20) NOT NULL,
	[MaUuDai] [int] NULL,
	[NgayDangKy] [datetime2](7) NOT NULL,
	[LichHocMongMuon] [nvarchar](500) NULL,
	[HocPhiGoc] [decimal](18, 2) NOT NULL,
	[SoTienGiam] [decimal](18, 2) NOT NULL,
	[HocPhiSauGiam]  AS ([HocPhiGoc]-[SoTienGiam]) PERSISTED,
	[NgayXepLop] [datetime2](7) NULL,
	[TrangThaiDangKy] [nvarchar](50) NOT NULL,
	[GhiChu] [nvarchar](500) NULL,
	[MaLopDuKien] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[MaDangKy] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DichVu]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DichVu](
	[MaDichVu] [int] IDENTITY(1,1) NOT NULL,
	[TenDichVu] [nvarchar](200) NOT NULL,
	[MoTa] [nvarchar](1000) NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaDichVu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DiemDanh]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DiemDanh](
	[MaDiemDanh] [int] IDENTITY(1,1) NOT NULL,
	[MaCaHoc] [int] NOT NULL,
	[MaHocVien] [varchar](20) NOT NULL,
	[TrangThaiDiemDanh] [nvarchar](50) NOT NULL,
	[ThoiGianDiemDanh] [datetime2](7) NOT NULL,
	[MaTaiKhoanThucHien] [int] NOT NULL,
	[GhiChu] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaDiemDanh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DiemSo]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DiemSo](
	[MaDiemSo] [int] IDENTITY(1,1) NOT NULL,
	[MaDangKy] [int] NOT NULL,
	[MaLoaiDiem] [int] NOT NULL,
	[MaGiaoVien] [varchar](20) NOT NULL,
	[Diem] [decimal](6, 2) NOT NULL,
	[NhanXet] [nvarchar](1000) NULL,
	[TrangThaiKetQua] [nvarchar](50) NULL,
	[NgayCham] [datetime2](7) NOT NULL,
	[NgayCapNhat] [datetime2](7) NULL,
	[LanKiemTra] [int] NOT NULL,
	[MaCaHoc] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[MaDiemSo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[GiaoVien]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[GiaoVien](
	[MaGiaoVien] [varchar](20) NOT NULL,
	[HoTen] [nvarchar](150) NOT NULL,
	[NgaySinh] [date] NULL,
	[GioiTinh] [nvarchar](20) NULL,
	[SoDienThoai] [varchar](20) NULL,
	[Email] [varchar](255) NULL,
	[DiaChi] [nvarchar](500) NULL,
	[LoaiGiaoVien] [nvarchar](50) NOT NULL,
	[ChuyenMon] [nvarchar](500) NULL,
	[SoNamKinhNghiem] [int] NULL,
	[NgayVaoLam] [date] NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
	[GhiChuBangCap] [nvarchar](1000) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaGiaoVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[HocPhi]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[HocPhi](
	[MaHocPhi] [int] IDENTITY(1,1) NOT NULL,
	[MaDangKy] [int] NOT NULL,
	[SoTienGoc] [decimal](18, 2) NOT NULL,
	[SoTienGiam] [decimal](18, 2) NOT NULL,
	[SoTienPhaiDong]  AS ([SoTienGoc]-[SoTienGiam]) PERSISTED,
	[SoTienDaDong] [decimal](18, 2) NOT NULL,
	[SoTienConThieu]  AS (([SoTienGoc]-[SoTienGiam])-[SoTienDaDong]) PERSISTED,
	[HanThanhToan] [date] NULL,
	[TrangThaiHocPhi] [nvarchar](50) NOT NULL,
	[NgayTao] [datetime2](7) NOT NULL,
	[DaAn] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaHocPhi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[HocVien]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[HocVien](
	[MaHocVien] [varchar](20) NOT NULL,
	[MaPhuHuynh] [int] NULL,
	[HoTen] [nvarchar](150) NOT NULL,
	[NgaySinh] [date] NOT NULL,
	[GioiTinh] [nvarchar](20) NULL,
	[SoDienThoai] [varchar](20) NULL,
	[Email] [varchar](255) NULL,
	[DiaChi] [nvarchar](500) NULL,
	[MoiQuanHePhuHuynh] [nvarchar](50) NULL,
	[MucTieuHocTap] [nvarchar](1000) NULL,
	[TrinhDoHienTai] [nvarchar](200) NULL,
	[TrangThaiHocTap] [nvarchar](50) NOT NULL,
	[NgayTaoHoSo] [datetime2](7) NOT NULL,
	[NgayNhapHoc] [date] NULL,
	[HoTenCha] [nvarchar](150) NULL,
	[HoTenMe] [nvarchar](150) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[KhaoSat]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KhaoSat](
	[MaKhaoSat] [int] IDENTITY(1,1) NOT NULL,
	[TenKhaoSat] [nvarchar](255) NOT NULL,
	[MoTa] [nvarchar](1000) NULL,
	[NgayBatDau] [date] NOT NULL,
	[NgayKetThuc] [date] NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaKhaoSat] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[KhoaHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KhoaHoc](
	[MaKhoaHoc] [int] IDENTITY(1,1) NOT NULL,
	[MaCapDo] [int] NOT NULL,
	[TenKhoaHoc] [nvarchar](200) NOT NULL,
	[NoiDung] [nvarchar](max) NULL,
	[SoBuoi] [int] NOT NULL,
	[TongSoGio] [decimal](6, 2) NULL,
	[HocPhiCoBan] [decimal](18, 2) NOT NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaKhoaHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[KiemTraDauVao]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[KiemTraDauVao](
	[MaKiemTra] [int] IDENTITY(1,1) NOT NULL,
	[MaHocVien] [varchar](20) NOT NULL,
	[MaCapDoDanhGia] [int] NULL,
	[NgayKiemTra] [datetime2](7) NOT NULL,
	[DiemNghe] [decimal](6, 2) NULL,
	[DiemNoi] [decimal](6, 2) NULL,
	[DiemDoc] [decimal](6, 2) NULL,
	[DiemViet] [decimal](6, 2) NULL,
	[TongDiem] [decimal](7, 2) NULL,
	[NhanXet] [nvarchar](1000) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaKiemTra] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LichHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LichHoc](
	[MaLichHoc] [int] IDENTITY(1,1) NOT NULL,
	[MaLopHoc] [int] NOT NULL,
	[MaPhongHoc] [int] NOT NULL,
	[ThuTrongTuan] [tinyint] NOT NULL,
	[GioBatDau] [time](7) NOT NULL,
	[GioKetThuc] [time](7) NOT NULL,
	[NgayApDungTu] [date] NOT NULL,
	[NgayApDungDen] [date] NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaLichHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LoaiDiem]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LoaiDiem](
	[MaLoaiDiem] [int] IDENTITY(1,1) NOT NULL,
	[MaKhoaHoc] [int] NOT NULL,
	[TenLoaiDiem] [nvarchar](150) NOT NULL,
	[TrongSo] [decimal](5, 2) NOT NULL,
	[DiemToiDa] [decimal](6, 2) NOT NULL,
	[ThuTu] [int] NOT NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaLoaiDiem] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[LopHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[LopHoc](
	[MaLopHoc] [int] IDENTITY(1,1) NOT NULL,
	[MaLop] [varchar](30) NOT NULL,
	[TenLop] [nvarchar](200) NOT NULL,
	[MaKhoaHoc] [int] NOT NULL,
	[MaNhanVienHocVu] [varchar](20) NOT NULL,
	[NgayBatDau] [date] NOT NULL,
	[NgayKetThucDuKien] [date] NOT NULL,
	[NgayKetThucThucTe] [date] NULL,
	[SiSoToiDa] [int] NOT NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
	[GioBatDau] [time](7) NULL,
	[GioKetThuc] [time](7) NULL,
	[ThuBuoi1] [tinyint] NULL,
	[ThuBuoi2] [tinyint] NULL,
PRIMARY KEY CLUSTERED 
(
	[MaLopHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[NgayLe]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[NgayLe](
	[MaNgayLe] [int] IDENTITY(1,1) NOT NULL,
	[Ngay] [date] NOT NULL,
	[TenNgayLe] [nvarchar](100) NOT NULL,
	[GhiChu] [nvarchar](200) NULL,
	[DenNgay] [date] NULL,
PRIMARY KEY CLUSTERED 
(
	[MaNgayLe] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[NhanVien]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[NhanVien](
	[MaNhanVien] [varchar](20) NOT NULL,
	[HoTen] [nvarchar](150) NOT NULL,
	[NgaySinh] [date] NULL,
	[GioiTinh] [nvarchar](20) NULL,
	[SoDienThoai] [varchar](20) NULL,
	[Email] [varchar](255) NULL,
	[DiaChi] [nvarchar](500) NULL,
	[ChucVu] [nvarchar](100) NOT NULL,
	[NgayVaoLam] [date] NULL,
	[TrangThaiLamViec] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaNhanVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[NoiDungBaiHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[NoiDungBaiHoc](
	[MaNoiDung] [int] IDENTITY(1,1) NOT NULL,
	[MaKhoaHoc] [int] NOT NULL,
	[SoBuoi] [int] NOT NULL,
	[TieuDe] [nvarchar](200) NOT NULL,
	[NoiDung] [nvarchar](1000) NULL,
	[MucTieu] [nvarchar](500) NULL,
	[LoaiBuoi] [nvarchar](30) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaNoiDung] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PhanCongGiangDay]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PhanCongGiangDay](
	[MaPhanCong] [int] IDENTITY(1,1) NOT NULL,
	[MaLopHoc] [int] NOT NULL,
	[MaGiaoVien] [varchar](20) NOT NULL,
	[VaiTroPhanCong] [nvarchar](50) NOT NULL,
	[NgayBatDau] [date] NOT NULL,
	[NgayKetThuc] [date] NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
	[GhiChu] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaPhanCong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PhanHoiDichVu]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PhanHoiDichVu](
	[MaPhanHoiDichVu] [int] IDENTITY(1,1) NOT NULL,
	[MaDichVu] [int] NOT NULL,
	[MaHocVien] [varchar](20) NOT NULL,
	[DiemDanhGia] [int] NOT NULL,
	[NoiDungPhanHoi] [nvarchar](2000) NULL,
	[ThoiGianPhanHoi] [datetime2](7) NOT NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaPhanHoiDichVu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PhanHoiKhaoSat]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PhanHoiKhaoSat](
	[MaPhanHoiKhaoSat] [int] IDENTITY(1,1) NOT NULL,
	[MaKhaoSat] [int] NOT NULL,
	[MaHocVien] [varchar](20) NOT NULL,
	[ThoiGianGui] [datetime2](7) NOT NULL,
	[DiemDanhGiaChung] [decimal](5, 2) NULL,
	[GhiChu] [nvarchar](1000) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaPhanHoiKhaoSat] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PhongHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PhongHoc](
	[MaPhongHoc] [int] IDENTITY(1,1) NOT NULL,
	[MaPhong] [varchar](30) NOT NULL,
	[TenPhong] [nvarchar](100) NOT NULL,
	[ViTri] [nvarchar](255) NULL,
	[SucChua] [int] NOT NULL,
	[ThietBi] [nvarchar](1000) NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaPhongHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PhuHuynh]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PhuHuynh](
	[MaPhuHuynh] [int] IDENTITY(1,1) NOT NULL,
	[HoTen] [nvarchar](150) NOT NULL,
	[SoDienThoai] [varchar](20) NULL,
	[Email] [varchar](255) NULL,
	[DiaChi] [nvarchar](500) NULL,
	[NgheNghiep] [nvarchar](200) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaPhuHuynh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TaiKhoan]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TaiKhoan](
	[MaTaiKhoan] [int] IDENTITY(1,1) NOT NULL,
	[MaVaiTro] [int] NOT NULL,
	[TenDangNhap] [varchar](20) NOT NULL,
	[MatKhauHash] [nvarchar](500) NOT NULL,
	[Email] [varchar](255) NOT NULL,
	[TrangThaiTaiKhoan] [nvarchar](50) NOT NULL,
	[LanDangNhapCuoi] [datetime2](7) NULL,
	[NgayTao] [datetime2](7) NOT NULL,
	[NgayCapNhat] [datetime2](7) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaTaiKhoan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ThanhToan]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ThanhToan](
	[MaThanhToan] [int] IDENTITY(1,1) NOT NULL,
	[MaHocPhi] [int] NOT NULL,
	[MaNhanVienKeToan] [varchar](20) NOT NULL,
	[SoTien] [decimal](18, 2) NOT NULL,
	[NgayThanhToan] [datetime2](7) NOT NULL,
	[PhuongThucThanhToan] [nvarchar](100) NOT NULL,
	[MaGiaoDich] [varchar](150) NULL,
	[LoaiGiaoDich] [nvarchar](50) NOT NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
	[GhiChu] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[MaThanhToan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ThongBao]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ThongBao](
	[MaThongBao] [int] IDENTITY(1,1) NOT NULL,
	[MaTaiKhoanGui] [int] NOT NULL,
	[MaTaiKhoanNhan] [int] NULL,
	[MaLopHoc] [int] NULL,
	[TieuDe] [nvarchar](255) NOT NULL,
	[NoiDung] [nvarchar](max) NOT NULL,
	[LoaiThongBao] [nvarchar](100) NULL,
	[ThoiGianGui] [datetime2](7) NOT NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaThongBao] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[UuDai]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[UuDai](
	[MaUuDai] [int] IDENTITY(1,1) NOT NULL,
	[TenUuDai] [nvarchar](200) NOT NULL,
	[LoaiGiamGia] [nvarchar](50) NOT NULL,
	[GiaTriGiam] [decimal](18, 2) NOT NULL,
	[SoKhoaHocToiThieu] [int] NOT NULL,
	[NgayBatDau] [date] NOT NULL,
	[NgayKetThuc] [date] NOT NULL,
	[Poster] [nvarchar](500) NULL,
	[MoTa] [nvarchar](1000) NULL,
	[TrangThai] [nvarchar](50) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaUuDai] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[VaiTro]    Script Date: 12/3/2026 10:34:34 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[VaiTro](
	[MaVaiTro] [int] IDENTITY(1,1) NOT NULL,
	[TenVaiTro] [nvarchar](100) NOT NULL,
	[MoTa] [nvarchar](500) NULL,
	[TrangThai] [bit] NOT NULL,
	[NgayTao] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MaVaiTro] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[BienNhan] ON 

INSERT [dbo].[BienNhan] ([MaBienNhan], [MaThanhToan], [MaNhanVienLap], [SoBienNhan], [NgayLap], [SoTienXacNhan], [NoiDung], [TrangThai]) VALUES (1, 1, N'ADMIN001', N'BN20261203001', CAST(N'2026-12-03T21:25:59.3610988' AS DateTime2), CAST(5400000.00 AS Decimal(18, 2)), N'Thu học phí', N'Đã phát hành')
INSERT [dbo].[BienNhan] ([MaBienNhan], [MaThanhToan], [MaNhanVienLap], [SoBienNhan], [NgayLap], [SoTienXacNhan], [NoiDung], [TrangThai]) VALUES (2, 2, N'ADMIN001', N'BN20261203002', CAST(N'2026-12-03T21:26:03.7630103' AS DateTime2), CAST(5400000.00 AS Decimal(18, 2)), N'Thu học phí', N'Đã phát hành')
INSERT [dbo].[BienNhan] ([MaBienNhan], [MaThanhToan], [MaNhanVienLap], [SoBienNhan], [NgayLap], [SoTienXacNhan], [NoiDung], [TrangThai]) VALUES (3, 3, N'ADMIN001', N'BN20261203003', CAST(N'2026-12-03T21:26:07.2946618' AS DateTime2), CAST(5400000.00 AS Decimal(18, 2)), N'Thu học phí', N'Đã phát hành')
INSERT [dbo].[BienNhan] ([MaBienNhan], [MaThanhToan], [MaNhanVienLap], [SoBienNhan], [NgayLap], [SoTienXacNhan], [NoiDung], [TrangThai]) VALUES (4, 4, N'ADMIN001', N'BN20261203004', CAST(N'2026-12-03T21:26:10.5445940' AS DateTime2), CAST(8400000.00 AS Decimal(18, 2)), N'Thu học phí', N'Đã phát hành')
INSERT [dbo].[BienNhan] ([MaBienNhan], [MaThanhToan], [MaNhanVienLap], [SoBienNhan], [NgayLap], [SoTienXacNhan], [NoiDung], [TrangThai]) VALUES (5, 5, N'ADMIN001', N'BN20261203005', CAST(N'2026-12-03T21:26:13.9317833' AS DateTime2), CAST(8400000.00 AS Decimal(18, 2)), N'Thu học phí', N'Đã phát hành')
SET IDENTITY_INSERT [dbo].[BienNhan] OFF
GO
SET IDENTITY_INSERT [dbo].[CaHoc] ON 

INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (1, 1, 1, 1, N'GV004', N'TG001', CAST(N'2026-12-08' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 1 — dfasDS', N'Đã hoàn thành', NULL, N'Buổi học', 1, 321)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (2, 1, 2, 1, N'GV001', N'TG001', CAST(N'2026-12-10' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 2 — fds', N'Chưa diễn ra', NULL, N'Buổi học', 2, 322)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (3, 1, 1, 1, N'GV004', N'TG001', CAST(N'2026-12-15' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 3 — f', N'Chưa diễn ra', NULL, N'Buổi học', 3, 323)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (4, 1, 2, 1, N'GV001', N'TG001', CAST(N'2026-12-17' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 4 — sadf', N'Chưa diễn ra', NULL, N'Buổi học', 4, 324)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (5, 1, 1, 1, N'GV004', N'TG001', CAST(N'2026-12-22' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 5 — asd', N'Chưa diễn ra', NULL, N'Buổi học', 5, 325)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (6, 1, 2, 1, N'GV001', N'TG001', CAST(N'2026-12-24' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 6 — f', N'Chưa diễn ra', NULL, N'Buổi học', 6, 326)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (7, 1, 1, 1, N'GV004', N'TG001', CAST(N'2026-12-29' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 7 — asd', N'Chưa diễn ra', NULL, N'Buổi học', 7, 327)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (8, 1, 2, 1, N'GV001', N'TG001', CAST(N'2026-12-31' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 8 — f', N'Chưa diễn ra', NULL, N'Buổi học', 8, 328)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (9, 1, 1, 1, N'GV004', N'TG001', CAST(N'2027-01-05' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 9 — asd', N'Chưa diễn ra', NULL, N'Buổi học', 9, 329)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (10, 1, 2, 1, N'GV001', N'TG001', CAST(N'2026-12-03' AS Date), CAST(N'10:00:00' AS Time), CAST(N'12:00:00' AS Time), N'Buổi 10 — f', N'Đã hoàn thành', NULL, N'Kiểm tra', 10, 330)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (11, 1, 1, 1, N'GV004', N'TG001', CAST(N'2027-01-12' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 11 — asdf', N'Chưa diễn ra', NULL, N'Kiểm tra', 11, 331)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (12, 1, 2, 1, N'GV001', N'TG001', CAST(N'2027-01-14' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 12 — sad', N'Chưa diễn ra', NULL, N'Buổi học', 12, 332)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (13, 1, 1, 1, N'GV004', N'TG001', CAST(N'2027-01-19' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 13 — f', N'Chưa diễn ra', NULL, N'Buổi học', 13, 333)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (14, 1, 2, 1, N'GV001', N'TG001', CAST(N'2027-01-21' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 14 — asd', N'Chưa diễn ra', NULL, N'Buổi thi', 14, 334)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (15, 1, 1, 1, N'GV004', N'TG001', CAST(N'2027-01-26' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 15 — f', N'Chưa diễn ra', NULL, N'Buổi thi', 15, 335)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (16, 1, 2, 1, N'GV001', N'TG001', CAST(N'2027-01-28' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 16 — asd', N'Chưa diễn ra', NULL, N'Buổi thi', 16, 336)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (17, 1, 1, 1, N'GV004', N'TG001', CAST(N'2027-02-02' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 17 — f', N'Chưa diễn ra', NULL, N'Buổi học', 17, 337)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (18, 1, 2, 1, N'GV001', N'TG001', CAST(N'2027-02-04' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 18 — asdf', N'Chưa diễn ra', NULL, N'Buổi học', 18, 338)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (19, 1, 1, 1, N'GV004', N'TG001', CAST(N'2027-02-23' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 19 — asd', N'Chưa diễn ra', NULL, N'Buổi học', 19, 339)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (20, 1, 2, 1, N'GV001', N'TG001', CAST(N'2027-02-25' AS Date), CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), N'Buổi 20 — fasdfasd', N'Chưa diễn ra', NULL, N'Buổi học', 20, 340)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (21, 2, 3, 1, N'GV004', N'TG001', CAST(N'2026-12-07' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 1 — Chẩn đoán đầu vào & định hướng lộ trình', N'Chưa diễn ra', NULL, N'Buổi học', 1, 41)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (22, 2, 4, 1, N'GV001', N'TG001', CAST(N'2026-12-09' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 2 — Unit 1 — Từ vựng & phát âm', N'Chưa diễn ra', NULL, N'Buổi học', 2, 42)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (23, 2, 3, 1, N'GV004', N'TG001', CAST(N'2026-12-14' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 3 — Unit 1 — Ngữ pháp trọng tâm & Speaking Part 1', N'Chưa diễn ra', NULL, N'Buổi học', 3, 43)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (24, 2, 4, 1, N'GV001', N'TG001', CAST(N'2026-12-16' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 4 — Unit 2 — Từ vựng học thuật & Reading', N'Chưa diễn ra', NULL, N'Buổi học', 4, 44)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (25, 2, 3, 1, N'GV004', N'TG001', CAST(N'2026-12-21' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 5 — Unit 2 — Nghe & Nói: dạng bài thường gặp', N'Chưa diễn ra', NULL, N'Buổi học', 5, 45)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (26, 2, 4, 1, N'GV001', N'TG001', CAST(N'2026-12-23' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 6 — Unit 3 — Ngữ pháp & Writing Task 1', N'Chưa diễn ra', NULL, N'Buổi học', 6, 46)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (27, 2, 3, 1, N'GV004', N'TG001', CAST(N'2026-12-28' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 7 — Unit 3 — Writing Task 2: mở bài & thân bài', N'Chưa diễn ra', NULL, N'Buổi học', 7, 47)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (28, 2, 4, 1, N'GV001', N'TG001', CAST(N'2026-12-30' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 8 — Kiểm tra Reading + Writing', N'Chưa diễn ra', NULL, N'Kiểm tra', 8, 48)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (29, 2, 3, 1, N'GV004', N'TG001', CAST(N'2027-01-04' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 9 — Chữa Reading & Writing — phân tích lỗi', N'Chưa diễn ra', NULL, N'Buổi học', 9, 49)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (30, 2, 4, 1, N'GV001', N'TG001', CAST(N'2027-01-06' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 10 — Unit 4 — Reading nâng cao & từ vựng học thuật', N'Chưa diễn ra', NULL, N'Buổi học', 10, 50)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (31, 2, 3, 1, N'GV004', N'TG001', CAST(N'2027-01-11' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 11 — Unit 4 — Listening nâng cao & chiến lược bắt từ khoá', N'Chưa diễn ra', NULL, N'Buổi học', 11, 51)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (32, 2, 4, 1, N'GV001', N'TG001', CAST(N'2027-01-13' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 12 — Unit 5 — Writing Task 2: phát triển ý & liên kết', N'Chưa diễn ra', NULL, N'Buổi học', 12, 52)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (33, 2, 3, 1, N'GV004', N'TG001', CAST(N'2027-01-18' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 13 — Kiểm tra Speaking + Listening', N'Chưa diễn ra', NULL, N'Kiểm tra', 13, 53)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (34, 2, 4, 1, N'GV001', N'TG001', CAST(N'2027-01-20' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 14 — Chữa Speaking & Listening — band descriptors', N'Chưa diễn ra', NULL, N'Buổi học', 14, 54)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (35, 2, 3, 1, N'GV004', N'TG001', CAST(N'2027-01-25' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 15 — Unit 6 — Speaking Part 2 & 3 chuyên sâu', N'Chưa diễn ra', NULL, N'Buổi học', 15, 55)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (36, 2, 4, 1, N'GV001', N'TG001', CAST(N'2027-01-27' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 16 — Unit 6 — Luyện đề tổng hợp Reading + Writing', N'Chưa diễn ra', NULL, N'Buổi học', 16, 56)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (37, 2, 3, 1, N'GV004', N'TG001', CAST(N'2027-02-01' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 17 — Ôn tập cuối kỳ — hệ thống 4 kỹ năng', N'Chưa diễn ra', NULL, N'Buổi học', 17, 57)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (38, 2, 4, 1, N'GV001', N'TG001', CAST(N'2027-02-03' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 18 — Thi cuối kỳ — Reading + Writing', N'Chưa diễn ra', NULL, N'Buổi thi', 18, 58)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (39, 2, 3, 1, N'GV004', N'TG001', CAST(N'2027-02-22' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 19 — Thi cuối kỳ — Speaking + Listening', N'Chưa diễn ra', NULL, N'Buổi thi', 19, 59)
INSERT [dbo].[CaHoc] ([MaCaHoc], [MaLopHoc], [MaLichHoc], [MaPhongHoc], [MaGiaoVienThucTe], [MaTroGiangThucTe], [NgayHoc], [GioBatDau], [GioKetThuc], [NoiDungBaiHoc], [TrangThai], [LyDoThayDoi], [LoaiBuoi], [SoBuoi], [MaNoiDung]) VALUES (40, 2, 4, 1, N'GV001', N'TG001', CAST(N'2027-02-24' AS Date), CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), N'Buổi 20 — Tổng kết & định hướng lộ trình tiếp theo', N'Chưa diễn ra', NULL, N'Buổi học', 20, 60)
SET IDENTITY_INSERT [dbo].[CaHoc] OFF
GO
SET IDENTITY_INSERT [dbo].[CapDo] ON 

INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (1, 1, N'IELTS-F', N'IELTS Foundation', 1, N'IELTS khoảng 4.0 - 5.0', N'Mục tiêu IELTS 5.5 - 6.0', 12, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (2, 1, N'IELTS-I', N'IELTS Intermediate', 2, N'IELTS từ 5.5', N'Mục tiêu IELTS 6.0 - 6.5', 12, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (3, 1, N'IELTS-A', N'IELTS Advanced', 3, N'IELTS từ 6.0', N'Mục tiêu IELTS 7.0+', 14, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (4, 2, N'COMM-B', N'Giao tiếp căn bản', 1, N'Không yêu cầu', N'Giao tiếp được trong các tình huống thường ngày', 10, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (5, 2, N'COMM-I', N'Giao tiếp trung cấp', 2, N'Có kiến thức tiếng Anh cơ bản', N'Giao tiếp tự tin trong học tập và công việc', 10, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (6, 3, N'TEEN-1', N'Teen Starter', 1, N'Kiến thức tiếng Anh THCS cơ bản', N'Củng cố từ vựng và ngữ pháp nền tảng', 12, N'Ngừng hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (7, 4, N'PRE-1', N'Preschool 1', 1, N'Trẻ 4 – 5 tuổi, không yêu cầu kiểm tra trình độ', N'Nhận biết 26 âm phonics, 150 – 200 từ theo chủ đề', 10, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (8, 4, N'PRE-2', N'Preschool 2', 2, N'Trẻ 5 – 6 tuổi hoặc hoàn thành Preschool 1', N'300 – 400 từ, câu mẫu 4 – 5 từ, sẵn sàng vào lớp 1', 12, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (9, 5, N'PRI-S', N'Primary Starters', 1, N'6 – 8 tuổi hoặc kết quả kiểm tra xếp lớp', N'Đạt chuẩn Cambridge Starters (Pre-A1)', 15, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (10, 5, N'PRI-M', N'Primary Movers', 2, N'Hoàn thành Starters hoặc kiểm tra xếp lớp', N'Đạt chuẩn Cambridge Movers (A1)', 16, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (11, 5, N'PRI-F', N'Primary Flyers', 3, N'Hoàn thành Movers hoặc kiểm tra xếp lớp', N'Đạt chuẩn Cambridge Flyers (A2)', 17, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (12, 3, N'TEEN-2', N'Teen Elementary', 2, N'Lớp 7 – 8 hoặc hoàn thành Teen Starter', N'Điểm trung bình môn Tiếng Anh trên lớp từ 8.0', 13, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (13, 3, N'TEEN-3', N'Teen Intermediate', 3, N'Lớp 8 – 9 hoặc hoàn thành Teen Elementary', N'Nền tảng vững để thi vào lớp 10', 14, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (14, 2, N'COMM-N', N'Giao tiếp nâng cao', 3, N'Trình độ B1 trở lên', N'B2 — thuyết trình và tranh luận', 14, N'Hoạt động')
INSERT [dbo].[CapDo] ([MaCapDo], [MaChuongTrinh], [KyHieuCapDo], [TenCapDo], [ThuTu], [DieuKienDauVao], [KetQuaDauRa], [ThoiLuongDuKienTuan], [TrangThai]) VALUES (17, 8, N'GT-A', N'giao tiep can bann', 1, N'khong yeu cau', N'giao tiep duoc can ban', NULL, N'Hoạt động')
SET IDENTITY_INSERT [dbo].[CapDo] OFF
GO
SET IDENTITY_INSERT [dbo].[ChuongTrinh] ON 

INSERT [dbo].[ChuongTrinh] ([MaChuongTrinh], [TenChuongTrinh], [NhomDoiTuong], [DoTuoiTu], [DoTuoiDen], [MucTieu], [MoTa], [TrangThai]) VALUES (1, N'IELTS', N'Học sinh, sinh viên và người đi làm', 15, NULL, N'Phát triển toàn diện 4 kỹ năng IELTS', N'Chương trình luyện thi IELTS từ nền tảng đến nâng cao', N'Hoạt động')
INSERT [dbo].[ChuongTrinh] ([MaChuongTrinh], [TenChuongTrinh], [NhomDoiTuong], [DoTuoiTu], [DoTuoiDen], [MucTieu], [MoTa], [TrangThai]) VALUES (2, N'Tiếng Anh Giao tiếp', N'Sinh viên và người đi làm', 16, NULL, N'Cải thiện phản xạ giao tiếp và phát âm', N'Chương trình tập trung vào giao tiếp thực tế', N'Hoạt động')
INSERT [dbo].[ChuongTrinh] ([MaChuongTrinh], [TenChuongTrinh], [NhomDoiTuong], [DoTuoiTu], [DoTuoiDen], [MucTieu], [MoTa], [TrangThai]) VALUES (3, N'Tiếng Anh THCS', N'Học sinh THCS (lớp 6 – 9)', 11, 15, N'Bám chương trình phổ thông, nâng điểm môn Tiếng Anh', N'Chương trình tiếng Anh dành cho học sinh THCS', N'Hoạt động')
INSERT [dbo].[ChuongTrinh] ([MaChuongTrinh], [TenChuongTrinh], [NhomDoiTuong], [DoTuoiTu], [DoTuoiDen], [MucTieu], [MoTa], [TrangThai]) VALUES (4, N'Tiếng Anh Mầm non', N'Trẻ mẫu giáo', 4, 6, N'Làm quen tiếng Anh, phonics và phản xạ nghe – nói', N'Chương trình tiếng Anh mầm non: lớp nhỏ, luôn có giáo viên chính và trợ giảng', N'Hoạt động')
INSERT [dbo].[ChuongTrinh] ([MaChuongTrinh], [TenChuongTrinh], [NhomDoiTuong], [DoTuoiTu], [DoTuoiDen], [MucTieu], [MoTa], [TrangThai]) VALUES (5, N'Tiếng Anh Tiểu học', N'Học sinh tiểu học', 6, 11, N'Nền tảng 4 kỹ năng theo khung Cambridge Young Learners', N'Chương trình tiếng Anh tiểu học: Starters – Movers – Flyers', N'Hoạt động')
INSERT [dbo].[ChuongTrinh] ([MaChuongTrinh], [TenChuongTrinh], [NhomDoiTuong], [DoTuoiTu], [DoTuoiDen], [MucTieu], [MoTa], [TrangThai]) VALUES (8, N'tieng anh cho nguoi di lamm', N'nguoi di lam', NULL, NULL, N'co the giao tiep voi nguoi ban su', N'Chuong trinh luyen tap tap trung vao giao tiep', N'Hoạt động')
SET IDENTITY_INSERT [dbo].[ChuongTrinh] OFF
GO
SET IDENTITY_INSERT [dbo].[DangKyHoc] ON 

INSERT [dbo].[DangKyHoc] ([MaDangKy], [MaHocVien], [MaKhoaHoc], [MaLopHoc], [MaNhanVienTuVan], [MaUuDai], [NgayDangKy], [LichHocMongMuon], [HocPhiGoc], [SoTienGiam], [NgayXepLop], [TrangThaiDangKy], [GhiChu], [MaLopDuKien]) VALUES (1, N'HV001', 20, 1, N'ADMIN001', NULL, CAST(N'2026-12-03T21:25:15.7591746' AS DateTime2), NULL, CAST(5400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:00.0461706' AS DateTime2), N'Đã xếp lớp', NULL, 1)
INSERT [dbo].[DangKyHoc] ([MaDangKy], [MaHocVien], [MaKhoaHoc], [MaLopHoc], [MaNhanVienTuVan], [MaUuDai], [NgayDangKy], [LichHocMongMuon], [HocPhiGoc], [SoTienGiam], [NgayXepLop], [TrangThaiDangKy], [GhiChu], [MaLopDuKien]) VALUES (2, N'HV002', 20, 1, N'ADMIN001', NULL, CAST(N'2026-12-03T21:25:23.4535870' AS DateTime2), NULL, CAST(5400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:03.8064607' AS DateTime2), N'Đã xếp lớp', NULL, 1)
INSERT [dbo].[DangKyHoc] ([MaDangKy], [MaHocVien], [MaKhoaHoc], [MaLopHoc], [MaNhanVienTuVan], [MaUuDai], [NgayDangKy], [LichHocMongMuon], [HocPhiGoc], [SoTienGiam], [NgayXepLop], [TrangThaiDangKy], [GhiChu], [MaLopDuKien]) VALUES (3, N'HV003', 20, 1, N'ADMIN001', NULL, CAST(N'2026-12-03T21:25:31.1239710' AS DateTime2), NULL, CAST(5400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:07.3257988' AS DateTime2), N'Đã xếp lớp', NULL, 1)
INSERT [dbo].[DangKyHoc] ([MaDangKy], [MaHocVien], [MaKhoaHoc], [MaLopHoc], [MaNhanVienTuVan], [MaUuDai], [NgayDangKy], [LichHocMongMuon], [HocPhiGoc], [SoTienGiam], [NgayXepLop], [TrangThaiDangKy], [GhiChu], [MaLopDuKien]) VALUES (4, N'HV002', 14, 2, N'ADMIN001', NULL, CAST(N'2026-12-03T21:25:45.7019720' AS DateTime2), NULL, CAST(8400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:10.7824593' AS DateTime2), N'Đã xếp lớp', NULL, 2)
INSERT [dbo].[DangKyHoc] ([MaDangKy], [MaHocVien], [MaKhoaHoc], [MaLopHoc], [MaNhanVienTuVan], [MaUuDai], [NgayDangKy], [LichHocMongMuon], [HocPhiGoc], [SoTienGiam], [NgayXepLop], [TrangThaiDangKy], [GhiChu], [MaLopDuKien]) VALUES (5, N'HV003', 14, 2, N'ADMIN001', NULL, CAST(N'2026-12-03T21:25:49.7898919' AS DateTime2), NULL, CAST(8400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:14.0956600' AS DateTime2), N'Đã xếp lớp', NULL, 2)
SET IDENTITY_INSERT [dbo].[DangKyHoc] OFF
GO
SET IDENTITY_INSERT [dbo].[DiemDanh] ON 

INSERT [dbo].[DiemDanh] ([MaDiemDanh], [MaCaHoc], [MaHocVien], [TrangThaiDiemDanh], [ThoiGianDiemDanh], [MaTaiKhoanThucHien], [GhiChu]) VALUES (1, 1, N'HV001', N'Vắng', CAST(N'2026-12-03T22:04:15.9425822' AS DateTime2), 36, NULL)
INSERT [dbo].[DiemDanh] ([MaDiemDanh], [MaCaHoc], [MaHocVien], [TrangThaiDiemDanh], [ThoiGianDiemDanh], [MaTaiKhoanThucHien], [GhiChu]) VALUES (2, 1, N'HV002', N'Vắng', CAST(N'2026-12-03T22:04:15.9425822' AS DateTime2), 36, NULL)
INSERT [dbo].[DiemDanh] ([MaDiemDanh], [MaCaHoc], [MaHocVien], [TrangThaiDiemDanh], [ThoiGianDiemDanh], [MaTaiKhoanThucHien], [GhiChu]) VALUES (3, 1, N'HV003', N'Vắng', CAST(N'2026-12-03T22:04:15.9425822' AS DateTime2), 36, NULL)
SET IDENTITY_INSERT [dbo].[DiemDanh] OFF
GO
SET IDENTITY_INSERT [dbo].[DiemSo] ON 

INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (1, 2, 83, N'GV001', CAST(6.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.1865729' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (2, 1, 83, N'GV001', CAST(3.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.4997638' AS DateTime2), CAST(N'2026-12-03T22:14:31.0963200' AS DateTime2), 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (3, 1, 84, N'GV001', CAST(4.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.5226887' AS DateTime2), CAST(N'2026-12-03T22:11:21.1513987' AS DateTime2), 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (4, 2, 84, N'GV001', CAST(6.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.5425104' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (5, 1, 85, N'GV001', CAST(4.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.5636795' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (6, 2, 85, N'GV001', CAST(3.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.5897402' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (7, 2, 86, N'GV001', CAST(6.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.6082737' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (8, 1, 86, N'GV001', CAST(4.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.6242565' AS DateTime2), CAST(N'2026-12-03T22:11:21.1708233' AS DateTime2), 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (9, 1, 87, N'GV001', CAST(4.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.6406811' AS DateTime2), CAST(N'2026-12-03T22:11:21.1897553' AS DateTime2), 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (10, 1, 88, N'GV001', CAST(4.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.6560221' AS DateTime2), CAST(N'2026-12-03T22:11:21.2089771' AS DateTime2), 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (11, 1, 89, N'GV001', CAST(6.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.6794532' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (12, 2, 88, N'GV001', CAST(6.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.6972141' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (13, 2, 87, N'GV001', CAST(8.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.7135440' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (14, 2, 89, N'GV001', CAST(9.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.7303368' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (15, 3, 83, N'GV001', CAST(6.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.7469505' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (16, 3, 84, N'GV001', CAST(8.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.7634037' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (17, 3, 85, N'GV001', CAST(8.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.7786763' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (18, 3, 86, N'GV001', CAST(5.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.7948571' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (19, 3, 87, N'GV001', CAST(6.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.8107501' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (20, 3, 88, N'GV001', CAST(8.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.8298557' AS DateTime2), NULL, 1, NULL)
INSERT [dbo].[DiemSo] ([MaDiemSo], [MaDangKy], [MaLoaiDiem], [MaGiaoVien], [Diem], [NhanXet], [TrangThaiKetQua], [NgayCham], [NgayCapNhat], [LanKiemTra], [MaCaHoc]) VALUES (21, 3, 89, N'GV001', CAST(9.00 AS Decimal(6, 2)), NULL, NULL, CAST(N'2026-12-03T22:01:28.8562222' AS DateTime2), NULL, 1, NULL)
SET IDENTITY_INSERT [dbo].[DiemSo] OFF
GO
INSERT [dbo].[GiaoVien] ([MaGiaoVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [LoaiGiaoVien], [ChuyenMon], [SoNamKinhNghiem], [NgayVaoLam], [TrangThai], [GhiChuBangCap]) VALUES (N'GV001', N'Giao vien a', CAST(N'2001-12-03' AS Date), N'Nam', N'0234123421', N'giaoviena@gmail.com', N'Quan binh tan , duong kinh duong vuong', N'Giáo viên', N'giao tiep', 2, CAST(N'2026-12-03' AS Date), N'Đang làm việc', N'bang dai hoc ngon ngu anh')
INSERT [dbo].[GiaoVien] ([MaGiaoVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [LoaiGiaoVien], [ChuyenMon], [SoNamKinhNghiem], [NgayVaoLam], [TrangThai], [GhiChuBangCap]) VALUES (N'GV002', N'Giao vien b', CAST(N'2001-11-28' AS Date), N'Nam', N'0325213432', N'giaovienb@gmail.com', N'Quan binh canh , duong cua can', N'Giáo viên', N'ielts', 1, CAST(N'2026-12-03' AS Date), N'Đang làm việc', N'ielts 6.5')
INSERT [dbo].[GiaoVien] ([MaGiaoVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [LoaiGiaoVien], [ChuyenMon], [SoNamKinhNghiem], [NgayVaoLam], [TrangThai], [GhiChuBangCap]) VALUES (N'GV003', N'Giao vien c', CAST(N'2001-12-05' AS Date), N'Nữ', N'0532423432', N'giaovienc@gmail.com', N'quan tan phu', N'Giáo viên', N'day cap 3', 0, CAST(N'2026-12-03' AS Date), N'Đang làm việc', N'bang ngon ngu anh')
INSERT [dbo].[GiaoVien] ([MaGiaoVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [LoaiGiaoVien], [ChuyenMon], [SoNamKinhNghiem], [NgayVaoLam], [TrangThai], [GhiChuBangCap]) VALUES (N'GV004', N'giao vien nuoc ngoai a', CAST(N'2001-12-07' AS Date), N'Nam', NULL, N'giaoviennuocngoaia@gmail.com', N'Quan binh chanh', N'Giáo viên nước ngoài', N'giao tiep', 1, CAST(N'2026-12-03' AS Date), N'Đang làm việc', NULL)
INSERT [dbo].[GiaoVien] ([MaGiaoVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [LoaiGiaoVien], [ChuyenMon], [SoNamKinhNghiem], [NgayVaoLam], [TrangThai], [GhiChuBangCap]) VALUES (N'GV005', N'giao vien nuoc ngoai b', CAST(N'2001-11-29' AS Date), N'Nam', NULL, N'giaoviennuocngoaib@gmail.com', N'quan 1', N'Giáo viên nước ngoài', N'ielts', 1, CAST(N'2026-12-03' AS Date), N'Đang làm việc', NULL)
INSERT [dbo].[GiaoVien] ([MaGiaoVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [LoaiGiaoVien], [ChuyenMon], [SoNamKinhNghiem], [NgayVaoLam], [TrangThai], [GhiChuBangCap]) VALUES (N'TG001', N'tro giang a', CAST(N'2001-12-03' AS Date), N'Nữ', N'0341252341', N'trogianga@gmail.com', N'quan 3', N'Trợ giảng', N'giao tiep', 1, CAST(N'2026-12-03' AS Date), N'Đang làm việc', NULL)
INSERT [dbo].[GiaoVien] ([MaGiaoVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [LoaiGiaoVien], [ChuyenMon], [SoNamKinhNghiem], [NgayVaoLam], [TrangThai], [GhiChuBangCap]) VALUES (N'TG002', N'tro giang b', CAST(N'2001-12-03' AS Date), N'Nữ', N'0324213532', N'trogiangb@gmail.com', N'quan 4', N'Trợ giảng', N'ielts', 0, CAST(N'2026-12-03' AS Date), N'Đang làm việc', NULL)
GO
SET IDENTITY_INSERT [dbo].[HocPhi] ON 

INSERT [dbo].[HocPhi] ([MaHocPhi], [MaDangKy], [SoTienGoc], [SoTienGiam], [SoTienDaDong], [HanThanhToan], [TrangThaiHocPhi], [NgayTao], [DaAn]) VALUES (1, 1, CAST(5400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(5400000.00 AS Decimal(18, 2)), NULL, N'Đã thanh toán', CAST(N'2026-12-03T21:25:15.5660398' AS DateTime2), 0)
INSERT [dbo].[HocPhi] ([MaHocPhi], [MaDangKy], [SoTienGoc], [SoTienGiam], [SoTienDaDong], [HanThanhToan], [TrangThaiHocPhi], [NgayTao], [DaAn]) VALUES (2, 2, CAST(5400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(5400000.00 AS Decimal(18, 2)), NULL, N'Đã thanh toán', CAST(N'2026-12-03T21:25:23.4523100' AS DateTime2), 0)
INSERT [dbo].[HocPhi] ([MaHocPhi], [MaDangKy], [SoTienGoc], [SoTienGiam], [SoTienDaDong], [HanThanhToan], [TrangThaiHocPhi], [NgayTao], [DaAn]) VALUES (3, 3, CAST(5400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(5400000.00 AS Decimal(18, 2)), NULL, N'Đã thanh toán', CAST(N'2026-12-03T21:25:31.1227913' AS DateTime2), 0)
INSERT [dbo].[HocPhi] ([MaHocPhi], [MaDangKy], [SoTienGoc], [SoTienGiam], [SoTienDaDong], [HanThanhToan], [TrangThaiHocPhi], [NgayTao], [DaAn]) VALUES (4, 4, CAST(8400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(8400000.00 AS Decimal(18, 2)), NULL, N'Đã thanh toán', CAST(N'2026-12-03T21:25:45.7002742' AS DateTime2), 0)
INSERT [dbo].[HocPhi] ([MaHocPhi], [MaDangKy], [SoTienGoc], [SoTienGiam], [SoTienDaDong], [HanThanhToan], [TrangThaiHocPhi], [NgayTao], [DaAn]) VALUES (5, 5, CAST(8400000.00 AS Decimal(18, 2)), CAST(0.00 AS Decimal(18, 2)), CAST(8400000.00 AS Decimal(18, 2)), NULL, N'Đã thanh toán', CAST(N'2026-12-03T21:25:49.7891145' AS DateTime2), 0)
SET IDENTITY_INSERT [dbo].[HocPhi] OFF
GO
INSERT [dbo].[HocVien] ([MaHocVien], [MaPhuHuynh], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [MoiQuanHePhuHuynh], [MucTieuHocTap], [TrinhDoHienTai], [TrangThaiHocTap], [NgayTaoHoSo], [NgayNhapHoc], [HoTenCha], [HoTenMe]) VALUES (N'HV001', NULL, N'hoc vien a', CAST(N'2016-12-03' AS Date), N'Nam', N'0324125234', N'hocviena@gmail.com', N'quan binh tan', NULL, NULL, NULL, N'Đang học', CAST(N'2026-12-03T21:18:28.1459618' AS DateTime2), CAST(N'2026-12-03' AS Date), N'nguyen van a', N'nguyen van b')
INSERT [dbo].[HocVien] ([MaHocVien], [MaPhuHuynh], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [MoiQuanHePhuHuynh], [MucTieuHocTap], [TrinhDoHienTai], [TrangThaiHocTap], [NgayTaoHoSo], [NgayNhapHoc], [HoTenCha], [HoTenMe]) VALUES (N'HV002', NULL, N'hoc vien b', CAST(N'2005-12-03' AS Date), NULL, N'0253423412', N'hocvienb@gmail.com', N'quan 5', NULL, NULL, NULL, N'Đang học', CAST(N'2026-12-03T21:19:10.0889985' AS DateTime2), CAST(N'2026-12-03' AS Date), N'nguyen van a', N'nguyen van b')
INSERT [dbo].[HocVien] ([MaHocVien], [MaPhuHuynh], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [MoiQuanHePhuHuynh], [MucTieuHocTap], [TrinhDoHienTai], [TrangThaiHocTap], [NgayTaoHoSo], [NgayNhapHoc], [HoTenCha], [HoTenMe]) VALUES (N'HV003', NULL, N'hoc vien c', CAST(N'2010-10-01' AS Date), N'Nam', N'0523242314', N'hocvienc@gmail.com', N'quan 5', NULL, NULL, NULL, N'Đang học', CAST(N'2026-12-03T21:19:54.1522015' AS DateTime2), CAST(N'2026-12-03' AS Date), N'nguyen van a', N'nguyen van c')
GO
SET IDENTITY_INSERT [dbo].[KhoaHoc] ON 

INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (1, 1, N'IELTS Foundation', N'Luyện 4 kỹ năng và kỹ thuật làm bài IELTS nền tảng', 20, CAST(40.00 AS Decimal(6, 2)), CAST(6000000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (2, 2, N'IELTS Intermediate', N'Nâng cao kỹ năng làm bài IELTS', 20, CAST(40.00 AS Decimal(6, 2)), CAST(7200000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (3, 4, N'English Communication Basic', N'Phát âm, phản xạ và giao tiếp cơ bản', 20, CAST(40.00 AS Decimal(6, 2)), CAST(4500000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (4, 6, N'Teen Starter', N'Từ vựng, ngữ pháp và giao tiếp cho học sinh THCS', 20, CAST(40.00 AS Decimal(6, 2)), CAST(4800000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (5, 7, N'Mầm non Preschool 1', N'Làm quen tiếng Anh qua bài hát, trò chơi và phonics', 20, CAST(40.00 AS Decimal(6, 2)), CAST(3600000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (6, 8, N'Mầm non Preschool 2', N'Củng cố phonics, mẫu câu giao tiếp và chuẩn bị vào lớp 1', 20, CAST(40.00 AS Decimal(6, 2)), CAST(3900000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (7, 9, N'Tiểu học Starters', N'Nền tảng 4 kỹ năng theo khung Cambridge Starters', 20, CAST(40.00 AS Decimal(6, 2)), CAST(4200000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (8, 10, N'Tiểu học Movers', N'Luyện nghe – nói – đọc – viết theo khung Cambridge Movers', 20, CAST(40.00 AS Decimal(6, 2)), CAST(4600000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (9, 11, N'Tiểu học Flyers', N'Hoàn thiện A2, sẵn sàng vào lớp 6', 20, CAST(40.00 AS Decimal(6, 2)), CAST(5000000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (10, 12, N'Teen Elementary', N'Củng cố ngữ pháp, bám chương trình phổ thông lớp 7 – 8', 20, CAST(40.00 AS Decimal(6, 2)), CAST(5200000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (11, 13, N'Teen Intermediate', N'Luyện 4 kỹ năng và nền tảng thi vào lớp 10', 20, CAST(40.00 AS Decimal(6, 2)), CAST(5600000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (12, 5, N'English Communication Intermediate', N'Phản xạ giao tiếp trong công việc, trình độ B1', 20, CAST(40.00 AS Decimal(6, 2)), CAST(5400000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (13, 14, N'English Communication Advanced', N'Thuyết trình, tranh luận và làm việc nhóm bằng tiếng Anh', 20, CAST(40.00 AS Decimal(6, 2)), CAST(6200000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (14, 3, N'IELTS Advanced', N'Chuyên sâu 4 kỹ năng, mục tiêu band 7.0+', 20, CAST(40.00 AS Decimal(6, 2)), CAST(8400000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
INSERT [dbo].[KhoaHoc] ([MaKhoaHoc], [MaCapDo], [TenKhoaHoc], [NoiDung], [SoBuoi], [TongSoGio], [HocPhiCoBan], [TrangThai]) VALUES (20, 17, N'communication basicc', NULL, 20, CAST(40.00 AS Decimal(6, 2)), CAST(5400000.00 AS Decimal(18, 2)), N'Đang tuyển sinh')
SET IDENTITY_INSERT [dbo].[KhoaHoc] OFF
GO
SET IDENTITY_INSERT [dbo].[LichHoc] ON 

INSERT [dbo].[LichHoc] ([MaLichHoc], [MaLopHoc], [MaPhongHoc], [ThuTrongTuan], [GioBatDau], [GioKetThuc], [NgayApDungTu], [NgayApDungDen], [TrangThai]) VALUES (1, 1, 1, 2, CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), CAST(N'2026-12-03' AS Date), CAST(N'2027-02-11' AS Date), N'Hoạt động')
INSERT [dbo].[LichHoc] ([MaLichHoc], [MaLopHoc], [MaPhongHoc], [ThuTrongTuan], [GioBatDau], [GioKetThuc], [NgayApDungTu], [NgayApDungDen], [TrangThai]) VALUES (2, 1, 1, 4, CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), CAST(N'2026-12-03' AS Date), NULL, N'Hoạt động')
INSERT [dbo].[LichHoc] ([MaLichHoc], [MaLopHoc], [MaPhongHoc], [ThuTrongTuan], [GioBatDau], [GioKetThuc], [NgayApDungTu], [NgayApDungDen], [TrangThai]) VALUES (3, 2, 1, 1, CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), CAST(N'2026-12-03' AS Date), CAST(N'2027-02-10' AS Date), N'Hoạt động')
INSERT [dbo].[LichHoc] ([MaLichHoc], [MaLopHoc], [MaPhongHoc], [ThuTrongTuan], [GioBatDau], [GioKetThuc], [NgayApDungTu], [NgayApDungDen], [TrangThai]) VALUES (4, 2, 1, 3, CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), CAST(N'2026-12-03' AS Date), NULL, N'Hoạt động')
SET IDENTITY_INSERT [dbo].[LichHoc] OFF
GO
SET IDENTITY_INSERT [dbo].[LoaiDiem] ON 

INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (1, 1, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (2, 1, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (3, 1, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (5, 3, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (6, 3, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (7, 4, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (8, 4, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (9, 4, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (10, 5, N'Nghe', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (11, 5, N'Nói', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (12, 5, N'Thái độ', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (13, 5, N'Tham gia', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (14, 6, N'Nghe', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (15, 6, N'Nói', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (16, 6, N'Thái độ', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (17, 6, N'Tham gia', CAST(25.00 AS Decimal(5, 2)), CAST(5.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (18, 2, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (19, 2, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (20, 2, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (21, 2, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (22, 7, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (23, 7, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (24, 7, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (25, 7, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (26, 8, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (27, 8, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (28, 8, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (29, 8, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (30, 9, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (31, 9, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (32, 9, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (33, 9, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (34, 10, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (35, 10, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (36, 10, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (37, 10, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (38, 11, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (39, 11, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (40, 11, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (41, 11, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (42, 12, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (43, 12, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (44, 12, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (45, 12, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (46, 13, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (47, 13, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (48, 13, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (49, 13, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (50, 14, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (51, 14, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (52, 14, N'Giữa kỳ 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (53, 14, N'Cuối kỳ 1', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (55, 14, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (56, 14, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (57, 1, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (58, 1, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (59, 1, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (60, 2, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (61, 2, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (62, 3, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (63, 3, N'Bài tập', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (64, 3, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (65, 3, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (66, 4, N'Chuyên cần', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (67, 4, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (68, 4, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (69, 7, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (70, 7, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (71, 8, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (72, 8, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (73, 9, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (74, 9, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (75, 10, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (76, 10, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (77, 11, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (78, 11, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (79, 12, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (80, 12, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (81, 13, N'Giữa kỳ 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (82, 13, N'Cuối kỳ 2', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (83, 20, N'kiem tra 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 1, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (84, 20, N'kiem tra 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 2, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (85, 20, N'thi 1', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 3, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (86, 20, N'thi 2', CAST(15.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 4, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (87, 20, N'bai tap', CAST(20.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 5, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (88, 20, N'chuyen can', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 6, N'Hoạt động')
INSERT [dbo].[LoaiDiem] ([MaLoaiDiem], [MaKhoaHoc], [TenLoaiDiem], [TrongSo], [DiemToiDa], [ThuTu], [TrangThai]) VALUES (89, 20, N'thi 3', CAST(10.00 AS Decimal(5, 2)), CAST(10.00 AS Decimal(6, 2)), 7, N'Hoạt động')
SET IDENTITY_INSERT [dbo].[LoaiDiem] OFF
GO
SET IDENTITY_INSERT [dbo].[LopHoc] ON 

INSERT [dbo].[LopHoc] ([MaLopHoc], [MaLop], [TenLop], [MaKhoaHoc], [MaNhanVienHocVu], [NgayBatDau], [NgayKetThucDuKien], [NgayKetThucThucTe], [SiSoToiDa], [TrangThai], [GioBatDau], [GioKetThuc], [ThuBuoi1], [ThuBuoi2]) VALUES (1, N'GT-A-01', N'giao tiep 1', 20, N'ADMIN001', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-25' AS Date), NULL, 20, N'Đang học', CAST(N'17:00:00' AS Time), CAST(N'19:00:00' AS Time), 2, 4)
INSERT [dbo].[LopHoc] ([MaLopHoc], [MaLop], [TenLop], [MaKhoaHoc], [MaNhanVienHocVu], [NgayBatDau], [NgayKetThucDuKien], [NgayKetThucThucTe], [SiSoToiDa], [TrangThai], [GioBatDau], [GioKetThuc], [ThuBuoi1], [ThuBuoi2]) VALUES (2, N'IELTS-A-01', N'ielts advance 1', 14, N'ADMIN001', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-24' AS Date), NULL, 20, N'Đang học', CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), 1, 3)
INSERT [dbo].[LopHoc] ([MaLopHoc], [MaLop], [TenLop], [MaKhoaHoc], [MaNhanVienHocVu], [NgayBatDau], [NgayKetThucDuKien], [NgayKetThucThucTe], [SiSoToiDa], [TrangThai], [GioBatDau], [GioKetThuc], [ThuBuoi1], [ThuBuoi2]) VALUES (4, N'IELTS-F-01', N'ielts foundation', 1, N'ADMIN001', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-10' AS Date), NULL, 20, N'Đang học', CAST(N'18:00:00' AS Time), CAST(N'20:00:00' AS Time), 1, 3)
SET IDENTITY_INSERT [dbo].[LopHoc] OFF
GO
SET IDENTITY_INSERT [dbo].[NgayLe] ON 

INSERT [dbo].[NgayLe] ([MaNgayLe], [Ngay], [TenNgayLe], [GhiChu], [DenNgay]) VALUES (1, CAST(N'2027-01-01' AS Date), N'Tết Dương lịch', NULL, NULL)
INSERT [dbo].[NgayLe] ([MaNgayLe], [Ngay], [TenNgayLe], [GhiChu], [DenNgay]) VALUES (2, CAST(N'2027-02-05' AS Date), N'Tết Nguyên Đán Đinh Mùi', NULL, CAST(N'2027-02-19' AS Date))
INSERT [dbo].[NgayLe] ([MaNgayLe], [Ngay], [TenNgayLe], [GhiChu], [DenNgay]) VALUES (3, CAST(N'2027-04-15' AS Date), N'Giỗ Tổ Hùng Vương', NULL, NULL)
INSERT [dbo].[NgayLe] ([MaNgayLe], [Ngay], [TenNgayLe], [GhiChu], [DenNgay]) VALUES (4, CAST(N'2027-04-30' AS Date), N'Ngày Giải phóng miền Nam – Quốc tế Lao động', NULL, CAST(N'2027-05-01' AS Date))
INSERT [dbo].[NgayLe] ([MaNgayLe], [Ngay], [TenNgayLe], [GhiChu], [DenNgay]) VALUES (5, CAST(N'2027-09-02' AS Date), N'Quốc khánh', NULL, CAST(N'2027-09-03' AS Date))
SET IDENTITY_INSERT [dbo].[NgayLe] OFF
GO
INSERT [dbo].[NhanVien] ([MaNhanVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [ChucVu], [NgayVaoLam], [TrangThaiLamViec]) VALUES (N'ADMIN001', N'Đỗ Minh Khoa', CAST(N'1990-02-12' AS Date), N'Nam', N'0901000001', N'admin@trungtam.edu.vn', N'Quận 10, TP.HCM', N'Quản trị viên', CAST(N'2023-01-10' AS Date), N'Đang làm việc')
INSERT [dbo].[NhanVien] ([MaNhanVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [ChucVu], [NgayVaoLam], [TrangThaiLamViec]) VALUES (N'ADMIN002', N'Nguyễn Hoàng Long', CAST(N'1992-07-05' AS Date), N'Nam', N'0901000005', N'admin02@trungtam.edu.vn', N'Quận 3, TP.HCM', N'Quản trị viên', CAST(N'2024-02-01' AS Date), N'Đang làm việc')
INSERT [dbo].[NhanVien] ([MaNhanVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [ChucVu], [NgayVaoLam], [TrangThaiLamViec]) VALUES (N'ADMIN003', N'Trần Thị Bích', CAST(N'1995-11-23' AS Date), N'Nữ', N'0901000006', N'admin03@trungtam.edu.vn', N'Quận 1, TP.HCM', N'Quản trị viên', CAST(N'2024-08-15' AS Date), N'Đang làm việc')
INSERT [dbo].[NhanVien] ([MaNhanVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [ChucVu], [NgayVaoLam], [TrangThaiLamViec]) VALUES (N'NVHV001', N'Nhan vien hoc vu a', CAST(N'2001-12-03' AS Date), N'Nam', N'0243214324', N'nhanvienhocvua@gmail.com', N'quan binh tan', N'Nhân viên học vụ', CAST(N'2026-12-03' AS Date), N'Đang làm việc')
INSERT [dbo].[NhanVien] ([MaNhanVien], [HoTen], [NgaySinh], [GioiTinh], [SoDienThoai], [Email], [DiaChi], [ChucVu], [NgayVaoLam], [TrangThaiLamViec]) VALUES (N'NVKT001', N'Nhan vien ke toan a', CAST(N'2001-12-03' AS Date), N'Nữ', N'0324231432', N'nhanvienketoana@gmail.com', N'quan binh chanh', N'Nhân viên kế toán', CAST(N'2026-12-03' AS Date), N'Đang làm việc')
GO
SET IDENTITY_INSERT [dbo].[NoiDungBaiHoc] ON 

INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (1, 1, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[IELTS Foundation] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (2, 1, 2, N'Unit 1 — Từ vựng & phát âm', N'[IELTS Foundation] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (3, 1, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[IELTS Foundation] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (4, 1, 4, N'Unit 2 — Từ vựng & phát âm', N'[IELTS Foundation] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (5, 1, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[IELTS Foundation] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (6, 1, 6, N'Unit 3 — Từ vựng & phát âm', N'[IELTS Foundation] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (7, 1, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[IELTS Foundation] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (8, 1, 8, N'Kiểm tra giữa kỳ 1 — Reading & Writing', N'Bài kiểm tra giữa kỳ 1 gồm 2 kỹ năng Reading và Writing.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (9, 1, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (10, 1, 10, N'Unit 4 — Nghe & nói', N'[IELTS Foundation] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (11, 1, 11, N'Unit 4 — Đọc & viết', N'[IELTS Foundation] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (12, 1, 12, N'Unit 5 — Nghe & nói', N'[IELTS Foundation] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (13, 1, 13, N'Kiểm tra giữa kỳ 2 — Speaking & Listening', N'Bài kiểm tra giữa kỳ 2 gồm 2 kỹ năng Speaking và Listening.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (14, 1, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[IELTS Foundation] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (15, 1, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[IELTS Foundation] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (16, 1, 16, N'Luyện đề & thực hành tình huống', N'[IELTS Foundation] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (17, 1, 17, N'Ôn tập cuối kỳ', N'[IELTS Foundation] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (18, 1, 18, N'Bài thi cuối kỳ 1 — Reading & Writing', N'Bài thi cuối kỳ 1 gồm 2 kỹ năng Reading và Writing.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (19, 1, 19, N'Bài thi cuối kỳ 2 — Speaking & Listening', N'Bài thi cuối kỳ 2 gồm 2 kỹ năng Speaking và Listening.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (20, 1, 20, N'Tổng kết & định hướng bước tiếp', N'[IELTS Foundation] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (21, 2, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[IELTS Intermediate] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (22, 2, 2, N'Unit 1 — Từ vựng & phát âm', N'[IELTS Intermediate] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (23, 2, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[IELTS Intermediate] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (24, 2, 4, N'Unit 2 — Từ vựng & phát âm', N'[IELTS Intermediate] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (25, 2, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[IELTS Intermediate] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (26, 2, 6, N'Unit 3 — Từ vựng & phát âm', N'[IELTS Intermediate] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (27, 2, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[IELTS Intermediate] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (28, 2, 8, N'Kiểm tra giữa kỳ 1 — Reading & Writing', N'Bài kiểm tra giữa kỳ 1 gồm 2 kỹ năng Reading và Writing.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (29, 2, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (30, 2, 10, N'Unit 4 — Nghe & nói', N'[IELTS Intermediate] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (31, 2, 11, N'Unit 4 — Đọc & viết', N'[IELTS Intermediate] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (32, 2, 12, N'Unit 5 — Nghe & nói', N'[IELTS Intermediate] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (33, 2, 13, N'Kiểm tra giữa kỳ 2 — Speaking & Listening', N'Bài kiểm tra giữa kỳ 2 gồm 2 kỹ năng Speaking và Listening.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (34, 2, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[IELTS Intermediate] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (35, 2, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[IELTS Intermediate] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (36, 2, 16, N'Luyện đề & thực hành tình huống', N'[IELTS Intermediate] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (37, 2, 17, N'Ôn tập cuối kỳ', N'[IELTS Intermediate] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (38, 2, 18, N'Bài thi cuối kỳ 1 — Reading & Writing', N'Bài thi cuối kỳ 1 gồm 2 kỹ năng Reading và Writing.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (39, 2, 19, N'Bài thi cuối kỳ 2 — Speaking & Listening', N'Bài thi cuối kỳ 2 gồm 2 kỹ năng Speaking và Listening.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (40, 2, 20, N'Tổng kết & định hướng bước tiếp', N'[IELTS Intermediate] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (41, 14, 1, N'Chẩn đoán đầu vào & định hướng lộ trình', N'Làm test nhanh 4 kỹ năng để xác định band hiện tại; phổ biến nội quy, cách tính điểm; đặt mục tiêu band cho từng học viên.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (42, 14, 2, N'Unit 1 — Từ vựng & phát âm', N'Hệ thống từ vựng chủ đề quen thuộc; trọng âm từ, âm cuối, sửa lỗi phát âm thường gặp của người Việt.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (43, 14, 3, N'Unit 1 — Ngữ pháp trọng tâm & Speaking Part 1', N'Cấu trúc câu nâng cao của Unit 1; luyện trả lời Part 1 theo 3 bước (trả lời – giải thích – ví dụ).', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (44, 14, 4, N'Unit 2 — Từ vựng học thuật & Reading', N'Mở rộng vốn từ học thuật; kỹ năng Skimming/Scanning, dạng Matching Headings và True/False/Not Given.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (45, 14, 5, N'Unit 2 — Nghe & Nói: dạng bài thường gặp', N'Listening Section 1–2 (form completion, map labelling); Speaking Part 2 – xây dựng 2 phút nói liên tục.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (46, 14, 6, N'Unit 3 — Ngữ pháp & Writing Task 1', N'Cấu trúc câu phức, mệnh đề quan hệ; phân tích và mô tả biểu đồ (line, bar, pie) theo 4 đoạn chuẩn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (47, 14, 7, N'Unit 3 — Writing Task 2: mở bài & thân bài', N'Phân tích đề, lập dàn ý 2 câu hỏi; viết mở bài (paraphrase + thesis) và 2 thân bài có ví dụ.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (48, 14, 8, N'Kiểm tra Reading + Writing', N'Bài kiểm tra 60 phút: Reading 30 phút (2 passage) + Writing Task 1 (20 phút) và Task 2 rút gọn (40 phút). Chấm theo band descriptor.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (49, 14, 9, N'Chữa Reading & Writing — phân tích lỗi', N'Trả bài, chữa từng lỗi sai phổ biến; so sánh bài làm với band 6.5/7.0; xây danh sách lỗi cá nhân cần sửa.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (50, 14, 10, N'Unit 4 — Reading nâng cao & từ vựng học thuật', N'Dạng Yes/No/Not Given, Matching Information; đọc hiểu đoạn dài, quản lý thời gian 20 phút/passage.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (51, 14, 11, N'Unit 4 — Listening nâng cao & chiến lược bắt từ khoá', N'Section 3–4 (multiple choice, note completion); dự đoán đáp án, nhận diện paraphrase, xử lý accent khó.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (52, 14, 12, N'Unit 5 — Writing Task 2: phát triển ý & liên kết', N'Kỹ thuật mở rộng ý (PEEL), từ nối, tránh lặp từ; viết kết bài; chấm chéo theo checklist.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (53, 14, 13, N'Kiểm tra Speaking + Listening', N'Bài kiểm tra 45 phút: Listening 30 phút (2 section) + Speaking 10 phút (full 3 part, ghi âm). Chấm theo 4 tiêu chí.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (54, 14, 14, N'Chữa Speaking & Listening — band descriptors', N'Nghe lại bản ghi, sửa phát âm/ngữ điệu; phân tích lỗi nghe; hướng dẫn tự đánh giá theo 4 tiêu chí Speaking.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (55, 14, 15, N'Unit 6 — Speaking Part 2 & 3 chuyên sâu', N'Chủ đề khó, câu hỏi mở rộng; kỹ thuật kéo dài câu trả lời, paraphrase, đưa ví dụ và quan điểm cá nhân.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (56, 14, 16, N'Unit 6 — Luyện đề tổng hợp Reading + Writing', N'Làm full Reading 60 phút và 1 đề Writing hoàn chỉnh dưới áp lực thời gian; chữa nhanh theo lỗi nhóm.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (57, 14, 17, N'Ôn tập cuối kỳ — hệ thống 4 kỹ năng', N'Hệ thống lại toàn bộ chiến lược làm bài, các dạng đề hay ra; tổng hợp lỗi cá nhân và checklist trước thi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (58, 14, 18, N'Thi cuối kỳ — Reading + Writing', N'Bài thi cuối kỳ: Reading 60 phút (full 3 passage) + Writing Task 1 (20 phút) và Task 2 (40 phút).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (59, 14, 19, N'Thi cuối kỳ — Speaking + Listening', N'Bài thi cuối kỳ: Listening 30 phút (full 4 section) + Speaking 11–14 phút (full 3 part, ghi âm).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (60, 14, 20, N'Tổng kết & định hướng lộ trình tiếp theo', N'Trả kết quả cuối kỳ, so sánh với mục tiêu band; nhận xét từng học viên; tư vấn lộ trình và tài liệu tự học.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (61, 3, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Giao tiếp căn bản] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (62, 3, 2, N'Unit 1 — Từ vựng & phát âm', N'[Giao tiếp căn bản] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (63, 3, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Giao tiếp căn bản] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (64, 3, 4, N'Unit 2 — Từ vựng & phát âm', N'[Giao tiếp căn bản] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (65, 3, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Giao tiếp căn bản] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (66, 3, 6, N'Unit 3 — Từ vựng & phát âm', N'[Giao tiếp căn bản] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (67, 3, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Giao tiếp căn bản] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (68, 3, 8, N'Kiểm tra giữa kỳ 1 — Listening & Speaking', N'Kiểm tra giữa kỳ 1: nghe hiểu và phản xạ nói theo tình huống.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (69, 3, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (70, 3, 10, N'Unit 4 — Nghe & nói', N'[Giao tiếp căn bản] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (71, 3, 11, N'Unit 4 — Đọc & viết', N'[Giao tiếp căn bản] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (72, 3, 12, N'Unit 5 — Nghe & nói', N'[Giao tiếp căn bản] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (73, 3, 13, N'Kiểm tra giữa kỳ 2 — Reading & Writing', N'Kiểm tra giữa kỳ 2: đọc hiểu và viết đoạn văn/email ngắn.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (74, 3, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Giao tiếp căn bản] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (75, 3, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Giao tiếp căn bản] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (76, 3, 16, N'Luyện đề & thực hành tình huống', N'[Giao tiếp căn bản] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (77, 3, 17, N'Ôn tập cuối kỳ', N'[Giao tiếp căn bản] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (78, 3, 18, N'Bài thi cuối kỳ 1 — Listening & Speaking', N'Thi cuối kỳ 1: nghe – nói tổng hợp (role-play/thuyết trình ngắn).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (79, 3, 19, N'Bài thi cuối kỳ 2 — Reading & Writing', N'Thi cuối kỳ 2: đọc hiểu và bài viết tổng hợp.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (80, 3, 20, N'Tổng kết & định hướng bước tiếp', N'[Giao tiếp căn bản] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (81, 12, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Giao tiếp trung cấp] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (82, 12, 2, N'Unit 1 — Từ vựng & phát âm', N'[Giao tiếp trung cấp] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (83, 12, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Giao tiếp trung cấp] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (84, 12, 4, N'Unit 2 — Từ vựng & phát âm', N'[Giao tiếp trung cấp] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (85, 12, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Giao tiếp trung cấp] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (86, 12, 6, N'Unit 3 — Từ vựng & phát âm', N'[Giao tiếp trung cấp] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (87, 12, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Giao tiếp trung cấp] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (88, 12, 8, N'Kiểm tra giữa kỳ 1 — Listening & Speaking', N'Kiểm tra giữa kỳ 1: nghe hiểu và phản xạ nói theo tình huống.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (89, 12, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (90, 12, 10, N'Unit 4 — Nghe & nói', N'[Giao tiếp trung cấp] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (91, 12, 11, N'Unit 4 — Đọc & viết', N'[Giao tiếp trung cấp] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (92, 12, 12, N'Unit 5 — Nghe & nói', N'[Giao tiếp trung cấp] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (93, 12, 13, N'Kiểm tra giữa kỳ 2 — Reading & Writing', N'Kiểm tra giữa kỳ 2: đọc hiểu và viết đoạn văn/email ngắn.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (94, 12, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Giao tiếp trung cấp] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (95, 12, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Giao tiếp trung cấp] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (96, 12, 16, N'Luyện đề & thực hành tình huống', N'[Giao tiếp trung cấp] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (97, 12, 17, N'Ôn tập cuối kỳ', N'[Giao tiếp trung cấp] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (98, 12, 18, N'Bài thi cuối kỳ 1 — Listening & Speaking', N'Thi cuối kỳ 1: nghe – nói tổng hợp (role-play/thuyết trình ngắn).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (99, 12, 19, N'Bài thi cuối kỳ 2 — Reading & Writing', N'Thi cuối kỳ 2: đọc hiểu và bài viết tổng hợp.', NULL, N'Buổi thi')
GO
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (100, 12, 20, N'Tổng kết & định hướng bước tiếp', N'[Giao tiếp trung cấp] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (101, 4, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Teen Starter] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (102, 4, 2, N'Unit 1 — Từ vựng & phát âm', N'[Teen Starter] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (103, 4, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Teen Starter] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (104, 4, 4, N'Unit 2 — Từ vựng & phát âm', N'[Teen Starter] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (105, 4, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Teen Starter] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (106, 4, 6, N'Unit 3 — Từ vựng & phát âm', N'[Teen Starter] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (107, 4, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Teen Starter] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (108, 4, 8, N'Kiểm tra giữa kỳ 1 — Listening & Speaking', N'Kiểm tra giữa kỳ 1: nghe hiểu và phản xạ nói theo tình huống.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (109, 4, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (110, 4, 10, N'Unit 4 — Nghe & nói', N'[Teen Starter] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (111, 4, 11, N'Unit 4 — Đọc & viết', N'[Teen Starter] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (112, 4, 12, N'Unit 5 — Nghe & nói', N'[Teen Starter] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (113, 4, 13, N'Kiểm tra giữa kỳ 2 — Reading & Writing', N'Kiểm tra giữa kỳ 2: đọc hiểu và viết đoạn văn/email ngắn.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (114, 4, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Teen Starter] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (115, 4, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Teen Starter] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (116, 4, 16, N'Luyện đề & thực hành tình huống', N'[Teen Starter] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (117, 4, 17, N'Ôn tập cuối kỳ', N'[Teen Starter] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (118, 4, 18, N'Bài thi cuối kỳ 1 — Listening & Speaking', N'Thi cuối kỳ 1: nghe – nói tổng hợp (role-play/thuyết trình ngắn).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (119, 4, 19, N'Bài thi cuối kỳ 2 — Reading & Writing', N'Thi cuối kỳ 2: đọc hiểu và bài viết tổng hợp.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (120, 4, 20, N'Tổng kết & định hướng bước tiếp', N'[Teen Starter] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (121, 5, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Preschool 1] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (122, 5, 2, N'Unit 1 — Từ vựng & phát âm', N'[Preschool 1] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (123, 5, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Preschool 1] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (124, 5, 4, N'Unit 2 — Từ vựng & phát âm', N'[Preschool 1] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (125, 5, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Preschool 1] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (126, 5, 6, N'Unit 3 — Từ vựng & phát âm', N'[Preschool 1] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (127, 5, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Preschool 1] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (128, 5, 8, N'Ôn tập giữa kỳ 1', N'[Preschool 1] Hệ thống Unit 1–3, luyện đề tổng hợp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (129, 5, 9, N'Ôn tập & đánh giá qua quan sát (giữa kỳ)', N'Trò chơi ôn tập; giáo viên quan sát và ghi nhận mức độ Nghe – Nói – Thái độ – Tham gia.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (130, 5, 10, N'Unit 4 — Nghe & nói', N'[Preschool 1] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (131, 5, 11, N'Unit 4 — Đọc & viết', N'[Preschool 1] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (132, 5, 12, N'Unit 5 — Nghe & nói', N'[Preschool 1] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (133, 5, 13, N'Unit 5 — Đọc & viết', N'[Preschool 1] Kỹ thuật đọc lướt, viết email/thư ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (134, 5, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Preschool 1] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (135, 5, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Preschool 1] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (136, 5, 16, N'Luyện đề & thực hành tình huống', N'[Preschool 1] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (137, 5, 17, N'Ôn tập cuối kỳ', N'[Preschool 1] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (138, 5, 18, N'Tổng kết & đánh giá qua quan sát (cuối kỳ)', N'Tổng kết khóa; đánh giá qua hồ sơ học tập (portfolio) và quan sát trên lớp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (139, 5, 19, N'Chữa đề & phản hồi cá nhân', N'[Preschool 1] Chữa bài kiểm tra, kế hoạch cải thiện cho từng học viên.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (140, 5, 20, N'Tổng kết & định hướng bước tiếp', N'[Preschool 1] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (141, 6, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Preschool 2] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (142, 6, 2, N'Unit 1 — Từ vựng & phát âm', N'[Preschool 2] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (143, 6, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Preschool 2] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (144, 6, 4, N'Unit 2 — Từ vựng & phát âm', N'[Preschool 2] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (145, 6, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Preschool 2] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (146, 6, 6, N'Unit 3 — Từ vựng & phát âm', N'[Preschool 2] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (147, 6, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Preschool 2] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (148, 6, 8, N'Ôn tập giữa kỳ 1', N'[Preschool 2] Hệ thống Unit 1–3, luyện đề tổng hợp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (149, 6, 9, N'Ôn tập & đánh giá qua quan sát (giữa kỳ)', N'Trò chơi ôn tập; giáo viên quan sát và ghi nhận mức độ Nghe – Nói – Thái độ – Tham gia.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (150, 6, 10, N'Unit 4 — Nghe & nói', N'[Preschool 2] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (151, 6, 11, N'Unit 4 — Đọc & viết', N'[Preschool 2] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (152, 6, 12, N'Unit 5 — Nghe & nói', N'[Preschool 2] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (153, 6, 13, N'Unit 5 — Đọc & viết', N'[Preschool 2] Kỹ thuật đọc lướt, viết email/thư ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (154, 6, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Preschool 2] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (155, 6, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Preschool 2] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (156, 6, 16, N'Luyện đề & thực hành tình huống', N'[Preschool 2] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (157, 6, 17, N'Ôn tập cuối kỳ', N'[Preschool 2] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (158, 6, 18, N'Tổng kết & đánh giá qua quan sát (cuối kỳ)', N'Tổng kết khóa; đánh giá qua hồ sơ học tập (portfolio) và quan sát trên lớp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (159, 6, 19, N'Chữa đề & phản hồi cá nhân', N'[Preschool 2] Chữa bài kiểm tra, kế hoạch cải thiện cho từng học viên.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (160, 6, 20, N'Tổng kết & định hướng bước tiếp', N'[Preschool 2] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (161, 7, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Primary Starters] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (162, 7, 2, N'Unit 1 — Từ vựng & phát âm', N'[Primary Starters] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (163, 7, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Primary Starters] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (164, 7, 4, N'Unit 2 — Từ vựng & phát âm', N'[Primary Starters] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (165, 7, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Primary Starters] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (166, 7, 6, N'Unit 3 — Từ vựng & phát âm', N'[Primary Starters] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (167, 7, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Primary Starters] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (168, 7, 8, N'Kiểm tra giữa kỳ 1 — Listening & Reading/Writing', N'Kiểm tra giữa kỳ 1 theo dạng bài Cambridge: Listening và Reading & Writing.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (169, 7, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (170, 7, 10, N'Unit 4 — Nghe & nói', N'[Primary Starters] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (171, 7, 11, N'Unit 4 — Đọc & viết', N'[Primary Starters] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (172, 7, 12, N'Unit 5 — Nghe & nói', N'[Primary Starters] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (173, 7, 13, N'Kiểm tra giữa kỳ 2 — Speaking', N'Kiểm tra giữa kỳ 2: kỹ năng Speaking theo chủ đề đã học.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (174, 7, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Primary Starters] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (175, 7, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Primary Starters] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (176, 7, 16, N'Luyện đề & thực hành tình huống', N'[Primary Starters] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (177, 7, 17, N'Ôn tập cuối kỳ', N'[Primary Starters] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (178, 7, 18, N'Bài thi cuối kỳ 1 — Listening & Reading/Writing', N'Thi cuối kỳ 1 theo dạng đề Cambridge: Listening và Reading & Writing.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (179, 7, 19, N'Bài thi cuối kỳ 2 — Speaking', N'Thi cuối kỳ 2: phỏng vấn Speaking theo chuẩn Cambridge.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (180, 7, 20, N'Tổng kết & định hướng bước tiếp', N'[Primary Starters] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (181, 8, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Primary Movers] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (182, 8, 2, N'Unit 1 — Từ vựng & phát âm', N'[Primary Movers] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (183, 8, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Primary Movers] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (184, 8, 4, N'Unit 2 — Từ vựng & phát âm', N'[Primary Movers] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (185, 8, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Primary Movers] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (186, 8, 6, N'Unit 3 — Từ vựng & phát âm', N'[Primary Movers] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (187, 8, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Primary Movers] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (188, 8, 8, N'Kiểm tra giữa kỳ 1 — Listening & Reading/Writing', N'Kiểm tra giữa kỳ 1 theo dạng bài Cambridge: Listening và Reading & Writing.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (189, 8, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (190, 8, 10, N'Unit 4 — Nghe & nói', N'[Primary Movers] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (191, 8, 11, N'Unit 4 — Đọc & viết', N'[Primary Movers] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (192, 8, 12, N'Unit 5 — Nghe & nói', N'[Primary Movers] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (193, 8, 13, N'Kiểm tra giữa kỳ 2 — Speaking', N'Kiểm tra giữa kỳ 2: kỹ năng Speaking theo chủ đề đã học.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (194, 8, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Primary Movers] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (195, 8, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Primary Movers] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (196, 8, 16, N'Luyện đề & thực hành tình huống', N'[Primary Movers] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (197, 8, 17, N'Ôn tập cuối kỳ', N'[Primary Movers] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (198, 8, 18, N'Bài thi cuối kỳ 1 — Listening & Reading/Writing', N'Thi cuối kỳ 1 theo dạng đề Cambridge: Listening và Reading & Writing.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (199, 8, 19, N'Bài thi cuối kỳ 2 — Speaking', N'Thi cuối kỳ 2: phỏng vấn Speaking theo chuẩn Cambridge.', NULL, N'Buổi thi')
GO
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (200, 8, 20, N'Tổng kết & định hướng bước tiếp', N'[Primary Movers] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (201, 9, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Primary Flyers] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (202, 9, 2, N'Unit 1 — Từ vựng & phát âm', N'[Primary Flyers] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (203, 9, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Primary Flyers] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (204, 9, 4, N'Unit 2 — Từ vựng & phát âm', N'[Primary Flyers] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (205, 9, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Primary Flyers] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (206, 9, 6, N'Unit 3 — Từ vựng & phát âm', N'[Primary Flyers] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (207, 9, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Primary Flyers] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (208, 9, 8, N'Kiểm tra giữa kỳ 1 — Listening & Reading/Writing', N'Kiểm tra giữa kỳ 1 theo dạng bài Cambridge: Listening và Reading & Writing.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (209, 9, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (210, 9, 10, N'Unit 4 — Nghe & nói', N'[Primary Flyers] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (211, 9, 11, N'Unit 4 — Đọc & viết', N'[Primary Flyers] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (212, 9, 12, N'Unit 5 — Nghe & nói', N'[Primary Flyers] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (213, 9, 13, N'Kiểm tra giữa kỳ 2 — Speaking', N'Kiểm tra giữa kỳ 2: kỹ năng Speaking theo chủ đề đã học.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (214, 9, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Primary Flyers] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (215, 9, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Primary Flyers] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (216, 9, 16, N'Luyện đề & thực hành tình huống', N'[Primary Flyers] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (217, 9, 17, N'Ôn tập cuối kỳ', N'[Primary Flyers] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (218, 9, 18, N'Bài thi cuối kỳ 1 — Listening & Reading/Writing', N'Thi cuối kỳ 1 theo dạng đề Cambridge: Listening và Reading & Writing.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (219, 9, 19, N'Bài thi cuối kỳ 2 — Speaking', N'Thi cuối kỳ 2: phỏng vấn Speaking theo chuẩn Cambridge.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (220, 9, 20, N'Tổng kết & định hướng bước tiếp', N'[Primary Flyers] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (221, 10, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Teen Elementary] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (222, 10, 2, N'Unit 1 — Từ vựng & phát âm', N'[Teen Elementary] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (223, 10, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Teen Elementary] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (224, 10, 4, N'Unit 2 — Từ vựng & phát âm', N'[Teen Elementary] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (225, 10, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Teen Elementary] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (226, 10, 6, N'Unit 3 — Từ vựng & phát âm', N'[Teen Elementary] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (227, 10, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Teen Elementary] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (228, 10, 8, N'Kiểm tra giữa kỳ 1 — Listening & Speaking', N'Kiểm tra giữa kỳ 1: nghe hiểu và phản xạ nói theo tình huống.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (229, 10, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (230, 10, 10, N'Unit 4 — Nghe & nói', N'[Teen Elementary] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (231, 10, 11, N'Unit 4 — Đọc & viết', N'[Teen Elementary] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (232, 10, 12, N'Unit 5 — Nghe & nói', N'[Teen Elementary] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (233, 10, 13, N'Kiểm tra giữa kỳ 2 — Reading & Writing', N'Kiểm tra giữa kỳ 2: đọc hiểu và viết đoạn văn/email ngắn.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (234, 10, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Teen Elementary] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (235, 10, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Teen Elementary] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (236, 10, 16, N'Luyện đề & thực hành tình huống', N'[Teen Elementary] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (237, 10, 17, N'Ôn tập cuối kỳ', N'[Teen Elementary] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (238, 10, 18, N'Bài thi cuối kỳ 1 — Listening & Speaking', N'Thi cuối kỳ 1: nghe – nói tổng hợp (role-play/thuyết trình ngắn).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (239, 10, 19, N'Bài thi cuối kỳ 2 — Reading & Writing', N'Thi cuối kỳ 2: đọc hiểu và bài viết tổng hợp.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (240, 10, 20, N'Tổng kết & định hướng bước tiếp', N'[Teen Elementary] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (241, 11, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Teen Intermediate] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (242, 11, 2, N'Unit 1 — Từ vựng & phát âm', N'[Teen Intermediate] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (243, 11, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Teen Intermediate] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (244, 11, 4, N'Unit 2 — Từ vựng & phát âm', N'[Teen Intermediate] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (245, 11, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Teen Intermediate] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (246, 11, 6, N'Unit 3 — Từ vựng & phát âm', N'[Teen Intermediate] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (247, 11, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Teen Intermediate] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (248, 11, 8, N'Kiểm tra giữa kỳ 1 — Listening & Speaking', N'Kiểm tra giữa kỳ 1: nghe hiểu và phản xạ nói theo tình huống.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (249, 11, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (250, 11, 10, N'Unit 4 — Nghe & nói', N'[Teen Intermediate] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (251, 11, 11, N'Unit 4 — Đọc & viết', N'[Teen Intermediate] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (252, 11, 12, N'Unit 5 — Nghe & nói', N'[Teen Intermediate] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (253, 11, 13, N'Kiểm tra giữa kỳ 2 — Reading & Writing', N'Kiểm tra giữa kỳ 2: đọc hiểu và viết đoạn văn/email ngắn.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (254, 11, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Teen Intermediate] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (255, 11, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Teen Intermediate] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (256, 11, 16, N'Luyện đề & thực hành tình huống', N'[Teen Intermediate] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (257, 11, 17, N'Ôn tập cuối kỳ', N'[Teen Intermediate] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (258, 11, 18, N'Bài thi cuối kỳ 1 — Listening & Speaking', N'Thi cuối kỳ 1: nghe – nói tổng hợp (role-play/thuyết trình ngắn).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (259, 11, 19, N'Bài thi cuối kỳ 2 — Reading & Writing', N'Thi cuối kỳ 2: đọc hiểu và bài viết tổng hợp.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (260, 11, 20, N'Tổng kết & định hướng bước tiếp', N'[Teen Intermediate] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (261, 13, 1, N'Giới thiệu khóa học & kiểm tra trình độ', N'[Giao tiếp nâng cao] Làm quen, phổ biến nội quy, kiểm tra đầu vào 4 kỹ năng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (262, 13, 2, N'Unit 1 — Từ vựng & phát âm', N'[Giao tiếp nâng cao] Chủ đề quen thuộc, trọng âm từ, sửa lỗi phát âm thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (263, 13, 3, N'Unit 1 — Ngữ pháp trọng tâm', N'[Giao tiếp nâng cao] Cấu trúc câu cơ bản của Unit 1, bài tập vận dụng.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (264, 13, 4, N'Unit 2 — Từ vựng & phát âm', N'[Giao tiếp nâng cao] Mở rộng vốn từ chủ đề 2, luyện nói theo cặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (265, 13, 5, N'Unit 2 — Ngữ pháp trọng tâm', N'[Giao tiếp nâng cao] Thì/cấu trúc của Unit 2, luyện tập có kiểm soát.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (266, 13, 6, N'Unit 3 — Từ vựng & phát âm', N'[Giao tiếp nâng cao] Từ vựng Unit 3, ngữ điệu trong câu hỏi.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (267, 13, 7, N'Unit 3 — Ngữ pháp trọng tâm', N'[Giao tiếp nâng cao] Cấu trúc Unit 3, bài tập viết câu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (268, 13, 8, N'Kiểm tra giữa kỳ 1 — Listening & Speaking', N'Kiểm tra giữa kỳ 1: nghe hiểu và phản xạ nói theo tình huống.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (269, 13, 9, N'Chữa bài kiểm tra giữa kỳ 1 & phản hồi cá nhân', N'Chữa bài kiểm tra giữa kỳ 1, phân tích lỗi và kế hoạch cải thiện.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (270, 13, 10, N'Unit 4 — Nghe & nói', N'[Giao tiếp nâng cao] Kỹ năng nghe hiểu và phản xạ nói theo chủ đề Unit 4.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (271, 13, 11, N'Unit 4 — Đọc & viết', N'[Giao tiếp nâng cao] Đọc hiểu đoạn văn, viết đoạn ngắn theo mẫu.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (272, 13, 12, N'Unit 5 — Nghe & nói', N'[Giao tiếp nâng cao] Hội thoại tình huống thực tế, thuyết trình ngắn.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (273, 13, 13, N'Kiểm tra giữa kỳ 2 — Reading & Writing', N'Kiểm tra giữa kỳ 2: đọc hiểu và viết đoạn văn/email ngắn.', NULL, N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (274, 13, 14, N'Unit 6 — Từ vựng & ngữ pháp', N'[Giao tiếp nâng cao] Hệ thống từ vựng và cấu trúc nâng cao của Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (275, 13, 15, N'Unit 6 — Kỹ năng tổng hợp', N'[Giao tiếp nâng cao] Bài tập tích hợp 4 kỹ năng trên nền Unit 6.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (276, 13, 16, N'Luyện đề & thực hành tình huống', N'[Giao tiếp nâng cao] Làm đề theo dạng bài, xử lý tình huống giao tiếp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (277, 13, 17, N'Ôn tập cuối kỳ', N'[Giao tiếp nâng cao] Ôn toàn bộ chương trình, chữa lỗi thường gặp.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (278, 13, 18, N'Bài thi cuối kỳ 1 — Listening & Speaking', N'Thi cuối kỳ 1: nghe – nói tổng hợp (role-play/thuyết trình ngắn).', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (279, 13, 19, N'Bài thi cuối kỳ 2 — Reading & Writing', N'Thi cuối kỳ 2: đọc hiểu và bài viết tổng hợp.', NULL, N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (280, 13, 20, N'Tổng kết & định hướng bước tiếp', N'[Giao tiếp nâng cao] Tổng kết khóa, cấp chứng nhận, tư vấn lộ trình tiếp theo.', NULL, N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (321, 20, 1, N'dfasDS', N'dsf', N'dsfasdf', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (322, 20, 2, N'fds', N'sd', N'sdfasd', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (323, 20, 3, N'f', N'f', N'sdf', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (324, 20, 4, N'sadf', N'asdf', N'sd', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (325, 20, 5, N'asd', N'as', N'f', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (326, 20, 6, N'f', N'df', N'asd', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (327, 20, 7, N'asd', N'sad', N'f', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (328, 20, 8, N'f', N'f', N'asdf', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (329, 20, 9, N'asd', N'asdf', N'sad', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (330, 20, 10, N'f', N'dafssd', N'f', N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (331, 20, 11, N'asdf', N'asdf', N'ads', N'Buổi thi')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (332, 20, 12, N'sad', N'sd', N'f', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (333, 20, 13, N'f', N'f', N'sda', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (334, 20, 14, N'asd', N'sda', N'f', N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (335, 20, 15, N'f', N'f', N'asdf', N'Kiểm tra')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (336, 20, 16, N'asd', N'sadf', N'sdfasd', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (337, 20, 17, N'f', N's', N'sdaf', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (338, 20, 18, N'asdf', N'adf', N'as', N'Buổi học')
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (339, 20, 19, N'asd', N'sda', N'df', N'Buổi học')
GO
INSERT [dbo].[NoiDungBaiHoc] ([MaNoiDung], [MaKhoaHoc], [SoBuoi], [TieuDe], [NoiDung], [MucTieu], [LoaiBuoi]) VALUES (340, 20, 20, N'fasdfasd', N'sdfsad', N'sdafsad', N'Buổi học')
SET IDENTITY_INSERT [dbo].[NoiDungBaiHoc] OFF
GO
SET IDENTITY_INSERT [dbo].[PhanCongGiangDay] ON 

INSERT [dbo].[PhanCongGiangDay] ([MaPhanCong], [MaLopHoc], [MaGiaoVien], [VaiTroPhanCong], [NgayBatDau], [NgayKetThuc], [TrangThai], [GhiChu]) VALUES (1, 1, N'GV001', N'Giáo viên chính', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-11' AS Date), N'Đang phân công', N'Giảng dạy theo đề cương chuẩn của trung tâm')
INSERT [dbo].[PhanCongGiangDay] ([MaPhanCong], [MaLopHoc], [MaGiaoVien], [VaiTroPhanCong], [NgayBatDau], [NgayKetThuc], [TrangThai], [GhiChu]) VALUES (2, 1, N'GV004', N'Giáo viên nước ngoài', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-11' AS Date), N'Đang phân công', N'Giảng dạy theo đề cương chuẩn của trung tâm')
INSERT [dbo].[PhanCongGiangDay] ([MaPhanCong], [MaLopHoc], [MaGiaoVien], [VaiTroPhanCong], [NgayBatDau], [NgayKetThuc], [TrangThai], [GhiChu]) VALUES (3, 1, N'TG001', N'Trợ giảng', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-11' AS Date), N'Đang phân công', N'Giảng dạy theo đề cương chuẩn của trung tâm')
INSERT [dbo].[PhanCongGiangDay] ([MaPhanCong], [MaLopHoc], [MaGiaoVien], [VaiTroPhanCong], [NgayBatDau], [NgayKetThuc], [TrangThai], [GhiChu]) VALUES (7, 2, N'GV001', N'Giáo viên chính', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-10' AS Date), N'Đang phân công', N'Giảng dạy theo đề cương chuẩn của trung tâm')
INSERT [dbo].[PhanCongGiangDay] ([MaPhanCong], [MaLopHoc], [MaGiaoVien], [VaiTroPhanCong], [NgayBatDau], [NgayKetThuc], [TrangThai], [GhiChu]) VALUES (8, 2, N'GV004', N'Giáo viên nước ngoài', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-10' AS Date), N'Đang phân công', N'Giảng dạy theo đề cương chuẩn của trung tâm')
INSERT [dbo].[PhanCongGiangDay] ([MaPhanCong], [MaLopHoc], [MaGiaoVien], [VaiTroPhanCong], [NgayBatDau], [NgayKetThuc], [TrangThai], [GhiChu]) VALUES (9, 2, N'TG001', N'Trợ giảng', CAST(N'2026-12-03' AS Date), CAST(N'2027-02-10' AS Date), N'Đang phân công', N'Giảng dạy theo đề cương chuẩn của trung tâm')
SET IDENTITY_INSERT [dbo].[PhanCongGiangDay] OFF
GO
SET IDENTITY_INSERT [dbo].[PhongHoc] ON 

INSERT [dbo].[PhongHoc] ([MaPhongHoc], [MaPhong], [TenPhong], [ViTri], [SucChua], [ThietBi], [TrangThai]) VALUES (1, N'P101', N'Phong 101', N'tang 1', 25, NULL, N'Hoạt động')
SET IDENTITY_INSERT [dbo].[PhongHoc] OFF
GO
SET IDENTITY_INSERT [dbo].[TaiKhoan] ON 

INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (36, 1, N'ADMIN001', N'AQAAAAIAAYagAAAAEDFKjz0KHF4r1okHrQar3gyTT+nrm1k/OSD11zz2ncYWOxc1Hs2uE6qJJJblLmXk0A==', N'admin@trungtam.edu.vn', N'Hoạt động', CAST(N'2026-12-03T22:12:58.1647552' AS DateTime2), CAST(N'2026-10-02T08:15:16.0871628' AS DateTime2), CAST(N'2026-10-25T01:24:16.7125316' AS DateTime2))
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (37, 1, N'ADMIN002', N'AQAAAAIAAYagAAAAEMJrzNOgldyBRTDbY8Xj0x6zfIB9QfKJ0iCYOvzhyAVmorVtcR+uBoGMDe9Juy1wpw==', N'admin02@trungtam.edu.vn', N'Hoạt động', NULL, CAST(N'2026-10-02T08:15:16.0871628' AS DateTime2), CAST(N'2026-10-25T01:24:16.7564026' AS DateTime2))
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (38, 1, N'ADMIN003', N'AQAAAAIAAYagAAAAEFM/lgjCQTwKHvA4+dP6avBQOPxAHP7DIBoyspGt+1kZuAQThPEdfSKl2NkmhJ0iWQ==', N'admin03@trungtam.edu.vn', N'Hoạt động', NULL, CAST(N'2026-10-02T08:15:16.0871628' AS DateTime2), CAST(N'2026-10-25T01:24:16.8059807' AS DateTime2))
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (182, 5, N'GV001', N'AQAAAAIAAYagAAAAEK+WqalqknOykWfoT+OPn/5LDfzti49sKJuakKkFiuO+molDjWsZOABkGO99FiOdcA==', N'giaoviena@gmail.com', N'Hoạt động', CAST(N'2026-12-03T22:15:02.8670061' AS DateTime2), CAST(N'2026-12-03T21:12:44.9731795' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (183, 5, N'GV002', N'AQAAAAIAAYagAAAAEHEvK8gokrmxhnwhwX6pr+w/veEmUGb66zr35eo8TJyrCMvyydCl5aS7rbTVni9a7w==', N'giaovienb@gmail.com', N'Hoạt động', NULL, CAST(N'2026-12-03T21:13:31.1860320' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (184, 5, N'GV003', N'AQAAAAIAAYagAAAAEEVbwr0dv8qeyyrW3QtwScQjgXW6GvzL7BUGamRJFSShvV9x02KBfQIAbW07WkPS/w==', N'giaovienc@gmail.com', N'Hoạt động', CAST(N'2026-12-03T22:04:56.3255655' AS DateTime2), CAST(N'2026-12-03T21:14:26.9034665' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (185, 5, N'GV004', N'AQAAAAIAAYagAAAAECgBAXdahzf2p9gxF9CjlRnPGcAi/SYSdkA48NlSxaOCoxCkvk2jnmFpYqEMdRpeSA==', N'giaoviennuocngoaia@gmail.com', N'Hoạt động', CAST(N'2026-12-03T22:14:37.8224239' AS DateTime2), CAST(N'2026-12-03T21:15:06.2232058' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (186, 5, N'GV005', N'AQAAAAIAAYagAAAAEKcrj/IyuguZhOQY2xoPMhdwcYhKOy+XGvu6qxNlagimmpXRh2se69d5NzRnRl9yjg==', N'giaoviennuocngoaib@gmail.com', N'Hoạt động', NULL, CAST(N'2026-12-03T21:15:41.9673426' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (187, 6, N'TG001', N'AQAAAAIAAYagAAAAEOqOabIENzIvuArzVnQEmx8Zaqxgr3M6H1RwmqnSuLyLnfzQ3uO0+A1jT2w5EStRkA==', N'trogianga@gmail.com', N'Hoạt động', NULL, CAST(N'2026-12-03T21:16:30.0163650' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (188, 6, N'TG002', N'AQAAAAIAAYagAAAAEPDOSiUiROV2uD9++4k6xyUN3c7FKs/mHDSxQ9j4AYSXBiDzmjy8XPM8wUXkmEGE4w==', N'trogiangb@gmail.com', N'Hoạt động', NULL, CAST(N'2026-12-03T21:16:58.2397210' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (189, 2, N'NVHV001', N'AQAAAAIAAYagAAAAEHH873umZlt6Y4qSz6LtgYQ+R0C91/c+JW/IazL7F8XvGacsMXaiVjZk97qXlrqtxg==', N'nhanvienhocvua@gmail.com', N'Hoạt động', NULL, CAST(N'2026-12-03T21:17:22.6761048' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (190, 4, N'NVKT001', N'AQAAAAIAAYagAAAAEN+Vh4wnfKUkUkb7x2sWkQVEty0xI9cRBYoFt7df2iDZhMu5Nrk+dTrwlZ7hbQWzLg==', N'nhanvienketoana@gmail.com', N'Hoạt động', NULL, CAST(N'2026-12-03T21:17:57.1301610' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (191, 7, N'HV001', N'AQAAAAIAAYagAAAAEFbEO1sRNQ3BhJFarz4EGUkxu8a/M8Ah8BPFLqD6Y53vdfzeMIBCtnjG/SwaM1qj3A==', N'hocviena@gmail.com', N'Hoạt động', CAST(N'2026-12-03T21:31:55.6525091' AS DateTime2), CAST(N'2026-12-03T21:18:28.1459618' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (192, 7, N'HV002', N'AQAAAAIAAYagAAAAEBdft5DV+6Ey3aHcm1+boo/Sgi1PmCgr77ynKD4xU7IH8RJmh4IGc8bDoezKZGosFg==', N'hocvienb@gmail.com', N'Hoạt động', CAST(N'2026-12-03T22:04:28.0999899' AS DateTime2), CAST(N'2026-12-03T21:19:10.0884177' AS DateTime2), NULL)
INSERT [dbo].[TaiKhoan] ([MaTaiKhoan], [MaVaiTro], [TenDangNhap], [MatKhauHash], [Email], [TrangThaiTaiKhoan], [LanDangNhapCuoi], [NgayTao], [NgayCapNhat]) VALUES (193, 7, N'HV003', N'AQAAAAIAAYagAAAAELYt4MYnDXkbf/m+8B0bZIq4jzNl/0UbVbxC+xaGvbhL/nkTnXKdFscMICWVIewkXg==', N'hocvienc@gmail.com', N'Hoạt động', NULL, CAST(N'2026-12-03T21:19:54.1522015' AS DateTime2), NULL)
SET IDENTITY_INSERT [dbo].[TaiKhoan] OFF
GO
SET IDENTITY_INSERT [dbo].[ThanhToan] ON 

INSERT [dbo].[ThanhToan] ([MaThanhToan], [MaHocPhi], [MaNhanVienKeToan], [SoTien], [NgayThanhToan], [PhuongThucThanhToan], [MaGiaoDich], [LoaiGiaoDich], [TrangThai], [GhiChu]) VALUES (1, 1, N'ADMIN001', CAST(5400000.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:25:59.3610988' AS DateTime2), N'Chuyển khoản (Vietcombank)', N'GD20261203212559015', N'Thu tiền', N'Thành công', N'Học viên đóng học phí kỳ học mới')
INSERT [dbo].[ThanhToan] ([MaThanhToan], [MaHocPhi], [MaNhanVienKeToan], [SoTien], [NgayThanhToan], [PhuongThucThanhToan], [MaGiaoDich], [LoaiGiaoDich], [TrangThai], [GhiChu]) VALUES (2, 2, N'ADMIN001', CAST(5400000.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:03.7630103' AS DateTime2), N'Chuyển khoản (Vietcombank)', N'GD20261203212603752', N'Thu tiền', N'Thành công', N'Học viên đóng học phí kỳ học mới')
INSERT [dbo].[ThanhToan] ([MaThanhToan], [MaHocPhi], [MaNhanVienKeToan], [SoTien], [NgayThanhToan], [PhuongThucThanhToan], [MaGiaoDich], [LoaiGiaoDich], [TrangThai], [GhiChu]) VALUES (3, 3, N'ADMIN001', CAST(5400000.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:07.2946618' AS DateTime2), N'Chuyển khoản (Vietcombank)', N'GD20261203212607286', N'Thu tiền', N'Thành công', N'Học viên đóng học phí kỳ học mới')
INSERT [dbo].[ThanhToan] ([MaThanhToan], [MaHocPhi], [MaNhanVienKeToan], [SoTien], [NgayThanhToan], [PhuongThucThanhToan], [MaGiaoDich], [LoaiGiaoDich], [TrangThai], [GhiChu]) VALUES (4, 4, N'ADMIN001', CAST(8400000.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:10.5445940' AS DateTime2), N'Chuyển khoản (Vietcombank)', N'GD20261203212610506', N'Thu tiền', N'Thành công', N'Học viên đóng học phí kỳ học mới')
INSERT [dbo].[ThanhToan] ([MaThanhToan], [MaHocPhi], [MaNhanVienKeToan], [SoTien], [NgayThanhToan], [PhuongThucThanhToan], [MaGiaoDich], [LoaiGiaoDich], [TrangThai], [GhiChu]) VALUES (5, 5, N'ADMIN001', CAST(8400000.00 AS Decimal(18, 2)), CAST(N'2026-12-03T21:26:13.9317833' AS DateTime2), N'Chuyển khoản (Vietcombank)', N'GD20261203212613709', N'Thu tiền', N'Thành công', N'Học viên đóng học phí kỳ học mới')
SET IDENTITY_INSERT [dbo].[ThanhToan] OFF
GO
SET IDENTITY_INSERT [dbo].[VaiTro] ON 

INSERT [dbo].[VaiTro] ([MaVaiTro], [TenVaiTro], [MoTa], [TrangThai], [NgayTao]) VALUES (1, N'Quản trị viên', N'Quản trị và cấu hình hệ thống', 1, CAST(N'2026-09-21T17:11:16.6136845' AS DateTime2))
INSERT [dbo].[VaiTro] ([MaVaiTro], [TenVaiTro], [MoTa], [TrangThai], [NgayTao]) VALUES (2, N'Nhân viên học vụ', N'Quản lý đào tạo, lớp học và lịch học', 1, CAST(N'2026-09-21T17:11:16.6136845' AS DateTime2))
INSERT [dbo].[VaiTro] ([MaVaiTro], [TenVaiTro], [MoTa], [TrangThai], [NgayTao]) VALUES (3, N'Nhân viên tư vấn', N'Tiếp nhận và tư vấn học viên', 1, CAST(N'2026-09-21T17:11:16.6136845' AS DateTime2))
INSERT [dbo].[VaiTro] ([MaVaiTro], [TenVaiTro], [MoTa], [TrangThai], [NgayTao]) VALUES (4, N'Nhân viên kế toán', N'Quản lý học phí và thanh toán', 1, CAST(N'2026-09-21T17:11:16.6136845' AS DateTime2))
INSERT [dbo].[VaiTro] ([MaVaiTro], [TenVaiTro], [MoTa], [TrangThai], [NgayTao]) VALUES (5, N'Giáo viên', N'Thực hiện giảng dạy và đánh giá học viên', 1, CAST(N'2026-09-21T17:11:16.6136845' AS DateTime2))
INSERT [dbo].[VaiTro] ([MaVaiTro], [TenVaiTro], [MoTa], [TrangThai], [NgayTao]) VALUES (6, N'Trợ giảng', N'Hỗ trợ giáo viên và quản lý lớp', 1, CAST(N'2026-09-21T17:11:16.6136845' AS DateTime2))
INSERT [dbo].[VaiTro] ([MaVaiTro], [TenVaiTro], [MoTa], [TrangThai], [NgayTao]) VALUES (7, N'Học viên', N'Người tham gia học tại trung tâm', 1, CAST(N'2026-09-21T17:11:16.6136845' AS DateTime2))
SET IDENTITY_INSERT [dbo].[VaiTro] OFF
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_BangCap_MaGiaoVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_BangCap_MaGiaoVien] ON [dbo].[BangCap]
(
	[MaGiaoVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__BienNhan__3F9EEC20854ADB88]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[BienNhan] ADD UNIQUE NONCLUSTERED 
(
	[SoBienNhan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ__BienNhan__D4B2584581D1C2A9]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[BienNhan] ADD UNIQUE NONCLUSTERED 
(
	[MaThanhToan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_CaHoc_LopHoc_NgayHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_CaHoc_LopHoc_NgayHoc] ON [dbo].[CaHoc]
(
	[MaLopHoc] ASC,
	[NgayHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_CaHoc_MaNoiDung]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_CaHoc_MaNoiDung] ON [dbo].[CaHoc]
(
	[MaNoiDung] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_CapDo_ChuongTrinh_Ten]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[CapDo] ADD  CONSTRAINT [UQ_CapDo_ChuongTrinh_Ten] UNIQUE NONCLUSTERED 
(
	[MaChuongTrinh] ASC,
	[TenCapDo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ_CapDo_ChuongTrinh_ThuTu]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[CapDo] ADD  CONSTRAINT [UQ_CapDo_ChuongTrinh_ThuTu] UNIQUE NONCLUSTERED 
(
	[MaChuongTrinh] ASC,
	[ThuTu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_CapDo_MaChuongTrinh]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_CapDo_MaChuongTrinh] ON [dbo].[CapDo]
(
	[MaChuongTrinh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ_CauHoiKhaoSat_ThuTu]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[CauHoiKhaoSat] ADD  CONSTRAINT [UQ_CauHoiKhaoSat_ThuTu] UNIQUE NONCLUSTERED 
(
	[MaKhaoSat] ASC,
	[ThuTu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ_CauTraLoi]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[CauTraLoiKhaoSat] ADD  CONSTRAINT [UQ_CauTraLoi] UNIQUE NONCLUSTERED 
(
	[MaPhanHoiKhaoSat] ASC,
	[MaCauHoi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_ChungChi_MaGiaoVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_ChungChi_MaGiaoVien] ON [dbo].[ChungChi]
(
	[MaGiaoVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__ChuongTr__13A7FCFAB5D28DB1]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[ChuongTrinh] ADD UNIQUE NONCLUSTERED 
(
	[TenChuongTrinh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_DangKyHoc_HocVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_DangKyHoc_HocVien] ON [dbo].[DangKyHoc]
(
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_DangKyHoc_KhoaHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_DangKyHoc_KhoaHoc] ON [dbo].[DangKyHoc]
(
	[MaKhoaHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_DangKyHoc_LopHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_DangKyHoc_LopHoc] ON [dbo].[DangKyHoc]
(
	[MaLopHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_DangKyHoc_MaLopDuKien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_DangKyHoc_MaLopDuKien] ON [dbo].[DangKyHoc]
(
	[MaLopDuKien] ASC
)
INCLUDE([MaKhoaHoc],[TrangThaiDangKy]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__DichVu__A77D0689D0905EC0]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[DichVu] ADD UNIQUE NONCLUSTERED 
(
	[TenDichVu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_DiemDanh_CaHoc_HocVien]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[DiemDanh] ADD  CONSTRAINT [UQ_DiemDanh_CaHoc_HocVien] UNIQUE NONCLUSTERED 
(
	[MaCaHoc] ASC,
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_DiemDanh_HocVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_DiemDanh_HocVien] ON [dbo].[DiemDanh]
(
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ_DiemSo]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[DiemSo] ADD  CONSTRAINT [UQ_DiemSo] UNIQUE NONCLUSTERED 
(
	[MaDangKy] ASC,
	[MaLoaiDiem] ASC,
	[LanKiemTra] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_DiemSo_DangKy]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_DiemSo_DangKy] ON [dbo].[DiemSo]
(
	[MaDangKy] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ__HocPhi__BA90F02C7C6E0D94]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[HocPhi] ADD UNIQUE NONCLUSTERED 
(
	[MaDangKy] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_HocVien_MaPhuHuynh]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_HocVien_MaPhuHuynh] ON [dbo].[HocVien]
(
	[MaPhuHuynh] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_KhoaHoc_CapDo_Ten]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[KhoaHoc] ADD  CONSTRAINT [UQ_KhoaHoc_CapDo_Ten] UNIQUE NONCLUSTERED 
(
	[MaCapDo] ASC,
	[TenKhoaHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_KhoaHoc_MaCapDo]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_KhoaHoc_MaCapDo] ON [dbo].[KhoaHoc]
(
	[MaCapDo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_KiemTraDauVao_HocVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_KiemTraDauVao_HocVien] ON [dbo].[KiemTraDauVao]
(
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_LichHoc_LopHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_LichHoc_LopHoc] ON [dbo].[LichHoc]
(
	[MaLopHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_LichHoc_PhongHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_LichHoc_PhongHoc] ON [dbo].[LichHoc]
(
	[MaPhongHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UX_LichHoc_Lop_Thu]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_LichHoc_Lop_Thu] ON [dbo].[LichHoc]
(
	[MaLopHoc] ASC,
	[ThuTrongTuan] ASC
)
WHERE ([TrangThai]<>N'Ngừng áp dụng')
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_LoaiDiem_Ten]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[LoaiDiem] ADD  CONSTRAINT [UQ_LoaiDiem_Ten] UNIQUE NONCLUSTERED 
(
	[MaKhoaHoc] ASC,
	[TenLoaiDiem] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ_LoaiDiem_ThuTu]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[LoaiDiem] ADD  CONSTRAINT [UQ_LoaiDiem_ThuTu] UNIQUE NONCLUSTERED 
(
	[MaKhoaHoc] ASC,
	[ThuTu] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__LopHoc__3B98D272944EDFA2]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[LopHoc] ADD UNIQUE NONCLUSTERED 
(
	[MaLop] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_LopHoc_KhoaHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_LopHoc_KhoaHoc] ON [dbo].[LopHoc]
(
	[MaKhoaHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ_NgayLe_Ngay]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[NgayLe] ADD  CONSTRAINT [UQ_NgayLe_Ngay] UNIQUE NONCLUSTERED 
(
	[Ngay] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UQ_NoiDungBaiHoc_KhoaHoc_SoBuoi]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[NoiDungBaiHoc] ADD  CONSTRAINT [UQ_NoiDungBaiHoc_KhoaHoc_SoBuoi] UNIQUE NONCLUSTERED 
(
	[MaKhoaHoc] ASC,
	[SoBuoi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_PhanCongGiangDay_GiaoVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_PhanCongGiangDay_GiaoVien] ON [dbo].[PhanCongGiangDay]
(
	[MaGiaoVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_PhanCongGiangDay_LopHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_PhanCongGiangDay_LopHoc] ON [dbo].[PhanCongGiangDay]
(
	[MaLopHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_PhanHoiDichVu_HocVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_PhanHoiDichVu_HocVien] ON [dbo].[PhanHoiDichVu]
(
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_PhanHoiKhaoSat]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[PhanHoiKhaoSat] ADD  CONSTRAINT [UQ_PhanHoiKhaoSat] UNIQUE NONCLUSTERED 
(
	[MaKhaoSat] ASC,
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_PhanHoiKhaoSat_HocVien]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_PhanHoiKhaoSat_HocVien] ON [dbo].[PhanHoiKhaoSat]
(
	[MaHocVien] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__PhongHoc__20BD5E5AE30140E5]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[PhongHoc] ADD UNIQUE NONCLUSTERED 
(
	[MaPhong] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__TaiKhoan__55F68FC075F61F7F]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[TaiKhoan] ADD UNIQUE NONCLUSTERED 
(
	[TenDangNhap] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__TaiKhoan__A9D10534C31FEA20]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[TaiKhoan] ADD UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_TaiKhoan_MaVaiTro]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_TaiKhoan_MaVaiTro] ON [dbo].[TaiKhoan]
(
	[MaVaiTro] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_ThanhToan_HocPhi]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_ThanhToan_HocPhi] ON [dbo].[ThanhToan]
(
	[MaHocPhi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UX_ThanhToan_MaGiaoDich]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_ThanhToan_MaGiaoDich] ON [dbo].[ThanhToan]
(
	[MaGiaoDich] ASC
)
WHERE ([MaGiaoDich] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_ThongBao_LopHoc]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_ThongBao_LopHoc] ON [dbo].[ThongBao]
(
	[MaLopHoc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_ThongBao_TaiKhoanNhan]    Script Date: 12/3/2026 10:34:34 PM ******/
CREATE NONCLUSTERED INDEX [IX_ThongBao_TaiKhoanNhan] ON [dbo].[ThongBao]
(
	[MaTaiKhoanNhan] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__VaiTro__1DA55814CF26454E]    Script Date: 12/3/2026 10:34:34 PM ******/
ALTER TABLE [dbo].[VaiTro] ADD UNIQUE NONCLUSTERED 
(
	[TenVaiTro] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dbo].[BienNhan] ADD  CONSTRAINT [DF_BienNhan_NgayLap]  DEFAULT (sysdatetime()) FOR [NgayLap]
GO
ALTER TABLE [dbo].[BienNhan] ADD  CONSTRAINT [DF_BienNhan_TrangThai]  DEFAULT (N'Đã phát hành') FOR [TrangThai]
GO
ALTER TABLE [dbo].[CaHoc] ADD  CONSTRAINT [DF_CaHoc_TrangThai]  DEFAULT (N'Chưa diễn ra') FOR [TrangThai]
GO
ALTER TABLE [dbo].[CaHoc] ADD  CONSTRAINT [DF_CaHoc_LoaiBuoi]  DEFAULT (N'Buổi học') FOR [LoaiBuoi]
GO
ALTER TABLE [dbo].[CapDo] ADD  CONSTRAINT [DF_CapDo_ThuTu]  DEFAULT ((1)) FOR [ThuTu]
GO
ALTER TABLE [dbo].[CapDo] ADD  CONSTRAINT [DF_CapDo_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[CauHoiKhaoSat] ADD  CONSTRAINT [DF_CauHoiKhaoSat_ThuTu]  DEFAULT ((1)) FOR [ThuTu]
GO
ALTER TABLE [dbo].[CauHoiKhaoSat] ADD  CONSTRAINT [DF_CauHoiKhaoSat_BatBuoc]  DEFAULT ((0)) FOR [BatBuoc]
GO
ALTER TABLE [dbo].[CauHoiKhaoSat] ADD  CONSTRAINT [DF_CauHoiKhaoSat_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[ChuongTrinh] ADD  CONSTRAINT [DF_ChuongTrinh_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[DangKyHoc] ADD  CONSTRAINT [DF_DangKyHoc_Ngay]  DEFAULT (sysdatetime()) FOR [NgayDangKy]
GO
ALTER TABLE [dbo].[DangKyHoc] ADD  CONSTRAINT [DF_DangKyHoc_SoTienGiam]  DEFAULT ((0)) FOR [SoTienGiam]
GO
ALTER TABLE [dbo].[DangKyHoc] ADD  CONSTRAINT [DF_DangKyHoc_TrangThai]  DEFAULT (N'Chờ xử lý') FOR [TrangThaiDangKy]
GO
ALTER TABLE [dbo].[DichVu] ADD  CONSTRAINT [DF_DichVu_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[DiemDanh] ADD  CONSTRAINT [DF_DiemDanh_ThoiGian]  DEFAULT (sysdatetime()) FOR [ThoiGianDiemDanh]
GO
ALTER TABLE [dbo].[DiemSo] ADD  CONSTRAINT [DF_DiemSo_NgayCham]  DEFAULT (sysdatetime()) FOR [NgayCham]
GO
ALTER TABLE [dbo].[DiemSo] ADD  CONSTRAINT [DF_DiemSo_LanKiemTra]  DEFAULT ((1)) FOR [LanKiemTra]
GO
ALTER TABLE [dbo].[GiaoVien] ADD  CONSTRAINT [DF_GiaoVien_TrangThai]  DEFAULT (N'Đang làm việc') FOR [TrangThai]
GO
ALTER TABLE [dbo].[HocPhi] ADD  CONSTRAINT [DF_HocPhi_SoTienGiam]  DEFAULT ((0)) FOR [SoTienGiam]
GO
ALTER TABLE [dbo].[HocPhi] ADD  CONSTRAINT [DF_HocPhi_SoTienDaDong]  DEFAULT ((0)) FOR [SoTienDaDong]
GO
ALTER TABLE [dbo].[HocPhi] ADD  CONSTRAINT [DF_HocPhi_TrangThai]  DEFAULT (N'Chưa thanh toán') FOR [TrangThaiHocPhi]
GO
ALTER TABLE [dbo].[HocPhi] ADD  CONSTRAINT [DF_HocPhi_NgayTao]  DEFAULT (sysdatetime()) FOR [NgayTao]
GO
ALTER TABLE [dbo].[HocPhi] ADD  CONSTRAINT [DF_HocPhi_DaAn]  DEFAULT ((0)) FOR [DaAn]
GO
ALTER TABLE [dbo].[HocVien] ADD  CONSTRAINT [DF_HocVien_TrangThai]  DEFAULT (N'Đang tư vấn') FOR [TrangThaiHocTap]
GO
ALTER TABLE [dbo].[HocVien] ADD  CONSTRAINT [DF_HocVien_NgayTaoHoSo]  DEFAULT (sysdatetime()) FOR [NgayTaoHoSo]
GO
ALTER TABLE [dbo].[KhaoSat] ADD  CONSTRAINT [DF_KhaoSat_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[KhoaHoc] ADD  CONSTRAINT [DF_KhoaHoc_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[KiemTraDauVao] ADD  CONSTRAINT [DF_KiemTraDauVao_Ngay]  DEFAULT (sysdatetime()) FOR [NgayKiemTra]
GO
ALTER TABLE [dbo].[LichHoc] ADD  CONSTRAINT [DF_LichHoc_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[LoaiDiem] ADD  CONSTRAINT [DF_LoaiDiem_ThuTu]  DEFAULT ((1)) FOR [ThuTu]
GO
ALTER TABLE [dbo].[LoaiDiem] ADD  CONSTRAINT [DF_LoaiDiem_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[LopHoc] ADD  CONSTRAINT [DF_LopHoc_TrangThai]  DEFAULT (N'Chuẩn bị mở') FOR [TrangThai]
GO
ALTER TABLE [dbo].[NhanVien] ADD  CONSTRAINT [DF_NhanVien_TrangThai]  DEFAULT (N'Đang làm việc') FOR [TrangThaiLamViec]
GO
ALTER TABLE [dbo].[NoiDungBaiHoc] ADD  CONSTRAINT [DF_NoiDungBaiHoc_LoaiBuoi]  DEFAULT (N'Buổi học') FOR [LoaiBuoi]
GO
ALTER TABLE [dbo].[PhanCongGiangDay] ADD  CONSTRAINT [DF_PhanCong_TrangThai]  DEFAULT (N'Đang phân công') FOR [TrangThai]
GO
ALTER TABLE [dbo].[PhanHoiDichVu] ADD  CONSTRAINT [DF_PhanHoiDichVu_ThoiGian]  DEFAULT (sysdatetime()) FOR [ThoiGianPhanHoi]
GO
ALTER TABLE [dbo].[PhanHoiDichVu] ADD  CONSTRAINT [DF_PhanHoiDichVu_TrangThai]  DEFAULT (N'Đã gửi') FOR [TrangThai]
GO
ALTER TABLE [dbo].[PhanHoiKhaoSat] ADD  CONSTRAINT [DF_PhanHoiKhaoSat_ThoiGian]  DEFAULT (sysdatetime()) FOR [ThoiGianGui]
GO
ALTER TABLE [dbo].[PhongHoc] ADD  CONSTRAINT [DF_PhongHoc_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[TaiKhoan] ADD  CONSTRAINT [DF_TaiKhoan_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThaiTaiKhoan]
GO
ALTER TABLE [dbo].[TaiKhoan] ADD  CONSTRAINT [DF_TaiKhoan_NgayTao]  DEFAULT (sysdatetime()) FOR [NgayTao]
GO
ALTER TABLE [dbo].[ThanhToan] ADD  CONSTRAINT [DF_ThanhToan_Ngay]  DEFAULT (sysdatetime()) FOR [NgayThanhToan]
GO
ALTER TABLE [dbo].[ThanhToan] ADD  CONSTRAINT [DF_ThanhToan_Loai]  DEFAULT (N'Thu tiền') FOR [LoaiGiaoDich]
GO
ALTER TABLE [dbo].[ThanhToan] ADD  CONSTRAINT [DF_ThanhToan_TrangThai]  DEFAULT (N'Thành công') FOR [TrangThai]
GO
ALTER TABLE [dbo].[ThongBao] ADD  CONSTRAINT [DF_ThongBao_ThoiGian]  DEFAULT (sysdatetime()) FOR [ThoiGianGui]
GO
ALTER TABLE [dbo].[ThongBao] ADD  CONSTRAINT [DF_ThongBao_TrangThai]  DEFAULT (N'Đã gửi') FOR [TrangThai]
GO
ALTER TABLE [dbo].[UuDai] ADD  CONSTRAINT [DF_UuDai_SoKhoaHoc]  DEFAULT ((1)) FOR [SoKhoaHocToiThieu]
GO
ALTER TABLE [dbo].[UuDai] ADD  CONSTRAINT [DF_UuDai_TrangThai]  DEFAULT (N'Hoạt động') FOR [TrangThai]
GO
ALTER TABLE [dbo].[VaiTro] ADD  CONSTRAINT [DF_VaiTro_TrangThai]  DEFAULT ((1)) FOR [TrangThai]
GO
ALTER TABLE [dbo].[VaiTro] ADD  CONSTRAINT [DF_VaiTro_NgayTao]  DEFAULT (sysdatetime()) FOR [NgayTao]
GO
ALTER TABLE [dbo].[BangCap]  WITH CHECK ADD  CONSTRAINT [FK_BangCap_GiaoVien] FOREIGN KEY([MaGiaoVien])
REFERENCES [dbo].[GiaoVien] ([MaGiaoVien])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[BangCap] CHECK CONSTRAINT [FK_BangCap_GiaoVien]
GO
ALTER TABLE [dbo].[BienNhan]  WITH CHECK ADD  CONSTRAINT [FK_BienNhan_NhanVien] FOREIGN KEY([MaNhanVienLap])
REFERENCES [dbo].[NhanVien] ([MaNhanVien])
GO
ALTER TABLE [dbo].[BienNhan] CHECK CONSTRAINT [FK_BienNhan_NhanVien]
GO
ALTER TABLE [dbo].[BienNhan]  WITH CHECK ADD  CONSTRAINT [FK_BienNhan_ThanhToan] FOREIGN KEY([MaThanhToan])
REFERENCES [dbo].[ThanhToan] ([MaThanhToan])
GO
ALTER TABLE [dbo].[BienNhan] CHECK CONSTRAINT [FK_BienNhan_ThanhToan]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [FK_CaHoc_GiaoVien] FOREIGN KEY([MaGiaoVienThucTe])
REFERENCES [dbo].[GiaoVien] ([MaGiaoVien])
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [FK_CaHoc_GiaoVien]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [FK_CaHoc_LichHoc] FOREIGN KEY([MaLichHoc])
REFERENCES [dbo].[LichHoc] ([MaLichHoc])
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [FK_CaHoc_LichHoc]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [FK_CaHoc_LopHoc] FOREIGN KEY([MaLopHoc])
REFERENCES [dbo].[LopHoc] ([MaLopHoc])
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [FK_CaHoc_LopHoc]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [FK_CaHoc_NoiDungBaiHoc] FOREIGN KEY([MaNoiDung])
REFERENCES [dbo].[NoiDungBaiHoc] ([MaNoiDung])
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [FK_CaHoc_NoiDungBaiHoc]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [FK_CaHoc_PhongHoc] FOREIGN KEY([MaPhongHoc])
REFERENCES [dbo].[PhongHoc] ([MaPhongHoc])
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [FK_CaHoc_PhongHoc]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [FK_CaHoc_TroGiang] FOREIGN KEY([MaTroGiangThucTe])
REFERENCES [dbo].[GiaoVien] ([MaGiaoVien])
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [FK_CaHoc_TroGiang]
GO
ALTER TABLE [dbo].[CapDo]  WITH CHECK ADD  CONSTRAINT [FK_CapDo_ChuongTrinh] FOREIGN KEY([MaChuongTrinh])
REFERENCES [dbo].[ChuongTrinh] ([MaChuongTrinh])
GO
ALTER TABLE [dbo].[CapDo] CHECK CONSTRAINT [FK_CapDo_ChuongTrinh]
GO
ALTER TABLE [dbo].[CauHoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [FK_CauHoi_KhaoSat] FOREIGN KEY([MaKhaoSat])
REFERENCES [dbo].[KhaoSat] ([MaKhaoSat])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[CauHoiKhaoSat] CHECK CONSTRAINT [FK_CauHoi_KhaoSat]
GO
ALTER TABLE [dbo].[CauTraLoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [FK_CauTraLoi_CauHoi] FOREIGN KEY([MaCauHoi])
REFERENCES [dbo].[CauHoiKhaoSat] ([MaCauHoi])
GO
ALTER TABLE [dbo].[CauTraLoiKhaoSat] CHECK CONSTRAINT [FK_CauTraLoi_CauHoi]
GO
ALTER TABLE [dbo].[CauTraLoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [FK_CauTraLoi_PhanHoi] FOREIGN KEY([MaPhanHoiKhaoSat])
REFERENCES [dbo].[PhanHoiKhaoSat] ([MaPhanHoiKhaoSat])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[CauTraLoiKhaoSat] CHECK CONSTRAINT [FK_CauTraLoi_PhanHoi]
GO
ALTER TABLE [dbo].[ChungChi]  WITH CHECK ADD  CONSTRAINT [FK_ChungChi_GiaoVien] FOREIGN KEY([MaGiaoVien])
REFERENCES [dbo].[GiaoVien] ([MaGiaoVien])
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[ChungChi] CHECK CONSTRAINT [FK_ChungChi_GiaoVien]
GO
ALTER TABLE [dbo].[DangKyHoc]  WITH CHECK ADD  CONSTRAINT [FK_DangKyHoc_HocVien] FOREIGN KEY([MaHocVien])
REFERENCES [dbo].[HocVien] ([MaHocVien])
GO
ALTER TABLE [dbo].[DangKyHoc] CHECK CONSTRAINT [FK_DangKyHoc_HocVien]
GO
ALTER TABLE [dbo].[DangKyHoc]  WITH CHECK ADD  CONSTRAINT [FK_DangKyHoc_KhoaHoc] FOREIGN KEY([MaKhoaHoc])
REFERENCES [dbo].[KhoaHoc] ([MaKhoaHoc])
GO
ALTER TABLE [dbo].[DangKyHoc] CHECK CONSTRAINT [FK_DangKyHoc_KhoaHoc]
GO
ALTER TABLE [dbo].[DangKyHoc]  WITH CHECK ADD  CONSTRAINT [FK_DangKyHoc_LopDuKien] FOREIGN KEY([MaLopDuKien])
REFERENCES [dbo].[LopHoc] ([MaLopHoc])
GO
ALTER TABLE [dbo].[DangKyHoc] CHECK CONSTRAINT [FK_DangKyHoc_LopDuKien]
GO
ALTER TABLE [dbo].[DangKyHoc]  WITH CHECK ADD  CONSTRAINT [FK_DangKyHoc_LopHoc] FOREIGN KEY([MaLopHoc])
REFERENCES [dbo].[LopHoc] ([MaLopHoc])
GO
ALTER TABLE [dbo].[DangKyHoc] CHECK CONSTRAINT [FK_DangKyHoc_LopHoc]
GO
ALTER TABLE [dbo].[DangKyHoc]  WITH CHECK ADD  CONSTRAINT [FK_DangKyHoc_NhanVien] FOREIGN KEY([MaNhanVienTuVan])
REFERENCES [dbo].[NhanVien] ([MaNhanVien])
GO
ALTER TABLE [dbo].[DangKyHoc] CHECK CONSTRAINT [FK_DangKyHoc_NhanVien]
GO
ALTER TABLE [dbo].[DangKyHoc]  WITH CHECK ADD  CONSTRAINT [FK_DangKyHoc_UuDai] FOREIGN KEY([MaUuDai])
REFERENCES [dbo].[UuDai] ([MaUuDai])
GO
ALTER TABLE [dbo].[DangKyHoc] CHECK CONSTRAINT [FK_DangKyHoc_UuDai]
GO
ALTER TABLE [dbo].[DiemDanh]  WITH CHECK ADD  CONSTRAINT [FK_DiemDanh_CaHoc] FOREIGN KEY([MaCaHoc])
REFERENCES [dbo].[CaHoc] ([MaCaHoc])
GO
ALTER TABLE [dbo].[DiemDanh] CHECK CONSTRAINT [FK_DiemDanh_CaHoc]
GO
ALTER TABLE [dbo].[DiemDanh]  WITH CHECK ADD  CONSTRAINT [FK_DiemDanh_HocVien] FOREIGN KEY([MaHocVien])
REFERENCES [dbo].[HocVien] ([MaHocVien])
GO
ALTER TABLE [dbo].[DiemDanh] CHECK CONSTRAINT [FK_DiemDanh_HocVien]
GO
ALTER TABLE [dbo].[DiemDanh]  WITH CHECK ADD  CONSTRAINT [FK_DiemDanh_TaiKhoan] FOREIGN KEY([MaTaiKhoanThucHien])
REFERENCES [dbo].[TaiKhoan] ([MaTaiKhoan])
GO
ALTER TABLE [dbo].[DiemDanh] CHECK CONSTRAINT [FK_DiemDanh_TaiKhoan]
GO
ALTER TABLE [dbo].[DiemSo]  WITH CHECK ADD  CONSTRAINT [FK_DiemSo_CaHoc] FOREIGN KEY([MaCaHoc])
REFERENCES [dbo].[CaHoc] ([MaCaHoc])
GO
ALTER TABLE [dbo].[DiemSo] CHECK CONSTRAINT [FK_DiemSo_CaHoc]
GO
ALTER TABLE [dbo].[DiemSo]  WITH CHECK ADD  CONSTRAINT [FK_DiemSo_DangKyHoc] FOREIGN KEY([MaDangKy])
REFERENCES [dbo].[DangKyHoc] ([MaDangKy])
GO
ALTER TABLE [dbo].[DiemSo] CHECK CONSTRAINT [FK_DiemSo_DangKyHoc]
GO
ALTER TABLE [dbo].[DiemSo]  WITH CHECK ADD  CONSTRAINT [FK_DiemSo_GiaoVien] FOREIGN KEY([MaGiaoVien])
REFERENCES [dbo].[GiaoVien] ([MaGiaoVien])
GO
ALTER TABLE [dbo].[DiemSo] CHECK CONSTRAINT [FK_DiemSo_GiaoVien]
GO
ALTER TABLE [dbo].[DiemSo]  WITH CHECK ADD  CONSTRAINT [FK_DiemSo_LoaiDiem] FOREIGN KEY([MaLoaiDiem])
REFERENCES [dbo].[LoaiDiem] ([MaLoaiDiem])
GO
ALTER TABLE [dbo].[DiemSo] CHECK CONSTRAINT [FK_DiemSo_LoaiDiem]
GO
ALTER TABLE [dbo].[GiaoVien]  WITH CHECK ADD  CONSTRAINT [FK_GiaoVien_TaiKhoan] FOREIGN KEY([MaGiaoVien])
REFERENCES [dbo].[TaiKhoan] ([TenDangNhap])
GO
ALTER TABLE [dbo].[GiaoVien] CHECK CONSTRAINT [FK_GiaoVien_TaiKhoan]
GO
ALTER TABLE [dbo].[HocPhi]  WITH CHECK ADD  CONSTRAINT [FK_HocPhi_DangKy] FOREIGN KEY([MaDangKy])
REFERENCES [dbo].[DangKyHoc] ([MaDangKy])
GO
ALTER TABLE [dbo].[HocPhi] CHECK CONSTRAINT [FK_HocPhi_DangKy]
GO
ALTER TABLE [dbo].[HocVien]  WITH CHECK ADD  CONSTRAINT [FK_HocVien_PhuHuynh] FOREIGN KEY([MaPhuHuynh])
REFERENCES [dbo].[PhuHuynh] ([MaPhuHuynh])
GO
ALTER TABLE [dbo].[HocVien] CHECK CONSTRAINT [FK_HocVien_PhuHuynh]
GO
ALTER TABLE [dbo].[HocVien]  WITH CHECK ADD  CONSTRAINT [FK_HocVien_TaiKhoan] FOREIGN KEY([MaHocVien])
REFERENCES [dbo].[TaiKhoan] ([TenDangNhap])
GO
ALTER TABLE [dbo].[HocVien] CHECK CONSTRAINT [FK_HocVien_TaiKhoan]
GO
ALTER TABLE [dbo].[KhoaHoc]  WITH CHECK ADD  CONSTRAINT [FK_KhoaHoc_CapDo] FOREIGN KEY([MaCapDo])
REFERENCES [dbo].[CapDo] ([MaCapDo])
GO
ALTER TABLE [dbo].[KhoaHoc] CHECK CONSTRAINT [FK_KhoaHoc_CapDo]
GO
ALTER TABLE [dbo].[KiemTraDauVao]  WITH CHECK ADD  CONSTRAINT [FK_KiemTraDauVao_CapDo] FOREIGN KEY([MaCapDoDanhGia])
REFERENCES [dbo].[CapDo] ([MaCapDo])
GO
ALTER TABLE [dbo].[KiemTraDauVao] CHECK CONSTRAINT [FK_KiemTraDauVao_CapDo]
GO
ALTER TABLE [dbo].[KiemTraDauVao]  WITH CHECK ADD  CONSTRAINT [FK_KiemTraDauVao_HocVien] FOREIGN KEY([MaHocVien])
REFERENCES [dbo].[HocVien] ([MaHocVien])
GO
ALTER TABLE [dbo].[KiemTraDauVao] CHECK CONSTRAINT [FK_KiemTraDauVao_HocVien]
GO
ALTER TABLE [dbo].[LichHoc]  WITH CHECK ADD  CONSTRAINT [FK_LichHoc_LopHoc] FOREIGN KEY([MaLopHoc])
REFERENCES [dbo].[LopHoc] ([MaLopHoc])
GO
ALTER TABLE [dbo].[LichHoc] CHECK CONSTRAINT [FK_LichHoc_LopHoc]
GO
ALTER TABLE [dbo].[LichHoc]  WITH CHECK ADD  CONSTRAINT [FK_LichHoc_PhongHoc] FOREIGN KEY([MaPhongHoc])
REFERENCES [dbo].[PhongHoc] ([MaPhongHoc])
GO
ALTER TABLE [dbo].[LichHoc] CHECK CONSTRAINT [FK_LichHoc_PhongHoc]
GO
ALTER TABLE [dbo].[LoaiDiem]  WITH CHECK ADD  CONSTRAINT [FK_LoaiDiem_KhoaHoc] FOREIGN KEY([MaKhoaHoc])
REFERENCES [dbo].[KhoaHoc] ([MaKhoaHoc])
GO
ALTER TABLE [dbo].[LoaiDiem] CHECK CONSTRAINT [FK_LoaiDiem_KhoaHoc]
GO
ALTER TABLE [dbo].[LopHoc]  WITH CHECK ADD  CONSTRAINT [FK_LopHoc_KhoaHoc] FOREIGN KEY([MaKhoaHoc])
REFERENCES [dbo].[KhoaHoc] ([MaKhoaHoc])
GO
ALTER TABLE [dbo].[LopHoc] CHECK CONSTRAINT [FK_LopHoc_KhoaHoc]
GO
ALTER TABLE [dbo].[LopHoc]  WITH CHECK ADD  CONSTRAINT [FK_LopHoc_NhanVienHocVu] FOREIGN KEY([MaNhanVienHocVu])
REFERENCES [dbo].[NhanVien] ([MaNhanVien])
GO
ALTER TABLE [dbo].[LopHoc] CHECK CONSTRAINT [FK_LopHoc_NhanVienHocVu]
GO
ALTER TABLE [dbo].[NhanVien]  WITH CHECK ADD  CONSTRAINT [FK_NhanVien_TaiKhoan] FOREIGN KEY([MaNhanVien])
REFERENCES [dbo].[TaiKhoan] ([TenDangNhap])
GO
ALTER TABLE [dbo].[NhanVien] CHECK CONSTRAINT [FK_NhanVien_TaiKhoan]
GO
ALTER TABLE [dbo].[NoiDungBaiHoc]  WITH CHECK ADD  CONSTRAINT [FK_NoiDungBaiHoc_KhoaHoc] FOREIGN KEY([MaKhoaHoc])
REFERENCES [dbo].[KhoaHoc] ([MaKhoaHoc])
GO
ALTER TABLE [dbo].[NoiDungBaiHoc] CHECK CONSTRAINT [FK_NoiDungBaiHoc_KhoaHoc]
GO
ALTER TABLE [dbo].[PhanCongGiangDay]  WITH CHECK ADD  CONSTRAINT [FK_PhanCong_GiaoVien] FOREIGN KEY([MaGiaoVien])
REFERENCES [dbo].[GiaoVien] ([MaGiaoVien])
GO
ALTER TABLE [dbo].[PhanCongGiangDay] CHECK CONSTRAINT [FK_PhanCong_GiaoVien]
GO
ALTER TABLE [dbo].[PhanCongGiangDay]  WITH CHECK ADD  CONSTRAINT [FK_PhanCong_LopHoc] FOREIGN KEY([MaLopHoc])
REFERENCES [dbo].[LopHoc] ([MaLopHoc])
GO
ALTER TABLE [dbo].[PhanCongGiangDay] CHECK CONSTRAINT [FK_PhanCong_LopHoc]
GO
ALTER TABLE [dbo].[PhanHoiDichVu]  WITH CHECK ADD  CONSTRAINT [FK_PhanHoiDichVu_DichVu] FOREIGN KEY([MaDichVu])
REFERENCES [dbo].[DichVu] ([MaDichVu])
GO
ALTER TABLE [dbo].[PhanHoiDichVu] CHECK CONSTRAINT [FK_PhanHoiDichVu_DichVu]
GO
ALTER TABLE [dbo].[PhanHoiDichVu]  WITH CHECK ADD  CONSTRAINT [FK_PhanHoiDichVu_HocVien] FOREIGN KEY([MaHocVien])
REFERENCES [dbo].[HocVien] ([MaHocVien])
GO
ALTER TABLE [dbo].[PhanHoiDichVu] CHECK CONSTRAINT [FK_PhanHoiDichVu_HocVien]
GO
ALTER TABLE [dbo].[PhanHoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [FK_PhanHoiKhaoSat_HocVien] FOREIGN KEY([MaHocVien])
REFERENCES [dbo].[HocVien] ([MaHocVien])
GO
ALTER TABLE [dbo].[PhanHoiKhaoSat] CHECK CONSTRAINT [FK_PhanHoiKhaoSat_HocVien]
GO
ALTER TABLE [dbo].[PhanHoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [FK_PhanHoiKhaoSat_KhaoSat] FOREIGN KEY([MaKhaoSat])
REFERENCES [dbo].[KhaoSat] ([MaKhaoSat])
GO
ALTER TABLE [dbo].[PhanHoiKhaoSat] CHECK CONSTRAINT [FK_PhanHoiKhaoSat_KhaoSat]
GO
ALTER TABLE [dbo].[TaiKhoan]  WITH CHECK ADD  CONSTRAINT [FK_TaiKhoan_VaiTro] FOREIGN KEY([MaVaiTro])
REFERENCES [dbo].[VaiTro] ([MaVaiTro])
GO
ALTER TABLE [dbo].[TaiKhoan] CHECK CONSTRAINT [FK_TaiKhoan_VaiTro]
GO
ALTER TABLE [dbo].[ThanhToan]  WITH CHECK ADD  CONSTRAINT [FK_ThanhToan_HocPhi] FOREIGN KEY([MaHocPhi])
REFERENCES [dbo].[HocPhi] ([MaHocPhi])
GO
ALTER TABLE [dbo].[ThanhToan] CHECK CONSTRAINT [FK_ThanhToan_HocPhi]
GO
ALTER TABLE [dbo].[ThanhToan]  WITH CHECK ADD  CONSTRAINT [FK_ThanhToan_NhanVien] FOREIGN KEY([MaNhanVienKeToan])
REFERENCES [dbo].[NhanVien] ([MaNhanVien])
GO
ALTER TABLE [dbo].[ThanhToan] CHECK CONSTRAINT [FK_ThanhToan_NhanVien]
GO
ALTER TABLE [dbo].[ThongBao]  WITH CHECK ADD  CONSTRAINT [FK_ThongBao_LopHoc] FOREIGN KEY([MaLopHoc])
REFERENCES [dbo].[LopHoc] ([MaLopHoc])
GO
ALTER TABLE [dbo].[ThongBao] CHECK CONSTRAINT [FK_ThongBao_LopHoc]
GO
ALTER TABLE [dbo].[ThongBao]  WITH CHECK ADD  CONSTRAINT [FK_ThongBao_TaiKhoanGui] FOREIGN KEY([MaTaiKhoanGui])
REFERENCES [dbo].[TaiKhoan] ([MaTaiKhoan])
GO
ALTER TABLE [dbo].[ThongBao] CHECK CONSTRAINT [FK_ThongBao_TaiKhoanGui]
GO
ALTER TABLE [dbo].[ThongBao]  WITH CHECK ADD  CONSTRAINT [FK_ThongBao_TaiKhoanNhan] FOREIGN KEY([MaTaiKhoanNhan])
REFERENCES [dbo].[TaiKhoan] ([MaTaiKhoan])
GO
ALTER TABLE [dbo].[ThongBao] CHECK CONSTRAINT [FK_ThongBao_TaiKhoanNhan]
GO
ALTER TABLE [dbo].[BangCap]  WITH CHECK ADD  CONSTRAINT [CK_BangCap_NamTotNghiep] CHECK  (([NamTotNghiep] IS NULL OR [NamTotNghiep]>=(1900) AND [NamTotNghiep]<=(2100)))
GO
ALTER TABLE [dbo].[BangCap] CHECK CONSTRAINT [CK_BangCap_NamTotNghiep]
GO
ALTER TABLE [dbo].[BienNhan]  WITH CHECK ADD  CONSTRAINT [CK_BienNhan_SoTien] CHECK  (([SoTienXacNhan]>(0)))
GO
ALTER TABLE [dbo].[BienNhan] CHECK CONSTRAINT [CK_BienNhan_SoTien]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [CK_CaHoc_GiaoVienTroGiang] CHECK  (([MaGiaoVienThucTe] IS NULL OR [MaTroGiangThucTe] IS NULL OR [MaGiaoVienThucTe]<>[MaTroGiangThucTe]))
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [CK_CaHoc_GiaoVienTroGiang]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [CK_CaHoc_Gio] CHECK  (([GioKetThuc]>[GioBatDau]))
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [CK_CaHoc_Gio]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [CK_CaHoc_LoaiBuoi] CHECK  (([LoaiBuoi]=N'Buổi thi' OR [LoaiBuoi]=N'Kiểm tra' OR [LoaiBuoi]=N'Buổi học'))
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [CK_CaHoc_LoaiBuoi]
GO
ALTER TABLE [dbo].[CaHoc]  WITH CHECK ADD  CONSTRAINT [CK_CaHoc_SoBuoi] CHECK  (([SoBuoi] IS NULL OR [SoBuoi]>=(1)))
GO
ALTER TABLE [dbo].[CaHoc] CHECK CONSTRAINT [CK_CaHoc_SoBuoi]
GO
ALTER TABLE [dbo].[CapDo]  WITH CHECK ADD  CONSTRAINT [CK_CapDo_ThoiLuong] CHECK  (([ThoiLuongDuKienTuan] IS NULL OR [ThoiLuongDuKienTuan]>(0)))
GO
ALTER TABLE [dbo].[CapDo] CHECK CONSTRAINT [CK_CapDo_ThoiLuong]
GO
ALTER TABLE [dbo].[CapDo]  WITH CHECK ADD  CONSTRAINT [CK_CapDo_ThuTu] CHECK  (([ThuTu]>(0)))
GO
ALTER TABLE [dbo].[CapDo] CHECK CONSTRAINT [CK_CapDo_ThuTu]
GO
ALTER TABLE [dbo].[CauHoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [CK_CauHoi_ThuTu] CHECK  (([ThuTu]>(0)))
GO
ALTER TABLE [dbo].[CauHoiKhaoSat] CHECK CONSTRAINT [CK_CauHoi_ThuTu]
GO
ALTER TABLE [dbo].[CauTraLoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [CK_CauTraLoi_GiaTriDanhGia] CHECK  (([GiaTriDanhGia] IS NULL OR [GiaTriDanhGia]>=(0) AND [GiaTriDanhGia]<=(5)))
GO
ALTER TABLE [dbo].[CauTraLoiKhaoSat] CHECK CONSTRAINT [CK_CauTraLoi_GiaTriDanhGia]
GO
ALTER TABLE [dbo].[ChungChi]  WITH CHECK ADD  CONSTRAINT [CK_ChungChi_Ngay] CHECK  (([NgayHetHan] IS NULL OR [NgayCap] IS NULL OR [NgayHetHan]>=[NgayCap]))
GO
ALTER TABLE [dbo].[ChungChi] CHECK CONSTRAINT [CK_ChungChi_Ngay]
GO
ALTER TABLE [dbo].[ChuongTrinh]  WITH CHECK ADD  CONSTRAINT [CK_ChuongTrinh_DoTuoi] CHECK  ((([DoTuoiTu] IS NULL OR [DoTuoiTu]>=(0)) AND ([DoTuoiDen] IS NULL OR [DoTuoiDen]>=(0)) AND ([DoTuoiTu] IS NULL OR [DoTuoiDen] IS NULL OR [DoTuoiDen]>=[DoTuoiTu])))
GO
ALTER TABLE [dbo].[ChuongTrinh] CHECK CONSTRAINT [CK_ChuongTrinh_DoTuoi]
GO
ALTER TABLE [dbo].[DangKyHoc]  WITH CHECK ADD  CONSTRAINT [CK_DangKyHoc_HocPhi] CHECK  (([HocPhiGoc]>=(0) AND [SoTienGiam]>=(0) AND [SoTienGiam]<=[HocPhiGoc]))
GO
ALTER TABLE [dbo].[DangKyHoc] CHECK CONSTRAINT [CK_DangKyHoc_HocPhi]
GO
ALTER TABLE [dbo].[DiemDanh]  WITH CHECK ADD  CONSTRAINT [CK_DiemDanh_TrangThai] CHECK  (([TrangThaiDiemDanh]=N'Đi trễ' OR [TrangThaiDiemDanh]=N'Vắng có phép' OR [TrangThaiDiemDanh]=N'Vắng' OR [TrangThaiDiemDanh]=N'Có mặt'))
GO
ALTER TABLE [dbo].[DiemDanh] CHECK CONSTRAINT [CK_DiemDanh_TrangThai]
GO
ALTER TABLE [dbo].[DiemSo]  WITH CHECK ADD  CONSTRAINT [CK_DiemSo_Diem] CHECK  (([Diem]>=(0)))
GO
ALTER TABLE [dbo].[DiemSo] CHECK CONSTRAINT [CK_DiemSo_Diem]
GO
ALTER TABLE [dbo].[DiemSo]  WITH CHECK ADD  CONSTRAINT [CK_DiemSo_LanKiemTra] CHECK  (([LanKiemTra]>=(1)))
GO
ALTER TABLE [dbo].[DiemSo] CHECK CONSTRAINT [CK_DiemSo_LanKiemTra]
GO
ALTER TABLE [dbo].[GiaoVien]  WITH CHECK ADD  CONSTRAINT [CK_GiaoVien_KinhNghiem] CHECK  (([SoNamKinhNghiem] IS NULL OR [SoNamKinhNghiem]>=(0)))
GO
ALTER TABLE [dbo].[GiaoVien] CHECK CONSTRAINT [CK_GiaoVien_KinhNghiem]
GO
ALTER TABLE [dbo].[GiaoVien]  WITH CHECK ADD  CONSTRAINT [CK_GiaoVien_Loai] CHECK  (([LoaiGiaoVien]=N'Trợ giảng' OR [LoaiGiaoVien]=N'Giáo viên nước ngoài' OR [LoaiGiaoVien]=N'Giáo viên'))
GO
ALTER TABLE [dbo].[GiaoVien] CHECK CONSTRAINT [CK_GiaoVien_Loai]
GO
ALTER TABLE [dbo].[HocPhi]  WITH CHECK ADD  CONSTRAINT [CK_HocPhi_SoTien] CHECK  (([SoTienGoc]>=(0) AND [SoTienGiam]>=(0) AND [SoTienGiam]<=[SoTienGoc] AND [SoTienDaDong]>=(0) AND [SoTienDaDong]<=([SoTienGoc]-[SoTienGiam])))
GO
ALTER TABLE [dbo].[HocPhi] CHECK CONSTRAINT [CK_HocPhi_SoTien]
GO
ALTER TABLE [dbo].[HocVien]  WITH CHECK ADD  CONSTRAINT [CK_HocVien_PhuHuynh] CHECK  (([MaPhuHuynh] IS NULL AND [MoiQuanHePhuHuynh] IS NULL OR [MaPhuHuynh] IS NOT NULL AND [MoiQuanHePhuHuynh] IS NOT NULL))
GO
ALTER TABLE [dbo].[HocVien] CHECK CONSTRAINT [CK_HocVien_PhuHuynh]
GO
ALTER TABLE [dbo].[KhaoSat]  WITH CHECK ADD  CONSTRAINT [CK_KhaoSat_Ngay] CHECK  (([NgayKetThuc] IS NULL OR [NgayKetThuc]>=[NgayBatDau]))
GO
ALTER TABLE [dbo].[KhaoSat] CHECK CONSTRAINT [CK_KhaoSat_Ngay]
GO
ALTER TABLE [dbo].[KhoaHoc]  WITH CHECK ADD  CONSTRAINT [CK_KhoaHoc_HocPhi] CHECK  (([HocPhiCoBan]>=(0)))
GO
ALTER TABLE [dbo].[KhoaHoc] CHECK CONSTRAINT [CK_KhoaHoc_HocPhi]
GO
ALTER TABLE [dbo].[KhoaHoc]  WITH CHECK ADD  CONSTRAINT [CK_KhoaHoc_SoBuoi] CHECK  (([SoBuoi]>(0)))
GO
ALTER TABLE [dbo].[KhoaHoc] CHECK CONSTRAINT [CK_KhoaHoc_SoBuoi]
GO
ALTER TABLE [dbo].[KhoaHoc]  WITH CHECK ADD  CONSTRAINT [CK_KhoaHoc_TongGio] CHECK  (([TongSoGio] IS NULL OR [TongSoGio]>(0)))
GO
ALTER TABLE [dbo].[KhoaHoc] CHECK CONSTRAINT [CK_KhoaHoc_TongGio]
GO
ALTER TABLE [dbo].[KiemTraDauVao]  WITH CHECK ADD  CONSTRAINT [CK_KiemTraDauVao_Diem] CHECK  ((([DiemNghe] IS NULL OR [DiemNghe]>=(0)) AND ([DiemNoi] IS NULL OR [DiemNoi]>=(0)) AND ([DiemDoc] IS NULL OR [DiemDoc]>=(0)) AND ([DiemViet] IS NULL OR [DiemViet]>=(0)) AND ([TongDiem] IS NULL OR [TongDiem]>=(0))))
GO
ALTER TABLE [dbo].[KiemTraDauVao] CHECK CONSTRAINT [CK_KiemTraDauVao_Diem]
GO
ALTER TABLE [dbo].[LichHoc]  WITH CHECK ADD  CONSTRAINT [CK_LichHoc_Gio] CHECK  (([GioKetThuc]>[GioBatDau]))
GO
ALTER TABLE [dbo].[LichHoc] CHECK CONSTRAINT [CK_LichHoc_Gio]
GO
ALTER TABLE [dbo].[LichHoc]  WITH CHECK ADD  CONSTRAINT [CK_LichHoc_Ngay] CHECK  (([NgayApDungDen] IS NULL OR [NgayApDungDen]>=[NgayApDungTu]))
GO
ALTER TABLE [dbo].[LichHoc] CHECK CONSTRAINT [CK_LichHoc_Ngay]
GO
ALTER TABLE [dbo].[LichHoc]  WITH CHECK ADD  CONSTRAINT [CK_LichHoc_Thu] CHECK  (([ThuTrongTuan]>=(1) AND [ThuTrongTuan]<=(7)))
GO
ALTER TABLE [dbo].[LichHoc] CHECK CONSTRAINT [CK_LichHoc_Thu]
GO
ALTER TABLE [dbo].[LoaiDiem]  WITH CHECK ADD  CONSTRAINT [CK_LoaiDiem_DiemToiDa] CHECK  (([DiemToiDa]>(0)))
GO
ALTER TABLE [dbo].[LoaiDiem] CHECK CONSTRAINT [CK_LoaiDiem_DiemToiDa]
GO
ALTER TABLE [dbo].[LoaiDiem]  WITH CHECK ADD  CONSTRAINT [CK_LoaiDiem_ThuTu] CHECK  (([ThuTu]>(0)))
GO
ALTER TABLE [dbo].[LoaiDiem] CHECK CONSTRAINT [CK_LoaiDiem_ThuTu]
GO
ALTER TABLE [dbo].[LoaiDiem]  WITH CHECK ADD  CONSTRAINT [CK_LoaiDiem_TrongSo] CHECK  (([TrongSo]>=(0) AND [TrongSo]<=(100)))
GO
ALTER TABLE [dbo].[LoaiDiem] CHECK CONSTRAINT [CK_LoaiDiem_TrongSo]
GO
ALTER TABLE [dbo].[LopHoc]  WITH CHECK ADD  CONSTRAINT [CK_LopHoc_GioHoc] CHECK  (([GioBatDau] IS NULL OR [GioKetThuc] IS NULL OR [GioKetThuc]>[GioBatDau]))
GO
ALTER TABLE [dbo].[LopHoc] CHECK CONSTRAINT [CK_LopHoc_GioHoc]
GO
ALTER TABLE [dbo].[LopHoc]  WITH CHECK ADD  CONSTRAINT [CK_LopHoc_Ngay] CHECK  (([NgayKetThucDuKien]>=[NgayBatDau] AND ([NgayKetThucThucTe] IS NULL OR [NgayKetThucThucTe]>=[NgayBatDau])))
GO
ALTER TABLE [dbo].[LopHoc] CHECK CONSTRAINT [CK_LopHoc_Ngay]
GO
ALTER TABLE [dbo].[LopHoc]  WITH CHECK ADD  CONSTRAINT [CK_LopHoc_SiSo] CHECK  (([SiSoToiDa]>(0)))
GO
ALTER TABLE [dbo].[LopHoc] CHECK CONSTRAINT [CK_LopHoc_SiSo]
GO
ALTER TABLE [dbo].[LopHoc]  WITH CHECK ADD  CONSTRAINT [CK_LopHoc_ThuHoc] CHECK  ((([ThuBuoi1] IS NULL OR [ThuBuoi1]>=(1) AND [ThuBuoi1]<=(7)) AND ([ThuBuoi2] IS NULL OR [ThuBuoi2]>=(1) AND [ThuBuoi2]<=(7)) AND ([ThuBuoi1] IS NULL OR [ThuBuoi2] IS NULL OR [ThuBuoi1]<>[ThuBuoi2])))
GO
ALTER TABLE [dbo].[LopHoc] CHECK CONSTRAINT [CK_LopHoc_ThuHoc]
GO
ALTER TABLE [dbo].[NoiDungBaiHoc]  WITH CHECK ADD  CONSTRAINT [CK_NoiDungBaiHoc_LoaiBuoi] CHECK  (([LoaiBuoi]=N'Buổi thi' OR [LoaiBuoi]=N'Kiểm tra' OR [LoaiBuoi]=N'Buổi học'))
GO
ALTER TABLE [dbo].[NoiDungBaiHoc] CHECK CONSTRAINT [CK_NoiDungBaiHoc_LoaiBuoi]
GO
ALTER TABLE [dbo].[NoiDungBaiHoc]  WITH CHECK ADD  CONSTRAINT [CK_NoiDungBaiHoc_SoBuoi] CHECK  (([SoBuoi]>=(1) AND [SoBuoi]<=(20)))
GO
ALTER TABLE [dbo].[NoiDungBaiHoc] CHECK CONSTRAINT [CK_NoiDungBaiHoc_SoBuoi]
GO
ALTER TABLE [dbo].[PhanCongGiangDay]  WITH CHECK ADD  CONSTRAINT [CK_PhanCong_Ngay] CHECK  (([NgayKetThuc] IS NULL OR [NgayKetThuc]>=[NgayBatDau]))
GO
ALTER TABLE [dbo].[PhanCongGiangDay] CHECK CONSTRAINT [CK_PhanCong_Ngay]
GO
ALTER TABLE [dbo].[PhanCongGiangDay]  WITH CHECK ADD  CONSTRAINT [CK_PhanCong_VaiTro] CHECK  (([VaiTroPhanCong]=N'Trợ giảng' OR [VaiTroPhanCong]=N'Giáo viên thay thế' OR [VaiTroPhanCong]=N'Giáo viên nước ngoài' OR [VaiTroPhanCong]=N'Giáo viên chính'))
GO
ALTER TABLE [dbo].[PhanCongGiangDay] CHECK CONSTRAINT [CK_PhanCong_VaiTro]
GO
ALTER TABLE [dbo].[PhanHoiDichVu]  WITH CHECK ADD  CONSTRAINT [CK_PhanHoiDichVu_Diem] CHECK  (([DiemDanhGia]>=(1) AND [DiemDanhGia]<=(5)))
GO
ALTER TABLE [dbo].[PhanHoiDichVu] CHECK CONSTRAINT [CK_PhanHoiDichVu_Diem]
GO
ALTER TABLE [dbo].[PhanHoiKhaoSat]  WITH CHECK ADD  CONSTRAINT [CK_PhanHoiKhaoSat_Diem] CHECK  (([DiemDanhGiaChung] IS NULL OR [DiemDanhGiaChung]>=(0) AND [DiemDanhGiaChung]<=(5)))
GO
ALTER TABLE [dbo].[PhanHoiKhaoSat] CHECK CONSTRAINT [CK_PhanHoiKhaoSat_Diem]
GO
ALTER TABLE [dbo].[PhongHoc]  WITH CHECK ADD  CONSTRAINT [CK_PhongHoc_SucChua] CHECK  (([SucChua]>(0)))
GO
ALTER TABLE [dbo].[PhongHoc] CHECK CONSTRAINT [CK_PhongHoc_SucChua]
GO
ALTER TABLE [dbo].[TaiKhoan]  WITH CHECK ADD  CONSTRAINT [CK_TaiKhoan_TrangThai] CHECK  (([TrangThaiTaiKhoan]=N'Ngừng sử dụng' OR [TrangThaiTaiKhoan]=N'Bị khóa' OR [TrangThaiTaiKhoan]=N'Hoạt động'))
GO
ALTER TABLE [dbo].[TaiKhoan] CHECK CONSTRAINT [CK_TaiKhoan_TrangThai]
GO
ALTER TABLE [dbo].[ThanhToan]  WITH CHECK ADD  CONSTRAINT [CK_ThanhToan_Loai] CHECK  (([LoaiGiaoDich]=N'Điều chỉnh' OR [LoaiGiaoDich]=N'Hoàn tiền' OR [LoaiGiaoDich]=N'Thu tiền'))
GO
ALTER TABLE [dbo].[ThanhToan] CHECK CONSTRAINT [CK_ThanhToan_Loai]
GO
ALTER TABLE [dbo].[ThanhToan]  WITH CHECK ADD  CONSTRAINT [CK_ThanhToan_SoTien] CHECK  (([SoTien]>(0)))
GO
ALTER TABLE [dbo].[ThanhToan] CHECK CONSTRAINT [CK_ThanhToan_SoTien]
GO
ALTER TABLE [dbo].[ThongBao]  WITH CHECK ADD  CONSTRAINT [CK_ThongBao_DoiTuongNhan] CHECK  (([MaTaiKhoanNhan] IS NOT NULL OR [MaLopHoc] IS NOT NULL))
GO
ALTER TABLE [dbo].[ThongBao] CHECK CONSTRAINT [CK_ThongBao_DoiTuongNhan]
GO
ALTER TABLE [dbo].[UuDai]  WITH CHECK ADD  CONSTRAINT [CK_UuDai_GiaTri] CHECK  (([GiaTriGiam]>(0) AND ([LoaiGiamGia]<>N'Phần trăm' OR [GiaTriGiam]<=(100))))
GO
ALTER TABLE [dbo].[UuDai] CHECK CONSTRAINT [CK_UuDai_GiaTri]
GO
ALTER TABLE [dbo].[UuDai]  WITH CHECK ADD  CONSTRAINT [CK_UuDai_Loai] CHECK  (([LoaiGiamGia]=N'Số tiền' OR [LoaiGiamGia]=N'Phần trăm'))
GO
ALTER TABLE [dbo].[UuDai] CHECK CONSTRAINT [CK_UuDai_Loai]
GO
ALTER TABLE [dbo].[UuDai]  WITH CHECK ADD  CONSTRAINT [CK_UuDai_Ngay] CHECK  (([NgayKetThuc]>=[NgayBatDau]))
GO
ALTER TABLE [dbo].[UuDai] CHECK CONSTRAINT [CK_UuDai_Ngay]
GO
ALTER TABLE [dbo].[UuDai]  WITH CHECK ADD  CONSTRAINT [CK_UuDai_SoKhoaHoc] CHECK  (([SoKhoaHocToiThieu]>(0)))
GO
ALTER TABLE [dbo].[UuDai] CHECK CONSTRAINT [CK_UuDai_SoKhoaHoc]
GO
USE [master]
GO
ALTER DATABASE [QuanLyTrungTamNgoaiNgu] SET  READ_WRITE
GO
