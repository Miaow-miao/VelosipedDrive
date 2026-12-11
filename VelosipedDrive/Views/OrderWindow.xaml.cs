using System;
using System.Data.Entity;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using VelosipedDrive.Models;

namespace VelosipedDrive.Views
{
    public partial class OrderWindow : Window
    {
        private readonly Order originalOrder;
        public Order CreatedOrder { get; private set; }
        public int SelectedCustomerId { get; private set; }
        public int SelectedPickupPointId { get; private set; }

        public OrderWindow(Order order = null)
        {
            InitializeComponent();
            originalOrder = order;
            TitleText.Text = order == null ? "Добавление заказа" : "Редактирование заказа";

            try
            {
                using (DriveContext db = new DriveContext())
                {
                    CustomerBox.ItemsSource = db.Users.Include(u => u.Role)
                        .Where(u => u.Role.RoleName == "Авторизированный клиент")
                        .OrderBy(u => u.FullName).ToList();
                    PickupBox.ItemsSource = db.PickupPoints.OrderBy(p => p.Address).ToList();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить данные для заказа.\n" + ex.Message);
            }

            if (order == null)
            {
                OrderDatePicker.SelectedDate = DateTime.Today;
                DeliveryDatePicker.SelectedDate = DateTime.Today.AddDays(7);
                PickupCodeBox.Text = "1001";
                StatusBox.SelectedIndex = 0;
            }
            else
            {
                CustomerBox.SelectedValue = order.CustomerId;
                PickupBox.SelectedValue = order.PickupPointId;
                OrderDatePicker.SelectedDate = order.OrderDate;
                DeliveryDatePicker.SelectedDate = order.DeliveryDate;
                PickupCodeBox.Text = order.PickupCode.ToString();
                foreach (ComboBoxItem item in StatusBox.Items)
                    if (item.Content.ToString() == order.Status) StatusBox.SelectedItem = item;
            }
        }

        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            int code;
            if (CustomerBox.SelectedValue == null || PickupBox.SelectedValue == null)
            {
                MessageBox.Show("Выберите клиента и пункт выдачи.");
                return;
            }
            if (!int.TryParse(PickupCodeBox.Text.Trim(), out code))
            {
                MessageBox.Show("Код получения должен быть числом.");
                return;
            }
            if (OrderDatePicker.SelectedDate.HasValue && DeliveryDatePicker.SelectedDate.HasValue &&
                DeliveryDatePicker.SelectedDate.Value < OrderDatePicker.SelectedDate.Value)
            {
                MessageBox.Show("Дата доставки не может быть раньше даты заказа.");
                return;
            }
            if (StatusBox.SelectedItem == null)
            {
                MessageBox.Show("Выберите статус заказа.");
                return;
            }

            SelectedCustomerId = (int)CustomerBox.SelectedValue;
            SelectedPickupPointId = (int)PickupBox.SelectedValue;
            string status = ((ComboBoxItem)StatusBox.SelectedItem).Content.ToString();

            if (originalOrder == null)
            {
                CreatedOrder = new Order();
            }
            else
            {
                CreatedOrder = originalOrder;
            }

            CreatedOrder.CustomerId = SelectedCustomerId;
            CreatedOrder.PickupPointId = SelectedPickupPointId;
            CreatedOrder.OrderDate = OrderDatePicker.SelectedDate;
            CreatedOrder.DeliveryDate = DeliveryDatePicker.SelectedDate;
            CreatedOrder.PickupCode = code;
            CreatedOrder.Status = status;
            DialogResult = true;
        }

        private void CancelButton_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}
