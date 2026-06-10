import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../services/prefs_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  String _department = 'Computer Science';
  String _year = '1st Year';
  bool _saving = false;

  File? _imageFile;
  String? _photoUrl;

  final List<String> _departments = [
    'Computer Science',
    'Information Technology',
    'Electronics & Communication',
    'Electrical & Electronics',
    'Mechanical Engineering',
    'Civil Engineering'
  ];

  final List<String> _years = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year'
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = PrefsService.name;
    _department = PrefsService.dept.isNotEmpty ? PrefsService.dept : 'Computer Science';
    _year = PrefsService.year.isNotEmpty ? PrefsService.year : '1st Year';
    _photoUrl = PrefsService.photo.isNotEmpty ? PrefsService.photo : null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _imageFile = File(result.files.single.path!);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final uid = PrefsService.uid;

    try {
      String? uploadedUrl = _photoUrl;

      if (_imageFile != null) {
        final storagePath = 'profiles/$uid/avatar.jpg';
        uploadedUrl = await StorageService.uploadFile(
          file: _imageFile!,
          storagePath: storagePath,
        );
      }

      final updateData = {
        'name': _nameCtrl.text.trim(),
        'department': _department,
        'year': _year,
        if (uploadedUrl != null) 'photoUrl': uploadedUrl,
      };

      await FirestoreService.updateUser(uid, updateData);

      // Save locally to preferences
      await PrefsService.saveSession(
        uid: uid,
        name: _nameCtrl.text.trim(),
        email: PrefsService.email,
        dept: _department,
        year: _year,
        role: PrefsService.role,
        photo: uploadedUrl,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.pop(context, true); // Return success flag
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: AppTheme.textPrimary),
                      ),
                      const Text(
                        'Edit Profile',
                        style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 54,
                          backgroundColor: AppTheme.primaryPurple.withValues(alpha: 0.15),
                          backgroundImage: _imageFile != null
                              ? FileImage(_imageFile!)
                              : (_photoUrl != null
                                  ? NetworkImage(_photoUrl!) as ImageProvider
                                  : null),
                          child: _imageFile == null && _photoUrl == null
                              ? Text(
                                  _nameCtrl.text.isNotEmpty
                                      ? _nameCtrl.text[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      color: AppTheme.primaryPurple,
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryPurple,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  CustomTextField(
                    label: 'Full Name',
                    controller: _nameCtrl,
                    prefixIcon: Icons.person_rounded,
                    validator: (v) =>
                        v!.trim().isEmpty ? 'Enter your full name' : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Department',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.3)),
                    ),
                    child: DropdownButton<String>(
                      value: _department,
                      isExpanded: true,
                      dropdownColor: AppTheme.bgCard2,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      underline: const SizedBox(),
                      items: _departments
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _department = v);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Academic Year',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard2,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppTheme.primaryPurple.withValues(alpha: 0.3)),
                    ),
                    child: DropdownButton<String>(
                      value: _year,
                      isExpanded: true,
                      dropdownColor: AppTheme.bgCard2,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      underline: const SizedBox(),
                      items: _years
                          .map((y) => DropdownMenuItem(value: y, child: Text(y)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _year = v);
                      },
                    ),
                  ),
                  const SizedBox(height: 36),
                  GradientButton(
                    label: 'Save Changes',
                    icon: Icons.save_rounded,
                    isLoading: _saving,
                    onPressed: _saveProfile,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
