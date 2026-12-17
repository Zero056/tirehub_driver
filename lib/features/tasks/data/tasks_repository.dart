import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

/// Driver / technician task API (server enforces that only the caller's own assignments are reachable).
class TasksRepository {
  TasksRepository(this._api);
  final ApiClient _api;

  Future<List<Map<String, dynamic>>> myTasks(String scope) async {
    final data = await _api.get<Map<String, dynamic>>('tasks.my_tasks', query: {'scope': scope});
    return List<Map<String, dynamic>>.from(data['items'] as List);
  }

  Future<Map<String, dynamic>> detail(String assignment) => _api.get('tasks.task_detail', query: {'assignment': assignment});

  Future<void> action(String name, String assignment, [Map<String, dynamic> extra = const {}]) =>
      _api.post('tasks.$name', body: {'assignment': assignment, ...extra});

  Future<String> uploadPhoto(String assignment, String base64Image, String kind) async {
    final res = await _api.post<Map<String, dynamic>>('tasks.upload_photo',
        body: {'assignment': assignment, 'image': base64Image, 'kind': kind});
    return res['url'] as String;
  }

  Future<Map<String, dynamic>> trackingConfig() => _api.get('tracking.config');

  Future<Map<String, dynamic>> pushPoints(List<Map<String, dynamic>> points) =>
      _api.post('tracking.push', body: {'points': points});
}

final tasksRepositoryProvider = Provider((ref) => TasksRepository(ref.read(apiClientProvider)));
final tasksProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
    (ref, scope) => ref.read(tasksRepositoryProvider).myTasks(scope));
final taskDetailProvider = FutureProvider.family<Map<String, dynamic>, String>(
    (ref, a) => ref.read(tasksRepositoryProvider).detail(a));
