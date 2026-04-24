import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/cashbook_provider.dart';
import '../../core/utils/app_utils.dart';
import 'add_transaction_screen.dart';

class CashbookScreen extends StatefulWidget {
  const CashbookScreen({super.key});

  @override
  State<CashbookScreen> createState() => _CashbookScreenState();
}

class _CashbookScreenState extends State<CashbookScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CashbookProvider>().loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.watch<AppProvider>().isHindi;
    final cashbook = context.watch<CashbookProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'नकद खाता' : 'Cashbook'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFilterSheet(context, cashbook, isHindi),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Cards
          _buildSummaryRow(cashbook, isHindi),

          // Filter chips
          _buildFilterChips(cashbook, isHindi),

          // Transactions
          Expanded(
            child: cashbook.loading
                ? const Center(child: CircularProgressIndicator())
                : cashbook.transactions.isEmpty
                    ? _EmptyState(isHindi: isHindi)
                    : RefreshIndicator(
                        onRefresh: () => cashbook.loadTransactions(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: cashbook.transactions.length,
                          itemBuilder: (_, i) {
                            final txn = cashbook.transactions[i];
                            return Dismissible(
                              key: Key('txn_${txn.id}'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: AppTheme.dangerRed,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.delete_rounded, color: Colors.white),
                              ),
                              onDismissed: (_) {
                                cashbook.deleteTransaction(txn.id!);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(isHindi ? 'हटाया गया' : 'Deleted'),
                                    action: SnackBarAction(
                                      label: isHindi ? 'वापस' : 'Undo',
                                      onPressed: () {},
                                    ),
                                  ),
                                );
                              },
                              child: _TransactionCard(txn: txn, isHindi: isHindi),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_transaction_fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ).then((_) => cashbook.loadTransactions()),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildSummaryRow(CashbookProvider cashbook, bool isHindi) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryBlueDark, AppTheme.primaryBlue],
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _SummaryCard(
            label: isHindi ? 'आय' : 'Income',
            value: AppUtils.formatCurrency(cashbook.totalIncome),
            icon: Icons.arrow_upward,
            color: const Color(0xFF69F0AE),
          ),
          const SizedBox(width: 12),
          _SummaryCard(
            label: isHindi ? 'व्यय' : 'Expense',
            value: AppUtils.formatCurrency(cashbook.totalExpense),
            icon: Icons.arrow_downward,
            color: const Color(0xFFFF5252),
          ),
          const SizedBox(width: 12),
          _SummaryCard(
            label: isHindi ? 'बैलेंस' : 'Balance',
            value: AppUtils.formatCurrency(cashbook.balance),
            icon: Icons.account_balance_wallet_rounded,
            color: Colors.white,
            highlighted: true,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildFilterChips(CashbookProvider cashbook, bool isHindi) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _FilterChip(
            label: isHindi ? 'सभी' : 'All',
            selected: cashbook.filterType == 'ALL',
            onTap: () => cashbook.setFilter('ALL'),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: isHindi ? 'आय' : 'Income',
            selected: cashbook.filterType == 'INCOME',
            color: AppTheme.successGreen,
            onTap: () => cashbook.setFilter('INCOME'),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: isHindi ? 'व्यय' : 'Expense',
            selected: cashbook.filterType == 'EXPENSE',
            color: AppTheme.dangerRed,
            onTap: () => cashbook.setFilter('EXPENSE'),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context, CashbookProvider cashbook, bool isHindi) {
    // Date filter sheet - simplified
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isHindi ? 'फ़िल्टर' : 'Filter',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(isHindi ? 'इस महीने' : 'This Month'),
              onTap: () {
                final now = DateTime.now();
                final start = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
                cashbook.loadTransactions(startDate: start);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: Text(isHindi ? 'सभी' : 'All Time'),
              onTap: () {
                cashbook.loadTransactions();
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool highlighted;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: highlighted
              ? Colors.white.withOpacity(0.15)
              : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    this.color = AppTheme.primaryBlue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : color,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final dynamic txn;
  final bool isHindi;

  const _TransactionCard({required this.txn, required this.isHindi});

  @override
  Widget build(BuildContext context) {
    final isIncome = txn.type == 'INCOME';
    final color = isIncome ? AppTheme.successGreen : AppTheme.dangerRed;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? Icons.arrow_upward : Icons.arrow_downward,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  txn.note ?? txn.category,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        txn.category,
                        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      AppUtils.formatDateShort(txn.date),
                      style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'}${AppUtils.formatCurrency(txn.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: color,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.05);
  }
}

class _EmptyState extends StatelessWidget {
  final bool isHindi;
  const _EmptyState({required this.isHindi});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            isHindi ? 'कोई लेन-देन नहीं' : 'No transactions yet',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            isHindi ? '+ बटन दबाकर लेन-देन जोड़ें' : 'Tap + to add a transaction',
            style: const TextStyle(fontSize: 14, color: AppTheme.textHint),
          ),
        ],
      ),
    );
  }
}
