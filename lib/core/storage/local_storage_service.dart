import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalStorageService {
  late final Directory rootDir;
  late final Directory projectsDir;
  late final Directory exportsDir;
  late final Directory modelsDir;

  Future<void> init() async {
    final baseDir = await getApplicationDocumentsDirectory();
    rootDir = Directory(p.join(baseDir.path, 'CutCap'));
    projectsDir = Directory(p.join(rootDir.path, 'projects'));
    exportsDir = Directory(p.join(rootDir.path, 'exports'));
    modelsDir = Directory(p.join(rootDir.path, 'ai_models'));

    for (final dir in [rootDir, projectsDir, exportsDir, modelsDir]) {
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
    }
  }

  Future<Directory> createProjectWorkspace(String projectId) async {
    final dir = Directory(p.join(projectsDir.path, projectId));
    await Directory(p.join(dir.path, 'media')).create(recursive: true);
    await Directory(p.join(dir.path, 'cache')).create(recursive: true);
    return dir;
  }

  Future<bool> isModelInstalled(String fileName) async {
    return File(p.join(modelsDir.path, fileName)).exists();
  }
}
