import 'package:flutter/material.dart';

class CompletedProductionScreen extends StatelessWidget {
  const CompletedProductionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DS sản lượng đã hoàn thành'),
      ),
      body: const Center(
        child: Text('Trang DS sản lượng đã hoàn thành (Template)'),
      ),
    );
  }
}
