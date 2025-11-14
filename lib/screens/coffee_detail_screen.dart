import 'package:flutter/material.dart';
import 'package:pbmcoffe/models/cart.dart';
import 'package:pbmcoffe/services/push_service.dart';

class CoffeeDetailScreen extends StatefulWidget {
  final String name;
  final String imageUrl;
  final String description;
  final double basePrice;
  final String initialType;
  const CoffeeDetailScreen({super.key, required this.name, required this.imageUrl, required this.description, required this.basePrice, required this.initialType});

  @override
  State<CoffeeDetailScreen> createState() => _CoffeeDetailScreenState();
}

class _CoffeeDetailScreenState extends State<CoffeeDetailScreen> {
  String _size = 'M';
  late String _type;
  int _qty = 1;

  static const Map<String, double> _sizeModifiers = {
    'S': -0.5,
    'M': 0.0,
    'L': 0.75,
  };

  double get price => (widget.basePrice + (_sizeModifiers[_size] ?? 0.0));

  void _addToCart() {
    // Prevent adding to cart when the server (via FCM) marked the item sold out
    if (PushService.soldOutItems.value.contains(widget.name)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.name} is sold out')));
      return;
    }

    final item = CartItem(name: widget.name, size: _size, type: _type, price: price, qty: _qty, imageUrl: widget.imageUrl);
    Cart.instance.addItem(item);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added ${widget.name} ($_size) x$_qty to cart')));
  }

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Hero(
            tag: 'coffee-image-${widget.name}',
            child: Image.network(widget.imageUrl, height: 260, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(height: 260, color: Colors.brown.shade100, child: const Icon(Icons.broken_image, size: 64))),
          ),
          const SizedBox(height: 12),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16.0), child: Text(widget.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8), child: Text(widget.description)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Text('Temp:'),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('Hot'), selected: _type == 'Hot', onSelected: (_) => setState(() => _type = 'Hot')),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('Cold'), selected: _type == 'Cold', onSelected: (_) => setState(() => _type = 'Cold')),
                const SizedBox(width: 16),
                const Text('Size:'),
                const SizedBox(width: 12),
                ChoiceChip(label: const Text('S'), selected: _size == 'S', onSelected: (_) => setState(() => _size = 'S')),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('M'), selected: _size == 'M', onSelected: (_) => setState(() => _size = 'M')),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('L'), selected: _size == 'L', onSelected: (_) => setState(() => _size = 'L')),
                const Spacer(),
                Text('Price: \$${price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Text('Qty:'),
                const SizedBox(width: 12),
                IconButton(onPressed: () => setState(() { if (_qty > 1) _qty--; }), icon: const Icon(Icons.remove)),
                Text('$_qty'),
                IconButton(onPressed: () => setState(() { _qty++; }), icon: const Icon(Icons.add)),
                const Spacer(),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: _addToCart,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to cart'),
            ),
          ),
        ],
      ),
    );
  }
}
