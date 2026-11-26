import 'package:material_ui/material_ui.dart';

class TodoCategory {
  final String id;
  final String name;
  final int iconCodePoint;
  final int colorValue;

  const TodoCategory({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    required this.colorValue,
  });

  // ignore: non_const_argument_for_const_parameter
  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');

  Color get color => Color(colorValue);

  TodoCategory copyWith({
    String? id,
    String? name,
    int? iconCodePoint,
    int? colorValue,
  }) {
    return TodoCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconCodePoint': iconCodePoint,
      'colorValue': colorValue,
    };
  }

  factory TodoCategory.fromJson(Map<String, dynamic> json) {
    return TodoCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      iconCodePoint: json['iconCodePoint'] as int,
      colorValue: json['colorValue'] as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoCategory &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          iconCodePoint == other.iconCodePoint &&
          colorValue == other.colorValue;

  @override
  int get hashCode => Object.hash(id, name, iconCodePoint, colorValue);

  @override
  String toString() => 'TodoCategory(id: $id, name: $name)';
}
