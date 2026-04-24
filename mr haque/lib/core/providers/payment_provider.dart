import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/payment.dart';

class PaymentProvider extends ChangeNotifier {
  List<Payment> _payments = [];
  bool _loading = false;
  double _totalPaid = 0;

  List<Payment> get payments => _payments;
  bool get loading => _loading;
  double get totalPaid => _totalPaid;

  Future<void> loadWorkerPayments(int workerId) async {
    _loading = true;
    notifyListeners();
    try {
      final maps = await DatabaseHelper.instance.getWorkerPayments(workerId);
      _payments = maps.map((m) => Payment.fromMap(m)).toList();
      _totalPaid = await DatabaseHelper.instance.getWorkerTotalPaid(workerId);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<int> addPayment(Payment payment) async {
    final id = await DatabaseHelper.instance.insertPayment(payment.toMap());
    await loadWorkerPayments(payment.workerId);
    return id;
  }

  Future<void> markSmsSent(int paymentId) async {
    final timestamp = DateTime.now().toIso8601String();
    await DatabaseHelper.instance.updatePaymentSms(paymentId, timestamp);
    // Update local list
    final idx = _payments.indexWhere((p) => p.id == paymentId);
    if (idx != -1) {
      notifyListeners();
    }
  }

  Future<double> getWorkerEarnings(
      int workerId, String month, double dailyWage) async {
    final summary =
        await DatabaseHelper.instance.getAttendanceSummary(workerId, month);
    final presentDays = (summary['present_days'] ?? 0) as int;
    final otDays = (summary['ot_days'] ?? 0) as int;
    final totalOtHours = (summary['total_ot_hours'] ?? 0).toDouble();

    // present days salary + OT earnings
    final baseSalary = presentDays * dailyWage;
    final otRate = dailyWage / 8; // hourly rate
    final otEarnings = totalOtHours * otRate;

    return baseSalary + otEarnings;
  }
}
