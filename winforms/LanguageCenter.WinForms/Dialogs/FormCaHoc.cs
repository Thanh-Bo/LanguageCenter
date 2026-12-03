using LanguageCenter.WinForms.Api;
using LanguageCenter.WinForms.UI;

namespace LanguageCenter.WinForms.Dialogs;

/// <summary>Ca học thực tế — <c>POST|PATCH /api/admin/sessions</c>.</summary>
public sealed class FormCaHoc : Form
{
    private readonly SessionListItemDto? _existing;
    private readonly IReadOnlyList<ClassListItemDto> _classes;
    private readonly IReadOnlyList<RoomListItemDto> _rooms;
    private readonly IReadOnlyList<ScheduleListItemDto> _schedules;
    private readonly IReadOnlyList<TeacherListItemDto> _teachers;

    private readonly ComboBox _cboLop = UiHelpers.CreateComboBox(320);
    private readonly TextBox _txtLich = new();
    private readonly ComboBox _cboPhong = UiHelpers.CreateComboBox(320);
    private readonly ComboBox _cboGiaoVien = UiHelpers.CreateComboBox(320);
    private readonly ComboBox _cboTroGiang = UiHelpers.CreateComboBox(320);
    private readonly DateTimePicker _dtpNgayHoc = new();
    private readonly DateTimePicker _dtpBatDau = new();
    private readonly DateTimePicker _dtpKetThuc = new();
    private readonly TextBox _txtLyDo = UiHelpers.CreateTextBox(320);
    private readonly ComboBox _cboLoaiBuoi = UiHelpers.CreateComboBox(212);
    private readonly Label _lblBuoi = new();
    private readonly Label _lblThongBao = new();
    private readonly Button _btnLuu = UiHelpers.CreatePrimaryButton("Lưu ca học", 150, 36);
    private readonly Button _btnHuy = UiHelpers.CreateSecondaryButton("Hủy bỏ", 110, 36);

    /// <summary>Tooltip cho ô lịch định kỳ (chuỗi có thể dài hơn bề rộng ô).</summary>
    private readonly ToolTip _tipLich = new();

    public bool DataChanged { get; private set; }

    /// <summary>Gợi ý do backend tính cho ca kế tiếp (buổi, ngày, GV, nội dung…).</summary>
    private SessionSuggestionDto? _goiY;

    public FormCaHoc(
        IReadOnlyList<ClassListItemDto> classes,
        IReadOnlyList<RoomListItemDto> rooms,
        IReadOnlyList<ScheduleListItemDto> schedules,
        IReadOnlyList<TeacherListItemDto> teachers,
        SessionListItemDto? existing = null)
    {
        _classes = classes;
        _rooms = rooms;
        _schedules = schedules;
        _teachers = teachers;
        _existing = existing;

        Text = existing is null ? "Thêm ca học" : "Cập nhật ca học";
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        ShowInTaskbar = false;
        ClientSize = new Size(600, 644);
        BackColor = Color.White;
        Font = Theme.FontRegular;

        DungGiaoDien();
        UI.KiemTraNhap.BatTuNoiChieuCao(this);
        NapDuLieu();

        if (existing is not null)
        {
            NapCaHocDangSua();
            return;
        }

        // THÊM CA MỚI: phải chủ động xin gợi ý NGAY khi form hiện ra.
        // (Trước đây việc này nhờ sự kiện SelectedIndexChanged của ô "Lịch định kỳ";
        //  ô đó đã bỏ nên nếu không gọi ở đây, form sẽ trống: ngày = hôm nay,
        //  giáo viên = "— Không chỉ định —".)
        Shown += async (_, _) => await ApDungGoiYAsync();
    }

