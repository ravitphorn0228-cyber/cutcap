import 'dart:io';

class AiAutoEditorService {
  /// Detects silent segments in video/audio using FFmpeg silencedetect
  Future<List<String>> detectSilentSegments(String mediaPath) async {
    final res = await Process.run('ffmpeg', [
      '-i',
      mediaPath,
      '-af',
      'silencedetect=noise=-35dB:d=0.6',
      '-f',
      'null',
      '-',
    ]);
    final stderrText = res.stderr.toString();
    final lines = stderrText
        .split('\n')
        .where((l) => l.contains('silence_start') || l.contains('silence_end'))
        .toList();
    return lines;
  }
}
