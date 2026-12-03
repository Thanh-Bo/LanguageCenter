using LanguageCenter.WinForms.Api;
using LanguageCenter.WinForms.UI;

namespace LanguageCenter.WinForms.Dialogs;

/// <summary>
/// CHI TIẾT MỘT LỚP HỌC — xem ngay 2 danh sách cần thiết khi vận hành lớp:
/// <list type="bullet">
///   <item><b>Học viên trong lớp</b> — <c>GET /api/admin/enrollments</c> lọc theo <c>MaLopHoc</c>.</item>
///   <item><b>Giáo viên &amp; trợ giảng</b> — <c>GET /api/admin/teaching-assignments</c> lọc theo <c>MaLopHoc</c>.</item>
/// </list>
/// <para>
/// Vì sao lọc phía client: API admin <b>chưa có</b> endpoint
/// <c>GET /admin/classes/{id}/students</c> (route đó chỉ tồn tại cho giáo viên tự đăng nhập —
/// <c>TeacherSelfController</c>). Trang <c>UcXepLop</c> cũng làm đúng cách này nên dữ liệu
/// hiển thị khớp 100% với màn "Xếp học viên vào lớp".
/// </para>
/// </summary>
public sealed class FormChiTietLop : Form
{
    private readonly ClassListItemDto _lop;

    private readonly Label _lblTieuDe = new();
    private readonly Label _lblThongTin = new();
    private readonly Label _lblThongBao = new();
    private readonly TextBox _txtTimKiem = new();
    private readonly TabControl _tabs = new();
    private readonly TabPage _tabHocVien = new("Học viên");
    private readonly TabPage _tabGiaoVien = new("Giáo viên & trợ giảng");
    private readonly DataGridView _gridHocVien = new();
    private readonly DataGridView _gridGiaoVien = new();
    private readonly Button _btnTaiLai = UiHelpers.CreateSecondaryButton("Tải lại", 110, 36);
    private readonly Button _btnDong = UiHelpers.CreateSecondaryButton("Đóng", 100, 36);

    private IReadOnlyList<EnrollmentListItemDto> _hocVien = Array.Empty<EnrollmentListItemDto>();
    private IReadOnlyList<AssignmentListItemDto> _giaoVien = Array.Empty<AssignmentListItemDto>();

    public FormChiTietLop(ClassListItemDto lop)
    {
        _lop = lop;

        Text = $"Học viên & giáo viên — lớp {lop.MaLop}";
        StartPosition = FormStartPosition.CenterParent;
        MinimizeBox = false;
        ShowInTaskbar = false;
        ClientSize = new Size(1000, 640);
        MinimumSize = new Size(820, 560);
        BackColor = Color.White;
        Font = Theme.FontRegular;

        DungGiaoDien();
        KiemTraNhap.BatTuNoiChieuCao(this);

        Load += async (_, _) => await TaiAsync();
    }

