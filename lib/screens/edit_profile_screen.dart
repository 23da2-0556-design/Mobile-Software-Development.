import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../widgets/app_bar.dart';
import '../models/user_profile.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfile? userProfile;
  const EditProfileScreen({super.key, this.userProfile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  late String _profileImageUrl;
  XFile? _profileImageFile;
  Uint8List? _webImageBytes;   // web-only: bytes for Image.memory preview
  final ImagePicker _picker = ImagePicker();
  final DatabaseService _db = DatabaseService();
  bool _isLoading = false;
  String _loadingLabel = '';

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userProfile?.name ?? '');
    _emailController = TextEditingController(text: widget.userProfile?.email ?? '');
    _phoneController = TextEditingController(text: widget.userProfile?.phone ?? '');
    _profileImageUrl = widget.userProfile?.profileImageUrl ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Pick image from [source], read bytes on web for reliable preview.
  Future<void> _pickImage(ImageSource source) async {
    final img = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
    );
    if (img == null) return;
    if (kIsWeb) {
      final bytes = await img.readAsBytes();
      setState(() { _profileImageFile = img; _webImageBytes = bytes; _profileImageUrl = ''; });
    } else {
      setState(() { _profileImageFile = img; _webImageBytes = null; _profileImageUrl = ''; });
    }
  }

  void _changeProfilePicture() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Change Profile Picture', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 24),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.gold),
                title: Text('Take a Photo', style: AppTextStyles.bodyLarge),
                onTap: () async { Navigator.pop(ctx); await _pickImage(ImageSource.camera); },
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.gold),
              title: Text('Choose from Gallery', style: AppTextStyles.bodyLarge),
              onTap: () async { Navigator.pop(ctx); await _pickImage(ImageSource.gallery); },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: Text('Remove Photo', style: AppTextStyles.bodyLarge.copyWith(color: AppColors.error)),
              onTap: () {
                Navigator.pop(ctx);
                setState(() { _profileImageUrl = ''; _profileImageFile = null; _webImageBytes = null; });
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackbar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primaryBg, fontWeight: FontWeight.w600)),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    final name = _nameController.text.trim();
    if (name.isEmpty) { _showSnackbar('Name cannot be empty', isError: true); return; }

    setState(() { _isLoading = true; _loadingLabel = 'Uploading image…'; });
    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.userId ?? widget.userProfile?.id ?? '';
      if (userId.isEmpty) throw Exception('Not logged in');

      String finalImageUrl = _profileImageUrl;
      // Upload new image to Firebase Storage → get download URL
      if (_profileImageFile != null) {
        finalImageUrl = await _db.uploadProfileImage(userId, _profileImageFile!);
      }

      setState(() => _loadingLabel = 'Saving profile…');
      final newEmail = _emailController.text.trim();
      final updated = UserProfile(
        id: userId,
        name: name,
        email: newEmail,
        phone: _phoneController.text.trim(),
        profileImageUrl: finalImageUrl,  // saved URL persists in Firestore
      );
      await _db.updateUserProfile(updated);  // writes to users/{uid}
      
      final authUser = authProvider.user;
      if (authUser != null) {
        if (name != authUser.displayName) {
          await authUser.updateDisplayName(name);
        }
      }

      if (mounted) { 
        _showSnackbar('Profile updated successfully ✓'); 
        Navigator.pop(context); 
      }
    } catch (e) {
      if (mounted) _showSnackbar('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() { _isLoading = false; _loadingLabel = ''; });
    }
  }

  Widget _placeholder() => Container(
    color: AppColors.cardBg,
    child: const Icon(Icons.person, color: AppColors.textMuted, size: 48),
  );

  Widget _buildField(String label, TextEditingController ctrl, IconData icon, {TextInputType? kbType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: kbType,
          style: AppTextStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Enter your $label',
            hintStyle: AppTextStyles.bodyMedium,
            prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
            filled: true,
            fillColor: AppColors.inputBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.inputBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.inputBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.gold)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: const StyleSphereAppBar(showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.gold, width: 2)),
                    child: ClipOval(
                      child: _webImageBytes != null
                          // Web: use memory bytes – reliable, no blob URL issues
                          ? Image.memory(_webImageBytes!, fit: BoxFit.cover, width: 100, height: 100)
                          : _profileImageFile != null && !kIsWeb
                              // Mobile: load from file path
                              ? Image.file(File(_profileImageFile!.path), fit: BoxFit.cover, width: 100, height: 100)
                              : _profileImageUrl.isNotEmpty
                                  ? _profileImageUrl.startsWith('data:image')
                                      ? Image.memory(
                                          base64Decode(_profileImageUrl.split(',').last),
                                          fit: BoxFit.cover,
                                          width: 100,
                                          height: 100,
                                          errorBuilder: (_, _, _) => _placeholder(),
                                        )
                                      : Image.network(
                                          _profileImageUrl, 
                                          fit: BoxFit.cover, 
                                          width: 100, 
                                          height: 100, 
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return Container(
                                              width: 100, height: 100,
                                              color: AppColors.cardBg,
                                              child: const Center(
                                                child: SizedBox(
                                                  width: 24, height: 24,
                                                  child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
                                                ),
                                              ),
                                            );
                                          },
                                          errorBuilder: (_, _, _) => _placeholder(),
                                        )
                                  : _placeholder(),
                    ),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: GestureDetector(
                      onTap: _isLoading ? null : _changeProfilePicture,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt, color: AppColors.primaryBg, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildField('Full Name', _nameController, Icons.person_outline),
            const SizedBox(height: 20),
            _buildField('Email Address', _emailController, Icons.email_outlined, kbType: TextInputType.emailAddress),
            const SizedBox(height: 20),
            _buildField('Phone Number', _phoneController, Icons.phone_outlined, kbType: TextInputType.phone),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => _saveProfile(),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                child: _isLoading
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: AppColors.primaryBg, strokeWidth: 2)),
                          const SizedBox(width: 10),
                          Text(_loadingLabel, style: AppTextStyles.button.copyWith(color: AppColors.primaryBg)),
                        ],
                      )
                    : Text('Save Changes', style: AppTextStyles.button.copyWith(color: AppColors.primaryBg)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
