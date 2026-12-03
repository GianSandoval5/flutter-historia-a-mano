import 'package:historia_a_mano/features/keepsakes/domain/keepsake.dart';

class MemoryKeepsakeRepository implements KeepsakeRepository {
  MemoryKeepsakeRepository({List<Keepsake> seed = const [], this.failure})
    : values = [...seed];

  final List<Keepsake> values;
  Object? failure;

  @override
  Future<List<Keepsake>> getAll() async {
    _throwIfNeeded();
    return [...values];
  }

  @override
  Future<void> remove(String id) async {
    _throwIfNeeded();
    values.removeWhere((value) => value.id == id);
  }

  @override
  Future<Keepsake> save(Keepsake value) async {
    _throwIfNeeded();
    final index = values.indexWhere((item) => item.id == value.id);
    if (index < 0) {
      values.add(value);
    } else {
      values[index] = value;
    }
    return value;
  }

  void _throwIfNeeded() {
    if (failure != null) {
      throw failure!;
    }
  }
}

Keepsake sampleKeepsake({String id = 'obj-1'}) => Keepsake(
  id: id,
  title: 'Reloj de viaje',
  category: KeepsakeCategory.object,
  origin: 'Regalo familiar de demostración',
  significance: 'Acompañó varios viajes importantes.',
  registeredAt: DateTime.utc(2026, 12, 3),
);
