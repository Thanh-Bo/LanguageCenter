using LanguageCenter.Application.Common;
using LanguageCenter.Application.Sessions.Models;

namespace LanguageCenter.Application.Abstractions;

/// <summary>Cổng truy cập ca học thực tế (<c>CaHoc</c>).</summary>
public interface ISessionStore
{
    Task<PagedResult<SessionListItemDto>> ListAsync(
        SessionListQuery query,
        CancellationToken cancellationToken);

    Task<SessionDetailDto?> GetDetailAsync(int maCaHoc, CancellationToken cancellationToken);

    Task<bool> ExistsAsync(int maCaHoc, CancellationToken cancellationToken);

    Task<int> CountAttendanceAsync(int maCaHoc, CancellationToken cancellationToken);

    /// <summary>Đã có ca học cùng lớp + cùng ngày chưa (chống trùng vô lý).</summary>
    Task<bool> HasSameClassSameDayAsync(
        int maLopHoc,
        DateOnly ngayHoc,
        int? exceptId,
        CancellationToken cancellationToken);

    /// <summary>
    /// Danh sách ca học KHÁC trùng ngày + giờ chồng lấn (bỏ ca đã hủy) — dùng để báo lỗi
    /// cụ thể: trùng phòng nào / lớp nào / mấy giờ. Lọc theo phòng, giáo viên, trợ giảng.
    /// </summary>
    Task<IReadOnlyList<SessionConflictInfo>> FindConflictsAsync(
        int maPhongHoc,
        DateOnly ngayHoc,
        TimeOnly gioBatDau,
        TimeOnly gioKetThuc,
        string? maGiaoVien,
        string? maTroGiang,
        int? exceptId,
        CancellationToken cancellationToken);

    Task<WriteResult> CreateAsync(CreateSessionRequest request, CancellationToken cancellationToken);

    Task<WriteOutcome> UpdateAsync(
        int maCaHoc,
        UpdateSessionRequest changes,
        CancellationToken cancellationToken);

    Task<WriteOutcome> UpdateStatusAsync(
        int maCaHoc,
        string trangThai,
        CancellationToken cancellationToken);

    Task<WriteOutcome> DeleteAsync(int maCaHoc, CancellationToken cancellationToken);

    /// <summary>
    /// Sinh ĐÚNG 20 buổi (10 tuần × 2 buổi) cho lớp của lịch định kỳ — idempotent, có transaction.
    /// Tự dời buổi trùng ngày lễ và gắn nội dung bài học theo số buổi.
    /// </summary>
    Task<GenerateOutcome> GenerateSessionsAsync(
        int maLichHoc,
        bool boQuaThieuNoiDung,
        CancellationToken cancellationToken);

    /// <summary>
    /// Gợi ý toàn bộ thông tin cho ca học kế tiếp của lớp theo một lịch định kỳ:
    /// buổi thứ mấy, ngày, giờ, phòng, giáo viên, trợ giảng, nội dung, loại buổi.
    /// <c>null</c> nếu lịch / lớp không tồn tại.
    /// <para>
    /// <paramref name="maLichHoc"/> để trống → tự chọn lịch theo parity
    /// (buổi lẻ → tuyến Thứ buổi 1; buổi chẵn → Thứ buổi 2).
    /// </para>
    /// </summary>
    Task<SessionSuggestionDto?> GetSuggestionAsync(
        int maLopHoc,
        int? maLichHoc,
        CancellationToken cancellationToken);

    /// <summary>
    /// Cập nhật NỘI DUNG + LOẠI BUỔI cho các ca CHƯA DIỄN RA của mọi lớp thuộc khóa,
    /// lấy lại từ syllabus hiện tại. Trả về số ca đã cập nhật.
    /// </summary>
    Task<int> SyncLessonContentsAsync(int maKhoaHoc, CancellationToken cancellationToken);

    Task<IReadOnlyList<SessionListItemDto>> ListByClassIdsAsync(
        IReadOnlyList<int> classIds,
        DateOnly? tuNgay,
        DateOnly? denNgay,
        CancellationToken cancellationToken);

    Task<IReadOnlyList<SessionListItemDto>> ListByTeacherAsync(
        string maGiaoVien,
        DateOnly? tuNgay,
        DateOnly? denNgay,
        CancellationToken cancellationToken);

    /// <summary>Các lớp giáo viên/trợ giảng đang được phân công giảng dạy.</summary>
    Task<IReadOnlyList<TeacherClassDto>> ListTeacherClassesAsync(
        string maGiaoVien,
        CancellationToken cancellationToken);

    /// <summary>
    /// Tiến độ từng buổi của lớp (buổi thứ mấy, ngày, loại buổi, đã học chưa,
    /// buổi hiện tại) — null nếu lớp không tồn tại.
    /// </summary>
    Task<ClassProgressDto?> GetClassProgressAsync(
        int maLopHoc,
        CancellationToken cancellationToken);

    /// <summary>
    /// Đồng bộ lại giáo viên cho các ca CHƯA diễn ra của lớp theo quy ước
    /// "buổi đầu tuần = GV nước ngoài, buổi còn lại = GV chính".
    /// Dùng cho các lớp đã sinh buổi TRƯỚC khi có phân công GV nước ngoài.
    /// </summary>
    Task<SyncTeachersOutcome> SyncTeachersAsync(
        int maLopHoc,
        CancellationToken cancellationToken);

    /// <summary>
    /// Chốt trạng thái ca học theo NGÀY (idempotent, không đụng ca Đã hủy):
    /// <list type="bullet">
    /// <item>Ngày đã qua + Chưa diễn ra / Đang diễn ra  → Đã hoàn thành</item>
    /// <item>Ngày còn ở tương lai + Đang diễn ra  → Chưa diễn ra</item>
    /// </list>
    /// </summary>
    Task<SettleSessionsOutcome> SettleByDateAsync(
        DateOnly homNay,
        int? maLopHoc,
        CancellationToken cancellationToken);
}

/// <summary>Kết quả tạo ca học hàng loạt từ lịch định kỳ.</summary>
public sealed record GenerateOutcome(
    bool ScheduleFound,
    int MaLichHoc,
    DateOnly TuNgay,
    DateOnly DenNgay,
    DateOnly? ApDungTuThucTe,
    DateOnly? ApDungDenThucTe,
    int TongNgayKhop,
    IReadOnlyList<DateOnly> NgayTao,
    IReadOnlyList<DateOnly> NgayDaCo,
    IReadOnlyList<GenerateConflict> NgayXungDot)
{
    /// <summary>Lỗi nghiệp vụ (ví dụ chưa đủ 2 lịch học) — có giá trị thì trả 400 cho client.</summary>
    public string? Loi { get; init; }
}

/// <summary>Một ngày không tạo được ca học và lý do.</summary>
public sealed record GenerateConflict(DateOnly NgayHoc, string LyDo);

/// <summary>Kết quả chốt trạng thái ca học theo ngày.</summary>
public sealed record SettleSessionsOutcome(
    DateOnly NgayChot,
    int SoCaDaChot,
    int SoCaMoLai)
{
    /// <summary>Lớp được giới hạn (null = toàn bộ).</summary>
    public int? MaLopHoc { get; init; }
}

/// <summary>Kết quả đồng bộ giáo viên cho ca học đã sinh.</summary>
public sealed record SyncTeachersOutcome(
    bool ClassFound,
    int TongSoCa,
    int SoCaCapNhat,
    int SoCaKhongDoi,
    int SoCaBoQua,
    string? MaGiaoVienChinh,
    string? MaGiaoVienNuocNgoai,
    string? MaTroGiang);