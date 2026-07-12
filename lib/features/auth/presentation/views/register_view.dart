import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/user_model.dart';
import '../providers/auth_provider.dart';

class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _institutionController = TextEditingController();
  final _companyController = TextEditingController();
  
  UserRole _selectedRole = UserRole.student;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _institutionController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).register(
      email: _emailController.text,
      password: _passwordController.text,
      name: _nameController.text,
      role: _selectedRole,
      institutionName: _selectedRole == UserRole.institutionAdmin ? _institutionController.text : null,
      companyName: _selectedRole == UserRole.recruiter ? _companyController.text : null,
    );

    if (mounted) {
      if (success) {
        if (_selectedRole == UserRole.student || _selectedRole == UserRole.superAdmin) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration successful! Welcome to SkillChain X.'),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          // Institution or Recruiter requires admin approval
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration submitted! Review pending for Admin approval.'),
              backgroundColor: AppColors.warning,
            ),
          );
          context.go('/pending-approval');
        }
      } else {
        final error = ref.read(authControllerProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error?.toString().replaceAll('Exception: ', '') ?? 'Registration failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Elegant tech background circles
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.12),
              ),
            ),
          ),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Back to Login Button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () {
                          context.pop();
                        },
                        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
                        label: Text(
                          'Back to login',
                          style: GoogleFonts.inter(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Text(
                      'Create Identity',
                      style: GoogleFonts.outfit(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Join the blockchain career network',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    
                    // Form Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Role Selector Label
                            Text(
                              'Choose Your Role',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            // Role Select Grid
                            Row(
                              children: [
                                _buildRoleCard(UserRole.student, 'Student', Icons.school_rounded),
                                const SizedBox(width: 8),
                                _buildRoleCard(UserRole.institutionAdmin, 'University', Icons.account_balance_rounded),
                                const SizedBox(width: 8),
                                _buildRoleCard(UserRole.recruiter, 'Recruiter', Icons.business_center_rounded),
                              ],
                            ),
                            const SizedBox(height: 24),
                            
                            // Input fields
                            TextFormField(
                              controller: _nameController,
                              style: GoogleFonts.inter(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: 'Enter full name',
                                labelText: 'Full Name',
                                prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.textSecondary),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: GoogleFonts.inter(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: 'Enter email address',
                                labelText: 'Email Address',
                                prefixIcon: Icon(Icons.mail_outline_rounded, color: AppColors.textSecondary),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            
                            // Conditional fields depending on selected Role
                            if (_selectedRole == UserRole.institutionAdmin) ...[
                              TextFormField(
                                controller: _institutionController,
                                style: GoogleFonts.inter(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: 'e.g. State Tech University',
                                  labelText: 'Institution Name',
                                  prefixIcon: Icon(Icons.account_balance_rounded, color: AppColors.textSecondary),
                                ),
                                validator: (value) {
                                  if (_selectedRole == UserRole.institutionAdmin && (value == null || value.isEmpty)) {
                                    return 'Please enter your institution name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                            ],
                            
                            if (_selectedRole == UserRole.recruiter) ...[
                              TextFormField(
                                controller: _companyController,
                                style: GoogleFonts.inter(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: 'e.g. Stripe Inc.',
                                  labelText: 'Company Name',
                                  prefixIcon: Icon(Icons.business_rounded, color: AppColors.textSecondary),
                                ),
                                validator: (value) {
                                  if (_selectedRole == UserRole.recruiter && (value == null || value.isEmpty)) {
                                    return 'Please enter your company name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                            ],
                            
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              style: GoogleFonts.inter(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Create secure password',
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outlined, color: AppColors.textSecondary),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: AppColors.textSecondary,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please create a password';
                                }
                                if (value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            
                            ElevatedButton(
                              onPressed: isLoading ? null : _handleRegister,
                              child: const Text('Create Account'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          if (isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: SpinKitFoldingCube(
                  color: AppColors.primary,
                  size: 50.0,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(UserRole role, String label, IconData icon) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRole = role;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
