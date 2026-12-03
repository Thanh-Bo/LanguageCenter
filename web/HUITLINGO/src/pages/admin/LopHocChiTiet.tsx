// Chi tiết lớp học cho Admin: Tiến độ · Lịch & ca học · Phân công · Học viên · Điểm số · Điểm danh.
import { useCallback, useEffect, useMemo, useState } from 'react'
import { Icon } from '../../components/BieuTuong'
import { TienDoBuoiHoc } from '../../components/TienDoBuoiHoc'
import {
  DangTai,
  HopThoai,
  LOP_NUT_CHINH,
  LOP_NUT_PHU,
  LoiTrang,
  Nhan,
  TrongRong,
} from '../../components/ui'
import { dungToast } from '../../components/ui/toast'
import { caHocApi, baoCaoApi, giaoVienAdminApi, giaoVienApi, lopHocApi } from '../../lib/api/endpoints'
import type {
  AcademicReport,
  AssignmentItem,
  AttendanceSheet,
  ClassProgress,
  EnrollmentItem,
  GradeItem,
  ScheduleListItem,
  SessionListItem,
  TeacherOption,
} from '../../lib/api/types'
import { LOAI_BUOI, TRANG_THAI_CA_HOC, tenThu } from '../../lib/constants'
import { dinhDangKhoangGio, dinhDangNgay } from '../../lib/format'
import { thongDiepLoi } from '../../lib/useApi'

type Tab = 'tienDo' | 'caHoc' | 'phanCong' | 'hocVien' | 'diemSo' | 'diemDanh'

const NHAN_TAB: Array<{ khoa: Tab; nhan: string }> = [
  { khoa: 'tienDo', nhan: 'Tiến độ buổi học' },
  { khoa: 'caHoc', nhan: 'Lịch & ca học' },
  { khoa: 'phanCong', nhan: 'Phân công' },
  { khoa: 'hocVien', nhan: 'Học viên' },
  { khoa: 'diemSo', nhan: 'Điểm số' },
  { khoa: 'diemDanh', nhan: 'Điểm danh' },
]

/** 4 trạng thái điểm danh — khớp CHECK constraint CK_DiemDanh_TrangThai. */
const TRANG_THAI_DD = ['Có mặt', 'Đi trễ', 'Vắng có phép', 'Vắng'] as const

/** Số buổi tối đa đã diễn ra mà lớp còn nhận học viên (khớp EnrollmentRules backend). */
const SO_BUOI_TOI_DA_NHAN_HV = 4

function tuoiTuNgaySinh(ngaySinh?: string | null): number | null {
  if (!ngaySinh) return null
  const sinh = new Date(ngaySinh)
  if (Number.isNaN(sinh.getTime())) return null
  const homNay = new Date()
  let tuoi = homNay.getFullYear() - sinh.getFullYear()
  const chuaToiSinhNhat =
    homNay.getMonth() < sinh.getMonth() ||
    (homNay.getMonth() === sinh.getMonth() && homNay.getDate() < sinh.getDate())
  if (chuaToiSinhNhat) tuoi -= 1
  return tuoi
}

