import 'dart:convert';
import 'package:contoh_modul6/config/api_config.dart';
import 'package:contoh_modul6/models/booking_model.dart';
import 'package:contoh_modul6/services/auth_service.dart';

class BookingService {
  static Future<BookingModel> createBooking({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupLocation,
    required String returnLocation,
    String? notes,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}',
    );
    final body = <String, dynamic>{
      'car': carId,
      'startDate': startDate.toIso8601String().split('T').first,
      'endDate': endDate.toIso8601String().split('T').first,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
    };
    if (notes != null && notes.isNotEmpty) {
      body['notes'] = notes;
    }
    final response = await AuthService.authenticatedRequest(
      method: 'POST',
      url: url,
      body: body,
    );
    final responseBody = json.decode(response.body);
    if (response.statusCode == 201) {
      return BookingModel.fromJson(responseBody['data']['booking']);
    } else {
      throw Exception(responseBody['message'] ?? 'Gagal membuat pemesanan');
    }
  }
}
