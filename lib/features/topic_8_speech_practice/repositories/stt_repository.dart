import 'dart:io';
import 'package:topic_6/features/topic_8_speech_practice/models/stt_response_model.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

export 'package:topic_6/features/topic_8_speech_practice/models/stt_mode.dart';

class SttResult {
  final double confidencePercentage;
  final bool isPass;
  final Map<String, dynamic>? raw;
  final String? detectedText;

  const SttResult({
    required this.confidencePercentage,
    required this.isPass,
    this.raw,
    this.detectedText,
  });
}

class SttRepository {
  SttRepository({
    Dio? dio,
    this.baseUrl = 'http://13.201.225.247:80',
    this.phonemeEndpoint = 'https://mlgateway.aptyread.ai/audio/phoneme/verify',
    this.wordConfidenceEndpoint =
        'https://mlgateway.aptyread.ai/audio/letter/verify',
    this.phonemePassThreshold = 80.0,
    this.wordConfidencePassThreshold = 60.0,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 20),
               receiveTimeout: const Duration(seconds: 20),
               sendTimeout: const Duration(seconds: 20),
             ),
           );

  final Dio _dio;
  final String baseUrl;
  final String phonemeEndpoint;
  final String wordConfidenceEndpoint;
  final double phonemePassThreshold;
  final double wordConfidencePassThreshold;

  Future<SttResult> evaluatePhoneme({
    required File audioFile,
    required String targetPhoneme,
    double? passThreshold,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        audioFile.path,
        filename: 'audio.wav',
        contentType: MediaType('audio', 'wav'),
      ),
      'targetPhoneme': targetPhoneme.toLowerCase(),
    });

    final res = await _dio.post(
      phonemeEndpoint,
      data: form,
      options: Options(
        contentType: 'multipart/form-data',
        validateStatus: (_) => true,
      ),
    );

    _ensureOk(res);

    // Robust parse (supports both shapes)
    final api = STTAPIResponseModel.fromDynamic(res.data);
    final conf = api.confidencePercentage;
    final threshold = passThreshold ?? phonemePassThreshold;
    final displayText = (api.detectedText?.trim().isNotEmpty == true)
        ? api.detectedText!.trim()
        : (api.detections.isNotEmpty ? api.detections.first.text.trim() : null);

    return SttResult(
      confidencePercentage: conf,
      isPass: conf >= threshold,
      raw: _asMap(res.data),
      detectedText: displayText,
    );
  }

  Future<SttResult> evaluateWordConfidence({
    required File audioFile,
    required String targetText,
    double? passThreshold,
  }) async {
    // NOTE: Your server expects "targetLetter" (kept as-is).
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        audioFile.path,
        filename: 'audio.wav',
        contentType: MediaType('audio', 'wav'),
      ),
      'targetLetter': targetText.toLowerCase(),
    });

    final res = await _dio.post(
      wordConfidenceEndpoint,
      data: form,
      options: Options(
        contentType: 'multipart/form-data',
        validateStatus: (_) => true,
      ),
    );

    _ensureOk(res);

    final api = STTAPIResponseModel.fromDynamic(res.data);
    final conf = api.confidencePercentage;
    final threshold = passThreshold ?? wordConfidencePassThreshold;
    final displayText = (api.detectedText?.trim().isNotEmpty == true)
        ? api.detectedText!.trim()
        : (api.detections.isNotEmpty ? api.detections.first.text.trim() : null);

    return SttResult(
      confidencePercentage: conf,
      isPass: conf >= threshold,
      raw: _asMap(res.data),
      detectedText: displayText,
    );
  }

  // ---- helpers ----
  void _ensureOk(Response res) {
    final code = res.statusCode ?? 500;
    if (code >= 400) {
      final data = _asMap(res.data);
      final msg = (data['message'] ?? 'STT server error ($code)').toString();
      throw Exception(msg);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }
}
