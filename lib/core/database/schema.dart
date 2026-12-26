import 'package:drift/drift.dart';

// ============================================================================
// ENTIDADES LOCAIS (Espelho do Backend)
// ============================================================================

class UsuariosLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get email => text().unique()();
  TextColumn get nome => text()();
  TextColumn get perfil =>
      text()(); // 'PRODUTOR', 'AGRÔNOMO', 'GESTOR', 'RTV', 'ENGENHEIRO'
  TextColumn get cpf => text().nullable()();
  TextColumn get telefone => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

/// Tabela local de Fazendas.
/// Espelha [FazendaLocal] (features/fazenda/model/fazenda_repository.dart).
class FazendasLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get localizacao => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get areaTotal => real().nullable()(); // em hectares
  IntColumn get produtorId =>
      integer().customConstraint('REFERENCES usuarios_local(id)')();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

/// Tabela local de Talhões.
/// Espelha [TalhaoLocal] (features/talhao/model/talhao_repository.dart).
class TalhoesLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fazendaId =>
      integer().customConstraint('REFERENCES fazendas_local(id)')();
  TextColumn get nome => text()();
  RealColumn get area => real().nullable()(); // em hectares
  TextColumn get culturaAtual => text().nullable()();
  TextColumn get status =>
      text().nullable()(); // 'ATIVO', 'INATIVO', 'PREPARACAO'
  RealColumn get umidadeSolo => real().nullable()();
  RealColumn get temperatura => real().nullable()();
  TextColumn get dataUltimoEvento => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

/// Safras de cada talhão; no máximo uma aberta por vez.
/// Espelha [SafraLocal] (features/safra/model/safra.dart).
class SafrasLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get talhaoId =>
      integer().customConstraint('REFERENCES talhoes_local(id)')();
  TextColumn get cultura => text()();
  TextColumn get cultivar => text().nullable()();

  /// Dias no formato AAAA-MM-DD, sem hora nem fuso.
  TextColumn get dataPlantio => text()();
  TextColumn get encerradaEm => text().nullable()();

  RealColumn get areaHa => real()();
  RealColumn get producaoKg => real().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

/// Tabela local de Eventos de Manejo.
/// Espelha [EventoLocal] (features/evento/model/evento_repository.dart).
class EventosManejosLocal extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get talhaoId =>
      integer().customConstraint('REFERENCES talhoes_local(id)')();
  TextColumn get tipo =>
      text()(); // 'PULVERIZACAO', 'ADUBACAO', 'IRRIGACAO', etc
  TextColumn get dataEvento => text()();
  TextColumn get descricao => text().nullable()();
  TextColumn get dados =>
      text().nullable()(); // JSON com dados específicos do evento
  TextColumn get status => text().withDefault(const Constant('PENDENTE'))();
  TextColumn get responsavel => text().nullable()();

  /// Gasto total, em reais.
  RealColumn get custo => real().nullable()();

  /// Null se foi registrado sem safra aberta.
  IntColumn get safraId => integer().nullable()();
  TextColumn get fotoUrl => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

// ============================================================================
// MÓDULO: INSPEÇÃO FITOSSANITÁRIA E CADERNO DE MONITORAMENTO
// ============================================================================

/// Tabela local de Inspeções de Campo (Laudo Técnico Fitossanitário).
///
/// Regra Local-First: O salvamento aqui acontece em < 10ms e libera o
/// agrônomo imediatamente. A sincronização com o servidor ocorre em
/// background via [SyncQueue] quando a conectividade for restaurada.
///
/// Campos agronômicos:
/// - [estagioFenologico]: ex. 'VEGETATIVO', 'FLORESCIMENTO', 'MATURACAO'
/// - [nivelInfestacao]: escala de 'AUSENTE' a 'CRITICO' para tomada de decisão
/// - [pragas]: JSON array com nomes das pragas/doenças detectadas
/// - [recomendacaoManejo]: prescrição técnica do agrônomo
/// - [fotoPathLocal]: caminho do arquivo de imagem no dispositivo
/// - [statusSync]: 'PENDING' | 'SYNCED' | 'ERROR' — controla ícone na lista
class InspecoesCampoLocal extends Table {
  /// ID local autoincrement — gerado pelo SQLite sem depender de internet
  IntColumn get id => integer().autoIncrement()();

  /// ID remoto do servidor — preenchido APÓS sincronização bem-sucedida
  IntColumn get idRemote => integer().nullable()();

