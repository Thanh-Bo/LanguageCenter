using LanguageCenter.WinForms.Api;
using LanguageCenter.WinForms.Dialogs;
using LanguageCenter.WinForms.UI;

namespace LanguageCenter.WinForms.UserControls;

public partial class UcLichHoc : UserControl
{
    private const string AllOption = "— Tất cả —";
    private int _currentTab = 0; // 0: Phòng học, 1: Lịch học tuần, 2: Ca học thực tế

    private IReadOnlyList<RoomListItemDto> _rooms = Array.Empty<RoomListItemDto>();
    private IReadOnlyList<ScheduleListItemDto> _schedules = Array.Empty<ScheduleListItemDto>();
    private IReadOnlyList<SessionListItemDto> _sessions = Array.Empty<SessionListItemDto>();
    private IReadOnlyList<ClassListItemDto> _classes = Array.Empty<ClassListItemDto>();
    private IReadOnlyList<TeacherListItemDto> _teachers = Array.Empty<TeacherListItemDto>();
    private ReportOverviewDto? _overview;
    private bool _dangNap;

    /// <summary>Đồng hồ tự làm mới (60 giây) để trạng thái ca học bám theo giờ thực.</summary>
    private readonly System.Windows.Forms.Timer _dongHoLamMoi = new();

    private Button _btnDiemDanh = null!;
    private Button _btnTrangThai = null!;
    private Button _btnSinhCa = null!;
    private Button _btnDongBoGiaoVien = null!;
    private Button _btnNgayLe = null!;
    private Button _btnSuaLich = null!;
    private Button _btnXoaLich = null!;
    private Button _btnSuaPhong = null!;
    private Button _btnXoaPhong = null!;
    private Button _btnXoaCa = null!;

    public UcLichHoc()
    {
        InitializeComponent();

        DamBaoCotBang();

        UI.UiHelpers.StyleGrid(dgvRooms);
        UI.UiHelpers.StyleGrid(dgvSchedules);
        UI.UiHelpers.StyleGrid(dgvShifts);

        dgvSchedules.CellDoubleClick += DgvSchedules_CellDoubleClick;
        dgvShifts.CellDoubleClick += DgvShifts_CellDoubleClick;

        btnTabRooms.Click += (_, _) => SwitchTab(0);
        btnTabSchedules.Click += (_, _) => SwitchTab(1);
        btnTabShifts.Click += (_, _) => SwitchTab(2);

        txtSearch.KeyDown += (s, e) => { if (e.KeyCode == Keys.Enter) { e.SuppressKeyPress = true; ApplyFilter(); } };
        cboFilter.SelectedIndexChanged += (_, _) => { if (!_dangNap) ApplyFilter(); };
        btnSearch.Click += (_, _) => ApplyFilter();
        btnRefresh.Click += async (_, _) => await ReloadAsync();
        btnAdd.Click += BtnAdd_Click;

        _btnDiemDanh = UiHelpers.CreatePrimaryButton("Điểm danh ca học", 170, 34);
        _btnDiemDanh.Click += BtnDiemDanh_Click;
        _btnDiemDanh.Visible = false;
        pnlToolbar.Controls.Add(_btnDiemDanh);

        _btnTrangThai = UiHelpers.CreateSecondaryButton("Đổi trạng thái", 130, 34);
        _btnTrangThai.Click += BtnTrangThai_Click;
        _btnTrangThai.Visible = false;
        pnlToolbar.Controls.Add(_btnTrangThai);

        // Sinh ca học hàng loạt từ lịch định kỳ (chỉ ở tab Lịch học).
        _btnSinhCa = UiHelpers.CreateSecondaryButton("Sinh ca học", 140, 34);
        _btnSinhCa.Click += BtnSinhCa_Click;
        _btnSinhCa.Visible = false;
        pnlToolbar.Controls.Add(_btnSinhCa);

        // Đồng bộ giáo viên cho ca đã sinh: buổi đầu tuần = GV nước ngoài (v15).
        _btnDongBoGiaoVien = UiHelpers.CreateSecondaryButton("Đồng bộ giáo viên", 160, 34);
        _btnDongBoGiaoVien.Click += BtnDongBoGiaoVien_Click;
        _btnDongBoGiaoVien.Visible = false;
        pnlToolbar.Controls.Add(_btnDongBoGiaoVien);

        // Khai báo / sửa ngày lễ — buổi trùng ngày lễ sẽ được dời sang tuần sau.
        _btnNgayLe = UiHelpers.CreateSecondaryButton("Ngày lễ", 120, 34);
        _btnNgayLe.Click += BtnNgayLe_Click;
        _btnNgayLe.Visible = false;
        pnlToolbar.Controls.Add(_btnNgayLe);

        // Sửa / xóa lịch học tuần (mỗi dòng = 1 lớp với đủ 2 thứ học).
        _btnSuaLich = UiHelpers.CreateSecondaryButton("Sửa lịch", 120, 34);
        _btnSuaLich.Click += BtnSuaLich_Click;
        _btnSuaLich.Visible = false;
        pnlToolbar.Controls.Add(_btnSuaLich);

        _btnXoaLich = UiHelpers.CreateDangerButton("Xóa lịch", 120, 34);
        _btnXoaLich.Click += BtnXoaLich_Click;
        _btnXoaLich.Visible = false;
        pnlToolbar.Controls.Add(_btnXoaLich);

        // Sửa / xoá PHÒNG HỌC (tab 0).
        _btnSuaPhong = UiHelpers.CreateSecondaryButton("Sửa phòng", 120, 34);
        _btnSuaPhong.Click += BtnSuaPhong_Click;
        _btnSuaPhong.Visible = false;
        pnlToolbar.Controls.Add(_btnSuaPhong);

        _btnXoaPhong = UiHelpers.CreateDangerButton("Xóa phòng", 120, 34);
        _btnXoaPhong.Click += BtnXoaPhong_Click;
        _btnXoaPhong.Visible = false;
        pnlToolbar.Controls.Add(_btnXoaPhong);

        // Xoá CA HỌC thực tế (tab 2) — backend chỉ cho xoá khi ca chưa có điểm danh.
        _btnXoaCa = UiHelpers.CreateDangerButton("Xóa ca học", 130, 34);
        _btnXoaCa.Click += async (_, _) => await XoaCaHocAsync();
        _btnXoaCa.Visible = false;
        pnlToolbar.Controls.Add(_btnXoaCa);

        DungThanhCongCu();

        // Tạo phòng/lịch/ca học thực hiện trên bản Web; riêng lịch và ca học đã hỗ trợ tại đây.
        btnAdd.Visible = true;

        SwitchTab(0);

        // TỰ LÀM MỚI 60 GIÂY: trạng thái ca học đổi theo ĐỒNG HỒ THỰC
        // (Chưa diễn ra → Đang diễn ra → Đã hoàn thành) nên bảng phải tự cập nhật.
        _dongHoLamMoi.Interval = 60_000;
        _dongHoLamMoi.Tick += async (_, _) =>
        {
            if (IsDisposed || !Visible || FindForm() is null || !FindForm()!.Visible)
            {
                return;
            }

            await ReloadAsync(imLang: true);
        };

        Load += async (_, _) =>
        {
            await ReloadAsync();
            _dongHoLamMoi.Start();
        };

        Disposed += (_, _) =>
        {
            _dongHoLamMoi.Stop();
            _dongHoLamMoi.Dispose();
        };
    }