    private void DungGiaoDien()
    {
        Controls.Add(new Label
        {
            Text = _existing is null ? "THÊM CA HỌC THỰC TẾ" : "CẬP NHẬT CA HỌC",
            Font = Theme.FontHeading,
            ForeColor = Theme.Primary,
            AutoSize = true,
            Location = new Point(24, 18)
        });

        DatTruong("Lớp học *", _cboLop, 56);

        // Lịch định kỳ là thuộc tính của LỚP (2 buổi/tuần = 2 thứ) — KHÔNG cho chọn,
        // chỉ hiển thị để biết lớp học vào những thứ/giờ/phòng nào.
        // Ngày + buổi của ca do backend suy ra theo quy ước buổi lẻ / buổi chẵn.
        _txtLich.ReadOnly = true;
        _txtLich.BackColor = Theme.ContentBackground;
        _txtLich.Font = Theme.FontRegular;
        _txtLich.Width = 552; // rộng hết form để thấy đủ "Thứ 2 · Thứ 4 · giờ · phòng"
        DatTruong("Lịch định kỳ của lớp (tự động)", _txtLich, 116);

        DatTruong("Phòng học *", _cboPhong, 176);
        DatTruong("Giáo viên thực tế", _cboGiaoVien, 236);
        DatTruong("Trợ giảng thực tế", _cboTroGiang, 296);

        _dtpNgayHoc.Format = DateTimePickerFormat.Short;
        _dtpNgayHoc.Width = 320;
        DatTruong("Ngày học", _dtpNgayHoc, 356);

        _dtpBatDau.Format = DateTimePickerFormat.Time;
        _dtpBatDau.ShowUpDown = true;
        _dtpBatDau.Width = 140;
        _dtpBatDau.Value = DateTime.Today.AddHours(18);
        _dtpBatDau.Location = new Point(24, 434);
        Controls.Add(new Label
        {
            Text = "Giờ bắt đầu",
            AutoSize = true,
            ForeColor = Theme.TextMedium,
            Font = Theme.FontSub,
            Location = new Point(24, 414)
        });
        Controls.Add(_dtpBatDau);

        _dtpKetThuc.Format = DateTimePickerFormat.Time;
        _dtpKetThuc.ShowUpDown = true;
        _dtpKetThuc.Width = 140;
        _dtpKetThuc.Value = DateTime.Today.AddHours(20);
        _dtpKetThuc.Location = new Point(200, 434);

        // MỖI BUỔI CỐ ĐỊNH 2 GIỜ — người dùng không nhập tay, luôn = giờ bắt đầu + 2h.
        _dtpKetThuc.Enabled = false;
        _dtpBatDau.ValueChanged += (_, _) => CapNhatGioKetThuc();

        Controls.Add(new Label
        {
            Text = "Giờ kết thúc (tự động +2 giờ)",
            AutoSize = true,
            ForeColor = Theme.TextMedium,
            Font = Theme.FontSub,
            Location = new Point(200, 414)
        });
        Controls.Add(_dtpKetThuc);

        // Loại buổi — "Buổi học" / "Kiểm tra" / "Buổi thi" (tô màu khác nhau ở màn danh sách).
        _cboLoaiBuoi.DropDownStyle = ComboBoxStyle.DropDownList;
        _cboLoaiBuoi.Items.Clear();
        _cboLoaiBuoi.Items.AddRange(["Buổi học", "Kiểm tra", "Buổi thi"]);
        _cboLoaiBuoi.SelectedIndex = 0;
        _cboLoaiBuoi.Location = new Point(360, 434);
        Controls.Add(new Label
        {
            Text = "Loại buổi",
            AutoSize = true,
            ForeColor = Theme.TextMedium,
            Font = Theme.FontSub,
            Location = new Point(360, 414)
        });
        Controls.Add(_cboLoaiBuoi);

        // Số thứ tự buổi do backend đánh — chỉ hiển thị.
        _lblBuoi.AutoSize = true;
        _lblBuoi.ForeColor = Theme.Primary;
        _lblBuoi.Font = Theme.FontSub;
        _lblBuoi.Location = new Point(440, 24);
        Controls.Add(_lblBuoi);

        DatTruong("Lý do thay đổi (nếu có)", _txtLyDo, 480);

        _lblThongBao.AutoSize = false;
        _lblThongBao.Size = new Size(552, 34);
        _lblThongBao.Location = new Point(24, 538);
        _lblThongBao.ForeColor = Theme.Danger;
        _lblThongBao.Font = Theme.FontSub;
        Controls.Add(_lblThongBao);

        _btnLuu.Location = new Point(304, 582);
        _btnLuu.Click += async (_, _) => await LuuAsync();

        _btnHuy.Location = new Point(462, 582);
        _btnHuy.Click += (_, _) => { DialogResult = DialogResult.Cancel; Close(); };

        Controls.Add(_btnLuu);
        Controls.Add(_btnHuy);

        AcceptButton = _btnLuu;
        CancelButton = _btnHuy;
    }

