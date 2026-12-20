namespace ShopPos.Api.Models;

public enum StockMovementType
{
    In = 0,
    Out = 1,
    Adjust = 2
}

public enum StockMovementReason
{
    OpeningStock = 0,
    StockIn = 1,
    Sale = 2,
    Adjustment = 3,
    VoidReturn = 4,
    RefundReturn = 5
}

public class StockMovement
{
    public int Id { get; set; }

    public int ProductId { get; set; }
    public Product? Product { get; set; }

    public int? UserId { get; set; }
    public User? User { get; set; }

    public StockMovementType Type { get; set; }
    public int Quantity { get; set; }
    public int BalanceAfter { get; set; }
    public StockMovementReason Reason { get; set; }
    public string? Note { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public enum AuditCategory
{
    Prices = 0,
    Stock = 1,
    VoidedSales = 2,
    Users = 3,
    Products = 4
}

public class AuditLog
{
    public int Id { get; set; }

    public int? UserId { get; set; }
    public User? User { get; set; }

    public required string UserNameSnapshot { get; set; }
    public AuditCategory Category { get; set; }
    public required string Action { get; set; }
    public required string Detail { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
