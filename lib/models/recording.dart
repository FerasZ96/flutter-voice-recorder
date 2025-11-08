import 'dart:convert';

class Recording {
  final String id;
  String name;
  final String path;
  final DateTime createdAt;
  final int durationMillis;

  Recording({
    required this.id,
    required this.name,
    required this.path,
    required this.createdAt,
    required this.durationMillis,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'path': path,
    'createdAt': createdAt.toIso8601String(),
    'durationMillis': durationMillis,
  };

  factory Recording.fromMap(Map<String, dynamic> map) => Recording(
    id: map['id'],
    name: map['name'],
    path: map['path'],
    createdAt: DateTime.parse(map['createdAt']),
    durationMillis: map['durationMillis'],
  );

  String toJson() => jsonEncode(toMap());
  factory Recording.fromJson(String src) => Recording.fromMap(jsonDecode(src));
}
