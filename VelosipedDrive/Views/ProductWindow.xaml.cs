using System;
using System.Data.Entity;
using System.Linq;
using System.Windows;
using VelosipedDrive.Models;

namespace VelosipedDrive.Views
{
    public partial class ProductWindow : Window
    {
        private readonly Product originalProduct;

        public int SelectedSupplierId { get; private set; }
        public int SelectedManufacturerId { get; private set; }
        public int SelectedCategoryId { get; private set; }

        public ProductWindow(Product product)
        {
            InitializeComponent();
            originalProduct = product;
            TitleText.Text = product.ProductId == 0 ? "Добавление товара" : "Редактирование товара";

            try
            {
                using (DriveContext db = new DriveContext())
                {
                    SupplierBox.ItemsSource = db.Suppliers.OrderBy(s => s.SupplierName).ToList();
                    ManufacturerBox.ItemsSource = db.Manufacturers.OrderBy(m => m.ManufacturerName).ToList();
                    CategoryBox.ItemsSource = db.Categories.OrderBy(c => c.CategoryName).ToList();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить справочники. Проверьте подключение к базе данных.\n" + ex.Message);
            }

            ArticleBox.Text = product.Article ?? "";
            NameBox.Text = product.ProductName ?? "";
            UnitBox.Text = product.Unit ?? "шт.";
            PriceBox.Text = product.Price.ToString(System.Globalization.CultureInfo.CurrentCulture);
            DiscountBox.Text = product.Discount.ToString();
            StockBox.Text = product.StockQuantity.ToString();
            DescriptionBox.Text = product.Description ?? "";
            PhotoBox.Text = product.PhotoPath ?? "путь к фото";

            if (product.SupplierId > 0) SupplierBox.SelectedValue = product.SupplierId;
            if (product.ManufacturerId > 0) ManufacturerBox.SelectedValue = product.ManufacturerId;
            if (product.CategoryId > 0) CategoryBox.SelectedValue = product.CategoryId;
        }

        public void CopyTo(Product product)
        {
            product.Article = ArticleBox.Text.Trim();
            product.ProductName = NameBox.Text.Trim();
            product.Unit = UnitBox.Text.Trim();
            product.Price = decimal.Parse(PriceBox.Text.Trim(), System.Globalization.NumberStyles.Number, System.Globalization.CultureInfo.CurrentCulture);
            product.Discount = int.Parse(DiscountBox.Text.Trim());
            product.StockQuantity = int.Parse(StockBox.Text.Trim());
            product.Description = DescriptionBox.Text.Trim();
            product.PhotoPath = PhotoBox.Text.Trim();
            product.SupplierId = SelectedSupplierId;
            product.ManufacturerId = SelectedManufacturerId;
            product.CategoryId = SelectedCategoryId;
        }

        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            decimal price;
            int discount;
            int stock;

            if (ArticleBox.Text.Trim() == "" || NameBox.Text.Trim() == "" || UnitBox.Text.Trim() == "")
            {
                MessageBox.Show("Заполните артикул, наименование и единицу измерения.");
                return;
            }
            if (!decimal.TryParse(PriceBox.Text.Trim(), System.Globalization.NumberStyles.Number,
                System.Globalization.CultureInfo.CurrentCulture, out price) || price < 0)
            {
                MessageBox.Show("Введите корректную цену.");
                return;
            }
            if (!int.TryParse(DiscountBox.Text.Trim(), out discount) || discount < 0 || discount > 100)
            {
                MessageBox.Show("Скидка должна быть числом от 0 до 100.");
                return;
            }
            if (!int.TryParse(StockBox.Text.Trim(), out stock) || stock < 0)
            {
                MessageBox.Show("Количество на складе должно быть неотрицательным числом.");
                return;
            }
            if (SupplierBox.SelectedValue == null || ManufacturerBox.SelectedValue == null || CategoryBox.SelectedValue == null)
            {
                MessageBox.Show("Выберите поставщика, производителя и категорию.");
                return;
            }

            SelectedSupplierId = (int)SupplierBox.SelectedValue;
            SelectedManufacturerId = (int)ManufacturerBox.SelectedValue;
            SelectedCategoryId = (int)CategoryBox.SelectedValue;
            try
            {
                CopyTo(originalProduct);
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Проверьте введённые данные.\n" + ex.Message);
            }
        }

        private void CancelButton_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}
