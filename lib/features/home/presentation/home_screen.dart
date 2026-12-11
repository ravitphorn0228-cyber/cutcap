import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/ai/ai_model_manifest.dart';
import '../../../main.dart';
import '../../../shared/models/project_models.dart';
import '../../editor/presentation/editor_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<CutCapProject> _projects = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final list = await ref.read(projectDbProvider).listProjects();
    if (mounted) setState(() => _projects = list);
  }

  Future<void> _createNewProject() async {
    final id = const Uuid().v4();
    final project = CutCapProject(
      id: id,
      name: 'CutCap Project ${_projects.length + 1}',
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await ref.read(localStorageProvider).createProjectWorkspace(id);
    await ref.read(projectDbProvider).createProject(project);
    await _refresh();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditorScreen(project: project)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.content_cut_rounded, color: Color(0xFF00E5E0)),
            SizedBox(width: 10),
            Text('CutCap Studio (Offline)', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text('AI Models: ${AiModelManifest.totalRequiredMb} MB'),
              backgroundColor: const Color(0xFF1E2028),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton.icon(
              onPressed: _createNewProject,
              icon: const Icon(Icons.add),
              label: const Text('បង្កើតគម្រោងថ្មី (New Project)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5E0),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
            const SizedBox(height: 20),
            const Text('គម្រោងក្នុងឧបករណ៍ (Local Projects)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Expanded(
              child: _projects.isEmpty
                  ? const Center(child: Text('មិនទាន់មានគម្រោងទេ — ចុចបង្កើតគម្រោងថ្មីខាងលើ'))
                  : ListView.builder(
                      itemCount: _projects.length,
                      itemBuilder: (ctx, i) {
                        final p = _projects[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.movie_creation_outlined, color: Color(0xFF00E5E0)),
                            title: Text(p.name),
                            subtitle: Text('${p.aspectRatio} • ${p.fps} FPS'),
                            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => EditorScreen(project: p)),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
