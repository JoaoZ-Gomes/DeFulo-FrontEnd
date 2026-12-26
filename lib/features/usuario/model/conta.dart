import 'package:defulo/core/config/api_config.dart';
import 'package:defulo/core/services/sessao.dart';
import 'package:dio/dio.dart';

/// Conta cadastrada no servidor. Não fica guardada no aparelho.
class Conta {
  final int id;
  final String nome;
  final String email;
  final String? telefone;
  final String? cpf;

  /// Registro no CREA; só engenheiros têm.
  final String? crea;
  final String perfil;
  final bool pendente;

  /// Id, no servidor, do talhão que o RTV acompanha.
  final int? talhaoId;
  final DateTime? criadaEm;

  const Conta({
    required this.id,
    required this.nome,
    required this.email,
    this.telefone,
    this.cpf,
    this.crea,
    required this.perfil,
    required this.pendente,
    this.talhaoId,
    this.criadaEm,
  });

  factory Conta.fromJson(final Map<String, dynamic> json) => Conta(
        id: json['id'] as int,
        nome: json['nome'] as String,
        email: json['email'] as String,
        telefone: json['telefone'] as String?,
        cpf: json['cpf'] as String?,
        crea: json['crea'] as String?,
        perfil: json['perfil'] as String,
        pendente: json['statusCadastro'] == 'PENDENTE',
        talhaoId: json['talhaoId'] as int?,
        // O servidor manda o horário em UTC, sem o fuso no texto.
        criadaEm: DateTime.tryParse('${json['dataCriacao']}Z'),
      );

  bool get ehEngenheiro => perfil == 'ENGENHEIRO';

  bool get ehRtv => perfil == 'RTV';

  String get perfilDescricao => descricaoDoPerfil(perfil);
}

/// Contas do servidor. Só funciona com internet; lança [DioException].
class ContaRepository {
  static const _rota = '$apiBaseUrl/api/usuarios';

  final Dio _dio;

  const ContaRepository(this._dio);

  /// Todas as contas, com as que aguardam aprovação primeiro.
  Future<List<Conta>> listar() async {
    final contas = <Conta>[];
    for (var pagina = 0;; pagina++) {
      final resposta = await _dio.get<Map<String, dynamic>>(
          '$_rota?page=$pagina&size=100&sort=nome&sort=id');
      final corpo = resposta.data!;
      contas.addAll((corpo['content'] as List)
          .map((c) => Conta.fromJson(c as Map<String, dynamic>)));
      if (corpo['last'] as bool) break;
    }
    return [
      ...contas.where((c) => c.pendente),
      ...contas.where((c) => !c.pendente),
    ];
  }

  Future<Conta> buscar(final int id) async => Conta.fromJson(
      (await _dio.get<Map<String, dynamic>>('$_rota/$id')).data!);

  Future<void> aprovar(final int id) => _dio.put<void>('$_rota/$id/aprovacao');

  /// Apaga a conta de vez. O servidor recusa se houver fazendas ou laudos dela.
  Future<void> excluir(final int id) => _dio.delete<void>('$_rota/$id');

  Future<void> vincularTalhao(final int id, final int talhaoId) =>
      _dio.put<void>('$_rota/$id', data: {'talhaoId': talhaoId});

  Future<void> atualizarDados(
    final int id, {
    required final String nome,
    required final String telefone,
    final String? crea,
  }) =>
      _dio.put<void>('$_rota/$id', data: {
        'nome': nome,
        'telefone': telefone,
        if (crea != null) 'crea': crea,
      });
}
