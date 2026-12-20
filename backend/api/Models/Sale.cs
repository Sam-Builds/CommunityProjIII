namespace ShopPos.Api.Models;

public enum PaymentMethod
{
    Cash = 0,
    Card = 1,
    Upi = 2,
    Other = 3
}

public enum SaleStatus
{
    Completed = 0,
    Refunded = 1,
    Voided = 2
}

public class Sale
{
    public int Id { get; set; }
    public required string BillNumber { get; set; }

    public int CashierId { get; set; }
    public User? Cashier { get; set; }

    public PaymentMethod PaymentMethod { get; set; }
    public SaleStatus Status { get; set; } = SaleStatus.Completed;

    /// <summary>All monetary amounts are stored in integer paise.</summary>
    public long SubtotalPaise { get; set; }
    public long DiscountPaise { get; set; }
    public long TaxTotalPaise { get; set; }
    public long TotalPaise { get; set; }
    public long AmountTenderedPaise { get; set; }
    public long ChangeDuePaise { get; set; }

    public string? VoidReason { get; set; }
    public DateTime? VoidedAt { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public ICollection<SaleLine> Lines { get; set; } = [];
}

public class SaleLine
{
    public int Id { get; set; }

    public int SaleId { get; set; }
    public Sale? Sale { get; set; }

    public int ProductId { get; set; }
    public Product? Product { get; set; }

    public required string ProductNameSnapshot { get; set; }
    public int Quantity { get; set; }
    public long UnitPricePaise { get; set; }
    public decimal TaxRatePercent { get; set; }
    public long TaxAmountPaise { get; set; }
    public long LineTotalPaise { get; set; }
}
