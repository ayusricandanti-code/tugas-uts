import 'package:flutter/material.dart';
import 'coffee_detail_screen.dart';
import 'cart_panel.dart';
import 'package:pbmcoffe/services/push_service.dart';
import 'package:pbmcoffe/services/reminder_service.dart';
import 'package:pbmcoffe/models/cart.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();

  static const Map<String, String> _images = {
    'Espresso': 'https://images.unsplash.com/photo-1511920170033-f8396924c348?q=80&w=400&auto=format&fit=crop&ixlib=rb-4.0.3&s=9e4e3b0b8b7a7a4d0d5a6a4a6c7f6b2a',
    'Cappuccino': 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?q=80&w=400&auto=format&fit=crop&ixlib=rb-4.0.3&s=8f3a6a6d3f1d6c1b6a9d2e7c5a4b1c2d',
    'Latte': 'https://brookrest.com/wp-content/uploads/2020/05/AdobeStock_315919556-scaled.jpeg',
    'Americano': 'https://file.hstatic.net/200000079049/file/americano-1_6b32372e76b84139a0b4935c96d49d05.jpeg',
    'Mocha': 'https://images.unsplash.com/photo-1470337458703-46ad1756a187?q=80&w=400&auto=format&fit=crop&ixlib=rb-4.0.3&s=4d5c6b7a8e9f0a1b2c3d4e5f6a7b8c9d',
  };

  static const Map<String, double> _prices = {
    'Espresso': 1.5,
    'Cappuccino': 2.5,
    'Latte': 3.0,
    'Americano': 2.0,
    'Mocha': 3.5,
  };

  // default display type for each coffee (Hot or Cold)
  static const Map<String, String> _types = {
    'Espresso': 'Hot',
    'Cappuccino': 'Hot',
    'Latte': 'Cold',
    'Americano': 'Hot',
    'Mocha': 'Cold',
  };

}

class _MenuScreenState extends State<MenuScreen> {
  late Map<String, String> _selectedTypes;
  bool _reminderAutoShown = false;

  @override
  void initState() {
    super.initState();
    // start with defaults from _types
    _selectedTypes = Map<String, String>.from(MenuScreen._types);
    // Listen to in-app reminders so we can show a dialog when they fire.
    ReminderService.instance.currentReminder.addListener(_onReminderChanged);
    // Schedule an immediate one-time reminder when the user first opens the
    // Menu screen in this session. Use a post-frame callback so we have a valid
    // BuildContext for showing dialogs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_reminderAutoShown) {
        ReminderService.instance.schedule(
          delay: Duration.zero,
          title: 'Waktunya Ngopi Lagi?',
          body: 'Jangan lupa isi daftar favoritmu! Cek menu terbaru kami sekarang.',
        );
        _reminderAutoShown = true;
      }
    });
  }

  void _onReminderChanged() {
    final reminder = ReminderService.instance.currentReminder.value;
    if (reminder != null) {
      // Show a dialog for the reminder
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(reminder.title),
          content: Text(reminder.body),
          actions: [
            TextButton(
              onPressed: () {
                ReminderService.instance.cancel();
                Navigator.of(ctx).pop();
              },
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    ReminderService.instance.currentReminder.removeListener(_onReminderChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = MenuScreen._images.keys.toList();

    final scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: const Text('Menu'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'now') {
                ReminderService.instance.schedule(
                  delay: Duration.zero,
                  title: 'Waktunya Ngopi Lagi?',
                  body: 'Jangan lupa isi daftar favoritmu! Cek menu terbaru kami sekarang.',
                );
              } else if (v == '1min') {
                ReminderService.instance.schedule(
                  delay: const Duration(minutes: 1),
                  title: 'Waktunya Ngopi Lagi?',
                  body: 'Jangan lupa isi daftar favoritmu! Cek menu terbaru kami sekarang.',
                );
              } else if (v == 'cancel') {
                ReminderService.instance.cancel();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengingat dibatalkan')));
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'now', child: Text('Ingatkan sekarang')),
              PopupMenuItem(value: '1min', child: Text('Ingatkan dalam 1 menit')),
              PopupMenuItem(value: 'cancel', child: Text('Batalkan pengingat')),
            ],
            icon: const Icon(Icons.alarm),
          ),
        ],
      ),
      endDrawer: Drawer(elevation: 8, child: const CartPanel()),

      // bottom-right cart button with badge
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: ValueListenableBuilder<List<CartItem>>(
        valueListenable: Cart.instance.items,
        builder: (context, itemsList, _) {
          final count = itemsList.fold<int>(0, (p, e) => p + e.qty);
          return FloatingActionButton(
            onPressed: () => scaffoldKey.currentState?.openEndDrawer(),
            backgroundColor: Colors.brown,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Align(alignment: Alignment.center, child: Icon(Icons.shopping_cart)),
                if (count > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Center(child: Text(count.toString(), style: const TextStyle(fontSize: 10, color: Colors.white))),
                    ),
                  ),
              ],
            ),
          );
        },
      ),

      body: SizedBox(
        height: 260,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final name = items[i];
            final imageUrl = MenuScreen._images[name]!;

            return ValueListenableBuilder<Set<String>>(
              valueListenable: PushService.soldOutItems,
              builder: (context, soldSet, _) {
                final isSoldOut = soldSet.contains(name);
                return GestureDetector(
                  onTap: isSoldOut
                      ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name is sold out')))
                      : () {
                          final basePrice = MenuScreen._prices[name] ?? 0.0;
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => CoffeeDetailScreen(
                              name: name,
                              imageUrl: imageUrl,
                              description: 'A tasty $name, made with care and premium beans.',
                              basePrice: basePrice,
                              initialType: _selectedTypes[name] ?? 'Hot',
                            ),
                          ));
                        },
                  child: Stack(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints.tightFor(width: 200, height: 240),
                        child: Card(
                          color: Colors.brown.shade100,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Hero(
                                    tag: 'coffee-image-$name',
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        imageUrl,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child, progress) {
                                          if (progress == null) return child;
                                          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                                        },
                                        errorBuilder: (context, error, stack) {
                                          return Container(
                                            color: Colors.brown.shade200,
                                            child: const Center(child: Icon(Icons.broken_image, color: Colors.brown)),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.brown,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${MenuScreen._prices[name]?.toStringAsFixed(2) ?? '0.00'}',
                                  style: TextStyle(color: Colors.brown.shade700),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    ChoiceChip(
                                      label: const Text('Hot'),
                                      selected: _selectedTypes[name] == 'Hot',
                                      selectedColor: Colors.brown.shade200,
                                      onSelected: (sel) => setState(() => _selectedTypes[name] = 'Hot'),
                                    ),
                                    const SizedBox(width: 6),
                                    ChoiceChip(
                                      label: const Text('Cold'),
                                      selected: _selectedTypes[name] == 'Cold',
                                      selectedColor: Colors.blueGrey.shade200,
                                      onSelected: (sel) => setState(() => _selectedTypes[name] = 'Cold'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (isSoldOut)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                            child: const Center(
                              child: Text('SOLD OUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
