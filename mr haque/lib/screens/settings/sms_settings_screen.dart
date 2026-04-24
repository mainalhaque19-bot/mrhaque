import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/services/sms_service.dart';
import '../../core/utils/app_utils.dart';

class SmsSettingsScreen extends StatefulWidget {
  const SmsSettingsScreen({super.key});

  @override
  State<SmsSettingsScreen> createState() => _SmsSettingsScreenState();
}

class _SmsSettingsScreenState extends State<SmsSettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final isHindi = appProvider.isHindi;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'SMS सेटिंग्स' : 'SMS Settings'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: isHindi ? 'सेटिंग्स' : 'Settings'),
            Tab(text: isHindi ? 'इतिहास' : 'History'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _SettingsTab(appProvider: appProvider, isHindi: isHindi),
          _HistoryTab(isHindi: isHindi),
        ],
      ),
    );
  }
}

class _SettingsTab extends StatefulWidget {
  final AppProvider appProvider;
  final bool isHindi;

  const _SettingsTab({required this.appProvider, required this.isHindi});

  @override
  State<_SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<_SettingsTab> {
  late TextEditingController _templateController;
  bool _editingTemplate = false;

  @override
  void initState() {
    super.initState();
    _templateController = TextEditingController(text: widget.appProvider.smsTemplate);
  }

  @override
  void dispose() {
    _templateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ap = widget.appProvider;
    final isHindi = widget.isHindi;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // SMS Language
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHindi ? 'SMS भाषा' : 'SMS Language',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              ...['hindi', 'english', 'hinglish'].map((lang) {
                return RadioListTile<String>(
                  title: Text(
                    lang == 'hindi' ? 'हिंदी' : lang == 'english' ? 'English' : 'Hinglish (Mix)',
                    style: const TextStyle(fontSize: 14),
                  ),
                  value: lang,
                  groupValue: ap.smsLanguage,
                  activeColor: AppTheme.primaryBlue,
                  dense: true,
                  onChanged: (v) => ap.setSmsLanguage(v!),
                );
              }),
            ],
          ),
        ),

        // SMS Template
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isHindi ? 'SMS टेम्पलेट' : 'SMS Template',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _editingTemplate ? Icons.check_rounded : Icons.edit_rounded,
                      color: AppTheme.primaryBlue,
                      size: 20,
                    ),
                    onPressed: () {
                      if (_editingTemplate) {
                        ap.setSmsTemplate(_templateController.text);
                      }
                      setState(() => _editingTemplate = !_editingTemplate);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _editingTemplate
                  ? TextField(
                      controller: _templateController,
                      maxLines: 7,
                      decoration: const InputDecoration(),
                    )
                  : Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        ap.smsTemplate,
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ),
              const SizedBox(height: 8),
              Text(
                isHindi
                    ? 'Variables: [Worker Name], [Amount], [Note], [Balance], [Business Name]'
                    : 'Variables: [Worker Name], [Amount], [Note], [Balance], [Business Name]',
                style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
              ),
            ],
          ),
        ),

        // Preview
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHindi ? 'SMS Preview (Sample)' : 'SMS Preview (Sample)',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  SmsService.buildSmsMessage(
                    workerName: 'Ramesh Kumar',
                    amount: 5000,
                    note: 'Salary',
                    balance: -2000,
                    businessName: ap.businessName,
                    language: ap.smsLanguage,
                  ),
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoryTab extends StatelessWidget {
  final bool isHindi;
  const _HistoryTab({required this.isHindi});

  @override
  Widget build(BuildContext context) {
    final history = SmsService.getSmsHistory();

    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sms_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              isHindi ? 'कोई SMS इतिहास नहीं' : 'No SMS history yet',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: history.length,
      itemBuilder: (_, i) {
        final item = history[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE8F5E9),
                child: Icon(Icons.sms_rounded, color: AppTheme.successGreen, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['worker_name']?.toString() ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    Text(
                      item['phone']?.toString() ?? '',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppUtils.formatCurrency((item['amount'] as num?)?.toDouble() ?? 0),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
                  ),
                  Text(
                    _formatTimestamp(item['timestamp']?.toString() ?? ''),
                    style: const TextStyle(fontSize: 11, color: AppTheme.textHint),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTimestamp(String ts) {
    try {
      final dt = DateTime.parse(ts);
      return AppUtils.formatDateShort(
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}',
      );
    } catch (_) {
      return '';
    }
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: child,
    );
  }
}
