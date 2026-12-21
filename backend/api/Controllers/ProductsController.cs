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
public class ProductsController(AppDbContext db) : ControllerBase
{
    public record ProductDto(
        int Id,
        string Name,
        string Sku,
        string? Barcode,
        int CategoryId,
        string CategoryName,
        long? CostPricePaise,
        long? SellPricePaise,
        decimal TaxRatePercent,
        int StockQuantity,
        int LowStockThreshold,
        StockStatus Status,
        string? Description,
        bool IsActive);

    public record CreateProductRequest(
        string Name,
        string Sku,
        string? Barcode,
        int CategoryId,
        long CostPricePaise,
        long SellPricePaise,
        decimal TaxRatePercent,
        int OpeningStock,
        int LowStockThreshold = 10,
        string? Description = null);

    public record UpdateProductRequest(
        string Name,
        string Sku,
        string? Barcode,
        int CategoryId,
        long CostPricePaise,
        long SellPricePaise,
        decimal TaxRatePercent,
        int LowStockThreshold,
        string? Description,
        bool IsActive);

    [HttpGet]
    [Authorize(Roles = "Admin,Cashier,StockKeeper")]
    public async Task<ActionResult<IReadOnlyList<ProductDto>>> GetAll(
        [FromQuery] string? search,
        [FromQuery] int? categoryId,
        [FromQuery] bool includeInactive = false,
        CancellationToken cancellationToken = default)
    {
        IQueryable<Product> query = db.Products
            .AsNoTracking()
            .Include(p => p.Category);

        if (!includeInactive)
        {
            query = query.Where(p => p.IsActive);
        }

        if (categoryId.HasValue)
        {
            query = query.Where(p => p.CategoryId == categoryId.Value);
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            string term = search.Trim().ToLower();
            query = query.Where(p =>
                p.Name.ToLower().Contains(term) ||
                p.Sku.ToLower().Contains(term) ||
                (p.Barcode != null && p.Barcode.ToLower().Contains(term)));
        }

        List<Product> products = await query
            .OrderBy(p => p.Name)
            .ToListAsync(cancellationToken);

        bool hidePrices = User.GetUserRole() == UserRole.StockKeeper;
        return Ok(products.Select(p => ToDto(p, hidePrices)).ToList());
    }

    [HttpGet("barcode/{barcode}")]
    [Authorize(Roles = "Admin,Cashier,StockKeeper")]
    public async Task<ActionResult<ProductDto>> GetByBarcode(string barcode, CancellationToken cancellationToken)
    {
        string code = barcode.Trim();
        Product? product = await db.Products
            .AsNoTracking()
            .Include(p => p.Category)
            .FirstOrDefaultAsync(p => p.Barcode == code && p.IsActive, cancellationToken);

        if (product is null)
        {
            return NotFound();
        }

        return Ok(ToDto(product, User.GetUserRole() == UserRole.StockKeeper));
    }

    [HttpGet("low-stock")]
    [Authorize(Roles = "Admin,StockKeeper")]
    public async Task<ActionResult<IReadOnlyList<ProductDto>>> GetLowStock(CancellationToken cancellationToken)
    {
        List<Product> products = await db.Products
            .AsNoTracking()
            .Include(p => p.Category)
            .Where(p => p.IsActive && p.StockQuantity <= p.LowStockThreshold)
            .OrderBy(p => p.StockQuantity)
            .ThenBy(p => p.Name)
            .ToListAsync(cancellationToken);

        bool hidePrices = User.GetUserRole() == UserRole.StockKeeper;
        return Ok(products.Select(p => ToDto(p, hidePrices)).ToList());
    }

    [HttpGet("{id:int}")]
    [Authorize(Roles = "Admin,Cashier,StockKeeper")]
    public async Task<ActionResult<ProductDto>> GetById(int id, CancellationToken cancellationToken)
    {
        Product? product = await db.Products
            .AsNoTracking()
            .Include(p => p.Category)
            .FirstOrDefaultAsync(p => p.Id == id, cancellationToken);

        if (product is null)
        {
            return NotFound();
        }

        return Ok(ToDto(product, User.GetUserRole() == UserRole.StockKeeper));
    }

