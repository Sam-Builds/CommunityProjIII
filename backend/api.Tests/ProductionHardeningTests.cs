using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Tests;

public class ProductionHardeningTests
{
    [Fact]
    public void ProductionStartup_RefusesDefaultOrMissingJwtKey()
    {
        using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Production");
            builder.ConfigureAppConfiguration((_, config) =>
            {
                config.AddInMemoryCollection(new Dictionary<string, string?>
                {
                    ["Jwt:Key"] = "ShopPos-Dev-Jwt-Signing-Key-Change-In-Production-2026!"
                });
            });
        });

        Assert.Throws<InvalidOperationException>(() => factory.CreateClient());
    }

    [Fact]
    public async Task ResetAdminCredentialsAsync_UpdatesPasswordAndPinHashes_AndLogsAudit()
    {
        await using var connection = new SqliteConnection("DataSource=:memory:");
        await connection.OpenAsync();
        DbContextOptions<AppDbContext> options = new DbContextOptionsBuilder<AppDbContext>()
            .UseSqlite(connection)
            .Options;

        await using var db = new AppDbContext(options);
        await db.Database.MigrateAsync();
        await SeedData.InitializeAsync(db);

        await AdminCli.ResetAdminCredentialsAsync(db, "NewSecurePass!99", "9876");

        User admin = await db.Users.SingleAsync(u => u.Role == UserRole.Admin);
        Assert.True(SecretHasher.Verify("NewSecurePass!99", admin.PasswordHash));
        Assert.False(SecretHasher.Verify("admin123", admin.PasswordHash));
        Assert.True(SecretHasher.Verify("9876", admin.PinHash!));
        Assert.False(SecretHasher.Verify("1234", admin.PinHash!));

        Assert.True(await db.AuditLogs.AnyAsync(a => a.Action == "Admin credentials rotated"));
    }
}
