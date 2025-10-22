part of 'super_speech_bloc.dart';

abstract class SuperSpeechState extends Equatable {
  const SuperSpeechState();
  @override
  List<Object?> get props => [];
}

class SuperSpeechInitial extends SuperSpeechState {
  const SuperSpeechInitial();
}

class SuperSpeechLoading extends SuperSpeechState {
  const SuperSpeechLoading();
}

/// Success holds both parsed result and raw response for debug panel
class SuperSpeechSuccess extends SuperSpeechState {
  final SpeechSuperResult result;
  final Map<String, dynamic> raw;

  const SuperSpeechSuccess({
    required this.result,
    required this.raw,
  });

  @override
  List<Object?> get props => [result, raw];
}

class SuperSpeechFailure extends SuperSpeechState {
  final String message;
  final Map<String, dynamic>? raw;

  const SuperSpeechFailure(this.message, {this.raw});

  @override
  List<Object?> get props => [message, raw];
}
