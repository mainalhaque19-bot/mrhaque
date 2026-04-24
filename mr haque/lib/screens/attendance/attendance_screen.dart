import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/attendance_provider.dart';
import '../../core/providers/worker_provider.dart';
import '../../core/models/worker.dart';
import '../../core/utils/app_utils.dart';
import 'attendance_history_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    await context.read<AttendanceProvider>().loadAttendanceForDate(dateStr);
    if (context.read<WorkerProvider>().workers.isEmpty) {
      await context.read<WorkerProvider>().loadWorkers();
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final attendanceProvider = context.watch<AttendanceProvider>();
    final workerProvider = context.watch<WorkerProvider>();
    final isHindi = appProvider.isHindi;
    final workers = workerProvider.workers;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'हाजिरी' : 'Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: isHindi ? 'इतिहास' : 'History',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AttendanceHistoryScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Selector
          _buildDateSelector(isHindi, attendanceProvider),

          // Stats Row
          _buildStatsRow(attendanceProvider, isHindi),

          // Mark All Present button
          _buildMarkAllButton(attendanceProvider, workers, isHindi),

          // Worker List
          Expanded(
            child: attendanceProvider.loading
                ? const Center(child: CircularProgressIndicator())
                : workers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              isHindi
                                  ? 'कोई मजदूर नहीं जोड़ा गया'
                                  : 'No workers added yet',
                              style: const TextStyle(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: workers.length,
                        itemBuilder: (_, i) {
                          final worker = workers[i];
                          final status = attendanceProvider.getStatus(worker.id!);
                          final otHours = attendanceProvider.getOtHours(worker.id!);
                          return _WorkerAttendanceTile(
                            worker: worker,
                            status: status,
                            otHours: otHours,
                            isHindi: isHindi,
                            onMarkP: () => attendanceProvider.markAttendance(
                              worker.id!, 'P', 0,
                            ),
                            onMarkA: () => attendanceProvider.markAttendance(
                              worker.id!, 'A', 0,
                            ),
                            onMarkOT: () => _showOtDialog(worker, attendanceProvider, isHindi),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(bool isHindi, AttendanceProvider provider) {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    return Container(
      color: AppTheme.primaryBlue,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Prev day
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: () {
              setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1)));
              _loadData();
            },
          ),

          Expanded(
            child: GestureDetector(
              onTap: _pickDate,
              child: Column(
                children: [
                  Text(
                    isHindi
                        ? AppUtils.formatDate(dateStr, hindi: true)
                        : AppUtils.formatDate(dateStr),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '📅 Tap to change date',
                    style: TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),

          // Next day
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: _selectedDate.isBefore(DateTime.now())
                ? () {
                    setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1)));
                    _loadData();
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(AttendanceProvider provider, bool isHindi) {
    return Container(
      color: AppTheme.primaryBlue.withOpacity(0.05),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _MiniStat(
            label: isHindi ? 'उपस्थित' : 'Present',
            value: provider.presentCount,
            color: AppTheme.successGreen,
          ),
          _MiniStat(
            label: isHindi ? 'अनुपस्थित' : 'Absent',
            value: provider.absentCount,
            color: AppTheme.dangerRed,
          ),
          _MiniStat(
            label: 'OT',
            value: provider.otCount,
            color: AppTheme.warningOrange,
          ),
          _MiniStat(
            label: isHindi ? 'बाकी' : 'Unmarked',
            value: provider.workersForDate.length -
                provider.presentCount -
                provider.absentCount -
                provider.otCount,
            color: AppTheme.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildMarkAllButton(
    AttendanceProvider provider,
    List<Worker> workers,
    bool isHindi,
  ) {
    if (workers.isEmpty) return const SizedBox.shrink();
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.done_all, size: 18),
              label: Text(
                isHindi ? 'सभी को उपस्थित करें' : 'Mark All Present',
                style: const TextStyle(fontSize: 13),
              ),
              onPressed: () async {
                await provider.markAllPresent();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isHindi
                            ? 'सभी मजदूर उपस्थित मार्क हो गए ✓'
                            : 'All workers marked Present ✓',
                      ),
                      backgroundColor: AppTheme.successGreen,
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showOtDialog(
    Worker worker,
    AttendanceProvider provider,
    bool isHindi,
  ) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${worker.name} - OT Hours'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: isHindi ? 'OT घंटे (जैसे 2, 4)' : 'OT Hours (e.g. 2, 4)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isHindi ? 'रद्द' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final hours = double.tryParse(controller.text) ?? 0;
              provider.markAttendance(worker.id!, 'OT', hours);
              Navigator.pop(ctx);
            },
            child: Text(isHindi ? 'सेव करें' : 'Save'),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _WorkerAttendanceTile extends StatelessWidget {
  final Worker worker;
  final String? status;
  final double otHours;
  final bool isHindi;
  final VoidCallback onMarkP;
  final VoidCallback onMarkA;
  final VoidCallback onMarkOT;

  const _WorkerAttendanceTile({
    required this.worker,
    required this.status,
    required this.otHours,
    required this.isHindi,
    required this.onMarkP,
    required this.onMarkA,
    required this.onMarkOT,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _borderColor.withOpacity(0.3),
          width: 1.5,
        ),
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
          // Avatar
          CircleAvatar(
            radius: 22,
            backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
            child: Text(
              AppUtils.getInitials(worker.name),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Worker Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  worker.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${isHindi ? 'रोज' : 'Daily'}: ${AppUtils.formatCurrency(worker.dailyWage)}',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                if (status == 'OT' && otHours > 0)
                  Text(
                    'OT: ${otHours}h',
                    style: const TextStyle(fontSize: 12, color: AppTheme.warningOrange),
                  ),
              ],
            ),
          ),

          // Attendance buttons
          _AttendanceButton(
            label: 'P',
            selected: status == 'P',
            color: AppTheme.successGreen,
            onTap: onMarkP,
          ),
          const SizedBox(width: 6),
          _AttendanceButton(
            label: 'A',
            selected: status == 'A',
            color: AppTheme.dangerRed,
            onTap: onMarkA,
          ),
          const SizedBox(width: 6),
          _AttendanceButton(
            label: 'OT',
            selected: status == 'OT',
            color: AppTheme.warningOrange,
            onTap: onMarkOT,
            fontSize: 11,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.05);
  }

  Color get _borderColor {
    switch (status) {
      case 'P':
        return AppTheme.successGreen;
      case 'A':
        return AppTheme.dangerRed;
      case 'OT':
        return AppTheme.warningOrange;
      default:
        return Colors.transparent;
    }
  }
}

class _AttendanceButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  final double fontSize;

  const _AttendanceButton({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: selected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : color.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}
