import 'dart:convert';

import 'package:hive/hive.dart';

import 'content_repository.dart';
import 'sentence_item.dart';
import 'user_sentence_item.dart';

class ContentEntry {
  final SentenceItem item;
  final bool isUser;
  final String? userId;

  const ContentEntry({
    required this.item,
    required this.isUser,
    required this.userId,
  });
}

class ContentStore {
  static const String defaultAssetPath = 'assets/sentences/sentences.json';
  static const String _boxName = 'user_sentences';

  final ContentRepository _repo;
  Box<UserSentenceItem>? _box;
  List<SentenceItem>? _defaultCache;

  ContentStore({ContentRepository? repo}) : _repo = repo ?? const ContentRepository();

  Future<void> init() async {
    if (!Hive.isAdapterRegistered(UserSentenceItemAdapter().typeId)) {
      Hive.registerAdapter(UserSentenceItemAdapter());
    }
    _box ??= await Hive.openBox<UserSentenceItem>(_boxName);
  }

  Future<List<SentenceItem>> _loadDefault() async {
    final cached = _defaultCache;
    if (cached != null) return cached;
    final items = await _repo.loadFromAssets(defaultAssetPath);
    _defaultCache = items;
    return items;
  }

  List<UserSentenceItem> _userItemsSync() {
    final box = _box;
    if (box == null) return const <UserSentenceItem>[];
    return box.values.toList(growable: false);
  }

  Future<List<SentenceItem>> getMergedItems({
    required String category,
    required String? level,
    required String? profession,
  }) async {
    final all = await getMergedEntries(
      category: category,
      level: level,
      profession: profession,
    );
    return all.map((e) => e.item).toList(growable: false);
  }

  Future<List<ContentEntry>> getMergedEntries({
    required String category,
    required String? level,
    required String? profession,
  }) async {
    final defaults = await _loadDefault();
    final user = _userItemsSync();

    bool matches(SentenceItem s) {
      if (s.category != category) return false;
      if (level != null && s.level != level) return false;
      if (profession != null && s.profession != profession) return false;
      return true;
    }

    SentenceItem fromUser(UserSentenceItem u) {
      return SentenceItem(
        textEn: u.textEn,
        acceptedEn: u.acceptedEn,
        acceptedTr: u.acceptedTr,
        level: u.level,
        category: u.category,
        profession: u.profession,
        listenLimit: u.listenLimit,
      );
    }

    final out = <ContentEntry>[];

    for (final d in defaults) {
      if (!matches(d)) continue;
      out.add(ContentEntry(item: d, isUser: false, userId: null));
    }

    for (final u in user) {
      final s = fromUser(u);
      if (!matches(s)) continue;
      out.add(ContentEntry(item: s, isUser: true, userId: u.id));
    }

    return out;
  }

  Future<void> upsertUserItem(UserSentenceItem item) async {
    final box = _box;
    if (box == null) throw StateError('ContentStore not initialized');
    await box.put(item.id, item);
  }

  Future<void> deleteUserItem(String id) async {
    final box = _box;
    if (box == null) throw StateError('ContentStore not initialized');
    await box.delete(id);
  }

  Future<UserSentenceItem?> getUserItemById(String id) async {
    final box = _box;
    if (box == null) throw StateError('ContentStore not initialized');
    return box.get(id);
  }

  Future<String> exportUserContentJson() async {
    final user = _userItemsSync();
    final list = user.map((u) => u.toJson()).toList(growable: false);
    return jsonEncode(list);
  }

  Future<void> importUserContentJson(String json, {required bool replace}) async {
    final decoded = jsonDecode(json);
    if (decoded is! List) throw const FormatException('Import JSON must be a list');

    final items = decoded.whereType<Map<String, dynamic>>().map(UserSentenceItem.fromJson).toList(growable: false);

    final box = _box;
    if (box == null) throw StateError('ContentStore not initialized');

    if (replace) {
      await box.clear();
    }

    for (final it in items) {
      await box.put(it.id, it);
    }
  }
}
