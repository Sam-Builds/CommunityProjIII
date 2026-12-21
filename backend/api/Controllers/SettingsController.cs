using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/[controller]")]
public class SettingsController(AppDbContext db) : ControllerBase
{
    public record ShopSettingsDto(
        string ShopName,
        string Address,
        string CurrencyCode,
        decimal TaxRatePercent,
        string ReceiptFooter,
        int DefaultLowStockThreshold,
        int IdleLockMinutes,
        DateTime UpdatedAt);

    public record UpdateShopSettingsRequest(
        string ShopName,
        string Address,
        string CurrencyCode,
        decimal TaxRatePercent,
        string ReceiptFooter,
        int DefaultLowStockThreshold,
        int IdleLockMinutes);

    [HttpGet]
    public async Task<ActionResult<ShopSettingsDto>> Get(CancellationToken cancellationToken)
    {
        ShopSettings settings = await db.ShopSettings.AsNoTracking().FirstAsync(cancellationToken);
        return Ok(ToDto(settings));
    }

    [HttpPut]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<ShopSettingsDto>> Update(
        UpdateShopSettingsRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.ShopName) || string.IsNullOrWhiteSpace(request.CurrencyCode))
        {
            return BadRequest(new ApiError("SETTINGS_REQUIRED_FIELDS", "Shop name and currency code are required."));
        }

        if (request.TaxRatePercent < 0 || request.DefaultLowStockThreshold < 0 || request.IdleLockMinutes < 1)
        {
            return BadRequest(new ApiError("SETTINGS_INVALID_VALUES", "Tax rate, threshold, and idle lock minutes must be valid non-negative values."));
        }

        ShopSettings settings = await db.ShopSettings.FirstAsync(cancellationToken);
        settings.ShopName = request.ShopName.Trim();
        settings.Address = request.Address.Trim();
        settings.CurrencyCode = request.CurrencyCode.Trim().ToUpperInvariant();
        settings.TaxRatePercent = request.TaxRatePercent;
        settings.ReceiptFooter = request.ReceiptFooter.Trim();
        settings.DefaultLowStockThreshold = request.DefaultLowStockThreshold;
        settings.IdleLockMinutes = request.IdleLockMinutes;
        settings.UpdatedAt = DateTime.UtcNow;

        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Products,
            Action = "Settings updated",
            Detail = $"{settings.ShopName} · Tax {settings.TaxRatePercent}% · Low-stock {settings.DefaultLowStockThreshold}"
        });

        await db.SaveChangesAsync(cancellationToken);
        return Ok(ToDto(settings));
    }

    private static ShopSettingsDto ToDto(ShopSettings s) => new(
        s.ShopName,
        s.Address,
        s.CurrencyCode,
        s.TaxRatePercent,
        s.ReceiptFooter,
        s.DefaultLowStockThreshold,
        s.IdleLockMinutes,
        s.UpdatedAt);
}
