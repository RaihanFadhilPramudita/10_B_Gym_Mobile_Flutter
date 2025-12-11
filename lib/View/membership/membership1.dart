import 'package:flutter/material.dart';
import 'package:b_10_gym/api/membership_service.dart';
import 'package:b_10_gym/View/models/Membership.dart';
import 'package:b_10_gym/widgets/bottom_nav.dart';
import 'package:b_10_gym/View/membership/membershipInvoicePage.dart';

class MembershipPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const MembershipPage({super.key, required this.userData});

  @override
  State<MembershipPage> createState() => _MembershipPageState();
}

class _MembershipPageState extends State<MembershipPage> {
  bool isLoading = true;
  Map<String, dynamic>? membershipStatus;
  String? selectedPaymentMethod;

  @override
  void initState() {
    super.initState();
    _checkMembershipStatus();
  }

  Future<void> _checkMembershipStatus() async {
    try {
      setState(() => isLoading = true);
      
      final response = await MembershipService.checkStatus(
        int.parse(widget.userData['id_pelanggan'].toString()),
      );
      
      setState(() {
        membershipStatus = response['data'];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        membershipStatus = null;
      });
      _showErrorDialog('Gagal mengecek status: $e');
    }
  }

  Future<void> _showPaymentMethodDialog(String type) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Metode Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Image.asset('assets/Payment/DANA.png', height: 30),
              title: const Text('DANA'),
              onTap: () => Navigator.pop(context, 'DANA'),
            ),
            ListTile(
              leading: Image.asset('assets/Payment/GoPay.png', height: 30),
              title: const Text('GoPay'),
              onTap: () => Navigator.pop(context, 'GoPay'),
            ),
            ListTile(
              leading: Image.asset('assets/Payment/ShopeePay.png', height: 30),
              title: const Text('ShopeePay'),
              onTap: () => Navigator.pop(context, 'ShopeePay'),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => selectedPaymentMethod = result);
      _subscribe(type);
    }
  }

 Future<void> _subscribe(String type) async {
  try {
    setState(() => isLoading = true);

    // Check current membership status
    final statusResponse = await MembershipService.checkStatus(
      int.parse(widget.userData['id_pelanggan'].toString()),
    );

    if (statusResponse['data']?['has_membership'] == true) {
      _showErrorDialog('Anda sudah memiliki membership aktif');
      setState(() => isLoading = false);
      return;
    }

    // Validate payment method selection
    if (selectedPaymentMethod == null) {
      _showErrorDialog('Silakan pilih metode pembayaran');
      setState(() => isLoading = false);
      return;
    }

    // Process subscription
    final response = await MembershipService.subscribe(
      userId: int.parse(widget.userData['id_pelanggan'].toString()),
      membershipType: type,
      paymentMethod: selectedPaymentMethod!,
    );

    setState(() => isLoading = false);

    if (response['success']) {
      if (!mounted) return;

      // Get membership info for pricing
      final membershipInfo = Membership.types[type]!;

      // Navigate to invoice page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MembershipInvoicePage(
            userData: widget.userData,
            membershipType: type,
            paymentMethod: selectedPaymentMethod!,
            amount: membershipInfo.price,
            adminFee: 2000, // Fixed admin fee
          ),
        ),
      );
    } else {
      _showErrorDialog(response['message']);
    }
  } catch (e) {
    setState(() => isLoading = false);
    _showErrorDialog('Terjadi kesalahan: $e');
  }
}

  Future<void> _renewMembership() async {
    try {
      setState(() => isLoading = true);
      
      final membershipId = membershipStatus?['membership_id'];
      if (membershipId == null) {
        throw Exception('Membership ID tidak ditemukan');
      }

      final response = await MembershipService.renewMembership(membershipId);
      
      setState(() => isLoading = false);

      if (response['success']) {
        _checkMembershipStatus();
        _showSuccessDialog('Membership berhasil diperpanjang!');
      } else {
        _showErrorDialog(response['message']);
      }
    } catch (e) {
      setState(() => isLoading = false);
      _showErrorDialog('Gagal memperpanjang: $e');
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sukses'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFE86333),
          ),
        ),
      );
    }

    final bool hasMembership = membershipStatus?['has_membership'] ?? false;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D1518),
        leading: const BackButton(color: Colors.white),
        title: const Text(
          'Membership',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D1518), Color(0xFF3D2C31)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasMembership) ...[
                _buildActiveMembershipCard(),
                const SizedBox(height: 24),
              ],
              const Text(
                'Pilih Paket Membership',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: Membership.types.entries.map((entry) => 
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.8,
                        child: _buildMembershipCard(entry.key, entry.value),
                      ),
                    ),
                  ).toList(),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Keuntungan Membership',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _buildBenefitCard(
                icon: Icons.star,
                title: 'Akses Prioritas',
                description: 'Dapatkan akses prioritas ke semua fasilitas gym',
              ),
              _buildBenefitCard(
                icon: Icons.local_activity,
                title: 'Member Exclusive Events',
                description: 'Ikuti event khusus untuk member',
              ),
              _buildBenefitCard(
                icon: Icons.card_giftcard,
                title: 'Special Rewards',
                description: 'Kumpulkan poin dan tukarkan dengan hadiah menarik',
              ),
              const SizedBox(height: 32),
              const Text(
                'Cara Berlangganan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _buildStepCard(
                step: '1',
                title: 'Pilih Paket',
                description: 'Pilih paket membership yang sesuai dengan kebutuhanmu',
              ),
              _buildStepCard(
                step: '2',
                title: 'Pilih Pembayaran',
                description: 'Pilih metode pembayaran yang tersedia',
              ),
              _buildStepCard(
                step: '3',
                title: 'Mulai Berlatih',
                description: 'Nikmati semua fasilitas dan mulai berlatih',
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: 2,
        userData: widget.userData,
      ),
    );
  }
  Widget _buildActiveMembershipCard() {
    final int daysLeft = membershipStatus?['days_left'] ?? 0;
    final String endDate = membershipStatus?['end_date'] ?? '';
    
    return Card(
      color: const Color(0xFF2D1518),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: daysLeft <= 7 ? Colors.orange : const Color(0xFFE86333),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.star, color: Colors.yellow),
                const SizedBox(width: 8),
                Text(
                  '${membershipStatus?['membership_type']} Membership',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Aktif hingga: $endDate',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: daysLeft <= 7 ? Colors.orange : Colors.white70,
                ),
                const SizedBox(width: 8),
                Text(
                  'Sisa: $daysLeft hari',
                  style: TextStyle(
                    color: daysLeft <= 7 ? Colors.orange : Colors.white70,
                    fontSize: 16,
                    fontWeight: daysLeft <= 7 ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            if (daysLeft <= 7) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _renewMembership,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE86333),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'Perpanjang Membership',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipCard(String type, MembershipInfo info) {
    final bool isActive = membershipStatus?['membership_type'] == type;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isActive ? const Color(0xFFE86333) : Colors.transparent,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$type Member',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE86333).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Rp ${info.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE86333),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...info.benefits.map((benefit) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFFE86333),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      benefit,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isActive ? null : () => _showPaymentMethodDialog(type),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE86333),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  disabledBackgroundColor: Colors.grey,
                ),
                child: Text(
                  isActive ? 'Active' : 'Subscribe',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE86333).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: const Color(0xFFE86333),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard({
    required String step,
    required String title,
    required String description,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFE86333),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                step,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}