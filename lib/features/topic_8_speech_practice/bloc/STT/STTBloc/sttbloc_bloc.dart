// lib/student/classroom/classroom_features/STT/STTBloc/sttbloc_bloc.dart
import 'dart:async';
import 'dart:io';

import 'package:topic_6/features/topic_8_speech_practice/repositories/stt_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'sttbloc_event.dart';
part 'sttbloc_state.dart';

class STTBloc extends Bloc<STTEvent, STTState> {
  STTBloc(this.repo) : super(STTIdle()) {
    on<STTStartListening>((e, emit) => emit(STTListening()));
    on<STTReset>((e, emit) => emit(STTIdle()));
    on<STTSubmit>(_onSubmit);
  }

  final SttRepository repo;

  // Optional but very helpful:
  @override
  void onEvent(STTEvent event) {
    // ignore: avoid_print
    print('📨 STTBloc.onEvent -> ${event.runtimeType}');
    super.onEvent(event);
  }

  @override
  void onTransition(Transition<STTEvent, STTState> t) {
    // ignore: avoid_print
    print(
      '🔁 STTBloc.transition ${t.currentState.runtimeType} '
      '-> ${t.event.runtimeType} -> ${t.nextState.runtimeType}',
    );
    super.onTransition(t);
  }

  Future<void> _onSubmit(STTSubmit event, Emitter<STTState> emit) async {
    print('submit called');
    emit(STTEvaluating());

    try {
      final exists = await event.audioFile.exists();
      final size = exists ? await event.audioFile.length() : 0;
      final ts = DateTime.now().toIso8601String();
      // ignore: avoid_print
      print(
        '[$ts] 🎯 STT SUBMIT mode=${event.mode} target="${event.target}" '
        'file="${event.audioFile.path}" exists=$exists size=$size '
        'threshold=${event.passThreshold}',
      );
    } catch (_) {}

    try {
      print('stt repo to call');
      switch (event.mode) {
        case SttMode.phoneme:
          final r = await repo.evaluatePhoneme(
            audioFile: event.audioFile,
            targetPhoneme: event.target,
            passThreshold: event.passThreshold,
          );

          print(
            '✅ PHONEME RESULT '
            'confidence=${r.confidencePercentage.toStringAsFixed(2)}% '
            'isPass=${r.isPass}',
          );

          emit(
            STTSuccess(
              mode: SttMode.phoneme,
              confidencePercentage: r.confidencePercentage,
              isPass: r.isPass,
              detectedText: r.detectedText ?? '', // 👈 add this
            ),
          );

          break;

        case SttMode.wordConfidence:
          final r = await repo.evaluateWordConfidence(
            audioFile: event.audioFile,
            targetText: event.target,
            passThreshold: event.passThreshold,
          );
          // ignore: avoid_print
          print(
            '✅ WORD_CONFIDENCE RESULT '
            'confidence=${r.confidencePercentage.toStringAsFixed(2)}% '
            'isPass=${r.isPass}',
          );
          emit(
            STTSuccess(
              mode: SttMode.wordConfidence,
              confidencePercentage: r.confidencePercentage,
              isPass: r.isPass,
              detectedText: r.detectedText ?? '', // 👈 add this
            ),
          );

          break;
      }
    } on TimeoutException {
      // ignore: avoid_print
      print('⏰ STT request timed out');
      emit(const STTFailure('Request timed out'));
    } catch (e) {
      // ignore: avoid_print
      print('❌ STT error: $e');
      emit(STTFailure(e.toString()));
    }
  }
}
