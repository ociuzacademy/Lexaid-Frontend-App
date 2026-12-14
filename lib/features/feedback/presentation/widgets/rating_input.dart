import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';

/// Five stars, half-star steps.
class RatingInput extends StatelessWidget {
  const RatingInput({required this.onChanged, super.key});

  static const int _starCount = 5;

  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final starColor = Theme.of(context).colorScheme.tertiary;
    return RatingBar.builder(
      minRating: 1,
      allowHalfRating: true,
      itemCount: _starCount,
      glow: false,
      unratedColor: Theme.of(context).colorScheme.outline,
      itemPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      itemBuilder: (context, _) => Icon(Icons.star_rounded, color: starColor),
      onRatingUpdate: onChanged,
    );
  }
}
