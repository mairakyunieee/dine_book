import 'package:flutter/material.dart';

import '../data/menu_packages.dart';
import 'package_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DineBook'),
        actions: [
          TextButton(
            onPressed: () {
              // TODO: Navigate to LoginScreen
            },
            child: const Text('Login'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Navigate to RegisterScreen
            },
            child: const Text('Register'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.deepOrange.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to The Gourmet Haven',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'Browse our curated menu packages and reserve your table today.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Available Menu Packages',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...menuPackages.map(
            (pkg) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(
                  Icons.restaurant_menu,
                  color: Colors.deepOrange,
                ),
                title: Text(
                  pkg.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${pkg.description}\nRM ${pkg.price.toStringAsFixed(2)}',
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PackageDetailScreen(package: pkg),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
