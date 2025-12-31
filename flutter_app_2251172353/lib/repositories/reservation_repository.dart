import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reservation_model.dart';
import '../models/menu_item_model.dart';
import 'customer_repository.dart';

class ReservationRepository {
  final CollectionReference _reservationCollection =
      FirebaseFirestore.instance.collection('reservations');
  final CustomerRepository _customerRepo = CustomerRepository();

  // 1. Đặt Bàn
  Future<void> createReservation(String customerId, DateTime reservationDate,
      int numberOfGuests, String? specialRequests) async {
    final docRef = _reservationCollection.doc();
    final reservation = ReservationModel(
      reservationId: docRef.id,
      customerId: customerId,
      reservationDate: reservationDate,
      numberOfGuests: numberOfGuests,
      status: 'pending',
      specialRequests: specialRequests,
      orderItems: [],
      serviceCharge: 0,
      discount: 0,
      total: 0,
      paymentStatus: 'pending',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await docRef.set(reservation.toMap());
  }

  // 2. Thêm Món vào Đơn
  Future<void> addItemToReservation(
      String reservationId, MenuItemModel item, int quantity) async {
    DocumentSnapshot doc = await _reservationCollection.doc(reservationId).get();
    if (!doc.exists) throw Exception('Không tìm thấy đơn đặt bàn');

    ReservationModel reservation =
        ReservationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);

    List<OrderItem> updatedItems = List.from(reservation.orderItems);
    int existingIndex = updatedItems.indexWhere((i) => i.itemId == item.itemId);

    if (existingIndex >= 0) {
      OrderItem existing = updatedItems[existingIndex];
      updatedItems[existingIndex] = OrderItem(
        itemId: existing.itemId,
        itemName: existing.itemName,
        quantity: existing.quantity + quantity,
        price: item.price,
        subtotal: (existing.quantity + quantity) * item.price,
      );
    } else {
      updatedItems.add(OrderItem(
        itemId: item.itemId,
        itemName: item.name,
        quantity: quantity,
        price: item.price,
        subtotal: quantity * item.price,
      ));
    }

    double subtotal = updatedItems.fold(0, (sum, i) => sum + i.subtotal);
    double serviceCharge = subtotal * 0.1;
    double total = subtotal + serviceCharge;

    await _reservationCollection.doc(reservationId).update({
      'orderItems': updatedItems.map((i) => i.toMap()).toList(),
      'serviceCharge': serviceCharge,
      'total': total,
      'updatedAt': Timestamp.now(),
    });
  }

  // 3. Xác nhận Đặt Bàn
  Future<void> confirmReservation(String reservationId, String tableNumber) async {
    await _reservationCollection.doc(reservationId).update({
      'status': 'confirmed',
      'tableNumber': tableNumber,
      'updatedAt': Timestamp.now(),
    });
  }

  // 4. Thanh toán
  Future<void> payReservation(String reservationId, String paymentMethod) async {
    DocumentSnapshot doc = await _reservationCollection.doc(reservationId).get();
    ReservationModel res =
        ReservationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);

    var customer = await _customerRepo.getCustomerById(res.customerId);
    if (customer == null) throw Exception('Customer not found');

    double discountFromPoints = customer.loyaltyPoints * 1000.0;
    double maxDiscount = res.total * 0.5;
    double actualDiscount =
        discountFromPoints > maxDiscount ? maxDiscount : discountFromPoints;

    double finalTotal = res.total - actualDiscount;
    int pointsUsed = (actualDiscount / 1000).floor();
    int pointsEarned = (finalTotal * 0.01).floor();

    await _reservationCollection.doc(reservationId).update({
      'discount': actualDiscount,
      'total': finalTotal,
      'paymentMethod': paymentMethod,
      'paymentStatus': 'paid',
      'status': 'completed',
      'updatedAt': Timestamp.now(),
    });

    await _customerRepo.updateLoyaltyPoints(res.customerId, pointsEarned - pointsUsed);
  }

  // 5. Lấy Đặt Bàn (BỎ orderBy ĐỂ TRÁNH LỖI INDEX)
  Future<List<ReservationModel>> getReservationsByCustomer(String customerId) async {
    QuerySnapshot qs = await _reservationCollection
        .where('customerId', isEqualTo: customerId)
        .get();
    return qs.docs
        .map((doc) => ReservationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
        .toList();
  }

  Stream<List<ReservationModel>> getReservationsByCustomerStream(String customerId) {
    return _reservationCollection
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((qs) => qs.docs
            .map((doc) =>
                ReservationModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
            .toList());
  }
}
