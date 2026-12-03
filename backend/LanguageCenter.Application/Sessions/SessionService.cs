using LanguageCenter.Application.Abstractions;
using LanguageCenter.Application.Common;
using LanguageCenter.Application.Sessions.Models;
using LanguageCenter.Domain.Constants;

namespace LanguageCenter.Application.Sessions;

/// <inheritdoc cref="ISessionService"/>
public sealed class SessionService : ISessionService
{
    private readonly ISessionStore _sessionStore;
    private readonly IAcademicLookupStore _lookupStore;
    private readonly IReferenceStore _referenceStore;

    public SessionService(
        ISessionStore sessionStore,
        IAcademicLookupStore lookupStore,
        IReferenceStore referenceStore)
    {
        _sessionStore = sessionStore;
        _lookupStore = lookupStore;
        _referenceStore = referenceStore;
    }

    public async Task<OperationResult<PagedResult<SessionListItemDto>>> ListAsync(
        SessionListQuery query,
        CancellationToken cancellationToken)
    {
        if (!string.IsNullOrWhiteSpace(query.TrangThai)
            && !SessionStatuses.IsValid(query.TrangThai.Trim()))
        {
            return OperationResult<PagedResult<SessionListItemDto>>.BadRequest(
                "Trạng thái không hợp lệ.",
                [$"Chỉ chấp nhận: {string.Join(", ", SessionStatuses.All)}."]);
        }

        if (query.TuNgay is { } tu && query.DenNgay is { } den && den < tu)
        {
            return OperationResult<PagedResult<SessionListItemDto>>.BadRequest(
                "Khoảng ngày không hợp lệ.",
                ["Đến ngày phải lớn hơn hoặc bằng từ ngày."]);
        }

        var page = await _sessionStore.ListAsync(query, cancellationToken);

        return OperationResult<PagedResult<SessionListItemDto>>.Ok(page);
    }

    public async Task<OperationResult<SessionDetailDto>> GetDetailAsync(
        int maCaHoc,
        CancellationToken cancellationToken)
    {
        var detail = await _sessionStore.GetDetailAsync(maCaHoc, cancellationToken);

        return detail is null
            ? OperationResult<SessionDetailDto>.NotFound($"Không tìm thấy ca học có id = {maCaHoc}.")
            : OperationResult<SessionDetailDto>.Ok(detail);
    }

    public async Task<OperationResult<SessionDetailDto>> CreateAsync(
        CreateSessionRequest request,
        CancellationToken cancellationToken)
    {
        // MỖI BUỔI CỐ ĐỊNH 2 GIỜ: chuẩn hoá NGAY TỪ ĐẦU để validate, kiểm tra trùng giờ
        // và giá trị lưu xuống DB luôn khớp nhau (trước đây client gửi giờ kết thúc
        // tùy ý: kiểm tra trùng giờ dùng giờ client còn DB lưu giờ bắt đầu + 2h).
        request.GioKetThuc = request.GioBatDau.AddHours(2);

        var errors = new List<string>();

        ValidateTimes(request.GioBatDau, request.GioKetThuc, request.NgayHoc, errors);

        if (!string.IsNullOrWhiteSpace(request.LoaiBuoi) && !SessionKinds.IsValid(request.LoaiBuoi.Trim()))
        {
            errors.Add($"Loại buổi không hợp lệ. Chỉ chấp nhận: {string.Join(", ", SessionKinds.All)}.");
        }

        if (errors.Count > 0)
        {
            return OperationResult<SessionDetailDto>.BadRequest("Dữ liệu không hợp lệ.", errors);
        }

        if (await _lookupStore.GetHolidayNameAsync(request.NgayHoc, cancellationToken) is { } tenNgayLe)
        {
            return OperationResult<SessionDetailDto>.BadRequest(
                "Ngày học trùng ngày lễ.",
                [$"{request.NgayHoc:dd/MM/yyyy} là '{tenNgayLe}' — hãy chọn ngày khác."]);
        }

        if (await _lookupStore.GetClassInfoAsync(request.MaLopHoc, cancellationToken) is null)
        {
            return OperationResult<SessionDetailDto>.BadRequest(
                "Lớp học không tồn tại.",
                [$"Không tìm thấy lớp có id = {request.MaLopHoc}."]);
        }

        if (!await _lookupStore.RoomExistsAsync(request.MaPhongHoc, cancellationToken))
        {
            return OperationResult<SessionDetailDto>.BadRequest(
                "Phòng học không tồn tại.",
                [$"Không tìm thấy phòng có id = {request.MaPhongHoc}."]);
        }

        var roleErrors = await ValidateTeachersAsync(
            request.MaGiaoVienThucTe,
            request.MaTroGiangThucTe,
            cancellationToken);

        if (roleErrors.Count > 0)
        {
            return OperationResult<SessionDetailDto>.BadRequest("Giáo viên không hợp lệ.", roleErrors);
        }

        var conflict = await DetectConflictAsync(
            request.MaPhongHoc,
            request.NgayHoc,
            request.GioBatDau,
            request.GioKetThuc,
            request.MaLopHoc,
            request.MaGiaoVienThucTe,
            request.MaTroGiangThucTe,
            exceptId: null,
            cancellationToken);

        if (conflict is not null)
        {
            return OperationResult<SessionDetailDto>.Conflict(conflict);
        }

        var result = await _sessionStore.CreateAsync(request, cancellationToken);

        if (!result.Succeeded)
        {
            return OperationResult<SessionDetailDto>.Conflict("Không thể tạo ca học.");
        }

        var created = await _sessionStore.GetDetailAsync(result.Id, cancellationToken);

        return OperationResult<SessionDetailDto>.Created(created!, "Tạo ca học thành công.");
    }

