using System.Security.Claims;
using ShopPos.Api.Models;

namespace ShopPos.Api.Services;

public static class ClaimsPrincipalExtensions
{
    public static int GetUserId(this ClaimsPrincipal principal)
    {
        string? raw = principal.FindFirstValue(ClaimTypes.NameIdentifier);
        return int.TryParse(raw, out int id)
            ? id
            : throw new InvalidOperationException("Authenticated user id claim is missing.");
    }

    public static string GetDisplayName(this ClaimsPrincipal principal) =>
        principal.FindFirstValue("display_name")
        ?? principal.Identity?.Name
        ?? "Unknown";

    public static UserRole GetUserRole(this ClaimsPrincipal principal)
    {
        string? role = principal.FindFirstValue(ClaimTypes.Role);
        return Enum.TryParse<UserRole>(role, out UserRole parsed)
            ? parsed
            : throw new InvalidOperationException("Authenticated user role claim is missing.");
    }
}
