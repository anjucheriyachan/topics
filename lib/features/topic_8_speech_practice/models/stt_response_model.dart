// lib/student/classroom/classroom_features/STT/stt_api_response_model.dart
class STTAPIResponseModel {
  final double confidencePercentage;
  final String? detectedText;
  final List<STTDetection> detections;

  const STTAPIResponseModel({
    required this.confidencePercentage,
    this.detectedText,
    this.detections = const [],
  });

  /// Accepts any dynamic JSON-like payload (Map, JSON-decoded Map),
  /// and safely extracts fields. Returns 0.0 confidence if missing.
  factory STTAPIResponseModel.fromDynamic(dynamic data) {
    final map = _asMap(data);

    // Confidence can be num or String. Fallback to 0.0 if absent.
    final confRaw = map['confidencePercentage'];
    final conf = (confRaw is num)
        ? confRaw.toDouble()
        : (confRaw is String ? double.tryParse(confRaw) ?? 0.0 : 0.0);

    // Optional fields
    final detectedText = map['detectedText'] as String?;

    // Optional list
    final detRaw = map['detections'];
    final detections = (detRaw is List)
        ? detRaw
              .whereType<Map>() // ignore anything weird
              .map((e) => STTDetection.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : const <STTDetection>[];

    return STTAPIResponseModel(
      confidencePercentage: conf,
      detectedText: detectedText,
      detections: detections,
    );
  }

  Map<String, dynamic> toJson() => {
    'confidencePercentage': confidencePercentage,
    if (detectedText != null) 'detectedText': detectedText,
    if (detections.isNotEmpty)
      'detections': detections.map((e) => e.toJson()).toList(),
  };

  bool isPass(double threshold) => confidencePercentage >= threshold;

  // --- helpers ---
  static Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }
}

class STTDetection {
  final String text;
  final double confidencePercentage;

  const STTDetection({required this.text, required this.confidencePercentage});

  factory STTDetection.fromJson(Map<String, dynamic> json) {
    final cp = json['confidencePercentage'];
    return STTDetection(
      text: (json['text'] as String?) ?? '',
      confidencePercentage: (cp is num)
          ? cp.toDouble()
          : (cp is String ? double.tryParse(cp) ?? 0.0 : 0.0),
    );
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'confidencePercentage': confidencePercentage,
  };
}
