import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api.dart';

class ProductFormScreen extends StatefulWidget {
  final int cid;
  final bool isEdit;
  final Product? product;

  const ProductFormScreen({
    super.key,
    required this.cid,
    required this.isEdit,
    this.product,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final nameController = TextEditingController();
  final qtyController = TextEditingController();
  final priceController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.product != null) {
      nameController.text = widget.product!.name;
      qtyController.text = widget.product!.quantity.toString();
      priceController.text = widget.product!.price.toString();
    }
  }

  int _generatePid() {
    // Unique enough for your project (milliseconds)
    // Example: 1730001234...
    return DateTime.now().millisecondsSinceEpoch;
  }

  Future<void> submit() async {
    final name = nameController.text.trim();
    final qtyStr = qtyController.text.trim();
    final priceStr = priceController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name is required")),
      );
      return;
    }

    final qty = int.tryParse(qtyStr);
    final price = double.tryParse(priceStr);

    if (qty == null || price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Quantity and price must be numbers")),
      );
      return;
    }

    // Optional: prevent 0 values
    if (qty <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Quantity and price must be greater than 0")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final p = Product(
        pid: widget.isEdit ? widget.product!.pid : _generatePid(), // ✅ FIX
        name: name,
        quantity: qty,
        price: price,
        cid: widget.cid, // ✅ send cid
      );

      if (widget.isEdit && widget.product != null) {
        await ApiService.updateProduct(widget.product!.pid, p);
      } else {
        await ApiService.addProduct(p);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEdit ? "Edit Product" : "Add Product";

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantity"),
            ),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: "Price"),
            ),
            const SizedBox(height: 20),
            loading
                ? const CircularProgressIndicator()
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: submit,
                child: const Text("Save"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
