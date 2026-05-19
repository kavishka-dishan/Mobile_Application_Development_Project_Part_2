class OrderModel {
  OrderModel({
    required this.id,
    required this.productName,
    required this.image,
    required this.price,
    required this.quantity,
    required this.totalPrice,
    required this.date,
  });

  final String id;
  final String productName;
  final String image;
  final double price;
  final int quantity;
  final double totalPrice;
  final DateTime date;
}

