import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';
import '../models/menu_item_model.dart';
import '../models/reservation_model.dart';
import '../repositories/menu_item_repository.dart';
import '../repositories/reservation_repository.dart';

class ReservationScreen extends StatefulWidget {
  final CustomerModel customer;
  const ReservationScreen({super.key, required this.customer});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  final _reservationRepo = ReservationRepository();
  final _menuRepo = MenuItemRepository();
  
  String? _currentReservationId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  final _guestsController = TextEditingController(text: '2');
  final _requestController = TextEditingController();

  void _createReservation() async {
    final DateTime fullDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    try {
      final docRef = FirebaseFirestore.instance.collection('reservations').doc();
      final reservation = ReservationModel(
        reservationId: docRef.id,
        customerId: widget.customer.customerId,
        reservationDate: fullDateTime,
        numberOfGuests: int.parse(_guestsController.text),
        status: 'pending',
        specialRequests: _requestController.text,
        orderItems: [],
        serviceCharge: 0,
        discount: 0,
        total: 0,
        paymentStatus: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await docRef.set(reservation.toMap());
      setState(() => _currentReservationId = docRef.id);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã tạo thông tin đặt bàn. Bây giờ hãy thêm món!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  void _showAddItemDialog() async {
    final items = await _menuRepo.getAllMenuItems();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Chọn món ăn', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    leading: Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover, 
                      errorBuilder: (_, __, ___) => const Icon(Icons.fastfood)),
                    title: Text(item.name),
                    subtitle: Text('${item.price.toStringAsFixed(0)}đ'),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle, color: Colors.orange),
                      onPressed: item.isAvailable ? () async {
                        await _reservationRepo.addItemToReservation(_currentReservationId!, item, 1);
                        if (!mounted) return;
                        Navigator.pop(context);
                      } : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt bàn & Chọn món')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_currentReservationId == null) ...[
              const Text('1. Thông tin đặt bàn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ListTile(
                title: Text('Ngày: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
              ),
              ListTile(
                title: Text('Giờ: ${_selectedTime.format(context)}'),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final picked = await showTimePicker(context: context, initialTime: _selectedTime);
                  if (picked != null) setState(() => _selectedTime = picked);
                },
              ),
              TextField(
                controller: _guestsController,
                decoration: const InputDecoration(labelText: 'Số lượng khách'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: _requestController,
                decoration: const InputDecoration(labelText: 'Yêu cầu đặc biệt (ví dụ: bàn gần cửa sổ)'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _createReservation,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('Tiếp tục chọn món'),
              ),
            ] else ...[
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '2. Danh sách món đã chọn', 
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _showAddItemDialog,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Thêm món'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('reservations').doc(_currentReservationId).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  if (data == null) return const Center(child: Text('Lỗi tải dữ liệu'));
                  final reservation = ReservationModel.fromMap(snapshot.data!.id, data);
                  
                  if (reservation.orderItems.isEmpty) {
                    return const Center(child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('Chưa có món nào được chọn.'),
                    ));
                  }

                  return Column(
                    children: [
                      ...reservation.orderItems.map((item) => Card(
                        child: ListTile(
                          title: Text(item.itemName),
                          subtitle: Text('${item.price.toStringAsFixed(0)}đ x ${item.quantity}'),
                          trailing: Text('${item.subtotal.toStringAsFixed(0)}đ', style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      )),
                      const Divider(thickness: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Phí phục vụ (10%):'),
                          Text('${reservation.serviceCharge.toStringAsFixed(0)}đ'),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TỔNG CỘNG:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text('${reservation.total.toStringAsFixed(0)}đ', 
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orange)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50)
                        ),
                        child: const Text('Hoàn tất đặt bàn'),
                      ),
                    ],
                  );
                },
              ),
            ]
          ],
        ),
      ),
    );
  }
}
