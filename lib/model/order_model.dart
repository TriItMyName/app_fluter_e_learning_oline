class Order {
  final int? id;
  final int? userId;
  final DateTime? orderDate;
  final double? totalAmount;
  final String? status;
  final String? notes;

  // Joined field
  final String? userName;

  Order({
    this.id,
    this.userId,
    this.orderDate,
    this.totalAmount,
    this.status,
    this.notes,
    this.userName,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final idVal = json['OrderID'] ?? json['id'] ?? json['orderId'];
    final int? id = idVal == null ? null : int.tryParse(idVal.toString());

    final userIdVal = json['UserID'] ?? json['userId'];
    final int? userId = userIdVal == null ? null : int.tryParse(userIdVal.toString());

    final rawOrderDate = json['OrderDate'] ?? json['orderDate'];
    DateTime? orderDate;
    if (rawOrderDate != null) {
      try {
        orderDate = DateTime.parse(rawOrderDate.toString());
      } catch (_) {
        orderDate = null;
      }
    }

    final totalAmountVal = json['TotalAmount'] ?? json['totalAmount'];
    final double? totalAmount = totalAmountVal == null ? null : double.tryParse(totalAmountVal.toString());

    return Order(
      id: id,
      userId: userId,
      orderDate: orderDate,
      totalAmount: totalAmount,
      status: (json['Status'] ?? json['status'])?.toString(),
      notes: (json['Notes'] ?? json['notes'])?.toString(),
      userName: (json['UserName'] ?? json['userName'])?.toString(),
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      if (forBackend && id != null) 'OrderID': id,
      if (userId != null) 'UserID': userId,
      if (orderDate != null) 'OrderDate': orderDate!.toIso8601String(),
      if (totalAmount != null) 'TotalAmount': totalAmount,
      if (status != null) 'Status': status,
      if (notes != null) 'Notes': notes,
    };
    return map;
  }

  Order copyWith({
    int? id,
    int? userId,
    DateTime? orderDate,
    double? totalAmount,
    String? status,
    String? notes,
    String? userName,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      orderDate: orderDate ?? this.orderDate,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      userName: userName ?? this.userName,
    );
  }

  @override
  String toString() {
    return 'Order(id: $id, userId: $userId, orderDate: $orderDate, totalAmount: $totalAmount, status: $status, userName: $userName)';
  }
}
