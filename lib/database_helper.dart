import 'package:cloud_firestore/cloud_firestore.dart';
import 'fashion_item.dart';

class DatabaseHelper {
  static final CollectionReference fashionCollection =
      FirebaseFirestore.instance.collection('fashion');

  Future<void> insertItem(FashionItem item) async {
    await fashionCollection.add(item.toMap());
  }

  Stream<List<FashionItem>> getAllItems() {
    return fashionCollection.snapshots().map((snapshot) => snapshot.docs
        .map((doc) =>
            FashionItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  Future<void> updateItem(FashionItem item) async {
    if (item.id != null) {
      await fashionCollection.doc(item.id).update(item.toMap());
    }
  }

  Future<void> deleteItem(String id) async {
    await fashionCollection.doc(id).delete();
  }

  /// 🔍 Search Firestore items by name or category (case-insensitive)
  Stream<List<FashionItem>> searchItems(String query) {
    if (query.isEmpty) {
      return getAllItems();
    }

    // Firestore doesn't support case-insensitive queries directly.
    // We'll fetch and filter manually.
    return fashionCollection.snapshots().map((snapshot) {
      final lowerQuery = query.toLowerCase();
      return snapshot.docs
          .map((doc) =>
              FashionItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .where((item) =>
              item.name.toLowerCase().contains(lowerQuery) ||
              item.category.toLowerCase().contains(lowerQuery))
          .toList();
    });
  }
}