    [HttpPost]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<ProductDto>> Create(
        CreateProductRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Name) || string.IsNullOrWhiteSpace(request.Sku))
        {
            return BadRequest(new ApiError("PRODUCT_NAME_SKU_REQUIRED", "Product name and SKU are required."));
        }

        if (request.CostPricePaise < 0 || request.SellPricePaise < 0 || request.OpeningStock < 0)
        {
            return BadRequest(new ApiError("PRODUCT_NEGATIVE_VALUES", "Prices and opening stock cannot be negative."));
        }

        bool categoryExists = await db.Categories.AnyAsync(c => c.Id == request.CategoryId, cancellationToken);
        if (!categoryExists)
        {
            return BadRequest(new ApiError("CATEGORY_NOT_FOUND", $"Category {request.CategoryId} does not exist."));
        }

        string sku = request.Sku.Trim();
        if (await db.Products.AnyAsync(p => p.Sku == sku, cancellationToken))
        {
            return Conflict(new ApiError("PRODUCT_DUPLICATE_SKU", $"A product with SKU '{sku}' already exists."));
        }

        string? barcode = string.IsNullOrWhiteSpace(request.Barcode) ? null : request.Barcode.Trim();
        if (barcode is not null && await db.Products.AnyAsync(p => p.Barcode == barcode, cancellationToken))
        {
            return Conflict(new ApiError("PRODUCT_DUPLICATE_BARCODE", $"A product with barcode '{barcode}' already exists."));
        }

        var product = new Product
        {
            Name = request.Name.Trim(),
            Sku = sku,
            Barcode = barcode,
            CategoryId = request.CategoryId,
            CostPricePaise = request.CostPricePaise,
            SellPricePaise = request.SellPricePaise,
            TaxRatePercent = request.TaxRatePercent,
            StockQuantity = request.OpeningStock,
            LowStockThreshold = request.LowStockThreshold,
            Description = string.IsNullOrWhiteSpace(request.Description) ? null : request.Description.Trim()
        };

        db.Products.Add(product);
        await db.SaveChangesAsync(cancellationToken);

        int userId = User.GetUserId();
        string userName = User.GetDisplayName();

        if (product.StockQuantity > 0)
        {
            db.StockMovements.Add(new StockMovement
            {
                ProductId = product.Id,
                UserId = userId,
                Type = StockMovementType.In,
                Quantity = product.StockQuantity,
                BalanceAfter = product.StockQuantity,
                Reason = StockMovementReason.OpeningStock,
                Note = "Opening stock on product creation"
            });
        }

        db.AuditLogs.Add(new AuditLog
        {
            UserId = userId,
            UserNameSnapshot = userName,
            Category = AuditCategory.Products,
            Action = "Product created",
            Detail = $"{product.Name} (SKU {product.Sku})"
        });

        await db.SaveChangesAsync(cancellationToken);

        await db.Entry(product).Reference(p => p.Category).LoadAsync(cancellationToken);
        return CreatedAtAction(nameof(GetById), new { id = product.Id }, ToDto(product, hidePrices: false));
    }

    [HttpPut("{id:int}")]
    [Authorize(Roles = "Admin")]
    public async Task<ActionResult<ProductDto>> Update(
        int id,
        UpdateProductRequest request,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(request.Name) || string.IsNullOrWhiteSpace(request.Sku))
        {
            return BadRequest(new ApiError("PRODUCT_NAME_SKU_REQUIRED", "Product name and SKU are required."));
        }

        if (request.CostPricePaise < 0 || request.SellPricePaise < 0 || request.LowStockThreshold < 0)
        {
            return BadRequest(new ApiError("PRODUCT_NEGATIVE_VALUES", "Prices and low-stock threshold cannot be negative."));
        }

        Product? product = await db.Products.FirstOrDefaultAsync(p => p.Id == id, cancellationToken);
        if (product is null)
        {
            return NotFound(new ApiError("PRODUCT_NOT_FOUND", $"Product {id} not found."));
        }

        bool categoryExists = await db.Categories.AnyAsync(c => c.Id == request.CategoryId, cancellationToken);
        if (!categoryExists)
        {
            return BadRequest(new ApiError("CATEGORY_NOT_FOUND", $"Category {request.CategoryId} does not exist."));
        }

        string sku = request.Sku.Trim();
        if (await db.Products.AnyAsync(p => p.Sku == sku && p.Id != id, cancellationToken))
        {
            return Conflict(new ApiError("PRODUCT_DUPLICATE_SKU", $"A product with SKU '{sku}' already exists."));
        }

        string? barcode = string.IsNullOrWhiteSpace(request.Barcode) ? null : request.Barcode.Trim();
        if (barcode is not null && await db.Products.AnyAsync(p => p.Barcode == barcode && p.Id != id, cancellationToken))
        {
            return Conflict(new ApiError("PRODUCT_DUPLICATE_BARCODE", $"A product with barcode '{barcode}' already exists."));
        }

        long oldCost = product.CostPricePaise;
        long oldSell = product.SellPricePaise;

        product.Name = request.Name.Trim();
        product.Sku = sku;
        product.Barcode = barcode;
        product.CategoryId = request.CategoryId;
        product.CostPricePaise = request.CostPricePaise;
        product.SellPricePaise = request.SellPricePaise;
        product.TaxRatePercent = request.TaxRatePercent;
        product.LowStockThreshold = request.LowStockThreshold;
        product.Description = string.IsNullOrWhiteSpace(request.Description) ? null : request.Description.Trim();
        product.IsActive = request.IsActive;
        product.UpdatedAt = DateTime.UtcNow;

        int userId = User.GetUserId();
        string userName = User.GetDisplayName();

        if (oldCost != product.CostPricePaise || oldSell != product.SellPricePaise)
        {
            db.AuditLogs.Add(new AuditLog
            {
                UserId = userId,
                UserNameSnapshot = userName,
                Category = AuditCategory.Prices,
                Action = "Price changed",
                Detail = $"{product.Name}: sell {oldSell} -> {product.SellPricePaise} paise, cost {oldCost} -> {product.CostPricePaise} paise"
            });
        }
        else
        {
            db.AuditLogs.Add(new AuditLog
            {
                UserId = userId,
                UserNameSnapshot = userName,
                Category = AuditCategory.Products,
                Action = "Product updated",
                Detail = $"{product.Name} (SKU {product.Sku})"
            });
        }

        await db.SaveChangesAsync(cancellationToken);
        await db.Entry(product).Reference(p => p.Category).LoadAsync(cancellationToken);
        return Ok(ToDto(product, hidePrices: false));
    }

    [HttpDelete("{id:int}")]
    [Authorize(Roles = "Admin")]
    public async Task<IActionResult> Deactivate(int id, CancellationToken cancellationToken)
    {
        Product? product = await db.Products.FirstOrDefaultAsync(p => p.Id == id, cancellationToken);
        if (product is null)
        {
            return NotFound();
        }

        if (!product.IsActive)
        {
            return NoContent();
        }

        product.IsActive = false;
        product.UpdatedAt = DateTime.UtcNow;

        db.AuditLogs.Add(new AuditLog
        {
            UserId = User.GetUserId(),
            UserNameSnapshot = User.GetDisplayName(),
            Category = AuditCategory.Products,
            Action = "Product deactivated",
            Detail = $"{product.Name} (SKU {product.Sku})"
        });

        await db.SaveChangesAsync(cancellationToken);
        return NoContent();
    }

    private static ProductDto ToDto(Product p, bool hidePrices) => new(
        p.Id,
        p.Name,
        p.Sku,
        p.Barcode,
        p.CategoryId,
        p.Category?.Name ?? string.Empty,
        hidePrices ? null : p.CostPricePaise,
        hidePrices ? null : p.SellPricePaise,
        p.TaxRatePercent,
        p.StockQuantity,
        p.LowStockThreshold,
        p.Status,
        p.Description,
        p.IsActive);
}
