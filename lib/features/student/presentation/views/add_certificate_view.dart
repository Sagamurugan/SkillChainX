import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/student_models.dart';
import '../providers/student_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AddCertificateView extends ConsumerStatefulWidget {
  const AddCertificateView({super.key});

  @override
  ConsumerState<AddCertificateView> createState() => _AddCertificateViewState();
}

class _AddCertificateViewState extends ConsumerState<AddCertificateView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _institutionController = TextEditingController();
  final _credentialIdController = TextEditingController();
  final _dateController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _institutionController.dispose();
    _credentialIdController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateController.text = picked.toIso8601String().split('T')[0];
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(authControllerProvider).valueOrNull;
    final newCert = CertificateModel(
      id: 'cert_${DateTime.now().millisecondsSinceEpoch}',
      studentId: user?.uid ?? 'std_01',
      studentName: user?.name ?? 'Alex Rivera',
      title: _titleController.text.trim(),
      institution: _institutionController.text.trim(),
      issueDate: _dateController.text,
      credentialId: _credentialIdController.text.trim(),
      status: CertificateStatus.pending, // Newly uploaded starts as pending
    );

    await ref.read(studentCertificatesProvider.notifier).addCertificate(newCert);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Certificate submitted for review!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  void _triggerMockOcr() {
    // Show premium loader
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      ),
    );
    
    // Simulate ML Kit text extraction
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.of(context).pop(); // Dismiss loader
        setState(() {
          _titleController.text = 'Google Cloud Certified Associate Cloud Engineer';
          _institutionController.text = 'Google Cloud';
          _credentialIdController.text = 'GCP-ACE-8849';
          _dateController.text = DateTime.now().toIso8601String().split('T')[0];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Form populated via AI OCR Extraction!'),
            backgroundColor: AppColors.accent,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Upload Certificate',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // AI OCR Mock trigger card
              GestureDetector(
                onTap: _triggerMockOcr,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0x2B06B6D4), Color(0x0C3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.document_scanner_rounded,
                          color: AppColors.accent,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scan Document with AI OCR',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Extract details automatically from image/PDF',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Certificate Title',
                        hintText: 'e.g. Flutter Certified Developer',
                        prefixIcon: Icon(Icons.workspace_premium_rounded, color: AppColors.textSecondary),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Enter certificate title' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _institutionController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Issuing Institution',
                        hintText: 'e.g. Coursera, Google, Microsoft',
                        prefixIcon: Icon(Icons.school_rounded, color: AppColors.textSecondary),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Enter issuing institution' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _credentialIdController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Credential ID',
                        hintText: 'e.g. CR-9024-X',
                        prefixIcon: Icon(Icons.fingerprint_rounded, color: AppColors.textSecondary),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Enter credential ID' : null,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Issue Date',
                        hintText: 'YYYY-MM-DD',
                        prefixIcon: Icon(Icons.calendar_today_rounded, color: AppColors.textSecondary),
                      ),
                      onTap: _selectDate,
                      validator: (value) => value == null || value.isEmpty ? 'Select issue date' : null,
                    ),
                    const SizedBox(height: 32),

                    ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Submit Verification Request'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
