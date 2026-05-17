import 'package:flutter/material.dart';
import 'package:contoh_modul6/services/auth_service.dart';
import 'package:contoh_modul6/models/user_model.dart';
import 'package:contoh_modul6/screens/auth/login_screen.dart';
import 'package:contoh_modul6/screens/car/car_list_screen.dart';
import 'package:contoh_modul6/screens/admin/car_management_screen.dart';
import 'package:contoh_modul6/screens/admin/admin_booking_confirmation_screen.dart';
import 'package:contoh_modul6/screens/admin/admin_payment_verification_screen.dart';
import 'package:contoh_modul6/screens/user/payment_history_screen.dart';
import 'package:contoh_modul6/screens/user/booking_detail_screen.dart';
import 'package:contoh_modul6/widgets/loading_indicator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _role = 'user';
  String _userName = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final UserModel user = await AuthService.getMe();
      if (mounted) {
        setState(() {
          _role = user.role;
          _userName = user.name;
          _isLoading = false;
        });
      }
    } catch (_) {
      final role = await AuthService.getRole();
      final name = await AuthService.getUserName();
      if (mounted) {
        setState(() {
          _role = role ?? 'user';
          _userName = name ?? 'Pengguna';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Car Rental ${_role.toUpperCase()}'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingIndicator(message: 'Memuat data...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  const Icon(Icons.car_rental, size: 80, color: Color(0xFF1A1A2E)),
                  const SizedBox(height: 24),
                  Text(
                    _role == 'admin' ? 'Halo, Admin!' : 'Selamat Datang, $_userName!',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _role == 'admin' ? 'Kelola operasional rental mobil dari sini' : 'Temukan mobil impian Anda',
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  _role == 'admin' ? _buildAdminMenu() : _buildUserMenu(),
                ],
              ),
            ),
    );
  }

  Widget _buildAdminMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildMenuCard(
          icon: Icons.directions_car,
          title: 'Kelola Mobil (Management Car)',
          subtitle: 'Tambah, edit, & hapus data mobil',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CarManagementScreen())),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.fact_check,
          title: 'Daftar Konfirmasi Sewa',
          subtitle: 'Konfirmasi atau tolak pemesanan',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminBookingConfirmationScreen())),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.payment,
          title: 'Verifikasi Pembayaran',
          subtitle: 'Verifikasi bukti pembayaran & refund',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminPaymentVerificationScreen())),
        ),
      ],
    );
  }

  Widget _buildUserMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildMenuCard(
          icon: Icons.car_rental,
          title: 'Lihat Daftar Mobil (Katalog)',
          subtitle: 'Jelajahi koleksi mobil tersedia',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CarListScreen())),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.receipt_long,
          title: 'Riwayat Pembelian & Sewa',
          subtitle: 'Status: pending, success, failed, refunded',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentHistoryScreen())),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.assignment,
          title: 'Detail Pemesanan',
          subtitle: 'Status: pending, confirmed, active, completed, cancelled',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const BookingDetailScreen())),
        ),
      ],
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 32, color: const Color(0xFF1A1A2E)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
