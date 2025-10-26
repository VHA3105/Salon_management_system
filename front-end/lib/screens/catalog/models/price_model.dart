import 'package:flutter/foundation.dart';

class Price {
  final String id;
  final String name;
  final double amount;
  final String currency;
  final String? description;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Price({
    required this.id,
    required this.name,
    required this.amount,
    this.currency = 'VND',
    this.description,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Price copyWith({
    String? id,
    String? name,
    double? amount,
    String? currency,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Price(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Price.fromJson(Map<String, dynamic> json) {
    return Price(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'VND',
      description: json['description'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'currency': currency,
        'description': description,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };
}
