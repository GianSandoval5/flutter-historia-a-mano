import 'package:flutter/foundation.dart';

import '../domain/keepsake.dart';

class KeepsakeStore extends ChangeNotifier {
  KeepsakeStore(this._repository);
  final KeepsakeRepository _repository;
  List<Keepsake> items = const [];
  bool busy = false;
  String? error;
  Keepsake? byId(String id) {
    for (final value in items) {
      if (value.id == id) {
        return value;
      }
    }
    return null;
  }

  List<Keepsake> sorted() =>
      [...items]..sort((a, b) => b.registeredAt.compareTo(a.registeredAt));
  int storyCount() => items.fold(0, (sum, value) => sum + value.stories.length);
  int completedCareCount() => items
      .expand((value) => value.careTasks)
      .where((value) => value.done)
      .length;
  Future<void> refresh() => _run(() async {
    items = await _repository.getAll();
  });
  Future<bool> save(Keepsake value) async {
    var ok = false;
    await _run(() async {
      final saved = await _repository.save(value);
      final next = [...items];
      final index = next.indexWhere((item) => item.id == saved.id);
      if (index < 0) {
        next.add(saved);
      } else {
        next[index] = saved;
      }
      items = next;
      ok = true;
    });
    return ok;
  }

  Future<bool> remove(String id) async {
    var ok = false;
    await _run(() async {
      await _repository.remove(id);
      items = items.where((value) => value.id != id).toList();
      ok = true;
    });
    return ok;
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (busy) {
      return;
    }
    busy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
    } catch (exception) {
      error = exception.toString();
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
