class SentenceItem {
  final String textEn;
  final List<String> acceptedEn;
  final List<String> acceptedTr;
  final String level; // basic | intermediate | hard
  final String category; // general | professional
  final String? profession; // doctor | lawyer | engineer | psychologist | developer
  final int listenLimit;

  const SentenceItem({
    required this.textEn,
    required this.acceptedEn,
    required this.acceptedTr,
    required this.level,
    required this.category,
    required this.profession,
    required this.listenLimit,
  });

  factory SentenceItem.fromJson(Map<String, dynamic> json) {
    List<String> readStringList(String key) {
      final value = json[key];
      if (value is! List) return const <String>[];
      return value.whereType<String>().toList(growable: false);
    }

    final textEn = json['text_en'];
    final level = json['level'];
    final category = json['category'];
    final listenLimit = json['listen_limit'];
    final profession = json['profession'];

    if (textEn is! String || level is! String || category is! String) {
      throw FormatException('Invalid Sentence JSON');
    }

    if (listenLimit is! int) {
      throw FormatException('Invalid listen_limit');
    }

    return SentenceItem(
      textEn: textEn,
      acceptedEn: readStringList('accepted_en'),
      acceptedTr: readStringList('accepted_tr'),
      level: level,
      category: category,
      profession: profession is String ? profession : null,
      listenLimit: listenLimit,
    );
  }
}
