import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/worker_provider.dart';
import '../../core/providers/attendance_provider.dart';
import '../../core/providers/cashbook_provider.dart';
import '../../core/utils/app_utils.dart';
import '../workers/add_worker_screen.dart';
import '../attendance/attendance_screen.dart';
import '../cashbook/add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String _today = AppUtils.todayString();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<WorkerProvider>().loadWorkers(),
      context.read<AttendanceProvider>().loadAttendanceForDate(_today),
      context.read<AttendanceProvider>().loadTodaySummary(_today),
      context.read<CashbookProvider>().loadTransactions(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final workerProvider = context.watch<WorkerProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final cashbookProvider = context.watch<CashbookProvider>();
    final isHindi = appProvider.isHindi;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.primaryBlue,
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: _buildHeader(
                appProvider, workerProvider, attendanceProvider,
                cashbookProvider, isHindi,
              ),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: _buildQuickActions(context, isHindi),
            ),

            // Stats Cards
            SliverToBoxAdapter(
              child: _buildStatsRow(attendanceProvider, workerProvider, isHindi),
            ),

            // Recent Transactions
            SliverToBoxAdapter(
              child: _buildRecentTransactions(cashbookProvider, isHindi),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    AppProvider appProvider,
    WorkerProvider workerProvider,
    AttendanceProvider attendanceProvider,
    CashbookProvider cashbookProvider,
    bool isHindi,
  ) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryBlueDark, AppTheme.primaryBlue, Color(0xFF1E88E5)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHindi ? 'नमस्ते 👋' : 'Hello 👋',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appProvider.businessName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Language toggle
                  GestureDetector(
                    onTap: () => appProvider.setLanguage(
                      isHindi ? 'english' : 'hindi',
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: Text(
                        isHindi ? 'EN' : 'हि',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              // Date
              Text(
                isHindi ? AppUtils.todayHindi() : AppUtils.formatDate(_today),
                style: const TextStyle(color: Colors.white60, fontSize: 13),
              ),

              const SizedBox(height: 20),

              // Balance Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHindi ? 'कुल बैलेंस' : 'Cash Balance',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppUtils.formatCurrency(cashbookProvider.balance),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.arrow_upward, color: Color(0xFF69F0AE), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              AppUtils.formatCurrency(cashbookProvider.totalIncome),
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.arrow_downward, color: Color(0xFFFF5252), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              AppUtils.formatCurrency(cashbookProvider.totalExpense),
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isHindi) {
    final actions = [
      _QuickAction(
        icon: Icons.person_add_rounded,
        label: isHindi ? 'मजदूर जोड़ें' : 'Add Worker',
        color: AppTheme.primaryBlue,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddWorkerScreen()),
        ).then((_) => context.read<WorkerProvider>().loadWorkers()),
      ),
      _QuickAction(
        icon: Icons.fact_check_rounded,
        label: isHindi ? 'हाजिरी' : 'Attendance',
        color: AppTheme.successGreen,
        onTap: () {},
      ),
      _QuickAction(
        icon: Icons.add_card_rounded,
        label: isHindi ? 'लेन-देन' : 'Transaction',
        color: AppTheme.warningOrange,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ).then((_) => context.read<CashbookProvider>().loadTransactions()),
      ),
      _QuickAction(
        icon: Icons.picture_as_pdf_rounded,
        label: isHindi ? 'रिपोर्ट' : 'Reports',
        color: const Color(0xFF9C27B0),
        onTap: () {},
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isHindi ? 'त्वरित कार्य' : 'Quick Actions',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: actions
                .map((a) => Expanded(child: _QuickActionCard(action: a)))
                .toList(),
          ),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildStatsRow(
    AttendanceProvider attendanceProvider,
    WorkerProvider workerProvider,
    bool isHindi,
  ) {
    final todayPresent = attendanceProvider.presentCount;
    final todayAbsent = attendanceProvider.absentCount;
    final todayOT = attendanceProvider.otCount;
    final total = workerProvider.totalWorkers;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isHindi ? 'आज की हाजिरी' : "Today's Attendance",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatCard(
                value: '$todayPresent',
                label: isHindi ? 'उपस्थित' : 'Present',
                color: AppTheme.successGreen,
                icon: Icons.check_circle_rounded,
              ),
              const SizedBox(width: 10),
              _StatCard(
                value: '$todayAbsent',
                label: isHindi ? 'अनुपस्थित' : 'Absent',
                color: AppTheme.dangerRed,
                icon: Icons.cancel_rounded,
              ),
              const SizedBox(width: 10),
              _StatCard(
                value: '$todayOT',
                label: 'OT',
                color: AppTheme.warningOrange,
                icon: Icons.schedule_rounded,
              ),
              const SizedBox(width: 10),
              _StatCard(
                value: '$total',
                label: isHindi ? 'कुल' : 'Total',
                color: AppTheme.primaryBlue,
                icon: Icons.people_rounded,
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }

  Widget _buildRecentTransactions(CashbookProvider cashbookProvider, bool isHindi) {
    final recentTxns = cashbookProvider.transactions.take(5).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isHindi ? 'हाल के लेन-देन' : 'Recent Transactions',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: Text(isHindi ? 'सब देखें' : 'See All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recentTxns.isEmpty)
            _EmptyState(
              icon: Icons.receipt_long_rounded,
              message: isHindi
                  ? 'कोई लेन-देन नहीं'
                  : 'No transactions yet',
            )
          else
            ...recentTxns.map((t) => _TransactionTile(transaction: t)),
        ],
      ),
    ).animate(delay: 300.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1);
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

class _QuickActionCard extends StatelessWidget {
  final _QuickAction action;
  const _QuickActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: action.onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: action.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: action.color.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Icon(action.icon, color: action.color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              action.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final IconData icon;
  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final dynamic transaction;
  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'INCOME';
    final color = isIncome ? AppTheme.successGreen : AppTheme.dangerRed;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? Icons.arrow_upward : Icons.arrow_downward,
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.note ?? transaction.category,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  transaction.category,
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${AppUtils.formatCurrency(transaction.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: color,
                ),
              ),
              Text(
                AppUtils.formatDateShort(transaction.date),
                style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(icon, size: 48, color: Colors.grey[300]),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),
        ],
      ),
    );
  }
}