    private void DatTruong(string nhan, Control control, int y)
    {
        Controls.Add(new Label
        {
            Text = nhan,
            AutoSize = true,
            ForeColor = Theme.TextMedium,
            Font = Theme.FontSub,
            Location = new Point(24, y)
        });

        control.Location = new Point(24, y + 20);
        Controls.Add(control);
    }

    private void NapDuLieu()
    {
        _cboLop.Items.Clear();
        foreach (var c in _classes.OrderBy(c => c.MaLop))
        {
            _cboLop.Items.Add(new LopItem(c.MaLopHoc, $"{c.MaLop} — {c.TenLop}"));
        }
        if (_cboLop.Items.Count > 0) _cboLop.SelectedIndex = 0;
        _cboLop.SelectedIndexChanged += async (_, _) =>
        {
            CapNhatThongTinLich();
            await ApDungGoiYAsync();
        };

        _cboPhong.Items.Clear();
        foreach (var r in _rooms.OrderBy(r => r.TenPhong))
        {
            _cboPhong.Items.Add(new PhongItem(r.MaPhongHoc, $"{r.TenPhong} (sức chứa {r.SucChua})"));
        }
        if (_cboPhong.Items.Count > 0) _cboPhong.SelectedIndex = 0;

        _cboGiaoVien.Items.Clear();
        _cboGiaoVien.Items.Add("— Không chỉ định —");
        // Giáo viên thực tế của ca phải là hồ sơ "Giáo viên" — không cho chọn trợ giảng.
        foreach (var gv in _teachers
                     .Where(t => TeacherTypes.IsTeacherType(t.LoaiGiaoVien))
                     .OrderBy(t => t.MaGiaoVien))
        {
            _cboGiaoVien.Items.Add(new GiaoVienItem(gv.MaGiaoVien,
                $"{gv.MaGiaoVien} — {gv.HoTen}"));
        }
        _cboGiaoVien.SelectedIndex = 0;

        _cboTroGiang.Items.Clear();
        _cboTroGiang.Items.Add("— Không chỉ định —");
        foreach (var gv in _teachers.Where(t => t.LoaiGiaoVien == TeacherTypes.TroGiang).OrderBy(t => t.MaGiaoVien))
        {
            _cboTroGiang.Items.Add(new GiaoVienItem(gv.MaGiaoVien, $"{gv.MaGiaoVien} — {gv.HoTen}"));
        }
        _cboTroGiang.SelectedIndex = 0;

        CapNhatThongTinLich();
    }

    /// <summary>
    /// Hiển thị lịch định kỳ của LỚP đang chọn (có thể 2 dòng: Thứ 2 &amp; Thứ 4).
    /// Chỉ để xem — không phải ô chọn, vì lịch thuộc về lớp chứ không thuộc từng ca.
    /// </summary>
    private void CapNhatThongTinLich()
    {
        if (_cboLop.SelectedItem is not LopItem lop)
        {
            _txtLich.Text = "—";
            return;
        }

        var lich = _schedules
            .Where(s => s.MaLopHoc == lop.MaLopHoc)
            .OrderBy(s => s.ThuTrongTuan)
            .ToList();

        _txtLich.Text = lich.Count == 0
            ? "— Lớp chưa có lịch định kỳ (sẽ tự tạo khi lưu ca học đầu tiên) —"
            : string.Join("   |   ", lich.Select(l =>
                $"{ThuText(l.ThuTrongTuan)} {l.GioBatDau:HH\\:mm}–{l.GioKetThuc:HH\\:mm} ({l.TenPhong})"));

        // Xem đầy đủ khi chuỗi dài hơn bề rộng ô.
        _tipLich.SetToolTip(_txtLich, _txtLich.Text);
    }

