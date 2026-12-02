import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/governorate.dart';

class GovernorateImage extends StatelessWidget {
  const GovernorateImage({super.key, required this.governorate});

  final Governorate governorate;

  static const _imageNames = {
    'ben-arous': 'benArous',
    'kairouan': 'kairouane',
    'le-kef': 'kef',
    'sidi-bouzid': 'sidiBouzid',
    'siliana': 'seliena',
    'zaghouan': 'zaghouane',
  };

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/governorates/${_imageNames[governorate.slug] ?? governorate.slug}.jpeg',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _placeholder(context),
    );
  }

  Widget _placeholder(BuildContext context) {
    final initials = governorate.name.trim().split(RegExp(r'\s+'));
    final mark = initials.length > 1
        ? '${initials.first[0]}${initials.last[0]}'.toUpperCase()
        : governorate.name.substring(0, 1).toUpperCase();
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDCE8E4), Color(0xFFEEDCC8)],
        ),
      ),
      child: Center(
        child: Text(
          mark,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.ink.withValues(alpha: 0.7),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
