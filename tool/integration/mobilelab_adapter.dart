import 'dart:io';

import 'package:historia_a_mano/features/keepsakes/data/mobilelab_repository.dart';
import 'package:historia_a_mano/features/keepsakes/domain/keepsake.dart';
import 'package:http/http.dart' as http;

Future<void> main(List<String> arguments) async {
  if (arguments.length != 2) {
    stderr.writeln(
      'Uso: dart run mobilelab_adapter.dart <base-url> <write|restart>',
    );
    exitCode = 64;
    return;
  }
  final repository = MobileLabKeepsakeRepository(
    baseUrl: arguments[0],
    client: http.Client(),
  );
  const id = 'integration-historia-a-mano';
  if (arguments[1] == 'write') {
    final value =
        Keepsake(
              id: id,
              title: 'Objeto de integración',
              category: KeepsakeCategory.other,
              origin: 'Dato sintético creado por verify_mobilelab.py',
              significance:
                  'Comprueba CRUD y persistencia SQLite después de reiniciar.',
              registeredAt: DateTime.utc(2026, 12, 3),
            )
            .addStory(
              KeepsakeStory(
                id: 'integration-story',
                title: 'Recuerdo de prueba',
                detail: 'Contenido sintético de integración.',
                occurredAt: DateTime.utc(2026, 12, 3),
              ),
            )
            .addCareTask(
              CareTask(
                id: 'integration-care',
                title: 'Revisar la persistencia',
                plannedFor: DateTime.utc(2027, 1, 3),
              ),
            )
            .completeCareTask('integration-care', 'Completado por la prueba');
    final saved = await repository.save(value);
    if (!saved.careTasks.single.done ||
        saved.stories.single.id != 'integration-story') {
      throw StateError('MobileLab no devolvió el agregado completo.');
    }
    return;
  }
  if (arguments[1] != 'restart') {
    throw ArgumentError('Fase desconocida: ${arguments[1]}');
  }
  final found = (await repository.getAll())
      .where((item) => item.id == id)
      .firstOrNull;
  if (found == null ||
      found.careTasks.single.completionNote != 'Completado por la prueba') {
    throw StateError('El objeto no sobrevivió al reinicio de MobileLab.');
  }
  await repository.remove(id);
  if ((await repository.getAll()).any((item) => item.id == id)) {
    throw StateError('DELETE no retiró el objeto de integración.');
  }
}
