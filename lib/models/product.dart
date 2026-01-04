class Product {
  final int pid;
  final String name;
  final int quantity;
  final double price;
  final int cid;
  final String? category; // 👈 optional

  Product({
    required this.pid,
    required this.name,
    required this.quantity,
    required this.price,
    required this.cid,
    this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      pid: int.parse(json['pid'].toString()),
      name: json['name'].toString(),
      quantity: int.parse(json['quantity'].toString()),
      price: double.parse(json['price'].toString()),
      cid: int.parse(json['cid'].toString()),
      category: json['category']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "pid": pid,
      "name": name,
      "quantity": quantity,
      "price": price,
      "cid": cid,
    };
  }
}
