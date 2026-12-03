import 'package:flutter_test/flutter_test.dart';
import 'package:historia_a_mano/features/keepsakes/presentation/app.dart';
import 'package:historia_a_mano/features/keepsakes/presentation/keepsake_store.dart';
import 'package:material_ui/material_ui.dart';

import '../support/memory_repository.dart';

void main() {
  testWidgets('muestra vacío y valida el formulario de alta', (tester) async {
    final store = KeepsakeStore(MemoryKeepsakeRepository());
    await tester.pumpWidget(HistoriaAManoApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Tu colección empieza aquí'), findsOneWidget);
    await tester.tap(find.text('Registrar objeto'));
    await tester.pumpAndSettle();
    final saveButton = find.byKey(const Key('save-object'));
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pump();

    expect(find.text('Escribe un nombre.'), findsOneWidget);
    expect(find.text('Cuenta de dónde viene.'), findsOneWidget);
  });

  testWidgets('abre la ficha de un objeto existente', (tester) async {
    final store = KeepsakeStore(
      MemoryKeepsakeRepository(seed: [sampleKeepsake()]),
    );
    await tester.pumpWidget(HistoriaAManoApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reloj de viaje'));
    await tester.pumpAndSettle();

    expect(find.text('Recuerdos'), findsOneWidget);
    expect(find.text('Cuidados preventivos'), findsOneWidget);
    expect(find.text('Regalo familiar de demostración'), findsOneWidget);
  });
}
