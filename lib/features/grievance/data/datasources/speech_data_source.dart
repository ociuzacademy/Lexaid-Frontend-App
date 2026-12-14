import 'dart:async';

import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Voice typing. The stream emits the words recognised so far and closes
/// when the plugin stops listening (user stopped, silence or error).
abstract interface class SpeechDataSource {
  Future<Stream<String>> startListening();

  Future<void> stopListening();
}

class SpeechDataSourceImpl implements SpeechDataSource {
  SpeechDataSourceImpl(this._speech);

  final SpeechToText _speech;
  StreamController<String>? _controller;
  bool _initialized = false;

  @override
  Future<Stream<String>> startListening() async {
    _closeController();
    try {
      if (!_initialized) {
        _initialized = await _speech.initialize(
          onStatus: _onStatus,
          onError: (_) => _closeController(),
        );
      }
    } on Object {
      throw const DeviceException(DeviceFeature.speech);
    }
    if (!_initialized) throw const DeviceException(DeviceFeature.speech);

    final controller = StreamController<String>();
    _controller = controller;
    try {
      await _speech.listen(
        onResult: (result) {
          if (!controller.isClosed) controller.add(result.recognizedWords);
        },
      );
    } on Object {
      _closeController();
      throw const DeviceException(DeviceFeature.speech);
    }
    return controller.stream;
  }

  @override
  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } on Object {
      throw const DeviceException(DeviceFeature.speech);
    } finally {
      _closeController();
    }
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _closeController();
    }
  }

  void _closeController() {
    final controller = _controller;
    _controller = null;
    if (controller != null && !controller.isClosed) {
      // Not awaited on purpose: close() only completes once a listener has
      // received the done event, which may never happen.
      unawaited(controller.close());
    }
  }
}