    /// <summary>
    /// Bảo đảm CẢ 3 bảng LUÔN có cột trước khi thêm dòng.
    /// <para>
    /// <c>DataGridView.Rows.Add</c> ném InvalidOperationException
    /// ("No row can be added to a DataGridView control that does not have columns")
    /// khi <c>Columns.Count == 0</c>. Cột đã khai báo trong Designer, nhưng nếu vì lý do nào đó
    /// (Designer lệch, build cũ, designer không nạp) mà mất thì hàm này dựng lại — màn hình
    /// không sập. Hàm idempotent: đã có cột thì bỏ qua.
    /// </para>
    /// </summary>
    private void DamBaoCotBang()
    {
        UiHelpers.DamBaoCot(dgvRooms,
            ("MaPhong", "Mã phòng", 85),
            ("TenPhong", "Tên phòng học", 160),
            ("ViTri", "Vị trí", 140),
            ("SucChua", "Sức chứa", 80),
            ("ThietBi", "Trang thiết bị chuyên dụng", 240),
            ("TrangThai", "Trạng thái", 95));

        UiHelpers.DamBaoCot(dgvSchedules,
            ("MaLop", "Mã lớp", 85),
            ("TenLop", "Lớp học", 160),
            ("TenKhoaHoc", "Khóa học", 150),
            ("TenPhong", "Phòng học", 90),
            ("ThuText", "Thứ học trong tuần", 170),
            ("KhungGio", "Khung giờ học", 120),
            ("NgayApDungTu", "Ngày áp dụng", 90),
            ("TrangThai", "Trạng thái", 95));

        UiHelpers.DamBaoCot(dgvShifts,
            ("MaCaHoc", "Mã ca", 60),
            ("NgayHoc", "Ngày học", 85),
            ("ThuHoc", "Thứ", 60),
            ("TenLop", "Lớp học", 150),
            ("TenPhong", "Phòng học", 85),
            ("GiaoVien", "Giáo viên giảng dạy", 130),
            ("TroGiang", "Trợ giảng", 110),
            ("GioHoc", "Thời gian", 110),
            ("NoiDung", "Nội dung bài học", 200),
            ("Buoi", "Buổi / Loại buổi", 115),
            ("TrangThai", "Trạng thái", 95));
    }

    /// <summary>
    /// Chia thanh công cụ thành 2 nhóm tự co giãn: bộ lọc neo trái, các nút hành động neo phải.
    /// Dùng FlowLayoutPanel để không phải tính toạ độ thủ công (tránh các nút đè lên nhau).
    /// </summary>
    private void DungThanhCongCu()
    {
        var flpLoc = new FlowLayoutPanel
        {
            Dock = DockStyle.Left,
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            WrapContents = false,
            FlowDirection = FlowDirection.LeftToRight,
            Padding = new Padding(0, 2, 0, 0)
        };

        txtSearch.Margin = new Padding(0, 4, 10, 0);
        cboFilter.Margin = new Padding(0, 3, 10, 0);
        btnSearch.Margin = new Padding(0, 0, 10, 0);
        btnRefresh.Margin = new Padding(0, 0, 10, 0);

        flpLoc.Controls.Add(txtSearch);
        flpLoc.Controls.Add(cboFilter);
        flpLoc.Controls.Add(btnSearch);
        flpLoc.Controls.Add(btnRefresh);

        var flpHanhDong = new FlowLayoutPanel
        {
            Dock = DockStyle.Right,
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            WrapContents = false,
            FlowDirection = FlowDirection.RightToLeft,
            Padding = new Padding(0, 2, 4, 0)
        };

        foreach (var button in new[] { btnAdd, _btnSinhCa, _btnTrangThai, _btnDiemDanh, _btnNgayLe, _btnSuaLich, _btnXoaLich, _btnSuaPhong, _btnXoaPhong, _btnXoaCa })
        {
            button.Margin = new Padding(8, 0, 0, 0);
        }

        // Thứ tự Add = thứ tự từ PHẢI sang TRÁI.
        flpHanhDong.Controls.Add(btnAdd);
        flpHanhDong.Controls.Add(_btnSinhCa);
        flpHanhDong.Controls.Add(_btnDongBoGiaoVien);
        flpHanhDong.Controls.Add(_btnNgayLe);
        flpHanhDong.Controls.Add(_btnSuaLich);
        flpHanhDong.Controls.Add(_btnXoaLich);
        flpHanhDong.Controls.Add(_btnSuaPhong);
        flpHanhDong.Controls.Add(_btnXoaPhong);
        flpHanhDong.Controls.Add(_btnXoaCa);
        flpHanhDong.Controls.Add(_btnTrangThai);
        flpHanhDong.Controls.Add(_btnDiemDanh);

        pnlToolbar.Controls.Add(flpLoc);
        pnlToolbar.Controls.Add(flpHanhDong);
    }

