const List<String> bookingStatusFilters = [
  'all',
  'pending',
  'confirmed',
  'active',
  'completed',
  'cancelled',
];
class BookingModel {
  final String? id;
  final String? bookingCode;
  final String? user;
  final String? car;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? duration;
  final double? pricePerDay;
  final double? totalPrice;
  final String status;
  final String? pickupLocation;
  final String? returnLocation;
  final String? notes;
  final String paymentStatus;

  BookingModel({
    this.id,
    this.bookingCode,
    this.user,
    this.car,
    this.startDate,
    this.endDate,
    this.duration,
    this.pricePerDay,
    this.totalPrice,
    this.status = 'pending',
    this.pickupLocation,
    this.returnLocation,
    this.notes,
    this.paymentStatus = 'unpaid',
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['_id'] as String?,
      bookingCode: json['bookingCode'] as String?,
      user: json['user'] is String
          ? json['user'] as String
          : (json['user'] is Map ? json['user']['_id'] as String? : null),
      car: json['car'] is String
          ? json['car'] as String
          : (json['car'] is Map ? json['car']['_id'] as String? : null),
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'].toString())
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'].toString())
          : null,
      duration: json['duration'] as int?,
      pricePerDay: (json['pricePerDay'] as num?)?.toDouble(),
      totalPrice: (json['totalPrice'] as num?)?.toDouble(),
      status: json['status'] as String? ?? 'pending',
      pickupLocation: json['pickupLocation'] as String?,
      returnLocation: json['returnLocation'] as String?,
      notes: json['notes'] as String?,
      paymentStatus: json['paymentStatus'] as String? ?? 'unpaid',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'car': car,
      'startDate': startDate?.toIso8601String().split('T').first,
      'endDate': endDate?.toIso8601String().split('T').first,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }
}
