using LanguageCenter.WinForms.Api;

namespace LanguageCenter.WinForms.Dialogs;

/// Thêm mới hoặc sửa hồ sơ giáo viên / trợ giảng.
/// <para>
/// <c>laTroGiang</c> quyết định form thuộc tab nào: tab Trợ giảng thì loại cố định là "Trợ giảng",
/// tab Giáo viên thì cố định là "Giáo viên" — người dùng không chọn được (tránh tạo sai mã GV/TG).
/// </para>
/// <para>
/// Ngày sinh luôn có (ai cũng có ngày sinh) và Giới tính chỉ chọn trong dropdown.
/// Ngày vào làm có ô chọn ngày kèm checkbox: mặc định là hôm nay khi tạo mới,
/// bỏ tick = "chưa xác định" (hồ sơ cũ chưa có dữ liệu).
/// </para>
public partial class FormSuaGiaoVien : Form
{
    private readonly string? _teacherId;
    private readonly bool _isEditMode;
    private readonly string _loaiGiaoVien;

    /// <summary>
    /// Ngày vào làm — có checkbox để biểu diễn "chưa xác định" (cột DB cho phép NULL).
    /// Dùng chung cho giáo viên trong nước, giáo viên nước ngoài và trợ giảng.
    /// </summary>
    private readonly DateTimePicker _dtpNgayVaoLam = new();

    public bool DataChanged { get; private set; }

            /// Loại hồ sơ cố định theo tab đang mở.
    private string LoaiGiaoVien => _loaiGiaoVien;

    /// <summary>Tab Trợ giảng hay không (chỉ ảnh hưởng nhãn hiển thị).</summary>
    private bool LaTroGiang => _loaiGiaoVien == TeacherTypes.TroGiang;

    /// <summary>
    /// Hồ sơ giáo viên nước ngoài: SĐT không bắt buộc và chấp nhận định dạng quốc tế
    /// (+1 415 555 0123, +44 20 7946 0958...). Giáo viên trong nước / trợ giảng vẫn là số VN 10 chữ số.
    /// </summary>
    private bool ChoPhepSoQuocTe => _loaiGiaoVien == TeacherTypes.GiaoVienNuocNgoai;

    /// Chế độ tạo mới.
    /// <param name="loaiGiaoVien">Giáo viên / Giáo viên nước ngoài / Trợ giảng.</param>
    public FormSuaGiaoVien(string loaiGiaoVien)
    {
        _isEditMode = false;
        _loaiGiaoVien = loaiGiaoVien;
        InitializeComponent();
        WireEvents();
        ConfigureForCreateMode();
        BocCucGon();
        UI.KiemTraNhap.BatTuNoiChieuCao(this);
    }

    /// Chế độ sửa.
    public FormSuaGiaoVien(string teacherId, string loaiGiaoVien)
    {
        _teacherId = teacherId;
        _isEditMode = true;
        _loaiGiaoVien = loaiGiaoVien;
        InitializeComponent();
        WireEvents();
        ConfigureForEditMode();
        BocCucGon();
        UI.KiemTraNhap.BatTuNoiChieuCao(this);
    }

    private void WireEvents()
    {
        btnCancel.Click += (_, _) => Close();

        // Ô SĐT: giáo viên nước ngoài cho phép số quốc tế; còn lại chỉ gõ chữ số, tối đa 10 ký tự.
        UI.KiemTraNhap.ChiNhapSoDienThoai(txtSoDienThoai, ChoPhepSoQuocTe);

        if (ChoPhepSoQuocTe)
        {
            txtSoDienThoai.PlaceholderText = "Không bắt buộc — ví dụ: +1 415 555 0123";
        }
    }

    private void ConfigureForCreateMode()
    {
        Text = $"Thêm {LoaiGiaoVien.ToLowerInvariant()} mới";
        cboGioiTinh.Items.AddRange(["Nam", "Nữ", "Khác"]);
        dtpNgaySinh.Value = DateTime.Today.AddYears(-25);

        // Trạng thái làm việc + Bằng cấp/Chứng chỉ chỉ có ý nghĩa với hồ sơ đã tồn tại.
        grpStatus.Visible = false;
        grpQualifications.Visible = false;
        var shift = (grpQualifications.Bottom + 16) - grpStatus.Top;
        lblMessage.Top -= shift;
        btnSave.Top -= shift;
        btnCancel.Top -= shift;
        ClientSize = new Size(ClientSize.Width, ClientSize.Height - shift);
    }

