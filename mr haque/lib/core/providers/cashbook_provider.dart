import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/payment.dart';

class CashbookProvider extends ChangeNotifier {
  List<CashbookTransaction> _transactions = [];
  bool _loading = false;
  double _totalIncome = 0;
  double _totalExpense = 0;
  String _filterType = 'ALL'; // ALL, INCOME, EXPENSE

  List<CashbookTransaction> get transactions {
    if (_filterType == 'ALL') return _transactions;
    return _transactions.where((t) => t.type == _filterType).toList();
  }

  bool get loading => _loading;
  double get totalIncome => _totalIncome;
  double get totalExpense => _totalExpense;
  double get balance => _totalIncome - _totalExpense;
  String get filterType => _filterType;

  Future<void> loadTransactions({
    String? startDate,
    String? endDate,
  }) async {
    _loading = true;
    notifyListeners();
    try {
      final maps = await DatabaseHelper.instance.getTransactions(
        startDate: startDate,
        endDate: endDate,
      );
      _transactions = maps.map((m) => CashbookTransaction.fromMap(m)).toList();
      _calculateTotals();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _calculateTotals() {
    _totalIncome = _transactions
        .where((t) => t.type == 'INCOME')
        .fold(0, (sum, t) => sum + t.amount);
    _totalExpense = _transactions
        .where((t) => t.type == 'EXPENSE')
        .fold(0, (sum, t) => sum + t.amount);
  }

  Future<int> addTransaction(CashbookTransaction transaction) async {
    final id =
        await DatabaseHelper.instance.insertTransaction(transaction.toMap());
    await loadTransactions();
    return id;
  }

  Future<void> deleteTransaction(int id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    _calculateTotals();
    notifyListeners();
  }

  void setFilter(String type) {
    _filterType = type;
    notifyListeners();
  }

  Future<Map<String, dynamic>> getMonthlySummary(String month) async {
    return await DatabaseHelper.instance.getCashbookSummary(month);
  }
}

