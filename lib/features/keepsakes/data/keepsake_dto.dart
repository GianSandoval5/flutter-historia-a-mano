import '../domain/keepsake.dart';

class KeepsakeDto {
  const KeepsakeDto(this.value);
  final Keepsake value;
  factory KeepsakeDto.fromJson(Map<String, dynamic> json) {
    final stories = (json['stories'] as List<dynamic>? ?? const []).map((raw) {
      final item = raw as Map<String, dynamic>;
      return KeepsakeStory(
        id: item['id'] as String,
        title: item['title'] as String,
        detail: item['detail'] as String,
        occurredAt: DateTime.parse(item['occurredAt'] as String),
      );
    }).toList();
    final tasks = (json['careTasks'] as List<dynamic>? ?? const []).map((raw) {
      final item = raw as Map<String, dynamic>;
      return CareTask(
        id: item['id'] as String,
        title: item['title'] as String,
        plannedFor: DateTime.parse(item['plannedFor'] as String),
        done: item['done'] as bool? ?? false,
        completionNote: item['completionNote'] as String? ?? '',
      );
    }).toList();
    return KeepsakeDto(
      Keepsake(
        id: json['id'] as String,
        title: json['title'] as String,
        category: KeepsakeCategory.values.byName(json['category'] as String),
        origin: json['origin'] as String,
        significance: json['significance'] as String,
        registeredAt: DateTime.parse(json['registeredAt'] as String),
        approximateDate: json['approximateDate'] == null
            ? null
            : DateTime.parse(json['approximateDate'] as String),
        stories: stories,
        careTasks: tasks,
      ).validated(),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': value.id,
    'title': value.title,
    'category': value.category.name,
    'origin': value.origin,
    'significance': value.significance,
    'registeredAt': value.registeredAt.toUtc().toIso8601String(),
    'approximateDate': value.approximateDate
        ?.toIso8601String()
        .split('T')
        .first,
    'stories': value.stories
        .map(
          (story) => {
            'id': story.id,
            'title': story.title,
            'detail': story.detail,
            'occurredAt': story.occurredAt.toIso8601String().split('T').first,
          },
        )
        .toList(),
    'careTasks': value.careTasks
        .map(
          (task) => {
            'id': task.id,
            'title': task.title,
            'plannedFor': task.plannedFor.toIso8601String().split('T').first,
            'done': task.done,
            'completionNote': task.completionNote,
          },
        )
        .toList(),
  };
}
