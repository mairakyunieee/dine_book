import 'package:flutter/material.dart';
import '../models/package_model.dart';

const List<MenuPackage> menuPackages = [
  MenuPackage(
    id: 'PKG01',
    name: 'Family Feast',
    description: 'Ideal for family gatherings of 4–6 guests.',
    price: 189.00,
    itemsIncluded: [
      'Grilled Herb Chicken Platter',
      'Garlic Butter Prawns',
      'Truffle Mashed Potatoes',
      'Caesar Salad Bowl',
      '4x Iced Lemon Tea',
    ],
  ),
  MenuPackage(
    id: 'PKG02',
    name: 'Romantic Dinner for Two',
    description: 'A cozy 3-course candlelit meal for couples.',
    price: 149.00,
    itemsIncluded: [
      'Creamy Mushroom Soup',
      'Pan-Seared Salmon or Ribeye Steak',
      'Molten Chocolate Lava Cake',
      '2x Sparkling Berry Fizz',
    ],
  ),
  MenuPackage(
    id: 'PKG03',
    name: 'Executive Lunch Set',
    description: 'Quick, refined set meal for business lunches.',
    price: 59.00,
    itemsIncluded: [
      'Roasted Tomato Soup',
      'Spaghetti Aglio Olio with Chicken',
      'Mini Tiramisu Cup',
      'Iced Americano or Hot Tea',
    ],
  ),
];
