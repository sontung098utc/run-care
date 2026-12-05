import 'package:flutter_tts/flutter_tts.dart';

/// Bilingual (EN/VI) Audio Coach TTS service with graceful fallbacks so unit
/// tests and unsupported platforms never throw platform-channel exceptions.
class AudioCoachService {
  FlutterTts? _tts;

  AudioCoachService({FlutterTts? tts}) : _tts = tts;

  FlutterTts? _ensureTts() {
    if (_tts != null) return _tts;
    try {
      _tts = FlutterTts();
      return _tts;
    } catch (_) {
      return null;
    }
  }

  /// Speaks [text] in Vietnamese (`vi-VN`) or English (`en-US`) at a calm
  /// coaching speech rate (`0.5`).
  Future<void> speakCue({
    required String text,
    required String languageCode,
  }) async {
    if (text.trim().isEmpty) return;
    final tts = _ensureTts();
    if (tts == null) return;

    final locale = languageCode.toLowerCase().startsWith('vi')
        ? 'vi-VN'
        : 'en-US';
    try {
      await tts.setLanguage(locale);
      await tts.setSpeechRate(0.5);
      await tts.speak(text);
    } catch (_) {
      // Gracefully ignore platform-channel errors on unsupported platforms/tests.
    }
  }

  /// Stops any currently playing audio cue.
  Future<void> stop() async {
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (_) {
      // Gracefully ignore platform-channel errors on unsupported platforms/tests.
    }
  }

  static const List<String> _enCues = [
    'Keep a steady 3 to 2 breathing rhythm: three steps in, two steps out.',
    'Swing your arms at 90 degrees close to your torso, avoid crossing your chest.',
    'Land midfoot directly under your hips with light, quick strides.',
    'Relax your shoulders and jaw, and keep your gaze forward.',
  ];

  static const List<String> _viCues = [
    'Giữ nhịp thở 3 bước hít vào, 2 bước thở ra thật đều.',
    'Đánh tay góc 90 độ sát thân, không vung chéo qua ngực.',
    'Đáp giữa bàn chân ngay dưới hông, giữ bước chạy nhẹ và gọn.',
    'Thả lỏng vai và hàm, mắt nhìn thẳng về phía trước.',
  ];

  /// Cycles through 4 crisp running-form coaching cues (3:2 breathing, 90° arm
  /// swing, midfoot under hip, relaxed shoulders) based on [elapsedSeconds].
  static String formCueForMinute(int elapsedSeconds, {required bool isVi}) {
    final safeSeconds = elapsedSeconds < 0 ? 0 : elapsedSeconds;
    final index = (safeSeconds ~/ 60) % 4;
    return isVi ? _viCues[index] : _enCues[index];
  }
}
