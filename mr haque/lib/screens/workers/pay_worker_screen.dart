import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/payment_provider.dart';
import '../../core/models/worker.dart';
import '../../core/models/payment.dart';
import '../../core/services/sms_service.dart';
import '../../core/utils/app_utils.dart';

class PayWorkerScreen extends StatefulWidget {
  final Worker worker;
  final double netBalance;

  const PayWorkerScreen({
    super.key,
    required this.worker,
    required this.netBalance,
  });

  @override
  State<PayWorkerScreen> createState() => _PayWorkerScreenState();
}

class _PayWorkerScreenState extends State<PayWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _saving = false;
  String _paymentType = 'Salary';

  final List<String> _paymentTypes = ['Salary', 'Advance', 'Bonus', 'Other'];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final amount = double.parse(_amountController.text);
    final note = _noteController.text.isNotEmpty ? _noteController.text : _paymentType;

    try {
      final payment = Payment(
        workerId: widget.worker.id!,
        amount: amount,
        note: note,
        date: AppUtils.todayString(),
      );

      final paymentId = await context.read<PaymentProvider>().addPayment(payment);

      if (!mounted) return;

      // Show SMS / WhatsApp options
      _showPostPaymentOptions(amount, note, paymentId);
    } catch (e) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.dangerRed),
      );
    }
  }

  void _showPostPaymentOptions(double amount, String note, int paymentId) {
    final appProvider = context.read<AppProvider>();
    final isHindi = appProvider.isHindi;
    final newBalance = widget.netBalance - amount;

    final message = SmsService.buildSmsMessage(
      workerName: widget.worker.name,
      amount: amount,
      note: note,
      balance: newBalance,
      businessName: appProvider.businessName,
      language: appProvider.smsLanguage,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success indicator
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppTheme.successGreen,
                size: 36,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isHindi ? 'भुगतान सफल!' : 'Payment Saved!',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              '${AppUtils.formatCurrency(amount)} → ${widget.worker.name}',
              style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 20),

            // SMS Preview
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isHindi ? 'SMS Preview:' : 'SMS Preview:',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, height: 1.4),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.sms_rounded, size: 18),
                    label: Text(isHindi ? 'SMS भेजें' : 'Send SMS'),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final sent = await SmsService.sendSms(
                        widget.worker.phone,
                        message,
                      );
                      if (sent) {
                        await context.read<PaymentProvider>().markSmsSent(paymentId);
                        SmsService.saveSmsToHistory(
                          workerName: widget.worker.name,
                          phone: widget.worker.phone,
                          amount: amount,
                          message: message,
                        );
                      }
                      if (mounted) Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.whatsapp_rounded, size: 18),
                    label: const Text('WhatsApp'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await SmsService.sendWhatsApp(widget.worker.phone, message);
                      if (mounted) Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: Text(isHindi ? 'छोड़ें' : 'Skip'),
            ),
          ],
        ),
      ),
    );
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.watch<AppProvider>().isHindi;
    final dueAmount = widget.netBalance < 0 ? widget.netBalance.abs() : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'भुगतान करें' : 'Pay Worker'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Worker info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryBlue, Color(0xFF1E88E5)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Text(
                        AppUtils.getInitials(widget.worker.name),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.worker.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${isHindi ? 'बाकी' : 'Balance'}: ${AppUtils.formatCurrency(widget.netBalance.abs())} '
                            '${widget.netBalance < 0 ? (isHindi ? '(देना है)' : '(Due)') : (isHindi ? '(एडवांस)' : '(Advance)')}',
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Payment type
              Text(
                isHindi ? 'भुगतान प्रकार' : 'Payment Type',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: _paymentTypes.map((type) {
                  final selected = _paymentType == type;
                  return ChoiceChip(
                    label: Text(type),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _paymentType = type);
                      _noteController.text = type;
                    },
                    selectedColor: AppTheme.primaryBlue,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.textPrimary,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              // Amount
              Text(
                isHindi ? 'राशि (₹) *' : 'Amount (₹) *',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(
                        hintText: '0',
                        prefixText: '₹ ',
                        prefixStyle: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Amount required';
                        if (double.tryParse(v) == null || double.parse(v) <= 0) {
                          return 'Enter valid amount';
                        }
                        return null;
                      },
                    ),
                  ),
                  if (dueAmount > 0)
                    TextButton(
                      onPressed: () => _amountController.text = dueAmount.toStringAsFixed(0),
                      child: Text(
                        isHindi ? 'पूरा बाकी' : 'Full Due',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 16),

              // Note
              Text(
                isHindi ? 'नोट' : 'Note',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  hintText: isHindi ? 'जैसे: Salary, Advance' : 'e.g. Salary, Advance',
                  prefixIcon: const Icon(Icons.note_alt_rounded),
                ),
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.payment_rounded),
                  label: Text(
                    isHindi ? 'भुगतान करें & SMS भेजें' : 'Pay & Send SMS',
                    style: const TextStyle(fontSize: 16),
                  ),
                  onPressed: _saving ? null : _pay,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


