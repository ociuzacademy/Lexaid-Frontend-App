import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failure_message.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/ui/app_snack_bar.dart';
import 'package:online_complaint_registration/core/ui/loading_overlay.dart';
import 'package:online_complaint_registration/core/ui/section_card.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/submit_complaint_usecase.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/register_grievance/register_grievance_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/category_dropdown.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/contact_fields.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/description_field.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/image_source_sheet.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/incident_date_card.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/location_card.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/photo_picker_tile.dart';

/// Complaint form. [userId] comes from the router as a plain value.
class RegisterGrievanceScreen extends StatefulWidget {
  const RegisterGrievanceScreen({
    required this.userId,
    required this.onSubmitted,
    super.key,
  });

  static const Key submitButtonKey = Key('register_grievance_submit_button');

  final int userId;
  final VoidCallback onSubmitted;

  @override
  State<RegisterGrievanceScreen> createState() =>
      _RegisterGrievanceScreenState();
}

class _RegisterGrievanceScreenState extends State<RegisterGrievanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = GrievanceTextControllers();
  DateTime _incidentDate = DateUtils.dateOnly(DateTime.now());
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    context
        .read<RegisterGrievanceBloc>()
        .add(const RegisterGrievanceStartedEvent());
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  void _add(RegisterGrievanceEvent event) =>
      context.read<RegisterGrievanceBloc>().add(event);

  Future<void> _pickEvidence() async {
    final source = await showImageSourceSheet(context);
    if (source != null) {
      _add(RegisterGrievanceEvidencePickRequestedEvent(source));
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    _add(
      RegisterGrievanceSubmittedEvent(
        userId: widget.userId,
        name: _controllers.name.text,
        email: _controllers.email.text,
        phone: _controllers.phone.text,
        address: _controllers.address.text,
        city: _controllers.place.text,
        description: _controllers.description.text,
        dateOfIncident: _incidentDate,
        categoryId: _categoryId,
      ),
    );
  }

  String _messageFor(Failure failure) => switch (failure) {
        ValidationFailure(:final GrievanceValidationIssue reason) => switch (
              reason) {
            GrievanceValidationIssue.missingCategory =>
              AppStrings.categoryRequired,
            GrievanceValidationIssue.missingAadhaar =>
              AppStrings.aadhaarRequired,
            GrievanceValidationIssue.missingLocation =>
              AppStrings.locationRequired,
            GrievanceValidationIssue.missingEvidence =>
              AppStrings.evidenceRequired,
            GrievanceValidationIssue.futureDate =>
              AppStrings.futureDateNotAllowed,
          },
        _ => failure.toDisplayMessage(),
      };

  void _onStateChanged(BuildContext context, RegisterGrievanceState state) {
    switch (state) {
      case RegisterGrievanceSuccessState():
        AppSnackBar.showSuccess(context, AppStrings.grievanceSuccess);
        widget.onSubmitted();
      case RegisterGrievanceFailureState(:final failure):
        AppSnackBar.showError(context, _messageFor(failure));
      case RegisterGrievanceEditingState(:final form):
        final transcript = form.transcript;
        if (transcript != null && transcript != _controllers.description.text) {
          _controllers.description.text = transcript;
        }
      case RegisterGrievanceSubmittingState():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.lg);
    const fieldGap = SizedBox(height: AppSpacing.md);
    return BlocConsumer<RegisterGrievanceBloc, RegisterGrievanceState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final form = state.form;
        final isSubmitting = state is RegisterGrievanceSubmittingState;
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.registerGrievanceTitle)),
          bottomNavigationBar: _SubmitBar(
            onSubmit: isSubmitting ? null : _submit,
          ),
          body: LoadingOverlay(
            isLoading: isSubmitting,
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: AutofillGroup(
                // A Column (not a lazy ListView) so every field is built
                // and therefore validated, even when scrolled off screen.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionCard(
                        title: AppStrings.sectionYourDetails,
                        subtitle: AppStrings.sectionYourDetailsHint,
                        icon: Icons.person_outline_rounded,
                        child: ContactFields(controllers: _controllers),
                      ),
                      gap,
                      SectionCard(
                        title: AppStrings.sectionIdentity,
                        subtitle: AppStrings.sectionIdentityHint,
                        icon: Icons.verified_user_outlined,
                        child: PhotoPickerTile(
                          label: AppStrings.selectAadhaarPhoto,
                          icon: Icons.badge_outlined,
                          imagePath: form.aadhaarPhotoPath,
                          onPressed: () => _add(
                            const RegisterGrievanceAadhaarPickRequestedEvent(),
                          ),
                        ),
                      ),
                      gap,
                      SectionCard(
                        title: AppStrings.requiredDetails,
                        subtitle: AppStrings.sectionComplaintHint,
                        icon: Icons.report_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CategoryDropdown(
                              categories: form.categories,
                              isLoading: form.isLoadingCategories,
                              selectedId: _categoryId,
                              errorText:
                                  form.categoriesFailure?.toDisplayMessage(),
                              onChanged: (id) =>
                                  setState(() => _categoryId = id),
                              onRetry: () =>
                                  _add(const RegisterGrievanceStartedEvent()),
                            ),
                            fieldGap,
                            IncidentDateCard(
                              date: _incidentDate,
                              onChanged: (date) =>
                                  setState(() => _incidentDate = date),
                            ),
                            fieldGap,
                            LocationCard(
                              location: form.location,
                              isFetching: form.isFetchingLocation,
                              onFetch: () => _add(
                                const RegisterGrievanceLocationRequestedEvent(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      gap,
                      SectionCard(
                        title: AppStrings.sectionEvidence,
                        subtitle: AppStrings.sectionEvidenceHint,
                        icon: Icons.photo_camera_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PhotoPickerTile(
                              label: AppStrings.uploadEvidence,
                              icon: Icons.add_a_photo_outlined,
                              imagePath: form.evidencePath,
                              onPressed: _pickEvidence,
                            ),
                            fieldGap,
                            DescriptionField(
                              controller: _controllers.description,
                              isListening: form.isListening,
                              onStartListening: () => _add(
                                const RegisterGrievanceVoiceInputStartedEvent(),
                              ),
                              onStopListening: () => _add(
                                const RegisterGrievanceVoiceInputStoppedEvent(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Submit button pinned to the bottom of the screen.
class _SubmitBar extends StatelessWidget {
  const _SubmitBar({required this.onSubmit});

  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outline)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.lg),
        child: ElevatedButton.icon(
          key: RegisterGrievanceScreen.submitButtonKey,
          onPressed: onSubmit,
          icon: const Icon(Icons.send_rounded),
          label: const Text(AppStrings.submitGrievance),
        ),
      ),
    );
  }
}
