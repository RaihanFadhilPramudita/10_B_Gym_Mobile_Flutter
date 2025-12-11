class PaymentTransaction {
  final String refNumber;
  final DateTime paymentTime;
  final String paymentMethod;
  final String customerName;
  final double amount;
  final double adminFee;

  PaymentTransaction({
    required this.refNumber,
    required this.paymentTime,
    required this.paymentMethod,
    required this.customerName,
    required this.amount,
    required this.adminFee,
  });

  // Generate random reference number
  static String generateRefNumber() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return timestamp.substring(timestamp.length - 10);
  }

  // Factory constructor untuk membuat instance baru dengan data otomatis
  factory PaymentTransaction.create({
    required String paymentMethod,
    required String customerName,
    required double amount,
    double adminFee = 2000,
  }) {
    return PaymentTransaction(
      refNumber: generateRefNumber(),
      paymentTime: DateTime.now(),
      paymentMethod: paymentMethod,
      customerName: customerName,
      amount: amount,
      adminFee: adminFee,
    );
  }

  String get formattedPaymentTime {
    return "${paymentTime.day.toString().padLeft(2, '0')}-"
        "${paymentTime.month.toString().padLeft(2, '0')}-"
        "${paymentTime.year}, "
        "${paymentTime.hour.toString().padLeft(2, '0')}:"
        "${paymentTime.minute.toString().padLeft(2, '0')}:"
        "${paymentTime.second.toString().padLeft(2, '0')}";
  }
}