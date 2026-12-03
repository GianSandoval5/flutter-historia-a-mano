import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:historia_a_mano/features/keepsakes/data/keepsake_dto.dart';
import 'package:historia_a_mano/features/keepsakes/data/mobilelab_repository.dart';
import 'package:historia_a_mano/features/keepsakes/domain/keepsake.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/memory_repository.dart';

void main() {
  test('serializa y deserializa un objeto completo', () {
    final source = sampleKeepsake().addStory(
      KeepsakeStory(
        id: 'rec-1',
        title: 'Un recuerdo',
        detail: 'Detalle sintético',
        occurredAt: DateTime.utc(2025, 2, 1),
      ),
    );
    final json = KeepsakeDto(source).toJson();
    final result = KeepsakeDto.fromJson(json).value;

    expect(result.id, source.id);
    expect(result.stories.single.title, 'Un recuerdo');
    expect(json['category'], 'object');
  });

  test('GET consume el endpoint declarado', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/keepsakes');
      return http.Response(
        jsonEncode([KeepsakeDto(sampleKeepsake()).toJson()]),
        200,
      );
    });
    final repository = MobileLabKeepsakeRepository(
      baseUrl: 'http://localhost:4566',
      client: client,
    );

    final values = await repository.getAll();

    expect(values.single.title, 'Reloj de viaje');
  });

  test('PUT codifica el id y envía JSON', () async {
    final client = MockClient((request) async {
      expect(request.method, 'PUT');
      expect(request.url.path, '/api/keepsakes/obj%20uno');
      expect(request.headers['content-type'], 'application/json');
      return http.Response(request.body, 201);
    });
    final repository = MobileLabKeepsakeRepository(
      baseUrl: 'http://localhost:4566',
      client: client,
    );

    final saved = await repository.save(sampleKeepsake(id: 'obj uno'));

    expect(saved.id, 'obj uno');
  });

  test(
    'convierte códigos HTTP e información inválida en DataFailure',
    () async {
      final failed = MobileLabKeepsakeRepository(
        baseUrl: 'http://localhost:4566',
        client: MockClient((_) async => http.Response('error', 503)),
      );
      final malformed = MobileLabKeepsakeRepository(
        baseUrl: 'http://localhost:4566',
        client: MockClient((_) async => http.Response('{', 200)),
      );

      await expectLater(failed.getAll(), throwsA(isA<DataFailure>()));
      await expectLater(malformed.getAll(), throwsA(isA<DataFailure>()));
    },
  );

  test('convierte un timeout en un mensaje controlado', () async {
    final client = MockClient((_) => Completer<http.Response>().future);
    final repository = MobileLabKeepsakeRepository(
      baseUrl: 'http://localhost:4566',
      client: client,
      timeout: const Duration(milliseconds: 1),
    );

    await expectLater(
      repository.getAll(),
      throwsA(
        isA<DataFailure>().having(
          (value) => value.message,
          'message',
          contains('demasiado'),
        ),
      ),
    );
  });
}
