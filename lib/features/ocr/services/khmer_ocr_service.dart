import 'dart:io';

class KhmerOcrService {
  /// Extracts Khmer, Chinese, and English text offline using Tesseract 5
  Future<String> extractTextFromImage({
    required String imagePath,
    required String tessdataDir,
    String languages = 'khm+chi_sim+eng',
  }) async {
    final res = await Process.run('tesseract', [
      imagePath,
      'stdout',
      '--tessdata-dir',
      tessdataDir,
      '-l',
      languages,
      '--psm',
      '6',
    ]);
    if (res.exitCode != 0) {
      throw Exception('Tesseract OCR error: ${res.stderr}');
    }
    return (res.stdout as String).trim();
  }
}
