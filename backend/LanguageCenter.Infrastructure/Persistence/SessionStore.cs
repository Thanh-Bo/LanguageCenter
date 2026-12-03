using LanguageCenter.Application.Abstractions;
using LanguageCenter.Application.Common;
using LanguageCenter.Application.Sessions.Models;
using LanguageCenter.Domain.Constants;
using LanguageCenter.Domain.Entities;
using LanguageCenter.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LanguageCenter.Infrastructure.Persistence;

/// <inheritdoc cref="ISessionStore"/>
public sealed class SessionStore : ISessionStore
{
    private readonly AppDbContext _dbContext;

    public SessionStore(AppDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    // ========================================================================
    // ĐỌC
    // ========================================================================

    public async Task<PagedResult<SessionListItemDto>> ListAsync(
        SessionListQuery query,
        CancellationToken cancellationToken)
    {
        // Chốt trạng thái theo GIỜ THỰC trước khi đọc → màn hình không bị "đứng" trạng thái.
        await TuDongChotTrangThaiAsync(cancellationToken);

        var source = _dbContext.CaHocs.AsNoTracking();

        if (query.MaLopHoc is { } maLopHoc)
        {
            source = source.Where(x => x.MaLopHoc == maLopHoc);
        }

        if (query.MaPhongHoc is { } maPhongHoc)
        {
            source = source.Where(x => x.MaPhongHoc == maPhongHoc);
        }

        if (!string.IsNullOrWhiteSpace(query.MaGiaoVien))
        {
            var code = query.MaGiaoVien.Trim();
            source = source.Where(x => x.MaGiaoVienThucTe == code || x.MaTroGiangThucTe == code);
        }

        if (!string.IsNullOrWhiteSpace(query.TrangThai))
        {
            var trangThai = query.TrangThai.Trim();
            source = source.Where(x => x.TrangThai == trangThai);
        }

        if (query.TuNgay is { } tuNgay)
        {
            source = source.Where(x => x.NgayHoc >= tuNgay);
        }

        if (query.DenNgay is { } denNgay)
        {
            source = source.Where(x => x.NgayHoc <= denNgay);
        }

        var totalItems = await source.CountAsync(cancellationToken);

        var items = await source
            .OrderBy(x => x.NgayHoc)
            .ThenBy(x => x.GioBatDau)
            .Skip(query.Skip)
            .Take(query.Take)
            .Select(x => new SessionListItemDto
            {
                MaCaHoc = x.MaCaHoc,
                MaLopHoc = x.MaLopHoc,
                MaLop = x.LopHoc.MaLop,
                TenLop = x.LopHoc.TenLop,
                MaKhoaHoc = x.LopHoc.MaKhoaHoc,
                TenKhoaHoc = x.LopHoc.KhoaHoc.TenKhoaHoc,
                MaLichHoc = x.MaLichHoc,
                MaPhongHoc = x.MaPhongHoc,
                MaPhong = x.PhongHoc.MaPhong,
                TenPhong = x.PhongHoc.TenPhong,
                MaGiaoVienThucTe = x.MaGiaoVienThucTe,
                TenGiaoVienThucTe = x.GiaoVienThucTe != null ? x.GiaoVienThucTe.HoTen : null,
                MaTroGiangThucTe = x.MaTroGiangThucTe,
                TenTroGiangThucTe = x.TroGiangThucTe != null ? x.TroGiangThucTe.HoTen : null,
                NgayHoc = x.NgayHoc,
                GioBatDau = x.GioBatDau,
                GioKetThuc = x.GioKetThuc,
                NoiDungBaiHoc = x.NoiDungBaiHoc,
                SoBuoi = x.SoBuoi,
                LoaiBuoi = x.LoaiBuoi,
                TrangThai = x.TrangThai,
                LyDoThayDoi = x.LyDoThayDoi,
                SoDiemDanh = x.DiemDanhs.Count()
            })
            .ToListAsync(cancellationToken);

        return new PagedResult<SessionListItemDto>
        {
            Items = items,
            Page = query.Page,
            PageSize = query.PageSize,
            TotalItems = totalItems
        };
    }

    public Task<SessionDetailDto?> GetDetailAsync(int maCaHoc, CancellationToken cancellationToken)
        => _dbContext.CaHocs
            .AsNoTracking()
            .Where(x => x.MaCaHoc == maCaHoc)
            .Select(x => new SessionDetailDto
            {
                MaCaHoc = x.MaCaHoc,
                MaLopHoc = x.MaLopHoc,
                MaLop = x.LopHoc.MaLop,
                TenLop = x.LopHoc.TenLop,
                MaKhoaHoc = x.LopHoc.MaKhoaHoc,
                TenKhoaHoc = x.LopHoc.KhoaHoc.TenKhoaHoc,
                MaLichHoc = x.MaLichHoc,
                MaPhongHoc = x.MaPhongHoc,
                MaPhong = x.PhongHoc.MaPhong,
                TenPhong = x.PhongHoc.TenPhong,
                MaGiaoVienThucTe = x.MaGiaoVienThucTe,
                TenGiaoVienThucTe = x.GiaoVienThucTe != null ? x.GiaoVienThucTe.HoTen : null,
                MaTroGiangThucTe = x.MaTroGiangThucTe,
                TenTroGiangThucTe = x.TroGiangThucTe != null ? x.TroGiangThucTe.HoTen : null,
                NgayHoc = x.NgayHoc,
                GioBatDau = x.GioBatDau,
                GioKetThuc = x.GioKetThuc,
                NoiDungBaiHoc = x.NoiDungBaiHoc,
                SoBuoi = x.SoBuoi,
                LoaiBuoi = x.LoaiBuoi,
                TrangThai = x.TrangThai,
                LyDoThayDoi = x.LyDoThayDoi,
                SoDiemDanh = x.DiemDanhs.Count()
            })
            .FirstOrDefaultAsync(cancellationToken);

    public Task<bool> ExistsAsync(int maCaHoc, CancellationToken cancellationToken)
        => _dbContext.CaHocs
            .AsNoTracking()
            .AnyAsync(x => x.MaCaHoc == maCaHoc, cancellationToken);

    public Task<int> CountAttendanceAsync(int maCaHoc, CancellationToken cancellationToken)
        => _dbContext.DiemDanhs
            .AsNoTracking()
            .CountAsync(x => x.MaCaHoc == maCaHoc, cancellationToken);

    public Task<bool> HasSameClassSameDayAsync(
        int maLopHoc,
        DateOnly ngayHoc,
        int? exceptId,
        CancellationToken cancellationToken)
        => _dbContext.CaHocs
            .AsNoTracking()
            .AnyAsync(
                x => x.MaLopHoc == maLopHoc
                     && x.NgayHoc == ngayHoc
                     && x.TrangThai != SessionStatuses.DaHuy
                     && (exceptId == null || x.MaCaHoc != exceptId),
                cancellationToken);

    public async Task<IReadOnlyList<SessionConflictInfo>> FindConflictsAsync(
        int maPhongHoc,
        DateOnly ngayHoc,
        TimeOnly gioBatDau,
        TimeOnly gioKetThuc,
        string? maGiaoVien,
        string? maTroGiang,
        int? exceptId,
        CancellationToken cancellationToken)
    {
        // Lấy MỌI ca cùng ngày bị chồng giờ (tập này nhỏ) rồi lọc phòng/người ở bộ nhớ
        // → 1 query duy nhất, tránh dựng biểu thức OR phức tạp.
        var cungNgay = await _dbContext.CaHocs
            .AsNoTracking()
            .Where(
                x => x.NgayHoc == ngayHoc
                     && x.TrangThai != SessionStatuses.DaHuy
                     && x.GioBatDau < gioKetThuc
                     && gioBatDau < x.GioKetThuc
                     && (exceptId == null || x.MaCaHoc != exceptId))
            .OrderBy(x => x.GioBatDau)
            .Select(x => new
            {
                x.MaCaHoc,
                MaLop = x.LopHoc.MaLop,
                TenLop = x.LopHoc.TenLop,
                MaPhong = x.PhongHoc.MaPhong,
                TenPhong = x.PhongHoc.TenPhong,
                x.NgayHoc,
                x.GioBatDau,
                x.GioKetThuc,
                x.MaPhongHoc,
                x.MaGiaoVienThucTe,
                x.MaTroGiangThucTe
            })
            .ToListAsync(cancellationToken);

        var gv = string.IsNullOrWhiteSpace(maGiaoVien) ? null : maGiaoVien.Trim();
        var tg = string.IsNullOrWhiteSpace(maTroGiang) ? null : maTroGiang.Trim();

        return cungNgay
            .Where(
                x => x.MaPhongHoc == maPhongHoc
                     || (gv is not null && (x.MaGiaoVienThucTe == gv || x.MaTroGiangThucTe == gv))
                     || (tg is not null && (x.MaGiaoVienThucTe == tg || x.MaTroGiangThucTe == tg)))
            .Select(
                x => new SessionConflictInfo(
                    x.MaCaHoc,
                    x.MaLop,
                    x.TenLop,
                    x.MaPhongHoc,
                    x.MaPhong,
                    x.TenPhong,
                    x.NgayHoc,
                    x.GioBatDau,
                    x.GioKetThuc,
                    x.MaGiaoVienThucTe,
                    x.MaTroGiangThucTe))
            .ToList();
    }

    public async Task<IReadOnlyList<SessionListItemDto>> ListByClassIdsAsync(
        IReadOnlyList<int> classIds,
        DateOnly? tuNgay,
        DateOnly? denNgay,
        CancellationToken cancellationToken)
    {
        if (classIds.Count == 0)
        {
            return [];
        }

        await TuDongChotTrangThaiAsync(cancellationToken);

        var source = _dbContext.CaHocs
            .AsNoTracking()
            .Where(x => classIds.Contains(x.MaLopHoc));

        if (tuNgay is { } tu)
        {
            source = source.Where(x => x.NgayHoc >= tu);
        }

        if (denNgay is { } den)
        {
            source = source.Where(x => x.NgayHoc <= den);
        }

        return await ProjectList(source
                .OrderBy(x => x.NgayHoc)
                .ThenBy(x => x.GioBatDau))
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<SessionListItemDto>> ListByTeacherAsync(
        string maGiaoVien,
        DateOnly? tuNgay,
        DateOnly? denNgay,
        CancellationToken cancellationToken)
    {
        var code = maGiaoVien.Trim();

        await TuDongChotTrangThaiAsync(cancellationToken);

        // CHỈ ca do CHÍNH mình dạy / trợ giảng.
        // Ngoại lệ: ca CHƯA gán người dạy thực tế (vừa sinh, chưa đồng bộ giáo viên)
        // thì hiển thị cho người đang được phân công lớp đó.
        var source = _dbContext.CaHocs
            .AsNoTracking()
            .Where(x => x.MaGiaoVienThucTe == code
                        || x.MaTroGiangThucTe == code
                        || (x.MaGiaoVienThucTe == null
                            && _dbContext.PhanCongGiangDays.Any(
                                p => p.MaLopHoc == x.MaLopHoc
                                     && p.MaGiaoVien == code
                                     && p.TrangThai == AssignmentStatuses.DangPhanCong)));

        if (tuNgay is { } tu)
        {
            source = source.Where(x => x.NgayHoc >= tu);
        }

        if (denNgay is { } den)
        {
            source = source.Where(x => x.NgayHoc <= den);
        }

        return await ProjectList(source
                .OrderBy(x => x.NgayHoc)
                .ThenBy(x => x.GioBatDau))
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<TeacherClassDto>> ListTeacherClassesAsync(
        string maGiaoVien,
        CancellationToken cancellationToken)    {
        var code = maGiaoVien.Trim();

        // Lớp đã tới ngày khai giảng thì tự mở → tổng quan giáo viên không còn
        // hiện "Chuẩn bị mở" cho lớp đang dạy.
        await TuDongMoLopAsync(cancellationToken);

        return await _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .Where(x => x.MaGiaoVien == code && x.TrangThai == AssignmentStatuses.DangPhanCong)
            .OrderBy(x => x.LopHoc.TenLop)
            .Select(x => new TeacherClassDto
            {
                MaLopHoc = x.LopHoc.MaLopHoc,
                MaLop = x.LopHoc.MaLop,
                TenLop = x.LopHoc.TenLop,
                MaKhoaHoc = x.LopHoc.MaKhoaHoc,
                TenKhoaHoc = x.LopHoc.KhoaHoc.TenKhoaHoc,
                SiSo = x.LopHoc.DangKyHocs.Count(
                    d => d.TrangThaiDangKy == EnrollmentStatuses.DaXepLop
                         || d.TrangThaiDangKy == EnrollmentStatuses.HoanThanh),
                SiSoToiDa = x.LopHoc.SiSoToiDa,
                TrangThai = x.LopHoc.TrangThai,
                NgayBatDau = x.LopHoc.NgayBatDau,
                NgayKetThucDuKien = x.LopHoc.NgayKetThucDuKien,
                VaiTroPhanCong = x.VaiTroPhanCong
            })
            .ToListAsync(cancellationToken);
    }

    /// <summary>
    /// Tiến độ từng buổi của lớp. Buổi "hiện tại" = buổi gần nhất đã tới ngày
    /// (hoặc buổi sắp tới gần nhất nếu lớp chưa bắt đầu).
    /// </summary>
    public async Task<ClassProgressDto?> GetClassProgressAsync(
        int maLopHoc,
        CancellationToken cancellationToken)
    {
        var lop = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc)
            .Select(x => new
            {
                x.MaLopHoc,
                x.MaLop,
                x.TenLop,
                x.MaKhoaHoc,
                TenKhoaHoc = x.KhoaHoc.TenKhoaHoc,
                SoBuoiKhoaHoc = x.KhoaHoc.SoBuoi
            })
            .FirstOrDefaultAsync(cancellationToken);

        if (lop is null)
        {
            return null;
        }

        var rows = await _dbContext.CaHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc)
            .OrderBy(x => x.NgayHoc)
            .ThenBy(x => x.GioBatDau)
            .Select(x => new
            {
                x.MaCaHoc,
                x.SoBuoi,
                x.NgayHoc,
                x.GioBatDau,
                x.GioKetThuc,
                x.LoaiBuoi,
                x.TrangThai,
                x.NoiDungBaiHoc,
                x.MaGiaoVienThucTe,
                TenGiaoVienThucTe = x.GiaoVienThucTe != null ? x.GiaoVienThucTe.HoTen : null,
                x.MaTroGiangThucTe,
                TenTroGiangThucTe = x.TroGiangThucTe != null ? x.TroGiangThucTe.HoTen : null,
                SoDiemDanh = x.DiemDanhs.Count()
            })
            .ToListAsync(cancellationToken);

        var today = DateOnly.FromDateTime(DateTime.Today);

        // Buổi hiện tại: buổi cuối cùng đã tới ngày và chưa hủy; nếu chưa có thì buổi sắp tới.
        var viTriHienTai = -1;

        for (var i = 0; i < rows.Count; i++)
        {
            if (rows[i].TrangThai != SessionStatuses.DaHuy && rows[i].NgayHoc <= today)
            {
                viTriHienTai = i;
            }
        }

        if (viTriHienTai < 0)
        {
            viTriHienTai = rows.FindIndex(x => x.TrangThai != SessionStatuses.DaHuy);
        }

        var buois = new List<SessionProgressItemDto>(rows.Count);

        for (var i = 0; i < rows.Count; i++)
        {
            var x = rows[i];
            var daHoc = x.TrangThai != SessionStatuses.DaHuy && x.NgayHoc <= today;

            buois.Add(new SessionProgressItemDto
            {
                MaCaHoc = x.MaCaHoc,
                SoBuoi = x.SoBuoi,
                NgayHoc = x.NgayHoc,
                GioBatDau = x.GioBatDau,
                GioKetThuc = x.GioKetThuc,
                LoaiBuoi = x.LoaiBuoi,
                LaBuoiThi = SessionKinds.IsExam(x.LoaiBuoi),
                TrangThai = x.TrangThai,
                NoiDungBaiHoc = x.NoiDungBaiHoc,
                MaGiaoVienThucTe = x.MaGiaoVienThucTe,
                TenGiaoVienThucTe = x.TenGiaoVienThucTe,
                MaTroGiangThucTe = x.MaTroGiangThucTe,
                TenTroGiangThucTe = x.TenTroGiangThucTe,
                SoDiemDanh = x.SoDiemDanh,
                DaHoc = daHoc,
                LaBuoiHienTai = i == viTriHienTai
            });
        }

        var tongSoBuoi = lop.SoBuoiKhoaHoc > 0 ? lop.SoBuoiKhoaHoc : buois.Count;
        var soBuoiDaHoc = buois.Count(x => x.DaHoc);
        var hienTai = viTriHienTai >= 0 && viTriHienTai < buois.Count ? buois[viTriHienTai] : null;

        return new ClassProgressDto
        {
            MaLopHoc = lop.MaLopHoc,
            MaLop = lop.MaLop,
            TenLop = lop.TenLop,
            MaKhoaHoc = lop.MaKhoaHoc,
            TenKhoaHoc = lop.TenKhoaHoc,
            TongSoBuoi = tongSoBuoi,
            SoBuoiDaSinh = buois.Count,
            SoBuoiDaHoc = soBuoiDaHoc,
            SoBuoiConLai = Math.Max(0, tongSoBuoi - soBuoiDaHoc),
            TienDoPhanTram = tongSoBuoi == 0
                ? 0m
                : Math.Round(soBuoiDaHoc * 100m / tongSoBuoi, 2),
            MaCaHocHienTai = hienTai?.MaCaHoc,
            SoBuoiHienTai = hienTai?.SoBuoi,
            NgayHocHienTai = hienTai?.NgayHoc,
            LoaiBuoiHienTai = hienTai?.LoaiBuoi,
            Buois = buois
        };
    }

    /// <summary>
    /// Đồng bộ giáo viên cho các ca CHƯA diễn ra của lớp theo quy ước:
    /// buổi LẺ (đầu tuần) → GV nước ngoài, buổi CHẴN → GV chính.
    /// Chỉ ghi đè khi tìm được người tương ứng; ca đã diễn ra/đã hủy không bị đụng tới.
    /// </summary>
    public async Task<SyncTeachersOutcome> SyncTeachersAsync(
        int maLopHoc,
        CancellationToken cancellationToken)
    {
        var lop = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc)
            .Select(x => new { x.MaLopHoc, x.ThuBuoi1, x.ThuBuoi2 })
            .FirstOrDefaultAsync(cancellationToken);

        if (lop is null)
        {
            return new SyncTeachersOutcome(false, 0, 0, 0, 0, null, null, null);
        }

        var lichCuaLop = await _dbContext.LichHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc && x.TrangThai != ScheduleStatuses.NgungApDung)
            .Select(x => new { x.MaLichHoc, x.ThuTrongTuan })
            .ToListAsync(cancellationToken);

