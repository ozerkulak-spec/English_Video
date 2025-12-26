class Scene {
  final String id;
  final String videoAsset;
  final String englishSpoken;
  final List<String> englishAnswers;
  final List<String> englishVariants;
  final List<String> turkishAnswers;

  const Scene({
    required this.id,
    required this.videoAsset,
    required this.englishSpoken,
    required this.englishAnswers,
    required this.englishVariants,
    required this.turkishAnswers,
  });

  factory Scene.fromJson(Map<String, dynamic> json) {
    List<String> readStringList(String key) {
      final value = json[key];
      if (value is! List) return const <String>[];
      return value.whereType<String>().toList(growable: false);
    }

    final id = json['id'];
    final videoAsset = json['videoAsset'];
    final englishSpoken = json['englishSpoken'];

    if (id is! String || videoAsset is! String || englishSpoken is! String) {
      throw FormatException('Invalid Scene JSON');
    }

    return Scene(
      id: id,
      videoAsset: videoAsset,
      englishSpoken: englishSpoken,
      englishAnswers: readStringList('englishAnswers'),
      englishVariants: readStringList('englishVariants'),
      turkishAnswers: readStringList('turkishAnswers'),
    );
  }
}
