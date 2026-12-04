import 'package:flutter/material.dart';

import '../data/store.dart';
import '../models/product.dart';

class ProductFormScreen extends StatefulWidget {
  final Store store;
  final Product? product;
  const ProductFormScreen({super.key, required this.store, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _tag;
  late final TextEditingController _price;
  late final TextEditingController _qty;
  late final TextEditingController _min;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _tag = TextEditingController(text: p?.tag ?? '');
    _price = TextEditingController(text: p == null ? '' : '${p.price}');
    _qty = TextEditingController(text: p == null ? '' : '${p.quantity}');
    _min = TextEditingController(text: p == null ? '0' : '${p.minQuantity}');
  }

  @override
  void dispose() {
    for (final c in [_name, _tag, _price, _qty, _min]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateNumber(String? v, {bool integer = false}) {
    final n = double.tryParse((v ?? '').trim());
    if (n == null || n < 0) return 'أدخل رقمًا صحيحًا موجبًا';
    if (integer && n != n.truncateToDouble()) return 'أدخل عددًا صحيحًا';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final product = Product(
      id: widget.product?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim(),
      tag: _tag.text.trim(),
      price: double.parse(_price.text.trim()),
      quantity: double.parse(_qty.text.trim()).toInt(),
      minQuantity: double.parse(_min.text.trim()).toInt(),
    );
    await widget.store.upsert(product);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const numberType = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'تعديل منتج' : 'منتج جديد'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'اسم المنتج',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'الاسم مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tag,
              decoration: const InputDecoration(
                labelText: 'الفئة (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: numberType,
              decoration: const InputDecoration(
                labelText: 'السعر',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validateNumber(v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _qty,
              keyboardType: numberType,
              decoration: const InputDecoration(
                labelText: 'الكمية',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validateNumber(v, integer: true),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _min,
              keyboardType: numberType,
              decoration: const InputDecoration(
                labelText: 'حد التنبيه (الحد الأدنى للكمية)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validateNumber(v, integer: true),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
