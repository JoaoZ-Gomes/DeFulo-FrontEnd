import 'package:defulo/core/database/database.dart';
import 'package:defulo/features/fazenda/model/fazenda_repository.dart';
import 'package:defulo/features/inspecao/model/laudo.dart';
import 'package:defulo/features/safra/model/safra.dart';
import 'package:defulo/features/talhao/model/talhao_repository.dart';
import 'package:defulo/shared/formatos.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Documento do [laudo] para entregar ao produtor, com espaço para assinatura.
Future<Uint8List> pdfDoLaudo({
  required final InspecoesCampoLocalData laudo,
  required final TalhaoLocal? talhao,
  required final FazendaLocal? fazenda,
  required final SafraLocal? safra,
  required final Uint8List? foto,
  required final AssetBundle arquivos,
}) async {
  Future<pw.Font> fonte(final String nome) async =>
      pw.Font.ttf(await arquivos.load('assets/fonts/$nome.ttf'));

  final documento = pw.Document(
    title: 'Laudo de inspeção fitossanitária',
    author: laudo.responsavelNome,
    theme: pw.ThemeData.withFont(
      base: await fonte('Roboto-Regular'),
      bold: await fonte('Roboto-Bold'),
    ),
  );
  const verde = PdfColor.fromInt(0xFF1B5E20);

  pw.Widget secao(final String titulo) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 4),
        child: pw.Text(titulo,
            style: pw.TextStyle(
                fontSize: 12, color: verde, fontWeight: pw.FontWeight.bold)),
      );
  pw.Widget linha(final String rotulo, final String? valor) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
        child: pw.RichText(
          text: pw.TextSpan(children: [
            pw.TextSpan(
                text: '$rotulo: ',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.TextSpan(text: (valor ?? '').isEmpty ? 'Não informado' : valor),
          ]),
        ),
      );

  final pragas = laudo.pragasDetectadas;
  // A pessoa pode ter digitado a sigla junto com o número.
  final registro = laudo.responsavelCrea!;
  final crea =
      registro.toUpperCase().startsWith('CREA') ? registro : 'CREA $registro';
  final observacoes = laudo.observacoesTecnicas ?? '';
  final recomendacao = laudo.recomendacaoManejo ?? '';

  documento.addPage(pw.MultiPage(
    pageTheme: const pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.all(40),
    ),
    footer: (pagina) => pw.Text(
      'Laudo nº ${laudo.idRemote} · DeFulo · '
      'Página ${pagina.pageNumber} de ${pagina.pagesCount}\n'
      'Este laudo não substitui o receituário agronômico.',
      style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
    ),
    build: (_) => [
      pw.Text('Laudo de Inspeção Fitossanitária',
          style: pw.TextStyle(
              fontSize: 18, color: verde, fontWeight: pw.FontWeight.bold)),
      pw.Text('Inspeção em ${Formatos.dataHora(laudo.data)}'),
      pw.Divider(color: verde),
      secao('Local'),
      linha('Fazenda', fazenda?.nome),
      linha('Localização', fazenda?.localizacao),
      linha('Talhão', talhao?.nome),
      linha('Área', Formatos.hectares(talhao?.area)),
      // A cultura do talhão muda de uma safra para outra.
      linha('Cultura', safra?.culturaComCultivar ?? talhao?.culturaAtual),
      linha('Coordenadas do GPS', laudo.coordenadas),
      secao('Diagnóstico'),
      linha('Estágio fenológico', laudo.estagio.label),
      linha('Nível de infestação', laudo.nivel.label),
      linha('Pragas e doenças',
          pragas.isEmpty ? 'Nenhuma detectada' : pragas.join('; ')),
      if (laudo.pedeControle)
        linha('Atenção', 'nível de ação atingido, intervenção recomendada'),
      if (laudo.contagens.isNotEmpty) ...[
        secao('Amostragem'),
        for (final contagem in laudo.contagens) ...[
          linha(contagem.praga, contagem.resumo),
          linha('Contagem por ponto',
              contagem.contagens.map(Formatos.numero).join(' | ')),
        ],
      ],
      if (observacoes.isNotEmpty) ...[
        secao('Observações técnicas'),
        pw.Paragraph(text: observacoes),
      ],
      if (recomendacao.isNotEmpty) ...[
        secao('Recomendação de manejo'),
        pw.Paragraph(text: recomendacao),
      ],
      if (foto != null) ...[
        secao('Registro fotográfico'),
        pw.Image(pw.MemoryImage(foto), height: 260, fit: pw.BoxFit.contain),
      ],
      pw.SizedBox(height: 50),
      pw.Center(
        child: pw.Column(children: [
          pw.Container(width: 260, height: 0.8, color: PdfColors.black),
          pw.SizedBox(height: 4),
          pw.Text(laudo.responsavelNome!,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Responsável técnico · $crea'),
        ]),
      ),
    ],
  ));
  return documento.save();
}
