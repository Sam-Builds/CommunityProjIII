using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Data;
using ShopPos.Api.Models;
using ShopPos.Api.Services;

namespace ShopPos.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/[controller]")]
public class CategoriesController(AppDbContext db) : ControllerBase
{
    public record CategoryDto(int Id, string Name, string? Description, int ProductCount);

    public record CreateCategoryRequest(string Name, string? Description = null);

    public record UpdateCategoryRequest(string Name, string? Description = null);

    [HttpGet]
    [Authorize(Roles = "Admin,Cashier,StockKeeper")]
    public async Task<ActionResult<IReadOnlyList<CategoryDto>>> GetAll(CancellationToken cancellationToken)
    {
        List<CategoryDto> categories = await db.Categories
            .AsNoTracking()
            .Where(c => c.IsActive)
            .OrderBy(c => c.Name)
            .Select(c => new CategoryDto(
                c.Id,
                c.Name,
                c.Description,
                c.Products.Count(p => p.IsActive)))
            .ToListAsync(cancellationToken);

        return Ok(categories);
    }

    [HttpPost]
    [Authorize(Roles = "Admin,StockKeeper")]
    public async Task<ActionResult<CategoryDto>> Create(
        CreateCategoryRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Name))
        {
            return BadRequest(new ApiError("CATEGORY_NAME_REQUIRED", "Category name is required."));
        }

        string name = request.Name.Trim();
        if (await db.Categories.AnyAsync(c => c.Name == name, cancellationToken))
        {
            return Conflict(new ApiError("CATEGORY_DUPLICATE", $"Category '{name}' already exists."));
        }

        var category = new Category
        {
            Name = name,
            Description = string.IsNullOrWhiteSpace(request.Description) ? null : request.Description.Trim()
        };

        db.Categories.Add(category);
        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Products,
            Action = "Category created",
            Detail = category.Name
        });

        await db.SaveChangesAsync(cancellationToken);
        return CreatedAtAction(nameof(GetAll), new { id = category.Id }, new CategoryDto(category.Id, category.Name, category.Description, 0));
    }

    [HttpPut("{id:int}")]
    [Authorize(Roles = "Admin,StockKeeper")]
    public async Task<ActionResult<CategoryDto>> Rename(
        int id,
        UpdateCategoryRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Name))
        {
            return BadRequest(new ApiError("CATEGORY_NAME_REQUIRED", "Category name is required."));
        }

        Category? category = await db.Categories.FirstOrDefaultAsync(c => c.Id == id, cancellationToken);
        if (category is null)
        {
            return NotFound(new ApiError("CATEGORY_NOT_FOUND", $"Category {id} not found."));
        }

        string newName = request.Name.Trim();
        if (await db.Categories.AnyAsync(c => c.Name == newName && c.Id != id, cancellationToken))
        {
            return Conflict(new ApiError("CATEGORY_DUPLICATE", $"Category '{newName}' already exists."));
        }

        string oldName = category.Name;
        category.Name = newName;
        if (request.Description is not null)
        {
            category.Description = string.IsNullOrWhiteSpace(request.Description) ? null : request.Description.Trim();
        }

        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Products,
            Action = "Category renamed",
            Detail = $"{oldName} -> {newName}"
        });

        await db.SaveChangesAsync(cancellationToken);
        int count = await db.Products.CountAsync(p => p.CategoryId == id && p.IsActive, cancellationToken);
        return Ok(new CategoryDto(category.Id, category.Name, category.Description, count));
    }

    [HttpDelete("{id:int}")]
    [Authorize(Roles = "Admin,StockKeeper")]
    public async Task<IActionResult> Delete(int id, CancellationToken cancellationToken)
    {
        Category? category = await db.Categories.FirstOrDefaultAsync(c => c.Id == id, cancellationToken);
        if (category is null)
        {
            return NotFound();
        }

        bool hasProducts = await db.Products.AnyAsync(p => p.CategoryId == id, cancellationToken);
        if (hasProducts)
        {
            return Conflict(new ApiError("CATEGORY_NOT_EMPTY", "Cannot delete a category that still has products."));
        }

        db.Categories.Remove(category);
        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Products,
            Action = "Category deleted",
            Detail = category.Name
        });

        await db.SaveChangesAsync(cancellationToken);
        return NoContent();
    }
}
