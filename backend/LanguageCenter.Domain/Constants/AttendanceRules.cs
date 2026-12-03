namespace LanguageCenter.Domain.Constants;

/// <summary>
/// Quy tắc ĐIỂM DANH ca học.
/// <para>
/// Mặc định SIẾT: chỉ được điểm danh trong đúng khung giờ của ca
/// (ví dụ ca 18:00–20:00 thì chỉ điểm danh từ 18:00 đến 20:00 ngày học).
/// Quản trị viên / Nhân viên học vụ được MIỄN ràng buộc giờ để xử lý ngoại lệ,
/// điểm danh bù cho các buổi đã qua.
/// </para>
/// </summary>
public static class AttendanceRules
{
    /// <summary>Số phút MỞ CỬA điểm danh TRƯỚC giờ bắt đầu của ca (0 = đúng giờ bắt đầu).</summary>
    public const int PhutMoTruoc = 0;

    /// <summary>
    /// Số phút CÒN nhận điểm danh SAU giờ kết thúc của ca (0 = đúng giờ kết thúc).
    /// <para>Tăng lên (ví dụ 15) nếu giáo viên hay bấm muộn sau khi tan lớp.</para>
    /// </summary>
    public const int PhutDongSau = 0;
}
