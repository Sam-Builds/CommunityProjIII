using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Data;

public static class SeedData
{
    public static async Task InitializeAsync(AppDbContext db, CancellationToken cancellationToken = default)
    {
        if (!await db.Users.AnyAsync(cancellationToken))
        {
            var users = new List<User>
            {
                new()
                {
                    Username = "admin",
                    DisplayName = "Store owner",
                    Role = UserRole.Admin,
                    PasswordHash = SecretHasher.Hash("admin123"),
                    PinHash = SecretHasher.Hash("1234")
                },
                new()
                {
                    Username = "cashier1",
                    DisplayName = "Cashier 1",
                    Role = UserRole.Cashier,
                    PasswordHash = SecretHasher.Hash("cashier123"),
                    PinHash = SecretHasher.Hash("1111")
                },
                new()
                {
                    Username = "stockkeeper",
                    DisplayName = "Stock keeper",
                    Role = UserRole.StockKeeper,
                    PasswordHash = SecretHasher.Hash("stock123"),
                    PinHash = SecretHasher.Hash("2222")
                }
            };

            db.Users.AddRange(users);
            await db.SaveChangesAsync(cancellationToken);
        }

        if (!await db.Categories.AnyAsync(cancellationToken))
        {
            var categories = new List<Category>
            {
                new() { Name = "Grocery", Description = "Staples, grains, snacks, and packaged food" },
                new() { Name = "Beverages", Description = "Tea, coffee, and health drinks" },
                new() { Name = "Dairy", Description = "Butter, milk, and chilled dairy products" },
                new() { Name = "Electronics", Description = "Chargers, cables, and small accessories" },
                new() { Name = "Personal care", Description = "Oral care, soaps, and daily hygiene" }
            };

            db.Categories.AddRange(categories);
            await db.SaveChangesAsync(cancellationToken);
        }

        if (!await db.Products.AnyAsync(cancellationToken))
        {
            var categoryMap = await db.Categories
                .ToDictionaryAsync(c => c.Name, c => c.Id, cancellationToken);

            var adminUser = await db.Users
                .FirstOrDefaultAsync(u => u.Role == UserRole.Admin, cancellationToken);

            var products = new List<Product>
            {
                new()
                {
                    Name = "Samsung 25W charger",
                    Sku = "884021",
                    Barcode = "8806090123456",
                    CategoryId = categoryMap["Electronics"],
                    CostPricePaise = 180_000,
                    SellPricePaise = 245_000,
                    TaxRatePercent = 18m,
                    StockQuantity = 14,
                    LowStockThreshold = 5,
                    Description = "USB-C PD fast wall adapter"
                },
                new()
                {
                    Name = "Basmati rice 5 kg",
                    Sku = "100234",
                    Barcode = "8901058001012",
                    CategoryId = categoryMap["Grocery"],
                    CostPricePaise = 52_000,
                    SellPricePaise = 60_000,
                    TaxRatePercent = 5m,
                    StockQuantity = 0,
                    LowStockThreshold = 10,
                    Description = "Aged long-grain basmati rice bag"
                },
                new()
                {
                    Name = "Tata tea 1 kg",
                    Sku = "330871",
                    Barcode = "8901052002019",
                    CategoryId = categoryMap["Beverages"],
                    CostPricePaise = 26_000,
                    SellPricePaise = 32_000,
                    TaxRatePercent = 5m,
                    StockQuantity = 6,
                    LowStockThreshold = 10,
                    Description = "Assam CTC leaf blend pouch"
                },
                new()
                {
                    Name = "Bournvita 500 g",
                    Sku = "552190",
                    Barcode = "8901233003015",
                    CategoryId = categoryMap["Beverages"],
                    CostPricePaise = 30_000,
                    SellPricePaise = 38_500,
                    TaxRatePercent = 18m,
                    StockQuantity = 3,
                    LowStockThreshold = 8,
                    Description = "Malted chocolate health drink jar"
                },
                new()
                {
                    Name = "Amul butter 500 g",
                    Sku = "771120",
                    Barcode = "8901262004011",
                    CategoryId = categoryMap["Dairy"],
                    CostPricePaise = 23_000,
                    SellPricePaise = 28_500,
                    TaxRatePercent = 12m,
                    StockQuantity = 9,
                    LowStockThreshold = 10,
                    Description = "Pasteurised salted table butter"
                },
                new()
                {
                    Name = "Maggi 70 g pack",
                    Sku = "118830",
                    Barcode = "8901058005018",
                    CategoryId = categoryMap["Grocery"],
                    CostPricePaise = 1_200,
                    SellPricePaise = 1_400,
                    TaxRatePercent = 12m,
                    StockQuantity = 120,
                    LowStockThreshold = 10,
                    Description = "Masala 2-minute instant noodles"
                },
                new()
                {
                    Name = "Parle-G 800 g",
                    Sku = "224551",
                    Barcode = "8901719006015",
                    CategoryId = categoryMap["Grocery"],
                    CostPricePaise = 7_500,
                    SellPricePaise = 9_000,
                    TaxRatePercent = 18m,
                    StockQuantity = 48,
                    LowStockThreshold = 10,
                    Description = "Family value glucose biscuit pack"
                },
                new()
                {
                    Name = "Colgate 200 g",
                    Sku = "409912",
                    Barcode = "8901314007019",
                    CategoryId = categoryMap["Personal care"],
                    CostPricePaise = 8_500,
                    SellPricePaise = 10_500,
                    TaxRatePercent = 18m,
                    StockQuantity = 30,
                    LowStockThreshold = 10,
                    Description = "Strong teeth anticavity toothpaste"
                }
            };

            db.Products.AddRange(products);
            await db.SaveChangesAsync(cancellationToken);

            var movements = products.Select(p => new StockMovement
            {
                ProductId = p.Id,
                UserId = adminUser?.Id,
                Type = StockMovementType.In,
                Quantity = p.StockQuantity,
                BalanceAfter = p.StockQuantity,
                Reason = StockMovementReason.OpeningStock,
                Note = "Initial shop seed stock"
            });

            db.StockMovements.AddRange(movements);
            db.AuditLogs.Add(new AuditLog
            {
                UserId = adminUser?.Id,
                UserNameSnapshot = adminUser?.DisplayName ?? "System",
                Category = AuditCategory.Products,
                Action = "Seed data initialized",
                Detail = $"Seeded {products.Count} shop products across {categoryMap.Count} categories"
            });

            await db.SaveChangesAsync(cancellationToken);
        }

        if (!await db.ShopSettings.AnyAsync(cancellationToken))
        {
            db.ShopSettings.Add(new ShopSettings
            {
                ShopName = "Main store",
                Address = string.Empty,
                CurrencyCode = "INR",
                TaxRatePercent = 5m,
                ReceiptFooter = "Thank you for shopping with us",
                DefaultLowStockThreshold = 10,
                IdleLockMinutes = 5
            });
            await db.SaveChangesAsync(cancellationToken);
        }
    }
}
