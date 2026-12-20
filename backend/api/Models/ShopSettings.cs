namespace ShopPos.Api.Models;

public class ShopSettings
{
    public int Id { get; set; }
    public required string ShopName { get; set; }
    public string Address { get; set; } = string.Empty;
    public required string CurrencyCode { get; set; }
    public decimal TaxRatePercent { get; set; }
    public string ReceiptFooter { get; set; } = string.Empty;
    public int DefaultLowStockThreshold { get; set; } = 10;
    public int IdleLockMinutes { get; set; } = 5;
    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;
}
