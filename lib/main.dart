import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'features/keepsakes/data/mobilelab_repository.dart';
import 'features/keepsakes/presentation/app.dart';
import 'features/keepsakes/presentation/keepsake_store.dart';

void main() {
  const configured = String.fromEnvironment('MOBILELAB_URL');
  final fallback = Platform.isAndroid
      ? 'http://10.0.2.2:4566'
      : 'http://127.0.0.1:4566';
  runApp(
    HistoriaAManoApp(
      store: KeepsakeStore(
        MobileLabKeepsakeRepository(
          baseUrl: configured.isEmpty ? fallback : configured,
          client: http.Client(),
        ),
      ),
    ),
  );
}
