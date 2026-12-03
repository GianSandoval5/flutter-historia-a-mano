import 'package:flutter_test/flutter_test.dart';
import 'package:historia_a_mano/features/keepsakes/domain/keepsake.dart';
import 'package:historia_a_mano/features/keepsakes/presentation/keepsake_store.dart';

import '../support/memory_repository.dart';

void main() {
  test('carga, guarda, cuenta y elimina objetos', () async {
    final repository = MemoryKeepsakeRepository(seed: [sampleKeepsake()]);
    final store = KeepsakeStore(repository);

    await store.refresh();
    expect(store.items, hasLength(1));

    final changed = store.items.single.addStory(
      KeepsakeStory(
        id: 'story-1',
        title: 'Historia',
        detail: 'Detalle de demostración',
        occurredAt: DateTime.utc(2026),
      ),
    );
    expect(await store.save(changed), isTrue);
    expect(store.storyCount(), 1);
    expect(await store.remove(changed.id), isTrue);
    expect(store.items, isEmpty);
  });

  test('expone el error y siempre termina la carga', () async {
    final repository = MemoryKeepsakeRepository(failure: Exception('sin red'));
    final store = KeepsakeStore(repository);

    await store.refresh();

    expect(store.busy, isFalse);
    expect(store.error, contains('sin red'));
  });
}
