using System.Text;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

const string devDefaultJwtKey = "ShopPos-Dev-Jwt-Signing-Key-Change-In-Production-2026!";

var builder = WebApplication.CreateBuilder(args);

string? jwtKey = builder.Configuration["Jwt:Key"];
if (!builder.Environment.IsDevelopment())
{
    if (string.IsNullOrWhiteSpace(jwtKey) ||
        jwtKey == devDefaultJwtKey ||
        jwtKey.Length < 32)
    {
        throw new InvalidOperationException(
            "Jwt:Key must be set via environment variable (Jwt__Key) or user secrets in non-Development environments, " +
            "must be at least 32 characters, and must not use the default development key.");
    }
}
else if (string.IsNullOrWhiteSpace(jwtKey))
{
    jwtKey = devDefaultJwtKey;
}

builder.Services.AddControllers()
    .AddJsonOptions(options =>
    {
        options.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter());
    });

builder.Services.AddOpenApi();

string? configuredDbPath = builder.Configuration["ShopPos:DatabasePath"];
string connectionString = !string.IsNullOrWhiteSpace(configuredDbPath)
    ? $"Data Source={configuredDbPath}"
    : builder.Configuration.GetConnectionString("DefaultConnection") ?? "Data Source=shoppos.db";

builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlite(connectionString));

builder.Services.AddSingleton<JwtTokenService>();
builder.Services.AddSingleton<LoginRateLimiter>();

string[] allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() ?? [];
builder.Services.AddCors(options =>
{
    options.AddPolicy("Portal", policy =>
    {
        if (allowedOrigins.Length > 0)
        {
            policy.WithOrigins(allowedOrigins)
                .WithHeaders("Authorization", "Content-Type")
                .WithMethods("GET", "POST", "PUT", "DELETE");
        }
    });
});

string jwtIssuer = builder.Configuration["Jwt:Issuer"] ?? "ShopPos.Api";
string jwtAudience = builder.Configuration["Jwt:Audience"] ?? "ShopPos.Clients";

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = jwtIssuer,
            ValidAudience = jwtAudience,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtKey))
        };
    });

builder.Services.AddAuthorization();

var app = builder.Build();

using (IServiceScope scope = app.Services.CreateScope())
{
    AppDbContext db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    await db.Database.MigrateAsync();
    await SeedData.InitializeAsync(db);

    int resetIdx = Array.IndexOf(args, "--reset-admin");
    if (resetIdx >= 0)
    {
        string? newPassword = resetIdx + 1 < args.Length ? args[resetIdx + 1] : null;
        string? newPin = resetIdx + 2 < args.Length ? args[resetIdx + 2] : null;

        if (string.IsNullOrWhiteSpace(newPassword) || string.IsNullOrWhiteSpace(newPin))
        {
            Console.Write("New admin password (min 8 chars): ");
            newPassword = Console.ReadLine();
            Console.Write("New admin 4-digit PIN: ");
            newPin = Console.ReadLine();
        }

        await AdminCli.ResetAdminCredentialsAsync(db, newPassword ?? string.Empty, newPin ?? string.Empty);
        Console.WriteLine("Admin password and PIN updated successfully.");
        return;
    }
}

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}
else
{
    string urls = builder.Configuration["ASPNETCORE_URLS"] ?? builder.Configuration["Urls"] ?? string.Empty;
    bool hasHttps = urls.Contains("https://", StringComparison.OrdinalIgnoreCase);
    bool hasReverseProxy = string.Equals(builder.Configuration["ReverseProxy:Enabled"], "true", StringComparison.OrdinalIgnoreCase);
    if (!hasHttps && !hasReverseProxy)
    {
        app.Logger.LogWarning(
            "Shop POS API is running in {Environment} without HTTPS or a configured reverse proxy (ReverseProxy:Enabled=true). " +
            "Place Cloudflare Tunnel or Caddy in front of 127.0.0.1:5000 so logins and JWT tokens are encrypted.",
            app.Environment.EnvironmentName);
    }
}

if (!string.IsNullOrWhiteSpace(builder.Configuration["ASPNETCORE_HTTPS_PORT"]))
{
    app.UseHttpsRedirection();
}

app.UseCors("Portal");
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/health", () => Results.Ok(new { status = "ok" })).AllowAnonymous();
app.MapControllers();
app.MapFallback("/api/{**catchall}", () => Results.NotFound(new ApiError("ENDPOINT_NOT_FOUND", "API endpoint not found.")));

app.Run();

public static class AdminCli
{
    public static async Task ResetAdminCredentialsAsync(
        AppDbContext db,
        string newPassword,
        string newPin,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(newPassword) || newPassword.Length < 8)
        {
            throw new ArgumentException("Admin password must be at least 8 characters.", nameof(newPassword));
        }

        if (string.IsNullOrWhiteSpace(newPin) || newPin.Length != 4 || !newPin.All(char.IsDigit))
        {
            throw new ArgumentException("Admin PIN must be exactly 4 digits.", nameof(newPin));
        }

        User admin = await db.Users.FirstAsync(u => u.Role == UserRole.Admin, cancellationToken);
        admin.PasswordHash = SecretHasher.Hash(newPassword);
        admin.PinHash = SecretHasher.Hash(newPin);

        db.AuditLogs.Add(new AuditLog
        {
            UserId = admin.Id,
            UserNameSnapshot = admin.DisplayName,
            Category = AuditCategory.Users,
            Action = "Admin credentials rotated",
            Detail = $"Password and PIN reset for {admin.Username} via CLI"
        });

        await db.SaveChangesAsync(cancellationToken);
    }
}

public partial class Program;
