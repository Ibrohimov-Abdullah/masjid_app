import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/transaction.dart';
import '../services/firebase_service.dart';
import '../utils/formatters.dart';
import 'add_income_screen.dart';
import 'add_expense_screen.dart';
import 'transaction_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  double totalIncomeUZS = 0;
  double totalIncomeUSD = 0;
  double totalExpensesUZS = 0;
  double totalExpensesUSD = 0;

  @override
  void initState() {
    super.initState();
    _loadTotals();
  }

  Future<void> _loadTotals() async {
    try {
      final incomeUZS = await _firebaseService.getTotalIncomeUZS();
      final incomeUSD = await _firebaseService.getTotalIncomeUSD();
      final expensesUZS = await _firebaseService.getTotalExpensesUZS();
      final expensesUSD = await _firebaseService.getTotalExpensesUSD();

      setState(() {
        totalIncomeUZS = incomeUZS;
        totalIncomeUSD = incomeUSD;
        totalExpensesUZS = expensesUZS;
        totalExpensesUSD = expensesUSD;
      });
    } catch (e) {
      print('Error loading totals: $e');
    }
  }

  // Delete transaction function
  Future<void> _deleteTransaction(String id) async {
    try {
      await _firebaseService.deleteTransaction(id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tranzaksiya o\'chirildi')),
      );
      _loadTotals(); // Refresh totals after deletion
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tranzaksiyani o\'chirishda xatolik: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalBalanceUZS = totalIncomeUZS - totalExpensesUZS;
    final totalBalanceUSD = totalIncomeUSD - totalExpensesUSD;

    return Scaffold(
      appBar: AppBar(
        title: Text('Masjid Moliya Boshqaruvi',
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Balance Summary
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    Text('Joriy Balans', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10.h),
                    Text(Formatters.formatNumber(totalBalanceUZS, currency: 'UZS'),
                        style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.green[700])),
                    if (totalBalanceUSD > 0) SizedBox(height: 5.h),
                    if (totalBalanceUSD > 0)
                      Text(Formatters.formatNumber(totalBalanceUSD, currency: 'USD'),
                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.green[700])),
                    SizedBox(height: 20.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text('Daromad', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                            Text(Formatters.formatNumber(totalIncomeUZS, currency: 'UZS'),
                                style: TextStyle(fontSize: 14.sp, color: Colors.green)),
                            if (totalIncomeUSD > 0)
                              Text(Formatters.formatNumber(totalIncomeUSD, currency: 'USD'),
                                  style: TextStyle(fontSize: 12.sp, color: Colors.green)),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Xarajat', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                            Text(Formatters.formatNumber(totalExpensesUZS, currency: 'UZS'),
                                style: TextStyle(fontSize: 14.sp, color: Colors.red)),
                            if (totalExpensesUSD > 0)
                              Text(Formatters.formatNumber(totalExpensesUSD, currency: 'USD'),
                                  style: TextStyle(fontSize: 12.sp, color: Colors.red)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.add, size: 24.w),
                    label: Text('Daromad Qo\'shish', style: TextStyle(fontSize: 16.sp)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AddIncomeScreen()),
                      ).then((_) => _loadTotals());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.remove, size: 24.w),
                    label: Text('Xarajat Qo\'shish', style: TextStyle(fontSize: 16.sp)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AddExpenseScreen()),
                      ).then((_) => _loadTotals());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            // Recent Transactions Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('So\'nggi Tranzaksiyalar', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TransactionListScreen()),
                    );
                  },
                  child: Text('Barchasini Ko\'rish', style: TextStyle(fontSize: 14.sp)),
                ),
              ],
            ),

            // Recent Transactions List
            Expanded(
              child: StreamBuilder<List<Transaction>>(
                stream: _firebaseService.getTransactions(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Xatolik yuz berdi: ${snapshot.error}'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text('Hali tranzaksiyalar mavjud emas'));
                  }

                  final transactions = snapshot.data!.take(5).toList();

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
                          subtitle: Text(
                            '${transaction.date.day}.${transaction.date.month}.${transaction.date.year}',
                            style: TextStyle(fontSize: 12.sp),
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
            ),
          ],
        ),
      ),
    );
  }
}