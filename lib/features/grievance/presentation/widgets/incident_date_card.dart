import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';

/// Read-only field showing the incident date; tapping it opens a date
/// picker (past year only).
class IncidentDateCard extends StatelessWidget {
  const IncidentDateCard({
    required this.date,
    required this.onChanged,
    super.key,
  });

  static const int _maxDaysInPast = 365;

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: today.subtract(const Duration(days: _maxDaysInPast)),
      lastDate: today,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: AppStrings.dateLabel,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          suffix: Text(
            AppStrings.changeDate,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
        child: Text(DateFormat.yMMMMd().format(date)),
      ),
    );
  }
}
