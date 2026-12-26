import 'package:defulo/core/config/api_config.dart';
import 'package:dio/dio.dart';

/// Tipos de conta que a própria pessoa pode criar.
enum TipoDeConta {
  produtor('/api/produtores', 'Produtor', '🌾', precisaDeAprovacao: false),
  engenheiro('/api/engenheiros', 'Engenheiro', '🔬', precisaDeAprovacao: true),
  rtv('/api/rtvs', 'RTV', '🤝', precisaDeAprovacao: true);

  final String rota;
  final String label;
  final String emoji;

  /// O servidor só libera a entrada depois que um administrador aprova.
  final bool precisaDeAprovacao;

  const TipoDeConta(this.rota, this.label, this.emoji,
      {required this.precisaDeAprovacao});
}

class Cadastro {
  final TipoDeConta tipo;
  final String nome;
  final String email;
  final String senha;
  final String? telefone;
  final String? crea;

  const Cadastro({
    required this.tipo,
    required this.nome,
    required this.email,
    required this.senha,
    this.telefone,
    this.crea,
  });

  /// Cria a conta no servidor. Lança [DioException] se ele recusar.
  Future<void> enviar(final Dio dio) => dio.post<void>(
        '$apiBaseUrl${tipo.rota}',
        data: {
          'nome': nome,
          'email': email,
          'senha': senha,
          'telefone': telefone,
          if (tipo == TipoDeConta.engenheiro) 'crea': crea,
        },
      );
}
