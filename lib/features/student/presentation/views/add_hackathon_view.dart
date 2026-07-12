import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/student_models.dart';
import '../providers/student_provider.dart';

class AddHackathonView extends ConsumerStatefulWidget {
  const AddHackathonView({super.key});

  @override
  ConsumerState<AddHackathonView> createState() => _AddHackathonViewState();
}

class _AddHackathonViewState extends ConsumerState<AddHackathonView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _projectController = TextEditingController();
  final _achievementController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _projectController.dispose();
    _achievementController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final newHack = HackathonModel(
      id: 'hack_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      projectName: _projectController.text.trim(),
      achievement: _achievementController.text.trim(),
      description: _descriptionController.text.trim(),
      status: CertificateStatus.pending, // Starts as pending review
    );

    await ref.read(studentHackathonsProvider.notifier).addHackathon(newHack);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hackathon entry submitted!'),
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
          'Add Hackathon',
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
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Hackathon Event Name',
                    hintText: 'e.g. Polygon Global Hackathon 2025',
                    prefixIcon: Icon(Icons.emoji_events_rounded, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter hackathon name' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _projectController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Project Built',
                    hintText: 'e.g. SkillChainX Portal',
                    prefixIcon: Icon(Icons.lightbulb_rounded, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter project name' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _achievementController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Achievement Level',
                    hintText: 'e.g. Winner, Runner-up, Finalist, Participant',
                    prefixIcon: Icon(Icons.military_tech_rounded, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter achievement details' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Brief Summary',
                    hintText: 'What problem did your project solve and what was your team contribution?',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 50.0),
                      child: Icon(Icons.rate_review_rounded, color: AppColors.textSecondary),
                    ),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter summary description' : null,
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Add Hackathon Record'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
