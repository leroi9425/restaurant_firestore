import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItemModel {
  final String itemId;
  final String name;
  final String description;
  final String category;
  final double price;
  final String imageUrl;
  final List<String> ingredients;
  final bool isVegetarian;
  final bool isSpicy;
  final int preparationTime;
  final bool isAvailable;
  final double rating;
  final DateTime createdAt;

  MenuItemModel({
    required this.itemId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.ingredients,
    required this.isVegetarian,
    required this.isSpicy,
    required this.preparationTime,
    required this.isAvailable,
    required this.rating,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'imageUrl': imageUrl,
      'ingredients': ingredients,
      'isVegetarian': isVegetarian,
      'isSpicy': isSpicy,
      'preparationTime': preparationTime,
      'isAvailable': isAvailable,
      'rating': rating,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory MenuItemModel.fromMap(String id, Map<String, dynamic> map) {
    // Fix for the error: handle case where ingredients might be a single String or null
    var ingredientsRaw = map['ingredients'];
    List<String> ingredientsList = [];
    if (ingredientsRaw is List) {
      ingredientsList = List<String>.from(ingredientsRaw);
    } else if (ingredientsRaw is String) {
      ingredientsList = [ingredientsRaw];
    }

    return MenuItemModel(
      itemId: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: map['imageUrl'] ?? '',
      ingredients: ingredientsList,
      isVegetarian: map['isVegetarian'] ?? false,
      isSpicy: map['isSpicy'] ?? false,
      preparationTime: map['preparationTime'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: (map['createdAt'] is Timestamp) 
          ? (map['createdAt'] as Timestamp).toDate() 
          : DateTime.now(),
    );
  }
}
