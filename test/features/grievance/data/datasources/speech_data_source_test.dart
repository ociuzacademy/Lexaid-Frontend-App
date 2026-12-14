import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/speech_data_source.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSpeechToText speech;
  late SpeechDataSourceImpl dataSource;
  SpeechStatusListener? onStatus;

  setUp(() {
    speech = MockSpeechToText();
    dataSource = SpeechDataSourceImpl(speech);
    when(
      () => speech.initialize(
        onStatus: any(named: 'onStatus'),
        onError: any(named: 'onError'),
      ),
    ).thenAnswer((invocation) async {
      onStatus = invocation.namedArguments[#onStatus] as SpeechStatusListener?;
      return true;
    });
    when(() => speech.stop()).thenAnswer((_) async {});
  });

  test('streams recognised words and closes when speech is done', () async {
    when(() => speech.listen(onResult: any(named: 'onResult')))
        .thenAnswer((invocation) async {
      final onResult =
          invocation.namedArguments[#onResult] as SpeechResultListener;
      onResult(
        SpeechRecognitionResult(
          [const SpeechRecognitionWords('water leak', 1)],
          false,
        ),
      );
    });

    final stream = await dataSource.startListening();
    onStatus?.call(SpeechToText.doneStatus);

    await expectLater(stream, emitsInOrder(['water leak', emitsDone]));
  });

  test('throws DeviceException when speech is not available', () {
    when(
      () => speech.initialize(
        onStatus: any(named: 'onStatus'),
        onError: any(named: 'onError'),
      ),
    ).thenAnswer((_) async => false);

    expect(
      dataSource.startListening,
      throwsA(const DeviceException(DeviceFeature.speech)),
    );
  });

  test('stopListening stops the plugin and closes the stream', () async {
    when(() => speech.listen(onResult: any(named: 'onResult')))
        .thenAnswer((_) async {});

    final stream = await dataSource.startListening();
    await dataSource.stopListening();

    await expectLater(stream, emitsDone);
    verify(() => speech.stop()).called(1);
  });
}
