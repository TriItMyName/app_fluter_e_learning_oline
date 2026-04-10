import 'package:flutter/foundation.dart';

class CartItem {
  final int id;
  final String title;
  final String thumbnail;
  final num price;

  const CartItem({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.price,
  });
}

class CartStore {
  CartStore._();
  static final CartStore I = CartStore._();

  final ValueNotifier<List<CartItem>> items =
  ValueNotifier<List<CartItem>>(<CartItem>[]);

  void add(CartItem it) {
    final list = List<CartItem>.from(items.value)..add(it);
    items.value = list;
  }

  void removeAt(int index) {
    final list = List<CartItem>.from(items.value)..removeAt(index);
    items.value = list;
  }

  void removeByIds(List<int> ids) {
    final set = ids.toSet();
    final list = List<CartItem>.from(items.value)
      ..removeWhere((e) => set.contains(e.id));
    items.value = list;
  }

  bool contains(int courseId) => items.value.any((e) => e.id == courseId);

  void clear() {
    items.value = <CartItem>[];
  }

  num get total => items.value.fold<num>(0, (sum, e) => sum + e.price);
}
