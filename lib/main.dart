import 'package:defulo/app.dart';
import 'package:defulo/core/registro_de_falhas.dart';
import 'package:defulo/core/theme/tema_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final tema = await const TemaSalvo().ler();

  runApp(
    ProviderScope(
      observers: const [RegistroDeFalhas()],
      overrides: [temaInicialProvider.overrideWithValue(tema)],
      child: const DeFuloApp(),
    ),
  );
}
