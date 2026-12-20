using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;

namespace ShopPos.Api.Controllers;

[ApiController]
[Authorize(Roles = "Admin")]
[Route("api/audit-logs")]
public class AuditLogsController(AppDbContext db) : ControllerBase
{
    public record AuditLogDto(
        int Id,
        DateTime CreatedAt,
        int? UserId,
        string UserName,
        AuditCategory Category,
        string Action,
        string Detail);

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<AuditLogDto>>> GetAll(
        [FromQuery] AuditCategory? category = null,
        [FromQuery] int limit = 100,
        CancellationToken cancellationToken = default)
    {
        IQueryable<AuditLog> query = db.AuditLogs.AsNoTracking();

        if (category.HasValue)
        {
            query = query.Where(a => a.Category == category.Value);
        }

        List<AuditLogDto> logs = await query
            .OrderByDescending(a => a.CreatedAt)
            .ThenByDescending(a => a.Id)
            .Take(Math.Clamp(limit, 1, 500))
            .Select(a => new AuditLogDto(
                a.Id,
                a.CreatedAt,
                a.UserId,
                a.UserNameSnapshot,
                a.Category,
                a.Action,
                a.Detail))
            .ToListAsync(cancellationToken);

        return Ok(logs);
    }
}
