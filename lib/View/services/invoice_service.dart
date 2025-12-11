import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';

class InvoiceService {
  static Future<Uint8List> generateInvoice({
    required String customerName,
    required String paymentMethod,
    required String refNumber,
    required String paymentTime,
    required double amount,
    required double adminFee,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              pw.SizedBox(height: 20),
              _buildCustomerDetails(
                customerName: customerName,
                refNumber: refNumber,
              ),
              pw.SizedBox(height: 20),
              _buildPaymentDetails(
                paymentTime: paymentTime,
                paymentMethod: paymentMethod,
                amount: amount,
                adminFee: adminFee,
              ),
              pw.SizedBox(height: 20),
              _buildTermsAndConditions(),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildHeader() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'INVOICE',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'PowerNest Gym',
              style: pw.TextStyle(fontSize: 16),
            ),
          ],
        ),
        pw.Text(
          'Date: ${DateTime.now().toString().split(' ')[0]}',
          style: pw.TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  static pw.Widget _buildCustomerDetails({
    required String customerName,
    required String refNumber,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Customer Details'),
          pw.SizedBox(height: 5),
          pw.Text('Name: $customerName'),
          pw.Text('Reference Number: $refNumber'),
        ],
      ),
    );
  }

  static pw.Widget _buildPaymentDetails({
    required String paymentTime,
    required String paymentMethod,
    required double amount,
    required double adminFee,
  }) {
    final total = amount + adminFee;

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Payment Details',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          _buildPdfRow('Payment Time', paymentTime),
          _buildPdfRow('Payment Method', paymentMethod),
          _buildPdfRow('Amount', 'Rp${amount.toStringAsFixed(0)}'),
          _buildPdfRow('Admin Fee', 'Rp${adminFee.toStringAsFixed(0)}'),
          pw.Divider(),
          _buildPdfRow('Total', 'Rp${total.toStringAsFixed(0)}'),
          _buildPdfRow('Status', 'Success'),
        ],
      ),
    );
  }

  static pw.Row _buildPdfRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label),
        pw.Text(value),
      ],
    );
  }

  static pw.Widget _buildTermsAndConditions() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Terms and Conditions:',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          '1. This is an electronic generated invoice.',
          style: pw.TextStyle(fontSize: 10),
        ),
        pw.Text(
          '2. Please keep this invoice for your records.',
          style: pw.TextStyle(fontSize: 10),
        ),
        pw.Text(
          '3. For any queries related to this invoice, please contact our customer service.',
          style: pw.TextStyle(fontSize: 10),
        ),
      ],
    );
  }
}