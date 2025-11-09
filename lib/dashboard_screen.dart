// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'database_helper.dart';
import 'fashion_item.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const FashionStoreApp());
}

class FashionStoreApp extends StatelessWidget {
  const FashionStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: '👗 Fashion Store',
      debugShowCheckedModeBanner: false,
      home: FashionStoreScreen(),
    );
  }
}

class FashionStoreScreen extends StatefulWidget {
  const FashionStoreScreen({super.key});

  @override
  State<FashionStoreScreen> createState() => _FashionStoreScreenState();
}

class _FashionStoreScreenState extends State<FashionStoreScreen> {
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priceController = TextEditingController();
  final _sizeController = TextEditingController();
  final _searchController = TextEditingController();

  late Stream<List<FashionItem>> _itemsStream;

  @override
  void initState() {
    super.initState();
    _itemsStream = DatabaseHelper().getAllItems();

    // Add listener for search
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {
      _itemsStream = DatabaseHelper().searchItems(_searchController.text.trim());
    });
  }

  void _clearFields() {
    _nameController.clear();
    _categoryController.clear();
    _priceController.clear();
    _sizeController.clear();
  }

  void _addItem() async {
    if (_nameController.text.isEmpty ||
        _categoryController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _sizeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please fill all fields")),
      );
      return;
    }

    try {
      final newItem = FashionItem(
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        price: double.tryParse(_priceController.text) ?? 0.0,
        size: _sizeController.text.trim(),
      );

      await DatabaseHelper().insertItem(newItem);
      _clearFields();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Item added successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error adding item: $e")),
      );
    }
  }

  void _deleteItem(String id) async {
    await DatabaseHelper().deleteItem(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("🗑️ Item deleted")),
    );
  }

  void _updateItem(FashionItem item) {
    _nameController.text = item.name;
    _categoryController.text = item.category;
    _priceController.text = item.price.toStringAsFixed(2);
    _sizeController.text = item.size;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Update Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name")),
            TextField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: "Category")),
            TextField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: "Price"),
                keyboardType: TextInputType.number),
            TextField(
                controller: _sizeController,
                decoration: const InputDecoration(labelText: "Size")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                final updatedItem = FashionItem(
                  id: item.id,
                  name: _nameController.text.trim(),
                  category: _categoryController.text.trim(),
                  price: double.tryParse(_priceController.text) ?? 0.0,
                  size: _sizeController.text.trim(),
                );
                await DatabaseHelper().updateItem(updatedItem);
                Navigator.pop(context);
                _clearFields();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("✏️ Item updated successfully!")),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("❌ Error updating item: $e")),
                );
              }
            },
            child: const Text("Save"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearFields();
            },
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🛍️ Fashion Store Inventory")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Search Bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: "Search by Name or Category",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Add Item Fields
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Product Name")),
            TextField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: "Category")),
            TextField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: "Price"),
                keyboardType: TextInputType.number),
            TextField(
                controller: _sizeController,
                decoration: const InputDecoration(labelText: "Size")),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addItem,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              child: const Text("Add Item"),
            ),
            const SizedBox(height: 10),

            // List of Items
            Expanded(
              child: StreamBuilder<List<FashionItem>>(
                stream: _itemsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final items = snapshot.data!;
                  if (items.isEmpty) {
                    return const Center(child: Text("No fashion items found"));
                  }

                  double avgPrice = items.fold(
                          0.0,
                          (double sum, FashionItem item) =>
                              sum + item.price) /
                      items.length;

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return Card(
                              child: ListTile(
                                title: Text("${item.name} (${item.category})"),
                                subtitle: Text(
                                    "💰 Price: ₹${item.price.toStringAsFixed(2)} | 👕 Size: ${item.size}"),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () => _updateItem(item),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () => _deleteItem(item.id!),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(thickness: 1),
                      Text(
                        "📊 Average Price: ₹${avgPrice.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
