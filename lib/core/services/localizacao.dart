import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Ponto lido do GPS, com o erro estimado em metros.
class Ponto {
  final double latitude;
  final double longitude;
  final double precisao;

  const Ponto(this.latitude, this.longitude, this.precisao);
}

/// Motivo de não haver localização, pronto para mostrar na tela.
class SemLocalizacao implements Exception {
  final String mensagem;
  const SemLocalizacao(this.mensagem);
}

final localizacaoProvider = Provider<Localizacao>((ref) => const Localizacao());

/// Leitura do GPS. Funciona sem internet.
class Localizacao {
  const Localizacao();

  /// Lança [SemLocalizacao] se o GPS estiver desligado, sem permissão ou sem
  /// sinal. Não usa a última posição conhecida, que pode ser de outro lugar.
  Future<Ponto> atual() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const SemLocalizacao('Ligue a localização do aparelho.');
      }
      var permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.denied) {
        throw const SemLocalizacao('O app não tem permissão de localização.');
      }
      if (permissao == LocationPermission.deniedForever) {
        throw const SemLocalizacao(
            'Libere a localização para o DeFulo nas configurações do aparelho.');
      }
      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 60),
        ),
      );
      return Ponto(posicao.latitude, posicao.longitude, posicao.accuracy);
    } on TimeoutException {
      throw const SemLocalizacao('Sem sinal de GPS. Tente em local aberto.');
    } on MissingPluginException {
      throw const SemLocalizacao('Este aparelho não informa a localização.');
    } on PlatformException {
      throw const SemLocalizacao('Não foi possível ler a localização.');
    }
  }
}
