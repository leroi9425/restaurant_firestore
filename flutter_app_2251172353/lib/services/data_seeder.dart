import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

class DataSeeder {
  static Future<void> seedData() async {
    final db = FirebaseFirestore.instance;

    // 1. Seed 5 Customers
    final List<Map<String, dynamic>> customers = [
      {'id': '2251172353', 'name': 'Nguyễn Văn A', 'email': 'vana@gmail.com', 'points': 50},
      {'id': 'CUST002', 'name': 'Trần Thị B', 'email': 'thib@gmail.com', 'points': 0},
      {'id': 'CUST003', 'name': 'Lê Văn C', 'email': 'vanc@gmail.com', 'points': 120},
      {'id': 'CUST004', 'name': 'Phạm Minh D', 'email': 'minhd@gmail.com', 'points': 10},
      {'id': 'CUST005', 'name': 'Hoàng Anh E', 'email': 'anhe@gmail.com', 'points': 200},
    ];

    for (var c in customers) {
      await db.collection('customers').doc(c['id'].toString()).set({
        'fullName': c['name'],
        'email': c['email'],
        'phoneNumber': '090123456${Random().nextInt(9)}',
        'address': 'Hà Nội, Việt Nam',
        'preferences': ['spicy', 'seafood'],
        'loyaltyPoints': c['points'],
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
    }

    // 2. Seed 20 Menu Items
    final List<Map<String, dynamic>> menuItems = [
      // Appetizers
      {'name': 'Khai vị thập cẩm', 'cat': 'Appetizer', 'p': 55000, 'v': true, 's': false},
      {'name': 'Bánh mì tỏi', 'cat': 'Appetizer', 'p': 35000, 'v': true, 's': false},
      {'name': 'Cánh gà chiên mắm', 'cat': 'Appetizer', 'p': 85000, 'v': false, 's': true},
      {'name': 'Gỏi cuốn tôm thịt', 'cat': 'Appetizer', 'p': 45000, 'v': false, 's': false},
      // Main Course
      {'name': 'Phở Bò Đặc Biệt', 'cat': 'Main Course', 'p': 65000, 'v': false, 's': false},
      {'name': 'Bún Chả Hà Nội', 'cat': 'Main Course', 'p': 50000, 'v': false, 's': false},
      {'name': 'Cơm Tấm Sườn Bì', 'cat': 'Main Course', 'p': 45000, 'v': false, 's': false},
      {'name': 'Bò Kho Bánh Mì', 'cat': 'Main Course', 'p': 75000, 'v': false, 's': true},
      {'name': 'Mì Ý Hải Sản', 'cat': 'Main Course', 'p': 95000, 'v': false, 's': false},
      {'name': 'Lẩu Thái Chua Cay', 'cat': 'Main Course', 'p': 250000, 'v': false, 's': true},
      // Soup
      {'name': 'Súp Bào Ngư', 'cat': 'Soup', 'p': 120000, 'v': false, 's': false},
      {'name': 'Súp Bí Đỏ', 'cat': 'Soup', 'p': 40000, 'v': true, 's': false},
      {'name': 'Súp Cua Gà Xé', 'cat': 'Soup', 'p': 35000, 'v': false, 's': false},
      // Beverage
      {'name': 'Cà Phê Sữa Đá', 'cat': 'Beverage', 'p': 25000, 'v': true, 's': false},
      {'name': 'Nước Cam Ép', 'cat': 'Beverage', 'p': 30000, 'v': true, 's': false},
      {'name': 'Trà Đào Cam Sả', 'cat': 'Beverage', 'p': 35000, 'v': true, 's': false},
      // Dessert
      {'name': 'Chè Khúc Bạch', 'cat': 'Dessert', 'p': 30000, 'v': true, 's': false},
      {'name': 'Bánh Flan Trà Xanh', 'cat': 'Dessert', 'p': 20000, 'v': true, 's': false},
      {'name': 'Trái Cây Tô', 'cat': 'Dessert', 'p': 40000, 'v': true, 's': false},
      {'name': 'Kem Trái Dừa', 'cat': 'Dessert', 'p': 50000, 'v': true, 's': false},
    ];

    for (int i = 0; i < menuItems.length; i++) {
      var m = menuItems[i];
      await db.collection('menu_items').doc('ITEM${i + 1}').set({
        'name': m['name'],
        'description': 'Món ăn ngon đậm đà hương vị truyền thống, được chế biến từ nguyên liệu tươi sạch.',
        'category': m['cat'],
        'price': m['p'],
        'imageUrl': 'https://picsum.photos/seed/${i + 50}/400/300',
        'ingredients': ['Nguyên liệu 1', 'Nguyên liệu 2', 'Gia vị'],
        'isVegetarian': m['v'],
        'isSpicy': m['s'],
        'preparationTime': 15 + Random().nextInt(20),
        'isAvailable': true,
        'rating': 4.0 + (Random().nextDouble() * 1.0),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    // 3. Seed 10 Reservations for your ID
    final statuses = ['pending', 'confirmed', 'seated', 'completed', 'cancelled', 'no_show'];
    for (int i = 0; i < 10; i++) {
      String status = statuses[i % statuses.length];
      await db.collection('reservations').doc('RES${i + 1}').set({
        'customerId': '2251172353',
        'reservationDate': Timestamp.fromDate(DateTime.now().add(Duration(days: i))),
        'numberOfGuests': 2 + Random().nextInt(4),
        'tableNumber': status == 'pending' ? null : 'T${10 + i}',
        'status': status,
        'specialRequests': 'Yêu cầu mẫu số $i',
        'orderItems': [
          {
            'itemId': 'ITEM1',
            'itemName': 'Khai vị thập cẩm',
            'quantity': 1,
            'price': 55000.0,
            'subtotal': 55000.0
          }
        ],
        'serviceCharge': 5500.0,
        'discount': 0.0,
        'total': 60500.0,
        'paymentStatus': status == 'completed' ? 'paid' : 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
