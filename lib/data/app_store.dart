import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum EntrySource { scanned, generated }

class QrEntry {
  QrEntry({
    required this.id,
    required this.content,
    required this.source,
    required this.createdAt,
    this.favorite = false,
  });

  factory QrEntry.fromJson(Map<String, dynamic> json) => QrEntry(
    id: json['id'] as String,
    content: json['content'] as String,
    source: EntrySource.values.byName(json['source'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    favorite: json['favorite'] as bool? ?? false,
  );

  final String id;
  final String content;
  final EntrySource source;
  DateTime createdAt;
  bool favorite;

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'source': source.name,
    'createdAt': createdAt.toIso8601String(),
    'favorite': favorite,
  };
}

/// Histórico e ajustes, persistidos apenas no próprio dispositivo.
class AppStore extends ChangeNotifier {
  AppStore._(this._prefs) {
    _load();
  }

  static Future<AppStore> open() async =>
      AppStore._(await SharedPreferences.getInstance());

  static const maxEntries = 500;
  static const _historyKey = 'history';
  static const _vibrateKey = 'vibrate';
  static const _beepKey = 'beep';
  static const _duplicatesKey = 'saveDuplicates';

  final SharedPreferences _prefs;
  final List<QrEntry> _entries = [];
  int _sequence = 0;

  /// Do mais recente para o mais antigo.
  List<QrEntry> get entries => List.unmodifiable(_entries);
  List<QrEntry> get favorites => _entries.where((e) => e.favorite).toList();

  bool get vibrate => _prefs.getBool(_vibrateKey) ?? true;
  bool get beep => _prefs.getBool(_beepKey) ?? false;
  bool get saveDuplicates => _prefs.getBool(_duplicatesKey) ?? false;

  Future<void> setVibrate(bool value) => _setFlag(_vibrateKey, value);
  Future<void> setBeep(bool value) => _setFlag(_beepKey, value);
  Future<void> setSaveDuplicates(bool value) => _setFlag(_duplicatesKey, value);

  Future<void> _setFlag(String key, bool value) async {
    final saved = _prefs.setBool(key, value);
    notifyListeners();
    await saved;
  }

  QrEntry add(String content, EntrySource source) {
    final now = DateTime.now();
    final index = saveDuplicates
        ? -1
        : _entries.indexWhere(
            (e) => e.content == content && e.source == source,
          );

    final QrEntry entry;
    if (index >= 0) {
      entry = _entries.removeAt(index)..createdAt = now;
    } else {
      entry = QrEntry(
        id: '${now.microsecondsSinceEpoch}-${_sequence++}',
        content: content,
        source: source,
        createdAt: now,
      );
    }
    _entries.insert(0, entry);

    // O limite nunca descarta favoritos.
    while (_entries.length > maxEntries) {
      final oldest = _entries.lastIndexWhere((e) => !e.favorite);
      if (oldest <= 0) break;
      _entries.removeAt(oldest);
    }

    _commit();
    return entry;
  }

  void toggleFavorite(QrEntry entry) {
    entry.favorite = !entry.favorite;
    _commit();
  }

  void remove(QrEntry entry) {
    _entries.remove(entry);
    _commit();
  }

  void restore(QrEntry entry) {
    final index = _entries.indexWhere(
      (e) => e.createdAt.isBefore(entry.createdAt),
    );
    _entries.insert(index < 0 ? _entries.length : index, entry);
    _commit();
  }

  /// Apaga o histórico, preservando os favoritos.
  void clearHistory() {
    _entries.removeWhere((e) => !e.favorite);
    _commit();
  }

  void _commit() {
    notifyListeners();
    _prefs.setString(
      _historyKey,
      jsonEncode([for (final e in _entries) e.toJson()]),
    );
  }

  void _load() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null) return;
    try {
      for (final item in jsonDecode(raw) as List<dynamic>) {
        _entries.add(QrEntry.fromJson(item as Map<String, dynamic>));
      }
    } catch (error) {
      debugPrint('Histórico ilegível, ignorado: $error');
    }
  }
}
