import 'package:flutter/material.dart';

/// Espaços entre elementos.
abstract final class AppEspacos {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Raios de borda.
abstract final class AppRaios {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pilula = 100;
}

/// Larguras em que o layout muda.
abstract final class AppLarguras {
  /// Largura máxima de formulários e textos.
  static const double formulario = 640;

  /// Largura máxima das demais telas.
  static const double conteudo = 1120;

  /// A partir daqui, a navegação fica na lateral.
  static const double navegacaoLateral = 840;

  /// Largura mínima de um card quando a lista tem mais de uma coluna.
  static const double cardMinimo = 380;
}

/// Cores que mudam entre os temas claro e escuro. Use `context.cores`.
///
/// As cores de texto e ícone têm contraste AA (4,5:1) sobre [fundo],
/// [superficie] e sobre a própria cor em 10% (`cor.suave`).
@immutable
class AppCores extends ThemeExtension<AppCores> {
  /// Ações, links e destaques.
  final Color primaria;
  final Color sobrePrimaria;
  final Color fundo;
  final Color superficie;
  final Color texto;
  final Color textoSuave;
  final Color borda;
  final Color bordaCampo;
  final Color sucesso;
  final Color aviso;
  final Color erro;
  final Color terra;

  const AppCores({
    required this.primaria,
    required this.sobrePrimaria,
    required this.fundo,
    required this.superficie,
    required this.texto,
    required this.textoSuave,
    required this.borda,
    required this.bordaCampo,
    required this.sucesso,
    required this.aviso,
    required this.erro,
    required this.terra,
  });

  static const claro = AppCores(
    primaria: Color(0xFF2D5A27),
    sobrePrimaria: Colors.white,
    fundo: Color(0xFFF5F5F5),
    superficie: Colors.white,
    texto: Color(0xFF212121),
    textoSuave: Color(0xFF5C5C5C),
    borda: Color(0xFFE0E0E0),
    bordaCampo: Color(0xFF8A8A8A),
    sucesso: Color(0xFF256B2A),
    aviso: Color(0xFF8F4A00),
    erro: Color(0xFFB71C1C),
    terra: Color(0xFF4E342E),
  );

  static const escuro = AppCores(
    primaria: Color(0xFF8FCB86),
    sobrePrimaria: Color(0xFF0F2A0C),
    fundo: Color(0xFF121212),
    superficie: Color(0xFF1E1E1E),
    texto: Color(0xFFECECEC),
    textoSuave: Color(0xFFB5B5B5),
    borda: Color(0xFF3A3A3A),
    bordaCampo: Color(0xFF8A8A8A),
    sucesso: Color(0xFF81C784),
    aviso: Color(0xFFFFB74D),
    erro: Color(0xFFF2A09B),
    terra: Color(0xFFBCAAA4),
  );

  @override
  AppCores copyWith() => this;

  @override
  AppCores lerp(final AppCores? outro, final double t) {
    if (outro == null) return this;
    Color mistura(final Color a, final Color b) => Color.lerp(a, b, t)!;
    return AppCores(
      primaria: mistura(primaria, outro.primaria),
      sobrePrimaria: mistura(sobrePrimaria, outro.sobrePrimaria),
      fundo: mistura(fundo, outro.fundo),
      superficie: mistura(superficie, outro.superficie),
      texto: mistura(texto, outro.texto),
      textoSuave: mistura(textoSuave, outro.textoSuave),
      borda: mistura(borda, outro.borda),
      bordaCampo: mistura(bordaCampo, outro.bordaCampo),
      sucesso: mistura(sucesso, outro.sucesso),
      aviso: mistura(aviso, outro.aviso),
      erro: mistura(erro, outro.erro),
      terra: mistura(terra, outro.terra),
    );
  }
}

/// Cores da marca nos cabeçalhos escuros: iguais nos dois temas.
abstract final class AppMarca {
  static const Color verde = Color(0xFF2D5A27);
  static const Color verdeEscuro = Color(0xFF1B3A17);
  static const Color campo = Color(0xFF1A2E1A);
  static const Color ambar = Color(0xFFFFB74D);
  static const Color sobreMarca = Colors.white;
  static const Color sobreMarcaSuave = Color(0xFFCFE6CC);

  static const LinearGradient gradiente = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [verde, verdeEscuro],
  );
}

extension AppCoresDoContexto on BuildContext {
  AppCores get cores => Theme.of(this).extension<AppCores>()!;
  TextTheme get textos => Theme.of(this).textTheme;
}

extension CorSuave on Color {
  /// Fundo claro da mesma cor, para selos, avisos e caixas de ícone.
  Color get suave => withValues(alpha: 0.1);

  /// Borda discreta da mesma cor.
  Color get contorno => withValues(alpha: 0.35);
}
