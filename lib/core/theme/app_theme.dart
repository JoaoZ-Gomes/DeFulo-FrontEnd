import 'package:defulo/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';

/// Temas claro e escuro do DeFulo, montados com os mesmos componentes a partir
/// de [AppCores].
abstract final class AppTheme {
  static ThemeData light() => _montar(
        AppCores.claro,
        Brightness.light,
        barra: AppMarca.verde,
      );

  static ThemeData dark() => _montar(
        AppCores.escuro,
        Brightness.dark,
        barra: AppCores.escuro.superficie,
      );

  static ThemeData _montar(
    final AppCores cores,
    final Brightness brilho, {
    required final Color barra,
  }) {
    final textos = _textos(cores);
    const altura = Size(64, 48);
    const espacoDoBotao =
        EdgeInsets.symmetric(horizontal: AppEspacos.md, vertical: 12);
    final formaDoBotao = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRaios.sm),
    );
    OutlineInputBorder bordaDeCampo(final Color cor, [final double w = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRaios.sm),
          borderSide: BorderSide(color: cor, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brilho,
      extensions: [cores],
      primaryColor: cores.primaria,
      scaffoldBackgroundColor: cores.fundo,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppMarca.verde,
        brightness: brilho,
      ).copyWith(
        primary: cores.primaria,
        onPrimary: cores.sobrePrimaria,
        secondary: cores.terra,
        onSecondary: cores.superficie,
        tertiary: cores.aviso,
        error: cores.erro,
        onError: cores.superficie,
        surface: cores.superficie,
        onSurface: cores.texto,
        onSurfaceVariant: cores.textoSuave,
        outline: cores.bordaCampo,
        outlineVariant: cores.borda,
      ),
      textTheme: textos,
      appBarTheme: AppBarTheme(
        backgroundColor: barra,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textos.titleLarge!.copyWith(color: Colors.white),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cores.primaria,
          foregroundColor: cores.sobrePrimaria,
          padding: espacoDoBotao,
          minimumSize: altura,
          shape: formaDoBotao,
          textStyle: textos.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cores.primaria,
          side: BorderSide(color: cores.primaria, width: 1.5),
          padding: espacoDoBotao,
          minimumSize: altura,
          shape: formaDoBotao,
          textStyle: textos.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cores.primaria,
          minimumSize: const Size(48, 48),
          shape: formaDoBotao,
          textStyle: textos.titleSmall,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cores.superficie,
        border: bordaDeCampo(cores.bordaCampo),
        enabledBorder: bordaDeCampo(cores.bordaCampo),
        focusedBorder: bordaDeCampo(cores.primaria, 2),
        errorBorder: bordaDeCampo(cores.erro),
        focusedErrorBorder: bordaDeCampo(cores.erro, 2),
        disabledBorder: bordaDeCampo(cores.borda),
        contentPadding: const EdgeInsets.all(AppEspacos.md),
        prefixIconColor: cores.textoSuave,
        suffixIconColor: cores.textoSuave,
        hintStyle: textos.bodyMedium!.copyWith(color: cores.textoSuave),
        labelStyle: textos.bodyLarge!.copyWith(color: cores.textoSuave),
        errorStyle: textos.bodySmall!.copyWith(color: cores.erro),
        errorMaxLines: 3,
      ),
      cardTheme: CardThemeData(
        color: cores.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRaios.md),
          side: BorderSide(color: cores.borda),
        ),
      ),
      dividerTheme:
          DividerThemeData(color: cores.borda, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: cores.texto, size: 24),
      listTileTheme: ListTileThemeData(
        iconColor: cores.primaria,
        textColor: cores.texto,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cores.primaria,
        foregroundColor: cores.sobrePrimaria,
        extendedTextStyle: textos.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRaios.lg),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cores.superficie,
        side: BorderSide(color: cores.bordaCampo),
        labelStyle: textos.bodyMedium!,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRaios.sm),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: cores.superficie,
        selectedItemColor: cores.primaria,
        unselectedItemColor: cores.textoSuave,
        selectedLabelStyle: textos.labelSmall,
        unselectedLabelStyle: textos.labelSmall,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cores.superficie,
        indicatorColor: cores.primaria.suave,
        selectedIconTheme: IconThemeData(color: cores.primaria),
        unselectedIconTheme: IconThemeData(color: cores.textoSuave),
        selectedLabelTextStyle:
            textos.labelSmall!.copyWith(color: cores.primaria),
        unselectedLabelTextStyle:
            textos.labelSmall!.copyWith(color: cores.textoSuave),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cores.superficie,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textos.titleLarge,
        contentTextStyle: textos.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRaios.lg),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cores.superficie,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: AppLarguras.formulario),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF323232),
        contentTextStyle: textos.bodyMedium!.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRaios.sm),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: cores.primaria),
    );
  }

  static TextTheme _textos(final AppCores cores) {
    TextStyle estilo(final double tamanho, final FontWeight peso,
            [final Color? cor]) =>
        TextStyle(
          fontSize: tamanho,
          fontWeight: peso,
          color: cor ?? cores.texto,
        );
    return TextTheme(
      // Títulos de tela e números em destaque
      headlineMedium: estilo(28, FontWeight.bold),
      headlineSmall: estilo(24, FontWeight.bold),
      // Títulos de barra, seção, card e item
      titleLarge: estilo(20, FontWeight.bold),
      titleMedium: estilo(16, FontWeight.bold),
      titleSmall: estilo(14, FontWeight.w600),
      // Texto corrido
      bodyLarge: estilo(16, FontWeight.normal),
      bodyMedium: estilo(14, FontWeight.normal),
      bodySmall: estilo(12, FontWeight.normal, cores.textoSuave),
      // Botões e selos
      labelLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      labelSmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    );
  }
}
