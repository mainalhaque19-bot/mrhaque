import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_theme.dart';
import '../core/providers/app_provider.dart';
import 'main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _businessNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int _currentPage = 0;
  String _selectedLanguage = 'hindi';

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      icon: Icons.people_alt_rounded,
      color: AppTheme.primaryBlue,
      titleHindi: 'स्टाफ खाता',
      titleEnglish: 'Staff Khata',
      subtitleHindi: 'अपने सभी कर्मचारियों का हाजिरी और खाता एक जगह पर रखें',
      subtitleEnglish: 'Manage all your staff attendance and accounts in one place',
    ),
    _OnboardingPage(
      icon: Icons.fact_check_rounded,
      color: AppTheme.successGreen,
      titleHindi: 'हाजिरी ट्रैक करें',
      titleEnglish: 'Track Attendance',
      subtitleHindi: 'P / A / OT — एक क्लिक में हाजिरी मार्क करें',
      subtitleEnglish: 'P / A / OT — Mark attendance with one click',
    ),
    _OnboardingPage(
      icon: Icons.sms_rounded,
      color: AppTheme.warningOrange,
      titleHindi: 'Auto SMS भेजें',
      titleEnglish: 'Auto SMS Send',
      subtitleHindi: 'Payment के बाद worker को automatic SMS — कोई manual काम नहीं',
      subtitleEnglish: 'Automatic SMS after payment — no manual work needed',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _businessNameController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _showSetupDialog();
    }
  }

  void _showSetupDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SetupSheet(
        businessNameController: _businessNameController,
        formKey: _formKey,
        selectedLanguage: _selectedLanguage,
        onLanguageChanged: (lang) => setState(() => _selectedLanguage = lang),
        onDone: _complete,
      ),
    );
  }

  void _complete() {
    if (_formKey.currentState!.validate()) {
      final appProvider = context.read<AppProvider>();
      appProvider.setBusinessName(_businessNameController.text.trim());
      appProvider.setLanguage(_selectedLanguage);
      appProvider.setOnboardingDone();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F4FF), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: _showSetupDialog,
                  child: const Text('Skip'),
                ),
              ),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) => _OnboardingPageWidget(page: _pages[i]),
                ),
              ),

              // Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == i
                          ? AppTheme.primaryBlue
                          : AppTheme.primaryBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Next button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1
                          ? 'शुरू करें / Get Started'
                          : 'आगे / Next',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final Color color;
  final String titleHindi;
  final String titleEnglish;
  final String subtitleHindi;
  final String subtitleEnglish;

  const _OnboardingPage({
    required this.icon,
    required this.color,
    required this.titleHindi,
    required this.titleEnglish,
    required this.subtitleHindi,
    required this.subtitleEnglish,
  });
}

class _OnboardingPageWidget extends StatelessWidget {
  final _OnboardingPage page;
  const _OnboardingPageWidget({required this.page});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: page.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(page.icon, size: 72, color: page.color),
          )
              .animate()
              .scale(
                begin: const Offset(0.8, 0.8),
                duration: 500.ms,
                curve: Curves.elasticOut,
              )
              .fadeIn(duration: 300.ms),

          const SizedBox(height: 40),

          Text(
            page.titleHindi,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ).animate(delay: 100.ms).fadeIn(duration: 300.ms).slideY(begin: 0.2),

          const SizedBox(height: 6),

          Text(
            page.titleEnglish,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppTheme.primaryBlue.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ).animate(delay: 150.ms).fadeIn(duration: 300.ms),

          const SizedBox(height: 20),

          Text(
            page.subtitleHindi,
            style: const TextStyle(fontSize: 15, color: AppTheme.textSecondary, height: 1.5),
            textAlign: TextAlign.center,
          ).animate(delay: 200.ms).fadeIn(duration: 300.ms),

          const SizedBox(height: 8),

          Text(
            page.subtitleEnglish,
            style: const TextStyle(fontSize: 13, color: AppTheme.textHint, height: 1.5),
            textAlign: TextAlign.center,
          ).animate(delay: 250.ms).fadeIn(duration: 300.ms),
        ],
      ),
    );
  }
}

class _SetupSheet extends StatelessWidget {
  final TextEditingController businessNameController;
  final GlobalKey<FormState> formKey;
  final String selectedLanguage;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onDone;

  const _SetupSheet({
    required this.businessNameController,
    required this.formKey,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Setup करें / Setup',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: businessNameController,
              decoration: const InputDecoration(
                labelText: 'Business Name / दुकान का नाम',
                prefixIcon: Icon(Icons.store_rounded),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Business name enter karein' : null,
            ),
            const SizedBox(height: 20),
            const Text(
              'भाषा चुनें / Select Language',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _LanguageChip(
                  label: 'हिंदी',
                  value: 'hindi',
                  selected: selectedLanguage == 'hindi',
                  onTap: () => onLanguageChanged('hindi'),
                ),
                const SizedBox(width: 8),
                _LanguageChip(
                  label: 'English',
                  value: 'english',
                  selected: selectedLanguage == 'english',
                  onTap: () => onLanguageChanged('english'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onDone,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('शुरू करें / Start App',
                    style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlue : const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppTheme.primaryBlue
                : const Color(0xFFE0E8FF),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
