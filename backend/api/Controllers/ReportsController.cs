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
public class ReportsController(AppDbContext db) : ControllerBase
{
    public record DailySalesDto(DateOnly Date, int BillCount, long RevenuePaise, long TaxPaise);

    public record ProductPerformanceDto(
        int ProductId,
        string ProductName,
        string Sku,
        int UnitsSold,
        long RevenuePaise);

    public record StockValuationItemDto(
        int ProductId,
        string ProductName,
        string Sku,
        string CategoryName,
        int StockQuantity,
        int LowStockThreshold,
        StockStatus Status,
        long? CostValuePaise,
        long? RetailValuePaise);

    public record StockValuationReportDto(
        int TotalProducts,
        int TotalUnits,
        int OutOfStockCount,
        int LowStockCount,
        long? TotalCostValuePaise,
        long? TotalRetailValuePaise,
        IReadOnlyList<StockValuationItemDto> Items);

    [HttpGet("sales-by-day")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<IReadOnlyList<DailySalesDto>>> GetSalesByDay(
        [FromQuery] int days = 30,
        CancellationToken cancellationToken = default)
    {
        DateTime since = DateTime.UtcNow.Date.AddDays(-Math.Max(1, days) + 1);

        List<Sale> sales = await db.Sales
            .AsNoTracking()
            .Where(s => s.Status == SaleStatus.Completed && s.CreatedAt >= since)
            .ToListAsync(cancellationToken);

        List<DailySalesDto> result = sales
            .GroupBy(s => DateOnly.FromDateTime(s.CreatedAt))
            .OrderByDescending(g => g.Key)
            .Select(g => new DailySalesDto(
                g.Key,
                g.Count(),
                g.Sum(s => s.TotalPaise),
                g.Sum(s => s.TaxTotalPaise)))
            .ToList();

        return Ok(result);
    }

    [HttpGet("product-performance")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<IReadOnlyList<ProductPerformanceDto>>> GetProductPerformance(
        CancellationToken cancellationToken)
    {
        List<SaleLine> lines = await db.SaleLines
            .AsNoTracking()
            .Include(l => l.Sale)
            .Include(l => l.Product)
            .Where(l => l.Sale != null && l.Sale.Status == SaleStatus.Completed)
            .ToListAsync(cancellationToken);

        List<ProductPerformanceDto> result = lines
            .GroupBy(l => new
            {
                l.ProductId,
                Name = l.Product?.Name ?? l.ProductNameSnapshot,
                Sku = l.Product?.Sku ?? string.Empty
            })
            .Select(g => new ProductPerformanceDto(
                g.Key.ProductId,
                g.Key.Name,
                g.Key.Sku,
                g.Sum(l => l.Quantity),
                g.Sum(l => l.LineTotalPaise)))
            .OrderByDescending(p => p.RevenuePaise)
            .ToList();

        return Ok(result);
    }

    [HttpGet("stock-valuation")]
    [Authorize(Roles = "Admin,StockKeeper")]
    public async Task<ActionResult<StockValuationReportDto>> GetStockValuation(CancellationToken cancellationToken)
    {
        List<Product> products = await db.Products
            .AsNoTracking()
            .Include(p => p.Category)
            .Where(p => p.IsActive)
            .OrderBy(p => p.Name)
            .ToListAsync(cancellationToken);

        bool hidePrices = User.GetUserRole() == UserRole.StockKeeper;

        List<StockValuationItemDto> items = products.Select(p => new StockValuationItemDto(
            p.Id,
            p.Name,
            p.Sku,
            p.Category?.Name ?? string.Empty,
            p.StockQuantity,
            p.LowStockThreshold,
            p.Status,
            hidePrices ? null : p.CostPricePaise * p.StockQuantity,
            hidePrices ? null : p.SellPricePaise * p.StockQuantity)).ToList();

        return Ok(new StockValuationReportDto(
            products.Count,
            products.Sum(p => p.StockQuantity),
            products.Count(p => p.Status == StockStatus.OutOfStock),
            products.Count(p => p.Status == StockStatus.LowStock),
            hidePrices ? null : products.Sum(p => p.CostPricePaise * p.StockQuantity),
            hidePrices ? null : products.Sum(p => p.SellPricePaise * p.StockQuantity),
            items));
    }
}
