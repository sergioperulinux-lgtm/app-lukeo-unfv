import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';

class AvatarSelector extends StatefulWidget {
  final int selected;
  final ValueChanged<int>? onChanged;
  final File? initialImage;
  final ValueChanged<File?>? onImageSelected;

  const AvatarSelector({
    super.key,
    this.selected = 0,
    this.onChanged,
    this.initialImage,
    this.onImageSelected,
  });

  static const icons = [
    Icons.person,
    Icons.face,
    Icons.school,
    Icons.sentiment_satisfied,
  ];

  @override
  State<AvatarSelector> createState() => _AvatarSelectorState();
}

class _AvatarSelectorState extends State<AvatarSelector> {
  File? selectedImage;
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    selectedImage = widget.initialImage;
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 900,
      maxHeight: 900,
    );

    if (image == null) return;

    final file = File(image.path);

    setState(() {
      selectedImage = file;
    });

    widget.onImageSelected?.call(file);
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: const Text('Tomar foto'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: const Text('Seleccionar de galería'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeIndex =
    widget.selected.clamp(0, AvatarSelector.icons.length - 1).toInt();

    return Column(
      children: [
        GestureDetector(
          onTap: _showImageOptions,
          child: CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.primary.withValues(alpha: .12),
            backgroundImage:
            selectedImage != null ? FileImage(selectedImage!) : null,
            child: selectedImage == null
                ? Icon(
              AvatarSelector.icons[safeIndex],
              size: 48,
              color: AppColors.primary,
            )
                : null,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            AvatarSelector.icons.length,
                (i) {
              final active = widget.selected == i;

              return GestureDetector(
                onTap: () => widget.onChanged?.call(i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? AppColors.primary : Colors.white,
                    border: Border.all(
                      color: AppColors.primary,
                    ),
                  ),
                  child: Icon(
                    AvatarSelector.icons[i],
                    color: active ? Colors.white : AppColors.primary,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}