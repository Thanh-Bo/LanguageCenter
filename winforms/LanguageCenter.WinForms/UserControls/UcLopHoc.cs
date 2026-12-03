using LanguageCenter.WinForms.Api;
using LanguageCenter.WinForms.Dialogs;
using LanguageCenter.WinForms.UI;

namespace LanguageCenter.WinForms.UserControls;

public partial class UcLopHoc : UserControl
{
    private const string AllOption = "— Tất cả —";

    private IReadOnlyList<ClassListItemDto> _all = Array.Empty<ClassListItemDto>();
    private IReadOnlyList<CourseListItemDto> _courses = Array.Empty<CourseListItemDto>();
    private bool _dangNap;

    private Button _btnSua = null!;
    private Button _btnTrangThai = null!;
    private Button _btnXoa = null!;
    private Button _btnTienDo = null!;

    /// <summary>Xem danh sách HỌC VIÊN + GIÁO VIÊN được phân công của lớp đang chọn.</summary>
    private Button _btnChiTiet = null!;

    /// <summary>Mục lọc đặc biệt trong combo trạng thái: lớp chưa gán giáo viên.</summary>
    private const string ChuaPhanCongOption = "Chưa phân công GV";

    /// <summary>
    /// Chiều cao thanh công cụ — đủ cho 2 HÀNG:
    /// hàng 1 = bộ lọc (ô tìm + 2 combo + Tìm + Làm mới), hàng 2 = nút thao tác trên lớp.
    /// <para>
    /// Trước đây tất cả nằm trên 1 hàng: tổng bề rộng cần khoảng 1.570 px nên khi thêm nút
    /// "Học viên &amp; GV" thì cụm nút bên phải tràn sang trái và ĐÈ LÊN nút "Tìm" /
    /// "Làm mới" (nút "Làm mới" bị che mất).
    /// </para>
    /// </summary>
    private const int ChieuCaoThanhCongCu = 86;

    /// <summary>Toạ độ Y của hàng bộ lọc.</summary>
    private const int HangLoc = 4;

    /// <summary>Toạ độ Y của hàng nút thao tác.</summary>
    private const int HangThaoTac = 46;

    public UcLopHoc()
    {
        InitializeComponent();

        UI.UiHelpers.StyleGrid(dgvClasses);
        dgvClasses.CellDoubleClick += DgvClasses_CellDoubleClick;

        // Cột "Giảng viên" (số phân công đang hiệu lực) — thêm tại runtime để không phải sửa Designer.
        if (!dgvClasses.Columns.Contains("PhanCong"))
        {
            dgvClasses.Columns.Add(new DataGridViewTextBoxColumn
            {
                Name = "PhanCong",
                HeaderText = "Giảng viên",
                FillWeight = 90
            });
        }

        txtSearch.KeyDown += (s, e) => { if (e.KeyCode == Keys.Enter) { e.SuppressKeyPress = true; ApplyFilter(); } };
        cboKhoaHoc.SelectedIndexChanged += (_, _) => { if (!_dangNap) ApplyFilter(); };
        cboTrangThai.SelectedIndexChanged += (_, _) => { if (!_dangNap) ApplyFilter(); };
        btnSearch.Click += (_, _) => ApplyFilter();
        btnRefresh.Click += async (_, _) => await ReloadAsync();
        btnAdd.Click += BtnAdd_Click;

        _btnSua = UiHelpers.CreateSecondaryButton("Sửa lớp", 100, 34);
        _btnSua.Click += BtnSua_Click;

        _btnTrangThai = UiHelpers.CreateSecondaryButton("Đổi trạng thái", 130, 34);
        _btnTrangThai.Click += BtnTrangThai_Click;

        _btnXoa = UiHelpers.CreateDangerButton("Xoá lớp", 100, 34);
        _btnXoa.Click += BtnXoa_Click;

        _btnTienDo = UiHelpers.CreateSecondaryButton("Tiến độ lớp", 120, 34);
        _btnTienDo.Click += BtnTienDo_Click;

        // Xem học viên trong lớp + giáo viên / trợ giảng được phân công.
        _btnChiTiet = UiHelpers.CreateSecondaryButton("Học viên & GV", 140, 34);

        // UseMnemonic = false: nếu để mặc định, dấu "&" bị hiểu là phím tắt
        // và button hiển thị "Học viên _GV" (mất dấu &, gạch chân chữ G).
        _btnChiTiet.UseMnemonic = false;

        _btnChiTiet.Click += BtnChiTiet_Click;

        pnlToolbar.Controls.Add(_btnSua);
        pnlToolbar.Controls.Add(_btnTrangThai);
        pnlToolbar.Controls.Add(_btnXoa);
        pnlToolbar.Controls.Add(_btnTienDo);
        pnlToolbar.Controls.Add(_btnChiTiet);

        btnAdd.Visible = true;

        // 2 HÀNG: hàng lọc ở trên, hàng thao tác ở dưới (tránh chồng nút khi cửa sổ hẹp).
        pnlToolbar.Height = ChieuCaoThanhCongCu;

        pnlToolbar.Resize += (_, _) => SapXepThanhCongCu();
        SapXepThanhCongCu();

        _dangNap = true;
        cboTrangThai.Items.Clear();
        cboTrangThai.Items.Add(AllOption);
        cboTrangThai.Items.AddRange(["Đang học", "Chuẩn bị mở", "Đã kết thúc", "Đã hủy", ChuaPhanCongOption]);
        cboTrangThai.SelectedIndex = 0;

        cboKhoaHoc.Items.Clear();
        cboKhoaHoc.Items.Add(AllOption);
        cboKhoaHoc.SelectedIndex = 0;
        _dangNap = false;

        Load += async (_, _) => await ReloadAsync();
    }

