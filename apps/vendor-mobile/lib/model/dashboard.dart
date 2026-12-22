class Dashboard {
  int? totalSale;
  int? totalOrders;
  int? currentMonthSale;
  int? currentMonthOrders;
  int? newOrderCount;
  int? newOrdersWorth;
  int? inProcessOrders;
  int? inProcessOrdersWorth;
  int? totalCustomers;
  num? averageOrderValue;

  Dashboard(
      {this.totalSale,
      this.totalOrders,
      this.currentMonthSale,
      this.currentMonthOrders,
      this.newOrderCount,
      this.newOrdersWorth,
      this.inProcessOrders,
      this.totalCustomers,
      this.averageOrderValue});

  Dashboard.fromJson(Map<String, dynamic> json) {
    totalSale = json['total_sale'];
    totalOrders = json['total_orders'];
    currentMonthSale = json['current_month_sale'];
    currentMonthOrders = json['current_month_orders'];
    newOrderCount = json['new_order_count'];
    newOrdersWorth = json['new_orders_worth'];
    inProcessOrders = json['in_process_orders'];
    inProcessOrdersWorth = json['in_process_orders_worth'];
    totalCustomers = json['total_customers'];
    averageOrderValue = json['average_order_value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['total_sale'] = totalSale;
    data['total_orders'] = totalOrders;
    data['current_month_sale'] = currentMonthSale;
    data['current_month_orders'] = currentMonthOrders;
    data['new_order_count'] = newOrderCount;
    data['new_orders_worth'] = newOrdersWorth;
    data['in_process_orders'] = inProcessOrders;
    data['in_process_orders_worth'] = inProcessOrdersWorth;
    data['total_customers'] = totalCustomers;
    data['average_order_value'] = averageOrderValue;
    return data;
  }
}
