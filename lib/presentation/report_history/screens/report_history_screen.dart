import 'package:flutter/material.dart';

class ReportHistoryScreen extends StatelessWidget {
  const ReportHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử báo cáo'),
      ),
      body: const Center(
        child: Text('Trang lịch sử báo cáo (Template)'),
      ),
    );
  }
}
