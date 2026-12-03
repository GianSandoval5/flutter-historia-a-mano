import 'package:flutter_test/flutter_test.dart';
import 'package:historia_a_mano/features/keepsakes/domain/keepsake.dart';

import '../support/memory_repository.dart';

void main() {
  group('Keepsake', () {
    test('valida los campos obligatorios', () {
      final invalid = sampleKeepsake().copyWith(title: '');
      expect(invalid.validated, throwsFormatException);
    });

    test('agrega recuerdos y cuidados sin mutar el original', () {
      final original = sampleKeepsake();
      final story = KeepsakeStory(
        id: 'rec-1',
        title: 'Primera salida',
        detail: 'Datos sintéticos de la primera salida.',
        occurredAt: DateTime.utc(2025, 1, 2),
      );
      final task = CareTask(
        id: 'care-1',
        title: 'Revisar el estuche',
        plannedFor: DateTime.utc(2027, 1, 2),
      );

      final changed = original.addStory(story).addCareTask(task);

      expect(original.stories, isEmpty);
      expect(changed.stories.single.title, 'Primera salida');
      expect(changed.careTasks.single.done, isFalse);
    });

    test('completa una tarea una sola vez', () {
      final value = sampleKeepsake().addCareTask(
        CareTask(
          id: 'care-1',
          title: 'Revisar el estuche',
          plannedFor: DateTime.utc(2027),
        ),
      );
      final completed = value.completeCareTask('care-1', 'Sin novedades');

      expect(completed.careTasks.single.done, isTrue);
      expect(completed.careTasks.single.completionNote, 'Sin novedades');
      expect(
        () => completed.completeCareTask('care-1', 'Otra vez'),
        throwsStateError,
      );
    });

    test('rechaza completar una tarea inexistente', () {
      expect(
        () => sampleKeepsake().completeCareTask('missing', ''),
        throwsStateError,
      );
    });
  });
}
