/// Lifecycle of a printed book order. Ids are shared with the server
/// (functions/src/orders.ts).
enum OrderStatus {
  pendingPayment('pending_payment'),
  paid('paid'),
  inProduction('in_production'),
  shipped('shipped'),
  delivered('delivered'),
  failed('failed'),
  canceled('canceled');

  final String id;
  const OrderStatus(this.id);

  static const List<OrderStatus> paidStatuses = [
    paid,
    inProduction,
    shipped,
    delivered
  ];

  static OrderStatus fromId(String? id) => OrderStatus.values
      .firstWhere((s) => s.id == id, orElse: () => OrderStatus.pendingPayment);
}

class ShippingAddress {
  final String firstName;
  final String lastName;
  final String addressLine1;
  final String? addressLine2;
  final String postCode;
  final String city;
  final String email;
  final String phone;

  /// Delivery is limited to mainland France at launch (VAT and customs
  /// stay simple, see docs/imprimeurs.md).
  static const String country = 'FR';

  const ShippingAddress({
    required this.firstName,
    required this.lastName,
    required this.addressLine1,
    this.addressLine2,
    required this.postCode,
    required this.city,
    required this.email,
    required this.phone,
  });

  /// Mainland France: 01 to 95, Corsica (20xxx) included; overseas
  /// departments (97, 98) excluded.
  static bool isMainlandPostCode(String value) {
    final v = value.trim();
    if (!RegExp(r'^\d{5}$').hasMatch(v)) return false;
    final dept = int.parse(v.substring(0, 2));
    return dept >= 1 && dept <= 95;
  }

  static bool isEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());

  Map<String, dynamic> toJson() => {
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'addressLine1': addressLine1.trim(),
        if ((addressLine2 ?? '').trim().isNotEmpty)
          'addressLine2': addressLine2!.trim(),
        'postCode': postCode.trim(),
        'city': city.trim(),
        'country': country,
        'email': email.trim(),
        'phone': phone.trim(),
      };
}

class BookOrder {
  final String id;
  final String title;
  final int copies;
  final int amountCents;
  final OrderStatus status;
  final DateTime? createdAt;
  final String? trackingUrl;

  const BookOrder({
    required this.id,
    required this.title,
    required this.copies,
    required this.amountCents,
    required this.status,
    this.createdAt,
    this.trackingUrl,
  });

  factory BookOrder.fromJson(String id, Map<String, dynamic> json) {
    final created = json['created_at'];
    return BookOrder(
      id: id,
      title: json['title'] as String? ?? '',
      copies: (json['copies'] as num?)?.toInt() ?? 1,
      amountCents: (json['amount_cents'] as num?)?.toInt() ?? 0,
      status: OrderStatus.fromId(json['status'] as String?),
      // Firestore Timestamp, read without importing cloud_firestore here.
      createdAt:
          created == null ? null : (created as dynamic).toDate() as DateTime,
      trackingUrl: json['tracking_url'] as String?,
    );
  }
}
