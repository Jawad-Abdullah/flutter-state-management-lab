// ─────────────────────────────────────────────
//  Shared data model used across all examples
// ─────────────────────────────────────────────

class Product {
  final int id;
  final String name;
  final double price;
  final String emoji;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
  });
}

// Sample catalogue
const List<Product> kProducts = [
  Product(id: 1, name: 'Flutter Book',   price: 29.99, emoji: '📘'),
  Product(id: 2, name: 'Dart Hoodie',    price: 49.99, emoji: '👕'),
  Product(id: 3, name: 'Keyboard',       price: 89.99, emoji: '⌨️'),
  Product(id: 4, name: 'Coffee Mug',     price: 12.99, emoji: '☕'),
  Product(id: 5, name: 'Sticker Pack',   price:  5.99, emoji: '🎨'),
];
