import 'dart:convert';
import 'package:contoh_modul6/config/api_config.dart';
import 'package:contoh_modul6/services/auth_service.dart';

class AdminService {
  static Future<bool> confirmBooking(String bookingId) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$bookingId/confirm',
      );

      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        String message = 'Gagal mengkonfirmasi pemesanan';
        if (response.body.isNotEmpty) {
          try {
            final responseBody = json.decode(response.body);
            message = responseBody['message'] ?? message;
          } catch (_) {}
        }
        throw Exception(message);
      }
    } catch (e) {
      rethrow;
    }
  }
  static Future<bool> completeBooking(String bookingId) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$bookingId/complete',
      );

      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        String message = 'Gagal menyelesaikan pemesanan';
        if (response.body.isNotEmpty) {
          try {
            final responseBody = json.decode(response.body);
            message = responseBody['message'] ?? message;
          } catch (_) {}
        }
        throw Exception(message);
      }
    } catch (e) {
      rethrow;
    }
  }
  static Future<bool> cancelBooking(String bookingId,
      {String reason = 'Dibatalkan oleh admin'}) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$bookingId/cancel',
      );

      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
        body: {'reason': reason},
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        String message = 'Gagal membatalkan pemesanan';
        if (response.body.isNotEmpty) {
          try {
            final responseBody = json.decode(response.body);
            message = responseBody['message'] ?? message;
          } catch (_) {}
        }
        throw Exception(message);
      }
    } catch (e) {
      rethrow;
    }
  }
  static Future<bool> verifyPayment(String paymentId, String status) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$paymentId/verify',
      );

      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
        body: {
          'status': status,
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        String message = 'Gagal memverifikasi pembayaran';
        if (response.body.isNotEmpty) {
          try {
            final responseBody = json.decode(response.body);
            message = responseBody['message'] ?? message;
          } catch (_) {}
        }
        throw Exception(message);
      }
    } catch (e) {
      rethrow;
    }
  }
  static Future<bool> refundPayment(String paymentId,
      {String reason = 'Direfund oleh admin'}) async {
    try {
      final url = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$paymentId/refund',
      );

      final response = await AuthService.authenticatedRequest(
        method: 'PUT',
        url: url,
        body: {'refundReason': reason},
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        String message = 'Gagal memproses refund';
        if (response.body.isNotEmpty) {
          try {
            final responseBody = json.decode(response.body);
            message = responseBody['message'] ?? message;
          } catch (_) {}
        }
        throw Exception(message);
      }
    } catch (e) {
      rethrow;
    }
  }
}
