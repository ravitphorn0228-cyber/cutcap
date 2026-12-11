import 'dart:convert';

enum TrackType { video, image, audio, text }

class FilterSettings {
  final double brightness; // -1.0 to 1.0
  final double contrast;   // 0.0 to 2.0
  final double saturation; // 0.0 to 3.0
  final bool chromaKeyEnabled;
  final String chromaKeyColor;

  const FilterSettings({
    this.brightness = 0.0,
    this.contrast = 1.0,
    this.saturation = 1.0,
    this.chromaKeyEnabled = false,
    this.chromaKeyColor = '0x00FF00',
  });

  Map<String, dynamic> toJson() => {
        'brightness': brightness,
        'contrast': contrast,
        'saturation': saturation,
        'chromaKeyEnabled': chromaKeyEnabled,
        'chromaKeyColor': chromaKeyColor,
      };

  factory FilterSettings.fromJson(Map<String, dynamic> j) => FilterSettings(
        brightness: (j['brightness'] ?? 0.0).toDouble(),
        contrast: (j['contrast'] ?? 1.0).toDouble(),
        saturation: (j['saturation'] ?? 1.0).toDouble(),
        chromaKeyEnabled: j['chromaKeyEnabled'] ?? false,
        chromaKeyColor: j['chromaKeyColor'] ?? '0x00FF00',
      );
}

class TimelineClip {
  final String id;
  final String projectId;
  final TrackType trackType;
  final String mediaPath;
  final String displayName;
  final int startMs;
  final int durationMs;
  final int trimStartMs;
  final double speed;
  final double volume;
  final bool reversed;
  final int rotationDeg;
  final FilterSettings filters;

  const TimelineClip({
    required this.id,
    required this.projectId,
    required this.trackType,
    required this.mediaPath,
    required this.displayName,
    required this.startMs,
    required this.durationMs,
    this.trimStartMs = 0,
    this.speed = 1.0,
    this.volume = 1.0,
    this.reversed = false,
    this.rotationDeg = 0,
    this.filters = const FilterSettings(),
  });

  TimelineClip copyWith({
    int? startMs,
    int? durationMs,
    int? trimStartMs,
    double? speed,
    double? volume,
    bool? reversed,
    int? rotationDeg,
    FilterSettings? filters,
  }) {
    return TimelineClip(
      id: id,
      projectId: projectId,
      trackType: trackType,
      mediaPath: mediaPath,
      displayName: displayName,
      startMs: startMs ?? this.startMs,
      durationMs: durationMs ?? this.durationMs,
      trimStartMs: trimStartMs ?? this.trimStartMs,
      speed: speed ?? this.speed,
      volume: volume ?? this.volume,
      reversed: reversed ?? this.reversed,
      rotationDeg: rotationDeg ?? this.rotationDeg,
      filters: filters ?? this.filters,
    );
  }

  Map<String, dynamic> toDbMap() => {
        'id': id,
        'project_id': projectId,
        'track_type': trackType.name,
        'media_path': mediaPath,
        'start_ms': startMs,
        'duration_ms': durationMs,
        'trim_start_ms': trimStartMs,
        'speed': speed,
        'volume': volume,
        'properties_json': jsonEncode({
          'displayName': displayName,
          'reversed': reversed,
          'rotationDeg': rotationDeg,
          'filters': filters.toJson(),
        }),
      };
}

class SubtitleSegment {
  final String id;
  final String projectId;
  final int startMs;
  final int endMs;
  final String langCode;
  final String text;

  const SubtitleSegment({
    required this.id,
    required this.projectId,
    required this.startMs,
    required this.endMs,
    required this.langCode,
    required this.text,
  });

  SubtitleSegment copyWith({String? text, String? langCode, int? startMs, int? endMs}) {
    return SubtitleSegment(
      id: id,
      projectId: projectId,
      startMs: startMs ?? this.startMs,
      endMs: endMs ?? this.endMs,
      langCode: langCode ?? this.langCode,
      text: text ?? this.text,
    );
  }
}

class CutCapProject {
  final String id;
  final String name;
  final String aspectRatio;
  final int fps;
  final int updatedAt;

  const CutCapProject({
    required this.id,
    required this.name,
    this.aspectRatio = '16:9',
    this.fps = 30,
    required this.updatedAt,
  });
}
