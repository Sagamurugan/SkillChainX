import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/student_models.dart';
import '../providers/student_provider.dart';

class AddInternshipView extends ConsumerStatefulWidget {
  const AddInternshipView({super.key});

  @override
  ConsumerState<AddInternshipView> createState() => _AddInternshipViewState();
}

class _AddInternshipViewState extends ConsumerState<AddInternshipView> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _roleController = TextEditingController();
  final _durationController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _companyController.dispose();
    _roleController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final newIntern = InternshipModel(
      id: 'intern_${DateTime.now().millisecondsSinceEpoch}',
      companyName: _companyController.text.trim(),
      role: _roleController.text.trim(),
      duration: _durationController.text.trim(),
      description: _descriptionController.text.trim(),
      status: CertificateStatus.pending, // Starts as pending until organization confirms
    );

    await ref.read(studentInternshipsProvider.notifier).addInternship(newIntern);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Internship experience submitted for verification!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Add Internship',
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
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _companyController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Company/Organization Name',
                    hintText: 'e.g. Stripe, Linear, Google',
                    prefixIcon: Icon(Icons.business_rounded, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter company name' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _roleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Job Role / Title',
                    hintText: 'e.g. Frontend Intern, Software Engineer Intern',
                    prefixIcon: Icon(Icons.badge_outlined, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter role title' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _durationController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Duration / Time Period',
                    hintText: 'e.g. 3 Months (June - August 2025)',
                    prefixIcon: Icon(Icons.timelapse_rounded, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter duration info' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Internship Summary',
                    hintText: 'Describe your primary tasks, projects worked on, and systems built...',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 50.0),
                      child: Icon(Icons.list_alt_rounded, color: AppColors.textSecondary),
                    ),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter internship description' : null,
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Submit for Blockchain Attestation'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
