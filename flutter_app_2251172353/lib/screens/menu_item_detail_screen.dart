import 'package:flutter/material.dart';
import '../models/menu_item_model.dart';
import '../models/customer_model.dart';
import '../repositories/reservation_repository.dart';

class MenuItemDetailScreen extends StatelessWidget {
  final MenuItemModel item;
  final CustomerModel customer;
  final _reservationRepo = ReservationRepository();

  MenuItemDetailScreen({super.key, required this.item, required this.customer});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              item.imageUrl.isNotEmpty ? item.imageUrl : 'https://via.placeholder.com/400x300',
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      Text('${item.price.toStringAsFixed(0)}đ', 
                        style: const TextStyle(fontSize: 20, color: Colors.orange, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber),
                      Text(' ${item.rating}'),
                      const SizedBox(width: 20),
                      const Icon(Icons.timer),
                      Text(' ${item.preparationTime} phút'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Mô tả:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(item.description),
                  const SizedBox(height: 16),
                  const Text('Nguyên liệu:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: item.ingredients.map((ing) => Chip(label: Text(ing))).toList(),
                  ),
                  const SizedBox(height: 16),
                  if (item.isVegetarian || item.isSpicy)
                    Row(
                      children: [
                        if (item.isVegetarian) const Chip(label: Text('Món chay'), avatar: Icon(Icons.eco, color: Colors.green)),
                        if (item.isSpicy) const Chip(label: Text('Món cay'), avatar: Icon(Icons.whatshot, color: Colors.red)),
                      ],
                    ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: item.isAvailable 
                        ? () {
                            // In a real app, we'd select a reservation first or add to a cart
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Vui lòng vào màn hình Đặt bàn để thêm món')),
                            );
                          }
                        : null,
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
                      child: Text(item.isAvailable ? 'Thêm vào đơn (Trong màn hình đặt bàn)' : 'Hết món'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
