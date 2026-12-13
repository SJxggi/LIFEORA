class SavedTemplatePlan {
  const SavedTemplatePlan({
    required this.id,
    required this.templateName,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String templateName;
  final String title;
  final String content;
  final String createdAt;
  final String updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateName': templateName,
        'title': title,
        'content': content,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory SavedTemplatePlan.fromJson(Map<String, dynamic> json) {
    return SavedTemplatePlan(
      id: json['id'] as String,
      templateName: json['templateName'] as String? ?? 'Template',
      title: json['title'] as String? ?? 'Untitled plan',
      content: json['content'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
    );
  }
}
