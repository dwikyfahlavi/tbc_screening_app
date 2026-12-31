import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:tbc_screening_app/data/models/screening_model.dart';
import 'package:uuid/uuid.dart';

/// Local Hive persistence for incomplete screening drafts and offline sync queue.
abstract class ScreeningLocalDataSource {
  Future<void> saveDraft(Map<String, dynamic> draft);
  Future<Map<String, dynamic>?> loadDraft();
  Future<void> clearDraft();
  Future<void> enqueueScreening(ScreeningModel screening);
  Future<List<({String key, ScreeningModel screening})>> getPendingQueue();
  Future<void> removeQueuedItem(String key);
  Future<int> getPendingCount();
}

class ScreeningLocalDataSourceImpl implements ScreeningLocalDataSource {
  static const String _draftBoxName = 'screening_draft';
  static const String _queueBoxName = 'screening_sync_queue';
  static const String _draftKey = 'current_draft';

  final Uuid _uuid;

  ScreeningLocalDataSourceImpl({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  Future<Box<String>> _openDraftBox() => Hive.openBox<String>(_draftBoxName);
  Future<Box<String>> _openQueueBox() => Hive.openBox<String>(_queueBoxName);

  @override
  Future<void> saveDraft(Map<String, dynamic> draft) async {
    final box = await _openDraftBox();
    await box.put(_draftKey, jsonEncode(draft));
  }

  @override
  Future<Map<String, dynamic>?> loadDraft() async {
    final box = await _openDraftBox();
    final raw = box.get(_draftKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return null;
  }

  @override
  Future<void> clearDraft() async {
    final box = await _openDraftBox();
    await box.delete(_draftKey);
  }

  @override
  Future<void> enqueueScreening(ScreeningModel screening) async {
    final box = await _openQueueBox();
    final key = '${DateTime.now().millisecondsSinceEpoch}_${_uuid.v4()}';
    await box.put(key, jsonEncode(screening.toJson()));
  }

  @override
  Future<List<({String key, ScreeningModel screening})>>
      getPendingQueue() async {
    final box = await _openQueueBox();
    final result = <({String key, ScreeningModel screening})>[];
    for (final dynamic rawKey in box.keys) {
      final key = rawKey.toString();
      final rawJson = box.get(rawKey);
      if (rawJson == null || rawJson.isEmpty) continue;
      try {
        final map = Map<String, dynamic>.from(jsonDecode(rawJson) as Map);
        final model = ScreeningModel.fromJson(map, key);
        result.add((key: key, screening: model));
      } catch (_) {
        // Skip malformed entry safely.
      }
    }
    return result;
  }

  @override
  Future<void> removeQueuedItem(String key) async {
    final box = await _openQueueBox();
    await box.delete(key);
  }

  @override
  Future<int> getPendingCount() async {
    final box = await _openQueueBox();
    return box.length;
  }
}
