class AiModelSpec {
  final String id;
  final String displayName;
  final String capability;
  final String fileName;
  final int sizeMb;
  final int minRamMb;
  final String license;

  const AiModelSpec({
    required this.id,
    required this.displayName,
    required this.capability,
    required this.fileName,
    required this.sizeMb,
    required this.minRamMb,
    required this.license,
  });
}

class AiModelManifest {
  static const List<AiModelSpec> models = [
    AiModelSpec(
      id: 'whisper_small',
      displayName: 'Whisper Small (Multilingual)',
      capability: 'Auto Caption (Khmer / Chinese / English)',
      fileName: 'ggml-small.bin',
      sizeMb: 488,
      minRamMb: 2048,
      license: 'MIT',
    ),
    AiModelSpec(
      id: 'nllb_200_int8',
      displayName: 'NLLB-200 Distilled 600M INT8',
      capability: 'Offline Translation (KM <-> ZH <-> EN)',
      fileName: 'nllb-200-600m-int8.onnx',
      sizeMb: 650,
      minRamMb: 2048,
      license: 'CC-BY-NC-4.0',
    ),
    AiModelSpec(
      id: 'sherpa_tts',
      displayName: 'Sherpa-ONNX Voice Pack',
      capability: 'Offline TTS (Khmer / Chinese / English)',
      fileName: 'tts-voices-pack.tar',
      sizeMb: 180,
      minRamMb: 512,
      license: 'Apache-2.0',
    ),
    AiModelSpec(
      id: 'tesseract_ocr',
      displayName: 'Tesseract 5 Fast OCR',
      capability: 'OCR (khm, chi_sim, eng)',
      fileName: 'tessdata-fast-pack.tar',
      sizeMb: 45,
      minRamMb: 256,
      license: 'Apache-2.0',
    ),
  ];

  static int get totalRequiredMb => models.fold(0, (s, m) => s + m.sizeMb);
}