    public async Task<OperationResult<SessionDetailDto>> UpdateAsync(
        int maCaHoc,
        UpdateSessionRequest request,
        CancellationToken cancellationToken)
    {
        var current = await _sessionStore.GetDetailAsync(maCaHoc, cancellationToken);

        if (current is null)
        {
            return OperationResult<SessionDetailDto>.NotFound($"Không tìm thấy ca học có id = {maCaHoc}.");
        }

        if (IsEmptyUpdate(request))
        {
            return OperationResult<SessionDetailDto>.BadRequest(
                "Không có trường nào được cập nhật.",
                ["Hãy gửi ít nhất một trường cần thay đổi."]);
        }

        var ngayHoc = request.NgayHoc ?? current.NgayHoc;
        var gioBatDau = request.GioBatDau ?? current.GioBatDau;

        // MỖI BUỔI CỐ ĐỊNH 2 GIỜ: giờ kết thúc LUÔN = giờ bắt đầu + 2h.
        // Không tin giá trị client gửi (trước đây kiểm tra trùng giờ dùng giờ client
        // còn lưu xuống DB lại dùng +2h → hai bên lệch nhau).
        var gioKetThuc = gioBatDau.AddHours(2);
        var maPhongHoc = request.MaPhongHoc ?? current.MaPhongHoc;
        var maGiaoVien = request.MaGiaoVienThucTe ?? current.MaGiaoVienThucTe;
        var maTroGiang = request.MaTroGiangThucTe ?? current.MaTroGiangThucTe;

        var errors = new List<string>();
        ValidateTimes(gioBatDau, gioKetThuc, ngayHoc, errors);

        if (!string.IsNullOrWhiteSpace(request.LoaiBuoi) && !SessionKinds.IsValid(request.LoaiBuoi.Trim()))
        {
            errors.Add($"Loại buổi không hợp lệ. Chỉ chấp nhận: {string.Join(", ", SessionKinds.All)}.");
        }

        if (errors.Count > 0)
        {
            return OperationResult<SessionDetailDto>.BadRequest("Dữ liệu không hợp lệ.", errors);
        }

        if (request.NgayHoc is not null
            && await _lookupStore.GetHolidayNameAsync(ngayHoc, cancellationToken) is { } tenNgayLe)
        {
            return OperationResult<SessionDetailDto>.BadRequest(
                "Ngày học trùng ngày lễ.",
                [$"{ngayHoc:dd/MM/yyyy} là '{tenNgayLe}' — hãy chọn ngày khác."]);
        }

        if (request.MaPhongHoc is not null
            && !await _lookupStore.RoomExistsAsync(request.MaPhongHoc.Value, cancellationToken))
        {
            return OperationResult<SessionDetailDto>.BadRequest(
                "Phòng học không tồn tại.",
                [$"Không tìm thấy phòng có id = {request.MaPhongHoc}."]);
        }

        var roleErrors = await ValidateTeachersAsync(
            request.MaGiaoVienThucTe,
            request.MaTroGiangThucTe,
            cancellationToken);

        if (roleErrors.Count > 0)
        {
            return OperationResult<SessionDetailDto>.BadRequest("Giáo viên không hợp lệ.", roleErrors);
        }

        var conflict = await DetectConflictAsync(
            maPhongHoc,
            ngayHoc,
            gioBatDau,
            gioKetThuc,
            current.MaLopHoc,
            maGiaoVien,
            maTroGiang,
            maCaHoc,
            cancellationToken);

        if (conflict is not null)
        {
            return OperationResult<SessionDetailDto>.Conflict(conflict);
        }

        var outcome = await _sessionStore.UpdateAsync(maCaHoc, request, cancellationToken);

        if (outcome != WriteOutcome.Success)
        {
            return outcome == WriteOutcome.NotFound
                ? OperationResult<SessionDetailDto>.NotFound($"Không tìm thấy ca học có id = {maCaHoc}.")
                : OperationResult<SessionDetailDto>.Conflict("Không thể cập nhật ca học.");
        }

        var updated = await _sessionStore.GetDetailAsync(maCaHoc, cancellationToken);

        return OperationResult<SessionDetailDto>.Ok(updated!);
    }

