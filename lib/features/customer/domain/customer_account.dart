import 'package:flutter/foundation.dart';
import 'package:uptimex/core/utils/json_read.dart';

/// The signed-in customer portal login (`account` in POST /auth/login and GET /me
/// of the customer API). Every field but [id] may be blank.
@immutable
class CustomerAccount {
  const CustomerAccount({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.company,
    this.cardCode,
  });

  /// Shape (CUSTOMER_API.md): `{id, name, email, phone, company, card_code, password_changed_at}`.
  static CustomerAccount? fromJson(Object? raw) {
    final m = asMap(raw);
    if (m == null) return null;
    final id = asId(m['id']);
    if (id.isEmpty) return null;
    return CustomerAccount(
      id: id,
      name: asString(m['name']),
      email: asString(m['email']),
      phone: asString(m['phone']),
      company: asString(m['company']),
      cardCode: asString(m['card_code']),
    );
  }

  /// Used when the app starts offline with a saved token and no account cached.
  static const offlinePlaceholder = CustomerAccount(id: '');

  final String id;
  final String? name;
  final String? email;
  final String? phone;

  /// The company, e.g. "CFAO MOBILITY KENYA LIMITED".
  final String? company;

  /// SAP CardCode, e.g. "C-TOY-C00011" (also accepted at sign-in).
  final String? cardCode;

  /// What to greet the customer with: the company, else the login name.
  String get displayName => company ?? name ?? email ?? '';

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'company': company,
    'card_code': cardCode,
  };

  @override
  bool operator ==(Object other) =>
      other is CustomerAccount &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.phone == phone &&
      other.company == company &&
      other.cardCode == cardCode;

  @override
  int get hashCode => Object.hash(id, name, email, phone, company, cardCode);
}
