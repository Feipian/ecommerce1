// Data/EcommerceDbContext.cs
using EcommerceWebAPI.Models;
using Microsoft.EntityFrameworkCore;

public class EcommerceDbContext : DbContext
{
    public EcommerceDbContext(DbContextOptions<EcommerceDbContext> options) : base(options) { }

    public DbSet<User> Users { get; set; }
    public DbSet<Address> Addresses { get; set; }
    public DbSet<Category> Categories { get; set; }
    public DbSet<Product> Products { get; set; }
    public DbSet<ProductInventory> ProductInventories { get; set; }
    public DbSet<ProductAttribute> ProductAttributes { get; set; }
    public DbSet<ProductImage> ProductImages { get; set; }
    public DbSet<Cart> Carts { get; set; }
    public DbSet<CartItem> CartItems { get; set; }
    public DbSet<Order> Orders { get; set; }
    public DbSet<OrderItem> OrderItems { get; set; }
    public DbSet<OrderStatusHistory> OrderStatusHistories { get; set; }
    public DbSet<Review> Reviews { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // User configuration
        modelBuilder.Entity<User>(entity =>
        {
            entity.HasKey(u => u.Id);
            entity.HasIndex(u => u.Email).IsUnique();
            entity.Property(u => u.Email).IsRequired().HasMaxLength(255);
            entity.Property(u => u.PasswordHash).IsRequired().HasMaxLength(255);
            entity.Property(u => u.FirstName).HasMaxLength(100);
            entity.Property(u => u.LastName).HasMaxLength(100);
            entity.Property(u => u.CreatedAt).HasDefaultValueSql("GETDATE()");
            entity.Property(u => u.UpdatedAt).HasDefaultValueSql("GETDATE()");
            entity.Property(u => u.IsActive).HasDefaultValue(true);
        });

        // Address configuration
        modelBuilder.Entity<Address>(entity =>
        {
            entity.HasKey(a => a.Id);
            entity.HasOne(a => a.User)
                  .WithMany(u => u.Addresses)
                  .HasForeignKey(a => a.UserId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.Property(a => a.AddressType).HasMaxLength(20).HasDefaultValue("shipping");
            entity.Property(a => a.StreetAddress).HasMaxLength(255);
            entity.Property(a => a.City).HasMaxLength(100);
            entity.Property(a => a.State).HasMaxLength(100);
            entity.Property(a => a.Country).HasMaxLength(100);
            entity.Property(a => a.ZipCode).HasMaxLength(20);
            entity.Property(a => a.IsDefault).HasDefaultValue(false);
            entity.Property(a => a.CreatedAt).HasDefaultValueSql("GETDATE()");
        });

        // Category configuration
        modelBuilder.Entity<Category>(entity =>
        {
            entity.HasKey(c => c.Id);
            entity.HasIndex(c => c.Slug).IsUnique();

            entity.HasOne(c => c.Parent)
                  .WithMany(c => c.SubCategories)
                  .HasForeignKey(c => c.ParentId)
                  .OnDelete(DeleteBehavior.Restrict); // Prevent circular deletion

            entity.Property(c => c.Name).IsRequired().HasMaxLength(100);
            entity.Property(c => c.Slug).IsRequired().HasMaxLength(100);
            entity.Property(c => c.IsActive).HasDefaultValue(true);
        });

        // Product configuration
        modelBuilder.Entity<Product>(entity =>
        {
            entity.HasKey(p => p.Id);
            entity.HasIndex(p => p.SKU).IsUnique();

            entity.HasOne(p => p.Category)
                  .WithMany(c => c.Products)
                  .HasForeignKey(p => p.CategoryId);

            entity.Property(p => p.Name).IsRequired().HasMaxLength(255);
            entity.Property(p => p.SKU).IsRequired().HasMaxLength(100);
            entity.Property(p => p.Price).HasColumnType("decimal(10,2)");
            entity.Property(p => p.ComparePrice).HasColumnType("decimal(10,2)");
            entity.Property(p => p.CostPrice).HasColumnType("decimal(10,2)");
            entity.Property(p => p.IsActive).HasDefaultValue(true);
            entity.Property(p => p.InventoryTracking).HasDefaultValue(true);
            entity.Property(p => p.CreatedAt).HasDefaultValueSql("GETDATE()");
            entity.Property(p => p.UpdatedAt).HasDefaultValueSql("GETDATE()");
        });

        // ProductInventory configuration
        modelBuilder.Entity<ProductInventory>(entity =>
        {
            entity.HasKey(pi => pi.Id);
            entity.HasOne(pi => pi.Product)
                  .WithOne(p => p.Inventory)
                  .HasForeignKey<ProductInventory>(pi => pi.ProductId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.Property(pi => pi.Quantity).HasDefaultValue(0);
            entity.Property(pi => pi.LowStockThreshold).HasDefaultValue(5);
            entity.Property(pi => pi.UpdatedAt).HasDefaultValueSql("GETDATE()");

            entity.HasCheckConstraint("CK_ProductInventory_Quantity", "[Quantity] >= 0");
        });

        // ProductAttribute configuration
        modelBuilder.Entity<ProductAttribute>(entity =>
        {
            entity.HasKey(pa => pa.Id);
            entity.HasOne(pa => pa.Product)
                  .WithMany(p => p.Attributes)
                  .HasForeignKey(pa => pa.ProductId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.Property(pa => pa.AttributeName).IsRequired().HasMaxLength(100);
            entity.Property(pa => pa.AttributeValue).IsRequired().HasMaxLength(100);
        });

        // ProductImage configuration
        modelBuilder.Entity<ProductImage>(entity =>
        {
            entity.HasKey(pi => pi.Id);
            entity.HasOne(pi => pi.Product)
                  .WithMany(p => p.Images)
                  .HasForeignKey(pi => pi.ProductId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.Property(pi => pi.ImageUrl).IsRequired().HasMaxLength(500);
            entity.Property(pi => pi.AltText).HasMaxLength(255);
            entity.Property(pi => pi.SortOrder).HasDefaultValue(0);
        });

        // Cart configuration
        modelBuilder.Entity<Cart>(entity =>
        {
            entity.HasKey(c => c.Id);
            entity.HasOne(c => c.User)
                  .WithMany(u => u.Carts)
                  .HasForeignKey(c => c.UserId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.Property(c => c.SessionId).HasMaxLength(100);
            entity.Property(c => c.CreatedAt).HasDefaultValueSql("GETDATE()");
            entity.Property(c => c.UpdatedAt).HasDefaultValueSql("GETDATE()");
        });

        // CartItem configuration
        modelBuilder.Entity<CartItem>(entity =>
        {
            entity.HasKey(ci => ci.Id);
            entity.HasOne(ci => ci.Cart)
                  .WithMany(c => c.Items)
                  .HasForeignKey(ci => ci.CartId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.HasOne(ci => ci.Product)
                  .WithMany(p => p.CartItems)
                  .HasForeignKey(ci => ci.ProductId);

            entity.Property(ci => ci.Quantity).IsRequired();
            entity.Property(ci => ci.Price).HasColumnType("decimal(10,2)");
            entity.Property(ci => ci.CreatedAt).HasDefaultValueSql("GETDATE()");

            entity.HasCheckConstraint("CK_CartItem_Quantity", "[Quantity] > 0");
        });

        // Order configuration
        modelBuilder.Entity<Order>(entity =>
        {
            entity.HasKey(o => o.Id);
            entity.HasIndex(o => o.OrderNumber).IsUnique();

            entity.HasOne(o => o.User)
                  .WithMany(u => u.Orders)
                  .HasForeignKey(o => o.UserId);

            entity.HasOne(o => o.ShippingAddress)
                  .WithMany(a => a.ShippingOrders)
                  .HasForeignKey(o => o.ShippingAddressId)
                  .OnDelete(DeleteBehavior.Restrict);

            entity.HasOne(o => o.BillingAddress)
                  .WithMany(a => a.BillingOrders)
                  .HasForeignKey(o => o.BillingAddressId)
                  .OnDelete(DeleteBehavior.Restrict);

            entity.Property(o => o.OrderNumber).IsRequired().HasMaxLength(50);
            entity.Property(o => o.Status).HasMaxLength(50).HasDefaultValue("pending");
            entity.Property(o => o.Subtotal).HasColumnType("decimal(10,2)");
            entity.Property(o => o.TaxAmount).HasColumnType("decimal(10,2)").HasDefaultValue(0);
            entity.Property(o => o.ShippingAmount).HasColumnType("decimal(10,2)").HasDefaultValue(0);
            entity.Property(o => o.DiscountAmount).HasColumnType("decimal(10,2)").HasDefaultValue(0);
            entity.Property(o => o.TotalAmount).HasColumnType("decimal(10,2)");
            entity.Property(o => o.PaymentMethod).HasMaxLength(50);
            entity.Property(o => o.PaymentStatus).HasMaxLength(50).HasDefaultValue("pending");
            entity.Property(o => o.CreatedAt).HasDefaultValueSql("GETDATE()");
            entity.Property(o => o.UpdatedAt).HasDefaultValueSql("GETDATE()");
        });

        // OrderItem configuration
        modelBuilder.Entity<OrderItem>(entity =>
        {
            entity.HasKey(oi => oi.Id);
            entity.HasOne(oi => oi.Order)
                  .WithMany(o => o.OrderItems)
                  .HasForeignKey(oi => oi.OrderId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.HasOne(oi => oi.Product)
                  .WithMany(p => p.OrderItems)
                  .HasForeignKey(oi => oi.ProductId);

            entity.Property(oi => oi.ProductName).IsRequired().HasMaxLength(255);
            entity.Property(oi => oi.ProductSku).IsRequired().HasMaxLength(100);
            entity.Property(oi => oi.UnitPrice).HasColumnType("decimal(10,2)");
            entity.Property(oi => oi.TotalPrice).HasColumnType("decimal(10,2)");
        });

        // OrderStatusHistory configuration
        modelBuilder.Entity<OrderStatusHistory>(entity =>
        {
            entity.HasKey(osh => osh.Id);
            entity.HasOne(osh => osh.Order)
                  .WithMany(o => o.StatusHistory)
                  .HasForeignKey(osh => osh.OrderId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.Property(osh => osh.Status).IsRequired().HasMaxLength(50);
            entity.Property(osh => osh.CreatedAt).HasDefaultValueSql("GETDATE()");
        });

        // Review configuration
        modelBuilder.Entity<Review>(entity =>
        {
            entity.HasKey(r => r.Id);
            entity.HasOne(r => r.Product)
                  .WithMany(p => p.Reviews)
                  .HasForeignKey(r => r.ProductId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.HasOne(r => r.User)
                  .WithMany(u => u.Reviews)
                  .HasForeignKey(r => r.UserId)
                  .OnDelete(DeleteBehavior.Cascade); // ON DELETE CASCADE

            entity.Property(r => r.Title).HasMaxLength(255);
            entity.Property(r => r.IsApproved).HasDefaultValue(false);
            entity.Property(r => r.CreatedAt).HasDefaultValueSql("GETDATE()");

            entity.HasCheckConstraint("CK_Review_Rating", "[Rating] >= 1 AND [Rating] <= 5");
        });
    }
}

