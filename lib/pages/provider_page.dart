import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';

// ══════════════════════════════════════════════════════════════════
//  APPROACH 3 – Provider (ChangeNotifier)
//  CartProvider extends ChangeNotifier and owns the cart state.
//  Widgets use context.watch() to rebuild on changes and
//  context.read() to call methods without subscribing.
// ══════════════════════════════════════════════════════════════════

// ── 1. The ChangeNotifier model ───────────────────────────────────
class CartProvider extends ChangeNotifier {
  final Map<int, int> _cart = {};

  // Read-only view for the UI
  Map<int, int> get cart => Map.unmodifiable(_cart);

  int quantityOf(int productId) => _cart[productId] ?? 0;

  int get totalItems => _cart.values.fold(0, (s, q) => s + q);

  double get totalPrice {
    double total = 0;
    for (final p in kProducts) {
      total += (_cart[p.id] ?? 0) * p.price;
    }
    return total;
  }

  void add(Product p) {
    _cart[p.id] = (_cart[p.id] ?? 0) + 1;
    notifyListeners(); // tells all Consumers/watchers to rebuild
  }

  void remove(Product p) {
    if ((_cart[p.id] ?? 0) > 1) {
      _cart[p.id] = _cart[p.id]! - 1;
    } else {
      _cart.remove(p.id);
    }
    notifyListeners();
  }

  void clear() {
    _cart.clear();
    notifyListeners();
  }
}

// ── 2. Page widget – the Provider is injected here ────────────────
class ProviderPage extends StatelessWidget {
  const ProviderPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider creates and disposes CartProvider automatically
    return ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const _ProviderBody(),
    );
  }
}

// ── 3. Body – reads from CartProvider via context.watch / Consumer ─
class _ProviderBody extends StatelessWidget {
  const _ProviderBody();

  @override
  Widget build(BuildContext context) {
    // context.watch() subscribes this widget to CartProvider changes
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Example'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => _showCart(context),
              ),
              if (cartProvider.totalItems > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      '${cartProvider.totalItems}',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ── explanation banner ───────────────────────────────────
          Container(
            width: double.infinity,
            color: Colors.deepOrange.shade50,
            padding: const EdgeInsets.all(12),
            child: const Text(
              '🟠 Provider: CartProvider extends ChangeNotifier.\n'
              'context.watch() rebuilds on notifyListeners().\n'
              'context.read() calls methods without subscribing.',
              style: TextStyle(fontSize: 13),
            ),
          ),
          // ── product list ─────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              itemCount: kProducts.length,
              itemBuilder: (_, i) {
                final p = kProducts[i];
                // Consumer rebuilds only this tile when qty changes
                return Consumer<CartProvider>(
                  builder: (context, provider, _) {
                    final qty = provider.quantityOf(p.id);
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: Text(p.emoji,
                            style: const TextStyle(fontSize: 32)),
                        title: Text(p.name),
                        subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: qty > 0
                                  ? () => context.read<CartProvider>().remove(p)
                                  : null,
                              color: Colors.red,
                            ),
                            Text('$qty',
                                style: const TextStyle(fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () =>
                                  context.read<CartProvider>().add(p),
                              color: Colors.green,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // ── total bar ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.deepOrange,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Items: ${cartProvider.totalItems}',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  'Total: \$${cartProvider.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCart(BuildContext context) {
    final provider = context.read<CartProvider>();
    showDialog(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: Builder(builder: (ctx) {
          final p = ctx.watch<CartProvider>();
          return AlertDialog(
            title: const Text('🛒 Your Cart'),
            content: p.cart.isEmpty
                ? const Text('Cart is empty!')
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: kProducts
                        .where((prod) => (p.cart[prod.id] ?? 0) > 0)
                        .map((prod) => ListTile(
                              leading: Text(prod.emoji),
                              title: Text(prod.name),
                              trailing: Text('x${p.cart[prod.id]}'),
                            ))
                        .toList(),
                  ),
            actions: [
              TextButton(
                onPressed: () {
                  ctx.read<CartProvider>().clear();
                  Navigator.pop(ctx);
                },
                child: const Text('Clear'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
