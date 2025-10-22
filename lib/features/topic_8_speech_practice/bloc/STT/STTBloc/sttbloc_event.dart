

part of 'sttbloc_bloc.dart';

abstract class STTEvent extends Equatable {
  const STTEvent();
  @override
  List<Object?> get props => [];
}

class STTStartListening extends STTEvent {}

class STTReset extends STTEvent {}

class STTSubmit extends STTEvent {
  final SttMode mode;
  final File audioFile;
  final String target; // targetPhoneme OR targetText depending on mode
  final double? passThreshold;

  const STTSubmit({
    required this.mode,
    required this.audioFile,
    required this.target,
    this.passThreshold,
  });

  @override
  List<Object?> get props => [mode, audioFile.path, target, passThreshold];
}
