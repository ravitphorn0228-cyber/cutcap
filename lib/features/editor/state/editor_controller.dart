import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/project_database.dart';
import '../../../main.dart';
import '../../../shared/models/project_models.dart';

class EditorState {
  final String projectId;
  final List<TimelineClip> clips;
  final List<SubtitleSegment> subtitles;
  final int playheadMs;
  final String? selectedClipId;
  final List<List<TimelineClip>> undoStack;

  const EditorState({
    required this.projectId,
    this.clips = const [],
    this.subtitles = const [],
    this.playheadMs = 0,
    this.selectedClipId,
    this.undoStack = const [],
  });

  EditorState copyWith({
    List<TimelineClip>? clips,
    List<SubtitleSegment>? subtitles,
    int? playheadMs,
    String? selectedClipId,
    List<List<TimelineClip>>? undoStack,
  }) {
    return EditorState(
      projectId: projectId,
      clips: clips ?? this.clips,
      subtitles: subtitles ?? this.subtitles,
      playheadMs: playheadMs ?? this.playheadMs,
      selectedClipId: selectedClipId ?? this.selectedClipId,
      undoStack: undoStack ?? this.undoStack,
    );
  }
}

class EditorController extends StateNotifier<EditorState> {
  final ProjectDatabase db;
  final _uuid = const Uuid();

  EditorController(this.db, String projectId) : super(EditorState(projectId: projectId)) {
    _load();
  }

  Future<void> _load() async {
    final loaded = await db.loadClips(state.projectId);
    state = state.copyWith(clips: loaded);
  }

  void _pushUndo() {
    final stack = [...state.undoStack, state.clips];
    if (stack.length > 25) stack.removeAt(0);
    state = state.copyWith(undoStack: stack);
  }

  Future<void> addClip(TrackType type, String path, String name, int durationMs) async {
    _pushUndo();
    int endMs = 0;
    for (final c in state.clips.where((e) => e.trackType == type)) {
      if (c.startMs + c.durationMs > endMs) endMs = c.startMs + c.durationMs;
    }
    final clip = TimelineClip(
      id: _uuid.v4(),
      projectId: state.projectId,
      trackType: type,
      mediaPath: path,
      displayName: name,
      startMs: endMs,
      durationMs: durationMs,
    );
    final updated = [...state.clips, clip];
    state = state.copyWith(clips: updated, selectedClipId: clip.id);
    await db.saveClips(state.projectId, updated);
  }

  Future<void> splitSelectedAtPlayhead() async {
    if (state.selectedClipId == null) return;
    final idx = state.clips.indexWhere((c) => c.id == state.selectedClipId);
    if (idx == -1) return;
    final target = state.clips[idx];
    if (state.playheadMs <= target.startMs + 200 ||
        state.playheadMs >= target.startMs + target.durationMs - 200) {
      return;
    }
    _pushUndo();
    final offset = state.playheadMs - target.startMs;
    final left = target.copyWith(durationMs: offset);
    final right = TimelineClip(
      id: _uuid.v4(),
      projectId: target.projectId,
      trackType: target.trackType,
      mediaPath: target.mediaPath,
      displayName: '${target.displayName} (2)',
      startMs: state.playheadMs,
      durationMs: target.durationMs - offset,
      trimStartMs: target.trimStartMs + offset,
      speed: target.speed,
      volume: target.volume,
      filters: target.filters,
    );
    final updated = [...state.clips]..[idx] = left..insert(idx + 1, right);
    state = state.copyWith(clips: updated);
    await db.saveClips(state.projectId, updated);
  }

  Future<void> undo() async {
    if (state.undoStack.isEmpty) return;
    final prev = state.undoStack.last;
    final nextStack = [...state.undoStack]..removeLast();
    state = state.copyWith(clips: prev, undoStack: nextStack);
    await db.saveClips(state.projectId, prev);
  }

  void setPlayhead(int ms) => state = state.copyWith(playheadMs: ms);
  void selectClip(String? id) => state = state.copyWith(selectedClipId: id);
}

final editorControllerProvider =
    StateNotifierProvider.family<EditorController, EditorState, String>((ref, projectId) {
  return EditorController(ref.read(projectDbProvider), projectId);
});