    private void DungGiaoDien()
    {
        _lblTieuDe.Text = $"LỚP {_lop.MaLop} — {_lop.TenLop}";
        _lblTieuDe.Font = Theme.FontHeading;
        _lblTieuDe.ForeColor = Theme.Primary;
        _lblTieuDe.AutoSize = true;
        _lblTieuDe.Location = new Point(20, 16);

        _lblThongTin.Text = TaoThongTinLop(_lop);
        _lblThongTin.Font = Theme.FontSub;
        _lblThongTin.ForeColor = Theme.TextMedium;
        _lblThongTin.AutoSize = false;
        _lblThongTin.AutoEllipsis = true;
        _lblThongTin.Location = new Point(20, 46);
        _lblThongTin.Size = new Size(960, 42);
        _lblThongTin.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right;

        _txtTimKiem.PlaceholderText = "Tìm theo mã / họ tên / SĐT / email…";
        _txtTimKiem.Font = Theme.FontRegular;
        _txtTimKiem.Location = new Point(20, 96);
        _txtTimKiem.Size = new Size(380, 30);
        _txtTimKiem.Anchor = AnchorStyles.Top | AnchorStyles.Left;
        _txtTimKiem.TextChanged += (_, _) => ApDungLoc();

        // ---- Tab 1: học viên trong lớp ----
        DinhDangGrid(_gridHocVien);
        UiHelpers.DamBaoCot(_gridHocVien,
            ("MaHocVien", "Mã HV", 70),
            ("TenHocVien", "Họ và tên học viên", 160),
            ("NgaySinh", "Ngày sinh", 85),
            ("GioiTinh", "Giới tính", 65),
            ("SoDienThoai", "SĐT", 95),
            ("Email", "Email", 150),
            ("NgayXepLop", "Ngày xếp lớp", 95),
            ("HocPhi", "Học phí", 95),
            ("TrangThai", "Trạng thái", 95));
        _gridHocVien.Dock = DockStyle.Fill;

        _tabHocVien.Padding = new Padding(10);
        _tabHocVien.BackColor = Color.White;
        _tabHocVien.Controls.Add(_gridHocVien);

        // ---- Tab 2: giáo viên / trợ giảng được phân công ----
        DinhDangGrid(_gridGiaoVien);
        UiHelpers.DamBaoCot(_gridGiaoVien,
            ("VaiTro", "Vai trò phân công", 130),
            ("MaGiaoVien", "Mã GV/TG", 85),
            ("TenGiaoVien", "Họ tên nhân sự", 170),
            ("LoaiGiaoVien", "Loại nhân sự", 105),
            ("NgayBatDau", "Từ ngày", 85),
            ("NgayKetThuc", "Đến ngày", 85),
            ("TrangThai", "Trạng thái", 105));
        _gridGiaoVien.Dock = DockStyle.Fill;

        _tabGiaoVien.Padding = new Padding(10);
        _tabGiaoVien.BackColor = Color.White;
        _tabGiaoVien.Controls.Add(_gridGiaoVien);

        _tabs.Font = Theme.FontRegular;
        _tabs.Location = new Point(20, 136);
        _tabs.Size = new Size(960, 400);
        _tabs.Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right | AnchorStyles.Bottom;
        _tabs.TabPages.Add(_tabHocVien);
        _tabs.TabPages.Add(_tabGiaoVien);

        _lblThongBao.AutoSize = false;
        _lblThongBao.Size = new Size(700, 20);
        _lblThongBao.Location = new Point(20, 552);
        _lblThongBao.Anchor = AnchorStyles.Left | AnchorStyles.Bottom;
        _lblThongBao.ForeColor = Theme.Danger;
        _lblThongBao.Font = Theme.FontSub;

        _btnTaiLai.Location = new Point(744, 548);
        _btnTaiLai.Anchor = AnchorStyles.Right | AnchorStyles.Bottom;
        _btnTaiLai.Click += async (_, _) => await TaiAsync();

        _btnDong.Location = new Point(866, 548);
        _btnDong.Anchor = AnchorStyles.Right | AnchorStyles.Bottom;
        _btnDong.Click += (_, _) => Close();

        Controls.Add(_lblTieuDe);
        Controls.Add(_lblThongTin);
        Controls.Add(_txtTimKiem);
        Controls.Add(_tabs);
        Controls.Add(_lblThongBao);
        Controls.Add(_btnTaiLai);
        Controls.Add(_btnDong);

        CancelButton = _btnDong;
    }

    private static void DinhDangGrid(DataGridView grid)
    {
        UiHelpers.StyleGrid(grid);
        grid.AllowUserToAddRows = false;
        grid.AllowUserToDeleteRows = false;
        grid.AllowUserToResizeRows = false;
        grid.ReadOnly = true;
        grid.RowHeadersVisible = false;
        grid.AutoGenerateColumns = false;
        grid.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        grid.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        grid.MultiSelect = false;
        grid.Font = Theme.FontRegular;
    }

    /// <summary>"Thứ 2 · Thứ 4  18:00–20:00" — chuỗi lịch học đọc được, không phải mã số.</summary>
    private static string TaoThongTinLop(ClassListItemDto lop)
    {
        var phan = new List<string>
        {
            $"Khóa học: {lop.TenKhoaHoc}",
            $"Học vụ: {(string.IsNullOrWhiteSpace(lop.TenNhanVienHocVu) ? "—" : lop.TenNhanVienHocVu)}",
            $"Khai giảng: {UiHelpers.FormatDate(lop.NgayBatDau)}",
            $"Kết thúc dự kiến: {UiHelpers.FormatDate(lop.NgayKetThucDuKien)}"
        };

        var lich = TaoLichHoc(lop);

        if (lich.Length > 0)
        {
            phan.Add($"Lịch: {lich}");
        }

        var siSo = $"Sĩ số: {lop.SiSoHienTai}/{lop.SiSoToiDa}";

        if (lop.SiSoDuKien > 0)
        {
            siSo += $" (+{lop.SiSoDuKien} giữ chỗ)";
        }

        phan.Add(siSo);
        phan.Add($"Trạng thái: {lop.TrangThai}");

        return string.Join("    •    ", phan);
    }

