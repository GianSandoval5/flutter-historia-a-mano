enum KeepsakeCategory { photo, letter, book, textile, object, other }

String categoryText(KeepsakeCategory value) => switch (value) {
  KeepsakeCategory.photo => 'Fotografía',
  KeepsakeCategory.letter => 'Carta',
  KeepsakeCategory.book => 'Libro',
  KeepsakeCategory.textile => 'Textil',
  KeepsakeCategory.object => 'Objeto',
  KeepsakeCategory.other => 'Otro',
};

class KeepsakeStory {
  const KeepsakeStory({
    required this.id,
    required this.title,
    required this.detail,
    required this.occurredAt,
  });
  final String id;
  final String title;
  final String detail;
  final DateTime occurredAt;
  KeepsakeStory validated() {
    if (id.trim().isEmpty ||
        title.trim().isEmpty ||
        detail.trim().isEmpty ||
        title.length > 80 ||
        detail.length > 400) {
      throw const FormatException('Recuerdo inválido');
    }
    return this;
  }
}

class CareTask {
  const CareTask({
    required this.id,
    required this.title,
    required this.plannedFor,
    this.done = false,
    this.completionNote = '',
  });
  final String id;
  final String title;
  final DateTime plannedFor;
  final bool done;
  final String completionNote;
  CareTask validated() {
    if (id.trim().isEmpty ||
        title.trim().isEmpty ||
        title.length > 100 ||
        completionNote.length > 240) {
      throw const FormatException('Cuidado inválido');
    }
    return this;
  }

  CareTask complete(String note) {
    if (done) {
      throw StateError('El cuidado ya está completado');
    }
    return CareTask(
      id: id,
      title: title,
      plannedFor: plannedFor,
      done: true,
      completionNote: note.trim(),
    ).validated();
  }
}

class Keepsake {
  const Keepsake({
    required this.id,
    required this.title,
    required this.category,
    required this.origin,
    required this.significance,
    required this.registeredAt,
    this.approximateDate,
    this.stories = const [],
    this.careTasks = const [],
  });
  final String id;
  final String title;
  final KeepsakeCategory category;
  final String origin;
  final String significance;
  final DateTime registeredAt;
  final DateTime? approximateDate;
  final List<KeepsakeStory> stories;
  final List<CareTask> careTasks;
  Keepsake validated() {
    if (id.trim().isEmpty ||
        title.trim().isEmpty ||
        origin.trim().isEmpty ||
        significance.trim().isEmpty ||
        title.length > 80 ||
        origin.length > 160 ||
        significance.length > 400) {
      throw const FormatException('Objeto inválido');
    }
    for (final story in stories) {
      story.validated();
    }
    for (final task in careTasks) {
      task.validated();
    }
    if (stories.map((value) => value.id).toSet().length != stories.length ||
        careTasks.map((value) => value.id).toSet().length != careTasks.length) {
      throw const FormatException('Elementos duplicados');
    }
    return this;
  }

  Keepsake addStory(KeepsakeStory story) =>
      copyWith(stories: [...stories, story.validated()]).validated();
  Keepsake addCareTask(CareTask task) =>
      copyWith(careTasks: [...careTasks, task.validated()]).validated();
  Keepsake completeCareTask(String id, String note) {
    if (!careTasks.any((value) => value.id == id)) {
      throw StateError('El cuidado ya no existe');
    }
    return copyWith(
      careTasks: careTasks
          .map((value) => value.id == id ? value.complete(note) : value)
          .toList(),
    ).validated();
  }

  Keepsake copyWith({
    String? title,
    KeepsakeCategory? category,
    String? origin,
    String? significance,
    DateTime? registeredAt,
    DateTime? approximateDate,
    bool clearApproximateDate = false,
    List<KeepsakeStory>? stories,
    List<CareTask>? careTasks,
  }) => Keepsake(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    origin: origin ?? this.origin,
    significance: significance ?? this.significance,
    registeredAt: registeredAt ?? this.registeredAt,
    approximateDate: clearApproximateDate
        ? null
        : approximateDate ?? this.approximateDate,
    stories: stories ?? this.stories,
    careTasks: careTasks ?? this.careTasks,
  );
}

abstract interface class KeepsakeRepository {
  Future<List<Keepsake>> getAll();
  Future<Keepsake> save(Keepsake value);
  Future<void> remove(String id);
}
