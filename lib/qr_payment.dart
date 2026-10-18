import 'package:flutter/material.dart';

// 2 Design Constants
const Color primaryblue = Color(0xFF0F172A);
const Color secondaryblue = Color(0xFF2563EB);

class QrPaymentPage extends StatelessWidget {
  const QrPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Payment', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryblue,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: const Center(
        child: Text(
          'QR Payment Page',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
