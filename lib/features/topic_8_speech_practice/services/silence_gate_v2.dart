import 'dart:async';
import 'package:record/record.dart';

/// More robust silence/noise gate for `AudioRecorder` (record plugin).
class SilenceGateV2 {
  final AudioRecorder rec;

  /// How long to watch before deciding; if no speech by then => silence.
  final int timeoutMs;

  /// Calibrate room noise for this long.
  final int calibrateMs;

  /// Require at least this much *continuous* time above the gate to count as speech.
  final int minSpeechMs;

  /// Speech must rise this much above the noise floor (in dB).
  final double deltaDb;

  /// If no frame ever reaches this absolute level, treat as silence anyway.
  final double absFloorDb;

  /// Hysteresis band to avoid flicker (dB). Drop back below (gate - hysteresis) to reset.
  final double hysteresisDb;

  SilenceGateV2(
    this.rec, {
    this.timeoutMs = 1400,
    this.calibrateMs = 350,
    this.minSpeechMs = 220,
    this.deltaDb = 10,
    this.absFloorDb = -45, // At least one frame should be this loud
    this.hysteresisDb = 3, // Smooths above/below swaps
  });

  Future<bool> waitForSpeech() async {
    // 1) Warm-up + calibration
    final baseline = <double>[];
    final warmup = rec
        .onAmplitudeChanged(const Duration(milliseconds: 20))
        .listen((a) {
          final db = _toDb(a);
          // Ignore junk frames; keep typical idle noise
          if (db == null || db <= -160.0 || db.isNaN) return;
          baseline.add(db);
        });

    await Future.delayed(Duration(milliseconds: calibrateMs));
    await warmup.cancel();

    final noiseFloor = baseline.isEmpty ? -60.0 : _percentile(baseline, 0.60);
    final riseGate = (noiseFloor + deltaDb).clamp(-80.0, -5.0); // keep sane
    final fallGate = (riseGate - hysteresisDb).clamp(-90.0, -8.0);

    // 2) Detection loop
    int aboveMs = 0;
    bool hitAbsFloor = false;

    final sub = rec.onAmplitudeChanged(const Duration(milliseconds: 20)).listen(
      (a) {
        final db = _toDb(a) ?? -160.0;
        if (db >= absFloorDb) hitAbsFloor = true;

        if (db >= riseGate) {
          aboveMs += 20;
        } else if (db <= fallGate) {
          // only reset if we dip clearly below the hysteresis band
          aboveMs = 0;
        }
      },
    );

    final sw = Stopwatch()..start();
    bool spoken = false;

    while (sw.elapsedMilliseconds < timeoutMs) {
      await Future.delayed(const Duration(milliseconds: 20));
      if (aboveMs >= minSpeechMs) {
        spoken = true;
        break;
      }
    }
    await sub.cancel();

    // Must pass absolute sanity floor at least once (filters A/C hum)
    if (!hitAbsFloor) return false;

    return spoken;
  }

  double? _toDb(Amplitude? a) {
    if (a == null) return null;
    final v = a.current.toDouble();
    if (v.isNaN) return null;
    // Plugin values are already ~dBFS on Android; clamp to a sane range.
    return v.clamp(-160.0, 0.0);
  }

  double _percentile(List<double> xs, double p) {
    if (xs.isEmpty) return -60.0;
    final s = [...xs]..sort();
    final idx = (p.clamp(0.0, 1.0) * (s.length - 1)).round();
    return s[idx];
  }
}
