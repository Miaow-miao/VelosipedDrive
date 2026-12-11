using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace VelosipedDrive.Models
{
    [Table("Roles")]
    public class UserRole
    {
        public UserRole()
        {
            Users = new HashSet<AppUser>();
        }

        [Key]
        public int RoleId { get; set; }
        [Required, StringLength(50)]
        public string RoleName { get; set; }
        public virtual ICollection<AppUser> Users { get; set; }
    }

    [Table("Users")]
    public class AppUser
    {
        [Key]
        public int UserId { get; set; }
        [Required, StringLength(150)]
        public string FullName { get; set; }
        [Required, StringLength(150)]
        public string Login { get; set; }
        [Required, StringLength(100)]
        public string Password { get; set; }
        public int RoleId { get; set; }
        public virtual UserRole Role { get; set; }
    }

    [Table("Suppliers")]
    public class Supplier
    {
        public Supplier()
        {
            Products = new HashSet<Product>();
        }
        [Key]
        public int SupplierId { get; set; }
        [Required, StringLength(100)]
        public string SupplierName { get; set; }
        public virtual ICollection<Product> Products { get; set; }
    }

    [Table("Manufacturers")]
    public class Manufacturer
    {
        public Manufacturer()
        {
            Products = new HashSet<Product>();
        }
        [Key]
        public int ManufacturerId { get; set; }
        [Required, StringLength(100)]
        public string ManufacturerName { get; set; }
        public virtual ICollection<Product> Products { get; set; }
    }

    [Table("Categories")]
    public class Category
    {
        public Category()
        {
            Products = new HashSet<Product>();
        }
        [Key]
        public int CategoryId { get; set; }
        [Required, StringLength(150)]
        public string CategoryName { get; set; }
        public virtual ICollection<Product> Products { get; set; }
    }

    [Table("Products")]
    public class Product
    {
        [Key]
        public int ProductId { get; set; }
        [Required, StringLength(30)]
        public string Article { get; set; }
        [Required, StringLength(300)]
        public string ProductName { get; set; }
        [Required, StringLength(30)]
        public string Unit { get; set; }
        public decimal Price { get; set; }
        public int SupplierId { get; set; }
        public int ManufacturerId { get; set; }
        public int CategoryId { get; set; }
        public int Discount { get; set; }
        public int StockQuantity { get; set; }
        public string Description { get; set; }
        [StringLength(500)]
        public string PhotoPath { get; set; }
        public virtual Supplier Supplier { get; set; }
        public virtual Manufacturer Manufacturer { get; set; }
        public virtual Category Category { get; set; }

        [NotMapped]
        public decimal DiscountedPrice
        {
            get { return Price * (100 - Discount) / 100; }
        }
        [NotMapped]
        public string DiscountText
        {
            get { return Discount + "%"; }
        }
        [NotMapped]
        public bool HasHighDiscount
        {
            get { return Discount > 15; }
        }
    }

    [Table("PickupPoints")]
    public class PickupPoint
    {
        public PickupPoint()
        {
            Orders = new HashSet<Order>();
        }
        [Key]
        public int PickupPointId { get; set; }
        [Required, StringLength(250)]
        public string Address { get; set; }
        public virtual ICollection<Order> Orders { get; set; }
    }

    [Table("Orders")]
    public class Order
    {
        public Order()
        {
            Items = new HashSet<OrderItem>();
        }
        [Key]
        public int OrderId { get; set; }
        public DateTime? OrderDate { get; set; }
        public DateTime? DeliveryDate { get; set; }
        public int PickupPointId { get; set; }
        public int CustomerId { get; set; }
        public int PickupCode { get; set; }
        [Required, StringLength(50)]
        public string Status { get; set; }
        public virtual PickupPoint PickupPoint { get; set; }
        public virtual AppUser Customer { get; set; }
        public virtual ICollection<OrderItem> Items { get; set; }
    }

    [Table("OrderItems")]
    public class OrderItem
    {
        [Key]
        public int OrderItemId { get; set; }
        public int OrderId { get; set; }
        public int ProductId { get; set; }
        public int Quantity { get; set; }
        public virtual Order Order { get; set; }
        public virtual Product Product { get; set; }
    }
}