    private void ConfigureForEditMode()
    {
        Text = $"Sửa hồ sơ {LoaiGiaoVien.ToLowerInvariant()} — {_teacherId}";
        cboGioiTinh.Items.AddRange(["Nam", "Nữ", "Khác"]);
        cboTrangThai.Items.AddRange(WorkStatuses.All.ToArray());

        Load += async (_, _) => await LoadTeacherAsync();
    }

    private async Task LoadTeacherAsync()
    {
        SetBusy(true);

        var result = await AppSession.Api.GetAsync<TeacherDetailDto>($"admin/teachers/{_teacherId}");

        SetBusy(false);

        if (!result.Success || result.Data is null)
        {
            lblMessage.Text = result.ErrorMessage;
            btnSave.Enabled = false;
            return;
        }

        var teacher = result.Data;

        txtHoTen.Text = teacher.HoTen;

        // DropDownList: chọn theo index, không gán Text tự do.
        var chiSoGioiTinh = cboGioiTinh.Items.IndexOf(teacher.GioiTinh);
        cboGioiTinh.SelectedIndex = chiSoGioiTinh >= 0 ? chiSoGioiTinh : -1;

        txtEmail.Text = teacher.Email ?? string.Empty;
        txtSoDienThoai.Text = teacher.SoDienThoai ?? string.Empty;
        txtDiaChi.Text = teacher.DiaChi ?? string.Empty;
        txtChuyenMon.Text = teacher.ChuyenMon ?? string.Empty;

        if (teacher.SoNamKinhNghiem is { } soNam)
        {
            numSoNamKinhNghiem.Value = Math.Clamp(soNam, 0, 80);
        }

        dtpNgaySinh.Value = teacher.NgaySinh is { } ngaySinh
            ? ngaySinh.ToDateTime(TimeOnly.MinValue)
            : DateTime.Today.AddYears(-25);

        cboTrangThai.SelectedItem = teacher.TrangThai;

        // Ngày vào làm: hồ sơ cũ có thể chưa có → để trống thay vì tự bịa ngày hôm nay.
        if (teacher.NgayVaoLam is { } ngayVaoLam)
        {
            _dtpNgayVaoLam.Value = ngayVaoLam.ToDateTime(TimeOnly.MinValue);
            _dtpNgayVaoLam.Checked = true;
        }
        else
        {
            _dtpNgayVaoLam.Checked = false;
        }

        // Ưu tiên nội dung gõ tay; hồ sơ cũ chưa có thì lấy từ bảng BangCap / ChungChi (nếu có).
        _txtBangCap.Text = !string.IsNullOrWhiteSpace(teacher.GhiChuBangCap)
            ? teacher.GhiChuBangCap
            : (teacher.BangCaps.Count == 0 && teacher.ChungChis.Count == 0
                ? string.Empty
                : BuildQualificationsText(teacher));
    }

    private static string BuildQualificationsText(TeacherDetailDto teacher)
    {
        var lines = new List<string>();

        if (teacher.BangCaps.Count == 0 && teacher.ChungChis.Count == 0)
        {
            return "Chưa có bằng cấp / chứng chỉ nào được ghi nhận.";
        }

        if (teacher.BangCaps.Count > 0)
        {
            lines.Add("Bằng cấp:");
            lines.AddRange(teacher.BangCaps.Select(b =>
                $"  - {b.TenBangCap}" + (b.ChuyenNganh is null ? "" : $" — {b.ChuyenNganh}")
                    + (b.NamTotNghiep is null ? "" : $" ({b.NamTotNghiep})")));
        }

        if (teacher.ChungChis.Count > 0)
        {
            if (lines.Count > 0) lines.Add(string.Empty);
            lines.Add("Chứng chỉ:");
            lines.AddRange(teacher.ChungChis.Select(c =>
                $"  - {c.TenChungChi}" + (c.KetQua is null ? "" : $" — {c.KetQua}")
                    + (c.NgayHetHan is null ? "" : $" (hạn {UI.UiHelpers.FormatDate(c.NgayHetHan)})")));
        }

        return string.Join('\n', lines);
    }

