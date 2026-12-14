import 'package:flutter/material.dart';
import '../models/product.dart';

// ══════════════════════════════════════════════════════════════════
//  APPROACH 2 – InheritedWidget
//  CartInherited holds the cart state and sits above the widget tree.
//  Any descendant can call CartInherited.of(context) to read/modify
//  the cart without prop-drilling.
// ══════════════════════════════════════════════════════════════════

// ── 1. The InheritedWidget that holds and exposes the data ─────────
class CartInherited extends InheritedWidget {
  final Map<int, int> cart;
  final void Function(Product) onAdd;
  final void Function(Product) onRemove;
  final void Function() onClear;

  const CartInherited({
    super.key,
    required this.cart,
    required this.onAdd,
    required this.onRemove,
    required this.onClear,
    required super.child,
  });

  // Convenience accessor for descendants
  static CartInherited of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<CartInherited>();
    assert(result != null, 'No CartInherited found in context');
    return result!;
  }

  // Rebuild dependants whenever the cart reference changes
  @override
  bool updateShouldNotify(CartInherited old) => old.cart != cart;
}

// ── 2. StatefulWidget that owns the mutable state ─────────────────
class InheritedWidgetPage extends StatefulWidget {
  const InheritedWidgetPage({super.key});

  @override
  State<InheritedWidgetPage> createState() => _InheritedWidgetPageState();
}

class _InheritedWidgetPageState extends State<InheritedWidgetPage> {
  Map<int, int> _cart = {};

  void _add(Product p) =>
      setState(() => _cart = {..._cart, p.id: (_cart[p.id] ?? 0) + 1});

  void _remove(Product p) {
    setState(() {
      final Map<int, int> updated = Map.from(_cart);
      if ((updated[p.id] ?? 0) > 1) {
        updated[p.id] = updated[p.id]! - 1;
      } else {
        updated.remove(p.id);
      }
      _cart = updated;
    });
  }

  void _clear() => setState(() => _cart = {});

  @override
  Widget build(BuildContext context) {
    // Wrap the whole subtree with CartInherited so every child can access it
    return CartInherited(
      cart: _cart,
      onAdd: _add,
      onRemove: _remove,
      onClear: _clear,
      child: const _InheritedBody(),
    );
  }
}

// ── 3. Body – reads from CartInherited, NOT from a constructor param ─
class _InheritedBody extends StatelessWidget {
  const _InheritedBody();

  @override
  Widget build(BuildContext context) {
    final inherited = CartInherited.of(context);
    final cart = inherited.cart;

    final totalItems = cart.values.fold(0, (s, q) => s + q);
    final totalPrice = kProducts.fold<double>(
        0, (s, p) => s + (cart[p.id] ?? 0) * p.price);

    return Scaffold(
      appBar: AppBar(
        title: const Text('InheritedWidget Example'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () => _showCart(context, inherited),
              ),
              if (totalItems > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$totalItems',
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
            color: Colors.teal.shade50,
            padding: const EdgeInsets.all(12),
            child: const Text(
              '🟢 InheritedWidget: CartInherited wraps the tree.\n'
              'Descendants call CartInherited.of(context) — no prop drilling.',
              style: TextStyle(fontSize: 13),
            ),
          ),
          // ── product list ─────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              itemCount: kProducts.length,
              itemBuilder: (_, i) {
                final p = kProducts[i];
                final qty = cart[p.id] ?? 0;
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
                              ? () => inherited.onRemove(p)
                              : null,
                          color: Colors.red,
                        ),
                        Text('$qty',
                            style: const TextStyle(fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => inherited.onAdd(p),
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // ── total bar ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.teal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Items: $totalItems',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16)),
                Text(
                  'Total: \$${totalPrice.toStringAsFixed(2)}',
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

  void _showCart(BuildContext context, CartInherited inherited) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('🛒 Your Cart'),
        content: inherited.cart.isEmpty
            ? const Text('Cart is empty!')
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: kProducts
                    .where((p) => (inherited.cart[p.id] ?? 0) > 0)
                    .map((p) => ListTile(
                          leading: Text(p.emoji),
                          title: Text(p.name),
                          trailing: Text('x${inherited.cart[p.id]}'),
                        ))
                    .toList(),
              ),
        actions: [
          TextButton(
            onPressed: () {
              inherited.onClear();
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
