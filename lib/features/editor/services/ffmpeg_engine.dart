import 'dart:io';

enum ExportResolution { hd720, fhd1080, uhd4k }

class FFmpegEngine {
  String get ffmpegBinary {
    if (Platform.isWindows) return 'ffmpeg.exe';
    return 'ffmpeg';
  }

  String _videoEncoder() {
    if (Platform.isMacOS || Platform.isIOS) return 'h264_videotoolbox';
    if (Platform.isAndroid) return 'h264_mediacodec';
    return 'libx264'; // Safe default on Windows/Linux; switchable to h264_nvenc
  }

  List<String> buildExportCommand({
    required String inputPath,
    required String outputPath,
    required ExportResolution resolution,
    double speed = 1.0,
    double brightness = 0.0,
    double contrast = 1.0,
    double saturation = 1.0,
    String? srtSubtitlePath,
    bool chromaKey = false,
  }) {
    final scale = switch (resolution) {
      ExportResolution.hd720 => '1280:720',
      ExportResolution.fhd1080 => '1920:1080',
      ExportResolution.uhd4k => '3840:2160',
    };

    final filters = <String>[
      'scale=$scale:force_original_aspect_ratio=decrease,pad=$scale:(ow-iw)/2:(oh-ih)/2',
      'eq=brightness=$brightness:contrast=$contrast:saturation=$saturation',
    ];

    if (speed != 1.0) {
      filters.add('setpts=${(1.0 / speed).toStringAsFixed(3)}*PTS');
    }
    if (chromaKey) {
      filters.add('chromakey=0x00FF00:0.12:0.2');
    }
    if (srtSubtitlePath != null && srtSubtitlePath.isNotEmpty) {
      final escaped = srtSubtitlePath.replaceAll('\\', '/').replaceAll(':', '\\:');
      filters.add("subtitles='$escaped':force_style='FontName=Noto Sans Khmer,FontSize=22'");
    }

    return [
      '-y',
      '-i',
      inputPath,
      '-vf',
      filters.join(','),
      '-c:v',
      _videoEncoder(),
      '-preset',
      'medium',
      '-crf',
      '18',
      '-c:a',
      'aac',
      '-b:a',
      '192k',
      outputPath,
    ];
  }

  Future<ProcessResult> runFFmpeg(List<String> args) async {
    return Process.run(ffmpegBinary, args);
  }
}
