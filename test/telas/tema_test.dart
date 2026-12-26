import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/core/theme/tema_provider.dart';
import 'package:defulo/features/usuario/widgets/escolha_de_tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TemaEmMemoria extends TemaSalvo {
  ThemeMode? gravado;

  @override
  Future<void> gravar(final ThemeMode tema) async => gravado = tema;
}

void main() {
  testWidgets('escolher o tema no perfil muda o app e fica gravado',
      (tester) async {
    final salvo = _TemaEmMemoria();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        temaSalvoProvider.overrideWithValue(salvo),
        temaInicialProvider.overrideWithValue(ThemeMode.light),
      ],
      child: Consumer(
        builder: (_, ref, __) => MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ref.watch(temaProvider),
          home: const Scaffold(body: EscolhaDeTema()),
        ),
      ),
    ));
    Brightness brilho() =>
        Theme.of(tester.element(find.text('Escuro'))).brightness;
    expect(brilho(), Brightness.light);

    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(brilho(), Brightness.dark);
    expect(salvo.gravado, ThemeMode.dark);
  });
}
