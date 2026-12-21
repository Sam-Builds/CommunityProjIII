using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Controllers;

[ApiController]
[Authorize(Roles = "Admin,Cashier")]
[Route("api/[controller]")]
public class SalesController(AppDbContext db) : ControllerBase
{
    public record SaleLineDto(
        int Id,
        int ProductId,
        string ProductName,
        int Quantity,
        long UnitPricePaise,
        decimal TaxRatePercent,
        long TaxAmountPaise,
        long LineTotalPaise);

    public record SaleDto(
        int Id,
        string BillNumber,
        int CashierId,
        string CashierName,
        PaymentMethod PaymentMethod,
        SaleStatus Status,
        long SubtotalPaise,
        long DiscountPaise,
        long TaxTotalPaise,
        long TotalPaise,
        long AmountTenderedPaise,
        long ChangeDuePaise,
        string? VoidReason,
        DateTime? VoidedAt,
        DateTime CreatedAt,
        IReadOnlyList<SaleLineDto> Lines);

    public record CreateSaleLineRequest(int ProductId, int Quantity);

    public record CreateSaleRequest(
        PaymentMethod PaymentMethod,
        long DiscountPaise,
        long AmountTenderedPaise,
        IReadOnlyList<CreateSaleLineRequest> Lines);

    public record VoidSaleRequest(string Reason);

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<SaleDto>>> GetAll(CancellationToken cancellationToken)
    {
        IQueryable<Sale> query = db.Sales
            .AsNoTracking()
            .Include(s => s.Cashier)
            .Include(s => s.Lines);

        if (User.GetUserRole() == UserRole.Cashier)
        {
            int userId = User.GetUserId();
            query = query.Where(s => s.CashierId == userId);
        }

        List<Sale> sales = await query
            .OrderByDescending(s => s.CreatedAt)
            .ThenByDescending(s => s.Id)
            .ToListAsync(cancellationToken);

        return Ok(sales.Select(ToDto).ToList());
    }

    [HttpGet("{id:int}")]
    public async Task<ActionResult<SaleDto>> GetById(int id, CancellationToken cancellationToken)
    {
        Sale? sale = await db.Sales
            .AsNoTracking()
            .Include(s => s.Cashier)
            .Include(s => s.Lines)
            .FirstOrDefaultAsync(s => s.Id == id, cancellationToken);

        if (sale is null)
        {
            return NotFound();
        }

        if (User.GetUserRole() == UserRole.Cashier && sale.CashierId != User.GetUserId())
        {
            return Forbid();
        }

        return Ok(ToDto(sale));
    }

    [HttpPost]
    public async Task<ActionResult<SaleDto>> Create(
        CreateSaleRequest request,
        CancellationToken cancellationToken)
    {
        if (request.Lines is null || request.Lines.Count == 0)
        {
            return BadRequest(new ApiError("SALE_LINES_REQUIRED", "At least one sale line is required."));
        }

        if (request.DiscountPaise < 0 || request.AmountTenderedPaise < 0)
        {
            return BadRequest(new ApiError("SALE_NEGATIVE_AMOUNTS", "Discount and amount tendered cannot be negative."));
        }

        if (request.Lines.Any(l => l.Quantity <= 0))
        {
            return BadRequest(new ApiError("SALE_INVALID_QUANTITY", "Line quantity must be greater than zero."));
        }

        var groupedLines = request.Lines
            .GroupBy(l => l.ProductId)
            .Select(g => new { ProductId = g.Key, Quantity = g.Sum(x => x.Quantity) })
            .ToList();

        List<int> productIds = groupedLines.Select(g => g.ProductId).ToList();
        Dictionary<int, Product> products = await db.Products
            .Where(p => productIds.Contains(p.Id) && p.IsActive)
            .ToDictionaryAsync(p => p.Id, cancellationToken);

        foreach (var line in groupedLines)
        {
            if (!products.TryGetValue(line.ProductId, out Product? product))
            {
                return BadRequest(new ApiError("SALE_PRODUCT_INACTIVE", $"Product {line.ProductId} does not exist or is inactive."));
            }

            if (product.StockQuantity < line.Quantity)
            {
                return BadRequest(new ApiError("SALE_INSUFFICIENT_STOCK", $"Insufficient stock for '{product.Name}'. Available: {product.StockQuantity}, requested: {line.Quantity}."));
            }
        }

        int cashierId = User.GetUserId();
        string cashierName = User.GetDisplayName();

        long subtotalPaise = 0;
        long taxTotalPaise = 0;
        var saleLines = new List<SaleLine>();

        foreach (var item in groupedLines)
        {
            Product product = products[item.ProductId];
            long lineSubtotal = product.SellPricePaise * item.Quantity;
            long lineTax = (long)Math.Round(
                lineSubtotal * product.TaxRatePercent / 100m,
                MidpointRounding.AwayFromZero);
            long lineTotal = lineSubtotal + lineTax;

            subtotalPaise += lineSubtotal;
            taxTotalPaise += lineTax;

            saleLines.Add(new SaleLine
            {
                ProductId = product.Id,
                ProductNameSnapshot = product.Name,
                Quantity = item.Quantity,
                UnitPricePaise = product.SellPricePaise,
                TaxRatePercent = product.TaxRatePercent,
                TaxAmountPaise = lineTax,
                LineTotalPaise = lineTotal
            });
        }

        long totalPaise = Math.Max(0, subtotalPaise + taxTotalPaise - request.DiscountPaise);
        if (request.AmountTenderedPaise < totalPaise)
        {
            return BadRequest(new ApiError("SALE_UNDERPAYMENT", $"Amount tendered ({request.AmountTenderedPaise} paise) is less than total ({totalPaise} paise)."));
        }

        long changeDuePaise = request.AmountTenderedPaise - totalPaise;
        int nextNumber = (await db.Sales.MaxAsync(s => (int?)s.Id, cancellationToken) ?? 0) + 1001;
        string billNumber = $"#{nextNumber}";

        var sale = new Sale
        {
            BillNumber = billNumber,
            CashierId = cashierId,
            PaymentMethod = request.PaymentMethod,
            Status = SaleStatus.Completed,
            SubtotalPaise = subtotalPaise,
            DiscountPaise = request.DiscountPaise,
            TaxTotalPaise = taxTotalPaise,
            TotalPaise = totalPaise,
            AmountTenderedPaise = request.AmountTenderedPaise,
            ChangeDuePaise = changeDuePaise,
            Lines = saleLines
        };

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);

