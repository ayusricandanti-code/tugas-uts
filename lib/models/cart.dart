import 'package:flutter/foundation.dart';

class CartItem {
  final String name;
  final String size; // e.g., S/M/L
  final String type; // 'Hot' or 'Cold'
  final double price; // unit price for this size
  int qty;
  final String imageUrl;

  CartItem({required this.name, required this.size, required this.type, required this.price, this.qty = 1, required this.imageUrl});
}

class Cart {
  Cart._private();
  static final Cart instance = Cart._private();

  // Exposed as a ValueNotifier so UI can listen easily without extra packages
  final ValueNotifier<List<CartItem>> items = ValueNotifier<List<CartItem>>([]);

  void addItem(CartItem item) {
    final list = List<CartItem>.from(items.value);
    final idx = list.indexWhere((e) => e.name == item.name && e.size == item.size && e.type == item.type);
    if (idx >= 0) {
      list[idx].qty += item.qty;
    } else {
      list.add(item);
    }
    items.value = list;
  }

  void removeAt(int index) {
    final list = List<CartItem>.from(items.value);
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      items.value = list;
    }
  }

  void clear() {
    items.value = [];
  }

  double get total => items.value.fold(0.0, (p, e) => p + e.price * e.qty);
}
