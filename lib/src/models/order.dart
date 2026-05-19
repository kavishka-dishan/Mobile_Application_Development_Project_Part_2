import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_item.dart';

class Order {
  Order({
    required this.id,
    required this.placedAt,
    required this.items,
    required this.total,
    required this.paymentLabel,
    required this.addressLine,
    required this.customerName,
    required this.customerPhone,
  });

  final String id;
  final DateTime placedAt;
  final List<CartItem> items;
  final double total;
  final String paymentLabel;
  final String addressLine;
  final String customerName;
  final String customerPhone;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'placedAt': Timestamp.fromDate(placedAt),
      'items': items.map((item) => item.toMap()).toList(),
      'total': total,
      'paymentLabel': paymentLabel,
      'addressLine': addressLine,
      'customerName': customerName,
      'customerPhone': customerPhone,
    };
  }
}

