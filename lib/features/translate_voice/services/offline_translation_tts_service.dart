import 'dart:io';
import '../../../shared/models/project_models.dart';

class OfflineTranslationTtsService {
  /// Translates subtitle segments using local NLLB-200 ONNX/CTranslate2 runner
  Future<List<SubtitleSegment>> translateSubtitlesOffline({
    required List<SubtitleSegment> segments,
    required String sourceLang, // 'khm_Khmr', 'zho_Hans', 'eng_Latn'
    required String targetLang,
    required String translatorBinPath,
    required String modelDir,
  }) async {
    final List<SubtitleSegment> result = [];
    for (final seg in segments) {
      final res = await Process.run(translatorBinPath, [
        '--model',
        modelDir,
        '--src',
        sourceLang,
        '--tgt',
        targetLang,
        '--text',
        seg.text,
      ]);
      final translated = res.exitCode == 0 ? (res.stdout as String).trim() : seg.text;
      result.add(seg.copyWith(text: translated, langCode: targetLang));
    }
    return result;
  }

  /// Generates offline WAV voice-over via Sherpa-ONNX TTS
  Future<bool> synthesizeVoiceOffline({
    required String sherpaBinPath,
    required String modelPath,
    required String tokensPath,
    required String text,
    required String outputWavPath,
    double speed = 1.0,
  }) async {
    final res = await Process.run(sherpaBinPath, [
      '--vits-model=$modelPath',
      '--vits-tokens=$tokensPath',
      '--vits-length-scale=${(1.0 / speed).toStringAsFixed(2)}',
      '--output-filename=$outputWavPath',
      text,
    ]);
    return res.exitCode == 0;
  }
}
