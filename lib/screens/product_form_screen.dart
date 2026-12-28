import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product; // Null = Add mode, Non-null = Edit mode
  final String? initialBarcode;

  const ProductFormScreen({super.key, this.product, this.initialBarcode});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _barcodeCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _unitPriceCtrl;
  late TextEditingController _taxRateCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _stockCtrl;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _barcodeCtrl = TextEditingController(
      text: p?.barcodeNo ?? widget.initialBarcode ?? '',
    );
    _nameCtrl = TextEditingController(text: p?.productName ?? '');
    _categoryCtrl = TextEditingController(text: p?.category ?? '');
    _unitPriceCtrl =
        TextEditingController(text: p != null ? p.unitPrice.toString() : '');
    _taxRateCtrl =
        TextEditingController(text: p != null ? p.taxRate.toString() : '');
    _priceCtrl =
        TextEditingController(text: p != null ? p.price.toStringAsFixed(2) : '');
    _stockCtrl = TextEditingController(
      text: p?.stockInfo != null ? p!.stockInfo.toString() : '',
    );

    _unitPriceCtrl.addListener(_recalculatePrice);
    _taxRateCtrl.addListener(_recalculatePrice);
  }

  void _recalculatePrice() {
    final unit = double.tryParse(_unitPriceCtrl.text);
    final tax = int.tryParse(_taxRateCtrl.text);
    if (unit != null && tax != null && unit >= 0 && tax >= 0) {
      final total = unit + (unit * tax / 100);
      _priceCtrl.text = total.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _barcodeCtrl.dispose();
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _unitPriceCtrl.dispose();
    _taxRateCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final product = Product(
      barcodeNo: _barcodeCtrl.text.trim(),
      productName: _nameCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      unitPrice: double.parse(_unitPriceCtrl.text.trim()),
      taxRate: int.parse(_taxRateCtrl.text.trim()),
      price: double.parse(_priceCtrl.text.trim()),
      stockInfo: _stockCtrl.text.trim().isEmpty
          ? null
          : int.parse(_stockCtrl.text.trim()),
    );

    final provider = context.read<ProductProvider>();

    if (_isEditing) {
      await provider.updateProduct(product);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product updated successfully.')),
        );
        Navigator.pop(context);
      }
    } else {
      final error = await provider.addProduct(product);
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product added successfully.')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Product' : 'Add Product'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _barcodeCtrl,
                enabled: !_isEditing, // Primary key cannot be changed on edit
                decoration: const InputDecoration(
                  labelText: 'Barcode No *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Barcode is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Product Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Product name is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Category is required'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _unitPriceCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Unit Price *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final val = double.tryParse(v ?? '');
                        if (val == null || val < 0) return 'Enter valid price';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _taxRateCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Tax Rate (%) *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final val = int.tryParse(v ?? '');
                        if (val == null || val < 0) return 'Enter valid tax %';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Final Price *',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final val = double.tryParse(v ?? '');
                  if (val == null || val < 0) return 'Enter valid final price';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock Info (Optional)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null; // Optional
                  final val = int.tryParse(v.trim());
                  if (val == null || val < 0) {
                    return 'Stock cannot be negative';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saveProduct,
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}