    private static string ThuText(int thu) => thu switch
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
    /// Xin backend gợi ý cho ca kế tiếp của lớp (backend tự chọn lịch theo buổi lẻ/chẵn) rồi:
    /// <list type="bullet">
    ///   <item>Tự điền buổi / ngày / giờ / phòng / giáo viên / trợ giảng / loại buổi.</item>
    ///   <item>KHOÁ các ô đó — người dùng không phải (và không được) nhập lại.</item>
    /// </list>
    /// Ca phát sinh (dạy bù, đổi phòng) thì sửa được ở màn Cập nhật ca học.
    /// </summary>
    private async Task ApDungGoiYAsync()
    {
        _goiY = null;

        // Đang SỬA ca: luôn mở khoá để xử lý thay đổi giáo viên / phòng / giờ.
        if (_existing is not null)
        {
            KhoaTheoGoiY(false);
            return;
        }

        if (_cboLop.SelectedItem is not LopItem lop)
        {
            _lblBuoi.Text = string.Empty;
            KhoaTheoGoiY(false);
            return;
        }

        UseWaitCursor = true;

        // KHÔNG gửi maLichHoc: backend tự chọn lịch theo buổi lẻ / buổi chẵn.
        var result = await AppSession.Api.GetAsync<SessionSuggestionDto>(
            $"admin/sessions/suggest?maLopHoc={lop.MaLopHoc}");

        // API bản cũ bắt buộc phải có maLichHoc → thử lại với lịch đầu tiên của lớp.
        if (!result.Success)
        {
            var lichDau = _schedules
                .Where(s => s.MaLopHoc == lop.MaLopHoc)
                .OrderBy(s => s.ThuTrongTuan)
                .FirstOrDefault();

            if (lichDau is not null)
            {
                result = await AppSession.Api.GetAsync<SessionSuggestionDto>(
                    $"admin/sessions/suggest?maLopHoc={lop.MaLopHoc}&maLichHoc={lichDau.MaLichHoc}");
            }
        }

        UseWaitCursor = false;

        if (!result.Success || result.Data is null)
        {
            // KHÔNG im lặng: trước đây lỗi bị bỏ qua nên form hiện "— Không chỉ định —"
            // + ngày hôm nay, người dùng tưởng hệ thống sai.
            _lblThongBao.Text = string.IsNullOrWhiteSpace(result.ErrorMessage)
                ? "Không lấy được gợi ý ca học. Kiểm tra API đã chạy bản mới chưa."
                : result.ErrorMessage;

            KhoaTheoGoiY(false);
            return;
        }

        var g = result.Data;
        _goiY = g;

        _lblBuoi.Text = g.SoBuoi is { } soBuoi ? $"Buổi {soBuoi}" : string.Empty;

        ChonPhong(g.MaPhongHoc);

        // TỰ CHỌN SẴN nhân sự theo phân công của lớp:
        // buổi LẺ → giáo viên NƯỚC NGOÀI, buổi CHẴN → giáo viên CHÍNH (Việt).
        // Ô vẫn là dropdown để có thể đổi khi dạy thay.
        ChonNhanSu(_cboGiaoVien, g.MaGiaoVienThucTe, g.TenGiaoVienThucTe);
        ChonNhanSu(_cboTroGiang, g.MaTroGiangThucTe, g.TenTroGiangThucTe);

        _dtpNgayHoc.Value = g.NgayHoc.ToDateTime(TimeOnly.MinValue);
        _dtpBatDau.Value = DateTime.Today.Add(g.GioBatDau.ToTimeSpan());
        CapNhatGioKetThuc();

        var viTriLoai = _cboLoaiBuoi.Items.IndexOf(g.LoaiBuoi);
        _cboLoaiBuoi.SelectedIndex = viTriLoai >= 0 ? viTriLoai : 0;

        _lblThongBao.Text = g.CanhBao ?? string.Empty;

        // Lớp CHƯA có lịch định kỳ (MaLichHoc = null) → KHÔNG khoá: người dùng tự chọn
        // phòng/ngày/giờ cho ca đầu tiên; lưu xong hệ thống tự tạo lịch định kỳ.
        KhoaTheoGoiY(g.MaLichHoc is not null);
    }

    /// <summary>
    /// MỖI BUỔI CỐ ĐỊNH 2 GIỜ: giờ kết thúc luôn = giờ bắt đầu + 2 giờ.
    /// (Backend cũng ép như vậy nên hai bên không bao giờ lệch nhau.)
    /// </summary>
    private void CapNhatGioKetThuc()
    {
        var gioKetThuc = _dtpBatDau.Value.AddHours(2);

        if (_dtpKetThuc.Value != gioKetThuc)
        {
            _dtpKetThuc.Value = gioKetThuc;
        }
    }

