import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../shared/models/project_models.dart';

class ProjectDatabase {
  Database? _db;

  Future<void> init(String rootPath) async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = p.join(rootPath, 'cutcap_studio.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            aspect_ratio TEXT NOT NULL DEFAULT '16:9',
            fps INTEGER NOT NULL DEFAULT 30,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE timeline_clips (
            id TEXT PRIMARY KEY,
            project_id TEXT NOT NULL,
            track_type TEXT NOT NULL,
            media_path TEXT NOT NULL,
            start_ms INTEGER NOT NULL,
            duration_ms INTEGER NOT NULL,
            trim_start_ms INTEGER NOT NULL DEFAULT 0,
            speed REAL NOT NULL DEFAULT 1.0,
            volume REAL NOT NULL DEFAULT 1.0,
            properties_json TEXT,
            FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE subtitles (
            id TEXT PRIMARY KEY,
            project_id TEXT NOT NULL,
            start_ms INTEGER NOT NULL,
            end_ms INTEGER NOT NULL,
            lang_code TEXT NOT NULL,
            text_content TEXT NOT NULL,
            FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Database get db => _db!;

  Future<List<CutCapProject>> listProjects() async {
    final rows = await db.query('projects', orderBy: 'updated_at DESC');
    return rows
        .map((r) => CutCapProject(
              id: r['id'] as String,
              name: r['name'] as String,
              aspectRatio: r['aspect_ratio'] as String,
              fps: r['fps'] as int,
              updatedAt: r['updated_at'] as int,
            ))
        .toList();
  }

  Future<void> createProject(CutCapProject project) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('projects', {
      'id': project.id,
      'name': project.name,
      'aspect_ratio': project.aspectRatio,
      'fps': project.fps,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> deleteProject(String id) async {
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> saveClips(String projectId, List<TimelineClip> clips) async {
    await db.transaction((txn) async {
      await txn.delete('timeline_clips', where: 'project_id = ?', whereArgs: [projectId]);
      for (final clip in clips) {
        await txn.insert('timeline_clips', clip.toDbMap());
      }
      await txn.update(
        'projects',
        {'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [projectId],
      );
    });
  }

  Future<List<TimelineClip>> loadClips(String projectId) async {
    final rows = await db.query('timeline_clips', where: 'project_id = ?', whereArgs: [projectId]);
    return rows.map((r) {
      final props = jsonDecode((r['properties_json'] as String?) ?? '{}') as Map<String, dynamic>;
      return TimelineClip(
        id: r['id'] as String,
        projectId: r['project_id'] as String,
        trackType: TrackType.values.byName(r['track_type'] as String),
        mediaPath: r['media_path'] as String,
        displayName: (props['displayName'] as String?) ?? 'Clip',
        startMs: r['start_ms'] as int,
        durationMs: r['duration_ms'] as int,
        trimStartMs: r['trim_start_ms'] as int,
        speed: (r['speed'] as num).toDouble(),
        volume: (r['volume'] as num).toDouble(),
        reversed: (props['reversed'] as bool?) ?? false,
        rotationDeg: (props['rotationDeg'] as int?) ?? 0,
        filters: props['filters'] != null
            ? FilterSettings.fromJson(props['filters'] as Map<String, dynamic>)
            : const FilterSettings(),
      );
    }).toList();
  }
}
