import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persistence abstraction for local offline-first app session state.
abstract interface class LocalSessionStore {
  Future<Map<String, dynamic>?> read();
  Future<void> write(Map<String, dynamic> data);
  Future<void> clear();
}

/// Serialized atomic JSON file persistence in app documents directory.
class FileLocalSessionStore implements LocalSessionStore {
  FileLocalSessionStore({
    this.fileName = 'shared_dailies_session.json',
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationDocumentsDirectory;

  final String fileName;
  final Future<Directory> Function() _directoryProvider;
  Future<void> _pendingWrite = Future<void>.value();

  Future<File?> _targetFile() async {
    try {
      final dir = await _directoryProvider();
      return File(p.join(dir.path, fileName));
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> read() async {
    await _pendingWrite;
    try {
      final file = await _targetFile();
      if (file == null || !await file.exists()) return null;
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(Map<String, dynamic> data) {
    final snapshot = Map<String, dynamic>.from(data);
    _pendingWrite = _pendingWrite
        .then((_) => _writeInternal(snapshot))
        .catchError((_) {});
    return _pendingWrite;
  }

  Future<void> _writeInternal(Map<String, dynamic> data) async {
    try {
      final file = await _targetFile();
      if (file == null) return;
      final temp = File('${file.path}.tmp');
      await temp.writeAsString(jsonEncode(data), flush: true);
      if (await file.exists()) {
        await file.delete();
      }
      await temp.rename(file.path);
    } catch (_) {
      // Best-effort persistence: never crash UI interactions.
    }
  }

  @override
  Future<void> clear() {
    _pendingWrite = _pendingWrite.then((_) => _clearInternal()).catchError((_) {});
    return _pendingWrite;
  }

  Future<void> _clearInternal() async {
    try {
      final file = await _targetFile();
      if (file != null && await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup errors.
    }
  }
}

/// Deterministic in-memory session store for unit and widget tests.
class MemoryLocalSessionStore implements LocalSessionStore {
  Map<String, dynamic>? _snapshot;

  @override
  Future<Map<String, dynamic>?> read() async =>
      _snapshot == null ? null : Map<String, dynamic>.from(_snapshot!);

  @override
  Future<void> write(Map<String, dynamic> data) async {
    _snapshot = Map<String, dynamic>.from(data);
  }

  @override
  Future<void> clear() async {
    _snapshot = null;
  }
}
