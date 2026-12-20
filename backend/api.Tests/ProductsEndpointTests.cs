using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using ShopPos.Api.Controllers;
using ShopPos.Api.Data;

namespace ShopPos.Api.Tests;

public class ShopPosApiFactory : WebApplicationFactory<Program>, IAsyncLifetime
{
    private readonly SqliteConnection _connection = new("DataSource=:memory:");

    public async Task InitializeAsync()
    {
        await _connection.OpenAsync();
    }

    public new async Task DisposeAsync()
    {
        await _connection.DisposeAsync();
        await base.DisposeAsync();
    }

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.ConfigureServices(services =>
        {
            services.RemoveAll<DbContextOptions<AppDbContext>>();
            services.AddDbContext<AppDbContext>(options => options.UseSqlite(_connection));
        });
    }
}

public static class TestAuthHelper
{
    public static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        Converters = { new JsonStringEnumConverter() }
    };

    public static async Task<HttpClient> CreateAuthenticatedClientAsync(
        ShopPosApiFactory factory,
        string username,
        string password)
    {
        HttpClient client = factory.CreateClient();
        HttpResponseMessage response = await client.PostAsJsonAsync(
            "/api/auth/login",
            new AuthController.LoginRequest(username, password, null));

        response.EnsureSuccessStatusCode();

        AuthController.LoginResponse? payload =
            await response.Content.ReadFromJsonAsync<AuthController.LoginResponse>(JsonOptions);

        Assert.NotNull(payload);
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", payload.Token);
        return client;
    }
}

public class ProductsEndpointTests(ShopPosApiFactory factory) : IClassFixture<ShopPosApiFactory>
{
    [Fact]
    public async Task Health_ReturnsOk_WithoutAuth()
    {
        HttpClient client = factory.CreateClient();
        HttpResponseMessage response = await client.GetAsync("/health");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task GetProducts_RequiresAuth()
    {
        HttpClient client = factory.CreateClient();
        HttpResponseMessage response = await client.GetAsync("/api/products");
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task GetProducts_ReturnsSeededProducts_AndSupportsSearchAndBarcode()
    {
        HttpClient admin = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "admin", "admin123");

        List<ProductsController.ProductDto>? all =
            await admin.GetFromJsonAsync<List<ProductsController.ProductDto>>("/api/products", TestAuthHelper.JsonOptions);

        Assert.NotNull(all);
        Assert.True(all.Count >= 8);

        List<ProductsController.ProductDto>? filtered =
            await admin.GetFromJsonAsync<List<ProductsController.ProductDto>>("/api/products?search=884021", TestAuthHelper.JsonOptions);

        Assert.NotNull(filtered);
        ProductsController.ProductDto charger = Assert.Single(filtered);
        Assert.Equal("Samsung 25W charger", charger.Name);
        Assert.Equal(245_000, charger.SellPricePaise);

        ProductsController.ProductDto? byBarcode =
            await admin.GetFromJsonAsync<ProductsController.ProductDto>("/api/products/barcode/8806090123456", TestAuthHelper.JsonOptions);

        Assert.NotNull(byBarcode);
        Assert.Equal("884021", byBarcode.Sku);
    }

    [Fact]
    public async Task GetCategories_ReturnsFiveSeededCategories()
    {
        HttpClient admin = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "admin", "admin123");

        List<CategoriesController.CategoryDto>? categories =
            await admin.GetFromJsonAsync<List<CategoriesController.CategoryDto>>("/api/categories", TestAuthHelper.JsonOptions);

        Assert.NotNull(categories);
        Assert.True(categories.Count >= 5);
    }

    [Fact]
    public async Task CreateAndUpdateProduct_WritesAuditLogOnPriceChange_AndRejectsDuplicateSku()
    {
        HttpClient admin = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "admin", "admin123");

        List<CategoriesController.CategoryDto>? categories =
            await admin.GetFromJsonAsync<List<CategoriesController.CategoryDto>>("/api/categories", TestAuthHelper.JsonOptions);
        int groceryId = categories!.Single(c => c.Name == "Grocery").Id;

        var request = new ProductsController.CreateProductRequest(
            Name: "Aashirvaad Atta 5 kg",
            Sku: "990101",
            Barcode: "8901725123456",
            CategoryId: groceryId,
            CostPricePaise: 24_000,
            SellPricePaise: 29_500,
            TaxRatePercent: 5m,
            OpeningStock: 25,
            LowStockThreshold: 10,
            Description: "Whole wheat flour bag");

        HttpResponseMessage createResponse = await admin.PostAsJsonAsync("/api/products", request);
        Assert.Equal(HttpStatusCode.Created, createResponse.StatusCode);

        ProductsController.ProductDto? created =
            await createResponse.Content.ReadFromJsonAsync<ProductsController.ProductDto>(TestAuthHelper.JsonOptions);
        Assert.NotNull(created);

        HttpResponseMessage duplicateResponse = await admin.PostAsJsonAsync("/api/products", request);
        Assert.Equal(HttpStatusCode.Conflict, duplicateResponse.StatusCode);

        // Price change should write a Prices audit log
        var updateRequest = new ProductsController.UpdateProductRequest(
            Name: created.Name,
            Sku: created.Sku,
            Barcode: created.Barcode,
            CategoryId: created.CategoryId,
            CostPricePaise: 24_500,
            SellPricePaise: 30_000,
            TaxRatePercent: created.TaxRatePercent,
            LowStockThreshold: created.LowStockThreshold,
            Description: created.Description,
            IsActive: true);

        HttpResponseMessage updateResponse = await admin.PutAsJsonAsync($"/api/products/{created.Id}", updateRequest);
        Assert.Equal(HttpStatusCode.OK, updateResponse.StatusCode);

        List<AuditLogsController.AuditLogDto>? logs =
            await admin.GetFromJsonAsync<List<AuditLogsController.AuditLogDto>>("/api/audit-logs?category=Prices", TestAuthHelper.JsonOptions);

        Assert.NotNull(logs);
        Assert.Contains(logs, l => l.Action == "Price changed" && l.Detail.Contains("Aashirvaad Atta 5 kg"));
    }
}
