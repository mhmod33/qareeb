import 'package:flutter/material.dart';

class PlaceDetailsScreen extends StatelessWidget {
  final String placeId;

  const PlaceDetailsScreen({super.key, required this.placeId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل المكان')),
      body: Center(
        child: Text('Place ID: $placeId'),
      ),
    );
  }
}

