import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'scene.dart';

class SceneRepository {
  const SceneRepository();

  Future<List<Scene>> loadScenesFromAssets(
    String assetPath,
  ) async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw);

    if (decoded is! List) {
      throw FormatException('Scenes JSON must be a list');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Scene.fromJson)
        .toList(growable: false);
  }
}
