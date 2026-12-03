using LanguageCenter.Application.Abstractions;
using LanguageCenter.Application.Classes.Models;
using LanguageCenter.Application.Common;
using LanguageCenter.Domain.Constants;
using LanguageCenter.Domain.Entities;
using LanguageCenter.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LanguageCenter.Infrastructure.Persistence;

/// <inheritdoc cref="IClassStore"/>
public sealed class ClassStore : IClassStore
{
    private readonly AppDbContext _dbContext;

    public ClassStore(AppDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task<PagedResult<ClassListItemDto>> ListAsync(
        ClassListQuery query,
        CancellationToken cancellationToken)
    {
        // Lớp đã tới ngày khai giảng thì tự mở → danh sách không còn hiện "Chuẩn bị mở".
        await TuDongMoLopAsync(cancellationToken);

        var source = _dbContext.LopHocs.AsNoTracking();

        if (query.MaKhoaHoc is { } maKhoaHoc)
        {
            source = source.Where(x => x.MaKhoaHoc == maKhoaHoc);
        }

        if (!string.IsNullOrWhiteSpace(query.TrangThai))
        {
            var trangThai = query.TrangThai.Trim();
            source = source.Where(x => x.TrangThai == trangThai);
        }

        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var search = query.Search.Trim();
            source = source.Where(x => x.MaLop.Contains(search) || x.TenLop.Contains(search));
        }

        var totalItems = await source.CountAsync(cancellationToken);

        var items = await source
            // MỚI NHẤT LÊN ĐẦU: lớp vừa tạo có MaLopHoc lớn nhất.
            .OrderByDescending(x => x.MaLopHoc)
            .Skip(query.Skip)
            .Take(query.Take)
            .Select(x => new ClassListItemDto
            {
                MaLopHoc = x.MaLopHoc,
                MaLop = x.MaLop,
                TenLop = x.TenLop,
                MaKhoaHoc = x.MaKhoaHoc,
                TenKhoaHoc = x.KhoaHoc.TenKhoaHoc,
                MaNhanVienHocVu = x.MaNhanVienHocVu,
                TenNhanVienHocVu = x.NhanVienHocVu.HoTen,
                NgayBatDau = x.NgayBatDau,
                NgayKetThucDuKien = x.NgayKetThucDuKien,
                NgayKetThucThucTe = x.NgayKetThucThucTe,
                GioBatDau = x.GioBatDau,
                GioKetThuc = x.GioKetThuc,
                ThuBuoi1 = x.ThuBuoi1,
                ThuBuoi2 = x.ThuBuoi2,
                SiSoToiDa = x.SiSoToiDa,
                SiSoHienTai = x.DangKyHocs.Count(
                    d => d.TrangThaiDangKy == EnrollmentStatuses.DaXepLop
                         || d.TrangThaiDangKy == EnrollmentStatuses.HoanThanh),
                SiSoDuKien = _dbContext.DangKyHocs.Count(
                    d => d.MaLopDuKien == x.MaLopHoc
                         && d.MaLopHoc == null
                         && d.TrangThaiDangKy == EnrollmentStatuses.ChoXuLy),
                SoCaHoc = x.CaHocs.Count(),
                SoPhanCong = x.PhanCongGiangDays.Count(
                    p => p.MaGiaoVien != null
                         && p.TrangThai != AssignmentStatuses.DaHuy
                         && p.TrangThai != AssignmentStatuses.DaKetThuc),
                TrangThai = x.TrangThai
            })
            .ToListAsync(cancellationToken);

        return new PagedResult<ClassListItemDto>
        {
            Items = items,
            Page = query.Page,
            PageSize = query.PageSize,
            TotalItems = totalItems
        };
    }

