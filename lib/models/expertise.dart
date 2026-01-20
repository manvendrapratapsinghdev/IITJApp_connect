class Expertise {
  final int id;
  final String name;
  final String description;
  final String createdAt;
  final String updatedAt;

  Expertise({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Expertise.fromJson(Map<String, dynamic> json) {
    return Expertise(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  String toString() {
    return 'Expertise(id: $id, name: $name, description: $description)';
  }
}

/// Response wrapper for expertise API
class ExpertiseResponse {
  final bool success;
  final String message;
  final List<Expertise> data;

  ExpertiseResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ExpertiseResponse.fromJson(Map<String, dynamic> json) {
    return ExpertiseResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((item) => Expertise.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((expertise) => expertise.toJson()).toList(),
    };
  }
}
