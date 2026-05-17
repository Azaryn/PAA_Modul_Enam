import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:contoh_modul6/services/auth_service.dart';
import 'package:contoh_modul6/screens/user/payment_screen.dart';
import 'package:contoh_modul6/widgets/loading_indicator.dart';

class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({super.key});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  bool _isLoading = true;
  List<dynamic> _bookings = [];
  String _errorMessage = '';
  String _selectedFilter = 'all';

  final List<String> _statusFilters = [
    'all',
    'pending',
    'confirmed',
    'active',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final queryParams = <String, String>{
        'page': '1',
        'limit': '50',
      };
      if (_selectedFilter != 'all') {
        queryParams['status'] = _selectedFilter;
      }

      final url = Uri.parse(
        'https://car-rental-api-silk.vercel.app/api/bookings',
      ).replace(queryParameters: queryParams);

      final response = await AuthService.authenticatedRequest(
        method: 'GET',
        url: url,
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _bookings = body['data']?['bookings'] ?? [];
          });
        }
      } else {
        throw Exception(body['message'] ?? 'Gagal memuat data pemesanan');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _cancelBooking(String bookingId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan Pemesanan'),
        content: const Text('Apakah Anda yakin ingin membatalkan pemesanan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final url = Uri.parse(
        'https://car-rental-api-silk.vercel.app/api/bookings/$bookingId/cancel',
      );
      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
        body: {'reason': 'Dibatalkan oleh pengguna'},
      );
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pemesanan berhasil dibatalkan'), backgroundColor: Colors.green),
          );
          _fetchBookings();
        }
      } else {
        final body = json.decode(response.body);
        throw Exception(body['message'] ?? 'Gagal membatalkan');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
        );
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.teal;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pemesanan'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _statusFilters.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter == 'all' ? 'Semua' : filter.toUpperCase()),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => _selectedFilter = filter);
                        _fetchBookings();
                      },
                      selectedColor: const Color(0xFF1A1A2E),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                      checkmarkColor: Colors.white,
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator(message: 'Memuat data pemesanan...')
                : _errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_errorMessage, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(onPressed: _fetchBookings, child: const Text('Coba Lagi')),
                          ],
                        ),
                      )
                    : _bookings.isEmpty
                        ? const Center(child: Text('Tidak ada data pemesanan'))
                        : RefreshIndicator(
                            onRefresh: _fetchBookings,
                            child: ListView.builder(
                              itemCount: _bookings.length,
                              itemBuilder: (context, index) {
                                final booking = _bookings[index] as Map<String, dynamic>;
                                return _buildBookingCard(booking);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final status = booking['status'] as String? ?? 'pending';
    final bookingCode = booking['bookingCode'] as String? ?? '-';
    final id = booking['_id'] as String? ?? '';
    final totalPrice = booking['totalPrice'];
    final duration = booking['duration'];
    final pickupLocation = booking['pickupLocation'] as String? ?? '-';
    final returnLocation = booking['returnLocation'] as String? ?? '-';
    final paymentStatus = booking['paymentStatus'] as String? ?? 'unpaid';

    final car = booking['car'];
    final carName = car is Map ? (car['name'] ?? '-') : '-';

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(bookingCode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: _statusColor(status).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(status.toUpperCase(), style: TextStyle(fontSize: 11, color: _statusColor(status), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Mobil: $carName', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Pengambilan: $pickupLocation', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            Text('Pengembalian: $returnLocation', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            if (duration != null) Text('Durasi: $duration hari', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            if (totalPrice != null)
              Text('Total: Rp ${_formatPrice(totalPrice)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
            Text('Pembayaran: ${paymentStatus.toUpperCase()}', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            const SizedBox(height: 8),
            if (status == 'confirmed' && paymentStatus == 'unpaid')
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentScreen(bookingId: id, totalPrice: (totalPrice ?? 0) as num),
                        ),
                      ).then((_) => _fetchBookings());
                    },
                    icon: const Icon(Icons.payment, size: 18),
                    label: const Text('Bayar', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A2E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 2,
                    ),
                  ),
                ),
              ),
            if (status == 'pending')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _cancelBooking(id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    side: const BorderSide(color: Colors.red),
                  ),
                  child: const Text('Batalkan Pemesanan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(dynamic price) {
    String priceStr = (price is int) ? price.toString() : (price as num).toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = priceStr.length - 1; i >= 0; i--) {
      count++;
      result = priceStr[i] + result;
      if (count % 3 == 0 && i != 0) {
        result = '.$result';
      }
    }
    return result;
  }
}
