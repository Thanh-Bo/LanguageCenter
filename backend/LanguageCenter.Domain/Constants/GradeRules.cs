namespace LanguageCenter.Domain.Constants;

/// <summary>
/// Quy tắc xét ĐẠT / KHÔNG ĐẠT của ĐIỂM TỔNG KẾT (thang 10).
/// <para>
/// Quy ước của trung tâm: <b>tổng kết ≥ 5.0 là Đạt (qua), dưới 5.0 là Không đạt (rớt)</b>.
/// Chỉ xét khi học viên đã có đủ điểm của mọi đầu điểm; chưa đủ thì kết quả = <c>null</c>
/// (giao diện hiện "Thiếu điểm").
/// </para>
/// </summary>
public static class GradeRules
{
    /// <summary>Điểm tổng kết tối thiểu để ĐẠT (thang 10).</summary>
    public const decimal DiemDatToiThieu = 5m;

    /// <summary>Thang điểm của điểm tổng kết.</summary>
    public const decimal ThangDiem = 10m;

    /// <summary>Tổng kết có đạt hay không (null = chưa có tổng kết).</summary>
    public static bool LaDat(decimal? diemTongKet)
        => diemTongKet is { } diem && diem >= DiemDatToiThieu;

    /// <summary>
    /// Kết quả hiển thị: <c>"Đạt"</c> / <c>"Không đạt"</c>,
    /// hoặc <c>null</c> khi chưa đủ điểm để tính tổng kết.
    /// </summary>
    public static string? KetQua(decimal? diemTongKet)
        => diemTongKet is null
            ? null
            : LaDat(diemTongKet) ? GradeResults.Dat : GradeResults.KhongDat;
}