    public async Task<OperationResult<SessionDetailDto>> UpdateStatusAsync(
        int maCaHoc,
        UpdateStatusRequest request,
        CancellationToken cancellationToken)
    {
        var trangThai = TextValue.Required(request.TrangThai);

        if (trangThai is null || !SessionStatuses.IsValid(trangThai))
        {
            return OperationResult<SessionDetailDto>.BadRequest(
                "Trạng thái không hợp lệ.",
                [$"Chỉ chấp nhận: {string.Join(", ", SessionStatuses.All)}."]);
        }

        if (!await _sessionStore.ExistsAsync(maCaHoc, cancellationToken))
        {
            return OperationResult<SessionDetailDto>.NotFound($"Không tìm thấy ca học có id = {maCaHoc}.");
        }

        var outcome = await _sessionStore.UpdateStatusAsync(maCaHoc, trangThai, cancellationToken);

        if (outcome != WriteOutcome.Success)
        {
            return OperationResult<SessionDetailDto>.Conflict("Không thể cập nhật trạng thái ca học.");
        }

        var updated = await _sessionStore.GetDetailAsync(maCaHoc, cancellationToken);

        return OperationResult<SessionDetailDto>.Ok(updated!);
    }

    public async Task<OperationResult<bool>> DeleteAsync(int maCaHoc, CancellationToken cancellationToken)
    {
        if (!await _sessionStore.ExistsAsync(maCaHoc, cancellationToken))
        {
            return OperationResult<bool>.NotFound($"Không tìm thấy ca học có id = {maCaHoc}.");
        }

        var attendanceCount = await _sessionStore.CountAttendanceAsync(maCaHoc, cancellationToken);

        if (attendanceCount > 0)
        {
            return OperationResult<bool>.Conflict(
                $"Không thể xóa ca học vì đã có {attendanceCount} bản ghi điểm danh. " +
                "Hãy dùng chức năng đổi trạng thái sang 'Đã hủy'.");
        }

        var outcome = await _sessionStore.DeleteAsync(maCaHoc, cancellationToken);

        return outcome switch
        {
            WriteOutcome.Success => OperationResult<bool>.NoContent(),
            WriteOutcome.NotFound => OperationResult<bool>.NotFound($"Không tìm thấy ca học có id = {maCaHoc}."),
            _ => OperationResult<bool>.Conflict("Không thể xóa ca học do ràng buộc dữ liệu.")
        };
    }

