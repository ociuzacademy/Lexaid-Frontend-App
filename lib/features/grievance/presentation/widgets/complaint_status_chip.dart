import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/ui/status_chip.dart';

/// Colours a complaint's status text: pending = amber, in progress = blue,
/// resolved = green, rejected = red, anything else = grey.
class ComplaintStatusChip extends StatelessWidget {
  const ComplaintStatusChip({required this.status, super.key});

  final String? status;

  static StatusTone toneFor(String? status) {
    final value = status?.toLowerCase() ?? '';
    if (value.contains('reject') || value.contains('cancel')) {
      return StatusTone.danger;
    }
    if (value.contains('resolv') ||
        value.contains('complet') ||
        value.contains('closed') ||
        value.contains('done')) {
      return StatusTone.success;
    }
    if (value.contains('progress') ||
        value.contains('assign') ||
        value.contains('review') ||
        value.contains('process')) {
      return StatusTone.info;
    }
    if (value.contains('pending') || value.contains('open')) {
      return StatusTone.warning;
    }
    return StatusTone.neutral;
  }

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: status ?? AppStrings.notUpdated,
      tone: toneFor(status),
    );
  }
}
