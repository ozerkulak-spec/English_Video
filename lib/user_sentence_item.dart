import 'package:hive/hive.dart';

class UserSentenceItem {
  final String id;
  final String category; // general | professional
  final String level; // basic | intermediate | hard (for general)
  final String? profession; // doctor | lawyer | engineer | psychologist | developer
  final String textEn; // original
  final List<String> acceptedEn; // normalized
  final List<String> acceptedTr; // normalized
  final int listenLimit;

  const UserSentenceItem({
    required this.id,
    required this.category,
    required this.level,
    required this.profession,
    required this.textEn,
    required this.acceptedEn,
    required this.acceptedTr,
    required this.listenLimit,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'level': level,
      'profession': profession,
      'text_en': textEn,
      'accepted_en': acceptedEn,
      'accepted_tr': acceptedTr,
      'listen_limit': listenLimit,
    };
  }

  factory UserSentenceItem.fromJson(Map<String, dynamic> json) {
    List<String> readStringList(String key) {
      final value = json[key];
      if (value is! List) return const <String>[];
      return value.whereType<String>().toList(growable: false);
    }

    final id = json['id'];
    final category = json['category'];
    final level = json['level'];
    final profession = json['profession'];
    final textEn = json['text_en'];
    final listenLimit = json['listen_limit'];

    if (id is! String || category is! String || level is! String || textEn is! String) {
      throw const FormatException('Invalid user content');
    }

    return UserSentenceItem(
      id: id,
      category: category,
      level: level,
      profession: profession is String ? profession : null,
      textEn: textEn,
      acceptedEn: readStringList('accepted_en'),
      acceptedTr: readStringList('accepted_tr'),
      listenLimit: listenLimit is int ? listenLimit : 3,
    );
  }
}

class UserSentenceItemAdapter extends TypeAdapter<UserSentenceItem> {
  @override
  final int typeId = 17;

  @override
  UserSentenceItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }

    return UserSentenceItem(
      id: (fields[0] as String?) ?? '',
      category: (fields[1] as String?) ?? 'general',
      level: (fields[2] as String?) ?? 'basic',
      profession: fields[3] as String?,
      textEn: (fields[4] as String?) ?? '',
      acceptedEn: (fields[5] as List?)?.whereType<String>().toList(growable: false) ?? const <String>[],
      acceptedTr: (fields[6] as List?)?.whereType<String>().toList(growable: false) ?? const <String>[],
      listenLimit: (fields[7] as int?) ?? 3,
    );
  }

  @override
  void write(BinaryWriter writer, UserSentenceItem obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.category)
      ..writeByte(2)
      ..write(obj.level)
      ..writeByte(3)
      ..write(obj.profession)
      ..writeByte(4)
      ..write(obj.textEn)
      ..writeByte(5)
      ..write(obj.acceptedEn)
      ..writeByte(6)
      ..write(obj.acceptedTr)
      ..writeByte(7)
      ..write(obj.listenLimit);
  }
}