    public async Task<OperationResult<GenerateSessionsResponse>> GenerateAsync(
        GenerateSessionsRequest request,
        CancellationToken cancellationToken)
    {
        var outcome = await _sessionStore.GenerateSessionsAsync(
            request.MaLichHoc,
            request.BoQuaThieuNoiDung,
            cancellationToken);

        if (!outcome.ScheduleFound)
        {
            return OperationResult<GenerateSessionsResponse>.NotFound(
                $"Không tìm thấy lịch học có id = {request.MaLichHoc}.");
        }

        if (!string.IsNullOrWhiteSpace(outcome.Loi))
        {
            return OperationResult<GenerateSessionsResponse>.BadRequest(
                "Không thể sinh ca học.",
                [outcome.Loi]);
        }

        var response = new GenerateSessionsResponse
        {
            MaLichHoc = outcome.MaLichHoc,
            TuNgay = outcome.TuNgay,
            DenNgay = outcome.DenNgay,
            ApDungTuThucTe = outcome.ApDungTuThucTe,
            ApDungDenThucTe = outcome.ApDungDenThucTe,
            TongNgayKhop = outcome.TongNgayKhop,
            NgayTao = outcome.NgayTao,
            NgayDaCo = outcome.NgayDaCo,
            NgayXungDot = outcome.NgayXungDot
                .Select(x => new GenerateConflictDto { NgayHoc = x.NgayHoc, LyDo = x.LyDo })
                .ToList()
        };

        return OperationResult<GenerateSessionsResponse>.Ok(response);
    }

    public async Task<OperationResult<SessionSuggestionDto>> GetSuggestionAsync(
        int maLopHoc,
        int? maLichHoc,
        CancellationToken cancellationToken)
    {
        var suggestion = await _sessionStore.GetSuggestionAsync(maLopHoc, maLichHoc, cancellationToken);

        return suggestion is null
            ? OperationResult<SessionSuggestionDto>.NotFound(
                maLichHoc is { } id
                    ? $"Không tìm thấy lịch có id = {id} thuộc lớp có id = {maLopHoc}."
                    : $"Lớp có id = {maLopHoc} chưa khai 'Thứ buổi 1 / Thứ buổi 2' nên chưa suy ra được ngày học. "
                      + "Hãy vào Lớp học → Sửa lớp để đặt thứ học.")
            : OperationResult<SessionSuggestionDto>.Ok(suggestion);
    }

    public async Task<OperationResult<int>> SyncLessonContentsAsync(
        int maKhoaHoc,
        CancellationToken cancellationToken)
    {
        var soCaCapNhat = await _sessionStore.SyncLessonContentsAsync(maKhoaHoc, cancellationToken);

        return OperationResult<int>.Ok(soCaCapNhat);
    }

    public async Task<OperationResult<IReadOnlyList<SessionListItemDto>>> ListForStudentAsync(
        string maHocVien,
        DateOnly? tuNgay,
        DateOnly? denNgay,
        CancellationToken cancellationToken)
    {
        // Danh tính lấy từ JWT -> chỉ lấy lớp mà chính học viên đang theo học.
        var classIds = await _lookupStore.GetStudentClassIdsAsync(maHocVien, cancellationToken);

        if (classIds.Count == 0)
        {
            return OperationResult<IReadOnlyList<SessionListItemDto>>.Ok([]);
        }

        var sessions = await _sessionStore.ListByClassIdsAsync(classIds, tuNgay, denNgay, cancellationToken);

        return OperationResult<IReadOnlyList<SessionListItemDto>>.Ok(sessions);
    }

    public async Task<OperationResult<IReadOnlyList<SessionListItemDto>>> ListForTeacherAsync(
        string maGiaoVien,
        DateOnly? tuNgay,
        DateOnly? denNgay,
        CancellationToken cancellationToken)
    {
        var sessions = await _sessionStore.ListByTeacherAsync(maGiaoVien, tuNgay, denNgay, cancellationToken);

        return OperationResult<IReadOnlyList<SessionListItemDto>>.Ok(sessions);
    }

