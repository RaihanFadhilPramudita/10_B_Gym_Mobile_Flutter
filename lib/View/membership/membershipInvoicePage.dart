import 'package:flutter/material.dart';
import 'package:b_10_gym/View/models/payment_transaction.dart';
import 'package:b_10_gym/widgets/print_invoice_button.dart';
import 'package:b_10_gym/View/home.dart';

class MembershipInvoicePage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String membershipType;
  final String paymentMethod;
  final double amount;
  final double adminFee;

  const MembershipInvoicePage({
    super.key,
    required this.userData,
    required this.membershipType,
    required this.paymentMethod,
    required this.amount,
    required this.adminFee,
  });

  @override
  Widget build(BuildContext context) {
    // Create transaction object for invoice
    final transaction = PaymentTransaction(
      refNumber: PaymentTransaction.generateRefNumber(),
      paymentTime: DateTime.now(),
      paymentMethod: paymentMethod,
      customerName: userData['nama_pelanggan'] ?? 'User',
      amount: amount,
      adminFee: adminFee,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D1518),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => HomeView(userData: userData),
              ),
              (route) => false,
            );
          },
        ),
        title: const Text(
          'Invoice Membership',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'Pendaftaran Membership Berhasil!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                color: Color(0xFF2D1518),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Detail Membership',
                      style: TextStyle(
                        color: Color(0xFF2D1518),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    _buildDetailRow('Nomor Referensi', transaction.refNumber),
                    _buildDetailRow('Waktu Pendaftaran', transaction.formattedPaymentTime),
                    _buildDetailRow('Membership', membershipType),
                    _buildDetailRow('Member', transaction.customerName),
                    _buildDetailRow('Metode Pembayaran', transaction.paymentMethod),
                    _buildDetailRow('Biaya Membership', 'Rp${transaction.amount.toStringAsFixed(0)}'),
                    _buildDetailRow('Biaya Admin', 'Rp${transaction.adminFee.toStringAsFixed(0)}'),
                    const Divider(),
                    _buildDetailRow(
                      'Total Pembayaran',
                      'Rp${(transaction.amount + transaction.adminFee).toStringAsFixed(0)}',
                      isTotal: true,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Status: ',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Berhasil',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            PrintInvoiceButton(
              transaction: transaction,
              additionalInfo: {
                'Membership Type': membershipType,
                'Validity Period': '30 Days',
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomeView(userData: userData),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE86333),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Kembali ke Beranda',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.black87,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}