enum NotificationSwitch {
  bookingReminders('/api/v1/customer/booking-reminders'),
  restaurantNews('/api/v1/customer/restaurant-news');

  const NotificationSwitch(this.path);

  final String path;
}