    public async Task<OperationResult<SettleSessionsResponse>> SettleAsync(
        SettleSessionsRequest request,
        CancellationToken cancellationToken)
    {
        var homNay = DateOnly.FromDateTime(DateTime.Today);

        var outcome = await _sessionStore.SettleByDateAsync(
            homNay, request.MaLopHoc, cancellationToken);

        return OperationResult<SettleSessionsResponse>.Ok(new SettleSessionsResponse
        {
            NgayChot = outcome.NgayChot,
            MaLopHoc = outcome.MaLopHoc,
            SoCaDaChot = outcome.SoCaDaChot,
            SoCaMoLai = outcome.SoCaMoLai
        });
    }

    public async Task<OperationResult<IReadOnlyList<TeacherClassDto>>> ListMyClassesAsync(
        string maGiaoVien,
        CancellationToken cancellationToken)
    {
        var code = TextValue.Required(maGiaoVien);

        if (code is null)
        {
            return OperationResult<IReadOnlyList<TeacherClassDto>>.Forbidden(
                "Không xác định được giáo viên từ token.");
        }

        var classes = await _sessionStore.ListTeacherClassesAsync(code, cancellationToken);

        return OperationResult<IReadOnlyList<TeacherClassDto>>.Ok(classes);
    }

    public async Task<OperationResult<IReadOnlyList<TeacherClassStudentDto>>> ListMyClassStudentsAsync(
        string maGiaoVien,
        int maLopHoc,
        CancellationToken cancellationToken)
    {
        var code = TextValue.Required(maGiaoVien);

        if (code is null)
        {
            return OperationResult<IReadOnlyList<TeacherClassStudentDto>>.Forbidden(
                "Không xác định được giáo viên từ token.");
        }

        if (!await _lookupStore.TeacherAssignedToClassAsync(maLopHoc, code, cancellationToken))
        {
            return OperationResult<IReadOnlyList<TeacherClassStudentDto>>.Forbidden(
                "Bạn không được phân công giảng dạy lớp này.");
        }

        var students = await _lookupStore.GetClassStudentsAsync(maLopHoc, cancellationToken);

        var result = students
            .Select(x => new TeacherClassStudentDto
            {
                MaHocVien = x.MaHocVien,
                HoTen = x.HoTen,
                MaDangKy = x.MaDangKy
            })
            .ToList();

        return OperationResult<IReadOnlyList<TeacherClassStudentDto>>.Ok(result);
    }

    public async Task<OperationResult<ClassProgressDto>> GetClassProgressAsync(
        int maLopHoc,
        CancellationToken cancellationToken)
    {
        var progress = await _sessionStore.GetClassProgressAsync(maLopHoc, cancellationToken);

        return progress is null
            ? OperationResult<ClassProgressDto>.NotFound($"Không tìm thấy lớp học có id = {maLopHoc}.")
            : OperationResult<ClassProgressDto>.Ok(progress);
    }

    public async Task<OperationResult<ClassProgressDto>> GetClassProgressForTeacherAsync(
        string maGiaoVien,
        int maLopHoc,
        CancellationToken cancellationToken)
    {
        var code = TextValue.Required(maGiaoVien);

        if (code is null)
        {
            return OperationResult<ClassProgressDto>.Forbidden(
                "Không xác định được giáo viên từ token.");
        }

        if (!await _lookupStore.TeacherAssignedToClassAsync(maLopHoc, code, cancellationToken))
        {
            return OperationResult<ClassProgressDto>.Forbidden(
                "Bạn không được phân công giảng dạy lớp này.");
        }

        var progress = await _sessionStore.GetClassProgressAsync(maLopHoc, cancellationToken);

        return progress is null
            ? OperationResult<ClassProgressDto>.NotFound($"Không tìm thấy lớp học có id = {maLopHoc}.")
            : OperationResult<ClassProgressDto>.Ok(progress);
    }

    public async Task<OperationResult<ClassProgressDto>> GetClassProgressForStudentAsync(
        string maHocVien,
        int maLopHoc,
        CancellationToken cancellationToken)
    {
        var code = TextValue.Required(maHocVien);

        if (code is null)
        {
            return OperationResult<ClassProgressDto>.Forbidden(
                "Không xác định được học viên từ token.");
        }

        if (!await _lookupStore.StudentInClassAsync(maLopHoc, code, cancellationToken))
        {
            return OperationResult<ClassProgressDto>.Forbidden("Bạn không theo học lớp này.");
        }

        var progress = await _sessionStore.GetClassProgressAsync(maLopHoc, cancellationToken);

        return progress is null
            ? OperationResult<ClassProgressDto>.NotFound($"Không tìm thấy lớp học có id = {maLopHoc}.")
            : OperationResult<ClassProgressDto>.Ok(progress);
    }

