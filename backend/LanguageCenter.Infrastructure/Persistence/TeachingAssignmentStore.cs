using LanguageCenter.Application.Abstractions;
using LanguageCenter.Application.Common;
using LanguageCenter.Application.TeachingAssignments.Models;
using LanguageCenter.Domain.Constants;
using LanguageCenter.Domain.Entities;
using LanguageCenter.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace LanguageCenter.Infrastructure.Persistence;

/// <inheritdoc cref="ITeachingAssignmentStore"/>
public sealed class TeachingAssignmentStore : ITeachingAssignmentStore
{
    /// <summary>Ngày "vô cực" thay cho NgayKetThuc NULL khi so sánh chồng lấn.</summary>
    private static readonly DateOnly MaxDate = new(9999, 12, 31);

    private readonly AppDbContext _dbContext;

    public TeachingAssignmentStore(AppDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task<PagedResult<AssignmentListItemDto>> ListAsync(
        AssignmentListQuery query,
        CancellationToken cancellationToken)
    {
        var source = _dbContext.PhanCongGiangDays.AsNoTracking();

        if (query.MaLopHoc is { } maLopHoc)
        {
            source = source.Where(x => x.MaLopHoc == maLopHoc);
        }

        if (!string.IsNullOrWhiteSpace(query.MaGiaoVien))
        {
            var maGiaoVien = query.MaGiaoVien.Trim();
            source = source.Where(x => x.MaGiaoVien == maGiaoVien);
        }

        if (!string.IsNullOrWhiteSpace(query.TrangThai))
        {
            var trangThai = query.TrangThai.Trim();
            source = source.Where(x => x.TrangThai == trangThai);
        }

        var totalItems = await source.CountAsync(cancellationToken);

        var items = await source
            .OrderBy(x => x.MaLopHoc)
            .ThenBy(x => x.NgayBatDau)
            .Skip(query.Skip)
            .Take(query.Take)
            .Select(x => new AssignmentListItemDto
            {
                MaPhanCong = x.MaPhanCong,
                MaLopHoc = x.MaLopHoc,
                MaLop = x.LopHoc.MaLop,
                TenLop = x.LopHoc.TenLop,
                MaKhoaHoc = x.LopHoc.MaKhoaHoc,
                TenKhoaHoc = x.LopHoc.KhoaHoc.TenKhoaHoc,
                MaGiaoVien = x.MaGiaoVien,
                TenGiaoVien = x.GiaoVien == null ? null : x.GiaoVien.HoTen,
                LoaiGiaoVien = x.GiaoVien == null ? null : x.GiaoVien.LoaiGiaoVien,
                VaiTroPhanCong = x.VaiTroPhanCong,
                NgayBatDau = x.NgayBatDau,
                NgayKetThuc = x.NgayKetThuc,
                TrangThai = x.TrangThai
            })
            .ToListAsync(cancellationToken);

        return new PagedResult<AssignmentListItemDto>
        {
            Items = items,
            Page = query.Page,
            PageSize = query.PageSize,
            TotalItems = totalItems
        };
    }

    public Task<AssignmentDetailDto?> GetDetailAsync(int maPhanCong, CancellationToken cancellationToken)
        => _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .Where(x => x.MaPhanCong == maPhanCong)
            .Select(x => new AssignmentDetailDto
            {
                MaPhanCong = x.MaPhanCong,
                MaLopHoc = x.MaLopHoc,
                MaLop = x.LopHoc.MaLop,
                TenLop = x.LopHoc.TenLop,
                MaKhoaHoc = x.LopHoc.MaKhoaHoc,
                TenKhoaHoc = x.LopHoc.KhoaHoc.TenKhoaHoc,
                MaGiaoVien = x.MaGiaoVien,
                TenGiaoVien = x.GiaoVien == null ? null : x.GiaoVien.HoTen,
                LoaiGiaoVien = x.GiaoVien == null ? null : x.GiaoVien.LoaiGiaoVien,
                VaiTroPhanCong = x.VaiTroPhanCong,
                NgayBatDau = x.NgayBatDau,
                NgayKetThuc = x.NgayKetThuc,
                TrangThai = x.TrangThai,
                GhiChu = x.GhiChu
            })
            .FirstOrDefaultAsync(cancellationToken);

    public Task<bool> ExistsAsync(int maPhanCong, CancellationToken cancellationToken)
        => _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .AnyAsync(x => x.MaPhanCong == maPhanCong, cancellationToken);

    public Task<bool> HasOverlapAsync(
        int maLopHoc,
        string maGiaoVien,
        string vaiTroPhanCong,
        DateOnly ngayBatDau,
        DateOnly? ngayKetThuc,
        int? exceptId,
        CancellationToken cancellationToken)
    {
        var code = maGiaoVien.Trim();
        var end = ngayKetThuc ?? MaxDate;

        return _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .AnyAsync(
                x => x.MaLopHoc == maLopHoc
                     && x.MaGiaoVien == code
                     && x.VaiTroPhanCong == vaiTroPhanCong
                     && x.TrangThai != AssignmentStatuses.DaHuy
                     // Hai khoảng [a1,a2] và [b1,b2] chồng lấn khi a1 <= b2 && b1 <= a2.
                     && x.NgayBatDau <= end
                     && (x.NgayKetThuc ?? MaxDate) >= ngayBatDau
                     && (exceptId == null || x.MaPhanCong != exceptId),
                cancellationToken);
    }

    public Task<bool> HasSamePersonOverlapAsync(
        int maLopHoc,
        string maGiaoVien,
        DateOnly ngayBatDau,
        DateOnly? ngayKetThuc,
        int? exceptId,
        CancellationToken cancellationToken)
    {
        var code = maGiaoVien.Trim();
        var end = ngayKetThuc ?? MaxDate;

        return _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .AnyAsync(
                x => x.MaLopHoc == maLopHoc
                     && x.MaGiaoVien == code
                     && x.TrangThai != AssignmentStatuses.DaHuy
                     && x.NgayBatDau <= end
                     && (x.NgayKetThuc ?? MaxDate) >= ngayBatDau
                     && (exceptId == null || x.MaPhanCong != exceptId),
                cancellationToken);
    }

    /// <inheritdoc />
    /// <remarks>
    /// <para>
    /// <b>Nguồn lịch tuần của một lớp</b> (theo thứ tự ưu tiên):
    /// <list type="number">
    ///   <item>Các dòng <c>LichHoc</c> đang áp dụng — chính xác nhất (có khoảng ngày hiệu lực).</item>
    ///   <item><b>Dự phòng:</b> <c>LopHoc.ThuBuoi1/ThuBuoi2</c> + <c>GioBatDau/GioKetThuc</c>
    ///         cho thứ nào CHƯA có dòng <c>LichHoc</c>.</item>
    /// </list>
    /// Nhờ vậy phân công vẫn bị chặn trùng ngay lúc lưu, không phải đợi tới khi tạo ca học.
    /// Trước đây lớp chưa khai <c>LichHoc</c> → hàm trả về rỗng ⇒ <b>lọt trùng hoàn toàn</b>.
    /// </para>
    /// <para>
    /// So sánh trong bộ nhớ: số dòng lịch của một lớp rất nhỏ (1–3 dòng), đổi lại truy vấn
    /// rõ ràng và không phụ thuộc khả năng dịch LINQ phức tạp của EF.
    /// </para>
    /// </remarks>
    public async Task<IReadOnlyList<TeachingScheduleConflict>> FindScheduleConflictsAsync(
        int maLopHoc,
        string maGiaoVien,
        DateOnly ngayBatDau,
        DateOnly? ngayKetThuc,
        int? exceptId,
        CancellationToken cancellationToken)
    {
        var code = maGiaoVien.Trim();
        var end = ngayKetThuc ?? MaxDate;

        // (1) Các lớp KHÁC mà người này đang được phân công trong khoảng ngày chồng lấn.
        var lopKhac = await _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .Where(x => x.MaGiaoVien == code
                        && x.MaLopHoc != maLopHoc
                        && x.TrangThai != AssignmentStatuses.DaHuy
                        && x.NgayBatDau <= end
                        && (x.NgayKetThuc ?? MaxDate) >= ngayBatDau
                        && (exceptId == null || x.MaPhanCong != exceptId))
            .Select(x => new { x.MaLopHoc, x.LopHoc.MaLop, x.LopHoc.TenLop })
            .Distinct()
            .ToListAsync(cancellationToken);

        if (lopKhac.Count == 0)
        {
            return Array.Empty<TeachingScheduleConflict>();
        }

        var cacMaLop = lopKhac.Select(x => x.MaLopHoc).Append(maLopHoc).Distinct().ToList();

        // (2) Thông tin lớp — ThuBuoi1/2 + giờ học là NGUỒN DỰ PHÒNG khi lớp chưa có LichHoc.
        var thongTinLop = await _dbContext.LopHocs
            .AsNoTracking()
            .Where(l => cacMaLop.Contains(l.MaLopHoc))
            .Select(l => new
            {
                l.MaLopHoc,
                l.NgayBatDau,
                l.GioBatDau,
                l.GioKetThuc,
                l.ThuBuoi1,
                l.ThuBuoi2
            })
            .ToListAsync(cancellationToken);

        // (3) Lịch tuần thật của TẤT CẢ các lớp liên quan (1 query).
        //     Đọc anonymous type rồi mới map sang record — tránh việc EF phải dịch
        //     constructor projection (dễ vỡ khi đổi provider/phiên bản).
        var lichTho = await _dbContext.LichHocs
            .AsNoTracking()
            .Where(l => cacMaLop.Contains(l.MaLopHoc) && l.TrangThai != ScheduleStatuses.NgungApDung)
            .Select(l => new
            {
                l.MaLopHoc,
                l.ThuTrongTuan,
                l.GioBatDau,
                l.GioKetThuc,
                l.NgayApDungTu,
                l.NgayApDungDen
            })
            .ToListAsync(cancellationToken);

        var lichRows = lichTho
            .Select(x => new LichTuanRow(
                x.MaLopHoc,
                x.ThuTrongTuan,
                x.GioBatDau,
                x.GioKetThuc,
                x.NgayApDungTu,
                x.NgayApDungDen))
            .ToList();

        // (4) Lịch tuần HIỆU LỰC của từng lớp = LichHoc ∪ (ThuBuoi1/2 còn thiếu).
        var lichTheoLop = thongTinLop.ToDictionary(
            l => l.MaLopHoc,
            l => TaoLichTuanHieuLuc(
                l.MaLopHoc,
                l.NgayBatDau,
                l.GioBatDau,
                l.GioKetThuc,
                l.ThuBuoi1,
                l.ThuBuoi2,
                lichRows));

        if (!lichTheoLop.TryGetValue(maLopHoc, out var lichCuaLop) || lichCuaLop.Count == 0)
        {
            return Array.Empty<TeachingScheduleConflict>();
        }

        var conflicts = new List<TeachingScheduleConflict>();

        foreach (var khac in lopKhac)
        {
            if (!lichTheoLop.TryGetValue(khac.MaLopHoc, out var lichLopKhac))
            {
                continue;
            }

            foreach (var a in lichCuaLop)
            {
                foreach (var b in lichLopKhac)
                {
                    // Khác thứ → không thể trùng.
                    if (a.ThuTrongTuan != b.ThuTrongTuan)
                    {
                        continue;
                    }

                    // Khoảng ngày áp dụng phải chồng lấn.
                    if (a.TuNgay > b.DenNgay || b.TuNgay > a.DenNgay)
                    {
                        continue;
                    }

                    // Giờ phải chồng lấn (biên bằng nhau không tính là trùng).
                    if (a.GioBatDau >= b.GioKetThuc || b.GioBatDau >= a.GioKetThuc)
                    {
                        continue;
                    }

                    conflicts.Add(new TeachingScheduleConflict(
                        khac.MaLop,
                        khac.TenLop,
                        a.ThuTrongTuan,
                        b.GioBatDau,
                        b.GioKetThuc));
                }
            }
        }

        return conflicts
            .GroupBy(c => (c.MaLop, c.ThuTrongTuan, c.GioBatDau, c.GioKetThuc))
            .Select(g => g.First())
            .ToList();
    }

    /// <summary>Một dòng <c>LichHoc</c> đọc từ DB (dùng cho hàm dựng lịch tuần hiệu lực).</summary>
    private sealed record LichTuanRow(
        int MaLopHoc,
        byte ThuTrongTuan,
        TimeOnly GioBatDau,
        TimeOnly GioKetThuc,
        DateOnly NgayApDungTu,
        DateOnly? NgayApDungDen);

    /// <summary>Một khung lịch tuần HIỆU LỰC: thứ + giờ + khoảng ngày áp dụng.</summary>
    private sealed record KhungLichTuan(
        byte ThuTrongTuan,
        TimeOnly GioBatDau,
        TimeOnly GioKetThuc,
        DateOnly TuNgay,
        DateOnly DenNgay);

    /// <summary>Giờ mặc định khi lớp chưa khai giờ học (khớp quy ước 2 giờ/buổi).</summary>
    private static readonly TimeOnly GioMacDinhBatDau = new(18, 0);

    /// <summary>
    /// Dựng lịch tuần HIỆU LỰC của một lớp:
    /// lấy các dòng <c>LichHoc</c> đang áp dụng; thứ nào <b>chưa có lịch</b> thì lấy
    /// <c>ThuBuoi1/ThuBuoi2</c> + giờ của lớp (thiếu giờ → 18:00–20:00),
    /// khoảng ngày = từ <c>LopHoc.NgayBatDau</c> đến vô cực.
    /// </summary>
    private static List<KhungLichTuan> TaoLichTuanHieuLuc(
        int maLopHoc,
        DateOnly ngayBatDauLop,
        TimeOnly? gioBatDauLop,
        TimeOnly? gioKetThucLop,
        byte? thuBuoi1,
        byte? thuBuoi2,
        IReadOnlyList<LichTuanRow> tatCaLich)
    {
        var cuaLop = tatCaLich.Where(x => x.MaLopHoc == maLopHoc).ToList();

        var khung = cuaLop
            .Select(x => new KhungLichTuan(
                x.ThuTrongTuan,
                x.GioBatDau,
                x.GioKetThuc,
                x.NgayApDungTu,
                x.NgayApDungDen ?? MaxDate))
            .ToList();

        var thuDaLich = cuaLop.Select(x => x.ThuTrongTuan).ToHashSet();

        var gioBd = gioBatDauLop ?? GioMacDinhBatDau;
        var gioKt = gioKetThucLop ?? gioBd.AddHours(2);

        foreach (var thu in new[] { thuBuoi1, thuBuoi2 })
        {
            if (thu is not { } giaTri || !thuDaLich.Add(giaTri))
            {
                continue;
            }

            khung.Add(new KhungLichTuan(giaTri, gioBd, gioKt, ngayBatDauLop, MaxDate));
        }

        return khung;
    }

    public Task<bool> PlaceholderExistsAsync(
        int maLopHoc,
        string vaiTroPhanCong,
        CancellationToken cancellationToken)
        => _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .AnyAsync(
                x => x.MaLopHoc == maLopHoc
                     && x.VaiTroPhanCong == vaiTroPhanCong
                     && x.MaGiaoVien == null
                     && x.TrangThai == AssignmentStatuses.ChoPhanCong,
                cancellationToken);

    public async Task<int> CountActiveClassesAsync(
        string maGiaoVien,
        int? exceptId,
        CancellationToken cancellationToken)
    {
        var code = maGiaoVien.Trim();

        return await _dbContext.PhanCongGiangDays
            .AsNoTracking()
            .Where(x => x.MaGiaoVien == code
                        && x.TrangThai != AssignmentStatuses.DaHuy
                        && x.TrangThai != AssignmentStatuses.DaKetThuc
                        && (exceptId == null || x.MaPhanCong != exceptId))
            .Select(x => x.MaLopHoc)
            .Distinct()
            .CountAsync(cancellationToken);
    }

    public async Task<WriteResult> CreateAsync(
        CreateAssignmentRequest request,
        CancellationToken cancellationToken)
    {
        var maGiaoVien = TextValue.Optional(request.MaGiaoVien);

        var entity = new PhanCongGiangDay
        {
            MaLopHoc = request.MaLopHoc,
            MaGiaoVien = maGiaoVien,
            VaiTroPhanCong = request.VaiTroPhanCong.Trim(),
            NgayBatDau = request.NgayBatDau,
            NgayKetThuc = request.NgayKetThuc,
            GhiChu = TextValue.Optional(request.GhiChu),
            TrangThai = maGiaoVien is null
                ? AssignmentStatuses.ChoPhanCong
                : AssignmentStatuses.DangPhanCong
        };

        _dbContext.PhanCongGiangDays.Add(entity);

        try
        {
            await _dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException exception) when (SqlErrorHelper.IsConstraintViolation(exception))
        {
            _dbContext.Entry(entity).State = EntityState.Detached;
            return WriteResult.Conflict();
        }

        return WriteResult.Success(entity.MaPhanCong);
    }

    public async Task<WriteOutcome> UpdateAsync(
        int maPhanCong,
        UpdateAssignmentRequest changes,
        CancellationToken cancellationToken)
    {
        var entity = await _dbContext.PhanCongGiangDays
            .FirstOrDefaultAsync(x => x.MaPhanCong == maPhanCong, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        if (changes.MaGiaoVien is not null)
        {
            var maGiaoVienMoi = TextValue.Optional(changes.MaGiaoVien);
            entity.MaGiaoVien = maGiaoVienMoi;

            // Gắn người → "Đang phân công"; bỏ người → về "Chờ phân công".
            // Ngoại lệ: bản ghi đang "Đã hủy" mà được gán người ⇒ KHÔI PHỤC
            // (trường hợp hủy nhầm rồi phân công lại — trước đây trạng thái mãi là "Đã hủy").
            // "Đã kết thúc" giữ nguyên vì là lịch sử: muốn dạy lại thì tạo phân công mới.
            if (entity.TrangThai == AssignmentStatuses.DaHuy && maGiaoVienMoi is not null)
            {
                entity.TrangThai = AssignmentStatuses.DangPhanCong;
            }
            else if (entity.TrangThai is AssignmentStatuses.DangPhanCong or AssignmentStatuses.ChoPhanCong)
            {
                entity.TrangThai = maGiaoVienMoi is null
                    ? AssignmentStatuses.ChoPhanCong
                    : AssignmentStatuses.DangPhanCong;
            }
        }

        if (changes.VaiTroPhanCong is not null)
        {
            entity.VaiTroPhanCong = changes.VaiTroPhanCong.Trim();
        }

        if (changes.NgayBatDau is not null)
        {
            entity.NgayBatDau = changes.NgayBatDau.Value;
        }

        if (changes.NgayKetThuc is not null)
        {
            entity.NgayKetThuc = changes.NgayKetThuc;
        }

        if (changes.GhiChu is not null)
        {
            entity.GhiChu = TextValue.Optional(changes.GhiChu);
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
        int maPhanCong,
        string trangThai,
        CancellationToken cancellationToken)
    {
        var entity = await _dbContext.PhanCongGiangDays
            .FirstOrDefaultAsync(x => x.MaPhanCong == maPhanCong, cancellationToken);

        if (entity is null)
        {
            return WriteOutcome.NotFound;
        }

        entity.TrangThai = trangThai;

        await _dbContext.SaveChangesAsync(cancellationToken);

        return WriteOutcome.Success;
    }
}
