using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Controllers;

[ApiController]
[Authorize(Roles = "Admin,StockKeeper")]
[Route("api/stock-movements")]
public class StockMovementsController(AppDbContext db) : ControllerBase
{
    public record StockMovementDto(
        int Id,
        int ProductId,
        string ProductName,
        int? UserId,
        string? UserName,
        StockMovementType Type,
        int Quantity,
        int BalanceAfter,
        StockMovementReason Reason,
        string? Note,
        DateTime CreatedAt);

    public record CreateStockMovementRequest(
        int ProductId,
        StockMovementType Type,
        int Quantity,
        StockMovementReason? Reason = null,
        string? Note = null);

    [HttpGet("product/{productId:int}")]
    public async Task<ActionResult<IReadOnlyList<StockMovementDto>>> GetByProduct(
        int productId,
        CancellationToken cancellationToken)
    {
        bool exists = await db.Products.AnyAsync(p => p.Id == productId, cancellationToken);
        if (!exists)
        {
            return NotFound();
        }

        List<StockMovementDto> movements = await db.StockMovements
            .AsNoTracking()
            .Include(m => m.Product)
            .Include(m => m.User)
            .Where(m => m.ProductId == productId)
            .OrderByDescending(m => m.CreatedAt)
            .ThenByDescending(m => m.Id)
            .Select(m => new StockMovementDto(
                m.Id,
                m.ProductId,
                m.Product != null ? m.Product.Name : string.Empty,
                m.UserId,
                m.User != null ? m.User.DisplayName : null,
                m.Type,
                m.Quantity,
                m.BalanceAfter,
                m.Reason,
                m.Note,
                m.CreatedAt))
            .ToListAsync(cancellationToken);

        return Ok(movements);
    }

    [HttpPost]
    public async Task<ActionResult<StockMovementDto>> Create(
        CreateStockMovementRequest request,
        CancellationToken cancellationToken)
    {
        if (request.Quantity < 0)
        {
            return BadRequest(new ApiError("STOCK_NEGATIVE_QUANTITY", "Quantity cannot be negative."));
        }

        if (request.Type is StockMovementType.In or StockMovementType.Out && request.Quantity == 0)
        {
            return BadRequest(new ApiError("STOCK_ZERO_QUANTITY", "Quantity must be greater than zero for In/Out movements."));
        }

        Product? product = await db.Products.FirstOrDefaultAsync(p => p.Id == request.ProductId, cancellationToken);
        if (product is null)
        {
            return NotFound(new ApiError("PRODUCT_NOT_FOUND", $"Product {request.ProductId} not found."));
        }

        int previousStock = product.StockQuantity;
        int newStock = request.Type switch
        {
            StockMovementType.In => previousStock + request.Quantity,
            StockMovementType.Out => previousStock - request.Quantity,
            StockMovementType.Adjust => request.Quantity,
            _ => throw new ArgumentOutOfRangeException()
        };

        if (newStock < 0)
        {
            return BadRequest(new ApiError("STOCK_INSUFFICIENT", $"Insufficient stock for '{product.Name}'. Available: {previousStock}."));
        }

        StockMovementReason reason = request.Reason ?? request.Type switch
        {
            StockMovementType.In => StockMovementReason.StockIn,
            StockMovementType.Out => StockMovementReason.Adjustment,
            StockMovementType.Adjust => StockMovementReason.Adjustment,
            _ => StockMovementReason.Adjustment
        };

        int userId = User.GetUserId();
        string userName = User.GetDisplayName();

        product.StockQuantity = newStock;
        product.UpdatedAt = DateTime.UtcNow;

        var movement = new StockMovement
        {
            ProductId = product.Id,
            UserId = userId,
            Type = request.Type,
            Quantity = request.Quantity,
            BalanceAfter = newStock,
            Reason = reason,
            Note = string.IsNullOrWhiteSpace(request.Note) ? null : request.Note.Trim()
        };

        db.StockMovements.Add(movement);
        db.AuditLogs.Add(new AuditLog
        {
            UserId = userId,
            UserNameSnapshot = userName,
            Category = AuditCategory.Stock,
            Action = request.Type switch
            {
                StockMovementType.In => "Stock in",
                StockMovementType.Out => "Stock out",
                _ => "Stock count adjusted"
            },
            Detail = $"{product.Name}: {previousStock} -> {newStock}" +
                     (string.IsNullOrWhiteSpace(movement.Note) ? string.Empty : $" ({movement.Note})")
        });

        await db.SaveChangesAsync(cancellationToken);

        return CreatedAtAction(
            nameof(GetByProduct),
            new { productId = product.Id },
            new StockMovementDto(
                movement.Id,
                product.Id,
                product.Name,
                userId,
                userName,
                movement.Type,
                movement.Quantity,
                movement.BalanceAfter,
                movement.Reason,
                movement.Note,
                movement.CreatedAt));
    }
}