    private static string TaoLichHoc(ClassListItemDto lop)
    {
        var thu = new List<string>();

        if (TenThu(lop.ThuBuoi1) is { } t1) thu.Add(t1);
        if (TenThu(lop.ThuBuoi2) is { } t2) thu.Add(t2);

        var text = string.Join(" · ", thu);

        if (lop.GioBatDau is { } bd && lop.GioKetThuc is { } kt)
        {
            text = text.Length > 0 ? $"{text}  {bd:HH\\:mm}–{kt:HH\\:mm}" : $"{bd:HH\\:mm}–{kt:HH\\:mm}";
        }

        return text;
    }

    /// <summary>1 → "Thứ 2" … 7 → "Chủ nhật"; null nếu chưa khai báo.</summary>
    private static string? TenThu(byte? thu) => thu switch
    {
        1 => "Thứ 2",
        2 => "Thứ 3",
        3 => "Thứ 4",
        4 => "Thứ 5",
        5 => "Thứ 6",
        6 => "Thứ 7",
        7 => "Chủ nhật",
        _ => null
    };

    private async Task TaiAsync()
    {
        _lblThongBao.Text = string.Empty;
        UseWaitCursor = true;

        var hocVienTask = AppSession.Api.GetAsync<PagedResult<EnrollmentListItemDto>>(
            QueryStringBuilder.Build("admin/enrollments", ("page", "1"), ("pageSize", "500")));

        var giaoVienTask = AppSession.Api.GetAsync<PagedResult<AssignmentListItemDto>>(
            QueryStringBuilder.Build("admin/teaching-assignments", ("page", "1"), ("pageSize", "500")));

        await Task.WhenAll(hocVienTask, giaoVienTask);

        UseWaitCursor = false;

        var loi = new List<string>();

        if (hocVienTask.Result.Success && hocVienTask.Result.Data is not null)
        {
            _hocVien = hocVienTask.Result.Data.Items;
        }
        else
        {
            _hocVien = Array.Empty<EnrollmentListItemDto>();
            loi.Add(string.IsNullOrWhiteSpace(hocVienTask.Result.ErrorMessage)
                ? "Không tải được danh sách học viên."
                : hocVienTask.Result.ErrorMessage);
        }

        if (giaoVienTask.Result.Success && giaoVienTask.Result.Data is not null)
        {
            _giaoVien = giaoVienTask.Result.Data.Items;
        }
        else
        {
            _giaoVien = Array.Empty<AssignmentListItemDto>();
            loi.Add(string.IsNullOrWhiteSpace(giaoVienTask.Result.ErrorMessage)
                ? "Không tải được danh sách phân công giảng dạy."
                : giaoVienTask.Result.ErrorMessage);
        }

        _lblThongBao.Text = string.Join("  •  ", loi);

        ApDungLoc();
    }

    /// <summary>Đổ 2 lưới theo ô tìm kiếm (lọc phía client, giống màn Xếp lớp).</summary>
    private void ApDungLoc()
    {
        var kw = _txtTimKiem.Text.Trim();

        FillHocVien(kw);
        FillGiaoVien(kw);

        _tabHocVien.Text = $"Học viên ({_gridHocVien.Rows.Count})";
        _tabGiaoVien.Text = $"Giáo viên & trợ giảng ({_gridGiaoVien.Rows.Count})";
    }

