// lib/features/onboarding/profile_setup_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/app_providers.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/lukeo_avatar_option.dart';
import '../../core/widgets/lukeo_back_button.dart';
import '../../core/widgets/lukeo_gradient_button.dart';
import '../../core/widgets/lukeo_input.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final formKey = GlobalKey<FormState>();
  final alias = TextEditingController();

  int avatarId = 0;
  XFile? selectedImage;
  final ImagePicker _picker = ImagePicker();

  final avatars = const [
    AppAssets.avatarMale,
    AppAssets.avatarFemale,
    AppAssets.avatarLandscape,
  ];

  @override
  void dispose() {
    alias.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (image != null) {
      setState(() {
        selectedImage = image;
      });
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Seleccionar de galería'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (formKey.currentState?.validate() != true) return;

    final File? avatarFile =
    selectedImage != null ? File(selectedImage!.path) : null;

    final success = await ref
        .read(onboardingControllerProvider.notifier)
        .saveProfile(
      alias.text.trim(),
      avatarId,
      avatarImage: avatarFile,
    );

    if (!mounted) return;
    if (success) {
      context.go(AppRoutes.success);
      return;
    }
    final currentState = ref.read(onboardingControllerProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            currentState.error ?? 'No se pudo completar el registro.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);

    final ImageProvider previewImage = selectedImage != null
        ? FileImage(File(selectedImage!.path))
        : AssetImage(avatars[avatarId]) as ImageProvider;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 18, 0),
              child: Row(
                children: [
                  // FIX: pop() porque ahora llegamos con push() desde studentData
                  // Si no hay stack (acceso directo), cae al fallbackRoute
                  LukeoBackButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.studentData);
                      }
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'Tu perfil',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '¿Cómo te vemos\nen la comunidad?',
                        style: TextStyle(
                          fontSize: 28,
                          height: 1.08,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF111827),
                          letterSpacing: -.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Elige un alias y avatar para personalizar tu experiencia en Lukeo.',
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Center(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 136,
                              height: 136,
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                    color: AppColors.primary, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: .20),
                                    blurRadius: 22,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Image(
                                  image: previewImage,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _showImagePickerOptions,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: .16),
                                      blurRadius: 12,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      LukeoInput(
                        controller: alias,
                        label: 'Alias',
                        hint: 'Ej: Alex_UNFV',
                        icon: Icons.person_outline_rounded,
                        validator: Validators.alias,
                      ),
                      const SizedBox(height: 20),
                      const Text('Elige tu avatar',
                          style: AppTextStyles.small),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 72,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: avatars.length,
                          itemBuilder: (context, index) {
                            return LukeoAvatarOption(
                              imagePath: avatars[index],
                              isSelected: avatarId == index,
                              onTap: state.loading
                                  ? () {}
                                  : () => setState(() {
                                avatarId = index;
                                selectedImage = null;
                              }),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 34),
                      LukeoGradientButton(
                        text: 'Siguiente',
                        icon: Icons.arrow_forward_rounded,
                        isLoading: state.loading,
                        onPressed: state.loading ? null : _saveProfile,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}