import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import '../../../main.dart';
import '../../../shared/models/project_models.dart';
import '../services/ffmpeg_engine.dart';
import '../state/editor_controller.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final CutCapProject project;
  const EditorScreen({super.key, required this.project});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _ffmpeg = FFmpegEngine();

  Future<void> _importMedia() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.media);
    if (result == null || result.files.single.path == null) return;
    final filePath = result.files.single.path!;
    final name = p.basename(filePath);
    await ref
        .read(editorControllerProvider(widget.project.id).notifier)
        .addClip(TrackType.video, filePath, name, 5000);
  }

  Future<void> _exportVideo() async {
    final state = ref.read(editorControllerProvider(widget.project.id));
    if (state.clips.isEmpty) return;
    final storage = ref.read(localStorageProvider);
    final outPath = p.join(storage.exportsDir.path, '${widget.project.name}_4k.mp4');
    final args = _ffmpeg.buildExportCommand(
      inputPath: state.clips.first.mediaPath,
      outputPath: outPath,
      resolution: ExportResolution.uhd4k,
    );
    final res = await _ffmpeg.runFFmpeg(args);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.exitCode == 0 ? 'Exported: $outPath' : 'FFmpeg error: ${res.stderr}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editor = ref.watch(editorControllerProvider(widget.project.id));
    final ctrl = ref.read(editorControllerProvider(widget.project.id).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.name),
        actions: [
          IconButton(onPressed: ctrl.undo, icon: const Icon(Icons.undo), tooltip: 'Undo'),
          IconButton(onPressed: _importMedia, icon: const Icon(Icons.add_to_photos), tooltip: 'Import'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: ElevatedButton.icon(
              onPressed: _exportVideo,
              icon: const Icon(Icons.download, size: 16),
              label: const Text('Export 4K'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5E0),
                foregroundColor: Colors.black,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.black,
              alignment: Alignment.center,
              child: Text(
                editor.clips.isEmpty
                    ? 'ចុចប៊ូតុង + ខាងលើដើម្បីបញ្ចូលវីដេអូ'
                    : 'Preview Ready: ${editor.clips.length} Clip(s) | Playhead: ${editor.playheadMs}ms',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
          Container(
            height: 44,
            color: const Color(0xFF15171C),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: ctrl.splitSelectedAtPlayhead,
                  icon: const Icon(Icons.content_cut, size: 16),
                  label: const Text('Split'),
                ),
                const Spacer(),
                Text('Clips: ${editor.clips.length}'),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              color: const Color(0xFF101216),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                itemCount: editor.clips.length,
                itemBuilder: (ctx, i) {
                  final clip = editor.clips[i];
                  final selected = clip.id == editor.selectedClipId;
                  return GestureDetector(
                    onTap: () => ctrl.selectClip(clip.id),
                    child: Container(
                      width: 160,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected ? const Color(0xFF00E5E0) : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(clip.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Text('${(clip.durationMs / 1000).toStringAsFixed(1)}s',
                              style: const TextStyle(fontSize: 12, color: Colors.white70)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
