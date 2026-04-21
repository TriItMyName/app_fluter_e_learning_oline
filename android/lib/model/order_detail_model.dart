class OrderDetail {
  final int? id;
  final int? orderId;
  final int? courseId;
  final double? subtotal;

  OrderDetail({
    this.id,
    this.orderId,
    this.courseId,
    this.subtotal,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final idVal = json['OrderDetailID'] ?? json['id'] ?? json['orderDetailId'];
    final int? id = idVal == null ? null : int.tryParse(idVal.toString());

    final orderIdVal = json['OrderID'] ?? json['orderId'];
    final int? orderId = orderIdVal == null ? null : int.tryParse(orderIdVal.toString());

    final courseIdVal = json['CourseID'] ?? json['courseId'];
    final int? courseId = courseIdVal == null ? null : int.tryParse(courseIdVal.toString());

    final subtotalVal = json['Subtotal'] ?? json['subtotal'];
    final double? subtotal = subtotalVal == null ? null : double.tryParse(subtotalVal.toString());

    return OrderDetail(
      id: id,
      orderId: orderId,
      courseId: courseId,
      subtotal: subtotal,
    );
  }

  Map<String, dynamic> toJson({bool forBackend = true}) {
    final map = <String, dynamic>{
      if (forBackend && id != null) 'OrderDetailID': id,
      if (orderId != null) 'OrderID': orderId,
      if (courseId != null) 'CourseID': courseId,
      if (subtotal != null) 'Subtotal': subtotal,
    };
    return map;
  }

  OrderDetail copyWith({
    int? id,
    int? orderId,
    int? courseId,
    double? subtotal,
  }) {
    return OrderDetail(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      courseId: courseId ?? this.courseId,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  String toString() {
    return 'OrderDetail(id: $id, orderId: $orderId, courseId: $courseId, subtotal: $subtotal)';
  }
}
