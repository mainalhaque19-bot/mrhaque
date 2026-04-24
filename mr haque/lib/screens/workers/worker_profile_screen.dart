import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/worker_provider.dart';
import '../../core/providers/payment_provider.dart';
import '../../core/providers/attendance_provider.dart';
import '../../core/models/worker.dart';
import '../../core/models/payment.dart';
import '../../core/utils/app_utils.dart';
import 'add_worker_screen.dart';
import 'pay_worker_screen.dart';

class WorkerProfileScreen extends StatefulWidget {
  final int workerId;
  const WorkerProfileScreen({super.key, required this.workerId});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Worker? _worker;
  final String _currentMonth = AppUtils.currentMonthString();
  double _totalEarnings = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final worker = await context.read<WorkerProvider>().getWorker(widget.workerId);
    setState(() => _worker = worker);

    if (worker != null) {
      await context.read<PaymentProvider>().loadWorkerPayments(widget.workerId);
      final earnings = await context.read<PaymentProvider>().getWorkerEarnings(
        widget.workerId,
        _currentMonth,
        worker.dailyWage,
      );
      setState(() => _totalEarnings = earnings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.watch<AppProvider>().isHindi;
    final paymentProvider = context.watch<PaymentProvider>();

    if (_worker == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final worker = _worker!;
    final netBalance = _totalEarnings - paymentProvider.totalPaid;

    return Scaffold(
      appBar: AppBar(
        title: Text(worker.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddWorkerScreen(worker: worker)),
            ).then((_) => _loadData()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Worker Header
          Container(
            color: AppTheme.primaryBlue,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(
                    AppUtils.getInitials(worker.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        worker.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, color: Colors.white60, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            worker.phone.isEmpty
                                ? (isHindi ? 'नंबर नहीं' : 'No phone')
                                : worker.phone,
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                      Text(
                        '${AppUtils.formatCurrency(worker.dailyWage)} / ${isHindi ? 'दिन' : 'day'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Financial Summary
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFF0F4FF),
            child: Row(
              children: [
                _FinanceStat(
                  label: isHindi ? 'कमाई (इस महीने)' : 'Earned (Month)',
                  value: AppUtils.formatCurrency(_totalEarnings),
                  color: AppTheme.successGreen,
                ),
                _FinanceStat(
                  label: isHindi ? 'भुगतान किया' : 'Total Paid',
                  value: AppUtils.formatCurrency(paymentProvider.totalPaid),
                  color: AppTheme.primaryBlue,
                ),
                _FinanceStat(
                  label: isHindi ? 'बाकी है' : 'Balance',
                  value: AppUtils.formatCurrency(netBalance.abs()),
                  color: netBalance < 0
                      ? AppTheme.dangerRed
                      : AppTheme.warningOrange,
                  subtitle: netBalance < 0
                      ? (isHindi ? 'देना है' : 'Due')
                      : (isHindi ? 'एडवांस' : 'Advance'),
                ),
              ],
            ),
          ),

          // Pay Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.payments_rounded),
                label: Text(
                  isHindi ? 'भुगतान करें' : 'Pay Worker',
                  style: const TextStyle(fontSize: 16),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PayWorkerScreen(
                      worker: worker,
                      netBalance: netBalance,
                    ),
                  ),
                ).then((_) => _loadData()),
              ),
            ),
          ),

          // Tabs
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: isHindi ? 'भुगतान इतिहास' : 'Payments'),
              Tab(text: isHindi ? 'हाजिरी' : 'Attendance'),
            ],
            labelColor: AppTheme.primaryBlue,
            unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: AppTheme.primaryBlue,
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Payments Tab
                _PaymentsTab(payments: paymentProvider.payments, isHindi: isHindi),
                // Attendance Tab (simplified)
                Center(
                  child: Text(isHindi ? 'हाजिरी इतिहास' : 'Attendance history'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FinanceStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String? subtitle;

  const _FinanceStat({
    required this.label,
    required this.value,
    required this.color,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );
  }
}

class _PaymentsTab extends StatelessWidget {
  final List<Payment> payments;
  final bool isHindi;

  const _PaymentsTab({required this.payments, required this.isHindi});

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.payment_rounded, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              isHindi ? 'कोई भुगतान नहीं' : 'No payments yet',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: payments.length,
      itemBuilder: (_, i) {
        final payment = payments[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.payments_rounded,
                    color: AppTheme.successGreen, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.note ?? (isHindi ? 'भुगतान' : 'Payment'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      AppUtils.formatDate(payment.date),
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppUtils.formatCurrency(payment.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  if (payment.smsSent)
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sms_rounded, size: 12, color: AppTheme.successGreen),
                        SizedBox(width: 2),
                        Text('SMS', style: TextStyle(fontSize: 10, color: AppTheme.successGreen)),
                      ],
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
