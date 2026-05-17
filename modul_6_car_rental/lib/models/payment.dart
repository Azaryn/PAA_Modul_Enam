
const List<String> paymentStatusFilters = [
  'all',
  'pending',
  'success',
  'failed',
  'refunded',
];

const List<Map<String, String>> paymentMethods = [
  {'value': 'transfer_bank', 'label': 'Transfer Bank'},
  {'value': 'e_wallet', 'label': 'E-Wallet'},
  {'value': 'kartu_kredit', 'label': 'Kartu Kredit'},
  {'value': 'kartu_debit', 'label': 'Kartu Debit'},
  {'value': 'tunai', 'label': 'Tunai'},
];

const List<String> bankList = [
  'BCA',
  'BNI',
  'BRI',
  'Mandiri',
  'CIMB Niaga',
  'Permata',
  'Danamon',
  'BSI',
  'Lainnya',
];

class Payment {
  final String id;
  final String? paymentCode;
  final dynamic booking;
  final dynamic user;
  final String method;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String transactionId;
  final num amount;
  final String status;
  final String? notes;
  final String? proofOfPayment;
  final DateTime? paidAt;
  final DateTime? refundedAt;
  final num? refundAmount;
  final String? refundReason;
  final String? verifiedBy;
  final DateTime? verifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Payment({
    required this.id,
    this.paymentCode,
    this.booking,
    this.user,
    this.method = '',
    this.bankName = '',
    this.accountNumber = '',
    this.accountName = '',
    this.transactionId = '',
    this.amount = 0,
    this.status = 'pending',
    this.notes,
    this.proofOfPayment,
    this.paidAt,
    this.refundedAt,
    this.refundAmount,
    this.refundReason,
    this.verifiedBy,
    this.verifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  
  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      paymentCode: json['paymentCode'] as String?,
      booking: json['booking'],
      user: json['user'],
      method: json['method'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
      transactionId: json['transactionId'] as String? ?? '',
      amount: (json['amount'] as num?) ?? 0,
      status: json['status'] as String? ?? 'pending',
      notes: json['notes'] as String?,
      proofOfPayment: json['proofOfPayment'] as String?,
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'].toString())
          : null,
      refundedAt: json['refundedAt'] != null
          ? DateTime.tryParse(json['refundedAt'].toString())
          : null,
      refundAmount: json['refundAmount'] as num?,
      refundReason: json['refundReason'] as String?,
      verifiedBy: json['verifiedBy'] is String
          ? json['verifiedBy'] as String
          : (json['verifiedBy'] is Map
              ? json['verifiedBy']['_id'] as String?
              : null),
      verifiedAt: json['verifiedAt'] != null
          ? DateTime.tryParse(json['verifiedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  
  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountName': accountName,
      'transactionId': transactionId,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
    };
  }

  String get bookingCode {
    if (booking is Map) {
      return (booking as Map)['bookingCode'] as String? ?? '-';
    }
    return '-';
  }
  
  num? get bookingTotalPrice {
    if (booking is Map) {
      return (booking as Map)['totalPrice'] as num?;
    }
    return null;
  }

  String get userName {
    if (user is Map) {
      return (user as Map)['name'] as String? ?? '-';
    }
    return '-';
  }
}
