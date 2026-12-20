namespace ShopPos.Api.Models;

public enum UserRole
{
    Admin = 0,
    Cashier = 1,
    StockKeeper = 2
}

public class User
{
    public int Id { get; set; }
    public required string Username { get; set; }
    public required string DisplayName { get; set; }
    public UserRole Role { get; set; }

    /// <summary>PBKDF2 password hash (never stored plain).</summary>
    public required string PasswordHash { get; set; }

    /// <summary>Optional PBKDF2 kiosk PIN hash (never stored plain).</summary>
    public string? PinHash { get; set; }

    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}
