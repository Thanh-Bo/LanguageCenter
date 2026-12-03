using LanguageCenter.Api.Extensions;
using LanguageCenter.Application.Common;
using LanguageCenter.Application.Sessions;
using LanguageCenter.Application.Sessions.Models;
using LanguageCenter.Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace LanguageCenter.Api.Controllers;

/// <summary>
/// Ca học thực tế — Quản trị viên và Nhân viên học vụ.
/// <para>Điểm danh ghi trên ca học, không ghi trên lịch định kỳ.</para>
/// </summary>
[ApiController]
[Route("api/admin/sessions")]
[Authorize(Roles = RoleNames.QuanTriVien + "," + RoleNames.NhanVienHocVu)]
public sealed class AdminSessionsController : ControllerBase
{
    private readonly ISessionService _sessionService;

    public AdminSessionsController(ISessionService sessionService)
    {
        _sessionService = sessionService;
    }

    /// <summary>Danh sách ca học — lọc theo lớp, phòng, giáo viên, trạng thái, khoảng ngày.</summary>
    [HttpGet]
    [ProducesResponseType(typeof(PagedResult<SessionListItemDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> ListAsync(
        [FromQuery] SessionListQuery query,
        CancellationToken cancellationToken)
        => (await _sessionService.ListAsync(query, cancellationToken)).ToActionResult();

    /// <summary>Chi tiết ca học.</summary>
    [HttpGet("{id:int}")]
    [ProducesResponseType(typeof(SessionDetailDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetDetailAsync(int id, CancellationToken cancellationToken)
        => (await _sessionService.GetDetailAsync(id, cancellationToken)).ToActionResult();

    /// <summary>
    /// Gợi ý thông tin cho ca kế tiếp của lớp theo lịch định kỳ:
    /// buổi thứ mấy, ngày, giờ, phòng, giáo viên, trợ giảng, nội dung, loại buổi.
    /// <para>
    /// Tất cả đều SUY RA từ lớp + lịch + phân công + syllabus của khóa, nên màn hình
    /// "Thêm ca học" chỉ cần hiển thị (read-only) thay vì bắt người dùng nhập lại.
    /// </para>
    /// </summary>
    [HttpGet("suggest")]
    [ProducesResponseType(typeof(SessionSuggestionDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> SuggestAsync(
        [FromQuery] int maLopHoc,
        [FromQuery] int? maLichHoc,
        CancellationToken cancellationToken)
        => (await _sessionService.GetSuggestionAsync(maLopHoc, maLichHoc, cancellationToken)).ToActionResult();

    /// <summary>
    /// Đồng bộ NỘI DUNG bài học từ syllabus của khóa cho các ca CHƯA DIỄN RA.
    /// Trả về số ca đã cập nhật.
    /// </summary>
    [HttpPost("sync-lesson-contents/{maKhoaHoc:int}")]
    [ProducesResponseType(typeof(int), StatusCodes.Status200OK)]
    public async Task<IActionResult> SyncLessonContentsAsync(
        int maKhoaHoc,
        CancellationToken cancellationToken)
        => (await _sessionService.SyncLessonContentsAsync(maKhoaHoc, cancellationToken)).ToActionResult();

    /// <summary>
    /// Tạo ca học. Kiểm tra xung đột phòng, xung đột giáo viên/trợ giảng,
    /// và chống trùng ca trong cùng ngày của một lớp.
    /// </summary>
    [HttpPost]
    [ProducesResponseType(typeof(SessionDetailDto), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> CreateAsync(
        [FromBody] CreateSessionRequest request,
        CancellationToken cancellationToken)
        => (await _sessionService.CreateAsync(request, cancellationToken)).ToActionResult();

    /// <summary>Cập nhật ca học (PATCH).</summary>
    [HttpPatch("{id:int}")]
    [ProducesResponseType(typeof(SessionDetailDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> UpdateAsync(
        int id,
        [FromBody] UpdateSessionRequest request,
        CancellationToken cancellationToken)
        => (await _sessionService.UpdateAsync(id, request, cancellationToken)).ToActionResult();

    /// <summary>Đổi trạng thái ca học: "Chưa diễn ra" / "Đang diễn ra" / "Đã hoàn thành" / "Đã hủy".</summary>
    [HttpPatch("{id:int}/status")]
    [ProducesResponseType(typeof(SessionDetailDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> UpdateStatusAsync(
        int id,
        [FromBody] UpdateStatusRequest request,
        CancellationToken cancellationToken)
        => (await _sessionService.UpdateStatusAsync(id, request, cancellationToken)).ToActionResult();

    /// <summary>Xóa ca học — CHỈ khi chưa có bản ghi điểm danh.</summary>
    [HttpDelete("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<IActionResult> DeleteAsync(int id, CancellationToken cancellationToken)
        => (await _sessionService.DeleteAsync(id, cancellationToken)).ToActionResult();

    /// <summary>
    /// Tạo hàng loạt ca học từ một lịch định kỳ trong khoảng ngày.
    /// <para>
    /// Idempotent: ngày đã có ca học được bỏ qua (trả về trong <c>ngayDaCo</c>).
    /// Ngày bị trùng phòng trả về trong <c>ngayXungDot</c> kèm lý do.
    /// </para>
    /// </summary>
    [HttpPost("generate")]
    [ProducesResponseType(typeof(GenerateSessionsResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GenerateAsync(
        [FromBody] GenerateSessionsRequest request,
        CancellationToken cancellationToken)
        => (await _sessionService.GenerateAsync(request, cancellationToken)).ToActionResult();

    /// <summary>
    /// Đồng bộ lại giáo viên cho các ca CHƯA diễn ra của lớp theo quy ước
    /// "buổi đầu tuần = GV nước ngoài, buổi còn lại = GV chính".
    /// <para>Dùng cho lớp đã sinh buổi trước khi có phân công GV nước ngoài.</para>
    /// </summary>
    [HttpPost("sync-teachers")]
    [ProducesResponseType(typeof(SyncSessionTeachersResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> SyncTeachersAsync(
        [FromBody] SyncSessionTeachersRequest request,
        CancellationToken cancellationToken)
        => (await _sessionService.SyncTeachersAsync(request, cancellationToken)).ToActionResult();

    /// <summary>
    /// Chốt trạng thái ca học theo NGÀY: buổi đã qua → "Đã hoàn thành",
    /// buổi chưa tới ngày → "Chưa diễn ra". Bỏ trống <c>maLopHoc</c> = áp dụng toàn bộ.
    /// </summary>
    [HttpPost("settle")]
    [ProducesResponseType(typeof(SettleSessionsResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> SettleAsync(
        [FromBody] SettleSessionsRequest request,
        CancellationToken cancellationToken)
        => (await _sessionService.SettleAsync(request, cancellationToken)).ToActionResult();
}
