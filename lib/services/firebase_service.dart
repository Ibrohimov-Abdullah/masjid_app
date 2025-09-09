import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:masjid_expenses/models/transaction.dart' as tr;

class FirebaseService {
  final CollectionReference transactionsCollection =
  FirebaseFirestore.instance.collection('transactions');

  // Add a new transaction
  Future<void> addTransaction(tr.Transaction transaction) async {
    try {
      await transactionsCollection.add(transaction.toMap());
    } catch (e) {
      log('Error adding transaction: $e');
      throw e;
    }
  }

  // Delete a transaction
  Future<void> deleteTransaction(String id) async {
    try {
      await transactionsCollection.doc(id).delete();
    } catch (e) {
      log('Error deleting transaction: $e');
      rethrow;
    }
  }

  // Get all transactions
  Stream<List<tr.Transaction>> getTransactions() {
    return transactionsCollection
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return tr.Transaction.fromMap(data, doc.id);
    })
        .toList());
  }

  // Get total income in UZS
  Future<double> getTotalIncomeUZS() async {
    try {
      final querySnapshot = await transactionsCollection
          .where('isIncome', isEqualTo: true)
          .where('currency', isEqualTo: 'UZS')
          .get();

      double total = 0.0;
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final amount = data['amount'];
        if (amount is int) {
          total += amount.toDouble();
        } else if (amount is double) {
          total += amount;
        } else if (amount is String) {
          total += double.tryParse(amount) ?? 0.0;
        }
      }
      return total;
    } catch (e) {
      log('Error getting total income UZS: $e');
      return 0.0;
    }
  }

  // Get total income in USD
  Future<double> getTotalIncomeUSD() async {
    try {
      final querySnapshot = await transactionsCollection
          .where('isIncome', isEqualTo: true)
          .where('currency', isEqualTo: 'USD')
          .get();

      double total = 0.0;
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final amount = data['amount'];
        if (amount is int) {
          total += amount.toDouble();
        } else if (amount is double) {
          total += amount;
        } else if (amount is String) {
          total += double.tryParse(amount) ?? 0.0;
        }
      }
      return total;
    } catch (e) {
      log('Error getting total income USD: $e');
      return 0.0;
    }
  }

  // Get total expenses in UZS
  Future<double> getTotalExpensesUZS() async {
    try {
      final querySnapshot = await transactionsCollection
          .where('isIncome', isEqualTo: false)
          .where('currency', isEqualTo: 'UZS')
          .get();

      double total = 0.0;
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final amount = data['amount'];
        if (amount is int) {
          total += amount.toDouble();
        } else if (amount is double) {
          total += amount;
        } else if (amount is String) {
          total += double.tryParse(amount) ?? 0.0;
        }
      }
      return total;
    } catch (e) {
      log('Error getting total expenses UZS: $e');
      return 0.0;
    }
  }

  // Get total expenses in USD
  Future<double> getTotalExpensesUSD() async {
    try {
      final querySnapshot = await transactionsCollection
          .where('isIncome', isEqualTo: false)
          .where('currency', isEqualTo: 'USD')
          .get();

      double total = 0.0;
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final amount = data['amount'];
        if (amount is int) {
          total += amount.toDouble();
        } else if (amount is double) {
          total += amount;
        } else if (amount is String) {
          total += double.tryParse(amount) ?? 0.0;
        }
      }
      return total;
    } catch (e) {
      log('Error getting total expenses USD: $e');
      return 0.0;
    }
  }
}