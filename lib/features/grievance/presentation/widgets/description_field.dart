import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';

/// Multi-line description with a microphone button for voice typing.
class DescriptionField extends StatelessWidget {
  const DescriptionField({
    required this.controller,
    required this.isListening,
    required this.onStartListening,
    required this.onStopListening,
    super.key,
  });

  static const Key fieldKey = Key('register_grievance_description_field');
  static const int _lines = 5;

  final TextEditingController controller;
  final bool isListening;
  final VoidCallback onStartListening;
  final VoidCallback onStopListening;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      maxLines: _lines,
      textCapitalization: TextCapitalization.sentences,
      validator: (value) => (value == null || value.trim().isEmpty)
          ? AppStrings.descriptionRequired
          : null,
      decoration: InputDecoration(
        labelText: AppStrings.descriptionFieldLabel,
        hintText: AppStrings.descriptionHint,
        suffixIcon: IconButton(
          tooltip: isListening
              ? AppStrings.stopVoiceInput
              : AppStrings.startVoiceInput,
          icon: Icon(isListening ? Icons.stop : Icons.mic_none_rounded),
          color: isListening
              ? Theme.of(context).colorScheme.error
              : Theme.of(context).colorScheme.primary,
          onPressed: isListening ? onStopListening : onStartListening,
        ),
      ),
    );
  }
}
