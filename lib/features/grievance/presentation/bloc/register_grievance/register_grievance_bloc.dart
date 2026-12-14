import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_categories_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_current_location_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/pick_image_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/start_speech_recognition_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/stop_speech_recognition_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/submit_complaint_usecase.dart';

part 'register_grievance_event.dart';
part 'register_grievance_state.dart';

class RegisterGrievanceBloc
    extends Bloc<RegisterGrievanceEvent, RegisterGrievanceState> {
  RegisterGrievanceBloc({
    required GetCategoriesUseCase getCategories,
    required GetCurrentLocationUseCase getCurrentLocation,
    required PickImageUseCase pickImage,
    required StartSpeechRecognitionUseCase startSpeechRecognition,
    required StopSpeechRecognitionUseCase stopSpeechRecognition,
    required SubmitComplaintUseCase submitComplaint,
  })  : _getCategories = getCategories,
        _getCurrentLocation = getCurrentLocation,
        _pickImage = pickImage,
        _startSpeech = startSpeechRecognition,
        _stopSpeech = stopSpeechRecognition,
        _submitComplaint = submitComplaint,
        super(const RegisterGrievanceEditingState(GrievanceFormData())) {
    on<RegisterGrievanceStartedEvent>(_onStarted);
    on<RegisterGrievanceLocationRequestedEvent>(_onLocationRequested);
    on<RegisterGrievanceEvidencePickRequestedEvent>(_onEvidencePick);
    on<RegisterGrievanceAadhaarPickRequestedEvent>(_onAadhaarPick);
    on<RegisterGrievanceVoiceInputStartedEvent>(_onVoiceStarted);
    on<RegisterGrievanceVoiceInputStoppedEvent>(_onVoiceStopped);
    on<RegisterGrievanceSubmittedEvent>(_onSubmitted);
  }

  final GetCategoriesUseCase _getCategories;
  final GetCurrentLocationUseCase _getCurrentLocation;
  final PickImageUseCase _pickImage;
  final StartSpeechRecognitionUseCase _startSpeech;
  final StopSpeechRecognitionUseCase _stopSpeech;
  final SubmitComplaintUseCase _submitComplaint;

  GrievanceFormData get _form => state.form;

  void _emitEditing(
          Emitter<RegisterGrievanceState> emit, GrievanceFormData f) =>
      emit(RegisterGrievanceEditingState(f));

  void _emitFailure(Emitter<RegisterGrievanceState> emit, Failure failure) {
    emit(RegisterGrievanceFailureState(_form, failure));
    emit(RegisterGrievanceEditingState(_form));
  }

  Future<void> _onStarted(
    RegisterGrievanceStartedEvent event,
    Emitter<RegisterGrievanceState> emit,
  ) async {
    if (_form.isLoadingCategories) return;
    _emitEditing(
      emit,
      _form.copyWith(isLoadingCategories: true, clearCategoriesFailure: true),
    );
    final result = await _getCategories(const NoParams());
    _emitEditing(
      emit,
      result.fold(
        (failure) => _form.copyWith(
          isLoadingCategories: false,
          categoriesFailure: failure,
        ),
        (categories) => _form.copyWith(
          isLoadingCategories: false,
          categories: categories,
        ),
      ),
    );
  }

  Future<void> _onLocationRequested(
    RegisterGrievanceLocationRequestedEvent event,
    Emitter<RegisterGrievanceState> emit,
  ) async {
    if (_form.isFetchingLocation) return;
    _emitEditing(emit, _form.copyWith(isFetchingLocation: true));
    final result = await _getCurrentLocation(const NoParams());
    result.fold(
      (failure) {
        _emitEditing(emit, _form.copyWith(isFetchingLocation: false));
        _emitFailure(emit, failure);
      },
      (location) => _emitEditing(
        emit,
        _form.copyWith(isFetchingLocation: false, location: location),
      ),
    );
  }

  Future<void> _onEvidencePick(
    RegisterGrievanceEvidencePickRequestedEvent event,
    Emitter<RegisterGrievanceState> emit,
  ) async {
    final result = await _pickImage(PickImageParams(source: event.source));
    result.fold(
      (failure) => _emitFailure(emit, failure),
      (path) {
        if (path != null) {
          _emitEditing(emit, _form.copyWith(evidencePath: path));
        }
      },
    );
  }

  Future<void> _onAadhaarPick(
    RegisterGrievanceAadhaarPickRequestedEvent event,
    Emitter<RegisterGrievanceState> emit,
  ) async {
    final result = await _pickImage(
      const PickImageParams(source: ImageSourceType.gallery),
    );
    result.fold(
      (failure) => _emitFailure(emit, failure),
      (path) {
        if (path != null) {
          _emitEditing(emit, _form.copyWith(aadhaarPhotoPath: path));
        }
      },
    );
  }

  Future<void> _onVoiceStarted(
    RegisterGrievanceVoiceInputStartedEvent event,
    Emitter<RegisterGrievanceState> emit,
  ) async {
    if (_form.isListening) return;
    final result = await _startSpeech(const NoParams());
    await result.fold(
      (failure) async => _emitFailure(emit, failure),
      (words) async {
        _emitEditing(emit, _form.copyWith(isListening: true));
        await emit.forEach<String>(
          words,
          onData: (text) =>
              RegisterGrievanceEditingState(_form.copyWith(transcript: text)),
        );
        _emitEditing(emit, _form.copyWith(isListening: false));
      },
    );
  }

  Future<void> _onVoiceStopped(
    RegisterGrievanceVoiceInputStoppedEvent event,
    Emitter<RegisterGrievanceState> emit,
  ) async {
    if (!_form.isListening) return;
    final result = await _stopSpeech(const NoParams());
    _emitEditing(emit, _form.copyWith(isListening: false));
    result.fold((failure) => _emitFailure(emit, failure), (_) {});
  }

  Future<void> _onSubmitted(
    RegisterGrievanceSubmittedEvent event,
    Emitter<RegisterGrievanceState> emit,
  ) async {
    if (state is RegisterGrievanceSubmittingState) return;
    emit(RegisterGrievanceSubmittingState(_form));
    final result = await _submitComplaint(
      SubmitComplaintParams(
        userId: event.userId,
        name: event.name,
        email: event.email,
        phone: event.phone,
        address: event.address,
        city: event.city,
        description: event.description,
        dateOfIncident: event.dateOfIncident,
        categoryId: event.categoryId,
        location: _form.location,
        evidencePath: _form.evidencePath,
        aadhaarPhotoPath: _form.aadhaarPhotoPath,
      ),
    );
    result.fold(
      (failure) => _emitFailure(emit, failure),
      (_) => emit(RegisterGrievanceSuccessState(_form)),
    );
  }
}