  /// Referência à fazenda (requerida para hierarquia correta dos dados)
  IntColumn get fazendaId =>
      integer().customConstraint('REFERENCES fazendas_local(id)')();

  /// Referência ao talhão inspecionado
  IntColumn get talhaoId =>
      integer().customConstraint('REFERENCES talhoes_local(id)')();

  /// Estágio fenológico da cultura no momento da inspeção
  /// Valores: 'GERMINACAO' | 'VEGETATIVO' | 'FLORESCIMENTO' |
  ///          'ENCHIMENTO_GRAOS' | 'MATURACAO' | 'COLHEITA'
  TextColumn get estagioFenologico => text()();

  /// Nível de infestação/severidade detectado
  /// Valores: 'AUSENTE' | 'BAIXO' | 'MEDIO' | 'ALTO' | 'CRITICO'
  TextColumn get nivelInfestacao => text()();

  /// JSON array das pragas/doenças detectadas
  /// Ex: '["Ferrugem Asiática","Lagarta-do-Cartucho"]'
  TextColumn get pragas => text().withDefault(const Constant('[]'))();

  /// Observações técnicas livres do agrônomo
  TextColumn get observacoesTecnicas => text().nullable()();

  /// Prescrição técnica de manejo recomendada
  TextColumn get recomendacaoManejo => text().nullable()();

  /// Status de sincronização — exibido como ícone de nuvem na lista
  /// 'PENDING': aguardando sync | 'SYNCED': no servidor | 'ERROR': falhou
  TextColumn get statusSync => text().withDefault(const Constant('PENDING'))();

  /// Coordenadas GPS capturadas no campo (satélite, sem internet)
  TextColumn get latitude => text().nullable()();
  TextColumn get longitude => text().nullable()();

  /// Caminho local do arquivo de foto no dispositivo
  TextColumn get fotoPathLocal => text().nullable()();

  /// Caminho da foto na API; preenchido quando o laudo volta do servidor.
  TextColumn get fotoUrl => text().nullable()();

  /// Contagens por praga, em JSON; null se não houve amostragem.
  TextColumn get amostragens => text().nullable()();

  /// Null se foi registrado sem safra aberta.
  IntColumn get safraId => integer().nullable()();

  /// Engenheiro que assina o laudo, como o servidor informou.
  TextColumn get responsavelNome => text().nullable()();
  TextColumn get responsavelCrea => text().nullable()();

  /// Timestamps ISO 8601 UTC
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  String get tableName => 'inspecoes_campo_local';
}

// ============================================================================
// TABELAS DE CONTROLE DE SINCRONIZAÇÃO
// ============================================================================

class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType =>
      text()(); // 'usuario', 'fazenda', 'talhao', 'evento'
  TextColumn get entityIdLocal => text()(); // UUID ou ID local temporário
  IntColumn get entityIdRemote => integer().nullable()(); // ID real do servidor
  TextColumn get operation => text()(); // 'CREATE', 'UPDATE', 'DELETE'
  TextColumn get payload => text()(); // JSON serializado
  TextColumn get status => text().withDefault(const Constant(
      'PENDING'))(); // PENDING | IN_PROGRESS | SUCCESS | CONFLICT | ERROR
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  IntColumn get maxRetries => integer().withDefault(const Constant(3))();
  TextColumn get createdAt => text()();
  TextColumn get lastAttemptAt => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  TextColumn get checksum => text()(); // SHA-256 do payload
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get originDevice => text()(); // UUID do dispositivo

  @override
  String get tableName => 'sync_queue';
}

class SyncLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get syncId => text()(); // UUID da sessão
  TextColumn get startedAt => text()();
  TextColumn get finishedAt => text().nullable()();
  IntColumn get totalItems => integer().withDefault(const Constant(0))();
  IntColumn get success => integer().withDefault(const Constant(0))();
  IntColumn get conflicts => integer().withDefault(const Constant(0))();
  IntColumn get errors => integer().withDefault(const Constant(0))();
  TextColumn get status => text()(); // RUNNING | DONE | PARTIAL | FAILED

  @override
  String get tableName => 'sync_log';
}

class IdMapping extends Table {
  TextColumn get localUuid => text()();
  IntColumn get remoteId => integer()();
  TextColumn get entityType => text()(); // usuario | fazenda | talhao | evento
  TextColumn get syncedAt => text()();

  @override
  Set<Column> get primaryKey => {localUuid};

  @override
  String get tableName => 'id_mapping';
}

class SyncMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {key};

  @override
  String get tableName => 'sync_metadata';
}
