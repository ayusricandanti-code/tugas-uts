import 'package:flutter/material.dart';
import 'package:pbmcoffe/models/cart.dart';

/// A panel (suitable for an endDrawer) that shows the cart contents.
class CartPanel extends StatelessWidget {
  const CartPanel({super.key});

  @override
  Widget build(BuildContext context) {
    // Constrain the width to a medium panel width on larger screens
    final maxWidth = MediaQuery.of(context).size.width * 0.65; // up to 65% width
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Text('Keranjang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.close)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ValueListenableBuilder<List<CartItem>>(
                valueListenable: Cart.instance.items,
                builder: (context, items, _) {
                  if (items.isEmpty) return const Center(child: Text('Keranjang kosong'));
                  return ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, i) {
                      final it = items[i];
                      return ListTile(
                        leading: Image.network(it.imageUrl, width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(width: 56, height: 56, color: Colors.brown.shade100)),
                        title: Text('${it.name} (${it.size})'),
                        subtitle: Text('Rp ${it.price.toStringAsFixed(2)} x ${it.qty}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(onPressed: () { Cart.instance.removeAt(i); }, icon: const Icon(Icons.delete_outline)),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ValueListenableBuilder<List<CartItem>>(
                    valueListenable: Cart.instance.items,
                    builder: (context, items, _) {
                      final total = Cart.instance.total;
                      return Text('Total: Rp ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold));
                    },
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final total = Cart.instance.total;
                      Cart.instance.clear();
                      Navigator.of(context).maybePop();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Checkout Rp ${total.toStringAsFixed(2)}')));
                    },
                    child: const Text('Checkout'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
