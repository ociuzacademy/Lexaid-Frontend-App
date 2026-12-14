import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/utils/validators.dart';

/// Holds the text controllers of the grievance form so they can be passed
/// around as one object and disposed together.
class GrievanceTextControllers {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final address = TextEditingController();
  final place = TextEditingController();
  final description = TextEditingController();

  void dispose() {
    for (final controller in [
      name,
      email,
      phone,
      address,
      place,
      description
    ]) {
      controller.dispose();
    }
  }
}

/// Name, email, phone, address and place inputs.
class ContactFields extends StatelessWidget {
  const ContactFields({required this.controllers, super.key});

  static const Key nameFieldKey = Key('register_grievance_name_field');
  static const Key emailFieldKey = Key('register_grievance_email_field');
  static const Key phoneFieldKey = Key('register_grievance_phone_field');
  static const Key addressFieldKey = Key('register_grievance_address_field');
  static const Key placeFieldKey = Key('register_grievance_place_field');

  static const int _addressLines = 3;

  final GrievanceTextControllers controllers;

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: nameFieldKey,
          controller: controllers.name,
          validator: Validators.required,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          decoration: const InputDecoration(
            labelText: AppStrings.grievanceNameHint,
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        gap,
        TextFormField(
          key: emailFieldKey,
          controller: controllers.email,
          validator: Validators.email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(
            labelText: AppStrings.grievanceEmailHint,
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
        ),
        gap,
        TextFormField(
          key: phoneFieldKey,
          controller: controllers.phone,
          validator: Validators.phone,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumber],
          decoration: const InputDecoration(
            labelText: AppStrings.grievancePhoneHint,
            prefixIcon: Icon(Icons.call_outlined),
          ),
        ),
        gap,
        TextFormField(
          key: addressFieldKey,
          controller: controllers.address,
          validator: Validators.required,
          keyboardType: TextInputType.streetAddress,
          maxLines: _addressLines,
          autofillHints: const [AutofillHints.fullStreetAddress],
          decoration: const InputDecoration(
            labelText: AppStrings.grievanceAddressHint,
            prefixIcon: Icon(Icons.home_outlined),
          ),
        ),
        gap,
        TextFormField(
          key: placeFieldKey,
          controller: controllers.place,
          validator: Validators.required,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.addressCity],
          decoration: const InputDecoration(
            labelText: AppStrings.grievancePlaceHint,
            prefixIcon: Icon(Icons.location_city_outlined),
          ),
        ),
      ],
    );
  }
}