    private async void BtnSave_Click(object? sender, EventArgs e)
    {
        lblMessage.ForeColor = UI.Theme.Danger;
        lblMessage.Text = string.Empty;

        if (!KiemTraDuLieuHopLe())
        {
            return;
        }

        SetBusy(true);

        if (_isEditMode)
        {
            await SaveEditAsync();
        }
        else
        {
            await SaveCreateAsync();
        }

        SetBusy(false);
    }

    private async Task SaveCreateAsync()
    {
        var request = new CreateTeacherRequest
        {
            HoTen = txtHoTen.Text.Trim(),
            NgaySinh = DateOnly.FromDateTime(dtpNgaySinh.Value),
            GioiTinh = NullIfEmpty(cboGioiTinh.Text),
            Email = txtEmail.Text.Trim(),
            SoDienThoai = NullIfEmpty(txtSoDienThoai.Text),
            DiaChi = NullIfEmpty(txtDiaChi.Text),
            LoaiGiaoVien = LoaiGiaoVien,
            ChuyenMon = NullIfEmpty(txtChuyenMon.Text),
            SoNamKinhNghiem = (int)numSoNamKinhNghiem.Value,
            NgayVaoLam = NgayVaoLamDaChon(),
            GhiChuBangCap = NullIfEmpty(_txtBangCap.Text)
        };

        var result = await AppSession.Api.PostAsync<CreateTeacherResponse>("admin/teachers", request);

        if (!result.Success || result.Data is null)
        {
            lblMessage.Text = FormatError(result);
            return;
        }

        DataChanged = true;

        using var dialog = new FormKetQuaMatKhau(
            "Đã tạo hồ sơ giáo viên / trợ giảng",
            $"{result.Data.Message}\nMã: {result.Data.TeacherId} ({result.Data.LoaiGiaoVien})",
            result.Data.Username,
            result.Data.TemporaryPassword);
        dialog.ShowDialog(this);

        Close();
    }

    private async Task SaveEditAsync()
    {
        var request = new UpdateTeacherRequest
        {
            HoTen = txtHoTen.Text.Trim(),
            NgaySinh = DateOnly.FromDateTime(dtpNgaySinh.Value),
            GioiTinh = NullIfEmpty(cboGioiTinh.Text),
            Email = NullIfEmpty(txtEmail.Text),
            SoDienThoai = NullIfEmpty(txtSoDienThoai.Text),
            DiaChi = NullIfEmpty(txtDiaChi.Text),
            ChuyenMon = NullIfEmpty(txtChuyenMon.Text),
            SoNamKinhNghiem = (int)numSoNamKinhNghiem.Value,
            NgayVaoLam = NgayVaoLamDaChon(),
            GhiChuBangCap = _txtBangCap.Text.Trim(),
            TrangThai = cboTrangThai.SelectedItem as string
        };

        var result = await AppSession.Api.PatchAsync<TeacherDetailDto>($"admin/teachers/{_teacherId}", request);

        if (!result.Success)
        {
            lblMessage.Text = FormatError(result);
            return;
        }

        DataChanged = true;
        UI.KiemTraNhap.HienThiThanhCong(lblMessage, "Đã lưu thay đổi.");
    }

