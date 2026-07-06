class StudyModel {
  final int? studyId;
  final int userId;
  final String title;
  final String summary;
  final String? image;
  final String importantPoints;
  final String description;
  final String notes;
  final String? createdAt;
  final String? updatedAt; // Tambahkan field ini
  final String? fullname;
  final String? username;

  StudyModel({
    this.studyId,
    required this.userId,
    required this.title,
    required this.summary,
    this.image,
    required this.importantPoints,
    required this.description,
    required this.notes,
    this.createdAt,
    this.updatedAt, // Tambahkan parameter ini
    this.fullname,
    this.username,
  });

  Map<String, dynamic> toJson() => {
    if (studyId != null) 'study_id': studyId.toString(),
    'user_id': userId.toString(),
    'title': title,
    'summary': summary,
    if (image != null) 'image': image,
    'important_points': importantPoints,
    'description': description,
    'notes': notes,
    if (createdAt != null) 'created_at': createdAt,
    if (updatedAt != null) 'updated_at': updatedAt, // Tambahkan ini
  };

  factory StudyModel.fromJson(Map<String, dynamic> json) {
    try {
      print("Parsing JSON: $json"); // Debug
      
      return StudyModel(
        studyId: _parseIntSafely(json['study_id']),
        userId: _parseIntSafely(json['user_id']) ?? 0,
        title: _parseStringSafely(json['title']),
        summary: _parseStringSafely(json['summary']),
        image: _parseStringSafely(json['image']),
        importantPoints: _parseStringSafely(json['important_points']),
        description: _parseStringSafely(json['description']),
        notes: _parseStringSafely(json['notes']),
        createdAt: _parseStringSafely(json['created_at']),
        updatedAt: _parseStringSafely(json['updated_at']), // Tambahkan ini
        fullname: json['fullname'],
        username: json['username'],
      );
    } catch (e) {
      print("Error parsing StudyModel: $e");
      print("JSON data: $json");
      rethrow;
    }
  }

  // Helper methods untuk parsing yang aman
  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      try {
        return int.parse(value);
      } catch (e) {
        print("Failed to parse int from string: $value");
        return null;
      }
    }
    return null;
  }

  static String _parseStringSafely(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  // Method untuk validasi panjang sesuai database constraint
  bool validateForDatabase() {
    if (title.length > 200) {
      print("Title too long: ${title.length} characters (max 200)");
      return false;
    }
    if (summary.length > 500) {
      print("Summary too long: ${summary.length} characters (max 500)");
      return false;
    }
    return true;
  }

  // Method untuk memotong text sesuai database constraint
  StudyModel trimForDatabase() {
    return StudyModel(
      studyId: studyId,
      userId: userId,
      title: title.length > 200 ? title.substring(0, 200) : title,
      summary: summary.length > 500 ? summary.substring(0, 500) : summary,
      image: image,
      importantPoints: importantPoints,
      description: description,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}