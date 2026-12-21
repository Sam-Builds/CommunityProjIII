using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Controllers;

[ApiController]
[Authorize(Roles = "Admin")]
[Route("api/[controller]")]
public class UsersController(AppDbContext db) : ControllerBase
{
    public record UserDto(
        int Id,
        string Username,
        string DisplayName,
        UserRole Role,
        bool IsActive,
        DateTime CreatedAt);

    public record CreateUserRequest(
        string Username,
        string DisplayName,
        UserRole Role,
        string Password,
        string? Pin = null);

    public record ChangeRoleRequest(UserRole Role);

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<UserDto>>> GetAll(CancellationToken cancellationToken)
    {
        List<UserDto> users = await db.Users
            .AsNoTracking()
            .OrderBy(u => u.Username)
            .Select(u => new UserDto(u.Id, u.Username, u.DisplayName, u.Role, u.IsActive, u.CreatedAt))
            .ToListAsync(cancellationToken);

        return Ok(users);
    }

    [HttpPost]
    public async Task<ActionResult<UserDto>> Create(
        CreateUserRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Username) ||
            string.IsNullOrWhiteSpace(request.DisplayName) ||
            string.IsNullOrWhiteSpace(request.Password))
        {
            return BadRequest(new ApiError("USER_FIELDS_REQUIRED", "Username, display name, and password are required."));
        }

        string username = request.Username.Trim();
        if (await db.Users.AnyAsync(u => u.Username == username, cancellationToken))
        {
            return Conflict(new ApiError("USER_DUPLICATE_USERNAME", $"Username '{username}' is already taken."));
        }

        var user = new User
        {
            Username = username,
            DisplayName = request.DisplayName.Trim(),
            Role = request.Role,
            PasswordHash = SecretHasher.Hash(request.Password),
            PinHash = string.IsNullOrWhiteSpace(request.Pin) ? null : SecretHasher.Hash(request.Pin.Trim())
        };

        db.Users.Add(user);
        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Users,
            Action = "User created",
            Detail = $"{user.Username} ({user.Role})"
        });

        await db.SaveChangesAsync(cancellationToken);
        return CreatedAtAction(
            nameof(GetAll),
            new { id = user.Id },
            new UserDto(user.Id, user.Username, user.DisplayName, user.Role, user.IsActive, user.CreatedAt));
    }

    [HttpPut("{id:int}/role")]
    public async Task<ActionResult<UserDto>> ChangeRole(
        int id,
        ChangeRoleRequest request,
        CancellationToken cancellationToken)
    {
        User? user = await db.Users.FirstOrDefaultAsync(u => u.Id == id, cancellationToken);
        if (user is null)
        {
            return NotFound();
        }

        UserRole oldRole = user.Role;
        user.Role = request.Role;

        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Users,
            Action = "User role changed",
            Detail = $"{user.Username}: {oldRole} -> {user.Role}"
        });

        await db.SaveChangesAsync(cancellationToken);
        return Ok(new UserDto(user.Id, user.Username, user.DisplayName, user.Role, user.IsActive, user.CreatedAt));
    }

    [HttpPut("{id:int}/deactivate")]
    public async Task<IActionResult> Deactivate(int id, CancellationToken cancellationToken)
    {
        User? user = await db.Users.FirstOrDefaultAsync(u => u.Id == id, cancellationToken);
        if (user is null)
        {
            return NotFound();
        }

        if (id == User.GetUserId())
        {
            return BadRequest(new ApiError("USER_CANNOT_DEACTIVATE_SELF", "You cannot deactivate your own account."));
        }

        user.IsActive = false;
        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Users,
            Action = "User deactivated",
            Detail = user.Username
        });

        await db.SaveChangesAsync(cancellationToken);
        return NoContent();
    }
}
