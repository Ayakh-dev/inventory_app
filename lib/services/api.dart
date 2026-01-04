import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/product.dart';

class ApiService {
  // ✅ AwardSpace: use HTTP (free SSL is not trusted)
  static const String baseUrl = "http://inventoryapp.atwebpages.com";

  // ------------------------
  // Helpers
  // ------------------------
  static dynamic _tryJson(String body) {
    final t = body.trim();
    if (t.isEmpty) return null;
    if (t.startsWith("{") || t.startsWith("[")) {
      return jsonDecode(t);
    }
    return null;
  }

  static Future<void> _postForm(String path, Map<String, String> body) async {
    final uri = Uri.parse("$baseUrl/$path");
    final res = await http.post(
      uri,
      headers: {"Content-Type": "application/x-www-form-urlencoded"},
      body: body,
    );

    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode} on $path\n${res.body}");
    }

    final parsed = _tryJson(res.body);
    if (parsed is Map &&
        parsed.containsKey("success") &&
        parsed["success"] != true) {
      throw Exception(parsed["error"]?.toString() ?? "Server error on $path");
    }
  }

  // ------------------------
  // Categories
  // ------------------------
  static Future<List<Category>> getCategories() async {
    final res = await http.get(Uri.parse("$baseUrl/getCategories.php"));

    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode} on getCategories.php\n${res.body}");
    }

    final parsed = _tryJson(res.body);
    if (parsed is! List) {
      throw Exception(
          "Invalid categories response (expected JSON list)\n${res.body}");
    }

    return parsed.map((e) => Category.fromJson(e)).toList();
  }

  static Future<void> addCategory(String name) async {
    await _postForm("addCategory.php", {"name": name});
  }

  // ------------------------
  // Products
  // ------------------------
  static Future<List<Product>> getProducts(int cid) async {
    final res = await http.get(Uri.parse("$baseUrl/getProducts.php?cid=$cid"));

    if (res.statusCode != 200) {
      throw Exception("HTTP ${res.statusCode} on getProducts.php\n${res.body}");
    }

    final parsed = _tryJson(res.body);
    if (parsed is! List) {
      throw Exception(
          "Invalid products response (expected JSON list)\n${res.body}");
    }

    return parsed.map((e) => Product.fromJson(e)).toList();
  }

  // ✅ IMPORTANT: do NOT send pid on add
  // Let MySQL AUTO_INCREMENT generate pid
  static Future<void> addProduct(Product p) async {
    await _postForm("addProduct.php", {
      "name": p.name,
      "quantity": p.quantity.toString(),
      "price": p.price.toString(),
      "cid": p.cid.toString(),
    });
  }

  // ✅ update needs pid
  static Future<void> updateProduct(int pid, Product p) async {
    await _postForm("updateProduct.php", {
      "pid": pid.toString(),
      "name": p.name,
      "quantity": p.quantity.toString(),
      "price": p.price.toString(),
      "cid": p.cid.toString(),
    });
  }

  // ✅ delete needs pid
  static Future<void> deleteProduct(int pid) async {
    await _postForm("deleteProduct.php", {"pid": pid.toString()});
  }
}
