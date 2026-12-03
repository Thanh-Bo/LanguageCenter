using LanguageCenter.WinForms.Api;
using LanguageCenter.WinForms.Dialogs;
using LanguageCenter.WinForms.UI;

namespace LanguageCenter.WinForms.UserControls;

public partial class UcPhanCongGiangDay : UserControl
{
    private const string AllOption = "— Tất cả —";

    /// <summary>
    /// Nhãn hiển thị của trạng thái "Đang phân công" (giá trị lưu trong DB).
    /// Đã gán nhân sự xong thì hiển thị **"Đã phân công"** cho rõ nghĩa;
    /// dữ liệu dưới DB giữ nguyên để không phải migrate.
    /// </summary>
    private const string DaPhanCongText = "Đã phân công";

    /// <summary>Trạng thái lưu trong DB của bản ghi phân công đang hiệu lực.</summary>
    private const string DangPhanCongRaw = "Đang phân công";

    /// <summary>Dịch trạng thái thô (DB) sang nhãn hiển thị.</summary>
    private static string NhanTrangThai(string? trangThai)
        => trangThai == DangPhanCongRaw ? DaPhanCongText : (trangThai ?? string.Empty);

    private IReadOnlyList<AssignmentListItemDto> _all = Array.Empty<AssignmentListItemDto>();
    private IReadOnlyList<ClassListItemDto> _classes = Array.Empty<ClassListItemDto>();
    private Button _btnKetThuc = null!;
    private Button _btnGanNhanSu = null!;

    /// <summary>Lọc theo trạng thái phân công (Đang phân công / Chờ / Đã kết thúc / Đã huỷ).</summary>
    private ComboBox _cboTrangThai = null!;
    private bool _dangNap;

    public UcPhanCongGiangDay()
    {
        InitializeComponent();

        DamBaoCotBang();

        UI.UiHelpers.StyleGrid(dgvAssignments);

        txtSearch.KeyDown += (s, e) => { if (e.KeyCode == Keys.Enter) { e.SuppressKeyPress = true; ApplyFilter(); } };
        cboLopHoc.SelectedIndexChanged += (_, _) => { if (!_dangNap) ApplyFilter(); };
        cboVaiTro.SelectedIndexChanged += (_, _) => { if (!_dangNap) ApplyFilter(); };
        btnSearch.Click += (_, _) => ApplyFilter();
        btnRefresh.Click += async (_, _) => await ReloadAsync();
        btnAdd.Click += BtnAdd_Click;
        btnDelete.Click += BtnDelete_Click;

        // Nút "Kết thúc phân công" tạo tại runtime để không phải sửa Designer
        _btnKetThuc = UI.UiHelpers.CreateSecondaryButton("Kết thúc phân công", 150, 34);
        _btnKetThuc.Click += BtnKetThuc_Click;
        pnlToolbar.Controls.Add(_btnKetThuc);
        _btnKetThuc.Location = new Point(btnDelete.Left - _btnKetThuc.Width - 8, 3);

        // Nút "Gán nhân sự" — điền người vào khung "Chờ phân công"
        _btnGanNhanSu = UI.UiHelpers.CreateSecondaryButton("Gán nhân sự", 130, 34);
        _btnGanNhanSu.Click += BtnGanNhanSu_Click;
        pnlToolbar.Controls.Add(_btnGanNhanSu);
        _btnGanNhanSu.Location = new Point(_btnKetThuc.Left - _btnGanNhanSu.Width - 8, 3);
        btnAdd.Location = new Point(_btnGanNhanSu.Left - btnAdd.Width - 8, 3);

        dgvAssignments.CellDoubleClick += (_, e) =>
        {
            if (e.RowIndex >= 0) BtnGanNhanSu_Click(null, EventArgs.Empty);
        };

        pnlToolbar.Resize += (_, _) =>
        {
            btnDelete.Location = new Point(pnlToolbar.Width - btnDelete.Width - 4, 3);
            _btnKetThuc.Location = new Point(btnDelete.Left - _btnKetThuc.Width - 8, 3);
            _btnGanNhanSu.Location = new Point(_btnKetThuc.Left - _btnGanNhanSu.Width - 8, 3);
            btnAdd.Location = new Point(_btnGanNhanSu.Left - btnAdd.Width - 8, 3);
        };

        _dangNap = true;
        cboVaiTro.Items.Clear();
        cboVaiTro.Items.Add(AllOption);
        cboVaiTro.Items.AddRange(["Giáo viên chính", "Giáo viên nước ngoài", "Trợ giảng"]);
        cboVaiTro.SelectedIndex = 0;

        // Bộ lọc TRẠNG THÁI PHÂN CÔNG — để xem lại lịch sử (đã kết thúc / đã huỷ).
        _cboTrangThai = new ComboBox
        {
            Font = new Font("Segoe UI", 9.5f),
            DropDownStyle = ComboBoxStyle.DropDownList,
            Width = 170,
            Location = new Point(84, 4)
        };
        _cboTrangThai.Items.Add(AllOption);
        _cboTrangThai.Items.AddRange([DaPhanCongText, "Chờ phân công", "Đã kết thúc", "Đã huỷ"]);
        _cboTrangThai.SelectedIndex = 0;
        _cboTrangThai.SelectedIndexChanged += (_, _) => { if (!_dangNap) ApplyFilter(); };
        pnlToolbar.Controls.Add(_cboTrangThai);

        _dangNap = false;
        Load += async (_, _) => await ReloadAsync();
    }

