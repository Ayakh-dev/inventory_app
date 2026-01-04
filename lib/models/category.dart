class Category {
  final int cid;
  final String name;

  Category({required this.cid, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      cid: int.parse(json['cid'].toString()),
      name: json['name'].toString(),
    );
  }
}
