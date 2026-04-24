import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/worker_provider.dart';
import '../../core/models/worker.dart';
import '../../core/utils/app_utils.dart';

class AddWorkerScreen extends StatefulWidget {
  final Worker? worker; // null = add, non-null = edit

  const AddWorkerScreen({super.key, this.worker});

  @override
  State<AddWorkerScreen> createState() => _AddWorkerScreenState();
}

class _AddWorkerScreenState extends State<AddWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _wageController = TextEditingController();
  DateTime _joiningDate = DateTime.now();
  String? _photoPath;
  bool _saving = false;

  bool get isEditing => widget.worker != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final w = widget.worker!;
      _nameController.text = w.name;
      _phoneController.text = w.phone;
      _wageController.text = w.dailyWage.toStringAsFixed(0);
      _photoPath = w.photoPath;
      try {
        _joiningDate = DateTime.parse(w.joiningDate);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _wageController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _joiningDate = picked);
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
      maxWidth: 400,
    );
    if (xFile != null) setState(() => _photoPath = xFile.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final worker = Worker(
      id: widget.worker?.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      dailyWage: double.tryParse(_wageController.text) ?? 0,
      joiningDate: AppUtils.todayString().substring(0, 7) + '-' +
          _joiningDate.day.toString().padLeft(2, '0'),
      photoPath: _photoPath,
    );

    final workerProvider = context.read<WorkerProvider>();
    if (isEditing) {
      await workerProvider.updateWorker(worker.copyWith(
        joiningDate: '${_joiningDate.year}-${_joiningDate.month.toString().padLeft(2, '0')}-${_joiningDate.day.toString().padLeft(2, '0')}',
      ));
    } else {
      await workerProvider.addWorker(worker.copyWith(
        joiningDate: '${_joiningDate.year}-${_joiningDate.month.toString().padLeft(2, '0')}-${_joiningDate.day.toString().padLeft(2, '0')}',
      ));
    }

    setState(() => _saving = false);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.watch<AppProvider>().isHindi;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? (isHindi ? 'मजदूर संपादित करें' : 'Edit Worker')
              : (isHindi ? 'नया मजदूर जोड़ें' : 'Add New Worker'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo
              Center(
                child: GestureDetector(
                  onTap: _pickPhoto,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.primaryBlue.withOpacity(0.3),
                        width: 2,
                      ),
                      image: _photoPath != null
                          ? DecorationImage(
                              image: FileImage(File(_photoPath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _photoPath == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.camera_alt_rounded,
                                  color: AppTheme.primaryBlue, size: 28),
                              const SizedBox(height: 4),
                              Text(
                                isHindi ? 'फ़ोटो' : 'Photo',
                                style: const TextStyle(
                                    fontSize: 11, color: AppTheme.primaryBlue),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              _SectionLabel(isHindi ? 'मजदूर का नाम *' : 'Worker Name *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: isHindi ? 'जैसे: रमेश कुमार' : 'e.g. Ramesh Kumar',
                  prefixIcon: const Icon(Icons.person_rounded),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Name required' : null,
              ),

              const SizedBox(height: 16),

              _SectionLabel(isHindi ? 'मोबाइल नंबर' : 'Mobile Number'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: isHindi ? '10 अंक का नंबर' : '10 digit number',
                  prefixIcon: const Icon(Icons.phone_rounded),
                ),
              ),

              const SizedBox(height: 16),

              _SectionLabel(isHindi ? 'दैनिक मजदूरी (₹) *' : 'Daily Wage (₹) *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _wageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: isHindi ? 'जैसे: 500' : 'e.g. 500',
                  prefixIcon: const Icon(Icons.currency_rupee_rounded),
                  suffixText: isHindi ? 'प्रति दिन' : '/day',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wage required';
                  if (double.tryParse(v) == null) return 'Invalid amount';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              _SectionLabel(isHindi ? 'शामिल होने की तारीख' : 'Joining Date'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0E8FF)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          color: AppTheme.primaryBlue, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        AppUtils.formatDate(
                          '${_joiningDate.year}-${_joiningDate.month.toString().padLeft(2, '0')}-${_joiningDate.day.toString().padLeft(2, '0')}',
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right_rounded, color: AppTheme.textHint),
                    ],
                  ),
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
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    isEditing
                        ? (isHindi ? 'अपडेट करें' : 'Update Worker')
                        : (isHindi ? 'मजदूर जोड़ें' : 'Add Worker'),
                    style: const TextStyle(fontSize: 16),
                  ),
                  onPressed: _saving ? null : _save,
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

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppTheme.textSecondary,
      ),
    );
  }
}
