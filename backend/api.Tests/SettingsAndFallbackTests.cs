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
    public async Task UnknownApiRoute_Returns404Json()
    {
        HttpClient client = factory.CreateClient();

        HttpResponseMessage apiMiss = await client.GetAsync("/api/unknown");
        Assert.Equal(HttpStatusCode.NotFound, apiMiss.StatusCode);
        Assert.Equal("application/json", apiMiss.Content.Headers.ContentType?.MediaType);
    }

    [Fact]
    public async Task Health_Returns200Json_WithoutToken()
    {
        HttpClient client = factory.CreateClient();

        HttpResponseMessage response = await client.GetAsync("/health");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        string body = await response.Content.ReadAsStringAsync();
        Assert.Contains("\"status\":\"ok\"", body);
    }

    [Fact]
    public async Task CorsPolicy_AllowsPortalOrigin_AndRejectsOtherOrigin()
    {
        HttpClient client = factory.CreateClient();

        using var allowedReq = new HttpRequestMessage(HttpMethod.Get, "/health");
        allowedReq.Headers.Add("Origin", "https://app.comproj.samstack.site");
        HttpResponseMessage allowedResp = await client.SendAsync(allowedReq);
        Assert.Equal(
            "https://app.comproj.samstack.site",
            allowedResp.Headers.GetValues("Access-Control-Allow-Origin").Single());

        using var disallowedReq = new HttpRequestMessage(HttpMethod.Get, "/health");
        disallowedReq.Headers.Add("Origin", "https://evil.example.com");
        HttpResponseMessage disallowedResp = await client.SendAsync(disallowedReq);
        Assert.False(disallowedResp.Headers.Contains("Access-Control-Allow-Origin"));
    }

    [Fact]
    public async Task Login_EleventhFailedAttempt_Returns429TooManyRequests()
    {
        HttpClient client = factory.CreateClient();
        const string targetUser = "ratelimit_user";

        for (int i = 0; i < 10; i++)
        {
            HttpResponseMessage resp = await client.PostAsJsonAsync(
                "/api/auth/login",
                new AuthController.LoginRequest(targetUser, "wrongpass", null));
            Assert.Equal(HttpStatusCode.Unauthorized, resp.StatusCode);
        }

        HttpResponseMessage eleventh = await client.PostAsJsonAsync(
            "/api/auth/login",
            new AuthController.LoginRequest(targetUser, "wrongpass", null));
        Assert.Equal(HttpStatusCode.TooManyRequests, eleventh.StatusCode);
    }
}