    /// <summary>Bật/tắt khoá các ô suy ra từ lịch (phòng, ngày, giờ, loại buổi).</summary>
    private void KhoaTheoGoiY(bool khoa)
    {
        _cboPhong.Enabled = !khoa;
        _dtpNgayHoc.Enabled = !khoa;
        _dtpBatDau.Enabled = !khoa;
        // Giờ kết thúc LUÔN = giờ bắt đầu + 2h → không bao giờ cho sửa.
        _dtpKetThuc.Enabled = false;
        _cboLoaiBuoi.Enabled = !khoa;

        // Giáo viên / trợ giảng LUÔN cho chọn: gợi ý chỉ là GIÁ TRỊ MẶC ĐỊNH theo
        // phân công (buổi lẻ = GV nước ngoài, buổi chẵn = GV chính).
        // Dạy thay / đổi người thì chọn lại trong dropdown.
        _cboGiaoVien.Enabled = true;
        _cboTroGiang.Enabled = true;

        // "Lý do thay đổi" LUÔN cho nhập — dùng để giải trình khi ca lệch kế hoạch.
    }

    private void ChonPhong(int maPhongHoc)
    {
        for (var i = 0; i < _cboPhong.Items.Count; i++)
        {
            if (_cboPhong.Items[i] is PhongItem it && it.MaPhongHoc == maPhongHoc)
            {
                _cboPhong.SelectedIndex = i;
                return;
            }
        }
    }

    private void NapCaHocDangSua()
    {
        if (_existing is null) return;

        for (var i = 0; i < _cboLop.Items.Count; i++)
        {
            if (_cboLop.Items[i] is LopItem it && it.MaLopHoc == _existing.MaLopHoc)
            {
                _cboLop.SelectedIndex = i;
                break;
            }
        }
        _cboLop.Enabled = false;

        // Lịch đang gắn với ca (nếu có) — ca phát sinh thì không có.
        var lichCuaCa = _existing.MaLichHoc is { } maLich
            ? _schedules.FirstOrDefault(x => x.MaLichHoc == maLich)
            : null;

        _txtLich.Text = lichCuaCa is null
            ? "— Ca phát sinh ngoài lịch định kỳ —"
            : $"{ThuText(lichCuaCa.ThuTrongTuan)} {lichCuaCa.GioBatDau:HH\\:mm}–{lichCuaCa.GioKetThuc:HH\\:mm} ({lichCuaCa.TenPhong})";

        for (var i = 0; i < _cboPhong.Items.Count; i++)
        {
            if (_cboPhong.Items[i] is PhongItem it && it.MaPhongHoc == _existing.MaPhongHoc)
            {
                _cboPhong.SelectedIndex = i;
                break;
            }
        }

        ChonNhanSu(_cboGiaoVien, null, _existing.TenGiaoVienThucTe);
        ChonNhanSu(_cboTroGiang, null, _existing.TenTroGiangThucTe);

        _dtpNgayHoc.Value = _existing.NgayHoc.ToDateTime(TimeOnly.MinValue);
        _dtpBatDau.Value = DateTime.Today.Add(_existing.GioBatDau.ToTimeSpan());
        CapNhatGioKetThuc();

        var viTriLoai = _cboLoaiBuoi.Items.IndexOf(_existing.LoaiBuoi);
        _cboLoaiBuoi.SelectedIndex = viTriLoai >= 0 ? viTriLoai : 0;

        _lblBuoi.Text = _existing.SoBuoi is { } soBuoi ? $"Buổi {soBuoi}" : string.Empty;
    }

    private static void ChonNhanSu(ComboBox cbo, string? maNhanSu, string? tenNhanSu)
    {
        // Ưu tiên MÃ (chính xác, không phụ thuộc tên trùng).
        if (!string.IsNullOrWhiteSpace(maNhanSu))
        {
            var ma = maNhanSu.Trim();

            for (var i = 0; i < cbo.Items.Count; i++)
            {
                if (cbo.Items[i] is GiaoVienItem it
                    && string.Equals(it.MaGiaoVien, ma, StringComparison.OrdinalIgnoreCase))
                {
                    cbo.SelectedIndex = i;
                    return;
                }
            }
        }

        if (string.IsNullOrWhiteSpace(tenNhanSu))
        {
            return;
        }

        var ten = tenNhanSu.Trim();

        for (var i = 0; i < cbo.Items.Count; i++)
        {
            if (cbo.Items[i] is GiaoVienItem it
                && it.MoTa.Contains(ten, StringComparison.OrdinalIgnoreCase))
            {
                cbo.SelectedIndex = i;
                return;
            }
        }
    }

