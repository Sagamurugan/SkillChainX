import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/student_models.dart';
import '../providers/student_provider.dart';

class AddProjectView extends ConsumerStatefulWidget {
  const AddProjectView({super.key});

  @override
  ConsumerState<AddProjectView> createState() => _AddProjectViewState();
}

class _AddProjectViewState extends ConsumerState<AddProjectView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _skillsController = TextEditingController();
  final _githubController = TextEditingController();
  final _liveUrlController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _skillsController.dispose();
    _githubController.dispose();
    _liveUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Parse comma separated skills list
    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final newProj = ProjectModel(
      id: 'proj_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      skills: skills,
      githubUrl: _githubController.text.trim().isNotEmpty ? _githubController.text.trim() : null,
      liveUrl: _liveUrlController.text.trim().isNotEmpty ? _liveUrlController.text.trim() : null,
    );

    await ref.read(studentProjectsProvider.notifier).addProject(newProj);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Project added to profile!'),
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
          'Add Project',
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
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Project Title',
                    hintText: 'e.g. SkillChain X Platform',
                    prefixIcon: Icon(Icons.code_rounded, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter project title' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe the problem solved, tech stack used, and key features...',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 50.0),
                      child: Icon(Icons.description_outlined, color: AppColors.textSecondary),
                    ),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter description' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _skillsController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Tech Stack (Comma Separated)',
                    hintText: 'e.g. Flutter, Dart, Riverpod, Solidity',
                    prefixIcon: Icon(Icons.psychology_rounded, color: AppColors.textSecondary),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter at least one skill' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _githubController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'GitHub Repository URL',
                    hintText: 'https://github.com/your-username/repo',
                    prefixIcon: Icon(Icons.link_rounded, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _liveUrlController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Live Demo URL',
                    hintText: 'https://project-demo.web.app',
                    prefixIcon: Icon(Icons.launch_rounded, color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Add Project to DNA & Profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
