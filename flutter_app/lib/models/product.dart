import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final String imageUrl;
  final num retailPrice;
  final num dealerPrice;
  final int stock;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.retailPrice,
    required this.dealerPrice,
    required this.stock,
  });

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Product(
      id: doc.id,
      name: d['name'] ?? '',
      category: d['category'] ?? '',
      description: d['description'] ?? '',
      imageUrl: d['imageUrl'] ?? '',
      retailPrice: d['retailPrice'] ?? 0,
      dealerPrice: d['dealerPrice'] ?? 0,
      stock: (d['stock'] ?? 0) as int,
    );
  }

  /// Dealers see the wholesale price, everyone else the retail price.
  num priceFor(bool isDealer) => isDealer ? dealerPrice : retailPrice;
}
