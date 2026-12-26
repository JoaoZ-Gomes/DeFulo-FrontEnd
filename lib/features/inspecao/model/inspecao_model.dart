import 'dart:convert';

import 'package:defulo/features/inspecao/model/amostragem.dart';

// ============================================================================
// ENUMS AGRONÔMICOS — Inspeção Fitossanitária
// ============================================================================

/// Estágios do ciclo de vida da cultura.
///
/// Usados para contextualizar o diagnóstico: pragas e doenças têm
/// prevalência diferente em cada estágio fenológico.
enum EstagioFenologico {
  germinacao('Germinação', '🌱'),
  vegetativo('Vegetativo', '🌿'),
  florescimento('Florescimento', '🌸'),
  enchimentoGraos('Enchimento de Grãos', '🌾'),
  maturacao('Maturação', '🟡'),
  colheita('Colheita', '🚜');

  final String label;
  final String emoji;

  const EstagioFenologico(this.label, this.emoji);

  /// Converte string vinda do banco local para o enum.
  static EstagioFenologico fromString(String value) {
    return EstagioFenologico.values.firstWhere(
      (e) => e.name.toUpperCase() == value.toUpperCase(),
      orElse: () => EstagioFenologico.vegetativo,
    );
  }
}

/// Escala de nível de infestação/severidade.
///
/// Segue a Escala Diagramática padrão para tomada de decisão agronômica:
/// - AUSENTE/BAIXO: monitorar
/// - MEDIO: atenção redobrada
/// - ALTO/CRITICO: acionar controle imediato (nível de ação)
enum NivelInfestacao {
  ausente('Ausente'),
  baixo('Baixo'),
  medio('Médio'),
  alto('Alto'),
  critico('Crítico');

  final String label;

  const NivelInfestacao(this.label);

  /// Níveis em que o controle deve ser imediato.
  bool get exigeAcao => this == alto || this == critico;

  static NivelInfestacao fromString(String value) {
    return NivelInfestacao.values.firstWhere(
      (e) => e.name.toUpperCase() == value.toUpperCase(),
      orElse: () => NivelInfestacao.ausente,
    );
  }
}

/// Pragas e doenças comuns em culturas agrícolas brasileiras.
/// Lista curada para seleção rápida no campo — sem teclado quando possível.
class PragasComuns {
  /// Nome popular, sem o científico entre parênteses.
  static String nomePopular(final String praga) =>
      praga.split('(').first.trim();

  static const List<String> lista = [
    'Ferrugem Asiática (Phakopsora pachyrhizi)',
    'Lagarta-do-Cartucho (Spodoptera frugiperda)',
    'Broca-da-Cana (Diatraea saccharalis)',
    'Cigarrinha-das-Pastagens (Mahanarva fimbriolata)',
    'Percevejo-Barriga-Verde (Diceraeus melacanthus)',
    'Trips (Frankliniella schultzei)',
    'Ácaros (Tetranychus urticae)',
    'Pulgão (Aphis gossypii)',
    'Mancha-Alvo (Corynespora cassiicola)',
    'Oídio (Erysiphe diffusa)',
    'Antracnose (Colletotrichum)',
    'Podridão Radicular (Phytophthora sojae)',
    'Nematoide-de-Cisto (Heterodera glycines)',
    'Mofo Cinzento (Cercospora sojina)',
    'Mosca-Branca (Bemisia tabaci)',
  ];
}

// ============================================================================
// MODELO DE DOMÍNIO — InspecaoLocal
// ============================================================================

/// Modelo de domínio da Inspeção de Campo.
///
/// Independente do Drift — pode ser testado sem banco de dados.
/// Contém a lógica de negócio agronômica e a serialização
/// para o payload da [SyncQueue].
class InspecaoLocal {
  final int? id; // Null antes do primeiro save
  final int? idRemote; // Null até sincronização
  final int fazendaId;
  final int talhaoId;
  final EstagioFenologico estagioFenologico;
  final NivelInfestacao nivelInfestacao;
  final List<String> pragas; // Lista de pragas detectadas
  final List<Amostragem> amostragens;
  final String? observacoesTecnicas;
  final String? recomendacaoManejo;
  final String statusSync; // 'PENDING' | 'SYNCED' | 'ERROR'
  final String? latitude;
  final String? longitude;
  final String? fotoPathLocal;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InspecaoLocal({
    this.id,
    this.idRemote,
    required this.fazendaId,
    required this.talhaoId,
    required this.estagioFenologico,
    required this.nivelInfestacao,
    this.pragas = const [],
    this.amostragens = const [],
    this.observacoesTecnicas,
    this.recomendacaoManejo,
    this.statusSync = 'PENDING',
    this.latitude,
    this.longitude,
    this.fotoPathLocal,
    required this.createdAt,
    required this.updatedAt,
  });

