import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final CollectionReference _customerCollection =
      FirebaseFirestore.instance.collection('customers');

  // 1. Thêm Customer
  Future<void> addCustomer(CustomerModel customer) async {
    await _customerCollection.doc(customer.customerId).set(customer.toMap());
  }

  // 2. Lấy Customer theo ID
  Future<CustomerModel?> getCustomerById(String customerId) async {
    DocumentSnapshot doc = await _customerCollection.doc(customerId).get();
    if (doc.exists) {
      return CustomerModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  // Lấy Customer theo Email
  Future<CustomerModel?> getCustomerByEmail(String email) async {
    QuerySnapshot query = await _customerCollection
        .where('email', isEqualTo: email)
        .limit(1)
        .get();
    
    if (query.docs.isNotEmpty) {
      return CustomerModel.fromMap(
        query.docs.first.id, 
        query.docs.first.data() as Map<String, dynamic>
      );
    }
    return null;
  }

  // 3. Lấy tất cả Customers
  Future<List<CustomerModel>> getAllCustomers() async {
    QuerySnapshot querySnapshot = await _customerCollection.get();
    return querySnapshot.docs
        .map((doc) => CustomerModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  // 4. Cập nhật Customer
  Future<void> updateCustomer(CustomerModel customer) async {
    await _customerCollection.doc(customer.customerId).update(customer.toMap());
  }

  // 5. Cập nhật Loyalty Points
  Future<void> updateLoyaltyPoints(String customerId, int points) async {
    await _customerCollection.doc(customerId).update({
      'loyaltyPoints': FieldValue.increment(points),
    });
  }
}
