import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../models/menu_item_model.dart';
import '../repositories/menu_item_repository.dart';
import 'menu_item_detail_screen.dart';
import 'reservation_screen.dart';
import 'my_reservations_screen.dart';

class HomeScreen extends StatefulWidget {
  final CustomerModel customer;
  const HomeScreen({super.key, required this.customer});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _menuRepo = MenuItemRepository();
  String _searchQuery = '';
  String? _selectedCategory;
  bool _filterVegetarian = false;
  bool _filterSpicy = false;

  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        return Image.memory(base64Decode(base64String), fit: BoxFit.cover, width: double.infinity);
      } catch (e) {
        return const Center(child: Icon(Icons.broken_image));
      }
    } else if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.broken_image)),
      );
    }
    return const Center(child: Icon(Icons.fastfood, size: 50, color: Colors.grey));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant App - 2251172353'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MyReservationsScreen(customer: widget.customer)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ReservationScreen(customer: widget.customer)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Tìm kiếm món ăn...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Appetizer', 'Main Course', 'Dessert', 'Beverage', 'Soup']
                  .map((cat) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: _selectedCategory == (cat == 'All' ? null : cat),
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? (cat == 'All' ? null : cat) : null;
                            });
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Chay'),
                  avatar: const Icon(Icons.eco, size: 16, color: Colors.green),
                  selected: _filterVegetarian,
                  onSelected: (val) => setState(() => _filterVegetarian = val),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Cay'),
                  avatar: const Icon(Icons.whatshot, size: 16, color: Colors.red),
                  selected: _filterSpicy,
                  onSelected: (val) => setState(() => _filterSpicy = val),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<MenuItemModel>>(
              stream: _menuRepo.getMenuItemsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text('Lỗi: ${snapshot.error}'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                var items = snapshot.data!;
                if (_selectedCategory != null) items = items.where((i) => i.category == _selectedCategory).toList();
                if (_filterVegetarian) items = items.where((i) => i.isVegetarian).toList();
                if (_filterSpicy) items = items.where((i) => i.isSpicy).toList();
                if (_searchQuery.isNotEmpty) {
                  items = items.where((i) => 
                    i.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    i.description.toLowerCase().contains(_searchQuery.toLowerCase())
                  ).toList();
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 10, mainAxisSpacing: 10,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return InkWell(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MenuItemDetailScreen(item: item, customer: widget.customer))),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  _buildProductImage(item.imageUrl),
                                  if (!item.isAvailable)
                                    Container(
                                      color: Colors.black54,
                                      child: const Center(child: Text('Hết món', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                    ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Text('${item.price.toStringAsFixed(0)}đ', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                                  Row(
                                    children: [
                                      const Icon(Icons.star, size: 14, color: Colors.amber),
                                      Text(item.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                                      const Spacer(),
                                      if (item.isVegetarian) const Icon(Icons.eco, size: 16, color: Colors.green),
                                      if (item.isSpicy) const Icon(Icons.whatshot, size: 16, color: Colors.red),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
}