  // ---------------------------------------------------------------------------
  // SERIALIZAÇÃO PARA SYNCQUEUE
  // ---------------------------------------------------------------------------

  /// Gera o payload JSON que será armazenado na [SyncQueue] e enviado
  /// ao backend quando a internet for restaurada.
  ///
  /// Inclui `localId` e `deviceId` para garantir idempotência no servidor.
  Map<String, dynamic> toSyncQueuePayload({
    required String localId,
    required String deviceId,
  }) {
    return {
      'localId': localId,
      'deviceId': deviceId,
      'fazendaId': fazendaId,
      'talhaoId': talhaoId,
      // Envia como string maiúscula — espelho do enum Java no backend
      'estagioFenologico': estagioFenologico.name.toUpperCase(),
      'nivelInfestacao': nivelInfestacao.name.toUpperCase(),
      'pragas': pragas,
      'amostragens': [for (final a in amostragens) a.toJson()],
      'observacoesTecnicas': observacoesTecnicas,
      'recomendacaoManejo': recomendacaoManejo,
      'latitude': latitude,
      'longitude': longitude,
      // O envio troca o caminho pelo conteúdo do arquivo.
      'fotoPathLocal': fotoPathLocal,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // MAPPERS
  // ---------------------------------------------------------------------------

  Map<String, dynamic> toMap() => {
        'id': id,
        'idRemote': idRemote,
        'fazendaId': fazendaId,
        'talhaoId': talhaoId,
        'estagioFenologico': estagioFenologico.name.toUpperCase(),
        'nivelInfestacao': nivelInfestacao.name.toUpperCase(),
        'pragas': jsonEncode(pragas),
        'observacoesTecnicas': observacoesTecnicas,
        'recomendacaoManejo': recomendacaoManejo,
        'statusSync': statusSync,
        'latitude': latitude,
        'longitude': longitude,
        'fotoPathLocal': fotoPathLocal,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'updatedAt': updatedAt.toUtc().toIso8601String(),
      };

  factory InspecaoLocal.fromMap(Map<String, dynamic> map) {
    List<String> parsedPragas = [];
    if (map['pragas'] is String) {
      final decoded = jsonDecode(map['pragas'] as String);
      if (decoded is List) {
        parsedPragas = decoded.cast<String>();
      }
    } else if (map['pragas'] is List) {
      parsedPragas = (map['pragas'] as List).cast<String>();
    }

    return InspecaoLocal(
      id: map['id'] as int?,
      idRemote: map['idRemote'] as int?,
      fazendaId: map['fazendaId'] as int,
      talhaoId: map['talhaoId'] as int,
      estagioFenologico: EstagioFenologico.fromString(
        map['estagioFenologico'] as String? ?? 'VEGETATIVO',
      ),
      nivelInfestacao: NivelInfestacao.fromString(
        map['nivelInfestacao'] as String? ?? 'AUSENTE',
      ),
      pragas: parsedPragas,
      observacoesTecnicas: map['observacoesTecnicas'] as String?,
      recomendacaoManejo: map['recomendacaoManejo'] as String?,
      statusSync: map['statusSync'] as String? ?? 'PENDING',
      latitude: map['latitude'] as String?,
      longitude: map['longitude'] as String?,
      fotoPathLocal: map['fotoPathLocal'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPERS DE NEGÓCIO
  // ---------------------------------------------------------------------------

  /// Retorna true se o nível de infestação exige ação imediata de controle.
  /// Critério agronômico: ALTO ou CRITICO = nível de ação atingido.
  bool get exigeAcaoImediata =>
      nivelInfestacao == NivelInfestacao.alto ||
      nivelInfestacao == NivelInfestacao.critico;

  /// Retorna true se tem coordenadas GPS válidas.
  bool get temGeolocalizacao => latitude != null && longitude != null;

  /// Retorna true se tem evidência fotográfica.
  bool get temFoto => fotoPathLocal != null && fotoPathLocal!.isNotEmpty;

  /// Texto de resumo para exibição no card da lista.
  String get resumoPragas {
    if (pragas.isEmpty) return 'Nenhuma praga registrada';
    if (pragas.length == 1) return pragas.first;
    return '${pragas.first} +${pragas.length - 1} outra(s)';
  }
}
