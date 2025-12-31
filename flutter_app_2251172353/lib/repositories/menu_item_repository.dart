import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item_model.dart';

class MenuItemRepository {
  final CollectionReference _menuCollection =
      FirebaseFirestore.instance.collection('menu_items');

  // 1. Thêm MenuItem
  Future<void> addMenuItem(MenuItemModel item) async {
    await _menuCollection.doc(item.itemId).set(item.toMap());
  }

  // 2. Lấy MenuItem theo ID
  Future<MenuItemModel?> getMenuItemById(String itemId) async {
    DocumentSnapshot doc = await _menuCollection.doc(itemId).get();
    if (doc.exists) {
      return MenuItemModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // 3. Lấy tất cả MenuItems
  Future<List<MenuItemModel>> getAllMenuItems() async {
    QuerySnapshot querySnapshot = await _menuCollection.get();
    return querySnapshot.docs
        .map((doc) => MenuItemModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  // 4. Tìm kiếm MenuItems (trong name, description, ingredients)
  // Lưu ý: Firestore không hỗ trợ tìm kiếm full-text mạnh mẽ, 
  // ở đây chúng ta sẽ lấy về rồi lọc hoặc dùng query đơn giản.
  // Theo yêu cầu đề bài, chúng ta sẽ thực hiện lọc phía client hoặc query name.
  Future<List<MenuItemModel>> searchMenuItems(String query) async {
    QuerySnapshot querySnapshot = await _menuCollection.get();
    String q = query.toLowerCase();
    return querySnapshot.docs
        .map((doc) => MenuItemModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .where((item) =>
            item.name.toLowerCase().contains(q) ||
            item.description.toLowerCase().contains(q) ||
            item.ingredients.any((ing) => ing.toLowerCase().contains(q)))
        .toList();
  }

  // 5. Lọc MenuItems
  Future<List<MenuItemModel>> filterMenuItems({
    String? category,
    bool? isVegetarian,
    bool? isSpicy,
  }) async {
    Query query = _menuCollection;

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    if (isVegetarian != null) {
      query = query.where('isVegetarian', isEqualTo: isVegetarian);
    }
    if (isSpicy != null) {
      query = query.where('isSpicy', isEqualTo: isSpicy);
    }

    QuerySnapshot querySnapshot = await query.get();
    return querySnapshot.docs
        .map((doc) => MenuItemModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  // Stream for real-time updates
  Stream<List<MenuItemModel>> getMenuItemsStream() {
    return _menuCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}