        db.Sales.Add(sale);

        foreach (var item in groupedLines)
        {
            Product product = products[item.ProductId];
            product.StockQuantity -= item.Quantity;
            product.UpdatedAt = DateTime.UtcNow;

            db.StockMovements.Add(new StockMovement
            {
                ProductId = product.Id,
                UserId = cashierId,
                Type = StockMovementType.Out,
                Quantity = item.Quantity,
                BalanceAfter = product.StockQuantity,
                Reason = StockMovementReason.Sale,
                Note = $"Bill {billNumber}"
            });
        }

        db.AuditLogs.Add(new AuditLog
        {
            UserId = cashierId,
            UserNameSnapshot = cashierName,
            Category = AuditCategory.Stock,
            Action = "Sale completed",
            Detail = $"Bill {billNumber} · {totalPaise} paise ({request.PaymentMethod})"
        });

        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        await db.Entry(sale).Reference(s => s.Cashier).LoadAsync(cancellationToken);
        return CreatedAtAction(nameof(GetById), new { id = sale.Id }, ToDto(sale));
    }

    [HttpPost("{id:int}/void")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<SaleDto>> Void(
        int id,
        VoidSaleRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Reason))
        {
            return BadRequest(new ApiError("SALE_VOID_REASON_REQUIRED", "Void reason is required."));
        }

        Sale? sale = await db.Sales
            .Include(s => s.Cashier)
            .Include(s => s.Lines)
            .FirstOrDefaultAsync(s => s.Id == id, cancellationToken);

        if (sale is null)
        {
            return NotFound();
        }

        if (sale.Status == SaleStatus.Voided)
        {
            return Conflict(new ApiError("SALE_ALREADY_VOIDED", "Sale is already voided."));
        }

        List<int> productIds = sale.Lines.Select(l => l.ProductId).Distinct().ToList();
        Dictionary<int, Product> products = await db.Products
            .Where(p => productIds.Contains(p.Id))
            .ToDictionaryAsync(p => p.Id, cancellationToken);

        int userId = User.GetUserId();
        string userName = User.GetDisplayName();

        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);

        sale.Status = SaleStatus.Voided;
        sale.VoidReason = request.Reason.Trim();
        sale.VoidedAt = DateTime.UtcNow;

        foreach (SaleLine line in sale.Lines)
        {
            if (products.TryGetValue(line.ProductId, out Product? product))
            {
                product.StockQuantity += line.Quantity;
                product.UpdatedAt = DateTime.UtcNow;

                db.StockMovements.Add(new StockMovement
                {
                    ProductId = product.Id,
                    UserId = userId,
                    Type = StockMovementType.In,
                    Quantity = line.Quantity,
                    BalanceAfter = product.StockQuantity,
                    Reason = StockMovementReason.VoidReturn,
                    Note = $"Voided {sale.BillNumber}: {sale.VoidReason}"
                });
            }
        }

        db.AuditLogs.Add(new AuditLog
        {
            UserId = userId,
            UserNameSnapshot = userName,
            Category = AuditCategory.VoidedSales,
            Action = "Sale voided",
            Detail = $"Bill {sale.BillNumber} · {sale.TotalPaise} paise · reason: {sale.VoidReason}"
        });

        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return Ok(ToDto(sale));
    }

    private static SaleDto ToDto(Sale s) => new(
        s.Id,
        s.BillNumber,
        s.CashierId,
        s.Cashier?.DisplayName ?? string.Empty,
        s.PaymentMethod,
        s.Status,
        s.SubtotalPaise,
        s.DiscountPaise,
        s.TaxTotalPaise,
        s.TotalPaise,
        s.AmountTenderedPaise,
        s.ChangeDuePaise,
        s.VoidReason,
        s.VoidedAt,
        s.CreatedAt,
        s.Lines.Select(i => new SaleLineDto(
            i.Id,
            i.ProductId,
            i.ProductNameSnapshot,
            i.Quantity,
            i.UnitPricePaise,
            i.TaxRatePercent,
            i.TaxAmountPaise,
            i.LineTotalPaise)).ToList());
}
