import 'dart:io';

class KhmerSttService {
  /// Extracts 16kHz mono WAV required by whisper.cpp
  Future<bool> extractAudioForWhisper(String videoPath, String wavOutputPath) async {
    final res = await Process.run('ffmpeg', [
      '-y',
      '-i',
      videoPath,
      '-vn',
      '-ar',
      '16000',
      '-ac',
      '1',
      '-c:a',
      'pcm_s16le',
      wavOutputPath,
    ]);
    return res.exitCode == 0;
  }

  /// Runs local whisper.cpp binary/FFI with multilingual model (km, zh, en)
  Future<String> transcribeOffline({
    required String whisperBinPath,
    required String modelPath,
    required String wavPath,
    String language = 'km',
  }) async {
    final res = await Process.run(whisperBinPath, [
      '-m',
      modelPath,
      '-f',
      wavPath,
      '-l',
      language,
      '--output-srt',
    ]);
    if (res.exitCode != 0) {
      throw Exception('Whisper offline error: ${res.stderr}');
    }
    final srtFile = File('$wavPath.srt');
    return await srtFile.exists() ? await srtFile.readAsString() : '';
  }
}
