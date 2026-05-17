import 'dart:convert';
import 'package:contoh_modul6/config/api_config.dart';
import 'package:contoh_modul6/services/auth_service.dart';

class PaymentService {
  static Future<bool> createPayment({
    required String bookingId,
    required String method,
    required String bankName,
    required String accountNumber,
    required String accountName,
    required String transactionId,
    String? notes,
  }) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}',
      );
      final body = <String, dynamic>{
        'bookingId': bookingId,
        'method': method,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'accountName': accountName,
        'transactionId': transactionId,
      };
      if (notes != null && notes.isNotEmpty) {
        body['notes'] = notes;
      }
      final response = await AuthService.authenticatedRequest(
        method: 'POST',
        url: url,
        body: body,
      );
      if (response.statusCode == 201) {
        return true;
      } else {
        final responseBody = json.decode(response.body);
        throw Exception(responseBody['message'] ?? 'Gagal membuat pembayaran');
      }
    } catch (e) {
      rethrow;
    }
  }
}
