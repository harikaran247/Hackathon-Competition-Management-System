import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/auth_service.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _rollCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  String _department = 'Computer Science';
  String _year = '1st Year';
  bool _showPass = false;
  bool _isLoading = false;

  final List<String> _departments = [
    'Computer Science',
    'Information Technology',
    'Electronics & Communication',
    'Electrical & Electronics',
    'Mechanical Engineering',
    'Civil Engineering',
  ];

  final List<String> _years = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rollCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final error = await AuthService.register(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        department: _department,
        year: _year,
        rollNumber: _rollCtrl.text.trim(),
      );

      if (!mounted) return;

      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully! Welcome.'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pushReplacementNamed(context, AppRoutes.studentDashboard);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: AppTheme.error),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to register: $e'),
              backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 24, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryLight, Colors.white],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: AppTheme.textPrimary, size: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Create Account 🚀',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ).animate().fadeIn().slideX(begin: -0.2),
                          const SizedBox(height: 4),
                          const Text(
                            'Join HackHub and start competing',
                            style: TextStyle(
                                color: AppTheme.textSecondary, fontSize: 14),
                          ).animate().fadeIn(delay: 100.ms),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Form
              Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        label: 'Full Name',
                        controller: _nameCtrl,
                        prefixIcon: Icons.person_outline,
                        validator: (v) =>
                            v!.isEmpty ? 'Enter your name' : null,
                      ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.15),
                      const SizedBox(height: 14),

                      CustomTextField(
                        label: 'Roll Number',
                        controller: _rollCtrl,
                        prefixIcon: Icons.badge_outlined,
                        validator: (v) =>
                            v!.isEmpty ? 'Enter your roll number' : null,
                      ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.15),
                      const SizedBox(height: 14),

                      CustomTextField(
                        label: 'Email Address',
                        controller: _emailCtrl,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) =>
                            v!.isEmpty ? 'Enter your email' : null,
                      ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.15),
                      const SizedBox(height: 14),

                      _sectionLabel('Department'),
                      const SizedBox(height: 8),
                      _styledDropdown(
                        value: _department,
                        items: _departments,
                        icon: Icons.school_outlined,
                        onChanged: (v) => setState(() => _department = v!),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.15),
                      const SizedBox(height: 14),

                      _sectionLabel('Academic Year'),
                      const SizedBox(height: 8),
                      _styledDropdown(
                        value: _year,
                        items: _years,
                        icon: Icons.calendar_today_outlined,
                        onChanged: (v) => setState(() => _year = v!),
                      ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.15),
                      const SizedBox(height: 14),

                      CustomTextField(
                        label: 'Password',
                        controller: _passCtrl,
                        prefixIcon: Icons.lock_outline,
                        obscureText: !_showPass,
                        suffix: IconButton(
                          icon: Icon(
                            _showPass
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppTheme.textSecondary,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _showPass = !_showPass),
                        ),
                        validator: (v) => v!.length < 6
                            ? 'Password must be 6+ characters'
                            : null,
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.15),
                      const SizedBox(height: 14),

                      CustomTextField(
                        label: 'Confirm Password',
                        controller: _confirmPassCtrl,
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        validator: (v) =>
                            v != _passCtrl.text ? 'Passwords do not match' : null,
                      ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.15),
                      const SizedBox(height: 28),

                      GradientButton(
                        label: 'Create Account',
                        isLoading: _isLoading,
                        onPressed: _register,
                        icon: Icons.rocket_launch_rounded,
                      ).animate().fadeIn(delay: 500.ms),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already have an account? ',
                              style:
                                  TextStyle(color: AppTheme.textSecondary)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text(
                              'Login',
                              style: TextStyle(
                                color: AppTheme.primaryPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 550.ms),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500),
    );
  }

  Widget _styledDropdown({
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryPurple, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: Colors.white,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontSize: 14),
              underline: const SizedBox(),
              items: items
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