    /// <summary>
    /// Bảo đảm <c>dgvAssignments</c> LUÔN có cột trước khi nạp dữ liệu.
    /// <para>
    /// <c>DataGridView.Rows.Add</c> ném InvalidOperationException
    /// ("No row can be added to a DataGridView control that does not have columns")
    /// khi <c>Columns.Count == 0</c>. Bình thường cột đã được khai báo trong
    /// <c>UcPhanCongGiangDay.Designer.cs</c>; hàm này chỉ dựng bổ sung khi thiếu
    /// (Designer bị lệch, hoặc chạy bản build cũ), nhờ vậy màn hình không sập.
    /// </para>
    /// </summary>
    private void DamBaoCotBang()
    {
        if (dgvAssignments.Columns.Count > 0)
        {
            return;
        }

        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "MaPhanCong", HeaderText = "Mã PC", FillWeight = 60 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "TenLop", HeaderText = "Lớp học phụ trách", FillWeight = 160 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "MaGiaoVien", HeaderText = "Mã GV/TG", FillWeight = 85 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "TenGiaoVien", HeaderText = "Họ tên nhân sự", FillWeight = 150 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "LoaiNhanSu", HeaderText = "Phân loại", FillWeight = 90 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "VaiTroPhanCong", HeaderText = "Vai trò phân công", FillWeight = 120 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "NgayBatDau", HeaderText = "Ngày bắt đầu", FillWeight = 85 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "TrangThai", HeaderText = "Trạng thái", FillWeight = 95 });
        dgvAssignments.Columns.Add(new DataGridViewTextBoxColumn { Name = "GhiChu", HeaderText = "Ghi chú nhiệm vụ", FillWeight = 180 });
    }

    /// <summary>Tải danh sách phân công + danh sách lớp từ API.</summary>
    private async Task ReloadAsync()
    {
        lblSummary.Text = "Đang tải dữ liệu phân công...";
        UseWaitCursor = true;

        var assignmentsTask = AppSession.Api.GetAsync<PagedResult<AssignmentListItemDto>>(
            QueryStringBuilder.Build("admin/teaching-assignments", ("page", "1"), ("pageSize", "500")));
        var classesTask = AppSession.Api.GetAsync<PagedResult<ClassListItemDto>>(
            QueryStringBuilder.Build("admin/classes", ("page", "1"), ("pageSize", "500")));

        await Task.WhenAll(assignmentsTask, classesTask);

        UseWaitCursor = false;

        _all = assignmentsTask.Result.Data?.Items ?? Array.Empty<AssignmentListItemDto>();
        _classes = classesTask.Result.Data?.Items ?? Array.Empty<ClassListItemDto>();

        if (!assignmentsTask.Result.Success)
        {
            lblSummary.Text = assignmentsTask.Result.ErrorMessage;
        }

        FillStats();
        InitFilterOptions();
        ApplyFilter();
    }

    private void FillStats()
    {
        // CHỈ tính phân công CÒN HIỆU LỰC — bản ghi "Đã hủy" / "Đã kết thúc" là lịch sử,
        // nếu tính cả sẽ đội số liệu lên (ví dụ 1 GV Việt thành 2 sau khi hủy rồi phân công lại).
        var conHieuLuc = _all
            .Where(a => a.TrangThai is not ("Đã hủy" or "Đã kết thúc"))
            .ToList();

        var gvChinh = conHieuLuc.Count(a => a.VaiTroPhanCong == "Giáo viên chính" && a.MaGiaoVien is not null);
        var gvNuocNgoai = conHieuLuc.Count(a => a.VaiTroPhanCong == "Giáo viên nước ngoài" && a.MaGiaoVien is not null);
        var troGiang = conHieuLuc.Count(a => a.VaiTroPhanCong == "Trợ giảng" && a.MaGiaoVien is not null);
        var choPhanCong = conHieuLuc.Count(a => a.MaGiaoVien is null);
        var lopDaPhanCong = conHieuLuc
            .Where(a => a.MaGiaoVien is not null)
            .Select(a => a.MaLopHoc)
            .Distinct()
            .Count();
        var tienDo = _classes.Count > 0
            ? Math.Round((decimal)lopDaPhanCong / _classes.Count * 100, 1)
            : 0m;

        tblStats.Controls.Clear();
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Tổng lượt phân công", $"{conHieuLuc.Count} Phân công", $"{choPhanCong} khung chờ phân công", Theme.Primary), 0, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Giáo viên", $"{gvChinh} GV Việt · {gvNuocNgoai} GV NN", "Buổi đầu tuần do GV nước ngoài dạy", Theme.Success), 1, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Trợ giảng học vụ", $"{troGiang} Trợ giảng", "Hỗ trợ chấm bài & học thuật", Theme.Purple), 2, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Tiến độ giảng dạy", $"{tienDo}%", $"{lopDaPhanCong}/{_classes.Count} lớp đã có nhân sự", Theme.Warning), 3, 0);
    }

    private void InitFilterOptions()
    {
        _dangNap = true;

        var dangChon = (cboLopHoc.SelectedItem as LopLoc)?.MaLopHoc;

        cboLopHoc.Items.Clear();
        cboLopHoc.Items.Add(AllOption);

        foreach (var c in _classes.OrderByDescending(c => c.MaLopHoc))
        {
            cboLopHoc.Items.Add(new LopLoc(c.MaLopHoc, c.TenLop));
        }

        if (dangChon is null)
        {
            cboLopHoc.SelectedIndex = 0;
        }
        else
        {
            var viTri = cboLopHoc.Items.Cast<object>()
                .Select((item, i) => (item, i))
                .FirstOrDefault(t => t.item is LopLoc l && l.MaLopHoc == dangChon.Value).i;

            cboLopHoc.SelectedIndex = viTri > 0 ? viTri : 0;
        }

        _dangNap = false;
    }

    /// <summary>Mục lọc "lớp" — hiển thị tên nhưng so sánh bằng MÃ lớp.</summary>
    private sealed record LopLoc(int MaLopHoc, string TenLop)
    {
        public override string ToString() => TenLop;
    }

    public void LoadAssignments()
    {
        ApplyFilter();
    }

    private void ApplyFilter()
    {
        var kw = txtSearch.Text.Trim();
        var lop = cboLopHoc.SelectedItem as LopLoc;
        var vaiTro = cboVaiTro.SelectedItem?.ToString() ?? AllOption;
        var trangThai = _cboTrangThai?.SelectedItem?.ToString() ?? AllOption;

        var query = _all.AsEnumerable();

        if (lop is not null) query = query.Where(a => a.MaLopHoc == lop.MaLopHoc);
        if (vaiTro != AllOption) query = query.Where(a => a.VaiTroPhanCong == vaiTro);
        if (trangThai != AllOption) query = query.Where(a => NhanTrangThai(a.TrangThai) == trangThai);

        if (!string.IsNullOrWhiteSpace(kw))
        {
            query = query.Where(a =>
                (a.TenGiaoVien ?? string.Empty).Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                (a.MaGiaoVien ?? string.Empty).Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                a.TenLop.Contains(kw, StringComparison.OrdinalIgnoreCase));
        }

        var list = query.OrderBy(a => a.MaPhanCong).ToList();
        dgvAssignments.Rows.Clear();

        foreach (var a in list)
        {
            var rowIdx = dgvAssignments.Rows.Add(
                a.MaPhanCong,
                a.TenLop,
                a.MaGiaoVien ?? "—",
                a.TenGiaoVien ?? "(chưa phân công)",
                a.LoaiGiaoVien ?? "—",
                a.VaiTroPhanCong,
                UiHelpers.FormatDate(a.NgayBatDau),
                NhanTrangThai(a.TrangThai),
                a.NgayKetThuc.HasValue ? $"Đến {UiHelpers.FormatDate(a.NgayKetThuc)}" : "—"
            );

            dgvAssignments.Rows[rowIdx].Cells["TrangThai"].Style.ForeColor = UiHelpers.StatusColor(a.TrangThai);
            dgvAssignments.Rows[rowIdx].Tag = a;

            if (a.MaGiaoVien is null)
            {
                dgvAssignments.Rows[rowIdx].Cells["TenGiaoVien"].Style.ForeColor = Theme.Warning;
                dgvAssignments.Rows[rowIdx].Cells["TenGiaoVien"].ToolTipText =
                    "Khung phân công chưa gắn người. Bấm 'Gán nhân sự' (hoặc nháy đúp dòng) để chọn giáo viên chính / giáo viên nước ngoài / trợ giảng.";
            }
        }

        lblSummary.Text = $"Hiển thị {list.Count}/{_all.Count} lượt phân công nhân sự";
    }

    private async void BtnGanNhanSu_Click(object? sender, EventArgs e)
    {
        if (dgvAssignments.CurrentRow?.Tag is not AssignmentListItemDto dong)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một dòng phân công trong bảng.",
                "Chưa chọn phân công", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var lop = _classes.FirstOrDefault(c => c.MaLopHoc == dong.MaLopHoc);

        if (lop is null)
        {
            MessageBox.Show(FindForm(), "Không tìm thấy thông tin lớp học của phân công này.",
                "Thiếu dữ liệu lớp", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        var phanCongCuaLop = _all.Where(a => a.MaLopHoc == lop.MaLopHoc).ToList();

        using var dlg = new FormSuaPhanCong(lop, phanCongCuaLop);

        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    private async void BtnAdd_Click(object? sender, EventArgs e)
    {
        using var dlg = new FormSuaPhanCong();
        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    private async void BtnKetThuc_Click(object? sender, EventArgs e)
    {
        if (dgvAssignments.CurrentRow == null)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn dòng phân công cần kết thúc.", "Chưa chọn dòng", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var idVal = dgvAssignments.CurrentRow.Cells["MaPhanCong"].Value;
        if (idVal is not int id && !(idVal is string s && int.TryParse(s, out id)))
        {
            return;
        }

        var teacherName = dgvAssignments.CurrentRow.Cells["TenGiaoVien"].Value?.ToString() ?? "nhân sự";
        var lopName = dgvAssignments.CurrentRow.Cells["TenLop"].Value?.ToString() ?? "lớp";

        var confirm = MessageBox.Show(
            FindForm(),
            $"Kết thúc phân công {teacherName} tại lớp {lopName}?\n"
            + "Sau khi kết thúc, có thể phân công lại cùng lớp/nhân sự/vai trò với ngày bắt đầu mới.",
            "Xác nhận kết thúc phân công",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        UseWaitCursor = true;

        var result = await AppSession.Api.PatchAsync<AssignmentListItemDto>(
            $"admin/teaching-assignments/{id}/status",
            new { trangThai = "Đã kết thúc" });

        UseWaitCursor = false;

        if (!result.Success)
        {
            MessageBox.Show(FindForm(), result.ErrorMessage, "Kết thúc phân công thất bại", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return;
        }

        await ReloadAsync();
    }

    private async void BtnDelete_Click(object? sender, EventArgs e)
    {
        if (dgvAssignments.CurrentRow == null)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn dòng phân công cần hủy.", "Chưa chọn dòng", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var idVal = dgvAssignments.CurrentRow.Cells["MaPhanCong"].Value;
        if (idVal is not int id && !(idVal is string s && int.TryParse(s, out id)))
        {
            return;
        }

        var teacherName = dgvAssignments.CurrentRow.Cells["TenGiaoVien"].Value?.ToString() ?? "nhân sự";
        var lopName = dgvAssignments.CurrentRow.Cells["TenLop"].Value?.ToString() ?? "lớp";

        var confirm = MessageBox.Show(
            FindForm(),
            $"Bạn có chắc chắn muốn hủy phân công {teacherName} tại lớp {lopName}?",
            "Xác nhận hủy phân công",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        UseWaitCursor = true;

        // Phase 4: huỷ phân công = đổi trạng thái sang "Đã hủy" (giữ lịch sử)
        var result = await AppSession.Api.PatchAsync<AssignmentListItemDto>(
            $"admin/teaching-assignments/{id}/status",
            new { trangThai = "Đã hủy" });

        UseWaitCursor = false;

        if (!result.Success)
        {
            MessageBox.Show(FindForm(), result.ErrorMessage, "Hủy phân công thất bại", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return;
        }

        await ReloadAsync();
    }
}

