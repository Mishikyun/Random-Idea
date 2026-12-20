import 'dart:collection';

import '../domain/alarm_models.dart';

/// FIFO queue ensuring overlapping same-minute alarms ring sequentially.
class AlarmPlaybackQueue {
  final ListQueue<ScheduledAlarmRequest> _queue =
      ListQueue<ScheduledAlarmRequest>();
  ScheduledAlarmRequest? _current;

  ScheduledAlarmRequest? get current => _current;
  int get pendingCount => _queue.length;
  bool get isIdle => _current == null && _queue.isEmpty;

  /// Enqueues an incoming alarm trigger; deduplicates by dailyId.
  /// Returns true if this request became the active ringing alarm immediately.
  bool enqueue(ScheduledAlarmRequest request) {
    if (_current?.dailyId == request.dailyId ||
        _queue.any((item) => item.dailyId == request.dailyId)) {
      return false;
    }

    if (_current == null) {
      _current = request;
      return true;
    }

    _queue.addLast(request);
    return false;
  }

  /// Marks the active alarm finished and promotes the next queued alarm, if any.
  ScheduledAlarmRequest? completeCurrent() {
    if (_queue.isEmpty) {
      _current = null;
      return null;
    }
    _current = _queue.removeFirst();
    return _current;
  }

  void clearGroup(String groupId) {
    _queue.removeWhere((item) => item.groupId == groupId);
    if (_current?.groupId == groupId) {
      _current = _queue.isEmpty ? null : _queue.removeFirst();
    }
  }
}
