import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:contoh_modul6/models/payment.dart';
import 'package:contoh_modul6/services/auth_service.dart';
import 'package:contoh_modul6/widgets/loading_indicator.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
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
        title: const Text('Riwayat Pembelian & Sewa'),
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
                ? const LoadingIndicator(message: 'Memuat riwayat pembayaran...')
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
                        ? const Center(child: Text('Tidak ada riwayat pembayaran'))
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
    final amount = payment['amount'];
    final method = payment['method'] as String? ?? '-';
    final bankName = payment['bankName'] as String? ?? '';

    final booking = payment['booking'];
    final bookingCode = booking is Map ? (booking['bookingCode'] ?? '-') : '-';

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
            Text('Metode: ${method.replaceAll('_', ' ').toUpperCase()}', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            if (bankName.isNotEmpty)
              Text('Bank: $bankName', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
            if (amount != null)
              Text('Jumlah: Rp ${_formatPrice(amount)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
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
