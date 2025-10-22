

part of 'sttbloc_bloc.dart';


abstract class STTState extends Equatable {
  const STTState();
  @override
  List<Object?> get props => [];
}

class STTIdle extends STTState {}

class STTListening extends STTState {}

class STTEvaluating extends STTState {}

class STTSuccess extends STTState {
  final SttMode mode;
  final double confidencePercentage;
  final bool isPass;
  final String detectedText; // 👈 NEW (empty string if none)

  const STTSuccess({
    required this.mode,
    required this.confidencePercentage,
    required this.isPass,
    this.detectedText = '',
  });

  @override
  List<Object?> get props => [mode, confidencePercentage, isPass, detectedText];
}

class STTFailure extends STTState {
  final String message;
  const STTFailure(this.message);
  @override
  List<Object?> get props => [message];
}
