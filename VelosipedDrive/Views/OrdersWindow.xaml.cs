using System;
using System.Data.Entity;
using System.Linq;
using System.Windows;
using VelosipedDrive.Models;

namespace VelosipedDrive.Views
{
    public partial class OrdersWindow : Window
    {
        private readonly bool canEdit;

        public OrdersWindow(bool allowEditing)
        {
            InitializeComponent();
            canEdit = allowEditing;
            EditButtons.Visibility = canEdit ? Visibility.Visible : Visibility.Collapsed;
            TitleText.Text = canEdit ? "Управление заказами" : "Заказы";
            LoadOrders();
        }

        private void LoadOrders()
        {
            try
            {
                using (DriveContext db = new DriveContext())
                {
                    OrdersGrid.ItemsSource = db.Orders
                        .Include(o => o.Customer)
                        .Include(o => o.PickupPoint)
                        .OrderByDescending(o => o.OrderId)
                        .ToList();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить заказы. Проверьте подключение к базе данных.\n" + ex.Message);
            }
        }

        private void AddButton_Click(object sender, RoutedEventArgs e)
        {
            OrderWindow dialog = new OrderWindow();
            dialog.Owner = this;
            if (dialog.ShowDialog() == true)
            {
                try
                {
                    using (DriveContext db = new DriveContext())
                    {
                        Order order = dialog.CreatedOrder;
                        db.Orders.Add(order);
                        db.SaveChanges();
                    }
                    LoadOrders();
                }
                catch (Exception ex) { ShowError(ex); }
            }
        }

        private void EditButton_Click(object sender, RoutedEventArgs e)
        {
            Order selected = OrdersGrid.SelectedItem as Order;
            if (selected == null)
            {
                MessageBox.Show("Выберите заказ.");
                return;
            }
            OrderWindow dialog = new OrderWindow(selected);
            dialog.Owner = this;
            if (dialog.ShowDialog() == true)
            {
                try
                {
                    using (DriveContext db = new DriveContext())
                    {
                        Order order = db.Orders.Find(selected.OrderId);
                        if (order == null) return;
                        order.CustomerId = dialog.CreatedOrder.CustomerId;
                        order.PickupPointId = dialog.CreatedOrder.PickupPointId;
                        order.OrderDate = dialog.CreatedOrder.OrderDate;
                        order.DeliveryDate = dialog.CreatedOrder.DeliveryDate;
                        order.PickupCode = dialog.CreatedOrder.PickupCode;
                        order.Status = dialog.CreatedOrder.Status;
                        db.SaveChanges();
                    }
                    LoadOrders();
                }
                catch (Exception ex) { ShowError(ex); }
            }
        }

        private void DeleteButton_Click(object sender, RoutedEventArgs e)
        {
            Order selected = OrdersGrid.SelectedItem as Order;
            if (selected == null)
            {
                MessageBox.Show("Выберите заказ.");
                return;
            }
            if (MessageBox.Show("Удалить заказ №" + selected.OrderId + "?", "Подтверждение",
                MessageBoxButton.YesNo, MessageBoxImage.Question) != MessageBoxResult.Yes) return;

            try
            {
                using (DriveContext db = new DriveContext())
                {
                    Order order = db.Orders.Include(o => o.Items).FirstOrDefault(o => o.OrderId == selected.OrderId);
                    if (order != null)
                    {
                        db.OrderItems.RemoveRange(order.Items.ToList());
                        db.Orders.Remove(order);
                        db.SaveChanges();
                    }
                }
                LoadOrders();
            }
            catch (Exception ex) { ShowError(ex); }
        }

        private void RefreshButton_Click(object sender, RoutedEventArgs e)
        {
            LoadOrders();
        }

        private void ShowError(Exception ex)
        {
            MessageBox.Show("Операция не выполнена.\n" + ex.Message, "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }
}
