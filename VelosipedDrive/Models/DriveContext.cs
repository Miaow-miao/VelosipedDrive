using System.Data.Entity;

namespace VelosipedDrive.Models
{
    public class DriveContext : DbContext
    {
        public DriveContext() : base("name=DriveContext")
        {
        }

        public DbSet<UserRole> Roles { get; set; }
        public DbSet<AppUser> Users { get; set; }
        public DbSet<Supplier> Suppliers { get; set; }
        public DbSet<Manufacturer> Manufacturers { get; set; }
        public DbSet<Category> Categories { get; set; }
        public DbSet<Product> Products { get; set; }
        public DbSet<PickupPoint> PickupPoints { get; set; }
        public DbSet<Order> Orders { get; set; }
        public DbSet<OrderItem> OrderItems { get; set; }

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            modelBuilder.Entity<Product>().Property(p => p.Price).HasPrecision(12, 2);
            modelBuilder.Entity<Order>()
                .HasRequired(o => o.Customer)
                .WithMany()
                .HasForeignKey(o => o.CustomerId)
                .WillCascadeOnDelete(false);
            modelBuilder.Entity<Order>()
                .HasRequired(o => o.PickupPoint)
                .WithMany(p => p.Orders)
                .HasForeignKey(o => o.PickupPointId)
                .WillCascadeOnDelete(false);
            modelBuilder.Entity<OrderItem>()
                .HasRequired(i => i.Order)
                .WithMany(o => o.Items)
                .HasForeignKey(i => i.OrderId)
                .WillCascadeOnDelete(true);
            modelBuilder.Entity<OrderItem>()
                .HasRequired(i => i.Product)
                .WithMany()
                .HasForeignKey(i => i.ProductId)
                .WillCascadeOnDelete(false);
            base.OnModelCreating(modelBuilder);
        }
    }
}