    /// <summary>
    /// Tải song song phòng học, lịch học tuần, ca học và số liệu tổng quan từ API.
    /// <para>
    /// <paramref name="imLang"/> = <c>true</c> khi TỰ LÀM MỚI định kỳ: không đổi dòng tóm tắt,
    /// không bật con trỏ chờ → bảng không bị nháy môi 60 giây.
    /// </para>
    /// </summary>
    private async Task ReloadAsync(bool imLang = false)
    {
        if (!imLang)
        {
            lblSummary.Text = "Đang tải dữ liệu lịch học...";
            UseWaitCursor = true;
        }

        var roomsTask = AppSession.Api.GetAsync<PagedResult<RoomListItemDto>>(
            QueryStringBuilder.Build("admin/rooms", ("page", "1"), ("pageSize", "500")));
        var schedulesTask = AppSession.Api.GetAsync<PagedResult<ScheduleListItemDto>>(
            QueryStringBuilder.Build("admin/schedules", ("page", "1"), ("pageSize", "500")));
        var sessionsTask = AppSession.Api.GetAsync<PagedResult<SessionListItemDto>>(
            QueryStringBuilder.Build("admin/sessions", ("page", "1"), ("pageSize", "500")));
        var classesTask = AppSession.Api.GetAsync<PagedResult<ClassListItemDto>>(
            QueryStringBuilder.Build("admin/classes", ("page", "1"), ("pageSize", "500")));
        var teachersTask = AppSession.Api.GetAsync<PagedResult<TeacherListItemDto>>(
            QueryStringBuilder.Build("admin/teachers", ("page", "1"), ("pageSize", "300")));
        var overviewTask = AppSession.Api.GetAsync<ReportOverviewDto>("admin/reports/overview");

        await Task.WhenAll(roomsTask, schedulesTask, sessionsTask, classesTask, teachersTask, overviewTask);

        if (!imLang)
        {
            UseWaitCursor = false;
        }

        _rooms = roomsTask.Result.Data?.Items ?? Array.Empty<RoomListItemDto>();
        _schedules = schedulesTask.Result.Data?.Items ?? Array.Empty<ScheduleListItemDto>();
        _sessions = sessionsTask.Result.Data?.Items ?? Array.Empty<SessionListItemDto>();
        _classes = classesTask.Result.Data?.Items ?? Array.Empty<ClassListItemDto>();
        _teachers = teachersTask.Result.Data?.Items ?? Array.Empty<TeacherListItemDto>();
        _overview = overviewTask.Result.Data;

        var loiDau =
            (roomsTask.Result.Success ? null : roomsTask.Result.ErrorMessage)
            ?? (schedulesTask.Result.Success ? null : schedulesTask.Result.ErrorMessage)
            ?? (sessionsTask.Result.Success ? null : sessionsTask.Result.ErrorMessage);

        if (loiDau is not null)
        {
            lblSummary.Text = loiDau;
        }

        FillStats();
        FillFilterOptions();
        ApplyFilter();
    }

