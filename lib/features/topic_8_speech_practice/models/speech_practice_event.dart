import 'speech_practice_state.dart';

abstract class SpeechPracticeEvent {}

class StartSpeakingModeEvent extends SpeechPracticeEvent {}

class StartListenModeEvent extends SpeechPracticeEvent {}

class StartRecordingEvent extends SpeechPracticeEvent {}

class StopRecordingEvent extends SpeechPracticeEvent {}

class SoundDetectedEvent extends SpeechPracticeEvent {}

class ProcessSpeechEvent extends SpeechPracticeEvent {
  final bool soundDetected;
  final RecognitionQuality recognitionQuality;
  final double confidence;

  ProcessSpeechEvent({
    required this.soundDetected,
    required this.recognitionQuality,
    this.confidence = 0.0,
  });
}

class StartWordPracticeEvent extends SpeechPracticeEvent {}

class NextWordEvent extends SpeechPracticeEvent {}

class PlayWordIntroEvent extends SpeechPracticeEvent {}

class ShowSummaryEvent extends SpeechPracticeEvent {}

class ContinueFromSummaryEvent extends SpeechPracticeEvent {}

class GoBackEvent extends SpeechPracticeEvent {}
