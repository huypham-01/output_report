import 'package:flutter/material.dart';

class ProductionReportScreen extends StatelessWidget {
  const ProductionReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Báo cáo sản lượng'),
      ),
      body: const Center(
        child: Text('Trang báo cáo sản lượng (Template)'),
      ),
    );
  }
}
