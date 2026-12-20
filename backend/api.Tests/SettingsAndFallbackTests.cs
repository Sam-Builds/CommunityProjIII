using System.Net;
using System.Net.Http.Json;
using ShopPos.Api.Controllers;

namespace ShopPos.Api.Tests;

public class SettingsAndFallbackTests(ShopPosApiFactory factory) : IClassFixture<ShopPosApiFactory>
{
    [Fact]
    public async Task CashierCannotUpdateSettings_AdminCanUpdateSettings()
    {
        HttpClient cashier = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "cashier1", "cashier123");
        HttpClient admin = await TestAuthHelper.CreateAuthenticatedClientAsync(factory, "admin", "admin123");

        var update = new SettingsController.UpdateShopSettingsRequest(
            ShopName: "Community Mart",
            Address: "12 Market Road",
            CurrencyCode: "INR",
            TaxRatePercent: 12m,
            ReceiptFooter: "Visit again!",
            DefaultLowStockThreshold: 8,
            IdleLockMinutes: 3);

        HttpResponseMessage cashierResp = await cashier.PutAsJsonAsync("/api/settings", update);
        Assert.Equal(HttpStatusCode.Forbidden, cashierResp.StatusCode);

        HttpResponseMessage adminResp = await admin.PutAsJsonAsync("/api/settings", update);
        Assert.Equal(HttpStatusCode.OK, adminResp.StatusCode);

        SettingsController.ShopSettingsDto? saved =
            await cashier.GetFromJsonAsync<SettingsController.ShopSettingsDto>("/api/settings");
        Assert.NotNull(saved);
        Assert.Equal("Community Mart", saved.ShopName);
        Assert.Equal(12m, saved.TaxRatePercent);
        Assert.Equal(8, saved.DefaultLowStockThreshold);
        Assert.Equal(3, saved.IdleLockMinutes);
    }

    [Fact]
    public async Task UnknownApiRouteReturns404_WebRouteReturnsIndexHtml()
    {
        HttpClient client = factory.CreateClient();

        HttpResponseMessage apiMiss = await client.GetAsync("/api/does-not-exist");
        Assert.Equal(HttpStatusCode.NotFound, apiMiss.StatusCode);
        Assert.Equal("application/json", apiMiss.Content.Headers.ContentType?.MediaType);

        HttpResponseMessage webRoute = await client.GetAsync("/products");
        Assert.Equal(HttpStatusCode.OK, webRoute.StatusCode);
        Assert.Equal("text/html", webRoute.Content.Headers.ContentType?.MediaType);
    }
}
