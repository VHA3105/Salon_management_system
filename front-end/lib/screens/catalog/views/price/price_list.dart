import 'package:flutter/material.dart';

class PriceListScreen extends StatelessWidget {
  const PriceListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bảng giá dịch vụ'),
      ),
      body: const Center(
        child: Text(
          'Tính năng bảng giá đang được phát triển...',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
