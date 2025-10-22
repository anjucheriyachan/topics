part of 'super_speech_bloc.dart';

abstract class SuperSpeechEvent extends Equatable {
  const SuperSpeechEvent();
  @override
  List<Object?> get props => [];
}

/// Fire when user taps “Upload to SpeechSuper”
class SuperSpeechSubmitted extends SuperSpeechEvent {
  final File audioFile;
  final String inputText;

  /// Optional overrides (fallback to repository defaults)
  final String? coreType;
  final String? dictType;
  final double? slack;
  final int? ageGroup;

  const SuperSpeechSubmitted({
    required this.audioFile,
    required this.inputText,
    this.coreType,
    this.dictType,
    this.slack,
    this.ageGroup,
  });

  @override
  List<Object?> get props => [audioFile.path, inputText, coreType, dictType, slack, ageGroup];
}

/// Clear current result (e.g., when user edits target text)
class SuperSpeechCleared extends SuperSpeechEvent {
  const SuperSpeechCleared();
}
