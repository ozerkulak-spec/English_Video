import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'sentence_item.dart';

class ContentRepository {
  const ContentRepository();

  Future<List<SentenceItem>> loadFromAssets(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw);

    if (decoded is! List) {
      throw FormatException('Sentences JSON must be a list');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(SentenceItem.fromJson)
        .toList(growable: false);
  }
}
