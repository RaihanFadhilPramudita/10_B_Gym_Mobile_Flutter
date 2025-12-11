class Membership {
  final int id;
  final String membershipType;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final double price;
  final String paymentStatus;
  final List<String> benefits;

  Membership({
    required this.id,
    required this.membershipType,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.price,
    required this.paymentStatus,
    required this.benefits,
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    return Membership(
      id: json['id_langganan'],
      membershipType: json['membership_type'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      isActive: json['is_active'] == 1,
      price: double.parse(json['price'].toString()),
      paymentStatus: json['payment_status'],
      benefits: List<String>.from(json['benefits'] ?? []),
    );
  }

  int get daysLeft {
    return endDate.difference(DateTime.now()).inDays;
  }

  bool get isExpired {
    return DateTime.now().isAfter(endDate);
  }

  static Map<String, MembershipInfo> types = {
    'Basic': MembershipInfo(
      price: 200000,
      benefits: [
        'Akses alat gym standar',
        'Loker pribadi',
      ],
    ),
    'Premium': MembershipInfo(
      price: 500000,
      benefits: [
        'Semua benefit Basic',
        'Akses kelas fitness',
        'Konsultasi trainer',
      ],
    ),
    'VIP': MembershipInfo(
      price: 1000000,
      benefits: [
        'Semua benefit Premium',
        'Personal trainer dedicated',
        'Nutrisi konsultasi',
        'Akses spa',
      ],
    ),
  };
}

class MembershipInfo {
  final double price;
  final List<String> benefits;

  MembershipInfo({
    required this.price,
    required this.benefits,
  });
}