    public async Task<OperationResult<SyncSessionTeachersResponse>> SyncTeachersAsync(
        SyncSessionTeachersRequest request,
        CancellationToken cancellationToken)
    {
        if (request.MaLopHoc <= 0)
        {
            return OperationResult<SyncSessionTeachersResponse>.BadRequest(
                "Dữ liệu không hợp lệ.",
                ["Mã lớp học phải lớn hơn 0."]);
        }

        var outcome = await _sessionStore.SyncTeachersAsync(request.MaLopHoc, cancellationToken);

        if (!outcome.ClassFound)
        {
            return OperationResult<SyncSessionTeachersResponse>.NotFound(
                $"Không tìm thấy lớp học có id = {request.MaLopHoc}.");
        }

        var response = new SyncSessionTeachersResponse
        {
            MaLopHoc = request.MaLopHoc,
            TongSoCa = outcome.TongSoCa,
            SoCaCapNhat = outcome.SoCaCapNhat,
            SoCaKhongDoi = outcome.SoCaKhongDoi,
            SoCaBoQua = outcome.SoCaBoQua,
            MaGiaoVienChinh = outcome.MaGiaoVienChinh,
            MaGiaoVienNuocNgoai = outcome.MaGiaoVienNuocNgoai,
            MaTroGiang = outcome.MaTroGiang
        };

        return OperationResult<SyncSessionTeachersResponse>.Ok(response);
    }

    // ========================================================================
    // PRIVATE HELPERS
    // ========================================================================

    private static void ValidateTimes(
        TimeOnly gioBatDau,
        TimeOnly gioKetThuc,
        DateOnly ngayHoc,
        List<string> errors)
    {
        if (ngayHoc == default)
        {
            errors.Add("Ngày học là bắt buộc.");
        }

        if (gioBatDau == default)
        {
            errors.Add("Giờ bắt đầu là bắt buộc.");
        }

        // Mỗi buổi cố định 2 GIỜ → giờ bắt đầu phải trước 22:00 để kết thúc trong cùng ngày.
        if (gioBatDau >= new TimeOnly(22, 0))
        {
            errors.Add("Ca học kéo dài 2 giờ nên giờ bắt đầu phải trước 22:00.");
        }

        if (gioKetThuc == default)
        {
            errors.Add("Giờ kết thúc là bắt buộc.");
        }

        if (gioBatDau != default && gioKetThuc != default && gioKetThuc <= gioBatDau)
        {
            errors.Add("Giờ kết thúc phải sau giờ bắt đầu.");
        }
    }

    /// <summary>Giáo viên phải có hồ sơ "Giáo viên", trợ giảng phải có hồ sơ "Trợ giảng", và không trùng nhau.</summary>
    private async Task<List<string>> ValidateTeachersAsync(
        string? maGiaoVien,
        string? maTroGiang,
        CancellationToken cancellationToken)
    {
        var errors = new List<string>();

        if (!string.IsNullOrWhiteSpace(maGiaoVien))
        {
            var code = maGiaoVien.Trim();
            var loai = await _referenceStore.GetTeacherTypeAsync(code, cancellationToken);

            if (loai is null)
            {
                errors.Add($"Không tìm thấy giáo viên '{code}'.");
            }
            else if (!TeacherTypes.IsTeacherType(loai))
            {
                errors.Add($"'{code}' là '{loai}', không thể đảm nhận vai trò giáo viên thực tế.");
            }
        }

        if (!string.IsNullOrWhiteSpace(maTroGiang))
        {
            var code = maTroGiang.Trim();
            var loai = await _referenceStore.GetTeacherTypeAsync(code, cancellationToken);

            if (loai is null)
            {
                errors.Add($"Không tìm thấy trợ giảng '{code}'.");
            }
            else if (loai != TeacherTypes.TroGiang)
            {
                errors.Add($"'{code}' là '{loai}', không thể đảm nhận vai trò trợ giảng thực tế.");
            }
        }

        if (!string.IsNullOrWhiteSpace(maGiaoVien)
            && !string.IsNullOrWhiteSpace(maTroGiang)
            && string.Equals(maGiaoVien.Trim(), maTroGiang.Trim(), StringComparison.Ordinal))
        {
            errors.Add("Giáo viên và trợ giảng không được là cùng một người.");
        }

        return errors;
    }