    /// <summary>Tải toàn bộ lớp học từ API rồi lọc/phân trang phía client.</summary>
    private async Task ReloadAsync()
    {
        lblSummary.Text = "Đang tải dữ liệu lớp học...";
        dgvClasses.Rows.Clear();
        UseWaitCursor = true;

        var courses = await AppSession.Api.GetAsync<PagedResult<CourseListItemDto>>(
            QueryStringBuilder.Build("admin/courses", ("page", "1"), ("pageSize", "500")));
        _courses = courses.Data?.Items ?? Array.Empty<CourseListItemDto>();

        var result = await AppSession.Api.GetAsync<PagedResult<ClassListItemDto>>(
            QueryStringBuilder.Build("admin/classes", ("page", "1"), ("pageSize", "500")));

        UseWaitCursor = false;

        if (!result.Success || result.Data is null)
        {
            _all = Array.Empty<ClassListItemDto>();
            lblSummary.Text = result.ErrorMessage;
            FillStats();
            return;
        }

        _all = result.Data.Items;
        FillStats();
        FillCourseFilter();
        ApplyFilter();
    }

    private void FillStats()
    {
        var dangHoc = _all.Count(c => c.TrangThai == "Đang học");
        var chuanBi = _all.Count(c => c.TrangThai == "Chuẩn bị mở");
        var ketThuc = _all.Count(c => c.TrangThai == "Đã kết thúc");

        tblStats.Controls.Clear();
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Tổng số lớp học", $"{_all.Count} Lớp", "Đang quản lý trên hệ thống", Theme.Primary), 0, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Đang diễn ra", $"{dangHoc} Lớp", "Lớp đang trong tiến độ học", Theme.Success), 1, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Chuẩn bị mở", $"{chuanBi} Lớp", "Chuẩn bị khai giảng trong kỳ tới", Theme.Warning), 2, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Đã kết thúc", $"{ketThuc} Lớp", "Khóa học đã hoàn tất", Theme.Muted), 3, 0);
    }

    private void FillCourseFilter()
    {
        _dangNap = true;

        var dangChon = (cboKhoaHoc.SelectedItem as KhoaHocLoc)?.MaKhoaHoc;

        cboKhoaHoc.Items.Clear();
        cboKhoaHoc.Items.Add(AllOption);

        // Gom theo MÃ khóa học — 2 khóa trùng tên vẫn lọc đúng.
        foreach (var khoa in _all
                     .GroupBy(c => c.MaKhoaHoc)
                     .Select(g => new KhoaHocLoc(g.Key, g.First().TenKhoaHoc))
                     .OrderBy(x => x.TenKhoaHoc))
        {
            cboKhoaHoc.Items.Add(khoa);
        }

        if (dangChon is null)
        {
            cboKhoaHoc.SelectedIndex = 0;
        }
        else
        {
            var viTri = cboKhoaHoc.Items.Cast<object>()
                .Select((item, i) => (item, i))
                .FirstOrDefault(t => t.item is KhoaHocLoc k && k.MaKhoaHoc == dangChon.Value).i;

            cboKhoaHoc.SelectedIndex = viTri > 0 ? viTri : 0;
        }

        _dangNap = false;
    }

    private void ApplyFilter()
    {
        var kw = txtSearch.Text.Trim();
        var course = cboKhoaHoc.SelectedItem as KhoaHocLoc;
        var status = cboTrangThai.SelectedItem?.ToString() ?? AllOption;

        var query = _all.AsEnumerable();

        if (course is not null) query = query.Where(c => c.MaKhoaHoc == course.MaKhoaHoc);

        // Lọc đặc biệt: chỉ lớp CHƯA gán giáo viên nào.
        if (status == ChuaPhanCongOption)
        {
            query = query.Where(c => c.SoPhanCong == 0);
        }
        else if (status != AllOption)
        {
            query = query.Where(c => c.TrangThai == status);
        }

        if (!string.IsNullOrWhiteSpace(kw))
        {
            query = query.Where(c =>
                c.MaLop.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                c.TenLop.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                c.TenKhoaHoc.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                c.TenNhanVienHocVu.Contains(kw, StringComparison.OrdinalIgnoreCase));
        }

        // Lớp MỚI NHẤT lên đầu để thấy ngay lớp vừa thêm.
        var list = query.OrderByDescending(c => c.MaLopHoc).ToList();
        dgvClasses.Rows.Clear();

        foreach (var c in list)
        {
            var rowIdx = dgvClasses.Rows.Add(
                c.MaLop,
                c.TenLop,
                c.TenKhoaHoc,
                string.IsNullOrWhiteSpace(c.TenNhanVienHocVu) ? "—" : c.TenNhanVienHocVu,
                $"{c.SiSoHienTai}/{c.SiSoToiDa}",
                c.GioBatDau is { } gioBD && c.GioKetThuc is { } gioKT
                    ? $"{gioBD:HH\\:mm} – {gioKT:HH\\:mm}"
                    : "—",
                TenThu(c.ThuBuoi1) is { } t1 && TenThu(c.ThuBuoi2) is { } t2
                    ? $"{t1} · {t2}"
                    : "—",
                // KHÔNG hiện "/20 buổi": số buổi do KHÓA HỌC quyết định (20, 24, …).
                // Chỉ hiện số buổi đã sinh của lớp.
                c.SoCaHoc > 0 ? $"{c.SoCaHoc} buổi" : "Chưa sinh buổi",
                UiHelpers.FormatDate(c.NgayBatDau),
                UiHelpers.FormatDate(c.NgayKetThucDuKien),
                c.TrangThai
            );
            dgvClasses.Rows[rowIdx].Cells["TrangThai"].Style.ForeColor = UiHelpers.StatusColor(c.TrangThai);

            // Cột "Giảng viên": 0 phân công = chưa có ai phụ trách.
            var cellPhanCong = dgvClasses.Rows[rowIdx].Cells["PhanCong"];
            cellPhanCong.Value = c.SoPhanCong == 0 ? "Chưa phân công" : $"{c.SoPhanCong} người";
            cellPhanCong.Style.ForeColor = c.SoPhanCong == 0 ? Theme.Danger : Theme.Success;
            cellPhanCong.ToolTipText = c.SoPhanCong == 0
                ? "Lớp chưa được phân công giáo viên / trợ giảng. Sang màn 'Phân công giảng dạy' để gán."
                : $"Lớp đang có {c.SoPhanCong} phân công còn hiệu lực.";

            if (c.SoCaHoc == 0)
            {
                // Lớp chưa có ca học → không điểm danh / không có lịch cho học viên.
                dgvClasses.Rows[rowIdx].Cells["SoCaHoc"].Style.ForeColor = Theme.Warning;
                dgvClasses.Rows[rowIdx].Cells["SoCaHoc"].ToolTipText =
                    "Lớp chưa sinh ca học. Vào màn Lịch học để khai báo lịch định kỳ và sinh ca.";
            }

            dgvClasses.Rows[rowIdx].Tag = c;
        }

        lblSummary.Text = _all.Count == 0
            ? "Chưa có lớp học nào trong hệ thống."
            : $"Hiển thị {list.Count}/{_all.Count} lớp học phù hợp với bộ lọc"
              + (status == ChuaPhanCongOption ? " (đang lọc: chưa phân công GV)" : string.Empty);
    }

    /// <summary>
    /// Sắp xếp thanh công cụ theo 2 hàng, KHÔNG dùng toạ độ cứng của Designer
    /// (Designer đặt mọi control ở y ≈ 4 nên rất dễ đè nhau khi thêm/bớt nút):
    /// <list type="number">
    ///   <item>Hàng 1: ô tìm kiếm → combo khóa học → combo trạng thái → Tìm → Làm mới (căn trái).</item>
    ///   <item>Hàng 2: Thêm lớp / Sửa lớp / Học viên &amp; GV / Tiến độ lớp / Đổi trạng thái / Xoá lớp (căn phải).</item>
    /// </list>
    /// </summary>
    private void SapXepThanhCongCu()
    {
        // ---- Hàng 1: bộ lọc, căn từ trái sang ----
        txtSearch.Location = new Point(0, HangLoc + 2);
        cboKhoaHoc.Location = new Point(txtSearch.Right + 10, HangLoc + 2);
        cboTrangThai.Location = new Point(cboKhoaHoc.Right + 10, HangLoc + 2);
        btnSearch.Location = new Point(cboTrangThai.Right + 10, HangLoc);
        btnRefresh.Location = new Point(btnSearch.Right + 8, HangLoc);

        // ---- Hàng 2: nút thao tác, căn từ phải sang ----
        var right = pnlToolbar.Width - 4;

        foreach (var button in new[] { _btnXoa, _btnTrangThai, _btnTienDo, _btnChiTiet, _btnSua, btnAdd })
        {
            if (button is null || !button.Visible) continue;

            right -= button.Width;
            button.Location = new Point(Math.Max(0, right), HangThaoTac);
            right -= 8;
        }
    }

    private ClassListItemDto? LopDangChon => dgvClasses.CurrentRow?.Tag as ClassListItemDto;

    /// <summary>Mục lọc "khóa học" — hiển thị tên nhưng so sánh bằng MÃ.</summary>
    private sealed record KhoaHocLoc(int MaKhoaHoc, string TenKhoaHoc)
    {
        public override string ToString() => TenKhoaHoc;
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

    private IReadOnlyList<string> DanhSachHocVu() => _all
        .Select(c => c.MaNhanVienHocVu)
        .Where(x => !string.IsNullOrWhiteSpace(x))
        .Distinct()
        .OrderBy(x => x)
        .ToList();

    private async void BtnAdd_Click(object? sender, EventArgs e)
    {
        using var dlg = new FormLopHoc(_courses, null, DanhSachHocVu());
        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    private void BtnTienDo_Click(object? sender, EventArgs e)
    {
        var lop = LopDangChon;

        if (lop is null)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một lớp học trong bảng.",
                "Chưa chọn lớp", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        using var dlg = new Dialogs.FormTienDoLop(lop.MaLopHoc, $"{lop.MaLop} — {lop.TenLop}");
        dlg.ShowDialog(FindForm());
    }

    /// <summary>Mở danh sách HỌC VIÊN trong lớp + GIÁO VIÊN / TRỢ GIẢNG được phân công.</summary>
    private void BtnChiTiet_Click(object? sender, EventArgs e)
    {
        var lop = LopDangChon;

        if (lop is null)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một lớp học trong bảng.",
                "Chưa chọn lớp", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        using var dlg = new FormChiTietLop(lop);
        dlg.ShowDialog(FindForm());
    }

    private async void BtnSua_Click(object? sender, EventArgs e)
    {
        var lop = LopDangChon;
        if (lop is null)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một lớp học trong bảng.",
                "Chưa chọn lớp", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        using var dlg = new FormLopHoc(_courses, lop, DanhSachHocVu());
        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    private void BtnTrangThai_Click(object? sender, EventArgs e)
    {
        var lop = LopDangChon;
        if (lop is null)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một lớp học trong bảng.",
                "Chưa chọn lớp", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var menu = new ContextMenuStrip { Font = Theme.FontRegular };

        foreach (var trangThai in new[] { "Chuẩn bị mở", "Đang học", "Đã kết thúc", "Đã hủy" })
        {
            var item = menu.Items.Add($"{lop.MaLop} → {trangThai}");
            item.Enabled = trangThai != lop.TrangThai;
            item.Click += async (_, _) => await DoiTrangThaiAsync(lop, trangThai);
        }

        menu.Show(_btnTrangThai, new Point(0, _btnTrangThai.Height));
    }

    private async Task DoiTrangThaiAsync(ClassListItemDto lop, string trangThai)
    {
        var result = await AppSession.Api.PatchAsync<ClassListItemDto>(
            $"admin/classes/{lop.MaLopHoc}/status", new { trangThai });

        if (!result.Success)
        {
            MessageBox.Show(FindForm(),
                string.IsNullOrWhiteSpace(result.ErrorMessage) ? "Không đổi được trạng thái lớp." : result.ErrorMessage,
                "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        await ReloadAsync();
    }

    private async void BtnXoa_Click(object? sender, EventArgs e)
    {
        var lop = LopDangChon;
        if (lop is null)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một lớp học trong bảng.",
                "Chưa chọn lớp", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var xacNhan = MessageBox.Show(FindForm(),
            $"Xoá lớp {lop.MaLop} — {lop.TenLop}?\n\n"
            + "Chỉ xoá được khi lớp chưa có đăng ký, phân công, lịch học, ca học hoặc thông báo.",
            "Xác nhận xoá", MessageBoxButtons.YesNo, MessageBoxIcon.Warning);

        if (xacNhan != DialogResult.Yes) return;

        var result = await AppSession.Api.DeleteAsync<ClassListItemDto>($"admin/classes/{lop.MaLopHoc}");

        if (!result.Success)
        {
            MessageBox.Show(FindForm(),
                string.IsNullOrWhiteSpace(result.ErrorMessage) ? "Không xoá được lớp học." : result.ErrorMessage,
                "Không thể xoá", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        await ReloadAsync();
    }

    private async void DgvClasses_CellDoubleClick(object? sender, DataGridViewCellEventArgs e)
    {
        if (e.RowIndex < 0) return;

        if (dgvClasses.Rows[e.RowIndex].Tag is not ClassListItemDto lop) return;

        // Double-click vào cột "Sĩ số" = xem ngay ai đang học lớp này (thay vì mở form sửa).
        var tenCot = e.ColumnIndex >= 0 && e.ColumnIndex < dgvClasses.Columns.Count
            ? dgvClasses.Columns[e.ColumnIndex].Name
            : string.Empty;

        if (tenCot is "SiSo" or "PhanCong")
        {
            using var xem = new FormChiTietLop(lop);
            xem.ShowDialog(FindForm());
            return;
        }

        using var dlg = new FormLopHoc(_courses, lop, DanhSachHocVu());
        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }
}

