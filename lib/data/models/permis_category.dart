class PermisCategory {
  final String id;
  final String name;
  final String code; // B, A, C, D, etc.
  final String description;
  final String icon;
  final bool isAvailable;

  PermisCategory({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.icon,
    this.isAvailable = true,
  });

  factory PermisCategory.fromJson(Map<String, dynamic> json) {
    return PermisCategory(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      description: json['description'],
      icon: json['icon'],
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'description': description,
      'icon': icon,
      'isAvailable': isAvailable,
    };
  }
}