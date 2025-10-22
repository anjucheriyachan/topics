import 'dart:io';
import 'package:topic_6/features/topic_8_speech_practice/models/super_speech_response_model.dart';

/// Repository for SuperSpeech API integration
class SuperSpeechRepository {
  /// Evaluates speech using SuperSpeech API
  Future<SuperSpeechResponse> evaluate({
    required File audioFile,
    required String inputText,
    String? coreType,
    String? dictType,
    double? slack,
    int? ageGroup,
  }) async {
    // Set defaults
    final effectiveCoreType = coreType ?? 'en.word.score';
    final effectiveDictType = dictType ?? 'word';
    final effectiveSlack = slack ?? 1.0;
    final effectiveAgeGroup = ageGroup ?? 0; // 0 = adult default
    // TODO: Implement actual API call to SuperSpeech service
    // For now, return a mock result
    await Future.delayed(const Duration(milliseconds: 800));

    // Mock implementation
    final words = inputText.split(' ');
    final wordScores = words.map((word) {
      final score = 70.0 + (word.hashCode % 30);
      return WordScore(
        word: word,
        score: score,
        errorType: score < 80 ? 'mispronunciation' : null,
      );
    }).toList();

    final overallScore = wordScores.isEmpty
        ? 0.0
        : wordScores.map((e) => e.score).reduce((a, b) => a + b) /
              wordScores.length;

    final result = SpeechSuperResult(
      overallScore: overallScore,
      pronunciationScore: overallScore - 5 + (DateTime.now().millisecond % 10),
      fluencyScore: overallScore - 3 + (DateTime.now().millisecond % 8),
      accuracyScore: overallScore + 2,
      transcription: inputText,
      wordScores: wordScores,
    );

    final raw = {
      'result': result.toJson(),
      'metadata': {
        'coreType': effectiveCoreType,
        'dictType': effectiveDictType,
        'slack': effectiveSlack,
        'ageGroup': effectiveAgeGroup,
      },
    };

    return SuperSpeechResponse(result: result, raw: raw);
  }
}
