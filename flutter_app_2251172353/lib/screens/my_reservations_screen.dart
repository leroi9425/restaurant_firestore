import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/customer_model.dart';
import '../models/reservation_model.dart';
import '../repositories/reservation_repository.dart';
import '../repositories/customer_repository.dart';

class MyReservationsScreen extends StatefulWidget {
  final CustomerModel customer;
  const MyReservationsScreen({super.key, required this.customer});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  final _reservationRepo = ReservationRepository();
  final _customerRepo = CustomerRepository();
  late CustomerModel _currentCustomer;

  @override
  void initState() {
    super.initState();
    _currentCustomer = widget.customer;
    _refreshCustomer();
  }

  void _refreshCustomer() async {
    var updated = await _customerRepo.getCustomerById(_currentCustomer.customerId);
    if (updated != null && mounted) {
      setState(() => _currentCustomer = updated);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'seated': return Colors.purple;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      case 'no_show': return Colors.black54;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending': return 'Chờ xác nhận';
      case 'confirmed': return 'Đã xác nhận';
      case 'seated': return 'Đang ngồi tại bàn';
      case 'completed': return 'Đã hoàn thành';
      case 'cancelled': return 'Đã hủy';
      case 'no_show': return 'Không đến';
      default: return status;
    }
  }

  void _confirmPayment(ReservationModel res) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận thanh toán'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tổng tiền: ${res.total.toStringAsFixed(0)}đ'),
            const SizedBox(height: 8),
            Text('Điểm tích lũy hiện có: ${_currentCustomer.loyaltyPoints}'),
            const Text('(Sử dụng điểm sẽ giảm giá tới 50% hóa đơn)', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bỏ qua')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _reservationRepo.payReservation(res.reservationId, 'card');
                _refreshCustomer();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thanh toán và tích điểm thành công!')));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
              }
            },
            child: const Text('Thanh toán ngay'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt bàn của tôi - 2251172353')),
      body: Column(
        children: [
          // Hiển thị loyaltyPoints (Yêu cầu 4.4.2)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.orange.shade700, Colors.orange.shade400]),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars, color: Colors.white, size: 40),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Khách hàng thân thiết', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    Text('${_currentCustomer.loyaltyPoints} Points', 
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReservationModel>>(
              stream: _reservationRepo.getReservationsByCustomerStream(_currentCustomer.customerId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Bạn chưa có lịch sử đặt bàn.'));

                final reservations = snapshot.data!;
                return ListView.builder(
                  itemCount: reservations.length,
                  itemBuilder: (context, index) {
                    final res = reservations[index];
                    return Card(
                      margin: const EdgeInsets.all(10),
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(res.status).withOpacity(0.1),
                          child: Icon(Icons.restaurant, color: _getStatusColor(res.status)),
                        ),
                        // 4.4.1: reservationDate, numberOfGuests, status, total
                        title: Text('Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(res.reservationDate)}', 
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Row(
                          children: [
                            Text('Khách: ${res.numberOfGuests}'),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: _getStatusColor(res.status), borderRadius: BorderRadius.circular(10)),
                              child: Text(_getStatusText(res.status), style: const TextStyle(color: Colors.white, fontSize: 10)),
                            )
                          ],
                        ),
                        trailing: Text('${res.total.toStringAsFixed(0)}đ', 
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                        children: [
                          // 4.4.2: Chi tiết đầy đủ thông tin
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(),
                                _buildDetailRow('Mã đặt bàn:', res.reservationId),
                                _buildDetailRow('Số bàn:', res.tableNumber ?? 'Chưa phân bàn'),
                                _buildDetailRow('Yêu cầu:', res.specialRequests ?? 'Không có'),
                                _buildDetailRow('Ngày tạo:', DateFormat('dd/MM HH:mm').format(res.createdAt)),
                                const SizedBox(height: 10),
                                const Text('Danh sách món đã đặt:', style: TextStyle(fontWeight: FontWeight.bold)),
                                ...res.orderItems.map((item) => Padding(
                                  padding: const EdgeInsets.only(left: 8.0, top: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('• ${item.itemName} x${item.quantity}', style: const TextStyle(fontSize: 13)),
                                      Text('${item.subtotal.toStringAsFixed(0)}đ', style: const TextStyle(fontSize: 13)),
                                    ],
                                  ),
                                )),
                                const Divider(),
                                _buildDetailRow('Phí phục vụ (10%):', '${res.serviceCharge.toStringAsFixed(0)}đ'),
                                if (res.discount > 0) _buildDetailRow('Giảm giá (Loyalty):', '-${res.discount.toStringAsFixed(0)}đ', color: Colors.green),
                                _buildDetailRow('Tổng thanh toán:', '${res.total.toStringAsFixed(0)}đ', isBold: true),
                                
                                // 4.4.2: Nút Thanh toán (chỉ hiện khi status = "seated")
                                if (res.status == 'seated')
                                  Padding(
                                    padding: const EdgeInsets.only(top: 15),
                                    child: ElevatedButton.icon(
                                      onPressed: () => _confirmPayment(res),
                                      icon: const Icon(Icons.payment),
                                      label: const Text('THANH TOÁN NGAY'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.purple,
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(double.infinity, 45),
                                      ),
                                    ),
                                  ),
                                
                                if (res.paymentStatus == 'paid')
                                  const Center(child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text('✅ Đã thanh toán qua ${'card'}', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                  )),
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: color ?? (isBold ? Colors.black : Colors.black87),
            fontSize: isBold ? 15 : 13,
          )),
        ],
      ),
    );
  }
}
