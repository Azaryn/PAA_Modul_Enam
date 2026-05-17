import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:contoh_modul6/models/payment.dart';
import 'package:contoh_modul6/services/auth_service.dart';
import 'package:contoh_modul6/widgets/loading_indicator.dart';

class AdminPaymentVerificationScreen extends StatefulWidget {
  const AdminPaymentVerificationScreen({super.key});

  @override
  State<AdminPaymentVerificationScreen> createState() =>
      _AdminPaymentVerificationScreenState();
}

class _AdminPaymentVerificationScreenState
    extends State<AdminPaymentVerificationScreen> {
  bool _isLoading = true;
  List<dynamic> _payments = [];
  String _errorMessage = '';
  String _selectedFilter = 'all';



  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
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
        'https://car-rental-api-silk.vercel.app/api/payments',
      ).replace(queryParameters: queryParams);

      final response = await AuthService.authenticatedRequest(
        method: 'GET',
        url: url,
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _payments = body['data']?['payments'] ?? [];
          });
        }
      } else {
        throw Exception(body['message'] ?? 'Gagal memuat data pembayaran');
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

  Future<void> _verifyPayment(String paymentId, String status) async {
    try {
      final url = Uri.parse(
        'https://car-rental-api-silk.vercel.app/api/payments/$paymentId/verify',
      );
      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
        body: {
          'status': status,
          'notes': status == 'success' ? 'Pembayaran dikonfirmasi' : 'Pembayaran ditolak',
        },
      );
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(status == 'success' ? 'Pembayaran berhasil diverifikasi' : 'Pembayaran ditolak'),
              backgroundColor: Colors.green,
            ),
          );
          _fetchPayments();
        }
      } else {
        final body = json.decode(response.body);
        throw Exception(body['message'] ?? 'Gagal memverifikasi');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _refundPayment(String paymentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Proses Refund'),
        content: const Text('Apakah Anda yakin ingin memproses refund?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Ya, Refund'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final url = Uri.parse(
        'https://car-rental-api-silk.vercel.app/api/payments/$paymentId/refund',
      );
      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
        body: {'refundReason': 'Direfund oleh admin'},
      );
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Refund berhasil diproses'), backgroundColor: Colors.green),
          );
          _fetchPayments();
        }
      } else {
        final body = json.decode(response.body);
        throw Exception(body['message'] ?? 'Gagal memproses refund');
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
      case 'success':
        return Colors.green;
      case 'failed':
        return Colors.red;
      case 'refunded':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Pembayaran'),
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
                children: paymentStatusFilters.map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter == 'all' ? 'Semua' : filter.toUpperCase()),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => _selectedFilter = filter);
                        _fetchPayments();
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
                ? const LoadingIndicator(message: 'Memuat data pembayaran...')
                : _errorMessage.isNotEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_errorMessage, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                            const SizedBox(height: 16),
                            ElevatedButton(onPressed: _fetchPayments, child: const Text('Coba Lagi')),
                          ],
                        ),
                      )
                    : _payments.isEmpty
                        ? const Center(child: Text('Tidak ada data pembayaran'))
                        : RefreshIndicator(
                            onRefresh: _fetchPayments,
                            child: ListView.builder(
                              itemCount: _payments.length,
                              itemBuilder: (context, index) {
                                final payment = _payments[index] as Map<String, dynamic>;
                                return _buildPaymentCard(payment);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final status = payment['status'] as String? ?? 'pending';
    final paymentCode = payment['paymentCode'] as String? ?? '-';
    final id = payment['_id'] as String? ?? '';
    final amount = payment['amount'];
    final method = payment['method'] as String? ?? '-';
    final bankName = payment['bankName'] as String? ?? '';
    final accountName = payment['accountName'] as String? ?? '';

    final booking = payment['booking'];
    final bookingCode = booking is Map ? (booking['bookingCode'] ?? '-') : '-';

    final user = payment['user'];
    final userName = user is Map ? (user['name'] ?? '-') : '-';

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
                  child: Text(paymentCode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: _statusColor(status).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: Text(status.toUpperCase(), style: TextStyle(fontSize: 11, color: _statusColor(status), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Booking: $bookingCode', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Pembayar: $userName', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            Text('Metode: ${method.replaceAll('_', ' ').toUpperCase()}', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            if (bankName.isNotEmpty)
              Text('Bank: $bankName ${accountName.isNotEmpty ? '- $accountName' : ''}', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            if (amount != null)
              Text('Jumlah: Rp ${_formatPrice(amount)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            if (status == 'pending')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _verifyPayment(id, 'success'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A2E),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Setujui', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _verifyPayment(id, 'failed'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: const BorderSide(color: Colors.red),
                      ),
                      child: const Text('Tolak', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            if (status == 'success')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _refundPayment(id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    side: const BorderSide(color: Colors.blue),
                  ),
                  child: const Text('Proses Refund', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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
