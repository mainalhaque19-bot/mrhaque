import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/worker_provider.dart';
import '../../core/providers/attendance_provider.dart';
import '../../core/models/attendance_record.dart';
import '../../core/utils/app_utils.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  int? _selectedWorkerId;
  List<AttendanceRecord> _monthAttendance = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final workers = context.read<WorkerProvider>().workers;
      if (workers.isNotEmpty) {
        _selectedWorkerId = workers.first.id;
        _loadMonthAttendance();
      }
    });
  }

  Future<void> _loadMonthAttendance() async {
    if (_selectedWorkerId == null) return;
    final month = AppUtils.monthString(_focusedDay);
    final records = await context
        .read<AttendanceProvider>()
        .getWorkerMonthAttendance(_selectedWorkerId!, month);
    setState(() => _monthAttendance = records);
  }

  Color? _getDateColor(DateTime day) {
    final dateStr = AppUtils.monthString(day) + '-' + day.day.toString().padLeft(2, '0');
    try {
      final record = _monthAttendance.firstWhere(
        (r) => r.date == dateStr,
        orElse: () => throw Exception(),
      );
      switch (record.status) {
        case 'P':
          return AppTheme.successGreen;
        case 'A':
          return AppTheme.dangerRed;
        case 'OT':
          return AppTheme.warningOrange;
        default:
          return null;
      }
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final workerProvider = context.watch<WorkerProvider>();
    final workers = workerProvider.workers;
    final isHindi = appProvider.isHindi;

    // Calculate summary
    final presentDays = _monthAttendance.where((r) => r.status == 'P').length;
    final absentDays = _monthAttendance.where((r) => r.status == 'A').length;
    final otDays = _monthAttendance.where((r) => r.status == 'OT').length;
    final totalOtHours = _monthAttendance.fold<double>(0, (s, r) => s + r.otHours);

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'हाजिरी इतिहास' : 'Attendance History'),
      ),
      body: Column(
        children: [
          // Worker selector
          if (workers.isNotEmpty)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonFormField<int>(
                value: _selectedWorkerId,
                decoration: InputDecoration(
                  labelText: isHindi ? 'मजदूर चुनें' : 'Select Worker',
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: workers.map((w) => DropdownMenuItem(
                  value: w.id,
                  child: Text(w.name),
                )).toList(),
                onChanged: (id) {
                  setState(() => _selectedWorkerId = id);
                  _loadMonthAttendance();
                },
              ),
            ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Calendar
                  Card(
                    child: TableCalendar(
                      firstDay: DateTime(2020),
                      lastDay: DateTime.now(),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                      onDaySelected: (selected, focused) {
                        setState(() {
                          _selectedDay = selected;
                          _focusedDay = focused;
                        });
                      },
                      onPageChanged: (focused) {
                        _focusedDay = focused;
                        _loadMonthAttendance();
                      },
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (ctx, day, focusedDay) {
                          final color = _getDateColor(day);
                          if (color == null) return null;
                          return Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.15),
                              shape: BoxShape.circle,
                              border: Border.all(color: color, width: 1.5),
                            ),
                            child: Center(
                              child: Text(
                                '${day.day}',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                      ),
                      calendarStyle: CalendarStyle(
                        selectedDecoration: const BoxDecoration(
                          color: AppTheme.primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Legend(color: AppTheme.successGreen, label: isHindi ? 'उपस्थित' : 'Present'),
                      _Legend(color: AppTheme.dangerRed, label: isHindi ? 'अनुपस्थित' : 'Absent'),
                      _Legend(color: AppTheme.warningOrange, label: 'OT'),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Monthly Summary Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHindi
                                ? AppUtils.formatMonthYear(
                                    AppUtils.monthString(_focusedDay), hindi: true)
                                : AppUtils.formatMonthYear(
                                    AppUtils.monthString(_focusedDay)),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _SummaryItem(
                                label: isHindi ? 'उपस्थित' : 'Present',
                                value: '$presentDays',
                                color: AppTheme.successGreen,
                              ),
                              _SummaryItem(
                                label: isHindi ? 'अनुपस्थित' : 'Absent',
                                value: '$absentDays',
                                color: AppTheme.dangerRed,
                              ),
                              _SummaryItem(
                                label: 'OT Days',
                                value: '$otDays',
                                color: AppTheme.warningOrange,
                              ),
                              _SummaryItem(
                                label: 'OT Hours',
                                value: '${totalOtHours.toStringAsFixed(1)}h',
                                color: AppTheme.primaryBlue,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color),
          ),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}