    /// <summary>Trả về mô tả xung đột, hoặc <c>null</c> nếu không xung đột.</summary>
    private async Task<string?> DetectConflictAsync(
        int maPhongHoc,
        DateOnly ngayHoc,
        TimeOnly gioBatDau,
        TimeOnly gioKetThuc,
        int maLopHoc,
        string? maGiaoVien,
        string? maTroGiang,
        int? exceptId,
        CancellationToken cancellationToken)
    {
        var gv = string.IsNullOrWhiteSpace(maGiaoVien) ? null : maGiaoVien.Trim();
        var tg = string.IsNullOrWhiteSpace(maTroGiang) ? null : maTroGiang.Trim();

        // 1 query lấy mọi ca chồng giờ trong ngày → báo lỗi CỤ THỂ (lớp nào, mấy giờ).
        var trung = await _sessionStore.FindConflictsAsync(
            maPhongHoc, ngayHoc, gioBatDau, gioKetThuc, gv, tg, exceptId, cancellationToken);

        if (trung.Count > 0)
        {
            var trungPhong = trung.Where(x => x.MaPhongHoc == maPhongHoc).ToList();

            if (trungPhong.Count > 0)
            {
                return $"Phòng '{trungPhong[0].TenPhong}' đã có ca học trùng giờ: {MoTaCacCa(trungPhong)}. "
                       + "Hãy chọn phòng khác hoặc đổi giờ.";
            }

            if (gv is not null)
            {
                var trungGv = trung
                    .Where(x => x.MaGiaoVien == gv || x.MaTroGiang == gv)
                    .ToList();

                if (trungGv.Count > 0)
                {
                    return $"Giáo viên '{gv}' đã có ca dạy trùng giờ: {MoTaCacCa(trungGv)}. "
                           + "Hãy chọn giáo viên khác hoặc đổi giờ.";
                }
            }

            if (tg is not null)
            {
                var trungTg = trung
                    .Where(x => x.MaGiaoVien == tg || x.MaTroGiang == tg)
                    .ToList();

                if (trungTg.Count > 0)
                {
                    return $"Trợ giảng '{tg}' đã có ca trùng giờ: {MoTaCacCa(trungTg)}. "
                           + "Hãy chọn trợ giảng khác hoặc đổi giờ.";
                }
            }
        }

        if (await _sessionStore.HasSameClassSameDayAsync(maLopHoc, ngayHoc, exceptId, cancellationToken))
        {
            return $"Lớp này đã có ca học trong ngày {ngayHoc:dd/MM/yyyy}.";
        }

        return null;
    }

    /// <summary>Mô tả tối đa 3 ca bị trùng: "lớp A — Tên · 18:00–20:00 · 07/12/2026".</summary>
    private static string MoTaCacCa(IReadOnlyList<SessionConflictInfo> ca)
    {
        var dong = ca
            .Take(3)
            .Select(
                x => $"lớp {x.MaLop} — {x.TenLop} "
                     + $"({x.GioBatDau:HH\\:mm}–{x.GioKetThuc:HH\\:mm}, {x.NgayHoc:dd/MM/yyyy})")
            .ToList();

        var conLai = ca.Count > dong.Count ? $" (và {ca.Count - dong.Count} ca khác)" : string.Empty;

        return string.Join("; ", dong) + conLai;
    }

    private static bool IsEmptyUpdate(UpdateSessionRequest request)
        => request.MaPhongHoc is null
           && request.MaGiaoVienThucTe is null
           && request.MaTroGiangThucTe is null
           && request.NgayHoc is null
           && request.GioBatDau is null
           && request.GioKetThuc is null
           && request.NoiDungBaiHoc is null
           && request.LyDoThayDoi is null;
}
