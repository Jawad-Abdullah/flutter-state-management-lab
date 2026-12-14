import 'package:flutter/material.dart';
import 'pages/set_state_page.dart';
import 'pages/inherited_widget_page.dart';
import 'pages/provider_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'State Management Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ── Home screen – choose which approach to explore ─────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('State Management Lab'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── header ───────────────────────────────────────────
            const SizedBox(height: 16),
            const Text(
              '🛒 Shopping Cart Demo',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Three ways to manage state in Flutter.\nTap a card to explore each approach.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 32),

            // ── cards ─────────────────────────────────────────────
            _ApproachCard(
              emoji: '🔵',
              title: 'setState',
              subtitle: 'Local widget state',
              description:
                  'State is stored in a State object. '
                  'setState() triggers a rebuild of that widget only. '
                  'Best for small, isolated UI state.',
              color: Colors.indigo,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SetStatePage())),
            ),
            const SizedBox(height: 16),

            _ApproachCard(
              emoji: '🟢',
              title: 'InheritedWidget',
              subtitle: 'Share state down the tree',
              description:
                  'An InheritedWidget wraps the subtree and exposes data '
                  'via context.dependOnInheritedWidgetOfExactType(). '
                  'Foundation of most Flutter state solutions.',
              color: Colors.teal,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const InheritedWidgetPage())),
            ),
            const SizedBox(height: 16),

            _ApproachCard(
              emoji: '🟠',
              title: 'Provider',
              subtitle: 'ChangeNotifier + context.watch()',
              description:
                  'Provider builds on InheritedWidget. '
                  'A ChangeNotifier calls notifyListeners() when state changes. '
                  'Widgets rebuilt via context.watch() or Consumer.',
              color: Colors.deepOrange,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProviderPage())),
            ),
          ],
        ),
      ),
    );
  }
}

// ── reusable card widget ──────────────────────────────────────────
class _ApproachCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _ApproachCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 6)),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: color)),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 13,
                            color: color.withAlpha(200),
                            fontStyle: FontStyle.italic)),
                    const SizedBox(height: 4),
                    Text(description,
                        style: const TextStyle(fontSize: 13, height: 1.4)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: color, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
