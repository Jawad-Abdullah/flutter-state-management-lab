import 'package:flutter/material.dart';
import '../models/product.dart';

// ══════════════════════════════════════════════════════════════════
//  APPROACH 1 – setState
//  State lives entirely inside _SetStatePageState.
//  Every call to setState() triggers a rebuild of this widget only.
// ══════════════════════════════════════════════════════════════════

class SetStatePage extends StatefulWidget {
  const SetStatePage({super.key});

  @override
  State<SetStatePage> createState() => _SetStatePageState();
}

class _SetStatePageState extends State<SetStatePage> {
  // The cart is a simple map: productId → quantity
  final Map<int, int> _cart = {};

  // ── helpers ──────────────────────────────────────────────────────
  void _add(Product p) {
    setState(() {
      _cart[p.id] = (_cart[p.id] ?? 0) + 1;
    });
  }

  void _remove(Product p) {
    setState(() {
      if ((_cart[p.id] ?? 0) > 1) {
        _cart[p.id] = _cart[p.id]! - 1;
      } else {
        _cart.remove(p.id);
      }
    });
  }

  int get _totalItems => _cart.values.fold(0, (s, q) => s + q);

  double get _totalPrice {
    double total = 0;
    for (final p in kProducts) {
      total += (_cart[p.id] ?? 0) * p.price;
    }
    return total;
  }

  // ── UI ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('setState Example'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: _showCartDialog,
              ),
              if (_totalItems > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$_totalItems',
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
            color: Colors.indigo.shade50,
            padding: const EdgeInsets.all(12),
            child: const Text(
              '🔵 setState: state is stored in _SetStatePageState.\n'
              'Calling setState() rebuilds only this widget tree.',
              style: TextStyle(fontSize: 13),
            ),
          ),
          // ── product list ─────────────────────────────────────────
          Expanded(
            child: ListView.builder(
              itemCount: kProducts.length,
              itemBuilder: (_, i) {
                final p = kProducts[i];
                final qty = _cart[p.id] ?? 0;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: Text(p.emoji, style: const TextStyle(fontSize: 32)),
                    title: Text(p.name),
                    subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: qty > 0 ? () => _remove(p) : null,
                          color: Colors.red,
                        ),
                        Text('$qty', style: const TextStyle(fontSize: 16)),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () => _add(p),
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
            color: Colors.indigo,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Items: $_totalItems',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                Text(
                  'Total: \$${_totalPrice.toStringAsFixed(2)}',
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

  // ── cart dialog ───────────────────────────────────────────────────
  void _showCartDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('🛒 Your Cart'),
        content: _cart.isEmpty
            ? const Text('Cart is empty!')
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: kProducts
                    .where((p) => (_cart[p.id] ?? 0) > 0)
                    .map((p) => ListTile(
                          leading: Text(p.emoji),
                          title: Text(p.name),
                          trailing: Text('x${_cart[p.id]}'),
                        ))
                    .toList(),
              ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _cart.clear());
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
