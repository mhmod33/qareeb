import 'package:flutter/material.dart';

/// Placeholder search shell; extend with Firestore/backend search later.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بحث')),
      body: const Center(
        child: Text('البحث قريباً'),
      ),
    );
  }
}