export function LopHocChiTiet({
  maLopHoc,
  tenLop,
  mo,
  onDong,
}: {
  maLopHoc: number
  tenLop: string
  mo: boolean
  onDong: () => void
}) {
  const { hien } = dungToast()

  const [tab, setTab] = useState<Tab>('tienDo')
  const [dangTai, setDangTai] = useState(false)
  const [dangBan, setDangBan] = useState(false)
  const [loi, setLoi] = useState<string | null>(null)

  const [tienDo, setTienDo] = useState<ClassProgress | null>(null)
  const [caHocs, setCaHocs] = useState<SessionListItem[]>([])
  const [phanCongs, setPhanCongs] = useState<AssignmentItem[]>([])
  const [dangKys, setDangKys] = useState<EnrollmentItem[]>([])
  const [lichHocs, setLichHocs] = useState<ScheduleListItem[]>([])
  const [giaoViens, setGiaoViens] = useState<TeacherOption[]>([])
  const [khongXemDuocDangKy, setKhongXemDuocDangKy] = useState(false)

  // ===== TAB ĐIỂM SỐ =====
  const [diemLop, setDiemLop] = useState<AcademicReport | null>(null)
  const [diemDaNhap, setDiemDaNhap] = useState<GradeItem[]>([])
  const [dangTaiDiem, setDangTaiDiem] = useState(false)
  /** Quản trị viên bật để nhập điểm TRƯỚC ngày thi (gửi boQuaNgayThi = true). */
  const [boQuaNgayThi, setBoQuaNgayThi] = useState(false)
  /** Giáo viên ghi nhận điểm — bắt buộc với Quản trị viên (DiemSo.MaGiaoVien NOT NULL). */
  const [gvGhiNhan, setGvGhiNhan] = useState('')
  const [oDangSua, setODangSua] = useState<{ maDangKy: number; maLoaiDiem: number } | null>(null)
  const [giaTriNhap, setGiaTriNhap] = useState('')
  const [dangLuuDiem, setDangLuuDiem] = useState(false)
  /**
   * Các ô đã nhập nhưng CHƯA lưu — key = "maDangKy:maLoaiDiem".
   * Chỉ ghi vào DB khi bấm nút "Lưu thay đổi".
   */
  const [nhapTam, setNhapTam] = useState<Record<string, string>>({})

  // ===== TAB ĐIỂM DANH =====
  const [phieu, setPhieu] = useState<AttendanceSheet | null>(null)
  const [dangTaiPhieu, setDangTaiPhieu] = useState(false)
  const [suaPhieu, setSuaPhieu] = useState<Record<string, { trangThai: string; ghiChu: string }>>({})
  const [dangLuuPhieu, setDangLuuPhieu] = useState(false)

  /**
   * Danh sách GV cho dropdown chọn người dạy của ca.
   * PHẢI gồm CẢ "Giáo viên" và "Giáo viên nước ngoài" — chỉ loại "Trợ giảng".
   * (Trước đây lọc cứng loaiGiaoVien = 'Giáo viên' nên buổi lẻ do GV nước ngoài
   *  phụ trách bị hiện "— Chưa gán —".)
   */
  const taiGiaoVien = async (): Promise<TeacherOption[]> => {
    try {
      const kq = await giaoVienAdminApi.danhSach({ pageSize: 500 })
      return kq.items.filter((t) => t.loaiGiaoVien !== 'Trợ giảng')
    } catch {
      return []
    }
  }

  /** Danh sách đăng ký chỉ Quản trị viên / Tư vấn xem được. */
  const taiDangKy = async (maLop: number): Promise<EnrollmentItem[]> => {
    try {
      const kq = await lopHocApi.dangKy(maLop)
      setKhongXemDuocDangKy(false)
      return kq.items
    } catch {
      setKhongXemDuocDangKy(true)
      return []
    }
  }

  const tai = useCallback(async () => {
    setDangTai(true)
    setLoi(null)

    try {
      const [td, ch, pc, dk, lh, gv] = await Promise.all([
        lopHocApi.tienDo(maLopHoc),
        caHocApi.danhSach({ maLopHoc, page: 1, pageSize: 200 }),
        lopHocApi.phanCong(maLopHoc),
        taiDangKy(maLopHoc),
        lopHocApi.lichHoc(maLopHoc),
        taiGiaoVien(),
      ])

      setTienDo(td)
      setCaHocs([...ch.items].sort((a, b) => `${a.ngayHoc}${a.gioBatDau}`.localeCompare(`${b.ngayHoc}${b.gioBatDau}`)))
      setPhanCongs(pc.items)
      setDangKys(dk)
      setLichHocs(lh.items)
      setGiaoViens(gv)
    } catch (error) {
      setLoi(thongDiepLoi(error))
    } finally {
      setDangTai(false)
    }
  }, [maLopHoc])

  useEffect(() => {
    if (!mo) return
    setTab('tienDo')
    void tai()
  }, [mo, tai])

  // ==========================================================================
  // TAB ĐIỂM SỐ — Quản trị viên xem / nhập điểm (được phép nhập trước ngày thi)
  // ==========================================================================

  const taiDiem = useCallback(async () => {
    setDangTaiDiem(true)

    try {
      const [bao, daNhap] = await Promise.all([
        baoCaoApi.hocTap(maLopHoc),
        giaoVienApi.diemCuaLop(maLopHoc),
      ])

      setDiemLop(bao)
      setDiemDaNhap(daNhap.items)
    } catch (error) {
      hien(thongDiepLoi(error), 'loi')
    } finally {
      setDangTaiDiem(false)
    }
  }, [hien, maLopHoc])

  /** Chỉ tải khi mở tab lần đầu — tránh gọi API thừa. */
  useEffect(() => {
    if (!mo || tab !== 'diemSo' || diemLop !== null) return
    void taiDiem()
  }, [mo, tab, diemLop, taiDiem])

  /** Mặc định "ghi nhận bởi" = giáo viên đang được phân công lớp. */
  useEffect(() => {
    if (gvGhiNhan) return

    const gv = phanCongs.find((p) => p.maGiaoVien)?.maGiaoVien
    if (gv) setGvGhiNhan(gv)
  }, [phanCongs, gvGhiNhan])

  const khoaO = (maDangKy: number, maLoaiDiem: number) => `${maDangKy}:${maLoaiDiem}`

  /** Số ô đang nhập nhưng chưa lưu. */
  const soOChuaLuu = Object.keys(nhapTam).length

  /** Chốt ô đang gõ vào bộ đệm (KHÔNG gọi API). */
  const chotO = () => {
    if (!oDangSua || !diemLop) {
      setODangSua(null)
      setGiaTriNhap('')
      return
    }

    const { maDangKy, maLoaiDiem } = oDangSua
    const dauDiem = diemLop.thanhPhan.find((t) => t.maLoaiDiem === maLoaiDiem)
    const k = khoaO(maDangKy, maLoaiDiem)
    const chuoi = giaTriNhap.trim().replace(',', '.')

    if (chuoi !== '') {
      const so = Number(chuoi)

      if (Number.isNaN(so) || so < 0 || so > (dauDiem?.diemToiDa ?? 10)) {
        hien(`Điểm phải trong khoảng 0 – ${dauDiem?.diemToiDa ?? 10}.`, 'loi')
        return
      }
    }

    setNhapTam((cu) => {
      const moi = { ...cu }

      if (chuoi === '') {
        delete moi[k]
      } else {
        moi[k] = chuoi
      }

      return moi
    })

    setODangSua(null)
    setGiaTriNhap('')
  }

  /** Ghi TOÀN BỘ ô đang chờ vào DB (đã có bản ghi → PATCH, chưa có → POST). */
  const luuTatCaDiem = async () => {
    // Gộp cả ô đang gõ dở (nếu có) để không mất dữ liệu khi bấm Lưu đúng lúc còn focus.
    const ds: Record<string, string> = { ...nhapTam }

    if (oDangSua) {
      const chuoiDangGo = giaTriNhap.trim().replace(',', '.')
      const k = khoaO(oDangSua.maDangKy, oDangSua.maLoaiDiem)

      if (chuoiDangGo === '') {
        delete ds[k]
      } else {
        ds[k] = chuoiDangGo
      }
    }

    const danhSach = Object.entries(ds)

    if (!diemLop || danhSach.length === 0) {
      hien('Chưa có thay đổi nào để lưu.', 'thongTin')
      return
    }

    if (!gvGhiNhan) {
      hien('Chọn giáo viên ghi nhận điểm trước khi lưu.', 'loi')
      return
    }

    setDangLuuDiem(true)

    let soLuuDuoc = 0
    const loiDauTien: string[] = []

    for (const [k, chuoi] of danhSach) {
      const [maDangKyChuoi, maLoaiDiemChuoi] = k.split(':')
      const maDangKy = Number(maDangKyChuoi)
      const maLoaiDiem = Number(maLoaiDiemChuoi)
      const so = Number(chuoi)

      const daCo =
        diemDaNhap.find(
          (d) => d.maDangKy === maDangKy && d.maLoaiDiem === maLoaiDiem && d.lanKiemTra === 1,
        ) ?? diemDaNhap.find((d) => d.maDangKy === maDangKy && d.maLoaiDiem === maLoaiDiem)

      try {
        if (daCo) {
          await giaoVienApi.suaDiem(daCo.maDiemSo, { diem: so, boQuaNgayThi })
        } else {
          await giaoVienApi.taoDiem({
            maDangKy,
            maLoaiDiem,
            diem: so,
            maGiaoVien: gvGhiNhan,
            boQuaNgayThi,
          })
        }

        soLuuDuoc += 1
      } catch (error) {
        if (loiDauTien.length === 0) loiDauTien.push(thongDiepLoi(error))
      }
    }

    setDangLuuDiem(false)

    // Tất cả lưu được → xoá bộ đệm; có ô lỗi → giữ nguyên để sửa lại.
    if (soLuuDuoc === danhSach.length) {
      setNhapTam({})
      setODangSua(null)
      setGiaTriNhap('')
      hien(
        boQuaNgayThi
          ? `Đã lưu ${soLuuDuoc} ô điểm (nhập sớm — bỏ qua ngày thi).`
          : `Đã lưu ${soLuuDuoc} ô điểm.`,
        'thanhCong',
      )
    } else {
      hien(
        `Đã lưu ${soLuuDuoc}/${danhSach.length} ô điểm. ${loiDauTien[0] ?? ''}`,
        'loi',
      )
    }

    await taiDiem()
  }

  // ==========================================================================
  // TAB ĐIỂM DANH — xem / sửa phiếu điểm danh từng buổi
  // ==========================================================================

  const moPhieu = async (ca: SessionListItem) => {
    setDangTaiPhieu(true)

    try {
      const s = await giaoVienApi.bangDiemDanh(ca.maCaHoc)
      setPhieu(s)

      const tam: Record<string, { trangThai: string; ghiChu: string }> = {}
      for (const hv of s.hocViens) {
        tam[hv.maHocVien] = {
          trangThai: hv.trangThaiDiemDanh ?? 'Có mặt',
          ghiChu: hv.ghiChu ?? '',
        }
      }
      setSuaPhieu(tam)
    } catch (error) {
      hien(thongDiepLoi(error), 'loi')
    } finally {
      setDangTaiPhieu(false)
    }
  }

  const luuPhieu = async () => {
    if (!phieu) return

    const items = Object.entries(suaPhieu).map(([maHocVien, v]) => ({
      maHocVien,
      trangThaiDiemDanh: v.trangThai,
      ghiChu: v.ghiChu.trim() === '' ? null : v.ghiChu.trim(),
    }))

    if (items.length === 0) {
      hien('Lớp chưa có học viên để điểm danh.', 'loi')
      return
    }

    setDangLuuPhieu(true)

    try {
      const s = await giaoVienApi.luuDiemDanh(phieu.maCaHoc, items)
      setPhieu(s)
      hien('Đã lưu điểm danh.', 'thanhCong')
      void tai()
    } catch (error) {
      hien(thongDiepLoi(error), 'loi')
    } finally {
      setDangLuuPhieu(false)
    }
  }

  const lichDangDung = useMemo(
    () => lichHocs.find((l) => l.trangThai === 'Hoạt động') ?? lichHocs[0] ?? null,
    [lichHocs],
  )

  const quaSoBuoiNhanHocVien = (tienDo?.soBuoiDaHoc ?? 0) > SO_BUOI_TOI_DA_NHAN_HV

  const sinhBuoi = useCallback(async () => {
    if (!lichDangDung) {
      hien('Lớp chưa có lịch định kỳ. Hãy tạo lịch học (2 thứ/tuần) trước.', 'loi')
      return
    }

    setDangBan(true)

    try {
      await caHocApi.sinhBuoi(lichDangDung.maLichHoc)
      hien('Đã sinh buổi học cho lớp.', 'thanhCong')
      await tai()
    } catch (error) {
      hien(thongDiepLoi(error), 'loi')
    } finally {
      setDangBan(false)
    }
  }, [hien, lichDangDung, tai])

  const dongBoGiaoVien = useCallback(async () => {
    setDangBan(true)

    try {
      const kq = await caHocApi.dongBoGiaoVien(maLopHoc)
      hien(
        `Đã đồng bộ ${kq.soCaCapNhat}/${kq.tongSoCa} ca (${kq.soCaKhongDoi} ca đã đúng, ${kq.soCaBoQua} ca bỏ qua).`,
        'thanhCong',
      )
      await tai()
    } catch (error) {
      hien(thongDiepLoi(error), 'loi')
    } finally {
      setDangBan(false)
    }
  }, [hien, maLopHoc, tai])

  const doiLoaiBuoi = useCallback(
    async (ca: SessionListItem, loaiBuoi: string) => {
      setDangBan(true)

      try {
        await caHocApi.capNhat(ca.maCaHoc, { loaiBuoi })
        hien(`Đã đổi ${ca.noiDungBaiHoc ?? `buổi ${ca.soBuoi}`} sang "${loaiBuoi}".`, 'thanhCong')
        await tai()
      } catch (error) {
        hien(thongDiepLoi(error), 'loi')
      } finally {
        setDangBan(false)
      }
    },
    [hien, tai],
  )

  const doiTrangThai = useCallback(
    async (ca: SessionListItem, trangThai: string) => {
      setDangBan(true)

      try {
        await caHocApi.doiTrangThai(ca.maCaHoc, trangThai)
        hien('Đã cập nhật trạng thái ca học.', 'thanhCong')
        await tai()
      } catch (error) {
        hien(thongDiepLoi(error), 'loi')
      } finally {
        setDangBan(false)
      }
    },
    [hien, tai],
  )

  const doiGiaoVien = useCallback(
    async (ca: SessionListItem, maGiaoVien: string) => {
      // Backend không nhận chuỗi rỗng (MinLength=1) → chỉ đổi khi đã chọn người.
      if (!maGiaoVien) {
        hien('Hãy chọn một giáo viên cụ thể.', 'loi')
        return
      }

      setDangBan(true)

      try {
        await caHocApi.capNhat(ca.maCaHoc, { maGiaoVienThucTe: maGiaoVien })
        hien('Đã đổi giáo viên cho ca học.', 'thanhCong')
        await tai()
      } catch (error) {
        hien(thongDiepLoi(error), 'loi')
      } finally {
        setDangBan(false)
      }
    },
    [hien, tai],
  )

  return (
    <HopThoai
      mo={mo}
      tieuDe={`Lớp ${tenLop} — chi tiết`}
      onDong={onDong}
      rong="max-w-5xl"
      footer={
        <>
          <button type="button" className={LOP_NUT_PHU} onClick={onDong}>
            Đóng
          </button>
          <button
            type="button"
            className={LOP_NUT_CHINH}
            onClick={() => void tai()}
            disabled={dangTai || dangBan}
          >
            <Icon name="calendarCheck" className="size-4" /> Tải lại
          </button>
        </>
      }
    >
      <div className="mb-4 flex flex-wrap gap-1 rounded-xl bg-slate-100 p-1">
        {NHAN_TAB.map((t) => (
          <button
            key={t.khoa}
            type="button"
            onClick={() => setTab(t.khoa)}
            className={`flex-1 rounded-lg px-3 py-2 text-sm font-semibold transition ${
              tab === t.khoa ? 'bg-white text-blue-700 shadow-sm' : 'text-slate-500 hover:text-slate-700'
            }`}
          >
            {t.nhan}
          </button>
        ))}
      </div>

      {loi ? (
        <LoiTrang message={loi} onThuLai={() => void tai()} />
      ) : dangTai ? (
        <DangTai nhan="Đang tải chi tiết lớp…" />
      ) : tab === 'tienDo' ? (
        tienDo ? (
          <div className="space-y-4">
            <TienDoBuoiHoc progress={tienDo} onChonBuoi={() => setTab('caHoc')} />
          </div>
        ) : (
          <TrongRong>Không có dữ liệu tiến độ.</TrongRong>
        )
      ) : tab === 'caHoc' ? (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center gap-2">
            <button
              type="button"
              className={LOP_NUT_PHU}
              onClick={() => void sinhBuoi()}
              disabled={dangBan}
            >
              <Icon name="calendarCheck" className="size-4" /> Sinh 20 buổi
            </button>
            <button
              type="button"
              className={LOP_NUT_PHU}
              onClick={() => void dongBoGiaoVien()}
              disabled={dangBan}
            >
              <Icon name="users" className="size-4" /> Đồng bộ giáo viên
            </button>
            <span className="text-xs text-slate-500">
              {lichDangDung
                ? `Lịch: ${tenThu(lichDangDung.thuTrongTuan)} ${dinhDangKhoangGio(lichDangDung.gioBatDau, lichDangDung.gioKetThuc)}`
                : 'Lớp chưa khai lịch định kỳ'}
            </span>
          </div>

          {caHocs.length === 0 ? (
            <TrongRong>Chưa có ca học. Bấm "Sinh 20 buổi" để tạo từ lịch định kỳ.</TrongRong>
          ) : (
            <div className="overflow-x-auto rounded-xl border border-slate-200">
              <table className="w-full min-w-max text-sm">
                <thead className="bg-slate-50 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                  <tr>
                    <th className="px-3 py-2">Buổi</th>
                    <th className="px-3 py-2">Ngày</th>
                    <th className="px-3 py-2">Giờ</th>
                    <th className="px-3 py-2">Giáo viên</th>
                    <th className="px-3 py-2">Trợ giảng</th>
                    <th className="px-3 py-2">Loại buổi</th>
                    <th className="px-3 py-2">Trạng thái</th>
                    <th className="px-3 py-2 text-right">Điểm danh</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {caHocs.map((ca) => (
                    <tr
                      key={ca.maCaHoc}
                      className={
                        ca.loaiBuoi === 'Buổi thi'
                          ? 'bg-violet-50/50'
                          : ca.loaiBuoi === 'Kiểm tra'
                            ? 'bg-amber-50/50'
                            : ''
                      }
                    >
                      <td className="px-3 py-2 font-semibold text-slate-700">
                        Buổi {ca.soBuoi ?? '—'}
                      </td>
                      <td className="px-3 py-2">{dinhDangNgay(ca.ngayHoc)}</td>
                      <td className="px-3 py-2 text-xs text-slate-500">
                        {dinhDangKhoangGio(ca.gioBatDau, ca.gioKetThuc)}
                      </td>
                      <td className="px-3 py-2">
                        {giaoViens.length > 0 ? (
                          <select
                            value={ca.maGiaoVienThucTe ?? ''}
                            disabled={dangBan}
                            onChange={(e) => void doiGiaoVien(ca, e.target.value)}
                            className="h-8 max-w-52 rounded-lg border border-slate-200 bg-white px-2 text-xs font-semibold"
                          >
                            <option value="">— Chưa gán —</option>
                            {giaoViens.map((gv) => (
                              <option key={gv.maGiaoVien} value={gv.maGiaoVien}>
                                {gv.hoTen} ({gv.maGiaoVien})
                              </option>
                            ))}
                          </select>
                        ) : (
                          <span className="text-xs text-slate-600">
                            {ca.tenGiaoVienThucTe ?? '—'}
                          </span>
                        )}
                      </td>
                      <td className="px-3 py-2">{ca.tenTroGiangThucTe ?? '—'}</td>
                      <td className="px-3 py-2">
                        <select
                          value={ca.loaiBuoi}
                          disabled={dangBan}
                          onChange={(e) => void doiLoaiBuoi(ca, e.target.value)}
                          className="h-8 rounded-lg border border-slate-200 bg-white px-2 text-xs font-semibold"
                        >
                          {LOAI_BUOI.map((l) => (
                            <option key={l} value={l}>
                              {l}
                            </option>
                          ))}
                        </select>
                      </td>
                      <td className="px-3 py-2">
                        <select
                          value={ca.trangThai}
                          disabled={dangBan}
                          onChange={(e) => void doiTrangThai(ca, e.target.value)}
                          className="h-8 rounded-lg border border-slate-200 bg-white px-2 text-xs font-semibold"
                        >
                          {TRANG_THAI_CA_HOC.map((t) => (
                            <option key={t} value={t}>
                              {t}
                            </option>
                          ))}
                        </select>
                      </td>
                      <td className="px-3 py-2 text-right text-slate-600">{ca.soDiemDanh}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      ) : tab === 'phanCong' ? (
        <div className="space-y-4">
          {phanCongs.length === 0 ? (
            <TrongRong>Lớp chưa có phân công giảng dạy.</TrongRong>
          ) : (
            <div className="overflow-x-auto rounded-xl border border-slate-200">
              <table className="w-full min-w-max text-sm">
                <thead className="bg-slate-50 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                  <tr>
                    <th className="px-3 py-2">Vai trò</th>
                    <th className="px-3 py-2">Giáo viên</th>
                    <th className="px-3 py-2">Mã</th>
                    <th className="px-3 py-2">Từ ngày</th>
                    <th className="px-3 py-2">Đến ngày</th>
                    <th className="px-3 py-2">Trạng thái</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {phanCongs.map((pc) => (
                    <tr key={pc.maPhanCong}>
                      <td className="px-3 py-2">
                        <Nhan tone={pc.vaiTroPhanCong === 'Giáo viên nước ngoài' ? 'blue' : 'slate'}>
                          {pc.vaiTroPhanCong}
                        </Nhan>
                      </td>
                      <td className="px-3 py-2 font-semibold text-slate-800">
                        {pc.tenGiaoVien ?? '— chưa gắn người —'}
                      </td>
                      <td className="px-3 py-2 font-mono text-xs">{pc.maGiaoVien ?? '—'}</td>
                      <td className="px-3 py-2">{dinhDangNgay(pc.ngayBatDau)}</td>
                      <td className="px-3 py-2">{pc.ngayKetThuc ? dinhDangNgay(pc.ngayKetThuc) : '—'}</td>
                      <td className="px-3 py-2">
                        <Nhan>{pc.trangThai}</Nhan>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      ) : tab === 'diemSo' ? (
        <div className="space-y-4">
          {/* Thanh công cụ: giáo viên ghi nhận + quyền nhập sớm (Quản trị viên) */}
          <div className="flex flex-wrap items-center gap-3 rounded-xl border border-slate-200 bg-slate-50/70 px-4 py-3">
            <label className="flex items-center gap-2 text-sm text-slate-600">
              <span className="font-semibold">Ghi nhận bởi</span>
              <select
                value={gvGhiNhan}
                onChange={(e) => setGvGhiNhan(e.target.value)}
                className="rounded-lg border border-slate-300 bg-white px-2 py-1.5 text-sm"
              >
                <option value="">— Chọn giáo viên —</option>
                {giaoViens.map((gv) => (
                  <option key={gv.maGiaoVien} value={gv.maGiaoVien}>
                    {gv.maGiaoVien} — {gv.hoTen}
                  </option>
                ))}
                {gvGhiNhan && !giaoViens.some((gv) => gv.maGiaoVien === gvGhiNhan) && (
                  <option value={gvGhiNhan}>{gvGhiNhan}</option>
                )}
              </select>
            </label>

            <label className="ml-auto flex items-center gap-2 text-sm font-semibold text-amber-700">
              <input
                type="checkbox"
                checked={boQuaNgayThi}
                onChange={(e) => setBoQuaNgayThi(e.target.checked)}
                className="size-4"
              />
              Cho phép nhập trước ngày thi (nhập thử / nhập bù)
            </label>
          </div>

          {soOChuaLuu > 0 && (
            <div className="flex flex-wrap items-center gap-3 rounded-xl border border-amber-300 bg-amber-50 px-4 py-2.5">
              <span className="text-sm font-bold text-amber-800">
                {soOChuaLuu} ô điểm chưa lưu
              </span>
              <span className="text-xs text-amber-700">
                Bấm "Lưu thay đổi" để ghi vào hệ thống.
              </span>
              <div className="ml-auto flex gap-2">
                <button
                  type="button"
                  className={LOP_NUT_PHU}
                  disabled={dangLuuDiem}
                  onClick={() => setNhapTam({})}
                >
                  Hoàn tác
                </button>
                <button
                  type="button"
                  className={LOP_NUT_CHINH}
                  disabled={dangLuuDiem}
                  onClick={() => void luuTatCaDiem()}
                >
                  <Icon name="check" className="size-4" /> Lưu thay đổi
                </button>
              </div>
            </div>
          )}

          {dangTaiDiem ? (
            <DangTai nhan="Đang tải bảng điểm…" />
          ) : !diemLop ? (
            <TrongRong>Chưa tải được bảng điểm của lớp.</TrongRong>
          ) : diemLop.thanhPhan.length === 0 ? (
            <TrongRong>Khóa học chưa khai báo đầu điểm.</TrongRong>
          ) : (
            <>
              <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
                <div className="rounded-xl border border-slate-200 bg-white px-4 py-3">
                  <p className="text-[11px] font-bold uppercase tracking-wider text-slate-400">
                    Sĩ số
                  </p>
                  <p className="text-xl font-bold text-slate-900">{diemLop.soHocVien}</p>
                </div>
                <div className="rounded-xl border border-slate-200 bg-white px-4 py-3">
                  <p className="text-[11px] font-bold uppercase tracking-wider text-slate-400">
                    Đủ điều kiện
                  </p>
                  <p className="text-xl font-bold text-slate-900">
                    {diemLop.soDuDieuKien}/{diemLop.soHocVien}
                  </p>
                </div>
                <div className="rounded-xl border border-slate-200 bg-white px-4 py-3">
                  <p className="text-[11px] font-bold uppercase tracking-wider text-slate-400">
                    Đạt / Không đạt
                  </p>
                  <p className="text-xl font-bold text-slate-900">
                    {diemLop.soDat}/{diemLop.soKhongDat}
                  </p>
                  <p className="text-[11px] text-slate-400">Tổng kết ≥ 5.0 là Đạt</p>
                </div>
                <div className="rounded-xl border border-slate-200 bg-white px-4 py-3">
                  <p className="text-[11px] font-bold uppercase tracking-wider text-slate-400">
                    Điểm TB lớp
                  </p>
                  <p className="text-xl font-bold text-slate-900">
                    {diemLop.diemTongKetTrungBinh?.toFixed(2) ?? '—'}
                  </p>
                </div>
              </div>

              {diemLop.canhBaoTrongSo && (
                <p className="rounded-xl bg-amber-50 px-4 py-2 text-sm font-semibold text-amber-700">
                  Tổng trọng số hiện tại là {diemLop.tongTrongSo} (nên bằng 100).
                </p>
              )}

              <div className="overflow-x-auto rounded-xl border border-slate-200">
                <table className="w-full min-w-max text-sm">
                  <thead className="bg-slate-50 text-left text-[11px] font-bold uppercase tracking-wider text-slate-500">
                    <tr>
                      <th className="sticky left-0 z-10 bg-slate-50 px-3 py-2">Học viên</th>
                      {diemLop.thanhPhan.map((tp) => (
                        <th key={tp.maLoaiDiem} className="px-2 py-2 text-center">
                          {tp.tenLoaiDiem}
                          <span className="block font-normal normal-case text-slate-400">
                            {tp.trongSo}%
                            {tp.ngayThi ? ` · ${dinhDangNgay(tp.ngayThi)}` : ''}
                          </span>
                        </th>
                      ))}
                      <th className="px-3 py-2 text-right">Tổng kết</th>
                      <th className="px-3 py-2 text-center">Kết quả</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {diemLop.hocViens.map((hv) => (
                      <tr key={hv.maDangKy} className="hover:bg-slate-50/70">
                        <td className="sticky left-0 z-10 bg-inherit px-3 py-2">
                          <p className="font-semibold text-slate-800">{hv.hoTen}</p>
                          <p className="font-mono text-[11px] text-slate-400">{hv.maHocVien}</p>
                        </td>

                        {diemLop.thanhPhan.map((tp) => {
                          const diem = hv.thanhPhan.find(
                            (x) => x.maLoaiDiem === tp.maLoaiDiem,
                          )?.diem
                          const k = khoaO(hv.maDangKy, tp.maLoaiDiem)
                          const tam = nhapTam[k]
                          const dangSuaO =
                            oDangSua?.maDangKy === hv.maDangKy &&
                            oDangSua?.maLoaiDiem === tp.maLoaiDiem
                          const biKhoa = tp.coTheNhapDiem === false && !boQuaNgayThi

                          return (
                            <td key={tp.maLoaiDiem} className="px-2 py-2 text-center">
                              {dangSuaO ? (
                                <input
                                  autoFocus
                                  value={giaTriNhap}
                                  onChange={(e) => setGiaTriNhap(e.target.value)}
                                  onBlur={() => chotO()}
                                  onKeyDown={(e) => {
                                    if (e.key === 'Enter') {
                                      e.preventDefault()
                                      chotO()
                                    } else if (e.key === 'Escape') {
                                      setODangSua(null)
                                      setGiaTriNhap('')
                                    }
                                  }}
                                  className="h-9 w-16 rounded-lg border-2 border-blue-400 px-2 text-center text-sm font-bold outline-none"
                                />
                              ) : (
                                <button
                                  type="button"
                                  onClick={() => {
                                    if (biKhoa) {
                                      hien(
                                        `Chưa tới ngày thi (${dinhDangNgay(tp.ngayThi ?? '')}) — ` +
                                          'bật "Cho phép nhập trước ngày thi" để nhập thử.',
                                        'loi',
                                      )
                                      return
                                    }

                                    setODangSua({
                                      maDangKy: hv.maDangKy,
                                      maLoaiDiem: tp.maLoaiDiem,
                                    })
                                    setGiaTriNhap(tam ?? (diem != null ? String(diem) : ''))
                                  }}
                                  title={
                                    biKhoa
                                      ? `Chỉ nhập được từ ${dinhDangNgay(tp.ngayThi ?? '')}`
                                      : tam !== undefined
                                        ? 'Chưa lưu — bấm "Lưu thay đổi" để ghi'
                                        : `Tối đa ${tp.diemToiDa} điểm — bấm để nhập`
                                  }
                                  className={`h-9 w-16 rounded-lg border text-sm font-bold transition ${
                                    biKhoa
                                      ? 'border-amber-200 bg-amber-50 text-amber-500'
                                      : tam !== undefined
                                        ? 'border-amber-400 bg-amber-50 text-amber-800'
                                        : diem != null
                                          ? 'border-slate-200 bg-white text-slate-800 hover:border-blue-300'
                                          : 'border-dashed border-slate-300 bg-white text-slate-300 hover:border-blue-300'
                                  }`}
                                >
                                  {biKhoa ? (
                                    <Icon name="lock" className="mx-auto size-3.5" />
                                  ) : tam !== undefined ? (
                                    Number(tam).toFixed(2)
                                  ) : diem != null ? (
                                    diem.toFixed(2)
                                  ) : (
                                    '—'
                                  )}
                                </button>
                              )}
                            </td>
                          )
                        })}

                        <td className="px-3 py-2 text-right font-bold text-slate-900">
                          {hv.diemTongKet != null ? hv.diemTongKet.toFixed(2) : '—'}
                        </td>
                        <td className="px-3 py-2 text-center">
                          {hv.ketQua === 'Đạt' ? (
                            <span className="rounded-full bg-emerald-50 px-2.5 py-1 text-[11px] font-bold text-emerald-700">
                              Đạt
                            </span>
                          ) : hv.ketQua === 'Không đạt' ? (
                            <span className="rounded-full bg-rose-50 px-2.5 py-1 text-[11px] font-bold text-rose-700">
                              Không đạt
                            </span>
                          ) : (
                            <span className="rounded-full bg-amber-50 px-2.5 py-1 text-[11px] font-bold text-amber-700">
                              Thiếu điểm
                            </span>
                          )}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              <p className="text-xs text-slate-500">
                Bấm ô điểm để nhập · Enter để chốt ô · Esc để huỷ. Các ô đã sửa sẽ hiện màu vàng —
                bấm <strong>"Lưu thay đổi"</strong> mới ghi vào hệ thống. Quản trị viên có thể bật
                "Cho phép nhập trước ngày thi" để nhập thử.
              </p>
            </>
          )}
        </div>
      ) : tab === 'diemDanh' ? (
        <div className="grid gap-4 lg:grid-cols-2">
          {/* Danh sách buổi */}
          <div className="space-y-2">
            <p className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
              Chọn buổi để xem phiếu
            </p>
            <div className="max-h-110 space-y-1 overflow-y-auto pr-1">
              {caHocs.length === 0 ? (
                <TrongRong>Lớp chưa có ca học nào.</TrongRong>
              ) : (
                caHocs.map((c) => (
                  <button
                    key={c.maCaHoc}
                    type="button"
                    onClick={() => void moPhieu(c)}
                    className={`flex w-full items-center justify-between gap-2 rounded-xl border px-3 py-2 text-left transition ${
                      phieu?.maCaHoc === c.maCaHoc
                        ? 'border-blue-400 bg-blue-50'
                        : 'border-slate-200 bg-white hover:border-blue-300'
                    }`}
                  >
                    <span className="min-w-0">
                      <span className="text-sm font-semibold text-slate-800">
                        {c.soBuoi ? `Buổi ${c.soBuoi}` : 'Ca phát sinh'}
                      </span>
                      <span className="ml-2 whitespace-nowrap text-xs text-slate-500">
                        {dinhDangNgay(c.ngayHoc)} ·{' '}
                        {dinhDangKhoangGio(c.gioBatDau, c.gioKetThuc)}
                      </span>
                    </span>
                    <span className="shrink-0 text-[11px] font-bold text-slate-500">
                      {c.soDiemDanh} HV
                    </span>
                  </button>
                ))
              )}
            </div>
          </div>

          {/* Phiếu điểm danh của buổi đang chọn */}
          <div className="rounded-xl border border-slate-200">
            {dangTaiPhieu ? (
              <DangTai nhan="Đang tải phiếu điểm danh…" />
            ) : !phieu ? (
              <div className="p-6">
                <TrongRong>Chọn một buổi bên trái để mở phiếu điểm danh.</TrongRong>
              </div>
            ) : (
              <div className="flex max-h-110 flex-col">
                <div className="border-b border-slate-100 px-4 py-3">
                  <p className="text-sm font-bold text-slate-900">
                    {phieu.soBuoi ? `Buổi ${phieu.soBuoi}` : 'Ca phát sinh'} ·{' '}
                    {dinhDangNgay(phieu.ngayHoc)}
                  </p>
                  <p className="text-xs text-slate-500">
                    {dinhDangKhoangGio(phieu.gioBatDau, phieu.gioKetThuc)} · {phieu.tenPhong} ·{' '}
                    {phieu.trangThaiCaHoc}
                  </p>
                  {!phieu.coTheDiemDanh && (
                    <p className="mt-2 rounded-lg bg-amber-50 px-3 py-2 text-xs font-semibold text-amber-700">
                      {phieu.lyDoKhongTheDiemDanh ?? 'Không thể điểm danh ca này.'}
                    </p>
                  )}
                </div>

                <div className="flex flex-wrap items-center gap-2 border-b border-slate-100 bg-slate-50/60 px-4 py-2">
                  <button
                    type="button"
                    className={LOP_NUT_PHU}
                    disabled={!phieu.coTheDiemDanh}
                    onClick={() => {
                      const tam: Record<string, { trangThai: string; ghiChu: string }> = {}
                      for (const hv of phieu.hocViens) {
                        tam[hv.maHocVien] = {
                          trangThai: 'Có mặt',
                          ghiChu: suaPhieu[hv.maHocVien]?.ghiChu ?? '',
                        }
                      }
                      setSuaPhieu(tam)
                    }}
                  >
                    Tất cả có mặt
                  </button>

                  <button
                    type="button"
                    className={`${LOP_NUT_CHINH} ml-auto`}
                    disabled={dangLuuPhieu || !phieu.coTheDiemDanh}
                    onClick={() => void luuPhieu()}
                  >
                    <Icon name="check" className="size-4" /> Lưu điểm danh
                  </button>
                </div>

                <div className="flex-1 overflow-y-auto px-2 py-1">
                  {phieu.hocViens.length === 0 ? (
                    <div className="p-4">
                      <TrongRong>Lớp chưa có học viên.</TrongRong>
                    </div>
                  ) : (
                    <ul className="divide-y divide-slate-100">
                      {phieu.hocViens.map((hv) => {
                        const v = suaPhieu[hv.maHocVien] ?? { trangThai: 'Có mặt', ghiChu: '' }

                        return (
                          <li key={hv.maHocVien} className="px-2 py-2">
                            <p className="text-sm font-semibold text-slate-800">
                              {hv.hoTen}{' '}
                              <span className="font-mono text-[11px] text-slate-400">
                                {hv.maHocVien}
                              </span>
                            </p>
                            <div className="mt-1 flex flex-wrap gap-1">
                              {TRANG_THAI_DD.map((tt) => (
                                <button
                                  key={tt}
                                  type="button"
                                  disabled={!phieu.coTheDiemDanh}
                                  onClick={() =>
                                    setSuaPhieu((cu) => ({
                                      ...cu,
                                      [hv.maHocVien]: {
                                        trangThai: tt,
                                        ghiChu: cu[hv.maHocVien]?.ghiChu ?? '',
                                      },
                                    }))
                                  }
                                  className={`rounded-lg border px-2 py-1 text-[11px] font-bold transition ${
                                    v.trangThai === tt
                                      ? 'border-blue-500 bg-blue-600 text-white'
                                      : 'border-slate-200 bg-white text-slate-600 hover:border-blue-300'
                                  }`}
                                >
                                  {tt}
                                </button>
                              ))}
                            </div>
                          </li>
                        )
                      })}
                    </ul>
                  )}
                </div>
              </div>
            )}
          </div>
        </div>
      ) : (
        <div className="space-y-4">
          {quaSoBuoiNhanHocVien && (
            <p className="rounded-xl border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-800">
              Lớp đã diễn ra {tienDo?.soBuoiDaHoc}/{tienDo?.tongSoBuoi} buổi — quá{' '}
              {SO_BUOI_TOI_DA_NHAN_HV} buổi nên <strong>không nhận thêm học viên</strong>.
            </p>
          )}

          {khongXemDuocDangKy ? (
            <TrongRong>
              Không tải được danh sách học viên của lớp (cần quyền Quản trị viên / Tư vấn).
            </TrongRong>
          ) : dangKys.length === 0 ? (
            <TrongRong>Lớp chưa có học viên.</TrongRong>
          ) : (
            <div className="overflow-x-auto rounded-xl border border-slate-200">
              <table className="w-full min-w-max text-sm">
                <thead className="bg-slate-50 text-left text-xs font-bold uppercase tracking-wider text-slate-500">
                  <tr>
                    <th className="px-3 py-2">Mã HV</th>
                    <th className="px-3 py-2">Họ tên</th>
                    <th className="px-3 py-2">Tuổi</th>
                    <th className="px-3 py-2">Điện thoại</th>
                    <th className="px-3 py-2">Trạng thái</th>
                    <th className="px-3 py-2">Ngày xếp lớp</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100">
                  {dangKys.map((dk) => (
                    <tr key={dk.maDangKy}>
                      <td className="px-3 py-2 font-mono text-xs">{dk.maHocVien}</td>
                      <td className="px-3 py-2 font-semibold text-slate-800">{dk.tenHocVien}</td>
                      <td className="px-3 py-2">{tuoiTuNgaySinh(dk.ngaySinh) ?? '—'}</td>
                      <td className="px-3 py-2">{dk.soDienThoai ?? '—'}</td>
                      <td className="px-3 py-2">
                        <Nhan>{dk.trangThaiDangKy}</Nhan>
                      </td>
                      <td className="px-3 py-2">
                        {dk.ngayXepLop ? dinhDangNgay(dk.ngayXepLop) : '—'}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      )}
    </HopThoai>
  )
}
