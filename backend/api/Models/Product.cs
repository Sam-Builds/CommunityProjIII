using System.ComponentModel.DataAnnotations.Schema;

namespace ShopPos.Api.Models;

public enum StockStatus
{
    InStock = 0,
    LowStock = 1,
    OutOfStock = 2
}

public class Product
{
    public int Id { get; set; }
    public required string Name { get; set; }
    public required string Sku { get; set; }
    public string? Barcode { get; set; }

    public int CategoryId { get; set; }
    public Category? Category { get; set; }

    /// <summary>Cost price stored in integer paise (never double).</summary>
    public long CostPricePaise { get; set; }

    /// <summary>Sell price stored in integer paise (never double).</summary>
    public long SellPricePaise { get; set; }

    /// <summary>GST/tax rate percentage, e.g. 5.00 for 5%.</summary>
    public decimal TaxRatePercent { get; set; }

    public int StockQuantity { get; set; }
    public int LowStockThreshold { get; set; } = 10;
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    [NotMapped]
    public StockStatus Status =>
        StockQuantity <= 0
            ? StockStatus.OutOfStock
            : StockQuantity <= LowStockThreshold
                ? StockStatus.LowStock
                : StockStatus.InStock;
}
