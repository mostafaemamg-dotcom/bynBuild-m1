import 'package:flutter/material.dart';

import '../data/store.dart';

class LockScreen extends StatefulWidget {
  final Store store;
  final VoidCallback onUnlock;
  const LockScreen({super.key, required this.store, required this.onUnlock});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    if (_controller.text == widget.store.pin) {
      widget.onUnlock();
    } else {
      setState(() {
        _error = 'الرمز غير صحيح';
        _controller.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 72),
              const SizedBox(height: 16),
              const Text('أدخل رمز الحماية', style: TextStyle(fontSize: 20)),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                obscureText: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration:
                    InputDecoration(labelText: 'الرمز', errorText: _error),
                onSubmitted: (_) => _check(),
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: _check, child: const Text('دخول')),
            ],
          ),
        ),
      ),
    );
  }
}