    private void FillStats()
    {
        var usingRooms = _rooms.Count(r => r.TrangThai == "Đang sử dụng");
        var tongCaHoc = _overview?.CaHoc.TongSo ?? _sessions.Count;

        // Mỗi lớp có 2 dòng lịch (2 buổi/tuần) → đếm theo LỚP cho đúng nghĩa "thời khóa biểu".
        var soLopCoLich = _schedules.Select(s => s.MaLopHoc).Distinct().Count();

        tblStats.Controls.Clear();
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Tổng số phòng học", $"{_rooms.Count} Phòng", "Các phòng chuẩn âm thanh & máy lạnh", Theme.Primary), 0, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Đang sử dụng", $"{usingRooms} Phòng", "Các lớp đang học trong ca", Theme.Success), 1, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Lịch học tuần", $"{soLopCoLich} Thời khóa biểu", "Lịch học cố định theo lớp (2 buổi/tuần)", Theme.Purple), 2, 0);
        tblStats.Controls.Add(UI.UiHelpers.CreateStatCard("Ca học thực tế", $"{tongCaHoc} Buổi học", "Tiến độ bài học đang diễn ra", Theme.Warning), 3, 0);
    }

    private void SwitchTab(int tabIndex)
    {        _currentTab = tabIndex;

        btnTabRooms.BackColor = _currentTab == 0 ? Theme.Primary : Color.White;
        btnTabRooms.ForeColor = _currentTab == 0 ? Color.White : Theme.TextDark;
        btnTabRooms.Font = _currentTab == 0 ? Theme.FontBold : Theme.FontRegular;

        btnTabSchedules.BackColor = _currentTab == 1 ? Theme.Primary : Color.White;
        btnTabSchedules.ForeColor = _currentTab == 1 ? Color.White : Theme.TextDark;
        btnTabSchedules.Font = _currentTab == 1 ? Theme.FontBold : Theme.FontRegular;

        btnTabShifts.BackColor = _currentTab == 2 ? Theme.Primary : Color.White;
        btnTabShifts.ForeColor = _currentTab == 2 ? Color.White : Theme.TextDark;
        btnTabShifts.Font = _currentTab == 2 ? Theme.FontBold : Theme.FontRegular;

        dgvRooms.Visible = _currentTab == 0;
        dgvSchedules.Visible = _currentTab == 1;
        dgvShifts.Visible = _currentTab == 2;

        if (_btnDiemDanh is not null) _btnDiemDanh.Visible = _currentTab == 2;
        if (_btnTrangThai is not null) _btnTrangThai.Visible = _currentTab != 0;
        if (_btnTrangThai is not null) _btnTrangThai.Text = _currentTab == 2 ? "Trạng thái ca" : "Trạng thái lịch";
        if (_btnSinhCa is not null) _btnSinhCa.Visible = _currentTab == 1;
        if (_btnDongBoGiaoVien is not null) _btnDongBoGiaoVien.Visible = _currentTab == 2;
        if (_btnNgayLe is not null) _btnNgayLe.Visible = _currentTab == 1;
        if (_btnSuaLich is not null) _btnSuaLich.Visible = _currentTab == 1;
        if (_btnXoaLich is not null) _btnXoaLich.Visible = _currentTab == 1;
        if (_btnSuaPhong is not null) _btnSuaPhong.Visible = _currentTab == 0;
        if (_btnXoaPhong is not null) _btnXoaPhong.Visible = _currentTab == 0;
        if (_btnXoaCa is not null) _btnXoaCa.Visible = _currentTab == 2;

        btnAdd.Text = _currentTab switch
        {
            0 => "Thêm phòng học",
            1 => "Xếp lịch học",
            2 => "Thêm ca học",
            _ => "Thêm mới"
        };

        FillFilterOptions();
        ApplyFilter();
    }

    /// <summary>Nạp lại danh mục lọc theo tab đang chọn (dữ liệu thật từ API).</summary>
    private void FillFilterOptions()
    {
        _dangNap = true;

        var dangChonChuoi = cboFilter.SelectedItem as string;
        var dangChon = (cboFilter.SelectedItem as LopLoc)?.MaLopHoc;

        cboFilter.Items.Clear();
        cboFilter.Items.Add(AllOption);

        if (_currentTab == 0)
        {
            // Tab phòng học: lọc theo TRẠNG THÁI (chuỗi).
            foreach (var item in _rooms.Select(r => r.TrangThai)
                         .Where(x => !string.IsNullOrWhiteSpace(x))
                         .Distinct().OrderBy(x => x))
            {
                cboFilter.Items.Add(item);
            }

            var viTri = cboFilter.Items.IndexOf(dangChonChuoi ?? string.Empty);
            cboFilter.SelectedIndex = viTri > 0 ? viTri : 0;
            _dangNap = false;
            return;
        }

        // Tab lịch học / ca học: lọc theo LỚP — dùng MÃ để không lẫn lớp trùng tên.
        var lopNguon = _currentTab == 1
            ? _schedules.Select(s => (s.MaLopHoc, s.MaLop, s.TenLop))
            : _sessions.Select(s => (s.MaLopHoc, s.MaLop, s.TenLop));

        foreach (var lop in lopNguon.Distinct().OrderByDescending(x => x.MaLopHoc))
        {
            cboFilter.Items.Add(new LopLoc(lop.MaLopHoc, $"{lop.MaLop} — {lop.TenLop}"));
        }

        if (dangChon is null)
        {
            cboFilter.SelectedIndex = 0;
        }
        else
        {
            var viTri = cboFilter.Items.Cast<object>()
                .Select((item, i) => (item, i))
                .FirstOrDefault(t => t.item is LopLoc l && l.MaLopHoc == dangChon.Value).i;

            cboFilter.SelectedIndex = viTri > 0 ? viTri : 0;
        }

        _dangNap = false;
    }

    /// <summary>Mục lọc "lớp" — hiển thị "Mã — Tên" nhưng so sánh bằng MÃ lớp.</summary>
    private sealed record LopLoc(int MaLopHoc, string MoTa)
    {
        public override string ToString() => MoTa;
    }

    private void ApplyFilter()
    {
        // Chốt chặn cuối: không bao giờ thêm dòng vào bảng chưa có cột.
        DamBaoCotBang();

        var kw = txtSearch.Text.Trim();
        var filterRaw = cboFilter.SelectedItem;
        var filter = filterRaw?.ToString() ?? AllOption;

        if (_currentTab == 0)
        {
            var query = _rooms.AsEnumerable();
            if (filter != AllOption) query = query.Where(r => r.TrangThai == filter);
            if (!string.IsNullOrWhiteSpace(kw))
            {
                query = query.Where(r => r.TenPhong.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                                         r.MaPhong.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                                         (r.ThietBi != null && r.ThietBi.Contains(kw, StringComparison.OrdinalIgnoreCase)));
            }

            var list = query.OrderBy(r => r.MaPhong).ToList();
            dgvRooms.Rows.Clear();
            foreach (var r in list)
            {
                var rowIdx = dgvRooms.Rows.Add(
                    r.MaPhong,
                    r.TenPhong,
                    r.ViTri ?? "—",
                    $"{r.SucChua} chỗ",
                    r.ThietBi ?? "—",
                    r.TrangThai
                );
                dgvRooms.Rows[rowIdx].Cells["TrangThai"].Style.ForeColor = UiHelpers.StatusColor(r.TrangThai);
                dgvRooms.Rows[rowIdx].Tag = r;
            }
            lblSummary.Text = $"Hiển thị {list.Count}/{_rooms.Count} phòng học phù hợp";
        }
        else if (_currentTab == 1)
        {
            var query = _schedules.AsEnumerable();
            if (filterRaw is LopLoc lopLoc) query = query.Where(s => s.MaLopHoc == lopLoc.MaLopHoc);
            if (!string.IsNullOrWhiteSpace(kw))
            {
                query = query.Where(s => s.TenLop.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                                         s.MaLop.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                                         s.TenPhong.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                                         ThuText(s.ThuTrongTuan).Contains(kw, StringComparison.OrdinalIgnoreCase));
            }

            // Mỗi LỚP = 1 dòng (gộp đủ 2 thứ/tuần), cột "Thứ học" hiện cả 2 thứ.
            var list = query
                .GroupBy(s => s.MaLopHoc)
                .Select(g => TaoDongLichTuan(g.OrderBy(x => x.ThuTrongTuan).ToList()))
                .OrderBy(x => x.TenLop)
                .ToList();

            dgvSchedules.Rows.Clear();
            foreach (var s in list)
            {
                var rowIdx = dgvSchedules.Rows.Add(
                    s.MaLop,
                    s.TenLop,
                    s.TenKhoaHoc,
                    s.PhongText,
                    s.ThuText,
                    s.GioText,
                    s.NgayApDungText,
                    s.TrangThai
                );
                dgvSchedules.Rows[rowIdx].Cells["TrangThai"].Style.ForeColor = UiHelpers.StatusColor(s.TrangThai);
                dgvSchedules.Rows[rowIdx].Tag = s;
            }

            var soLop = list.Count;
            lblSummary.Text = $"Hiển thị {soLop} lớp có lịch tuần · {_schedules.Count} dòng lịch (mỗi lớp 2 buổi/tuần)";
        }
        else
        {
            var query = _sessions.AsEnumerable();
            if (filterRaw is LopLoc lopCa) query = query.Where(s => s.MaLopHoc == lopCa.MaLopHoc);
            if (!string.IsNullOrWhiteSpace(kw))
            {
                query = query.Where(s => s.TenLop.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                                         s.TenPhong.Contains(kw, StringComparison.OrdinalIgnoreCase) ||
                                         (s.NoiDungBaiHoc != null && s.NoiDungBaiHoc.Contains(kw, StringComparison.OrdinalIgnoreCase)) ||
                                         (s.TenGiaoVienThucTe != null && s.TenGiaoVienThucTe.Contains(kw, StringComparison.OrdinalIgnoreCase)));
            }

            var list = query.OrderByDescending(s => s.NgayHoc).ToList();
            dgvShifts.Rows.Clear();
            foreach (var s in list)
            {
                var nhanLoaiBuoi = s.LoaiBuoi switch
                {
                    "Buổi thi" => "Buổi thi",
                    "Kiểm tra" => "Kiểm tra",
                    _ => null
                };

                var rowIdx = dgvShifts.Rows.Add(
                    s.MaCaHoc,
                    UiHelpers.FormatDate(s.NgayHoc),
                    ThuText(ThuTrongTuan(s.NgayHoc)),
                    s.TenLop,
                    s.TenPhong,
                    s.TenGiaoVienThucTe ?? "—",
                    s.TenTroGiangThucTe ?? "—",
                    $"{s.GioBatDau:HH\\:mm} - {s.GioKetThuc:HH\\:mm}",
                    s.NoiDungBaiHoc ?? "—",
                    (s.SoBuoi is { } soBuoi ? $"Buổi {soBuoi}" : "—")
                        + (nhanLoaiBuoi is null ? string.Empty : " · " + nhanLoaiBuoi),
                    s.TrangThai
                );

                var row = dgvShifts.Rows[rowIdx];
                row.Cells["TrangThai"].Style.ForeColor = UiHelpers.StatusColor(s.TrangThai);

                // Cuối tuần (Thứ 7 / Chủ nhật) tô nhẹ để dễ nhận ra buổi dạy ngoài giờ hành chính.
                if (ThuTrongTuan(s.NgayHoc) >= 6)
                {
                    row.Cells["ThuHoc"].Style.ForeColor = Theme.Warning;
                    row.Cells["ThuHoc"].Style.Font = new Font(dgvShifts.Font, FontStyle.Bold);
                }

                // Tô màu + in đậm để phân biệt buổi KIỂM TRA / THI so với buổi học thường
                if (s.LoaiBuoi == "Buổi thi")
                {
                    row.DefaultCellStyle.BackColor = Color.FromArgb(243, 232, 255);  // tím nhạt
                    row.Cells["Buoi"].Style.ForeColor = Color.FromArgb(109, 40, 217);
                    row.Cells["Buoi"].Style.Font = new Font(dgvShifts.Font, FontStyle.Bold);
                }
                else if (s.LoaiBuoi == "Kiểm tra")
                {
                    row.DefaultCellStyle.BackColor = Color.FromArgb(254, 243, 199);  // hổ phách nhạt
                    row.Cells["Buoi"].Style.ForeColor = Color.FromArgb(180, 83, 9);
                    row.Cells["Buoi"].Style.Font = new Font(dgvShifts.Font, FontStyle.Bold);
                }

                row.Tag = s;
            }
            lblSummary.Text = $"Hiển thị {list.Count}/{_sessions.Count} ca học thực tế";
        }
    }

    /// <summary>1 = Thứ 2 … 7 = Chủ nhật (giống quy ước <c>ThuTrongTuan</c> của DB).</summary>
    private static int ThuTrongTuan(DateOnly ngay)
        => ngay.DayOfWeek == DayOfWeek.Sunday ? 7 : (int)ngay.DayOfWeek;

    private static string ThuText(int thuTrongTuan) => thuTrongTuan switch
    {
        1 => "Thứ 2",
        2 => "Thứ 3",
        3 => "Thứ 4",
        4 => "Thứ 5",
        5 => "Thứ 6",
        6 => "Thứ 7",
        7 => "Chủ nhật",
        _ => "—"
    };

    /// <summary>
    /// Sinh ĐÚNG 20 buổi (10 tuần × 2 buổi) cho lớp của lịch đang chọn —
    /// <c>POST /api/admin/sessions/generate</c>.
    /// <para>
    /// Backend tự: lấy 2 lịch của lớp, bắt đầu từ Ngày bắt đầu của lớp, dời buổi trùng ngày lễ
    /// sang tuần sau, gắn giáo viên/trợ giảng đang phân công, gắn nội dung bài học theo số buổi,
    /// và cập nhật lại Ngày kết thúc dự kiến của lớp.
    /// </para>
    /// </summary>
    /// <summary>
    /// Đồng bộ lại giáo viên cho các ca CHƯA diễn ra của lớp đang chọn:
    /// buổi đầu tuần → giáo viên nước ngoài, buổi còn lại → giáo viên chính.
    /// </summary>
    private async void BtnDongBoGiaoVien_Click(object? sender, EventArgs e)
    {
        if (dgvShifts.CurrentRow?.Tag is not SessionListItemDto ca)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một ca học thuộc lớp cần đồng bộ.",
                "Chưa chọn ca học", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var xacNhan = MessageBox.Show(FindForm(),
            $"Đồng bộ lại giáo viên cho các ca CHƯA diễn ra của lớp {ca.TenLop}?" + Environment.NewLine
            + "Quy ước: buổi đầu tuần do giáo viên nước ngoài dạy, buổi còn lại do giáo viên chính.",
            "Đồng bộ giáo viên", MessageBoxButtons.YesNo, MessageBoxIcon.Question,
            MessageBoxDefaultButton.Button2);

        if (xacNhan != DialogResult.Yes)
        {
            return;
        }

        UseWaitCursor = true;

        var ketQua = await AppSession.Api.PostAsync<SyncTeachersResponseDto>(
            "admin/sessions/sync-teachers",
            new { maLopHoc = ca.MaLopHoc });

        UseWaitCursor = false;

        if (!ketQua.Success || ketQua.Data is null)
        {
            MessageBox.Show(FindForm(),
                string.IsNullOrWhiteSpace(ketQua.ErrorMessage) ? "Không đồng bộ được giáo viên." : ketQua.ErrorMessage,
                "Đồng bộ thất bại", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return;
        }

        MessageBox.Show(FindForm(),
            $"Đã đồng bộ {ketQua.Data.SoCaCapNhat}/{ketQua.Data.TongSoCa} ca học."
            + Environment.NewLine
            + $"Không đổi: {ketQua.Data.SoCaKhongDoi} · Bỏ qua: {ketQua.Data.SoCaBoQua}"
            + Environment.NewLine
            + $"GV chính: {ketQua.Data.MaGiaoVienChinh ?? "—"} · GV nước ngoài: {ketQua.Data.MaGiaoVienNuocNgoai ?? "—"}",
            "Đồng bộ giáo viên", MessageBoxButtons.OK, MessageBoxIcon.Information);

        await ReloadAsync();
    }

    private async void BtnSinhCa_Click(object? sender, EventArgs e)
    {
        if (dgvSchedules.CurrentRow?.Tag is not LichTuanItem nhom)
        {
            MessageBox.Show(FindForm(),
                "Vui lòng chọn một lịch học trong bảng (tab 'Lịch học') để sinh ca.",
                "Chưa chọn lịch học", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var lich = nhom.DongDau;

        var xacNhan = MessageBox.Show(FindForm(),
            $"Sinh các buổi học theo khung của khóa cho lớp '{lich.TenLop}'?" + Environment.NewLine + Environment.NewLine
            + "• Số buổi = Số buổi của khóa học (thường là 20)" + Environment.NewLine
            + "• Bắt đầu từ Ngày bắt đầu của lớp" + Environment.NewLine
            + "• Buổi trùng ngày lễ sẽ tự dời sang tuần sau" + Environment.NewLine
            + "• Ngày kết thúc dự kiến của lớp sẽ được cập nhật",
            "Sinh ca học", MessageBoxButtons.YesNo, MessageBoxIcon.Question,
            MessageBoxDefaultButton.Button1);

        if (xacNhan != DialogResult.Yes)
        {
            return;
        }

        UseWaitCursor = true;

        var result = await AppSession.Api.PostAsync<GenerateSessionsResponseDto>(
            "admin/sessions/generate",
            new { maLichHoc = lich.MaLichHoc, boQuaThieuNoiDung = false });

        UseWaitCursor = false;

        // Khóa còn buổi CHƯA có nội dung → backend chặn. Cho phép xác nhận vẫn sinh.
        var thongDiepLoi = result.Success ? string.Empty : result.ThongDiepDayDu();

        if (!result.Success && thongDiepLoi.Contains("CHƯA có nội dung", StringComparison.Ordinal))
        {
            var vanSinh = MessageBox.Show(FindForm(),
                thongDiepLoi + Environment.NewLine + Environment.NewLine
                + "Vẫn sinh ca học? Các buổi thiếu nội dung sẽ để trống và bạn có thể bổ sung sau.",
                "Khóa học thiếu nội dung bài học",
                MessageBoxButtons.YesNo, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button2);

            if (vanSinh != DialogResult.Yes)
            {
                return;
            }

            UseWaitCursor = true;

            result = await AppSession.Api.PostAsync<GenerateSessionsResponseDto>(
                "admin/sessions/generate",
                new { maLichHoc = lich.MaLichHoc, boQuaThieuNoiDung = true });

            UseWaitCursor = false;
        }

        if (!result.Success || result.Data is null)
        {
            MessageBox.Show(FindForm(),
                string.IsNullOrWhiteSpace(result.ErrorMessage) ? "Không sinh được ca học." : result.ThongDiepDayDu(),
                "Sinh ca học thất bại", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return;
        }

        var data = result.Data;

        var thongBao = new List<string>
        {
            $"Lớp: {lich.TenLop}",
            $"Khung: {data.TongNgayKhop} buổi · {UiHelpers.FormatDate(data.ApDungTuThucTe)} → {UiHelpers.FormatDate(data.ApDungDenThucTe)}",
            string.Empty,
            $"• Tạo mới: {data.NgayTao.Count} buổi",
            $"• Đã có sẵn (bỏ qua): {data.NgayDaCo.Count} buổi",
            $"• Dời / xung đột: {data.NgayXungDot.Count}"
        };

        foreach (var xungDot in data.NgayXungDot.Take(10))
        {
            thongBao.Add($"    - {UiHelpers.FormatDate(xungDot.NgayHoc)}: {xungDot.LyDo}");
        }

        if (data.NgayXungDot.Count > 10)
        {
            thongBao.Add($"    … và {data.NgayXungDot.Count - 10} ngày khác");
        }

        MessageBox.Show(FindForm(), string.Join(Environment.NewLine, thongBao),
            "Kết quả sinh ca học", MessageBoxButtons.OK,
            data.NgayXungDot.Count > 0 ? MessageBoxIcon.Warning : MessageBoxIcon.Information);

        await ReloadAsync();
    }

    private void BtnTrangThai_Click(object? sender, EventArgs e)
    {
        var menu = new ContextMenuStrip { Font = Theme.FontRegular };

        if (_currentTab == 2)
        {
            if (dgvShifts.CurrentRow?.Tag is not SessionListItemDto caHoc)
            {
                MessageBox.Show(FindForm(), "Vui lòng chọn một ca học trong danh sách.",
                    "Chưa chọn ca học", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }

            foreach (var trangThai in new[] { "Chưa diễn ra", "Đang diễn ra", "Đã hoàn thành", "Đã hủy" })
            {
                var item = menu.Items.Add($"Ca #{caHoc.MaCaHoc} → {trangThai}");
                item.Enabled = trangThai != caHoc.TrangThai;
                item.Click += async (_, _) => await DoiTrangThaiCaAsync(caHoc, trangThai);
            }
        }
        else if (_currentTab == 1)
        {
            if (dgvSchedules.CurrentRow?.Tag is not LichTuanItem nhom)
            {
                MessageBox.Show(FindForm(), "Vui lòng chọn một lịch học trong danh sách.",
                    "Chưa chọn lịch", MessageBoxButtons.OK, MessageBoxIcon.Information);
                return;
            }

            foreach (var trangThai in new[] { "Hoạt động", "Ngừng áp dụng" })
            {
                var item = menu.Items.Add($"{nhom.MaLop} → {trangThai}");
                item.Enabled = trangThai != nhom.TrangThai;
                item.Click += async (_, _) => await DoiTrangThaiLichAsync(nhom, trangThai);
            }
        }
        else
        {
            return;
        }

        menu.Show(_btnTrangThai, new Point(0, _btnTrangThai.Height));
    }

    private async Task DoiTrangThaiCaAsync(SessionListItemDto caHoc, string trangThai)
    {
        var result = await AppSession.Api.PatchAsync<SessionListItemDto>(
            $"admin/sessions/{caHoc.MaCaHoc}/status", new { trangThai });

        if (!result.Success)
        {
            MessageBox.Show(FindForm(),
                string.IsNullOrWhiteSpace(result.ErrorMessage) ? "Không đổi được trạng thái ca học." : result.ErrorMessage,
                "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        await ReloadAsync();
    }

    private async Task DoiTrangThaiLichAsync(LichTuanItem nhom, string trangThai)
    {
        // Mỗi lớp có 2 dòng lịch (2 thứ/tuần) → đổi trạng thái cho CẢ 2.
        foreach (var dong in nhom.Dongs)
        {
            var result = await AppSession.Api.PatchAsync<ScheduleListItemDto>(
                $"admin/schedules/{dong.MaLichHoc}/status", new { trangThai });

            if (!result.Success)
            {
                MessageBox.Show(FindForm(),
                    string.IsNullOrWhiteSpace(result.ErrorMessage) ? "Không đổi được trạng thái lịch học." : result.ErrorMessage,
                    "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
        }

        await ReloadAsync();
    }

    private async void BtnDiemDanh_Click(object? sender, EventArgs e)
    {
        if (dgvShifts.CurrentRow?.Tag is not SessionListItemDto caHoc)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một ca học trong danh sách.",
                "Chưa chọn ca học", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        using var dlg = new FormDiemDanh(caHoc.MaCaHoc);

        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    /// <summary>Mở màn quản lý NGÀY LỄ (thêm / sửa / xóa) — dùng khi sinh ca học.</summary>
    private async void BtnNgayLe_Click(object? sender, EventArgs e)
    {
        using var dlg = new FormNgayLe();

        dlg.ShowDialog(FindForm());
    }

    /// <summary>Sửa phòng học đang chọn (tab Phòng học).</summary>
    private async void BtnSuaPhong_Click(object? sender, EventArgs e)
    {
        if (dgvRooms.CurrentRow?.Tag is not RoomListItemDto phong)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một phòng học trong bảng.",
                "Chưa chọn phòng", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        using var dlg = new FormPhongHoc(phong);

        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    /// <summary>Xoá phòng học đang chọn — backend chặn nếu còn lịch/ca học dùng phòng.</summary>
    private async void BtnXoaPhong_Click(object? sender, EventArgs e)
    {
        if (dgvRooms.CurrentRow?.Tag is not RoomListItemDto phong)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một phòng học trong bảng.",
                "Chưa chọn phòng", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var xacNhan = MessageBox.Show(FindForm(),
            $"Xoá phòng '{phong.MaPhong} — {phong.TenPhong}'?\n\n"
            + "Chỉ xoá được khi chưa có lịch học / ca học dùng phòng này.",
            "Xác nhận xoá phòng", MessageBoxButtons.YesNo, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button2);

        if (xacNhan != DialogResult.Yes)
        {
            return;
        }

        UseWaitCursor = true;

        var result = await AppSession.Api.DeleteAsync<RoomListItemDto>($"admin/rooms/{phong.MaPhongHoc}");

        UseWaitCursor = false;

        if (!result.Success)
        {
            MessageBox.Show(FindForm(),
                string.IsNullOrWhiteSpace(result.ErrorMessage) ? "Không xoá được phòng học." : result.ErrorMessage,
                "Không thể xoá", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        await ReloadAsync();
    }

    private async void BtnAdd_Click(object? sender, EventArgs e)
    {
        if (_currentTab == 0)
        {
            using var dlgPhong = new FormPhongHoc();

            if (dlgPhong.ShowDialog(FindForm()) == DialogResult.OK)
            {
                await ReloadAsync();

                if (dlgPhong.PhongVuaTao is { } phong)
                {
                    MessageBox.Show(FindForm(),
                        $"Đã thêm phòng '{phong.MaPhong}' — {phong.TenPhong} (sức chứa {phong.SucChua}).\n\n"
                        + "Phòng mới xuất hiện trong danh sách phòng và trong ô chọn phòng khi xếp lịch / tạo ca học.",
                        "Thêm phòng học thành công", MessageBoxButtons.OK, MessageBoxIcon.Information);
                }
            }

            return;
        }

        if (_currentTab == 1)
        {
            using var dlg = new FormLichHoc(_classes, _rooms);
            if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
            {
                await ReloadAsync();
            }
            return;
        }

        if (_currentTab == 2)
        {
            using var dlg = new FormCaHoc(_classes, _rooms, _schedules, _teachers);
            if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
            {
                await ReloadAsync();
            }
            return;
        }
    }

    private async void DgvSchedules_CellDoubleClick(object? sender, DataGridViewCellEventArgs e)
    {
        if (e.RowIndex < 0) return;
        if (dgvSchedules.Rows[e.RowIndex].Tag is not LichTuanItem nhom) return;

        await SuaLichTuanAsync(nhom);
    }

    /// <summary>Sửa lịch học tuần của lớp đang chọn (phòng học + trạng thái của cả 2 dòng lịch).</summary>
    private async void BtnSuaLich_Click(object? sender, EventArgs e)
    {
        if (dgvSchedules.CurrentRow?.Tag is not LichTuanItem nhom)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một lớp trong bảng để sửa lịch học tuần.",
                "Chưa chọn lịch", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        await SuaLichTuanAsync(nhom);
    }

    private async Task SuaLichTuanAsync(LichTuanItem nhom)
    {
        using var dlg = new FormSuaLichTuan(nhom.Dongs, _rooms);

        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    /// <summary>
    /// Xóa lịch học tuần (cả 2 thứ). Backend chặn nếu lớp đã sinh ca học thực tế
    /// (CaHoc tham chiếu LichHoc bằng khóa ngoại) → khi đó mời người dùng chuyển
    /// sang "Ngừng áp dụng" thay vì xóa cứng.
    /// </summary>
    private async void BtnXoaLich_Click(object? sender, EventArgs e)
    {
        if (dgvSchedules.CurrentRow?.Tag is not LichTuanItem nhom)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một lớp trong bảng để xóa lịch học tuần.",
                "Chưa chọn lịch", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var xacNhan = MessageBox.Show(FindForm(),
            $"Xóa lịch học tuần của lớp '{nhom.TenLop}' ({nhom.MaLop})?" + Environment.NewLine + Environment.NewLine
            + $"• Thứ học: {nhom.ThuText}" + Environment.NewLine
            + $"• Khung giờ: {nhom.GioText}" + Environment.NewLine + Environment.NewLine
            + "Chỉ xóa được khi lớp CHƯA sinh buổi học nào.",
            "Xác nhận xóa lịch tuần", MessageBoxButtons.YesNo, MessageBoxIcon.Warning,
            MessageBoxDefaultButton.Button2);

        if (xacNhan != DialogResult.Yes)
        {
            return;
        }

        UseWaitCursor = true;

        ApiResult<ScheduleListItemDto>? loi = null;

        foreach (var dong in nhom.Dongs)
        {
            var result = await AppSession.Api.DeleteAsync<ScheduleListItemDto>($"admin/schedules/{dong.MaLichHoc}");

            if (!result.Success)
            {
                loi = result;
                break;
            }
        }

        UseWaitCursor = false;

        if (loi is null)
        {
            await ReloadAsync();
            return;
        }

        // Đã có ca học thực tế tham chiếu → không xóa cứng được. Đề nghị "Ngừng áp dụng".
        var chuyenTrangThai = MessageBox.Show(FindForm(),
            loi.ThongDiepDayDu() + Environment.NewLine + Environment.NewLine
            + "Bạn có muốn chuyển lịch này sang 'Ngừng áp dụng' không?" + Environment.NewLine
            + "(Lịch sẽ không còn dùng để sinh ca / gợi ý ca học, các ca học cũ vẫn giữ nguyên.)",
            "Không xóa cứng được", MessageBoxButtons.YesNo, MessageBoxIcon.Question,
            MessageBoxDefaultButton.Button1);

        if (chuyenTrangThai == DialogResult.Yes)
        {
            await DoiTrangThaiLichAsync(nhom, "Ngừng áp dụng");
            return;
        }

        await ReloadAsync();
    }

    /// <summary>
    /// Gộp các dòng lịch của CÙNG 1 lớp thành 1 dòng hiển thị:
    /// phòng, ĐỦ 2 thứ học (lấy từ lớp), khung giờ và ngày áp dụng.
    /// </summary>
    private LichTuanItem TaoDongLichTuan(IReadOnlyList<ScheduleListItemDto> dong)
    {
        var dau = dong[0];
        var lop = _classes.FirstOrDefault(c => c.MaLopHoc == dau.MaLopHoc);

        var dsThu = new List<int>();

        if (lop?.ThuBuoi1 is { } thu1) dsThu.Add(thu1);
        if (lop?.ThuBuoi2 is { } thu2 && !dsThu.Contains(thu2)) dsThu.Add(thu2);

        if (dsThu.Count == 0)
        {
            dsThu = dong.Select(x => x.ThuTrongTuan).Distinct().OrderBy(x => x).ToList();
        }

        var phong = string.Join(" · ", dong
            .Select(x => x.TenPhong)
            .Where(x => !string.IsNullOrWhiteSpace(x))
            .Distinct());

        return new LichTuanItem(
            dong,
            phong.Length == 0 ? "—" : phong,
            dsThu.Count == 0 ? "—" : string.Join(" · ", dsThu.Select(ThuText)),
            $"{dau.GioBatDau:HH\\:mm} - {dau.GioKetThuc:HH\\:mm}",
            UiHelpers.FormatDate(dau.NgayApDungTu),
            dong.Any(x => x.TrangThai == "Hoạt động") ? "Hoạt động" : dau.TrangThai)
        {
            TenKhoaHoc = lop?.TenKhoaHoc ?? dau.TenKhoaHoc
        };
    }

    /// <summary>Một dòng "Lịch học tuần" = 1 LỚP, gộp mọi dòng lịch của lớp đó.</summary>
    private sealed record LichTuanItem(
        IReadOnlyList<ScheduleListItemDto> Dongs,
        string PhongText,
        string ThuText,
        string GioText,
        string NgayApDungText,
        string TrangThai)
    {
        public ScheduleListItemDto DongDau => Dongs[0];

        public string MaLop => DongDau.MaLop;

        public string TenLop => DongDau.TenLop;

        /// <summary>Tên khóa học của lớp — hiển thị thành cột riêng cho dễ nhìn.</summary>
        public string TenKhoaHoc { get; init; } = string.Empty;
    }

    private async void DgvShifts_CellDoubleClick(object? sender, DataGridViewCellEventArgs e)
    {
        if (e.RowIndex < 0) return;
        if (dgvShifts.Rows[e.RowIndex].Tag is not SessionListItemDto caHoc) return;

        using var dlg = new FormCaHoc(_classes, _rooms, _schedules, _teachers, caHoc);
        if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
        {
            await ReloadAsync();
        }
    }

    /// <summary>
    /// Xoá CA HỌC đang chọn (tab "Ca học thực tế") — <c>DELETE /api/admin/sessions/{id}</c>.
    /// <para>
    /// Backend chỉ cho xoá khi ca CHƯA có bản ghi điểm danh; ca đã dạy nên đổi trạng thái
    /// "Đã hủy" thay vì xoá để giữ lịch sử.
    /// </para>
    /// </summary>
    private async Task XoaCaHocAsync()
    {
        if (_currentTab != 2)
        {
            return;
        }

        if (dgvShifts.CurrentRow?.Tag is not SessionListItemDto caHoc)
        {
            MessageBox.Show(FindForm(), "Vui lòng chọn một ca học trong danh sách.",
                "Chưa chọn ca học", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return;
        }

        var xacNhan = MessageBox.Show(FindForm(),
            $"Xoá ca học ngày {UiHelpers.FormatDate(caHoc.NgayHoc)} "
            + $"({caHoc.GioBatDau:HH\\:mm}–{caHoc.GioKetThuc:HH\\:mm}) của lớp '{caHoc.TenLop}'?"
            + Environment.NewLine + Environment.NewLine
            + "Chỉ xoá được khi ca CHƯA có điểm danh." + Environment.NewLine
            + "Ca đã dạy nên chuyển sang trạng thái \"Đã hủy\" để giữ lịch sử.",
            "Xác nhận xoá ca học",
            MessageBoxButtons.YesNo, MessageBoxIcon.Warning, MessageBoxDefaultButton.Button2);

        if (xacNhan != DialogResult.Yes)
        {
            return;
        }

        UseWaitCursor = true;

        var result = await AppSession.Api.DeleteAsync<SessionListItemDto>(
            $"admin/sessions/{caHoc.MaCaHoc}");

        UseWaitCursor = false;

        if (!result.Success)
        {
            MessageBox.Show(FindForm(),
                string.IsNullOrWhiteSpace(result.ErrorMessage)
                    ? "Không xoá được ca học."
                    : result.ThongDiepDayDu(),
                "Xoá ca học thất bại", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return;
        }

        await ReloadAsync();
    }
}

