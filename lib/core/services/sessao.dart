import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Pessoa conectada no app, com os dados que o backend devolve no login.
class Usuario {
  /// Id no servidor (não é o id de `usuarios_local`).
  final int id;
  final String nome;
  final String email;

  /// ADM, GESTOR, PREFEITURA, ENGENHEIRO, RTV ou PRODUTOR.
  final String perfil;

  /// O servidor não aceita mais esta sessão. O app continua funcionando com os
  /// dados do aparelho, mas só volta a sincronizar depois de um novo login.
  final bool sessaoExpirada;

  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.perfil,
    this.sessaoExpirada = false,
  });

  Usuario comSessaoExpirada() => Usuario(
        id: id,
        nome: nome,
        email: email,
        perfil: perfil,
        sessaoExpirada: true,
      );

  /// A fazenda é sempre de um produtor: ele cadastra as próprias, e o
  /// administrador escolhe de quem é.
  bool get podeCadastrarFazenda => perfil == 'PRODUTOR' || escolheProdutor;

  bool get escolheProdutor => perfil == 'ADM';

  /// O RTV só consulta fazendas e talhões.
  bool get podeAlterarFazendas => perfil != 'RTV';

  bool get podeFazerLaudo => perfil == 'ENGENHEIRO';

  bool get podeGerenciarUsuarios => perfil == 'ADM';

  String get perfilDescricao => descricaoDoPerfil(perfil);
}

/// Nome do perfil para a tela; um desconhecido aparece como veio.
String descricaoDoPerfil(final String perfil) => switch (perfil) {
      'ADM' => 'Administrador',
      'GESTOR' => 'Gestor',
      'PREFEITURA' => 'Prefeitura',
      'ENGENHEIRO' => 'Engenheiro Agrônomo',
      'RTV' => 'RTV',
      'PRODUTOR' => 'Produtor Rural',
      _ => perfil,
    };

/// Sessão guardada no aparelho.
class Sessao {
  /// Token de acesso (JWT), válido por 2 horas.
  final String token;

  /// Renova o [token] sem pedir a senha, por 30 dias a partir do último uso.
  final String refreshToken;
  final Usuario usuario;

  const Sessao({
    required this.token,
    required this.refreshToken,
    required this.usuario,
  });

  /// Lê tanto a resposta do login quanto o que foi guardado no aparelho.
  factory Sessao.fromJson(Map<String, dynamic> json) => Sessao(
        token: json['token'] as String,
        refreshToken: json['refreshToken'] as String,
        usuario: Usuario(
          id: json['id'] as int,
          nome: json['nome'] as String,
          email: json['email'] as String,
          perfil: json['perfil'] as String,
        ),
      );

  Map<String, dynamic> toJson() => {
        'token': token,
        'refreshToken': refreshToken,
        'id': usuario.id,
        'nome': usuario.nome,
        'email': usuario.email,
        'perfil': usuario.perfil,
      };

  Sessao comToken(String novo) =>
      Sessao(token: novo, refreshToken: refreshToken, usuario: usuario);

  Sessao comNome(String nome) => Sessao(
        token: token,
        refreshToken: refreshToken,
        usuario: Usuario(
          id: usuario.id,
          nome: nome,
          email: usuario.email,
          perfil: usuario.perfil,
        ),
      );

  bool get tokenVencido {
    try {
      final corpo = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1]))),
      ) as Map<String, dynamic>;
      final expira =
          DateTime.fromMillisecondsSinceEpoch((corpo['exp'] as int) * 1000);
      // Folga para o token não vencer no meio da requisição.
      return DateTime.now().add(const Duration(minutes: 1)).isAfter(expira);
    } catch (_) {
      return true;
    }
  }
}

/// Onde a sessão fica guardada: o cofre do Android/iOS.
class CofreDeSessao {
  static const _chave = 'sessao';
  final _cofre = const FlutterSecureStorage();

  Future<Sessao?> ler() async {
    final texto = await _cofre.read(key: _chave);
    if (texto == null) return null;
    return Sessao.fromJson(jsonDecode(texto) as Map<String, dynamic>);
  }

  Future<void> gravar(Sessao sessao) =>
      _cofre.write(key: _chave, value: jsonEncode(sessao.toJson()));

  Future<void> apagar() => _cofre.delete(key: _chave);
}
