import 'package:cloud_firestore/cloud_firestore.dart';

class Transaction {
  final String id;
  final double amount;
  final String description;
  final DateTime date;
  final bool isIncome;
  final String currency; // 'UZS' or 'USD'

  Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.date,
    required this.isIncome,
    required this.currency,
  });

  factory Transaction.fromMap(Map<String, dynamic> map, String id) {
    // Handle different date formats
    DateTime date;
    if (map['date'] is Timestamp) {
      date = (map['date'] as Timestamp).toDate();
    } else if (map['date'] is DateTime) {
      date = map['date'] as DateTime;
    } else {
      date = DateTime.now();
    }

    // Handle different amount formats
    double amount;
    if (map['amount'] is int) {
      amount = (map['amount'] as int).toDouble();
    } else if (map['amount'] is double) {
      amount = map['amount'] as double;
    } else if (map['amount'] is String) {
      amount = double.tryParse(map['amount'] as String) ?? 0.0;
    } else {
      amount = 0.0;
    }

    return Transaction(
      id: id,
      amount: amount,
      description: map['description'] as String? ?? '',
      date: date,
      isIncome: map['isIncome'] as bool? ?? false,
      currency: map['currency'] as String? ?? 'UZS', // Default to UZS
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'description': description,
      'date': date,
      'isIncome': isIncome,
      'currency': currency,
    };
  }
}