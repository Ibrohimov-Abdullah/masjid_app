import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masjid_expenses/services/firebase_service.dart';
import 'package:masjid_expenses/models/transaction.dart';
import 'package:masjid_expenses/utils/formatters.dart';

class TransactionListScreen extends StatefulWidget {
  @override
  _TransactionListScreenState createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  // Delete transaction function
  Future<void> _deleteTransaction(String id) async {
    try {
      await _firebaseService.deleteTransaction(id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tranzaksiya o\'chirildi')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tranzaksiyani o\'chirishda xatolik: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Barcha Tranzaksiyalar', style: TextStyle(fontSize: 20.sp)),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Transaction>>(
        stream: _firebaseService.getTransactions(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Xatolik yuz berdi: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data!;

          if (transactions.isEmpty) {
            return Center(child: Text('Hali tranzaksiyalar mavjud emas'));
          }

          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return Dismissible(
                key: Key(transaction.id),
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.only(right: 20.w),
                  child: Icon(Icons.delete, color: Colors.white, size: 30.w),
                ),
                direction: DismissDirection.endToStart,
                confirmDismiss: (direction) async {
                  // Show confirmation dialog
                  return await showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text("Tranzaksiyani o'chirish"),
                        content: Text("Haqiqatan ham bu tranzaksiyani o'chirmoqchimisiz?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text("Bekor qilish"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text("O'chirish", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      );
                    },
                  );
                },
                onDismissed: (direction) {
                  _deleteTransaction(transaction.id);
                },
                child: ListTile(
                  leading: Icon(
                    transaction.isIncome ? Icons.arrow_circle_up : Icons.arrow_circle_down,
                    color: transaction.isIncome ? Colors.green : Colors.red,
                    size: 30.w,
                  ),
                  title: Text(transaction.description, style: TextStyle(fontSize: 16.sp)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${transaction.date.day}.${transaction.date.month}.${transaction.date.year}',
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      Text(
                        transaction.currency == 'USD' ? 'USD' : 'UZS',
                        style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                  trailing: Text(
                    Formatters.formatNumber(transaction.amount, currency: transaction.currency),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: transaction.isIncome ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}