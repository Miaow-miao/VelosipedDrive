using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.ComponentModel;
using VelosipedDrive.Models;
using VelosipedDrive.Views;

namespace VelosipedDrive
{
    public partial class MainWindow : Window
    {
        private AppUser currentUser;
        private List<Product> allProducts = new List<Product>();
        private bool isGuest;
        private bool isLoadingCategories;

        public MainWindow()
        {
            InitializeComponent();
            SortComboBox.SelectedIndex = 0;
        }

        private void LoginButton_Click(object sender, RoutedEventArgs e)
        {
            string login = LoginTextBox.Text.Trim();
            string password = PasswordInput.Password;

            if (login == "" || password == "")
            {
                MessageBox.Show("Введите логин и пароль.", "Вход", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            try
            {
                using (DriveContext db = new DriveContext())
                {
                    currentUser = db.Users.Include(u => u.Role)
                        .FirstOrDefault(u => u.Login == login && u.Password == password);
                }

                if (currentUser == null)
                {
                    MessageBox.Show("Неверный логин или пароль.", "Вход", MessageBoxButton.OK, MessageBoxImage.Warning);
                    return;
                }

                OpenCatalog(false);
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось подключиться к базе данных. Проверьте строку подключения в App.config и выполните SQL-скрипт.\n\n" + ex.Message,
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void GuestButton_Click(object sender, RoutedEventArgs e)
        {
            currentUser = null;
            OpenCatalog(true);
        }

        private void OpenCatalog(bool guest)
        {
            isGuest = guest;
            LoginPanel.Visibility = Visibility.Collapsed;
            CatalogPanel.Visibility = Visibility.Visible;
            LogoutButton.Visibility = Visibility.Visible;
            CurrentUserText.Text = guest ? "Гость" : currentUser.FullName + " · " + currentUser.Role.RoleName;
            bool canSearch = !guest && (currentUser.Role.RoleName == "Менеджер" || currentUser.Role.RoleName == "Администратор");
            bool isAdmin = !guest && currentUser.Role.RoleName == "Администратор";
            SearchPanel.Visibility = canSearch ? Visibility.Visible : Visibility.Collapsed;
            AdminButtons.Visibility = isAdmin ? Visibility.Visible : Visibility.Collapsed;
            OrdersButton.Visibility = !guest && (currentUser.Role.RoleName == "Менеджер" || isAdmin) ? Visibility.Visible : Visibility.Collapsed;

            try
            {
                LoadProducts();
                LoadCategories();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить товары. Проверьте подключение к базе данных.\n\n" + ex.Message,
                    "Ошибка загрузки", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void LoadProducts()
        {
            using (DriveContext db = new DriveContext())
            {
                allProducts = db.Products
                    .Include(p => p.Category)
                    .Include(p => p.Manufacturer)
                    .Include(p => p.Supplier)
                    .OrderBy(p => p.ProductName)
                    .ToList();
            }
            ProductsGrid.ItemsSource = allProducts;
        }

        private void LoadCategories()
        {
            isLoadingCategories = true;
            CategoryComboBox.Items.Clear();
            CategoryComboBox.Items.Add("Все категории");
            using (DriveContext db = new DriveContext())
            {
                foreach (string category in db.Categories.OrderBy(c => c.CategoryName).Select(c => c.CategoryName).ToList())
                    CategoryComboBox.Items.Add(category);
            }
            CategoryComboBox.SelectedIndex = 0;
            isLoadingCategories = false;
        }

        private void SearchButton_Click(object sender, RoutedEventArgs e)
        {
            ApplyProductFilters();
        }

        private void ResetSearchButton_Click(object sender, RoutedEventArgs e)
        {
            SearchTextBox.Text = "";
            CategoryComboBox.SelectedIndex = 0;
            SortComboBox.SelectedIndex = 0;
            ProductsGrid.ItemsSource = allProducts;
        }

        private void CategoryComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (!isLoadingCategories && CatalogPanel.Visibility == Visibility.Visible)
                ApplyProductFilters();
        }

        private void SortComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (CatalogPanel != null && CatalogPanel.Visibility == Visibility.Visible)
                ApplyProductFilters();
        }

        private void ApplyProductFilters()
        {
            if (isGuest || currentUser == null ||
                (currentUser.Role.RoleName != "Менеджер" && currentUser.Role.RoleName != "Администратор"))
                return;

            IEnumerable<Product> filtered = allProducts;
            string search = SearchTextBox.Text.Trim().ToLower();

            if (search != "")
                filtered = filtered.Where(p => p.ProductName.ToLower().Contains(search) || p.Article.ToLower().Contains(search));

            if (CategoryComboBox.SelectedIndex > 0 && CategoryComboBox.SelectedItem != null)
            {
                string category = CategoryComboBox.SelectedItem.ToString();
                filtered = filtered.Where(p => p.Category.CategoryName == category);
            }

            string sort = (SortComboBox.SelectedItem as ComboBoxItem)?.Content?.ToString();
            if (sort == "Цена по возрастанию")
                filtered = filtered.OrderBy(p => p.Price);
            else if (sort == "Цена по убыванию")
                filtered = filtered.OrderByDescending(p => p.Price);
            else if (sort == "Название А–Я")
                filtered = filtered.OrderBy(p => p.ProductName);
            else if (sort == "Скидка по убыванию")
                filtered = filtered.OrderByDescending(p => p.Discount);
            else
                filtered = filtered.OrderBy(p => p.ProductName);

            ProductsGrid.ItemsSource = filtered.ToList();
        }

        private void ProductsGrid_Sorting(object sender, DataGridSortingEventArgs e)
        {
            if (isGuest || currentUser == null ||
                (currentUser.Role.RoleName != "Менеджер" && currentUser.Role.RoleName != "Администратор"))
            {
                e.Handled = true;
            }
        }

        private Product SelectedProduct()
        {
            return ProductsGrid.SelectedItem as Product;
        }

        private void AddProductButton_Click(object sender, RoutedEventArgs e)
        {
            Product product = new Product { Unit = "шт.", Discount = 0, StockQuantity = 0, PhotoPath = "путь к фото" };
            ProductWindow window = new ProductWindow(product);
            window.Owner = this;
            if (window.ShowDialog() == true)
            {
                try
                {
                    using (DriveContext db = new DriveContext())
                    {
                        product.SupplierId = window.SelectedSupplierId;
                        product.ManufacturerId = window.SelectedManufacturerId;
                        product.CategoryId = window.SelectedCategoryId;
                        db.Products.Add(product);
                        db.SaveChanges();
                    }
                    LoadProducts();
                    LoadCategories();
                }
                catch (Exception ex) { ShowDatabaseError(ex); }
            }
        }

        private void EditProductButton_Click(object sender, RoutedEventArgs e)
        {
            Product selected = SelectedProduct();
            if (selected == null)
            {
                MessageBox.Show("Сначала выберите товар.");
                return;
            }

            ProductWindow window = new ProductWindow(selected);
            window.Owner = this;
            if (window.ShowDialog() == true)
            {
                try
                {
                    using (DriveContext db = new DriveContext())
                    {
                        Product product = db.Products.Find(selected.ProductId);
                        if (product == null) return;
                        window.CopyTo(product);
                        db.SaveChanges();
                    }
                    LoadProducts();
                }
                catch (Exception ex) { ShowDatabaseError(ex); }
            }
        }

        private void DeleteProductButton_Click(object sender, RoutedEventArgs e)
        {
            Product selected = SelectedProduct();
            if (selected == null)
            {
                MessageBox.Show("Сначала выберите товар.");
                return;
            }
            if (MessageBox.Show("Удалить товар «" + selected.ProductName + "»?", "Подтверждение",
                MessageBoxButton.YesNo, MessageBoxImage.Question) != MessageBoxResult.Yes) return;

            try
            {
                using (DriveContext db = new DriveContext())
                {
                    Product product = db.Products.Find(selected.ProductId);
                    if (product != null)
                    {
                        if (db.OrderItems.Any(i => i.ProductId == product.ProductId))
                        {
                            MessageBox.Show("Нельзя удалить товар, который уже входит в заказ.");
                            return;
                        }
                        db.Products.Remove(product);
                        db.SaveChanges();
                    }
                }
                LoadProducts();
            }
            catch (Exception ex) { ShowDatabaseError(ex); }
        }

        private void OrdersButton_Click(object sender, RoutedEventArgs e)
        {
            bool canEdit = currentUser != null && currentUser.Role.RoleName == "Администратор";
            OrdersWindow window = new OrdersWindow(canEdit);
            window.Owner = this;
            window.ShowDialog();
        }

        private void LogoutButton_Click(object sender, RoutedEventArgs e)
        {
            currentUser = null;
            isGuest = false;
            CatalogPanel.Visibility = Visibility.Collapsed;
            LoginPanel.Visibility = Visibility.Visible;
            CurrentUserText.Text = "";
            OrdersButton.Visibility = Visibility.Collapsed;
            LogoutButton.Visibility = Visibility.Collapsed;
            AdminButtons.Visibility = Visibility.Collapsed;
            SearchPanel.Visibility = Visibility.Collapsed;
            LoginTextBox.Text = "";
            PasswordInput.Password = "";
        }

        private void ShowDatabaseError(Exception ex)
        {
            MessageBox.Show("Операция не выполнена. Проверьте подключение к базе данных.\n\n" + ex.Message,
                "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

}
