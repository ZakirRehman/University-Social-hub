import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_your_image/crop_your_image.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _rollNumberController = TextEditingController();
  String _selectedRole = 'student';
  String _selectedDepartment = 'Computer Science';
  String _selectedSemester = '1';
  String _selectedSection = 'A';
  XFile? _profileImage;
  Uint8List? _webImage;

  final List<String> _departments = [
    'Computer Science',
    'Information Technology',
    'Software Engineering',
    'Mathematics',
    'Physics',
    'Management Sciences'
  ];

  final List<String> _semesters = ['1', '2', '3', '4', '5', '6', '7', '8'];
  final List<String> _sections = ['A', 'B', 'C', 'D'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _rollNumberController.dispose();
    super.dispose();
  }

  void _register() {
    if (_formKey.currentState!.validate()) {
      ref.read(authControllerProvider.notifier).register(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            name: _nameController.text.trim(),
            role: _selectedRole,
            department: _selectedDepartment,
            semester: _selectedSemester,
            rollNumber: _rollNumberController.text.trim(),
            section: _selectedSection,
            profileImage: _profileImage,
          );
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      
      if (!mounted) return;
      
      final croppedBytes = await showDialog<Uint8List>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _ImageCropperDialog(imageBytes: bytes),
      );

      if (croppedBytes != null) {
        setState(() {
          _profileImage = pickedFile; // Keep the original picked file reference
          _webImage = croppedBytes;   // Use the cropped bytes for display
        });
      } else {
        // Fall back to original if cancelled
        setState(() {
          _profileImage = pickedFile;
          _webImage = bytes;
        });
      }
    }
  }




  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final theme = Theme.of(context);

    ref.listen<AsyncValue<void>>(
      authControllerProvider,
      (previous, state) {
        if (!state.isLoading && state.hasError) {
          final error = state.error;
          String errorMessage = 'An error occurred. Please try again.';
          
          if (error is FirebaseAuthException) {
            errorMessage = error.message ?? errorMessage;
          } else {
            errorMessage = error.toString();
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: theme.colorScheme.error,
            ),
          );
        }
      },
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Registration',
          style: theme.textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Join the Institutional Ecosystem',
                  style: theme.textTheme.displayMedium?.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Please provide your academic credentials to create a secure account.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                
                // PROFILE IMAGE PICKER - PROFESSIONAL
                Center(
                  child: Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2), width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 54,
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.05),
                          backgroundImage: _webImage != null 
                              ? MemoryImage(_webImage!)
                              : null,
                          child: _profileImage == null
                              ? Icon(Icons.person_add_alt_1_rounded, size: 40, color: theme.colorScheme.primary.withOpacity(0.5))
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(Icons.edit_rounded, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 40),
                
                CustomTextField(
                  label: 'Full Identity Name',
                  hint: 'As per university records',
                  controller: _nameController,
                  prefixIcon: Icons.badge_outlined,
                  validator: (v) => v!.isEmpty ? 'Full name is mandatory' : null,
                ),
                
                const SizedBox(height: 20),
                
                CustomTextField(
                  label: 'Academic Email',
                  hint: 'e.g. 21-aust-001@aust.edu.pk',
                  controller: _emailController,
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Academic email is required';
                    if (!v.contains('@')) return 'Unauthorized email format';
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),
                
                CustomTextField(
                  label: 'Secure Access Password',
                  hint: 'Minimum 6 alphanumeric characters',
                  controller: _passwordController,
                  prefixIcon: Icons.lock_person_rounded,
                  isPassword: true,
                  validator: (v) => v!.length < 6 ? 'Security threshold not met (min 6)' : null,
                ),
                
                const SizedBox(height: 24),
                
                _buildModernDropdownLabel('Organizational Role', theme),
                const SizedBox(height: 8),
                _buildModernDropdown(
                  value: _selectedRole,
                  items: ['student', 'teacher'],
                  labelMapper: (v) => v[0].toUpperCase() + v.substring(1),
                  onChanged: (val) => setState(() => _selectedRole = val!),
                  theme: theme,
                ),
                
                const SizedBox(height: 20),
                
                _buildModernDropdownLabel('Academic Department', theme),
                const SizedBox(height: 8),
                _buildModernDropdown(
                  value: _selectedDepartment,
                  items: _departments,
                  onChanged: (val) => setState(() => _selectedDepartment = val!),
                  theme: theme,
                ),
                
                if (_selectedRole == 'student') ...[
                  const SizedBox(height: 20),
                  CustomTextField(
                    label: 'Registration Number',
                    hint: 'AUST-CS-2024-XXX',
                    controller: _rollNumberController,
                    prefixIcon: Icons.numbers_rounded,
                    validator: (v) => v!.isEmpty ? 'Registration ID is required' : null,
                  ),
                  
                  const SizedBox(height: 20),
                  
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildModernDropdownLabel('Current Semester', theme),
                            const SizedBox(height: 8),
                            _buildModernDropdown(
                              value: _selectedSemester,
                              items: _semesters,
                              labelMapper: (s) => 'Semester $s',
                              onChanged: (val) => setState(() => _selectedSemester = val!),
                              theme: theme,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildModernDropdownLabel('Academic Section', theme),
                            const SizedBox(height: 8),
                            _buildModernDropdown(
                              value: _selectedSection,
                              items: _sections,
                              labelMapper: (s) => 'Section $s',
                              onChanged: (val) => setState(() => _selectedSection = val!),
                              theme: theme,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                
                const SizedBox(height: 48),
                
                CustomButton(
                  text: 'Initialize Registration',
                  onPressed: _register,
                  isLoading: authState.isLoading,
                ),
                
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernDropdownLabel(String label, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary.withOpacity(0.8),
          fontSize: 13,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildModernDropdown({
    required String value,
    required List<String> items,
    String Function(String)? labelMapper,
    required ValueChanged<String?> onChanged,
    required ThemeData theme,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: theme.cardTheme.color,
      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: theme.dividerTheme.color!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
        filled: true,
        fillColor: theme.cardTheme.color,
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(labelMapper?.call(item) ?? item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}

class _ImageCropperDialog extends StatefulWidget {
  final Uint8List imageBytes;
  const _ImageCropperDialog({required this.imageBytes});

  @override
  State<_ImageCropperDialog> createState() => _ImageCropperDialogState();
}

class _ImageCropperDialogState extends State<_ImageCropperDialog> {
  final _controller = CropController();
  bool _isCropping = false;

  void _onCropPressed() {
    setState(() => _isCropping = true);
    _controller.crop();
  }

  void _handleCropResult(CropResult result) {
    if (mounted) {
      switch (result) {
        case CropSuccess(:final croppedImage):
          Navigator.pop(context, croppedImage);
        case CropFailure():
          setState(() => _isCropping = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to crop image. Please try again.')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        width: 500,
        height: 600,
        child: Column(
          children: [
            const Text('Crop Profile Picture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Crop(
                    image: widget.imageBytes,
                    controller: _controller,
                    onCropped: (result) => _handleCropResult(result),
                    aspectRatio: 1 / 1,
                  ),
                  if (_isCropping)
                    Container(
                      color: Colors.black26,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isCropping ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isCropping ? null : _onCropPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: _isCropping 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Crop & Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
