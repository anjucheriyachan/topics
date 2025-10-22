import 'dart:io';

import 'package:topic_6/features/topic_8_speech_practice/models/super_speech_response_model.dart';
import 'package:topic_6/features/topic_8_speech_practice/repositories/super_speech_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'super_speech_event.dart';
part 'super_speech_state.dart';

class SuperSpeechBloc extends Bloc<SuperSpeechEvent, SuperSpeechState> {
  final SuperSpeechRepository repo;

  SuperSpeechBloc({required this.repo}) : super(const SuperSpeechInitial()) {
    on<SuperSpeechSubmitted>(_onSubmitted);
    on<SuperSpeechCleared>((event, emit) => emit(const SuperSpeechInitial()));
  }

  Future<void> _onSubmitted(
    SuperSpeechSubmitted event,
    Emitter<SuperSpeechState> emit,
  ) async {
    emit(const SuperSpeechLoading());

    try {
      final eval = await repo.evaluate(
        audioFile: event.audioFile,
        inputText: event.inputText,
        coreType: event.coreType,
        dictType: event.dictType,
        slack: event.slack,
        ageGroup: event.ageGroup,
      );

      emit(SuperSpeechSuccess(result: eval.result, raw: eval.raw));
    } catch (e) {
      // You can parse DioError here if you want finer messaging.
      emit(SuperSpeechFailure(e.toString()));
    }
  }
}
