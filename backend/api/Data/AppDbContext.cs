using Microsoft.EntityFrameworkCore;
using ShopPos.Api.Models;

namespace ShopPos.Api.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<Category> Categories => Set<Category>();
    public DbSet<Product> Products => Set<Product>();
    public DbSet<User> Users => Set<User>();
    public DbSet<Sale> Sales => Set<Sale>();
    public DbSet<SaleLine> SaleLines => Set<SaleLine>();
    public DbSet<StockMovement> StockMovements => Set<StockMovement>();
    public DbSet<AuditLog> AuditLogs => Set<AuditLog>();
    public DbSet<ShopSettings> ShopSettings => Set<ShopSettings>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<Category>(entity =>
        {
            entity.Property(c => c.Name).HasMaxLength(100).IsRequired();
            entity.Property(c => c.Description).HasMaxLength(500);
            entity.HasIndex(c => c.Name).IsUnique();
        });

        modelBuilder.Entity<Product>(entity =>
        {
            entity.Property(p => p.Name).HasMaxLength(200).IsRequired();
            entity.Property(p => p.Sku).HasMaxLength(64).IsRequired();
            entity.Property(p => p.Barcode).HasMaxLength(64);
            entity.Property(p => p.Description).HasMaxLength(500);
            entity.Property(p => p.TaxRatePercent).HasPrecision(5, 2);

            entity.HasIndex(p => p.Sku).IsUnique();
            entity.HasIndex(p => p.Barcode)
                .IsUnique()
                .HasFilter("\"Barcode\" IS NOT NULL");

            entity.HasOne(p => p.Category)
                .WithMany(c => c.Products)
                .HasForeignKey(p => p.CategoryId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<User>(entity =>
        {
            entity.Property(u => u.Username).HasMaxLength(64).IsRequired();
            entity.Property(u => u.DisplayName).HasMaxLength(120).IsRequired();
            entity.Property(u => u.PasswordHash).HasMaxLength(256).IsRequired();
            entity.Property(u => u.PinHash).HasMaxLength(256);

            entity.HasIndex(u => u.Username).IsUnique();
        });

        modelBuilder.Entity<Sale>(entity =>
        {
            entity.Property(s => s.BillNumber).HasMaxLength(32).IsRequired();
            entity.Property(s => s.VoidReason).HasMaxLength(500);

            entity.HasIndex(s => s.BillNumber).IsUnique();

            entity.HasOne(s => s.Cashier)
                .WithMany()
                .HasForeignKey(s => s.CashierId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<SaleLine>(entity =>
        {
            entity.Property(i => i.ProductNameSnapshot).HasMaxLength(200).IsRequired();
            entity.Property(i => i.TaxRatePercent).HasPrecision(5, 2);

            entity.HasOne(i => i.Sale)
                .WithMany(s => s.Lines)
                .HasForeignKey(i => i.SaleId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasOne(i => i.Product)
                .WithMany()
                .HasForeignKey(i => i.ProductId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<StockMovement>(entity =>
        {
            entity.Property(m => m.Note).HasMaxLength(500);

            entity.HasOne(m => m.Product)
                .WithMany()
                .HasForeignKey(m => m.ProductId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasOne(m => m.User)
                .WithMany()
                .HasForeignKey(m => m.UserId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        modelBuilder.Entity<AuditLog>(entity =>
        {
            entity.Property(a => a.UserNameSnapshot).HasMaxLength(120).IsRequired();
            entity.Property(a => a.Action).HasMaxLength(120).IsRequired();
            entity.Property(a => a.Detail).HasMaxLength(500).IsRequired();

            entity.HasOne(a => a.User)
                .WithMany()
                .HasForeignKey(a => a.UserId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        modelBuilder.Entity<ShopSettings>(entity =>
        {
            entity.Property(s => s.ShopName).HasMaxLength(160).IsRequired();
            entity.Property(s => s.Address).HasMaxLength(400);
            entity.Property(s => s.CurrencyCode).HasMaxLength(12).IsRequired();
            entity.Property(s => s.ReceiptFooter).HasMaxLength(300);
            entity.Property(s => s.TaxRatePercent).HasPrecision(5, 2);
        });
    }
}
