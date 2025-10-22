/// Model for SuperSpeech API response
class SuperSpeechResponse {
  final SpeechSuperResult result;
  final Map<String, dynamic> raw;

  const SuperSpeechResponse({required this.result, required this.raw});

  factory SuperSpeechResponse.fromJson(Map<String, dynamic> json) {
    return SuperSpeechResponse(
      result: SpeechSuperResult.fromJson(json['result'] ?? {}),
      raw: json,
    );
  }
}

/// Parsed result from SuperSpeech evaluation
class SpeechSuperResult {
  final double overallScore;
  final double pronunciationScore;
  final double fluencyScore;
  final double accuracyScore;
  final String? transcription;
  final List<WordScore> wordScores;

  const SpeechSuperResult({
    required this.overallScore,
    required this.pronunciationScore,
    required this.fluencyScore,
    required this.accuracyScore,
    this.transcription,
    this.wordScores = const [],
  });

  factory SpeechSuperResult.fromJson(Map<String, dynamic> json) {
    return SpeechSuperResult(
      overallScore: (json['overallScore'] as num?)?.toDouble() ?? 0.0,
      pronunciationScore:
          (json['pronunciationScore'] as num?)?.toDouble() ?? 0.0,
      fluencyScore: (json['fluencyScore'] as num?)?.toDouble() ?? 0.0,
      accuracyScore: (json['accuracyScore'] as num?)?.toDouble() ?? 0.0,
      transcription: json['transcription'] as String?,
      wordScores:
          (json['wordScores'] as List<dynamic>?)
              ?.map((e) => WordScore.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'overallScore': overallScore,
      'pronunciationScore': pronunciationScore,
      'fluencyScore': fluencyScore,
      'accuracyScore': accuracyScore,
      'transcription': transcription,
      'wordScores': wordScores.map((e) => e.toJson()).toList(),
    };
  }
}

/// Individual word score in SuperSpeech result
class WordScore {
  final String word;
  final double score;
  final String? errorType;

  const WordScore({required this.word, required this.score, this.errorType});

  factory WordScore.fromJson(Map<String, dynamic> json) {
    return WordScore(
      word: json['word'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      errorType: json['errorType'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'word': word, 'score': score, 'errorType': errorType};
  }
}
