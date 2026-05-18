import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../services/image_upload_service.dart';
import '../../models/user_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/glass_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  String? _uploadedAvatarUrl;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _initControllers(user);
  }

  void _initControllers(UserModel? user) {
    _nameController.text = user?.name ?? '';
    _phoneController.text = user?.phone ?? '';
    _uploadedAvatarUrl = user?.avatar;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final messenger = ScaffoldMessenger.of(context);
    final url = await ImageUploadService.pickAndUploadImage(
      onLoadingStateChanged: (loading) {
        if (mounted) {
          setState(() {
            _isUploadingAvatar = loading;
          });
        }
      },
      onError: (err) {
        messenger.showSnackBar(
          SnackBar(content: Text(err), backgroundColor: AppColors.error),
        );
      },
    );

    if (!mounted) return;

    if (url != null) {
      setState(() {
        _uploadedAvatarUrl = url;
      });
      messenger.showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diunggah!'), backgroundColor: AppColors.success),
      );
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    if (user == null) return;

    final success = await authProvider.updateProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      avatar: _uploadedAvatarUrl,
    );

    if (mounted) {
      if (success) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: AppColors.success),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authProvider.errorMessage ?? 'Gagal memperbarui profil.'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Data pengguna tidak ditemukan.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close_rounded : Icons.edit_rounded, color: AppColors.accent),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                if (_isEditing) {
                  _initControllers(user);
                }
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Avatar & Name Card
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _isEditing ? _pickAvatar : null,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: AppColors.accent.withValues(alpha: 0.1),
                            backgroundImage: _isEditing 
                                ? (_uploadedAvatarUrl != null && _uploadedAvatarUrl!.isNotEmpty 
                                    ? NetworkImage(_uploadedAvatarUrl!) 
                                    : null)
                                : (user.avatar != null && user.avatar!.isNotEmpty 
                                    ? NetworkImage(user.avatar!) 
                                    : null),
                            child: _isEditing
                                ? (_isUploadingAvatar
                                    ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent))
                                    : (_uploadedAvatarUrl != null && _uploadedAvatarUrl!.isNotEmpty 
                                        ? null 
                                        : const Icon(Icons.person_rounded, size: 48, color: AppColors.accent)))
                                : (user.avatar != null && user.avatar!.isNotEmpty 
                                    ? null 
                                    : const Icon(Icons.person_rounded, size: 48, color: AppColors.accent)),
                          ),
                          if (_isEditing && !_isUploadingAvatar)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user.name,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: user.isAdmin ? AppColors.info.withValues(alpha: 0.1) : AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: user.isAdmin ? AppColors.info : AppColors.accent,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        user.isAdmin ? 'ADMINISTRATOR' : 'PELANGGAN',
                        style: TextStyle(
                          color: user.isAdmin ? AppColors.info : AppColors.accent,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (!_isEditing) ...[
                // Read Only Profile
                _buildInfoSection('Informasi Kontak', [
                  _buildInfoRow(Icons.phone_outlined, 'No. Handphone', user.phone),
                ]),
                 const SizedBox(height: 24),
                // Logout Button
                CustomButton(
                  text: 'Keluar',
                  color: Colors.transparent,
                  border: Border.all(color: AppColors.error, width: 1.5),
                  textColor: AppColors.error,
                  onPressed: () => authProvider.logout(),
                ),
              ] else ...[
                // Edit Profile Form
                const Text(
                  'Ubah Profil Saya',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _nameController,
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icons.person_outline_rounded,
                  validator: (v) => v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _phoneController,
                  labelText: 'No. Handphone',
                  prefixIcon: Icons.phone_android_outlined,
                  validator: (v) => v == null || v.isEmpty ? 'No. Handphone tidak boleh kosong' : null,
                ),
                 const SizedBox(height: 28),

                CustomButton(
                  text: 'Simpan Perubahan',
                  isLoading: authProvider.isLoading,
                  onPressed: _saveProfile,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  text: 'Batal',
                  color: Colors.transparent,
                  border: Border.all(color: AppColors.textSecondary, width: 1.0),
                  textColor: AppColors.textSecondary,
                  onPressed: () {
                    setState(() {
                      _isEditing = false;
                      _initControllers(user);
                    });
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.accent),
          ),
          const Divider(height: 20, color: Color(0x11FFFFFF)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