    public async Task<ClassDetailDto?> GetDetailAsync(int maLopHoc, CancellationToken cancellationToken)
    {
        await TuDongMoLopAsync(cancellationToken);

        return await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc)
            .Select(x => new ClassDetailDto
            {
                MaLopHoc = x.MaLopHoc,
                MaLop = x.MaLop,
                TenLop = x.TenLop,
                MaKhoaHoc = x.MaKhoaHoc,
                TenKhoaHoc = x.KhoaHoc.TenKhoaHoc,
                MaCapDo = x.KhoaHoc.MaCapDo,
                TenCapDo = x.KhoaHoc.CapDo.TenCapDo,
                MaChuongTrinh = x.KhoaHoc.CapDo.MaChuongTrinh,
                TenChuongTrinh = x.KhoaHoc.CapDo.ChuongTrinh.TenChuongTrinh,
                MaNhanVienHocVu = x.MaNhanVienHocVu,
                TenNhanVienHocVu = x.NhanVienHocVu.HoTen,
                NgayBatDau = x.NgayBatDau,
                NgayKetThucDuKien = x.NgayKetThucDuKien,
                NgayKetThucThucTe = x.NgayKetThucThucTe,
                GioBatDau = x.GioBatDau,
                GioKetThuc = x.GioKetThuc,
                ThuBuoi1 = x.ThuBuoi1,
                ThuBuoi2 = x.ThuBuoi2,
                SiSoToiDa = x.SiSoToiDa,
                SiSoHienTai = x.DangKyHocs.Count(
                    d => d.TrangThaiDangKy == EnrollmentStatuses.DaXepLop
                         || d.TrangThaiDangKy == EnrollmentStatuses.HoanThanh),
                SiSoDuKien = _dbContext.DangKyHocs.Count(
                    d => d.MaLopDuKien == x.MaLopHoc
                         && d.MaLopHoc == null
                         && d.TrangThaiDangKy == EnrollmentStatuses.ChoXuLy),
                SoPhanCong = x.PhanCongGiangDays.Count(),
                TrangThai = x.TrangThai
            })
            .FirstOrDefaultAsync(cancellationToken);
    }

    /// <summary>
    /// Lớp đã tới NGÀY KHAI GIẢNG thì tự chuyển <c>Chuẩn bị mở</c> → <c>Đang học</c>.
    /// <para>
    /// Trước đây trạng thái này chỉ đổi khi quản trị viên bấm tay, nên lớp đã vào học
    /// vẫn hiện "Chuẩn bị mở" ở màn tổng quan giáo viên.
    /// </para>
    /// <para>
    /// CHỈ TỰ MỞ, KHÔNG tự đóng: lớp quá <c>NgayKetThucDuKien</c> mà nhà trường gia hạn
    /// vẫn giữ "Đang học" thay vì bị đổi ngược về "Đã kết thúc".
    /// </para>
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

    public Task<bool> ExistsAsync(int maLopHoc, CancellationToken cancellationToken)
        => _dbContext.LopHocs
            .AsNoTracking()
            .AnyAsync(x => x.MaLopHoc == maLopHoc, cancellationToken);

    public Task<bool> CodeExistsAsync(string maLop, int? exceptId, CancellationToken cancellationToken)
    {
        var code = maLop.Trim();

        return _dbContext.LopHocs
            .AsNoTracking()
            .AnyAsync(
                x => x.MaLop == code && (exceptId == null || x.MaLopHoc != exceptId),
                cancellationToken);
    }

    public Task<ClassCapacityInfo?> GetCapacityInfoAsync(int maLopHoc, CancellationToken cancellationToken)
        => _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLopHoc == maLopHoc)
            .Select(x => new ClassCapacityInfo(
                x.MaLopHoc, x.MaLop, x.MaKhoaHoc, x.SiSoToiDa, x.TrangThai))
            .FirstOrDefaultAsync(cancellationToken);

    /// <summary>
    /// Sinh mã lớp kế tiếp: <c>{KyHieuCapDo}-{STT:00}</c> — ví dụ cấp độ <c>TEEN-2</c> → <c>TEEN-2-01</c>,
    /// <c>TEEN-2-02</c>... STT lấy theo mã lớn nhất đang có cùng tiền tố.
    /// </summary>
    public async Task<string?> GenerateNextCodeAsync(int maKhoaHoc, CancellationToken cancellationToken)
    {
        var kyHieu = await _dbContext.KhoaHocs
            .AsNoTracking()
            .Where(x => x.MaKhoaHoc == maKhoaHoc)
            .Join(
                _dbContext.CapDos.AsNoTracking(),
                khoa => khoa.MaCapDo,
                cap => cap.MaCapDo,
                (khoa, cap) => cap.KyHieuCapDo)
            .FirstOrDefaultAsync(cancellationToken);

        if (string.IsNullOrWhiteSpace(kyHieu))
        {
            return null;
        }

        var prefix = kyHieu.Trim().ToUpperInvariant() + "-";

        var codes = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(x => x.MaLop.StartsWith(prefix))
            .Select(x => x.MaLop)
            .ToListAsync(cancellationToken);

        var max = 0;

        foreach (var code in codes)
        {
            var duoi = code[prefix.Length..].Trim();

            if (int.TryParse(duoi, out var so) && so > max)
            {
                max = so;
            }
        }

        return $"{prefix}{(max + 1):00}";
    }

    public async Task<WriteResult> CreateAsync(
        CreateClassRequest request,
        CancellationToken cancellationToken)
    {
        var entity = new LopHoc
        {
            MaLop = (request.MaLop ?? string.Empty).Trim(),
            TenLop = request.TenLop.Trim(),
            MaKhoaHoc = request.MaKhoaHoc,
            MaNhanVienHocVu = request.MaNhanVienHocVu.Trim(),
            NgayBatDau = request.NgayBatDau,
            NgayKetThucDuKien = request.NgayKetThucDuKien,
            NgayKetThucThucTe = null,
            GioBatDau = request.GioBatDau,
            // Mỗi buổi cố định 2 giờ → giờ kết thúc do server tự tính.
            GioKetThuc = request.GioBatDau is { } gioBatDauTaoLop
                ? gioBatDauTaoLop.AddHours(2)
                : request.GioKetThuc,
            ThuBuoi1 = request.ThuBuoi1,
            ThuBuoi2 = request.ThuBuoi2,
            SiSoToiDa = request.SiSoToiDa,
            TrangThai = ClassStatuses.ChuanBiMo
        };

        _dbContext.LopHocs.Add(entity);

        try
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsUniqueViolation(exception))
        {
            _dbContext.Entry(entity).State = EntityState.Detached;
            return WriteResult.Conflict();
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsConstraintViolation(exception))
        {
            _dbContext.Entry(entity).State = EntityState.Detached;
            return WriteResult.Conflict();
        }

        return WriteResult.Success(entity.MaLopHoc);
    }

    public async Task<WriteOutcome> UpdateAsync(
        int maLopHoc,
        UpdateClassRequest changes,
        CancellationToken cancellationToken)
    {
        var entity = await _dbContext.LopHocs
            .FirstOrDefaultAsync(x => x.MaLopHoc == maLopHoc, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        if (changes.MaLop is not null)
        {
            entity.MaLop = changes.MaLop.Trim();
        }

        if (changes.TenLop is not null)
        {
            entity.TenLop = changes.TenLop.Trim();
        }

        if (changes.MaNhanVienHocVu is not null)
        {
            entity.MaNhanVienHocVu = changes.MaNhanVienHocVu.Trim();
        }

        if (changes.NgayBatDau is not null)
        {
            entity.NgayBatDau = changes.NgayBatDau.Value;
        }

        if (changes.NgayKetThucDuKien is not null)
        {
            entity.NgayKetThucDuKien = changes.NgayKetThucDuKien.Value;
        }

        if (changes.NgayKetThucThucTe is not null)
        {
            entity.NgayKetThucThucTe = changes.NgayKetThucThucTe;
        }

        if (changes.GioBatDau is not null)
        {
            entity.GioBatDau = changes.GioBatDau;
            // Mỗi buổi cố định 2 giờ → giờ kết thúc luôn suy ra từ giờ bắt đầu.
            entity.GioKetThuc = changes.GioBatDau.Value.AddHours(2);
        }
        else if (changes.GioKetThuc is not null && entity.GioBatDau is { } gioBatDauHienTai)
        {
            entity.GioKetThuc = gioBatDauHienTai.AddHours(2);
        }

        if (changes.ThuBuoi1 is not null)
        {
            entity.ThuBuoi1 = changes.ThuBuoi1;
        }

        if (changes.ThuBuoi2 is not null)
        {
            entity.ThuBuoi2 = changes.ThuBuoi2;
        }

        if (changes.SiSoToiDa is not null)
        {
            entity.SiSoToiDa = changes.SiSoToiDa.Value;
        }

        try
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsUniqueViolation(exception))
        {
            return WriteOutcome.Conflict;
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsConstraintViolation(exception))
        {
            return WriteOutcome.Conflict;
        }

        return WriteOutcome.Success;
    }

    public async Task<WriteOutcome> UpdateStatusAsync(
        int maLopHoc,
        string trangThai,
        CancellationToken cancellationToken)
    {
        var entity = await _dbContext.LopHocs
            .FirstOrDefaultAsync(x => x.MaLopHoc == maLopHoc, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        entity.TrangThai = trangThai;

        await _dbContext.SaveChangesAsync(cancellationToken);

        return WriteOutcome.Success;
    }

    public async Task<ClassDeleteCheck> CheckDeletableAsync(
        int maLopHoc,
        CancellationToken cancellationToken)
    {
        // 1. Còn học viên (đang học hoặc đang chờ xếp vào lớp này) → PHẢI xử lý trước.
        if (await _dbContext.DangKyHocs.AnyAsync(
                x => x.MaLopHoc == maLopHoc || x.MaLopDuKien == maLopHoc, cancellationToken))
        {
            return ClassDeleteCheck.Blocked("học viên đang đăng ký / chờ xếp vào lớp");
        }

        // 2. Đã có buổi học DIỄN RA → giữ lại lịch sử, không xoá.
        if (await _dbContext.CaHocs.AnyAsync(
                x => x.MaLopHoc == maLopHoc
                     && (x.TrangThai == SessionStatuses.DangDienRa
                         || x.TrangThai == SessionStatuses.DaHoanThanh
                         || x.NgayHoc < DateOnly.FromDateTime(DateTime.Today)),
                cancellationToken))
        {
            return ClassDeleteCheck.Blocked("ca học đã diễn ra");
        }

        // 3. Lịch tuần / phân công / thông báo / ca học CHƯA diễn ra chỉ là dữ liệu phụ thuộc
        //    của lớp → sẽ được xoá kèm ở DeleteAsync, KHÔNG chặn nữa.
        return ClassDeleteCheck.Allowed();
    }

    public async Task<WriteOutcome> DeleteAsync(int maLopHoc, CancellationToken cancellationToken)
    {
        var entity = await _dbContext.LopHocs
            .FirstOrDefaultAsync(x => x.MaLopHoc == maLopHoc, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        // Xoá kèm dữ liệu phụ thuộc của lớp (con → cha).
        var dsCaHoc = await _dbContext.CaHocs
            .Where(x => x.MaLopHoc == maLopHoc)
            .Select(x => x.MaCaHoc)
            .ToListAsync(cancellationToken);

        if (dsCaHoc.Count > 0)
        {
            var diemDanh = await _dbContext.DiemDanhs
                .Where(x => dsCaHoc.Contains(x.MaCaHoc))
                .ToListAsync(cancellationToken);

            var diemSo = await _dbContext.DiemSos
                .Where(x => x.MaCaHoc != null && dsCaHoc.Contains(x.MaCaHoc.Value))
                .ToListAsync(cancellationToken);

            if (diemDanh.Count > 0) _dbContext.DiemDanhs.RemoveRange(diemDanh);
            if (diemSo.Count > 0) _dbContext.DiemSos.RemoveRange(diemSo);

            var caHoc = await _dbContext.CaHocs
                .Where(x => dsCaHoc.Contains(x.MaCaHoc))
                .ToListAsync(cancellationToken);

            _dbContext.CaHocs.RemoveRange(caHoc);
        }

        var lichHoc = await _dbContext.LichHocs
            .Where(x => x.MaLopHoc == maLopHoc)
            .ToListAsync(cancellationToken);

        if (lichHoc.Count > 0) _dbContext.LichHocs.RemoveRange(lichHoc);

        var phanCong = await _dbContext.PhanCongGiangDays
            .Where(x => x.MaLopHoc == maLopHoc)
            .ToListAsync(cancellationToken);

        if (phanCong.Count > 0) _dbContext.PhanCongGiangDays.RemoveRange(phanCong);

        var thongBao = await _dbContext.ThongBaos
            .Where(x => x.MaLopHoc == maLopHoc)
            .ToListAsync(cancellationToken);

        if (thongBao.Count > 0) _dbContext.ThongBaos.RemoveRange(thongBao);

        _dbContext.LopHocs.Remove(entity);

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
}
