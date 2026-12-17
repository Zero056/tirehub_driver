import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../tasks/data/tasks_repository.dart';
import 'location_queue.dart';

class TrackingState {
  const TrackingState({this.activeAssignment, this.pending = 0, this.permissionDenied = false});
  final String? activeAssignment;
  final int pending;
  final bool permissionDenied;
  bool get active => activeAssignment != null;
}

/// GPS tracking bound to ONE authorised task.
///
/// * Starts only when a task is accepted/started, stops on completion/cancellation/logout.
/// * Every fix is first written to the offline queue, then uploaded in batches; when the
///   network returns, the backlog is flushed (the server accepts late points only inside the
///   assignment's active window).
/// * Android: runs as a foreground service with a visible notification (background tracking
///   is only used while a task is active). iOS: uses background location updates.
class TrackingController extends Notifier<TrackingState> {
  final _queue = LocationQueue();
  StreamSubscription<Position>? _sub;
  Timer? _flushTimer;
  bool _flushing = false;

  @override
  TrackingState build() {
    ref.onDispose(_stopStreams);
    return const TrackingState();
  }

  Future<void> startFor(String assignment) async {
    if (state.activeAssignment == assignment) return;
    if (!await _ensurePermission()) {
      state = TrackingState(permissionDenied: true, pending: state.pending);
      return;
    }
    _stopStreams();
    final cfg = await ref.read(tasksRepositoryProvider).trackingConfig().catchError((_) => <String, dynamic>{});
    final interval = Duration(seconds: (cfg['interval_seconds'] as num?)?.toInt() ?? 15);
    final distance = (cfg['min_distance_meters'] as num?)?.toInt() ?? 25;

    final LocationSettings settings = kIsWeb
        ? LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: distance)
        : Platform.isAndroid
        ? AndroidSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: distance,
            intervalDuration: interval,
            foregroundNotificationConfig: const ForegroundNotificationConfig(
              notificationTitle: 'TireHub',
              notificationText: 'Sharing location for your active task',
              enableWakeLock: true,
            ),
          )
        : AppleSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: distance,
            allowBackgroundLocationUpdates: true,
            showBackgroundLocationIndicator: true,
            pauseLocationUpdatesAutomatically: false,
          );

    state = TrackingState(activeAssignment: assignment, pending: await _queue.count());
    _sub = Geolocator.getPositionStream(locationSettings: settings).listen((pos) async {
      await _queue.add({
        'client_event_id': const Uuid().v4(),
        'assignment': assignment,
        'latitude': pos.latitude,
        'longitude': pos.longitude,
        'accuracy': pos.accuracy,
        'speed': pos.speed,
        'heading': pos.heading,
        'recorded_at': pos.timestamp.toUtc().toIso8601String(),
      });
      await flush();
    }, onError: (e) => debugPrint('location error: $e'));
    _flushTimer = Timer.periodic(interval * 2, (_) => flush());
  }

  /// Stop recording; keep flushing the backlog until it is empty.
  Future<void> stop() async {
    _sub?.cancel();
    _sub = null;
    await flush();
    state = TrackingState(pending: await _queue.count());
    if (state.pending == 0) {
      _flushTimer?.cancel();
      _flushTimer = null;
    }
  }

  Future<void> flush() async {
    if (_flushing) return;
    _flushing = true;
    try {
      while (true) {
        final batch = await _queue.batch();
        if (batch.isEmpty) break;
        // recorded_at is ISO-8601 UTC; the server converts it to the site timezone.
        final res = await ref.read(tasksRepositoryProvider).pushPoints(batch);
        final done = (res['results'] as List).map((r) => r['client_event_id']).whereType<String>();
        await _queue.remove(done);
        if (res['tracking_active'] == false && _sub != null) {
          // Server says the task is no longer active (e.g. cancelled by operations).
          await stop();
        }
        if (batch.length < 200) break;
      }
    } catch (e) {
      debugPrint('flush deferred: $e'); // offline – retried by the timer
    } finally {
      _flushing = false;
      final pending = await _queue.count();
      state = TrackingState(activeAssignment: state.activeAssignment, pending: pending);
    }
  }

  Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    return perm == LocationPermission.always || perm == LocationPermission.whileInUse;
  }

  void _stopStreams() {
    _sub?.cancel();
    _flushTimer?.cancel();
    _sub = null;
    _flushTimer = null;
  }
}

final trackingProvider = NotifierProvider<TrackingController, TrackingState>(TrackingController.new);