    private void FillHocVien(string kw)
    {
        _gridHocVien.Rows.Clear();

        foreach (var hv in _hocVien
                     .Where(x => x.MaLopHoc == _lop.MaLopHoc)
                     .Where(x => KhopTuKhoa(kw, x.MaHocVien, x.TenHocVien, x.SoDienThoai, x.Email))
                     .OrderBy(x => x.TenHocVien))
        {
            var row = _gridHocVien.Rows.Add(
                hv.MaHocVien,
                hv.TenHocVien,
                UiHelpers.FormatDate(hv.NgaySinh),
                string.IsNullOrWhiteSpace(hv.GioiTinh) ? "—" : hv.GioiTinh,
                string.IsNullOrWhiteSpace(hv.SoDienThoai) ? "—" : hv.SoDienThoai,
                string.IsNullOrWhiteSpace(hv.Email) ? "—" : hv.Email,
                UiHelpers.FormatDateTime(hv.NgayXepLop),
                $"{hv.HocPhiSauGiam:N0} đ",
                string.IsNullOrWhiteSpace(hv.TrangThaiDangKy) ? "—" : hv.TrangThaiDangKy);

            var cellTrangThai = _gridHocVien.Rows[row].Cells["TrangThai"];
            cellTrangThai.Style.ForeColor = UiHelpers.StatusColor(hv.TrangThaiDangKy);

            // Học phí: đã giảm thì hiện rõ mức giảm trong tooltip, không giấu số gốc.
            var cellHocPhi = _gridHocVien.Rows[row].Cells["HocPhi"];
            cellHocPhi.ToolTipText = hv.SoTienGiam > 0
                ? $"Học phí gốc: {hv.HocPhiGoc:N0} đ — giảm {hv.SoTienGiam:N0} đ — còn {hv.HocPhiSauGiam:N0} đ"
                : $"Học phí gốc: {hv.HocPhiGoc:N0} đ";
        }
    }

    private void FillGiaoVien(string kw)
    {
        _gridGiaoVien.Rows.Clear();

        foreach (var pc in _giaoVien
                     .Where(x => x.MaLopHoc == _lop.MaLopHoc)
                     .Where(x => KhopTuKhoa(kw, x.MaGiaoVien, x.TenGiaoVien, x.VaiTroPhanCong, x.LoaiGiaoVien))
                     .OrderBy(x => ThuTuVaiTro(x.VaiTroPhanCong))
                     .ThenBy(x => x.TenGiaoVien ?? string.Empty))
        {
            // MaGiaoVien NULL = khung phân công CHỜ gán người → hiện rõ để admin biết còn thiếu.
            var chuaGan = string.IsNullOrWhiteSpace(pc.MaGiaoVien);

            var row = _gridGiaoVien.Rows.Add(
                string.IsNullOrWhiteSpace(pc.VaiTroPhanCong) ? "—" : pc.VaiTroPhanCong,
                chuaGan ? "—" : pc.MaGiaoVien ?? "—",
                chuaGan ? "(chờ gán nhân sự)" : pc.TenGiaoVien ?? "—",
                string.IsNullOrWhiteSpace(pc.LoaiGiaoVien) ? "—" : pc.LoaiGiaoVien,
                UiHelpers.FormatDate(pc.NgayBatDau),
                UiHelpers.FormatDate(pc.NgayKetThuc),
                string.IsNullOrWhiteSpace(pc.TrangThai) ? "—" : pc.TrangThai);

            var cells = _gridGiaoVien.Rows[row].Cells;

            cells["TrangThai"].Style.ForeColor = UiHelpers.StatusColor(pc.TrangThai);

            if (chuaGan)
            {
                cells["MaGiaoVien"].Style.ForeColor = Theme.Warning;
                cells["TenGiaoVien"].Style.ForeColor = Theme.Warning;
                cells["TenGiaoVien"].ToolTipText =
                    "Khung phân công này chưa gán giáo viên. Sang màn 'Phân công giảng dạy' để gán.";
            }
        }
    }

    private static bool KhopTuKhoa(string kw, params string?[] giaTri)
    {
        if (string.IsNullOrWhiteSpace(kw))
        {
            return true;
        }

        return giaTri.Any(v => !string.IsNullOrWhiteSpace(v)
                               && v.Contains(kw, StringComparison.OrdinalIgnoreCase));
    }

    /// <summary>Giáo viên chính trước, rồi GV nước ngoài, trợ giảng cuối.</summary>
    private static int ThuTuVaiTro(string? vaiTro) => vaiTro switch
    {
        "Giáo viên chính" => 0,
        "Giáo viên nước ngoài" => 1,
        "Trợ giảng" => 2,
        _ => 3
    };
}
