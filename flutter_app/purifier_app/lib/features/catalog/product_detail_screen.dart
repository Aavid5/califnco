import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/product.dart';
import '../../providers/providers.dart';
import 'catalog_screen.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;
  final bool isDealer;
  const ProductDetailScreen({super.key, required this.product, required this.isDealer});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _qty = 1;

  void _openLightbox() {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
          body: Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: ProductImage(url: widget.product.imageUrl, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final price = p.priceFor(widget.isDealer);
    final minQty = widget.isDealer ? 5 : 1; // simple bulk rule for dealers
    if (_qty < minQty) _qty = minQty;

    return Scaffold(
      appBar: AppBar(title: Text(p.category)),
      body: ListView(
        children: [
          GestureDetector(
            onTap: _openLightbox,
            child: SizedBox(
              height: 300,
              child: Hero(tag: 'img-${p.id}', child: ProductImage(url: p.imageUrl)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('₹${price.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold)),
                    if (widget.isDealer) ...[
                      const SizedBox(width: 10),
                      Text('MRP ₹${p.retailPrice.toStringAsFixed(0)}',
                          style: const TextStyle(decoration: TextDecoration.lineThrough)),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(p.stock > 0 ? 'In stock (${p.stock})' : 'Out of stock',
                    style: TextStyle(color: p.stock > 0 ? Colors.green : Colors.red)),
                const SizedBox(height: 16),
                Text(p.description),
                if (widget.isDealer) ...[
                  const SizedBox(height: 8),
                  Text('Dealer bulk order: minimum $minQty units',
                      style: const TextStyle(fontStyle: FontStyle.italic)),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    IconButton.outlined(
                      onPressed: _qty > minQty ? () => setState(() => _qty--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('$_qty', style: Theme.of(context).textTheme.titleMedium),
                    ),
                    IconButton.outlined(
                      onPressed: () => setState(() => _qty++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: p.stock <= 0
                ? null
                : () {
                    ref.read(cartProvider.notifier).add(p, qty: _qty);
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text('${p.name} added to cart')));
                    Navigator.pop(context);
                  },
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Add to cart'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          ),
        ),
      ),
    );
  }
}
