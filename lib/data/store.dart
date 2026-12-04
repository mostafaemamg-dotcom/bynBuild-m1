import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class Store extends ChangeNotifier {
  static const _productsKey = 'products';
  static const _pinKey = 'pin';

  final SharedPreferences _prefs;
  final List<Product> _products = [];

  Store._(this._prefs);

  static Future<Store> load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = Store._(prefs);
    final raw = prefs.getString(_productsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = jsonDecode(raw) as List;
        store._products.addAll(
          list.map((e) => Product.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        // بيانات تالفة: نبدأ بقائمة فارغة دون أن ينهار التطبيق
      }
    }
    return store;
  }

  List<Product> get products => List.unmodifiable(_products);

  String? get pin => _prefs.getString(_pinKey);
  bool get hasPin => (pin ?? '').isNotEmpty;

  Future<void> _save() async {
    await _prefs.setString(
      _productsKey,
      jsonEncode(_products.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> upsert(Product product) async {
    final i = _products.indexWhere((p) => p.id == product.id);
    if (i >= 0) {
      _products[i] = product;
    } else {
      _products.add(product);
    }
    await _save();
    notifyListeners();
  }

  Future<void> remove(String id) async {
    _products.removeWhere((p) => p.id == id);
    await _save();
    notifyListeners();
  }

  String exportJson() =>
      jsonEncode(_products.map((p) => p.toJson()).toList());

  /// يستبدل جميع المنتجات بالنسخة المستوردة. يرمي استثناء إن كانت غير صالحة.
  Future<void> importJson(String text) async {
    final list = jsonDecode(text) as List;
    final imported = list
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
    _products
      ..clear()
      ..addAll(imported);
    await _save();
    notifyListeners();
  }

  Future<void> setPin(String? value) async {
    if (value == null || value.isEmpty) {
      await _prefs.remove(_pinKey);
    } else {
      await _prefs.setString(_pinKey, value);
    }
    notifyListeners();
  }
}