    private async Task LuuAsync()
    {
        _lblThongBao.Text = string.Empty;

        if (_cboLop.SelectedItem is not LopItem lop)
        {
            _lblThongBao.Text = "Vui lòng chọn lớp học.";
            return;
        }

        if (_cboPhong.SelectedItem is not PhongItem phong)
        {
            _lblThongBao.Text = "Vui lòng chọn phòng học.";
            return;
        }

        var gioBatDau = TimeOnly.FromDateTime(_dtpBatDau.Value);

        // Ca học dài đúng 2 GIỜ → giờ kết thúc suy ra, không lấy từ ô nhập.
        var gioKetThuc = gioBatDau.AddHours(2);

        if (gioBatDau >= new TimeOnly(22, 0))
        {
            _lblThongBao.Text = "Ca học kéo dài 2 giờ nên giờ bắt đầu phải trước 22:00.";
            return;
        }

        var ngayHoc = DateOnly.FromDateTime(_dtpNgayHoc.Value);
        var maGiaoVien = (_cboGiaoVien.SelectedItem as GiaoVienItem)?.MaGiaoVien;
        var maTroGiang = (_cboTroGiang.SelectedItem as GiaoVienItem)?.MaGiaoVien;

        var lyDo = string.IsNullOrWhiteSpace(_txtLyDo.Text) ? null : _txtLyDo.Text.Trim();
        var loaiBuoi = _cboLoaiBuoi.SelectedItem?.ToString() ?? "Buổi học";

        _btnLuu.Enabled = false;
        UseWaitCursor = true;

        ApiResult<SessionListItemDto> result;

        if (_existing is null)
        {
            var maLichHoc = _goiY?.MaLichHoc;

            result = await AppSession.Api.PostAsync<SessionListItemDto>("admin/sessions", new
            {
                maLopHoc = lop.MaLopHoc,
                maLichHoc,
                maPhongHoc = phong.MaPhongHoc,
                maGiaoVienThucTe = maGiaoVien,
                maTroGiangThucTe = maTroGiang,
                ngayHoc = ngayHoc.ToString("yyyy-MM-dd"),
                gioBatDau = gioBatDau.ToString("HH:mm:ss"),
                gioKetThuc = gioKetThuc.ToString("HH:mm:ss"),
                loaiBuoi,
                // Nội dung bài học KHÔNG nhập tay ở đây nữa — backend tự lấy từ
                // Chương trình → Nội dung 20 buổi theo MaNoiDung.
                // Ca tạo từ lịch: gửi kèm tham chiếu syllabus + số buổi do backend gợi ý.
                maNoiDung = _goiY?.MaNoiDung,
                soBuoi = _goiY?.SoBuoi,
                lyDoThayDoi = lyDo
            });
        }
        else
        {
            result = await AppSession.Api.PatchAsync<SessionListItemDto>($"admin/sessions/{_existing.MaCaHoc}", new
            {
                maPhongHoc = phong.MaPhongHoc,
                maGiaoVienThucTe = maGiaoVien,
                maTroGiangThucTe = maTroGiang,
                ngayHoc = ngayHoc.ToString("yyyy-MM-dd"),
                gioBatDau = gioBatDau.ToString("HH:mm:ss"),
                gioKetThuc = gioKetThuc.ToString("HH:mm:ss"),
                loaiBuoi,
                lyDoThayDoi = lyDo
            });
        }

        UseWaitCursor = false;
        _btnLuu.Enabled = true;

        if (!result.Success)
        {
            _lblThongBao.Text = string.IsNullOrWhiteSpace(result.ErrorMessage)
                ? "Không lưu được ca học."
                : result.ErrorMessage;
            return;
        }

        DataChanged = true;
        DialogResult = DialogResult.OK;
        Close();
    }

    private sealed record LopItem(int MaLopHoc, string MoTa)
    {
        public override string ToString() => MoTa;
    }

    private sealed record PhongItem(int MaPhongHoc, string MoTa)
    {
        public override string ToString() => MoTa;
    }

    private sealed record GiaoVienItem(string MaGiaoVien, string MoTa)
    {
        public override string ToString() => MoTa;
    }
}
