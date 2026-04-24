import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final isHindi = appProvider.isHindi;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'सेटिंग्स' : 'Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Business Profile
          _SettingsCard(
            title: isHindi ? 'Business Profile' : 'Business Profile',
            children: [
              _EditableField(
                label: isHindi ? 'Business Name' : 'Business Name',
                value: appProvider.businessName,
                icon: Icons.store_rounded,
                onSave: (val) => appProvider.setBusinessName(val),
              ),
            ],
          ),

          // Language
          _SettingsCard(
            title: isHindi ? 'भाषा' : 'Language',
            children: [
              _RadioTile(
                label: 'हिंदी',
                value: 'hindi',
                groupValue: appProvider.language,
                onChanged: appProvider.setLanguage,
              ),
              _RadioTile(
                label: 'English',
                value: 'english',
                groupValue: appProvider.language,
                onChanged: appProvider.setLanguage,
              ),
            ],
          ),

          // Theme
          _SettingsCard(
            title: isHindi ? 'थीम' : 'Theme',
            children: [
              _RadioTile(
                label: isHindi ? 'लाइट' : 'Light',
                value: 'light',
                groupValue: appProvider.themeMode == ThemeMode.light
                    ? 'light'
                    : appProvider.themeMode == ThemeMode.dark
                        ? 'dark'
                        : 'system',
                onChanged: appProvider.setThemeMode,
              ),
              _RadioTile(
                label: isHindi ? 'डार्क' : 'Dark',
                value: 'dark',
                groupValue: appProvider.themeMode == ThemeMode.light
                    ? 'light'
                    : appProvider.themeMode == ThemeMode.dark
                        ? 'dark'
                        : 'system',
                onChanged: appProvider.setThemeMode,
              ),
              _RadioTile(
                label: isHindi ? 'सिस्टम' : 'System',
                value: 'system',
                groupValue: appProvider.themeMode == ThemeMode.light
                    ? 'light'
                    : appProvider.themeMode == ThemeMode.dark
                        ? 'dark'
                        : 'system',
                onChanged: appProvider.setThemeMode,
              ),
            ],
          ),

          // Font Size
          _SettingsCard(
            title: isHindi ? 'फ़ॉन्ट साइज़' : 'Font Size',
            children: [
              _RadioTile(
                label: isHindi ? 'छोटा' : 'Small',
                value: 'small',
                groupValue: appProvider.fontSize,
                onChanged: appProvider.setFontSize,
              ),
              _RadioTile(
                label: isHindi ? 'सामान्य' : 'Medium',
                value: 'medium',
                groupValue: appProvider.fontSize,
                onChanged: appProvider.setFontSize,
              ),
              _RadioTile(
                label: isHindi ? 'बड़ा' : 'Large',
                value: 'large',
                groupValue: appProvider.fontSize,
                onChanged: appProvider.setFontSize,
              ),
            ],
          ),

          // App Version
          Container(
            margin: const EdgeInsets.only(top: 16),
            alignment: Alignment.center,
            child: Text(
              'Staff Khata App v1.0.0\n© 2026 All Rights Reserved',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppTheme.textHint),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
                letterSpacing: 0.3,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _RadioTile extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  const _RadioTile({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<String>(
      title: Text(label, style: const TextStyle(fontSize: 14)),
      value: value,
      groupValue: groupValue,
      activeColor: AppTheme.primaryBlue,
      dense: true,
      onChanged: (v) => onChanged(v!),
    );
  }
}

class _EditableField extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final ValueChanged<String> onSave;

  const _EditableField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onSave,
  });

  @override
  State<_EditableField> createState() => _EditableFieldState();
}

class _EditableFieldState extends State<_EditableField> {
  late TextEditingController _controller;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(widget.icon, size: 20, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: _editing
                ? TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                    autofocus: true,
                    onSubmitted: (val) {
                      widget.onSave(val);
                      setState(() => _editing = false);
                    },
                  )
                : Text(
                    widget.value,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
          ),
          IconButton(
            icon: Icon(
              _editing ? Icons.check_rounded : Icons.edit_rounded,
              size: 20,
              color: AppTheme.primaryBlue,
            ),
            onPressed: () {
              if (_editing) {
                widget.onSave(_controller.text);
              }
              setState(() => _editing = !_editing);
            },
          ),
        ],
      ),
    );
  }
}
