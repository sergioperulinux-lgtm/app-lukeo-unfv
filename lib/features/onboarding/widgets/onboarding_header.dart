import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';

class OnboardingHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const OnboardingHeader({super.key, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppTextStyles.title), const SizedBox(height: 8), Text(subtitle, style: AppTextStyles.subtitle)]);
}
