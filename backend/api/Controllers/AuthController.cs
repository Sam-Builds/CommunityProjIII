using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController(
    AppDbContext db,
    JwtTokenService jwtTokenService,
    LoginRateLimiter rateLimiter) : ControllerBase
{
    public record LoginRequest(string Username, string? Password, string? Pin);

    public record LoginUserDto(int Id, string Username, string DisplayName, UserRole Role);

    public record LoginResponse(string Token, DateTime ExpiresAt, LoginUserDto User);

    [AllowAnonymous]
    [HttpPost("login")]
    public async Task<ActionResult<LoginResponse>> Login(LoginRequest request, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Username))
        {
            return BadRequest(new ApiError("AUTH_USERNAME_REQUIRED", "Username is required."));
        }

        if (string.IsNullOrWhiteSpace(request.Password) && string.IsNullOrWhiteSpace(request.Pin))
        {
            return BadRequest(new ApiError("AUTH_SECRET_REQUIRED", "Password or PIN is required."));
        }

        string username = request.Username.Trim();
        if (rateLimiter.IsRateLimited(username))
        {
            return StatusCode(
                StatusCodes.Status429TooManyRequests,
                new ApiError("AUTH_RATE_LIMITED", "Too many failed login attempts. Try again in 15 minutes."));
        }

        User? user = await db.Users
            .AsNoTracking()
            .FirstOrDefaultAsync(u => u.Username == username, cancellationToken);

        if (user is null || !user.IsActive)
        {
            rateLimiter.RecordFailure(username);
            return Unauthorized(new ApiError("AUTH_INVALID_CREDENTIALS", "Invalid credentials."));
        }

        bool valid = !string.IsNullOrWhiteSpace(request.Password)
            ? SecretHasher.Verify(request.Password, user.PasswordHash)
            : user.PinHash is not null && SecretHasher.Verify(request.Pin!, user.PinHash);

        if (!valid)
        {
            rateLimiter.RecordFailure(username);
            return Unauthorized(new ApiError("AUTH_INVALID_CREDENTIALS", "Invalid credentials."));
        }

        rateLimiter.Reset(username);
        (string token, DateTime expiresAt) = jwtTokenService.GenerateToken(user);
        return Ok(new LoginResponse(
            token,
            expiresAt,
            new LoginUserDto(user.Id, user.Username, user.DisplayName, user.Role)));
    }
}
