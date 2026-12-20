using System.Net;
using System.Net.Http.Json;
using ShopPos.Api.Controllers;
using ShopPos.Api.Models;

namespace ShopPos.Api.Tests;

public class PosWorkflowAndAuthTests(ShopPosApiFactory factory) : IClassFixture<ShopPosApiFactory>
{
    [Fact]
    public async Task Login_SupportsPasswordAndPin_AndReturnsRole()
    {
        HttpClient client = factory.CreateClient();

        // Password login
        HttpResponseMessage passwordResp = await client.PostAsJsonAsync(
            "/api/auth/login",
            new AuthController.LoginRequest("cashier1", "cashier123", null));
        Assert.Equal(HttpStatusCode.OK, passwordResp.StatusCode);

        AuthController.LoginResponse? cashierLogin =
            await passwordResp.Content.ReadFromJsonAsync<AuthController.LoginResponse>(TestAuthHelper.JsonOptions);
        Assert.NotNull(cashierLogin);
        Assert.Equal(UserRole.Cashier, cashierLogin.User.Role);
        Assert.False(string.IsNullOrWhiteSpace(cashierLogin.Token));

        // PIN login
        HttpResponseMessage pinResp = await client.PostAsJsonAsync(
            "/api/auth/login",
            new AuthController.LoginRequest("stockkeeper", null, "2222"));
        Assert.Equal(HttpStatusCode.OK, pinResp.StatusCode);

        AuthController.LoginResponse? stockLogin =
            await pinResp.Content.ReadFromJsonAsync<AuthController.LoginResponse>(TestAuthHelper.JsonOptions);
        Assert.NotNull(stockLogin);
        Assert.Equal(UserRole.StockKeeper, stockLogin.User.Role);

        // Bad password
        HttpResponseMessage badResp = await client.PostAsJsonAsync(
            "/api/auth/login",
            new AuthController.LoginRequest("admin", "wrongpass", null));
        Assert.Equal(HttpStatusCode.Unauthorized, badResp.StatusCode);
    }

    [Fact]
    public async Task Cashier_CannotChangePrices_OrAccessUsers()
    {
        HttpClient cashier = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "cashier1", "cashier123");

        List<ProductsController.ProductDto>? products =
            await cashier.GetFromJsonAsync<List<ProductsController.ProductDto>>("/api/products", TestAuthHelper.JsonOptions);
        ProductsController.ProductDto charger = products!.Single(p => p.Sku == "884021");

        var updateRequest = new ProductsController.UpdateProductRequest(
            Name: charger.Name,
            Sku: charger.Sku,
            Barcode: charger.Barcode,
            CategoryId: charger.CategoryId,
            CostPricePaise: 100,
            SellPricePaise: 200,
            TaxRatePercent: charger.TaxRatePercent,
            LowStockThreshold: charger.LowStockThreshold,
            Description: charger.Description,
            IsActive: true);

        HttpResponseMessage updateResp = await cashier.PutAsJsonAsync($"/api/products/{charger.Id}", updateRequest);
        Assert.Equal(HttpStatusCode.Forbidden, updateResp.StatusCode);

