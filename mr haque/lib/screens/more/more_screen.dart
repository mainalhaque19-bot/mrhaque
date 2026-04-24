import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../notes/notes_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/sms_settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final isHindi = appProvider.isHindi;

    final sections = [
      _MenuSection(
        title: isHindi ? 'टूल्स' : 'Tools',
        items: [
          _MenuItem(
            icon: Icons.note_alt_rounded,
            label: isHindi ? 'नोट्स' : 'Notes',
            subtitle: isHindi ? 'त्वरित नोट्स सेव करें' : 'Save quick notes',
            color: const Color(0xFF9C27B0),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotesScreen()),
            ),
          ),
          _MenuItem(
            icon: Icons.picture_as_pdf_rounded,
            label: isHindi ? 'रिपोर्ट' : 'Reports',
            subtitle: isHindi ? 'PDF रिपोर्ट बनाएं' : 'Generate PDF reports',
            color: const Color(0xFFE91E63),
            onTap: () => _showProFeature(context, isHindi),
          ),
          _MenuItem(
            icon: Icons.sms_rounded,
            label: isHindi ? 'SMS इतिहास' : 'SMS History',
            subtitle: isHindi ? 'भेजे गए SMS देखें' : 'View sent messages',
            color: AppTheme.warningOrange,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SmsSettingsScreen()),
            ),
          ),
        ],
      ),
      _MenuSection(
        title: isHindi ? 'सेटिंग्स' : 'Settings',
        items: [
          _MenuItem(
            icon: Icons.settings_rounded,
            label: isHindi ? 'ऐप सेटिंग्स' : 'App Settings',
            subtitle: isHindi ? 'थीम, भाषा, बैकअप' : 'Theme, language, backup',
            color: AppTheme.primaryBlue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          _MenuItem(
            icon: Icons.sms_outlined,
            label: isHindi ? 'SMS सेटिंग्स' : 'SMS Settings',
            subtitle: isHindi ? 'टेम्पलेट, भाषा कस्टमाइज़' : 'Customize template, language',
            color: AppTheme.successGreen,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SmsSettingsScreen()),
            ),
          ),
        ],
      ),
      _MenuSection(
        title: isHindi ? 'Pro Plan' : 'Pro Plan',
        items: [
          _MenuItem(
            icon: Icons.workspace_premium_rounded,
            label: isHindi ? 'Pro में अपग्रेड करें' : 'Upgrade to Pro',
            subtitle: '₹149/month — Unlimited SMS, Cloud Sync, Excel Export',
            color: const Color(0xFFFF6F00),
            onTap: () => _showProSheet(context, isHindi),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6F00),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'PRO',
                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
      _MenuSection(
        title: isHindi ? 'जानकारी' : 'About',
        items: [
          _MenuItem(
            icon: Icons.info_outline_rounded,
            label: isHindi ? 'ऐप के बारे में' : 'About App',
            subtitle: 'Staff Khata v1.0.0',
            color: AppTheme.textSecondary,
            onTap: () => _showAboutDialog(context, isHindi),
          ),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'अधिक' : 'More'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: sections.map((s) => _MenuSectionWidget(section: s)).toList(),
      ),
    );
  }

  void _showProFeature(BuildContext context, bool isHindi) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isHindi ? 'Pro feature — Upgrade करें' : 'Pro feature — Upgrade to unlock'),
        action: SnackBarAction(
          label: isHindi ? 'Upgrade' : 'Upgrade',
          onPressed: () => _showProSheet(context, isHindi),
        ),
      ),
    );
  }

  void _showProSheet(BuildContext context, bool isHindi) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.workspace_premium_rounded, size: 48, color: Color(0xFFFF6F00)),
            const SizedBox(height: 12),
            const Text(
              'Staff Khata Pro',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              '₹149/month or ₹999/year (30% off)',
              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            ...[
              '✅ Unlimited Workers',
              '✅ Unlimited Auto SMS',
              '✅ Bulk SMS to all workers',
              '✅ Cloud Sync & Backup',
              '✅ Detailed PDF Reports',
              '✅ Excel Export',
              '✅ Custom SMS Template',
              '✅ Up to 3 Businesses',
            ].map((f) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(f, style: const TextStyle(fontSize: 14)),
                )),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6F00),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('7-Day Free Trial शुरू करें', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context, bool isHindi) {
    showAboutDialog(
      context: context,
      applicationName: 'Staff Khata',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.people_alt_rounded, size: 40, color: AppTheme.primaryBlue),
      children: [
        const Text('Staff management app for small businesses.'),
        const SizedBox(height: 8),
        const Text('Attendance | Khata | Notes | Auto SMS'),
      ],
    );
  }
}

class _MenuSection {
  final String title;
  final List<_MenuItem> items;
  const _MenuSection({required this.title, required this.items});
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final Widget? trailing;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.trailing,
  });
}

class _MenuSectionWidget extends StatelessWidget {
  final _MenuSection section;
  const _MenuSectionWidget({required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            section.title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: section.items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: item.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.icon, color: item.color, size: 22),
                    ),
                    title: Text(
                      item.label,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    subtitle: Text(
                      item.subtitle,
                      style: const TextStyle(fontSize: 12, color: AppTheme.textHint),
                    ),
                    trailing: item.trailing ??
                        const Icon(Icons.chevron_right_rounded, color: AppTheme.textHint),
                    onTap: item.onTap,
                  ),
                  if (i < section.items.length - 1)
                    const Divider(height: 1, indent: 70),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
