import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color primaryblue = Color(0xFF0F172A);

class TransactionReceiptPage extends StatefulWidget {
  final String transactionId;
  final String type;
  final String description;
  final String category;
  final double amount;
  final Timestamp? timestamp;
  final String? note;
  final String? recipient;
  final String? sender;

  const TransactionReceiptPage({
    super.key,
    required this.transactionId,
    required this.type,
    required this.description,
    required this.category,
    required this.amount,
    this.timestamp,
    this.note,
    this.recipient,
    this.sender,
  });

  @override
  State<TransactionReceiptPage> createState() => _TransactionReceiptPageState();
}

class _TransactionReceiptPageState extends State<TransactionReceiptPage> {
  final GlobalKey _receiptKey = GlobalKey();
  bool _isSharing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Transaction Receipt',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryblue,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: _isSharing ? null : _shareReceipt,
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Receipt card wrapped with RepaintBoundary for image capture
              RepaintBoundary(key: _receiptKey, child: _buildReceiptCard()),
              const SizedBox(height: 24),
              //Actions Buttons
              //_buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptCard() {
    final isDebit = widget.type == 'debit';
    final statusColor = const Color(0xFF4CAF50);
    final amountText = '\$${widget.amount.toStringAsFixed(2)}';

    String formattedDate = 'Unknow date';
    if (widget.timestamp != null) {
      final date = widget.timestamp!.toDate();
      formattedDate = DateFormat('MMM dd, yyyy . hh:mm a').format(date);
    }
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          //Header section
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                //Success Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isDebit ? 'Payment Sent' : 'Payment Received',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  amountText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          //Status Badge
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildStatusBadge(),
          ),

          //Divider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Divider(color: Colors.grey[300]),
          ),
          //Transaction Details
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 18),
          SizedBox(width: 6),
          Text(
            'Completed',
            style: TextStyle(
              color: Color(0xFF2E7D32),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareReceipt() async {
    setState(() {
      _isSharing = true;
    });
    try {
      //Capture the receipt as image
      final boundary =
          _receiptKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      //Save to temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/receipt_${widget.transactionId}.png');
      await file.writeAsBytes(bytes);

      //Share the file
      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Transaction Receipt - ${widget.description}');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share receipt: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
    }
  }
}
