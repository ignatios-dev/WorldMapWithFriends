enum FieldType {
  text,
  rating,
  boolean,
  number;

  static FieldType fromString(String value) {
    return FieldType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FieldType.text,
    );
  }

  String get displayName {
    switch (this) {
      case FieldType.text:
        return 'Text';
      case FieldType.rating:
        return 'Rating (1-5)';
      case FieldType.boolean:
        return 'Yes/No';
      case FieldType.number:
        return 'Number';
    }
  }
}

class CustomFieldDefinition {
  final String name;
  final FieldType type;

  const CustomFieldDefinition({
    required this.name,
    required this.type,
  });

  factory CustomFieldDefinition.fromMap(Map<String, dynamic> map) {
    return CustomFieldDefinition(
      name: map['name'] as String? ?? '',
      type: FieldType.fromString(map['type'] as String? ?? 'text'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
    };
  }
}
