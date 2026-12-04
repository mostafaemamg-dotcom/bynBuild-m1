import 'package:flutter/material.dart';

import '../data/store.dart';

class ReportsScreen extends StatelessWidget {
  final Store store;
  const ReportsScreen({super.key, required this.store});

  Widget _stat(String label, String value) => Card(
        child: ListTile(
          title: Text(label),
          trailing: Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final products = store.products;
        final totalQty = products.fold<int>(0, (s, p) => s + p.quantity);
        final totalValue =
            products.fold<double>(0.0, (s, p) => s + p.totalValue);
        final low = products.where((p) => p.isLow).toList();

        final byTag = <String, double>{};
        for (final p in products) {
          final key = p.tag.isEmpty ? 'بدون فئة' : p.tag;
          byTag[key] = (byTag[key] ?? 0.0) + p.totalValue;
        }
        final tagEntries = byTag.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Scaffold(
          appBar: AppBar(title: const Text('التقارير')),
          body: products.isEmpty
              ? const Center(child: Text('لا توجد بيانات بعد'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _stat('عدد المنتجات', '${products.length}'),
                    _stat('إجمالي الكميات', '$totalQty'),
                    _stat('قيمة المخزون', totalValue.toStringAsFixed(2)),
                    const SizedBox(height: 16),
                    const Text(
                      'قيمة المخزون حسب الفئة',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    for (final e in tagEntries)
                      ListTile(
                        title: Text(e.key),
                        trailing: Text(e.value.toStringAsFixed(2)),
                      ),
                    const SizedBox(height: 16),
                    const Text(
                      'منتجات وصلت للحد الأدنى',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    if (low.isEmpty)
                      const ListTile(title: Text('لا توجد منتجات منخفضة')),
                    for (final p in low)
                      ListTile(
                        leading:
                            const Icon(Icons.warning_amber, color: Colors.orange),
                        title: Text(p.name),
                        trailing: Text('الكمية: ${p.quantity}'),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
