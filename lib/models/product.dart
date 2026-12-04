class Product {
  final String id;
  String name;
  String tag;
  double price;
  int quantity;
  int minQuantity;

  Product({
    required this.id,
    required this.name,
    this.tag = '',
    required this.price,
    required this.quantity,
    this.minQuantity = 0,
  });

  double get totalValue => price * quantity;
  bool get isLow => quantity <= minQuantity;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tag': tag,
        'price': price,
        'quantity': quantity,
        'minQuantity': minQuantity,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        tag: (j['tag'] ?? '') as String,
        price: (j['price'] as num).toDouble(),
        quantity: (j['quantity'] as num).toInt(),
        minQuantity: ((j['minQuantity'] ?? 0) as num).toInt(),
      );
}