    /// <summary>
    /// Kiểm tra dữ liệu nhập trước khi gọi API — cùng quy tắc với backend để báo lỗi ngay tại form.
    /// Ô sai được tô đỏ, danh sách lỗi hiển thị bên dưới và con trỏ nhảy về ô sai đầu tiên.
    /// </summary>
    private bool KiemTraDuLieuHopLe()
    {
        var controls = new Control[]
        {
            txtHoTen, txtEmail, txtSoDienThoai, txtDiaChi, txtChuyenMon, cboGioiTinh, dtpNgaySinh, _dtpNgayVaoLam
        };
        UI.KiemTraNhap.BoDanhDau(controls);

        var loi = new List<string>();

        UI.KiemTraNhap.BatBuoc(txtHoTen, "Họ tên", loi, minLength: 2);
        UI.KiemTraNhap.DoDai(txtHoTen, "Họ tên", 150, loi);
        UI.KiemTraNhap.Email(txtEmail, "Email", loi);
        UI.KiemTraNhap.SoDienThoai(txtSoDienThoai, "Số điện thoại", loi, ChoPhepSoQuocTe);
        UI.KiemTraNhap.DoDai(txtDiaChi, "Địa chỉ", 500, loi);
        UI.KiemTraNhap.DoDai(txtChuyenMon, "Chuyên môn", 500, loi);
        UI.KiemTraNhap.NgaySinh(dtpNgaySinh, "Ngày sinh", loi);

        // Bỏ tick = chưa xác định ngày vào làm (hợp lệ). Có tick thì không được ở tương lai
        // — khớp quy tắc ValidateCreate/ValidateUpdate của TeacherService.
        if (_dtpNgayVaoLam.Checked && _dtpNgayVaoLam.Value.Date > DateTime.Today)
        {
            UI.KiemTraNhap.DanhDauLoi(_dtpNgayVaoLam);
            loi.Add("Ngày vào làm: không được ở tương lai.");
        }

        // Giáo viên / trợ giảng phải từ đủ 18 tuổi trở lên.
        UI.KiemTraNhap.TuoiToiThieu(dtpNgaySinh, "Ngày sinh", 18, loi, LoaiGiaoVien.ToLowerInvariant());

        // Tạo mới: bắt buộc đủ thông tin để hồ sơ dùng được ngay (lịch dạy, liên hệ).
        if (!_isEditMode)
        {
            UI.KiemTraNhap.ChonBatBuoc(cboGioiTinh, "Giới tính", loi);

            if (!ChoPhepSoQuocTe && string.IsNullOrWhiteSpace(txtSoDienThoai.Text))
            {
                UI.KiemTraNhap.DanhDauLoi(txtSoDienThoai);
                loi.Add("Số điện thoại: bắt buộc nhập.");
            }

            if (string.IsNullOrWhiteSpace(txtDiaChi.Text))
            {
                UI.KiemTraNhap.DanhDauLoi(txtDiaChi);
                loi.Add("Địa chỉ: bắt buộc nhập.");
            }

            if (string.IsNullOrWhiteSpace(txtChuyenMon.Text))
            {
                UI.KiemTraNhap.DanhDauLoi(txtChuyenMon);
                loi.Add("Chuyên môn: bắt buộc nhập.");
            }
        }

        UI.KiemTraNhap.HienThiLoiTuDong(lblMessage, loi);

        if (loi.Count > 0)
        {
            UI.KiemTraNhap.FocusLoi(controls);
            return false;
        }

        return true;
    }

    private static string? NullIfEmpty(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    /// <summary>
    /// Ngày vào làm đang chọn — <c>null</c> khi admin bỏ tick "chưa xác định".
    /// <para>
    /// Lưu ý: ở chế độ Sửa, gửi <c>null</c> nghĩa là "không đổi" (PATCH), nên bỏ tick
    /// không xoá được ngày đã lưu — đúng ngữ nghĩa hiện tại của API.
    /// </para>
    /// </summary>
    private DateOnly? NgayVaoLamDaChon()
        => _dtpNgayVaoLam.Checked ? DateOnly.FromDateTime(_dtpNgayVaoLam.Value.Date) : null;

    private static string FormatError<T>(ApiResult<T> result)
        => result.Errors.Count > 0
            ? string.Join("\n", result.Errors.Select(e => "• " + e))
            : result.ErrorMessage;

    private void SetBusy(bool busy)
    {
        UseWaitCursor = busy;
        btnSave.Enabled = !busy;
        btnCancel.Enabled = !busy;
    }
}