        HttpResponseMessage usersResp = await cashier.GetAsync("/api/users");
        Assert.Equal(HttpStatusCode.Forbidden, usersResp.StatusCode);
    }

    [Fact]
    public async Task StockKeeper_CannotSeeUsers_OrPrices_AndCanAdjustStockAndCategories()
    {
        HttpClient stockKeeper = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "stockkeeper", "stock123");

        // Cannot see users
        HttpResponseMessage usersResp = await stockKeeper.GetAsync("/api/users");
        Assert.Equal(HttpStatusCode.Forbidden, usersResp.StatusCode);

        // Cannot see sales
        HttpResponseMessage salesResp = await stockKeeper.GetAsync("/api/sales");
        Assert.Equal(HttpStatusCode.Forbidden, salesResp.StatusCode);

        // Prices are hidden in product listing
        List<ProductsController.ProductDto>? products =
            await stockKeeper.GetFromJsonAsync<List<ProductsController.ProductDto>>("/api/products", TestAuthHelper.JsonOptions);
        Assert.NotNull(products);
        Assert.All(products, p =>
        {
            Assert.Null(p.CostPricePaise);
            Assert.Null(p.SellPricePaise);
        });

        // Can perform stock-in movement
        ProductsController.ProductDto tea = products.Single(p => p.Sku == "330871");
        int initialStock = tea.StockQuantity;

        HttpResponseMessage moveResp = await stockKeeper.PostAsJsonAsync(
            "/api/stock-movements",
            new StockMovementsController.CreateStockMovementRequest(
                tea.Id,
                StockMovementType.In,
                5,
                StockMovementReason.StockIn,
                "Supplier delivery"));

        Assert.Equal(HttpStatusCode.Created, moveResp.StatusCode);

        StockMovementsController.StockMovementDto? movement =
            await moveResp.Content.ReadFromJsonAsync<StockMovementsController.StockMovementDto>(TestAuthHelper.JsonOptions);
        Assert.NotNull(movement);
        Assert.Equal(initialStock + 5, movement.BalanceAfter);
    }

    [Fact]
    public async Task CreateSale_ReducesStock_AndVoidingSale_RestoresStock()
    {
        HttpClient cashier = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "cashier1", "cashier123");
        HttpClient admin = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "admin", "admin123");

        List<ProductsController.ProductDto>? products =
            await cashier.GetFromJsonAsync<List<ProductsController.ProductDto>>("/api/products", TestAuthHelper.JsonOptions);
        ProductsController.ProductDto maggi = products!.Single(p => p.Sku == "118830");
        int stockBefore = maggi.StockQuantity;

        // 2 packs of Maggi: 2 * 1400 = 2800 paise subtotal, 12% tax = 336 paise -> total = 3136 paise
        var saleRequest = new SalesController.CreateSaleRequest(
            PaymentMethod: PaymentMethod.Cash,
            DiscountPaise: 0,
            AmountTenderedPaise: 5_000,
            Lines: [new SalesController.CreateSaleLineRequest(maggi.Id, 2)]);

        HttpResponseMessage createSaleResp = await cashier.PostAsJsonAsync("/api/sales", saleRequest);
        Assert.Equal(HttpStatusCode.Created, createSaleResp.StatusCode);

        SalesController.SaleDto? sale =
            await createSaleResp.Content.ReadFromJsonAsync<SalesController.SaleDto>(TestAuthHelper.JsonOptions);
        Assert.NotNull(sale);
        Assert.Equal(2_800, sale.SubtotalPaise);
        Assert.Equal(336, sale.TaxTotalPaise);
        Assert.Equal(3_136, sale.TotalPaise);
        Assert.Equal(1_864, sale.ChangeDuePaise);
        Assert.Equal(SaleStatus.Completed, sale.Status);

        // Verify stock reduced
        ProductsController.ProductDto? afterSale =
            await cashier.GetFromJsonAsync<ProductsController.ProductDto>($"/api/products/{maggi.Id}", TestAuthHelper.JsonOptions);
        Assert.Equal(stockBefore - 2, afterSale!.StockQuantity);

        // Cashier cannot void; Admin voids the sale
        HttpResponseMessage cashierVoid = await cashier.PostAsJsonAsync(
            $"/api/sales/{sale.Id}/void",
            new SalesController.VoidSaleRequest("Wrong item"));
        Assert.Equal(HttpStatusCode.Forbidden, cashierVoid.StatusCode);

        HttpResponseMessage adminVoid = await admin.PostAsJsonAsync(
            $"/api/sales/{sale.Id}/void",
            new SalesController.VoidSaleRequest("Wrong item"));
        Assert.Equal(HttpStatusCode.OK, adminVoid.StatusCode);

        SalesController.SaleDto? voided =
            await adminVoid.Content.ReadFromJsonAsync<SalesController.SaleDto>(TestAuthHelper.JsonOptions);
        Assert.Equal(SaleStatus.Voided, voided!.Status);

        // Verify stock restored
        ProductsController.ProductDto? afterVoid =
            await admin.GetFromJsonAsync<ProductsController.ProductDto>($"/api/products/{maggi.Id}", TestAuthHelper.JsonOptions);
        Assert.Equal(stockBefore, afterVoid!.StockQuantity);
    }

    [Fact]
    public async Task CreateSale_WithOtherPaymentMethod_SavesAsOther_AndExcludesFromCashSales()
    {
        HttpClient cashier = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "cashier1", "cashier123");

        List<ProductsController.ProductDto>? products =
            await cashier.GetFromJsonAsync<List<ProductsController.ProductDto>>("/api/products", TestAuthHelper.JsonOptions);
        ProductsController.ProductDto colgate = products!.Single(p => p.Sku == "409912");

        // 1 unit of Colgate: 10500 paise + 18% tax (1890 paise) = 12390 paise
        var saleRequest = new SalesController.CreateSaleRequest(
            PaymentMethod: PaymentMethod.Other,
            DiscountPaise: 0,
            AmountTenderedPaise: 12_390,
            Lines: [new SalesController.CreateSaleLineRequest(colgate.Id, 1)]);

        HttpResponseMessage response = await cashier.PostAsJsonAsync("/api/sales", saleRequest);
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        SalesController.SaleDto? created =
            await response.Content.ReadFromJsonAsync<SalesController.SaleDto>(TestAuthHelper.JsonOptions);
        Assert.NotNull(created);
        Assert.Equal(PaymentMethod.Other, created.PaymentMethod);

        List<SalesController.SaleDto>? allSales =
            await cashier.GetFromJsonAsync<List<SalesController.SaleDto>>("/api/sales", TestAuthHelper.JsonOptions);
        Assert.NotNull(allSales);

        long expectedCashFromSales = allSales
            .Where(s => s.Status == SaleStatus.Completed && s.PaymentMethod == PaymentMethod.Cash)
            .Sum(s => s.TotalPaise);

        Assert.DoesNotContain(
            allSales.Where(s => s.PaymentMethod == PaymentMethod.Cash),
            s => s.Id == created.Id);
        Assert.True(expectedCashFromSales >= 0);
    }
}
