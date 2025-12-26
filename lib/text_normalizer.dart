class TextNormalizer {
  static final RegExp _punct = RegExp(r"[\?\!\.,\"'\(\)\[\]\{\}:;]");

  static String normalize(String input) {
    final lowered = input.toLowerCase();
    final noPunct = lowered.replaceAll(_punct, '');
    final collapsedSpaces = noPunct.replaceAll(RegExp(r'\s+'), ' ');
    return collapsedSpaces.trim();
  }

  static List<String> normalizeLines(String multiline) {
    final lines = multiline.split(RegExp(r'\r?\n'));
    final out = <String>[];
    for (final raw in lines) {
      final n = normalize(raw);
      if (n.isEmpty) continue;
      out.add(n);
    }
    return out.toSet().toList(growable: false);
  }
}