        byte? thu1 = lop.ThuBuoi1;
        byte? thu2 = lop.ThuBuoi2;

        if (thu1 is null || thu2 is null)
        {
            var cacThu = lichCuaLop
                .Select(x => x.ThuTrongTuan)
                .Distinct()
                .OrderBy(x => x)
                .ToList();

            if (cacThu.Count < 2)
            {
                return new SyncTeachersOutcome(true, 0, 0, 0, 0, null, null, null);
            }

            thu1 ??= cacThu[0];
            thu2 ??= cacThu[1];
        }

        if (thu1 > thu2)
        {
            (thu1, thu2) = (thu2, thu1);
        }

        var phanCong = await _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc
                        && x.TrangThai == AssignmentStatuses.DangPhanCong
                        && x.MaGiaoVien != null)
            .OrderByDescending(x => x.MaPhanCong)
            .Select(x => new { x.MaGiaoVien, x.VaiTroPhanCong })
            .ToListAsync(cancellationToken);

        var maGiaoVienChinh = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.GiaoVienChinh)?.MaGiaoVien;
        var maGiaoVienNuocNgoai = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.GiaoVienNuocNgoai)?.MaGiaoVien;
        var maTroGiang = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.TroGiang)?.MaGiaoVien;

        if (maGiaoVienChinh is null && maGiaoVienNuocNgoai is null && maTroGiang is null)
        {
            return new SyncTeachersOutcome(true, 0, 0, 0, 0, null, null, null);
        }

        var caHocs = await _dbContext.CaHocs
            .Where(x => x.MaLopHoc == maLopHoc && x.TrangThai == SessionStatuses.ChuaDienRa)
            .ToListAsync(cancellationToken);

        var soCaCapNhat = 0;
        var soCaKhongDoi = 0;
        var soCaBoQua = 0;

        foreach (var ca in caHocs)
        {
            bool? laBuoiLe = null;

            if (ca.SoBuoi is { } soBuoi)
            {
                laBuoiLe = soBuoi % 2 == 1;
            }
            else
            {
                var thuCuaCa = lichCuaLop
                    .FirstOrDefault(l => l.MaLichHoc == ca.MaLichHoc)?.ThuTrongTuan;

                if (thuCuaCa == thu1)
                {
                    laBuoiLe = true;
                }
                else if (thuCuaCa == thu2)
                {
                    laBuoiLe = false;
                }
            }

            if (laBuoiLe is null)
            {
                soCaBoQua++;
                continue;
            }

            var giaoVien = laBuoiLe.Value
                ? maGiaoVienNuocNgoai ?? maGiaoVienChinh
                : maGiaoVienChinh ?? maGiaoVienNuocNgoai;

            var doiNguoi = false;

            if (giaoVien is not null && ca.MaGiaoVienThucTe != giaoVien)
            {
                ca.MaGiaoVienThucTe = giaoVien;
                doiNguoi = true;
            }

            if (maTroGiang is not null && ca.MaTroGiangThucTe != maTroGiang)
            {
                ca.MaTroGiangThucTe = maTroGiang;
                doiNguoi = true;
            }

            if (doiNguoi)
            {
                soCaCapNhat++;
            }
            else
            {
                soCaKhongDoi++;
            }
        }

        if (soCaCapNhat > 0)
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }

        return new SyncTeachersOutcome(
            true,
            caHocs.Count,
            soCaCapNhat,
            soCaKhongDoi,
            soCaBoQua,
            maGiaoVienChinh,
            maGiaoVienNuocNgoai,
            maTroGiang);
    }

    /// <summary>
    /// Chốt trạng thái ca học theo NGÀY — idempotent, KHÔNG đụng ca "Đã hủy".
    /// <para>Ngày đã qua (trước hôm nay): Chưa diễn ra / Đang diễn ra → Đã hoàn thành.</para>
    /// <para>Ngày còn ở tương lai: Đang diễn ra → Chưa diễn ra.</para>
    /// <para>Ca của CHÍNH HÔM NAY giữ nguyên trạng thái.</para>
    /// </summary>
    public async Task<SettleSessionsOutcome> SettleByDateAsync(
        DateOnly homNay,
        int? maLopHoc,
        CancellationToken cancellationToken)
    {
        var nguon = _dbContext.CaHocs.AsQueryable();

        if (maLopHoc is { } lop)
        {
            nguon = nguon.Where(x => x.MaLopHoc == lop);
        }

        var soCaDaChot = await nguon
            .Where(x => x.NgayHoc < homNay
                        && (x.TrangThai == SessionStatuses.ChuaDienRa
                            || x.TrangThai == SessionStatuses.DangDienRa))
            .ExecuteUpdateAsync(
                s => s.SetProperty(x => x.TrangThai, SessionStatuses.DaHoanThanh),
                cancellationToken);

        var soCaMoLai = await nguon
            .Where(x => x.NgayHoc > homNay
                        && x.TrangThai == SessionStatuses.DangDienRa)
            .ExecuteUpdateAsync(
                s => s.SetProperty(x => x.TrangThai, SessionStatuses.ChuaDienRa),
                cancellationToken);

        return new SettleSessionsOutcome(homNay, soCaDaChot, soCaMoLai)
        {
            MaLopHoc = maLopHoc
        };
    }

    /// <summary>
    /// TỰ CHỐT trạng thái ca học theo ĐỒNG HỒ THỰC — chạy trước mỗi lần đọc danh sách
    /// nên trạng thái luôn đúng mà không cần bấm "chốt" hay chờ job nền:
    /// <list type="bullet">
    ///   <item>Ngày đã qua: Chưa diễn ra / Đang diễn ra → <b>Đã hoàn thành</b>.</item>
    ///   <item>Hôm nay, đang trong khung giờ: Chưa diễn ra → <b>Đang diễn ra</b>.</item>
    ///   <item>Hôm nay, đã qua giờ kết thúc: → <b>Đã hoàn thành</b>.</item>
    /// </list>
    /// KHÔNG bao giờ đụng ca "Đã hủy".
    /// </summary>
    private async Task TuDongChotTrangThaiAsync(CancellationToken cancellationToken)
    {
        var bayGio = DateTime.Now;
        var homNay = DateOnly.FromDateTime(bayGio);
        var gio = TimeOnly.FromDateTime(bayGio);

        // 1) Buổi của những NGÀY TRƯỚC → Đã hoàn thành.
        await _dbContext.CaHocs
            .Where(x => x.NgayHoc < homNay
                        && (x.TrangThai == SessionStatuses.ChuaDienRa
                            || x.TrangThai == SessionStatuses.DangDienRa))
            .ExecuteUpdateAsync(
                s => s.SetProperty(x => x.TrangThai, SessionStatuses.DaHoanThanh),
                cancellationToken);

        // 2) Hôm nay — đang trong khung giờ → Đang diễn ra.
        await _dbContext.CaHocs
            .Where(x => x.NgayHoc == homNay
                        && x.GioBatDau <= gio
                        && gio < x.GioKetThuc
                        && x.TrangThai == SessionStatuses.ChuaDienRa)
            .ExecuteUpdateAsync(
                s => s.SetProperty(x => x.TrangThai, SessionStatuses.DangDienRa),
                cancellationToken);

        // 3) Hôm nay — đã qua giờ kết thúc → Đã hoàn thành.
        await _dbContext.CaHocs
            .Where(x => x.NgayHoc == homNay
                        && x.GioKetThuc <= gio
                        && (x.TrangThai == SessionStatuses.ChuaDienRa
                            || x.TrangThai == SessionStatuses.DangDienRa))
            .ExecuteUpdateAsync(
                s => s.SetProperty(x => x.TrangThai, SessionStatuses.DaHoanThanh),
                cancellationToken);
    }

    /// <summary>
    /// Lớp đã tới NGÀY KHAI GIẢNG thì tự chuyển <c>Chuẩn bị mở</c> → <c>Đang học</c>
    /// (CHỈ tự mở, không tự đóng).
    /// </summary>
    private Task<int> TuDongMoLopAsync(CancellationToken cancellationToken)
    {
        var homNay = DateOnly.FromDateTime(DateTime.Now);

        return _dbContext.LopHocs
            .Where(x => x.TrangThai == ClassStatuses.ChuanBiMo && x.NgayBatDau <= homNay)
            .ExecuteUpdateAsync(
                s => s.SetProperty(x => x.TrangThai, ClassStatuses.DangHoc),
                cancellationToken);
    }

    // ========================================================================
    // GHI
    // ========================================================================
    public async Task<WriteResult> CreateAsync(
        CreateSessionRequest request,
        CancellationToken cancellationToken)
    {
        // Không chỉ định lịch → TỰ chọn theo buổi lẻ/chẵn (2 buổi/tuần).
        var maLichHoc = request.MaLichHoc
                        ?? await TimMaLichHocTheoBuoiAsync(request.MaLopHoc, request.SoBuoi, cancellationToken);

        // Lớp CHƯA có lịch định kỳ cho thứ của buổi này → TỰ TẠO từ chính ca học
        // (phòng + giờ + thứ) để màn "Lịch học tuần" và gợi ý ca học lần sau có dữ liệu.
        maLichHoc ??= await DamBaoLichChoLopTuCaHocAsync(request, cancellationToken);

        var entity = new CaHoc
        {
            MaLopHoc = request.MaLopHoc,
            MaLichHoc = maLichHoc,
            MaPhongHoc = request.MaPhongHoc,
            MaGiaoVienThucTe = TextValue.Required(request.MaGiaoVienThucTe)?.Trim(),
            MaTroGiangThucTe = TextValue.Required(request.MaTroGiangThucTe)?.Trim(),
            NgayHoc = request.NgayHoc,
            GioBatDau = request.GioBatDau,
            // Mỗi buổi cố định 2 tiếng — không cho lệch giờ kết thúc.
            GioKetThuc = request.GioBatDau.AddHours(2),
            NoiDungBaiHoc = await TaoNoiDungBaiHocAsync(request, cancellationToken),
            MaNoiDung = request.MaNoiDung,
            SoBuoi = request.SoBuoi,
            LoaiBuoi = SessionKinds.IsValid(request.LoaiBuoi?.Trim())
                ? request.LoaiBuoi!.Trim()
                : SessionKinds.BuoiHoc,
            TrangThai = SessionStatuses.ChuaDienRa,
            LyDoThayDoi = TextValue.Required(request.LyDoThayDoi)
        };

        _dbContext.CaHocs.Add(entity);

        try
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsConstraintViolation(exception))
        {
            _dbContext.Entry(entity).State = EntityState.Detached;
            return WriteResult.Conflict();
        }

        return WriteResult.Success(entity.MaCaHoc);
    }

    /// <summary>
    /// Bảo đảm lớp có DÒNG LỊCH ĐỊNH KỲ cho một thứ; thiếu thì TỰ TẠO
    /// (copy phòng + giờ của lịch đã có) rồi trả về <c>MaLichHoc</c>.
    /// <para>
    /// Vì sao cần: lớp 2 buổi/tuần nhưng người dùng mới khai 1 lịch → mọi ca của thứ
    /// còn lại có <c>MaLichHoc = NULL</c>, không lọc được theo lịch, màn "Lịch học tuần"
    /// chỉ hiện 1 thời khoá biểu, và form ca học chỉ có 1 lựa chọn lịch.
    /// </para>
    /// </summary>
    private async Task<int> DamBaoLichChoLopAsync(
        int maLopHoc,
        DateOnly ngayBatDau,
        byte thuTrongTuan,
        int maPhongHoc,
        TimeOnly gioBatDau,
        TimeOnly gioKetThuc,
        CancellationToken cancellationToken)
    {
        var coSan = await _dbContext.LichHocs
            .Where(x => x.MaLopHoc == maLopHoc
                        && x.TrangThai != ScheduleStatuses.NgungApDung
                        && x.ThuTrongTuan == thuTrongTuan)
            .OrderBy(x => x.MaLichHoc)
            .Select(x => (int?)x.MaLichHoc)
            .FirstOrDefaultAsync(cancellationToken);

        if (coSan is { } maLichHoc)
        {
            return maLichHoc;
        }

        var moi = new LichHoc
        {
            MaLopHoc = maLopHoc,
            MaPhongHoc = maPhongHoc,
            ThuTrongTuan = thuTrongTuan,
            GioBatDau = gioBatDau,
            GioKetThuc = gioKetThuc,
            NgayApDungTu = ngayBatDau,
            NgayApDungDen = null,
            TrangThai = ScheduleStatuses.HoatDong
        };

        _dbContext.LichHocs.Add(moi);
        await _dbContext.SaveChangesAsync(cancellationToken);

        return moi.MaLichHoc;
    }

    /// <summary>
    /// Lớp CHƯA có dòng lịch định kỳ nào → tạo lịch từ CHÍNH ca học đang lưu
    /// (thứ của ngày học + phòng + giờ). Nhờ vậy sau khi thêm ca đầu tiên,
    /// màn "Lịch học tuần" và gợi ý ca học lần sau có dữ liệu ngay.
    /// </summary>
    private async Task<int?> DamBaoLichChoLopTuCaHocAsync(
        CreateSessionRequest request,
        CancellationToken cancellationToken)
    {
        if (request.MaPhongHoc <= 0)
        {
            return null;
        }

        var ngayBatDauLop = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == request.MaLopHoc)
            .Select(x => (DateOnly?)x.NgayBatDau)
            .FirstOrDefaultAsync(cancellationToken);

        // DateOnly.DayOfWeek: Thứ 2 = 1 … Chủ nhật = 0 → chuẩn hoá về 1..7.
        var thu = (byte)(((int)request.NgayHoc.DayOfWeek + 6) % 7 + 1);
        var gioKetThuc = request.GioBatDau.AddHours(2);

        // Phòng đã bị LỚP KHÁC chiếm thứ + giờ này → KHÔNG tạo lịch (tránh sinh lịch trùng).
        var biChiem = await _dbContext.LichHocs
            .AsNoTracking()
            .AnyAsync(
                x => x.MaPhongHoc == request.MaPhongHoc
                     && x.ThuTrongTuan == thu
                     && x.MaLopHoc != request.MaLopHoc
                     && x.TrangThai != ScheduleStatuses.NgungApDung
                     && x.GioBatDau < gioKetThuc
                     && request.GioBatDau < x.GioKetThuc,
                cancellationToken);

        if (biChiem)
        {
            return null;
        }

        return await DamBaoLichChoLopAsync(
            request.MaLopHoc,
            ngayBatDauLop ?? request.NgayHoc,
            thu,
            request.MaPhongHoc,
            request.GioBatDau,
            gioKetThuc,
            cancellationToken);
    }

    /// <summary>
    /// Lịch định kỳ ứng với BUỔI thứ <paramref name="soBuoi"/> của lớp:
    /// buổi LẺ → lịch của <c>ThuBuoi1</c>, buổi CHẴN → lịch của <c>ThuBuoi2</c>.
    /// Trả về <c>null</c> nếu lớp chưa khai 2 thứ hoặc chưa có lịch tương ứng.
    /// </summary>
    private async Task<int?> TimMaLichHocTheoBuoiAsync(
        int maLopHoc,
        int? soBuoi,
        CancellationToken cancellationToken)
    {
        if (soBuoi is not { } buoi || buoi <= 0)
        {
            return null;
        }

        var lop = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc)
            .Select(x => new { x.ThuBuoi1, x.ThuBuoi2 })
            .FirstOrDefaultAsync(cancellationToken);

        if (lop is null)
        {
            return null;
        }

        var thu = buoi % 2 == 1 ? lop.ThuBuoi1 : lop.ThuBuoi2;

        if (thu is not { } thuCuaBuoi)
        {
            return null;
        }

        return await _dbContext.LichHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc
                        && x.TrangThai != ScheduleStatuses.NgungApDung
                        && x.ThuTrongTuan == thuCuaBuoi)
            .OrderBy(x => x.MaLichHoc)
            .Select(x => (int?)x.MaLichHoc)
            .FirstOrDefaultAsync(cancellationToken);
    }

    /// <summary>
    /// Nội dung ghi vào <c>CaHoc.NoiDungBaiHoc</c> khi TẠO ca học.
    /// <para>
    /// <b>Ưu tiên 1:</b> nếu client gửi <c>noiDungBaiHoc</c> (API vẫn nhận, web cũ còn dùng) → dùng luôn.
    /// </para>
    /// <para>
    /// <b>Ưu tiên 2:</b> suy ra từ syllabus của khóa qua <c>MaNoiDung</c> →
    /// "Buổi N — Tiêu đề". Nhờ vậy WinForms đã bỏ ô nhập tay mà lưới "Ca học thực tế"
    /// vẫn hiển thị đúng nội dung buổi học.
    /// </para>
    /// <para>
    /// Không có cả hai (ca phát sinh ngoài khung) → NULL.
    /// </para>
    /// </summary>
    private async Task<string?> TaoNoiDungBaiHocAsync(
        CreateSessionRequest request,
        CancellationToken cancellationToken)
    {
        var tuClient = TextValue.Required(request.NoiDungBaiHoc);

        if (!string.IsNullOrWhiteSpace(tuClient))
        {
            return tuClient.Trim();
        }

        if (request.MaNoiDung is not { } maNoiDung)
        {
            return null;
        }

        var nd = await _dbContext.NoiDungBaiHocs
            .AsNoTracking()
            .Where(x => x.MaNoiDung == maNoiDung)
            .Select(x => new { x.SoBuoi, x.TieuDe })
            .FirstOrDefaultAsync(cancellationToken);

        if (nd is null)
        {
            return null;
        }

        return TaoNoiDungBuoi(request.SoBuoi ?? nd.SoBuoi, nd.TieuDe);
    }

    public async Task<WriteOutcome> UpdateAsync(
        int maCaHoc,
        UpdateSessionRequest changes,
        CancellationToken cancellationToken)
    {
        var entity = await _dbContext.CaHocs
            .FirstOrDefaultAsync(x => x.MaCaHoc == maCaHoc, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        if (changes.MaPhongHoc is not null)
        {
            entity.MaPhongHoc = changes.MaPhongHoc.Value;
        }

        // Cho phép BỎ TRỐNG giáo viên/trợ giảng bằng chuỗi rỗng.
        if (changes.MaGiaoVienThucTe is not null)
        {
            entity.MaGiaoVienThucTe = TextValue.Required(changes.MaGiaoVienThucTe)?.Trim();
        }

        if (changes.MaTroGiangThucTe is not null)
        {
            entity.MaTroGiangThucTe = TextValue.Required(changes.MaTroGiangThucTe)?.Trim();
        }

        if (changes.NgayHoc is not null)
        {
            entity.NgayHoc = changes.NgayHoc.Value;
        }

        if (changes.GioBatDau is not null)
        {
            entity.GioBatDau = changes.GioBatDau.Value;
            // Mỗi buổi cố định 2 tiếng → giờ kết thúc luôn suy ra từ giờ bắt đầu.
            entity.GioKetThuc = changes.GioBatDau.Value.AddHours(2);
        }
        else if (changes.GioKetThuc is not null)
        {
            entity.GioKetThuc = entity.GioBatDau.AddHours(2);
        }

        if (changes.NoiDungBaiHoc is not null)
        {
            entity.NoiDungBaiHoc = TextValue.Required(changes.NoiDungBaiHoc);
        }

        if (!string.IsNullOrWhiteSpace(changes.LoaiBuoi))
        {
            var loaiBuoi = changes.LoaiBuoi.Trim();

            if (SessionKinds.IsValid(loaiBuoi))
            {
                entity.LoaiBuoi = loaiBuoi;
            }
        }

        if (changes.LyDoThayDoi is not null)
        {
            entity.LyDoThayDoi = TextValue.Required(changes.LyDoThayDoi);
        }

        try
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsConstraintViolation(exception))
        {
            return WriteOutcome.Conflict;
        }

        return WriteOutcome.Success;
    }

    public async Task<WriteOutcome> UpdateStatusAsync(
        int maCaHoc,
        string trangThai,
        CancellationToken cancellationToken)
    {
        var entity = await _dbContext.CaHocs
            .FirstOrDefaultAsync(x => x.MaCaHoc == maCaHoc, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        entity.TrangThai = trangThai;

        await _dbContext.SaveChangesAsync(cancellationToken);

        return WriteOutcome.Success;
    }

    public async Task<WriteOutcome> DeleteAsync(int maCaHoc, CancellationToken cancellationToken)
    {
        var entity = await _dbContext.CaHocs
            .FirstOrDefaultAsync(x => x.MaCaHoc == maCaHoc, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        _dbContext.CaHocs.Remove(entity);

        try
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsConstraintViolation(exception))
        {
            return WriteOutcome.Conflict;
        }

        return WriteOutcome.Success;
    }

    // ========================================================================
    // TẠO HÀNG LOẠT TỪ LỊCH ĐỊNH KỲ — KHUNG CỐ ĐỊNH 20 BUỔI / 10 TUẦN
    // ========================================================================

    /// <summary>Số buổi MẶC ĐỊNH khi khóa chưa khai <c>SoBuoi</c>: 10 tuần × 2 buổi.</summary>
    public const int SoBuoiCoDinh = 20;

    public async Task<GenerateOutcome> GenerateSessionsAsync(
        int maLichHoc,
        bool boQuaThieuNoiDung,
        CancellationToken cancellationToken)
    {
        // EnableRetryOnFailure cấm BeginTransaction trực tiếp -> phải bọc ExecutionStrategy.
        var strategy = _dbContext.Database.CreateExecutionStrategy();

        return await strategy.ExecuteAsync(
            () => GenerateCoreAsync(maLichHoc, boQuaThieuNoiDung, cancellationToken));
    }

    /// <summary>
    /// Gợi ý toàn bộ thông tin cho ca kế tiếp của lớp theo lịch định kỳ:
    /// buổi thứ mấy, ngày, giờ, phòng, giáo viên, trợ giảng, nội dung, loại buổi.
    /// </summary>
    public async Task<SessionSuggestionDto?> GetSuggestionAsync(
        int maLopHoc,
        int? maLichHoc,
        CancellationToken cancellationToken)
    {
        // Lịch định kỳ ĐANG ÁP DỤNG của lớp — lớp 2 buổi/tuần nên thường có 2 dòng.
        var lichCuaLop = await _dbContext.LichHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc && x.TrangThai != ScheduleStatuses.NgungApDung)
            .OrderBy(x => x.ThuTrongTuan)
            .Select(x => new { x.MaLichHoc, x.MaPhongHoc, x.ThuTrongTuan, x.GioBatDau, x.GioKetThuc })
            .ToListAsync(cancellationToken);

        var lop = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc)
            .Select(x => new
            {
                x.MaLopHoc,
                x.MaKhoaHoc,
                x.NgayBatDau,
                x.ThuBuoi1,
                x.ThuBuoi2,
                x.GioBatDau,
                x.GioKetThuc,
                SoBuoiKhoaHoc = x.KhoaHoc.SoBuoi
            })
            .FirstOrDefaultAsync(cancellationToken);

        if (lop is null)
        {
            return null;
        }

        var soBuoiToiDa = lop.SoBuoiKhoaHoc > 0 ? lop.SoBuoiKhoaHoc : SoBuoiCoDinh;

        var caDaCo = await _dbContext.CaHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc && x.TrangThai != SessionStatuses.DaHuy)
            .Select(x => new { x.NgayHoc, x.SoBuoi })
            .ToListAsync(cancellationToken);

        // Buổi kế tiếp = số buổi lớn nhất đã sinh + 1.
        var soBuoiKeTiep = caDaCo
            .Where(x => x.SoBuoi is not null)
            .Select(x => x.SoBuoi!.Value)
            .DefaultIfEmpty(0)
            .Max() + 1;

        // QUY ƯỚC LỚP 2 BUỔI/TUẦN — buổi LẺ rơi vào "Thứ buổi 1", buổi CHẴN vào "Thứ buổi 2".
        // Trước đây chỉ dùng thứ của 1 lịch nên buổi 2, 4, 6… bị dồn hết về Thứ buổi 1
        // (cách nhau đúng 7 ngày) — đó là lỗi "lớp có Thứ 2 & Thứ 4 mà chỉ ra Thứ 2".
        var laBuoiLe = soBuoiKeTiep % 2 == 1;
        var thuMongMuon = laBuoiLe ? lop.ThuBuoi1 : lop.ThuBuoi2;

        // Lớp khai 2 thứ nhưng mới có 1 DÒNG LỊCH → tự tạo dòng còn thiếu (copy phòng + giờ)
        // để ca học gắn đúng lịch định kỳ của thứ đó thay vì để MaLichHoc = NULL.
        if (lichCuaLop.Count > 0
            && thuMongMuon is { } thuCanCo
            && lichCuaLop.All(x => x.ThuTrongTuan != thuCanCo))
        {
            var mau = lichCuaLop.OrderBy(x => x.MaLichHoc).First();

            await DamBaoLichChoLopAsync(
                maLopHoc, lop.NgayBatDau, thuCanCo, mau.MaPhongHoc, mau.GioBatDau, mau.GioKetThuc, cancellationToken);

            lichCuaLop = await _dbContext.LichHocs
                .AsNoTracking()
                .Where(x => x.MaLopHoc == maLopHoc && x.TrangThai != ScheduleStatuses.NgungApDung)
                .OrderBy(x => x.ThuTrongTuan)
                .Select(x => new { x.MaLichHoc, x.MaPhongHoc, x.ThuTrongTuan, x.GioBatDau, x.GioKetThuc })
                .ToListAsync(cancellationToken);
        }

        // Chọn lịch: lịch đúng THỨ mong muốn → lịch client chỉ định → lịch đầu tiên của lớp.
        var lich = (thuMongMuon is { } thu
                        ? lichCuaLop.FirstOrDefault(x => x.ThuTrongTuan == thu)
                        : null)
                   ?? (maLichHoc is { } id ? lichCuaLop.FirstOrDefault(x => x.MaLichHoc == id) : null)
                   ?? lichCuaLop.FirstOrDefault();

        // Lớp CHƯA khai lịch định kỳ nào (hoặc client chỉ định lịch không thuộc lớp):
        // vẫn trả gợi ý suy ra từ THÔNG TIN LỚP để thêm được ca học đầu tiên.
        // MaLichHoc = null → lúc lưu, ca học sẽ tự tạo dòng lịch định kỳ.
        if (lich is null && lichCuaLop.Count > 0 && maLichHoc is not null)
        {
            return null; // client chỉ định lịch sai → báo không tìm thấy
        }

        var thuCuaCa = thuMongMuon ?? lich?.ThuTrongTuan ?? lop.ThuBuoi1 ?? lop.ThuBuoi2;

        if (thuCuaCa is not { } thuChot)
        {
            return null; // lớp chưa khai thứ nào → không thể suy ra ngày học
        }

        // Phòng + giờ: lịch định kỳ → thông tin lớp → ca học gần nhất của lớp.
        var maPhongHoc = lich?.MaPhongHoc
                         ?? await _dbContext.CaHocs
                             .AsNoTracking()
                             .Where(x => x.MaLopHoc == maLopHoc)
                             .OrderByDescending(x => x.NgayHoc)
                             .Select(x => (int?)x.MaPhongHoc)
                             .FirstOrDefaultAsync(cancellationToken)
                         ?? 0;

        var gioBatDau = lich?.GioBatDau ?? lop.GioBatDau ?? new TimeOnly(18, 0);
        var gioKetThuc = lich?.GioKetThuc ?? lop.GioKetThuc ?? gioBatDau.AddHours(2);

        // Ngày kế tiếp: sau buổi cuối cùng (hoặc từ ngày bắt đầu lớp) đúng THỨ của buổi đó.
        var moc = caDaCo.Count == 0
            ? lop.NgayBatDau.AddDays(-1)
            : caDaCo.Max(x => x.NgayHoc);

        var ngayHoc = TimNgayDauTien(moc.AddDays(1), (byte)thuChot);

        // Phòng + tên phòng (lịch định kỳ → ca gần nhất → chưa xác định).
        var phong = maPhongHoc <= 0
            ? null
            : await _dbContext.PhongHocs
                .AsNoTracking()
                .Where(x => x.MaPhongHoc == maPhongHoc)
                .Select(x => x.TenPhong)
                .FirstOrDefaultAsync(cancellationToken);

        // Phân công: GV chính / GV nước ngoài / trợ giảng đang hiệu lực.
        var phanCong = await _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc
                        && x.TrangThai == AssignmentStatuses.DangPhanCong
                        && x.MaGiaoVien != null)
            .OrderByDescending(x => x.MaPhanCong)
            .Select(x => new { x.MaGiaoVien, x.VaiTroPhanCong })
            .ToListAsync(cancellationToken);

        var maGiaoVienChinh = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.GiaoVienChinh)?.MaGiaoVien;
        var maGiaoVienNuocNgoai = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.GiaoVienNuocNgoai)?.MaGiaoVien;
        var maTroGiang = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.TroGiang)?.MaGiaoVien;

        // Quy ước: buổi LẺ (đầu tuần) → giáo viên nước ngoài; buổi CHẴN → giáo viên chính (Việt).
        // `laBuoiLe` đã tính ở trên (dùng chung cho cả việc chọn thứ lẫn chọn giáo viên).
        var maGiaoVien = laBuoiLe
            ? maGiaoVienNuocNgoai ?? maGiaoVienChinh
            : maGiaoVienChinh ?? maGiaoVienNuocNgoai;

        // Syllabus của buổi kế tiếp.
        var noiDung = await _dbContext.NoiDungBaiHocs
            .AsNoTracking()
            .Where(x => x.MaKhoaHoc == lop.MaKhoaHoc && x.SoBuoi == soBuoiKeTiep)
            .Select(x => new { x.MaNoiDung, x.TieuDe, x.LoaiBuoi })
            .FirstOrDefaultAsync(cancellationToken);

        var tenGiaoVien = maGiaoVien is null
            ? null
            : await _dbContext.GiaoViens
                .AsNoTracking()
                .Where(x => x.MaGiaoVien == maGiaoVien)
                .Select(x => x.HoTen)
                .FirstOrDefaultAsync(cancellationToken);

        var tenTroGiang = maTroGiang is null
            ? null
            : await _dbContext.GiaoViens
                .AsNoTracking()
                .Where(x => x.MaGiaoVien == maTroGiang)
                .Select(x => x.HoTen)
                .FirstOrDefaultAsync(cancellationToken);

        var canhBao = soBuoiKeTiep > soBuoiToiDa
            ? $"Lớp đã sinh đủ {soBuoiToiDa} buổi của khóa."
            : lich is null
                ? "Lớp chưa khai lịch định kỳ nào. Cứ chọn phòng rồi Lưu — "
                  + "hệ thống sẽ tự tạo lịch định kỳ cho thứ này của lớp."
                : noiDung is null
                    ? $"Khóa học chưa có nội dung cho buổi {soBuoiKeTiep}."
                    : null;

        return new SessionSuggestionDto
        {
            MaLopHoc = maLopHoc,
            MaLichHoc = lich?.MaLichHoc,
            SoBuoi = soBuoiKeTiep,
            NgayHoc = ngayHoc,
            GioBatDau = gioBatDau,
            GioKetThuc = gioKetThuc,
            MaPhongHoc = maPhongHoc,
            TenPhong = phong ?? string.Empty,
            MaGiaoVienThucTe = maGiaoVien,
            TenGiaoVienThucTe = tenGiaoVien,
            MaTroGiangThucTe = maTroGiang,
            TenTroGiangThucTe = tenTroGiang,
            MaNoiDung = noiDung?.MaNoiDung,
            TieuDeBaiHoc = noiDung?.TieuDe,
            NoiDungBaiHoc = TaoNoiDungBuoi(soBuoiKeTiep, noiDung?.TieuDe),
            LoaiBuoi = SessionKinds.IsValid(noiDung?.LoaiBuoi) ? noiDung!.LoaiBuoi : SessionKinds.BuoiHoc,
            CanhBao = canhBao
        };
    }

    /// <summary>
    /// Đồng bộ NỘI DUNG + LOẠI BUỔI từ syllabus hiện tại cho các ca CHƯA DIỄN RA
    /// của mọi lớp thuộc khóa. Trả về số ca đã thay đổi.
    /// </summary>
    public async Task<int> SyncLessonContentsAsync(int maKhoaHoc, CancellationToken cancellationToken)
    {
        var noiDung = await _dbContext.NoiDungBaiHocs
            .AsNoTracking()
            .Where(x => x.MaKhoaHoc == maKhoaHoc)
            .Select(x => new { x.MaNoiDung, x.SoBuoi, x.TieuDe, x.LoaiBuoi })
            .ToListAsync(cancellationToken);

        if (noiDung.Count == 0)
        {
            return 0;
        }

        var theoBuoi = noiDung.ToDictionary(x => x.SoBuoi);

        var caHocs = await _dbContext.CaHocs
            .Where(x => x.LopHoc.MaKhoaHoc == maKhoaHoc
                        && x.TrangThai == SessionStatuses.ChuaDienRa
                        && x.SoBuoi != null)
            .ToListAsync(cancellationToken);

        var soCapNhat = 0;

        foreach (var ca in caHocs)
        {
            if (!theoBuoi.TryGetValue(ca.SoBuoi!.Value, out var nd))
            {
                continue;
            }

            var noiDungMoi = TaoNoiDungBuoi(nd.SoBuoi, nd.TieuDe);
            var loaiMoi = SessionKinds.IsValid(nd.LoaiBuoi) ? nd.LoaiBuoi : SessionKinds.BuoiHoc;

            if (ca.MaNoiDung == nd.MaNoiDung
                && string.Equals(ca.NoiDungBaiHoc, noiDungMoi, StringComparison.Ordinal)
                && string.Equals(ca.LoaiBuoi, loaiMoi, StringComparison.Ordinal))
            {
                continue;
            }

            ca.MaNoiDung = nd.MaNoiDung;
            ca.NoiDungBaiHoc = noiDungMoi;
            ca.LoaiBuoi = loaiMoi;
            soCapNhat++;
        }

        if (soCapNhat > 0)
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }

        return soCapNhat;
    }

    /// <summary>
    /// Sinh ĐÚNG 20 buổi cho lớp của lịch <paramref name="maLichHoc"/>:
    /// <list type="number">
    ///   <item>Lấy 2 lịch định kỳ của lớp (2 thứ khác nhau) → buổi lẻ / buổi chẵn.</item>
    ///   <item>Buổi 1 bắt đầu từ <c>LopHoc.NgayBatDau</c>, mỗi tuần 2 buổi.</item>
    ///   <item>Buổi nào rơi vào KỲ NGHỈ (<c>NgayLe.Ngay … NgayLe.DenNgay</c>) thì dời +7 ngày
    ///         VÀ dời toàn bộ buổi phía sau để luôn giữ 2 buổi/tuần.</item>
    ///   <item>Buổi thứ i lấy nội dung <c>NoiDungBaiHoc</c> có <c>SoBuoi = i</c> của khóa.</item>
    ///   <item>Cuối cùng cập nhật <c>LopHoc.NgayKetThucDuKien</c> = ngày buổi 20.</item>
    /// </list>
    /// </summary>
    private async Task<GenerateOutcome> GenerateCoreAsync(
        int maLichHoc,
        bool boQuaThieuNoiDung,
        CancellationToken cancellationToken)
    {
        var lichGoc = await _dbContext.LichHocs
            .AsNoTracking()
            .Where(x => x.MaLichHoc == maLichHoc)
            .Select(x => new { x.MaLichHoc, x.MaLopHoc })
            .FirstOrDefaultAsync(cancellationToken);

        if (lichGoc is null)
        {
            return new GenerateOutcome(false, maLichHoc, default, default, null, null, 0, [], [], []);
        }

        var lop = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == lichGoc.MaLopHoc)
            .Select(x => new
            {
                x.MaLopHoc,
                x.MaKhoaHoc,
                x.NgayBatDau,
                x.ThuBuoi1,
                x.ThuBuoi2,
                x.GioBatDau,
                x.GioKetThuc,
                // Số buổi lấy từ KHÓA HỌC — nguồn duy nhất, không cố định 20.
                SoBuoiKhoaHoc = x.KhoaHoc.SoBuoi
            })
            .FirstOrDefaultAsync(cancellationToken);

        if (lop is null)
        {
            return new GenerateOutcome(false, maLichHoc, default, default, null, null, 0, [], [], []);
        }

        // Lịch định kỳ của lớp (nguồn PHÒNG HỌC + dự phòng thứ/giờ).
        var lichCuaLop = await _dbContext.LichHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == lop.MaLopHoc && x.TrangThai != ScheduleStatuses.NgungApDung)
            .OrderBy(x => x.ThuTrongTuan)
            .Select(x => new
            {
                x.MaLichHoc,
                x.MaPhongHoc,
                x.ThuTrongTuan,
                x.GioBatDau,
                x.GioKetThuc
            })
            .ToListAsync(cancellationToken);

        // Thứ học: ƯU TIÊN 2 thứ khai báo trên lớp; chưa có thì lấy từ Lịch học tuần.
        byte? thu1 = lop.ThuBuoi1;
        byte? thu2 = lop.ThuBuoi2;

        if (thu1 is null || thu2 is null)
        {
            if (lichCuaLop.Count < 2)
            {
                return new GenerateOutcome(
                    true, maLichHoc, lop.NgayBatDau, lop.NgayBatDau, null, null, 0, [], [], [])
                {
                    Loi = "Lớp chưa khai báo 2 thứ học. Hãy vào Lớp học → Sửa lớp để chọn "
                          + "Thứ buổi 1 / Thứ buổi 2 trước khi sinh buổi."
                };
            }

            thu1 = lichCuaLop[0].ThuTrongTuan;
            thu2 = lichCuaLop[1].ThuTrongTuan;
        }

        // Sắp xếp để buổi 1 luôn là thứ sớm hơn trong tuần.
        if (thu1 > thu2)
        {
            (thu1, thu2) = (thu2, thu1);
        }

        // Giờ học: ưu tiên giờ của lớp, chưa có thì lấy của lịch, cuối cùng 18:00.
        var gioBatDau = lop.GioBatDau
                        ?? lichCuaLop.FirstOrDefault()?.GioBatDau
                        ?? new TimeOnly(18, 0);

        // MỖI BUỔI CỐ ĐỊNH 2 GIỜ → giờ kết thúc luôn = giờ bắt đầu + 2 giờ.
        var gioKetThuc = gioBatDau.AddHours(2);

        // Phòng học: lịch của lớp → lịch bất kỳ → phòng đầu tiên trong hệ thống.
        var maPhongHoc = lichCuaLop.FirstOrDefault()?.MaPhongHoc
                         ?? await _dbContext.PhongHocs
                             .AsNoTracking()
                             .OrderBy(x => x.MaPhongHoc)
                             .Select(x => (int?)x.MaPhongHoc)
                             .FirstOrDefaultAsync(cancellationToken);

        if (maPhongHoc is null)
        {
            return new GenerateOutcome(
                true, maLichHoc, lop.NgayBatDau, lop.NgayBatDau, null, null, 0, [], [], [])
            {
                Loi = "Hệ thống chưa có phòng học nào. Hãy tạo ít nhất 1 phòng trước khi sinh buổi."
            };
        }

        var maLichLe = await DamBaoLichChoLopAsync(
            lop.MaLopHoc, lop.NgayBatDau, thu1!.Value, maPhongHoc.Value, gioBatDau, gioKetThuc, cancellationToken);

        var maLichChan = await DamBaoLichChoLopAsync(
            lop.MaLopHoc, lop.NgayBatDau, thu2!.Value, maPhongHoc.Value, gioBatDau, gioKetThuc, cancellationToken);

        // Kỳ nghỉ (để dời buổi). Mỗi dòng là 1 KHOẢNG: DenNgay = null → nghỉ 1 ngày.
        var kyNghi = await _dbContext.NgayLes
            .AsNoTracking()
            .Select(x => new { x.Ngay, x.DenNgay })
            .ToListAsync(cancellationToken);

        bool LaNgayNghi(DateOnly ngay)
            => kyNghi.Any(k => ngay >= k.Ngay && ngay <= (k.DenNgay ?? k.Ngay));

        // Nội dung từng buổi của khóa (kèm loại buổi: học / thi).
        var noiDung = await _dbContext.NoiDungBaiHocs
            .AsNoTracking()
            .Where(x => x.MaKhoaHoc == lop.MaKhoaHoc)
            .Select(x => new { x.MaNoiDung, x.SoBuoi, x.TieuDe, x.LoaiBuoi })
            .ToDictionaryAsync(x => x.SoBuoi, x => x, cancellationToken);

        // Số buổi phải sinh = số buổi của KHÓA HỌC (fallback 20 nếu khóa chưa khai).
        var soBuoiCanSinh = lop.SoBuoiKhoaHoc > 0 ? lop.SoBuoiKhoaHoc : SoBuoiCoDinh;

        // CHẶN khi syllabus còn thiếu buổi: sinh ca trống nội dung rất khó sửa về sau.
        if (!boQuaThieuNoiDung)
        {
            var thieu = Enumerable.Range(1, soBuoiCanSinh)
                .Where(buoi => !noiDung.ContainsKey(buoi)
                               || string.IsNullOrWhiteSpace(noiDung[buoi].TieuDe))
                .ToList();

            if (thieu.Count > 0)
            {
                return new GenerateOutcome(
                    true, maLichHoc, lop.NgayBatDau, lop.NgayBatDau, null, null, 0, [], [], [])
                {
                    Loi = $"Khóa học còn {thieu.Count}/{soBuoiCanSinh} buổi CHƯA có nội dung "
                          + $"(buổi {string.Join(", ", thieu.Take(10))}{(thieu.Count > 10 ? "…" : string.Empty)}). "
                          + "Hãy nhập ở Chương trình học → \"Nội dung 20 buổi\" trước khi sinh ca, "
                          + "hoặc xác nhận vẫn sinh (các buổi đó sẽ trống nội dung)."
                };
            }
        }

        // Giáo viên chính / giáo viên nước ngoài / trợ giảng đang được phân công.
        var phanCong = await _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .Where(x => x.MaLopHoc == lop.MaLopHoc
                        && x.TrangThai == AssignmentStatuses.DangPhanCong
                        && x.MaGiaoVien != null)
            .OrderByDescending(x => x.MaPhanCong)
            .Select(x => new { x.MaGiaoVien, x.VaiTroPhanCong })
            .ToListAsync(cancellationToken);

        var maGiaoVienChinh = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.GiaoVienChinh)?.MaGiaoVien;
        var maGiaoVienNuocNgoai = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.GiaoVienNuocNgoai)?.MaGiaoVien;
        var maTroGiang = phanCong
            .FirstOrDefault(x => x.VaiTroPhanCong == AssignmentRoles.TroGiang)?.MaGiaoVien;

        // Ngày đã có ca của lớp (sinh lại không tạo trùng).
        var ngayDaCoSet = (await _dbContext.CaHocs
                .AsNoTracking()
                .Where(x => x.MaLopHoc == lop.MaLopHoc)
                .Select(x => x.NgayHoc)
                .ToListAsync(cancellationToken))
            .ToHashSet();

        // Ca học đã chiếm phòng (kiểm tra xung đột phòng).
        var caTheoPhong = await _dbContext.CaHocs
            .AsNoTracking()
            .Where(x => x.MaPhongHoc == maPhongHoc.Value
                        && x.TrangThai != SessionStatuses.DaHuy)
            .Select(x => new
            {
                x.NgayHoc,
                x.GioBatDau,
                x.GioKetThuc,
                MaLop = x.LopHoc.MaLop,
                TenLop = x.LopHoc.TenLop
            })
            .ToListAsync(cancellationToken);

        var ngayTao = new List<DateOnly>();
        var ngayBoQua = new List<DateOnly>();
        var ngayXungDot = new List<GenerateConflict>();

        var ngayBuoiDau = TimNgayDauTien(lop.NgayBatDau, thu1!.Value);
        var doLechThu = ((int)thu2!.Value - (int)thu1.Value + 7) % 7;

        // Số ngày phải dời thêm do trùng ngày lễ (cộng dồn cho mọi buổi phía sau).
        var soNgayDoi = 0;

        for (var buoi = 1; buoi <= soBuoiCanSinh; buoi++)
        {
            var laBuoiLe = buoi % 2 == 1;

            var tuan = (buoi - 1) / 2;
            var lechTrongTuan = laBuoiLe ? 0 : doLechThu;

            var ngay = ngayBuoiDau.AddDays(tuan * 7 + lechTrongTuan + soNgayDoi);

            // Dời nếu rơi vào kỳ nghỉ (mỗi lần +7 ngày → vẫn đúng thứ;
            // lặp nếu tuần sau vẫn còn trong kỳ nghỉ dài như Tết).
            while (LaNgayNghi(ngay))
            {
                ngay = ngay.AddDays(7);
                soNgayDoi += 7;
                ngayXungDot.Add(new GenerateConflict(
                    ngay.AddDays(-7),
                    $"Buổi {buoi} trùng ngày lễ → dời sang {ngay:dd/MM/yyyy}."));
            }

            if (ngayDaCoSet.Contains(ngay))
            {
                ngayBoQua.Add(ngay);
                continue;
            }

            var caChiemPhong = caTheoPhong.FirstOrDefault(
                x => x.NgayHoc == ngay
                     && x.GioBatDau < gioKetThuc
                     && gioBatDau < x.GioKetThuc);

            if (caChiemPhong is not null)
            {
                ngayXungDot.Add(new GenerateConflict(
                    ngay,
                    $"Phòng đã bị lớp {caChiemPhong.MaLop} — {caChiemPhong.TenLop} chiếm "
                    + $"({caChiemPhong.GioBatDau:HH\\:mm}–{caChiemPhong.GioKetThuc:HH\\:mm}) → đổi phòng hoặc đổi giờ."));
                continue;
            }

            noiDung.TryGetValue(buoi, out var nd);

            // QUY ƯỚC LỚP 2 BUỔI/TUẦN:
            //   buổi ĐẦU TUẦN (thứ nhỏ hơn) → giáo viên nước ngoài;
            //   buổi còn lại            → giáo viên chính (người Việt).
            var maGiaoVienBuoi = laBuoiLe
                ? maGiaoVienNuocNgoai ?? maGiaoVienChinh
                : maGiaoVienChinh ?? maGiaoVienNuocNgoai;

            _dbContext.CaHocs.Add(new CaHoc
            {
                MaLopHoc = lop.MaLopHoc,
                MaLichHoc = laBuoiLe ? maLichLe : maLichChan,
                MaPhongHoc = maPhongHoc.Value,
                NgayHoc = ngay,
                GioBatDau = gioBatDau,
                GioKetThuc = gioKetThuc,
                MaGiaoVienThucTe = maGiaoVienBuoi,
                MaTroGiangThucTe = maTroGiang,
                MaNoiDung = nd?.MaNoiDung,
                NoiDungBaiHoc = TaoNoiDungBuoi(buoi, nd?.TieuDe),
                SoBuoi = buoi,
                LoaiBuoi = SessionKinds.IsValid(nd?.LoaiBuoi) ? nd!.LoaiBuoi : SessionKinds.BuoiHoc,
                TrangThai = SessionStatuses.ChuaDienRa,
                LyDoThayDoi = null
            });

            ngayTao.Add(ngay);
        }

        // Ngày kết thúc lớp = ngày của buổi cuối cùng trong khung 20 buổi.
        var ngayKetThuc = ngayTao.Count > 0            ? ngayTao.Max()
            : ngayBuoiDau.AddDays(9 * 7 + doLechThu + soNgayDoi);

        var lopEntity = await _dbContext.LopHocs
            .FirstOrDefaultAsync(x => x.MaLopHoc == lop.MaLopHoc, cancellationToken);

        if (lopEntity is not null)
        {
            lopEntity.NgayKetThucDuKien = ngayKetThuc;
        }

        if (ngayTao.Count > 0 || lopEntity is not null)
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }

        return new GenerateOutcome(
            true,
            maLichHoc,
            ngayBuoiDau,
            ngayKetThuc,
            ngayBuoiDau,
            ngayKetThuc,
            SoBuoiCoDinh,
            ngayTao,
            ngayBoQua,
            ngayXungDot);
    }

    /// <summary>Ngày đầu tiên ≥ <paramref name="tuNgay"/> rơi vào <paramref name="thu"/> (1 = Thứ Hai … 7 = CN).</summary>
    private static DateOnly TimNgayDauTien(DateOnly tuNgay, byte thu)    {
        var dow = tuNgay.DayOfWeek == DayOfWeek.Sunday ? 7 : (int)tuNgay.DayOfWeek;
        var lech = ((int)thu - dow + 7) % 7;

        return tuNgay.AddDays(lech);
    }

    /// <summary>DateOnly.DayOfWeek: Chủ Nhật = 0 → quy đổi sang 1..7 với Thứ Hai = 1.</summary>
    private static bool MatchesWeekday(DateOnly ngay, byte thuTrongTuan)
    {
        var dow = ngay.DayOfWeek == DayOfWeek.Sunday ? 7 : (int)ngay.DayOfWeek;

        return dow == thuTrongTuan;
    }

    /// <summary>
    /// Nội dung buổi học ghi vào <c>CaHoc.NoiDungBaiHoc</c> dạng "Buổi N — Tiêu đề".
    /// <para>
    /// Dữ liệu seed cũ có tiêu đề đã kèm sẵn tiền tố "Buổi N — " nên phải bỏ đi
    /// để tránh lặp thành "Buổi 1 — Buổi 1 — …".
    /// </para>
    /// </summary>
    private static string TaoNoiDungBuoi(int buoi, string? tieuDe)
    {
        if (string.IsNullOrWhiteSpace(tieuDe))
        {
            return $"Buổi {buoi}";
        }

        var tieuDeSach = tieuDe.Trim();
        var tienTo = $"Buổi {buoi} — ";

        if (tieuDeSach.StartsWith(tienTo, StringComparison.OrdinalIgnoreCase))
        {
            tieuDeSach = tieuDeSach[tienTo.Length..].Trim();
        }

        return tieuDeSach.Length == 0 ? $"Buổi {buoi}" : $"Buổi {buoi} — {tieuDeSach}";
    }

    private static IQueryable<SessionListItemDto> ProjectList(IQueryable<CaHoc> source)
        => source.Select(x => new SessionListItemDto
        {
            MaCaHoc = x.MaCaHoc,
            MaLopHoc = x.MaLopHoc,
            MaLop = x.LopHoc.MaLop,
            TenLop = x.LopHoc.TenLop,
            MaKhoaHoc = x.LopHoc.MaKhoaHoc,
            TenKhoaHoc = x.LopHoc.KhoaHoc.TenKhoaHoc,
            MaLichHoc = x.MaLichHoc,
            MaPhongHoc = x.MaPhongHoc,
            MaPhong = x.PhongHoc.MaPhong,
            TenPhong = x.PhongHoc.TenPhong,
            MaGiaoVienThucTe = x.MaGiaoVienThucTe,
            TenGiaoVienThucTe = x.GiaoVienThucTe != null ? x.GiaoVienThucTe.HoTen : null,
            MaTroGiangThucTe = x.MaTroGiangThucTe,
            TenTroGiangThucTe = x.TroGiangThucTe != null ? x.TroGiangThucTe.HoTen : null,
            NgayHoc = x.NgayHoc,
            GioBatDau = x.GioBatDau,
            GioKetThuc = x.GioKetThuc,
            NoiDungBaiHoc = x.NoiDungBaiHoc,
            SoBuoi = x.SoBuoi,
            LoaiBuoi = x.LoaiBuoi,
            TrangThai = x.TrangThai,
            LyDoThayDoi = x.LyDoThayDoi,
            SoDiemDanh = x.DiemDanhs.Count()
        });
}
