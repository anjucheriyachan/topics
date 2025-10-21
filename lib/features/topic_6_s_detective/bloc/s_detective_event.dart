part of 's_detective_bloc.dart';

abstract class SDetectiveEvent {}

class StartGameEvent extends SDetectiveEvent {}

class LetterTappedEvent extends SDetectiveEvent {
  final int row;
  final int col;

  LetterTappedEvent({required this.row, required this.col});
}

class RequestHintEvent extends SDetectiveEvent {}

class DismissHintEvent extends SDetectiveEvent {}

class ShowHintLetterEvent extends SDetectiveEvent {}

class ShowHintDialogEvent extends SDetectiveEvent {}

class TimerTickEvent extends SDetectiveEvent {}

class ResetGameEvent extends SDetectiveEvent {}

class HideFeedbackEvent extends SDetectiveEvent {}