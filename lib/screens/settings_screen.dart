import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/store.dart';

class SettingsScreen extends StatelessWidget {
  final Store store;
  const SettingsScreen({super.key, required this.store});

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _exportBackup(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: store.exportJson()));
    if (context.mounted) {
      _snack(context, 'تم نسخ النسخة الاحتياطية إلى الحافظة');
    }
  }

  Future<void> _importBackup(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استعادة نسخة احتياطية'),
        content: TextField(
          controller: controller,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'الصق النسخة هنا (ستستبدل المنتجات الحالية)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('استعادة'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty) return;
    try {
      await store.importJson(text.trim());
      if (context.mounted) _snack(context, 'تمت الاستعادة');
    } catch (_) {
      if (context.mounted) _snack(context, 'النسخة غير صالحة');
    }
  }

  Future<void> _setPin(BuildContext context) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('رمز الحماية'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 6,
          decoration: const InputDecoration(hintText: 'من 4 إلى 6 أرقام'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    if (!RegExp(r'^\d{4,6}$').hasMatch(value)) {
      if (context.mounted) {
        _snack(context, 'الرمز يجب أن يكون من 4 إلى 6 أرقام');
      }
      return;
    }
    await store.setPin(value);
    if (context.mounted) _snack(context, 'تم حفظ رمز الحماية');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('الإعدادات')),
          body: ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('نسخ نسخة احتياطية'),
                subtitle: const Text('تُنسخ البيانات إلى الحافظة'),
                onTap: () => _exportBackup(context),
              ),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('استعادة نسخة احتياطية'),
                subtitle: const Text('الصق النسخة التي نسختها سابقًا'),
                onTap: () => _importBackup(context),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.lock),
                title: Text(
                    store.hasPin ? 'تغيير رمز الحماية' : 'تفعيل رمز الحماية'),
                onTap: () => _setPin(context),
              ),
              if (store.hasPin)
                ListTile(
                  leading: const Icon(Icons.lock_open),
                  title: const Text('إلغاء رمز الحماية'),
                  onTap: () async {
                    await store.setPin(null);
                    if (context.mounted) _snack(context, 'تم إلغاء الحماية');
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
