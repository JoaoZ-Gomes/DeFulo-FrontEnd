import 'package:defulo/core/theme/app_theme.dart';
import 'package:defulo/shared/dialogos.dart';
import 'package:defulo/shared/widgets/botao_de_salvar.dart';
import 'package:defulo/shared/widgets/defulo_text_input.dart';
import 'package:defulo/shared/widgets/empty_state.dart';
import 'package:defulo/shared/widgets/error_state.dart';
import 'package:defulo/shared/widgets/grade_de_opcoes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(final Widget child) =>
    MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child));

void main() {
  testWidgets('campo mostra o erro do validador', (tester) async {
    final chave = GlobalKey<FormState>();
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(Form(
      key: chave,
      child: DeFuloTextInput(
        label: 'Nome',
        controller: controller,
        validator: (v) => v!.isEmpty ? 'Informe o nome.' : null,
      ),
    )));

    expect(chave.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Informe o nome.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.pump();
    expect(find.text('Informe o nome.'), findsNothing);
  });

  testWidgets('botão de salvar não aceita toque duplo enquanto salva',
      (tester) async {
    var toques = 0;
    Widget botao({required bool salvando}) => _app(BotaoDeSalvar(
        rotulo: 'Salvar', salvando: salvando, aoSalvar: () => toques++));

    await tester.pumpWidget(botao(salvando: false));
    await tester.tap(find.byType(BotaoDeSalvar));
    await tester.pumpWidget(botao(salvando: true));
    await tester.tap(find.byType(BotaoDeSalvar));

    expect(toques, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('estado vazio só mostra o botão quando há ação', (tester) async {
    await tester.pumpWidget(_app(const EmptyState(
      icon: Icons.event,
      title: 'Vazio',
      message: 'Nada aqui',
      actionLabel: 'Criar',
    )));
    expect(find.text('Criar'), findsNothing);

    var criou = false;
    await tester.pumpWidget(_app(EmptyState(
      icon: Icons.event,
      title: 'Vazio',
      message: 'Nada aqui',
      actionLabel: 'Criar',
      onAction: () => criou = true,
    )));
    await tester.tap(find.text('Criar'));
    expect(criou, isTrue);
  });

  testWidgets('estado de erro permite tentar de novo', (tester) async {
    var tentou = false;
    await tester.pumpWidget(
        _app(ErrorState(message: 'Falhou.', onRetry: () => tentou = true)));
    expect(find.text('Falhou.'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    expect(tentou, isTrue);
  });

  testWidgets('grade informa a opção marcada ao leitor de tela',
      (tester) async {
    final semantica = tester.ensureSemantics();
    String? escolhida;
    await tester.pumpWidget(_app(GradeDeOpcoes(
      opcoes: const ['Plantio', 'Colheita'],
      selecionada: 'Plantio',
      emoji: (_) => '🌱',
      label: (o) => o,
      aoEscolher: (o) => escolhida = o,
    )));

    expect(
      tester.getSemantics(find.text('Plantio')),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );
    await tester.tap(find.text('Colheita'));
    expect(escolhida, 'Colheita');
    semantica.dispose();
  });

  testWidgets('confirmar devolve false ao cancelar ou fechar', (tester) async {
    bool? resposta;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => resposta = await confirmar(context,
            titulo: 'Excluir?', mensagem: 'Sem volta.', acao: 'Excluir'),
        child: const Text('abrir'),
      ),
    )));

    Future<void> responder(final Future<void> Function() gesto) async {
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await gesto();
      await tester.pumpAndSettle();
    }

    await responder(() => tester.tap(find.text('Cancelar')));
    expect(resposta, isFalse);
    await responder(() => tester.tapAt(const Offset(5, 5)));
    expect(resposta, isFalse);
    await responder(() => tester.tap(find.text('Excluir')));
    expect(resposta, isTrue);
  });
}
