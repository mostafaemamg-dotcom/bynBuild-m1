import 'package:flutter/material.dart';

import '../data/store.dart';
import '../models/product.dart';
import 'product_form_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  final Store store;
  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  void _openForm([Product? product]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductFormScreen(store: widget.store, product: product),
      ),
    );
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _confirmDelete(Product product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المنتج'),
        content: Text('هل تريد حذف "${product.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.store.remove(product.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('تم الحذف')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final q = _query.trim().toLowerCase();
        final items = widget.store.products.where((p) {
          if (q.isEmpty) return true;
          return p.name.toLowerCase().contains(q) ||
              p.tag.toLowerCase().contains(q);
        }).toList();
        final lowCount = widget.store.products.where((p) => p.isLow).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('مخزن'),
            actions: [
              IconButton(
                tooltip: 'التقارير',
                icon: const Icon(Icons.bar_chart),
                onPressed: () => _open(ReportsScreen(store: widget.store)),
              ),
              IconButton(
                tooltip: 'الإعدادات',
                icon: const Icon(Icons.settings),
                onPressed: () => _open(SettingsScreen(store: widget.store)),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'بحث بالاسم أو الفئة',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              if (lowCount > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  child: Text(
                    'منتجات وصلت للحد الأدنى: $lowCount',
                    style: const TextStyle(color: Colors.orange),
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? const Center(
                        child: Text('لا توجد منتجات. اضغط "منتج جديد" للإضافة'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final p = items[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ListTile(
                              onTap: () => _openForm(p),
                              leading: CircleAvatar(
                                backgroundColor:
                                    p.isLow ? Colors.orange : null,
                                child: Text('${p.quantity}'),
                              ),
                              title: Text(p.name),
                              subtitle: Text(
                                'السعر: ${p.price.toStringAsFixed(2)}'
                                '${p.tag.isEmpty ? '' : '  •  ${p.tag}'}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _confirmDelete(p),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
            label: const Text('منتج جديد'),
          ),
        );
      },
    );
  }
}
