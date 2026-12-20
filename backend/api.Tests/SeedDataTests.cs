using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Tests;

public class SeedDataTests : IAsyncLifetime
{
    private readonly SqliteConnection _connection = new("DataSource=:memory:");
    private AppDbContext _db = null!;

    public async Task InitializeAsync()
    {
        await _connection.OpenAsync();
        DbContextOptions<AppDbContext> options = new DbContextOptionsBuilder<AppDbContext>()
            .UseSqlite(_connection)
            .Options;

        _db = new AppDbContext(options);
        await _db.Database.MigrateAsync();
    }

    public async Task DisposeAsync()
    {
        await _db.DisposeAsync();
        await _connection.DisposeAsync();
    }

    [Fact]
    public async Task InitializeAsync_SeedsCategoriesProductsUsersAndAuditRecords()
    {
        await SeedData.InitializeAsync(_db);

        Assert.Equal(5, await _db.Categories.CountAsync());
        Assert.Equal(8, await _db.Products.CountAsync());
        Assert.Equal(3, await _db.Users.CountAsync());
        Assert.Equal(8, await _db.StockMovements.CountAsync());
        Assert.Equal(1, await _db.AuditLogs.CountAsync());

        Product charger = await _db.Products
            .Include(p => p.Category)
            .SingleAsync(p => p.Sku == "884021");

        Assert.Equal("Samsung 25W charger", charger.Name);
        Assert.Equal("Electronics", charger.Category?.Name);
        Assert.Equal(180_000, charger.CostPricePaise);
        Assert.Equal(245_000, charger.SellPricePaise);
        Assert.Equal(14, charger.StockQuantity);
        Assert.Equal(StockStatus.InStock, charger.Status);

        Product rice = await _db.Products.SingleAsync(p => p.Sku == "100234");
        Assert.Equal(StockStatus.OutOfStock, rice.Status);

        Product tea = await _db.Products.SingleAsync(p => p.Sku == "330871");
        Assert.Equal(StockStatus.LowStock, tea.Status);
    }

    [Fact]
    public async Task InitializeAsync_IsIdempotent()
    {
        await SeedData.InitializeAsync(_db);
        await SeedData.InitializeAsync(_db);

        Assert.Equal(5, await _db.Categories.CountAsync());
        Assert.Equal(8, await _db.Products.CountAsync());
        Assert.Equal(3, await _db.Users.CountAsync());
    }

    [Fact]
    public async Task SeededUsers_HaveHashedPasswordsAndPins()
    {
        await SeedData.InitializeAsync(_db);

        User admin = await _db.Users.SingleAsync(u => u.Username == "admin");
        Assert.NotEqual("admin123", admin.PasswordHash);
        Assert.True(SecretHasher.Verify("admin123", admin.PasswordHash));
        Assert.False(SecretHasher.Verify("wrong", admin.PasswordHash));

        Assert.NotNull(admin.PinHash);
        Assert.NotEqual("1234", admin.PinHash);
        Assert.True(SecretHasher.Verify("1234", admin.PinHash!));
    }
}
