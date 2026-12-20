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
            return BadRequest("Username is required.");
        }

        if (string.IsNullOrWhiteSpace(request.Password) && string.IsNullOrWhiteSpace(request.Pin))
        {
            return BadRequest("Password or PIN is required.");
        }

        string username = request.Username.Trim();
        if (rateLimiter.IsRateLimited(username))
        {
            return StatusCode(
                StatusCodes.Status429TooManyRequests,
                "Too many failed login attempts. Try again in 15 minutes.");
        }

        User? user = await db.Users
            .AsNoTracking()
            .FirstOrDefaultAsync(u => u.Username == username, cancellationToken);

        if (user is null || !user.IsActive)
        {
            rateLimiter.RecordFailure(username);
            return Unauthorized("Invalid credentials.");
        }

        bool valid = !string.IsNullOrWhiteSpace(request.Password)
            ? SecretHasher.Verify(request.Password, user.PasswordHash)
            : user.PinHash is not null && SecretHasher.Verify(request.Pin!, user.PinHash);

        if (!valid)
        {
            rateLimiter.RecordFailure(username);
            return Unauthorized("Invalid credentials.");
        }

        rateLimiter.Reset(username);
        (string token, DateTime expiresAt) = jwtTokenService.GenerateToken(user);
        return Ok(new LoginResponse(
            token,
            expiresAt,
            new LoginUserDto(user.Id, user.Username, user.DisplayName, user.Role)));
    }
}
