import 'package:flutter/material.dart';
import 'package:pbmcoffe/models/cart.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: ValueListenableBuilder<List<CartItem>>(
        valueListenable: Cart.instance.items,
        builder: (context, items, _) {
          if (items.isEmpty) return const Center(child: Text('Your cart is empty'));
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, i) {
                    final it = items[i];
                    return ListTile(
                      leading: Image.network(it.imageUrl, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 56, height: 56, color: Colors.brown.shade100)),
                      title: Text('${it.name} (${it.size})'),
                      subtitle: Text('\$${it.price.toStringAsFixed(2)} x ${it.qty}'),
                      trailing: IconButton(onPressed: () => Cart.instance.removeAt(i), icon: const Icon(Icons.delete_forever)),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total: \$${Cart.instance.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ElevatedButton(
                      onPressed: () {
                        final total = Cart.instance.total;
                        Cart.instance.clear();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Checked out \$${total.toStringAsFixed(2)}')));
                        Navigator.of(context).pop();
                      },
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
