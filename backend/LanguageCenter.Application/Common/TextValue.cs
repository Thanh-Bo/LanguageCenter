namespace LanguageCenter.Application.Common;

/// <summary>Chuẩn hoá chuỗi nhập từ client: cắt khoảng trắng, chuỗi rỗng/trắng -> null.</summary>
public static class TextValue
{
    /// <summary>Cắt khoảng trắng. Trả <c>null</c> nếu chuỗi null/rỗng/toàn khoảng trắng.</summary>
    public static string? Optional(string? value)
        => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    /// <summary>Cắt khoảng trắng. Trả <c>null</c> nếu rỗng — dùng cho field bắt buộc để service tự báo lỗi.</summary>
    public static string? Required(string? value)
        => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    /// <summary>Ngày sinh hợp lệ: không ở tương lai, không quá cũ (>= năm 1900).</summary>
    public static bool IsPlausibleBirthDate(DateOnly ngaySinh, out string? error)
    {
        if (ngaySinh == default)
        {
            error = "Ngày sinh là bắt buộc.";
            return false;
        }

        if (ngaySinh > DateOnly.FromDateTime(DateTime.Today))
        {
            error = "Ngày sinh không được ở tương lai.";
            return false;
        }

        if (ngaySinh.Year < 1900)
        {
            error = "Ngày sinh không hợp lệ (trước năm 1900).";
            return false;
        }

        error = null;
        return true;
    }

    /// <summary>
    /// Kiểm tra đủ tuổi tối thiểu tại thời điểm hiện tại.
    /// <para>Quy tắc nghiệp vụ: học viên <b>từ 3 tuổi trở lên</b>, nhân viên <b>từ 18 tuổi trở lên</b>.</para>
    /// </summary>
    /// <param name="doiTuong">Chủ thể trong thông báo lỗi — "Học viên" / "Nhân viên".</param>
    public static bool IsOldEnough(DateOnly ngaySinh, int tuoiToiThieu, out string? error, string doiTuong = "Học viên")
    {
        error = null;

        if (ngaySinh == default)
        {
            return true; // đã có IsPlausibleBirthDate báo lỗi
        }

        var tuoi = TinhTuoi(ngaySinh, DateOnly.FromDateTime(DateTime.Today));

        if (tuoi < tuoiToiThieu)
        {
            error = $"{doiTuong} phải từ {tuoiToiThieu} tuổi trở lên (hiện {tuoi} tuổi, sinh {ngaySinh:dd/MM/yyyy}).";
            return false;
        }

        return true;
    }

    /// <summary>Tuổi tròn tại một mốc thời gian.</summary>
    public static int TinhTuoi(DateOnly ngaySinh, DateOnly moc)
    {
        var tuoi = moc.Year - ngaySinh.Year;

        if (moc < ngaySinh.AddYears(tuoi))
        {
            tuoi--;
        }

        return tuoi;
    }

    /// <summary>
    /// Số điện thoại Việt Nam: không bắt buộc; nếu nhập thì <b>chỉ chữ số</b>,
    /// <b>bắt đầu bằng số 0</b> và <b>đúng 10 chữ số</b>.
    /// </summary>
    public static bool IsPlausiblePhone(string? phone, out string? error)
        => IsPlausiblePhone(phone, choPhepQuocTe: false, out error);

    /// <summary>
    /// Số điện thoại — <b>không bắt buộc</b> (để trống luôn hợp lệ).
    /// <para>
    /// <paramref name="choPhepQuocTe"/> = <c>false</c>: số Việt Nam — chỉ chữ số,
    /// bắt đầu bằng 0, đúng 10 chữ số.
    /// </para>
    /// <para>
    /// <paramref name="choPhepQuocTe"/> = <c>true</c>: số quốc tế — cho dấu <c>+</c> ở đầu và
    /// các dấu phân cách khoảng trắng <c>-</c> <c>.</c> <c>(</c> <c>)</c>; phải có 8–15 chữ số
    /// (giới hạn E.164) và tối đa 20 ký tự (khớp cột <c>GiaoVien.SoDienThoai</c>).
    /// Dùng cho hồ sơ <c>TeacherTypes.GiaoVienNuocNgoai</c>.
    /// </para>
    /// </summary>
    public static bool IsPlausiblePhone(string? phone, bool choPhepQuocTe, out string? error)
    {
        error = null;

        if (string.IsNullOrWhiteSpace(phone))
        {
            return true; // không bắt buộc
        }

        var trimmed = phone.Trim();

        return choPhepQuocTe
            ? IsPlausibleInternationalPhone(trimmed, out error)
            : IsPlausibleVietnamPhone(trimmed, out error);
    }

    /// <summary>
    /// Chuẩn hoá số điện thoại đã qua kiểm tra để so trùng / lưu:
    /// bỏ khoảng trắng và dấu phân cách, giữ <c>+</c> ở đầu (nếu có).
    /// <para>Ví dụ: <c>"+1 (415) 555-0123"</c> → <c>"+14155550123"</c>.</para>
    /// </summary>
    public static string NormalizePhone(string phone)
    {
        var trimmed = phone.Trim();
        var digits = new string(trimmed.Where(char.IsDigit).ToArray());

        return trimmed.StartsWith('+') ? "+" + digits : digits;
    }

    private static bool IsPlausibleVietnamPhone(string trimmed, out string? error)
    {
        error = null;

        if (trimmed.Any(c => !char.IsDigit(c)))
        {
            error = "Số điện thoại chỉ được chứa chữ số (không chữ, không khoảng trắng, không ký tự đặc biệt).";
            return false;
        }

        if (!trimmed.StartsWith('0'))
        {
            error = "Số điện thoại phải bắt đầu bằng số 0.";
            return false;
        }

        if (trimmed.Length != 10)
        {
            error = $"Số điện thoại phải có đúng 10 chữ số (hiện có {trimmed.Length}).";
            return false;
        }

        return true;
    }

    private static bool IsPlausibleInternationalPhone(string trimmed, out string? error)
    {
        error = null;

        if (trimmed.Length > 20)
        {
            error = $"Số điện thoại tối đa 20 ký tự (hiện có {trimmed.Length}).";
            return false;
        }

        // '+' chỉ được đứng ở vị trí đầu tiên.
        var thanSo = trimmed.StartsWith('+') ? trimmed[1..] : trimmed;

        if (thanSo.Length == 0)
        {
            error = "Số điện thoại không hợp lệ (chỉ có dấu '+').";
            return false;
        }

        if (thanSo.Any(c => !char.IsDigit(c) && c is not (' ' or '-' or '.' or '(' or ')')))
        {
            error = "Số điện thoại quốc tế chỉ được chứa chữ số, khoảng trắng và các dấu + - . ( ).";
            return false;
        }

        var soChuSo = thanSo.Count(char.IsDigit);

        if (soChuSo is < 8 or > 15)
        {
            error = $"Số điện thoại quốc tế phải có từ 8 đến 15 chữ số (hiện có {soChuSo}).";
            return false;
        }

        return true;
    }
}
