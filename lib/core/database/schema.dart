import 'package:drift/drift.dart';

// ============================================================================
// ENTIDADES LOCAIS (Espelho do Backend)
// ============================================================================

class UsuariosLocal extends Table {
  IntColumn get id => integer().primaryKey()();
  TextColumn get email => text().unique()();
  TextColumn get nome => text()();
  TextColumn get perfil => text()(); // 'PRODUTOR', 'AGRÔNOMO', 'GESTOR', 'RTV', 'ENGENHEIRO'
  TextColumn get cpf => text().unique()();
  TextColumn get telefone => text().nullable()();
  TextColumn get creatdAt => text()();
  TextColumn get updatedAt => text()();
}

class FazendasLocal extends Table {
  IntColumn get id => integer().primaryKey()();
  TextColumn get nome => text()();
  TextColumn get cnpj => text().unique()();
  IntColumn get produtorId => integer().customConstraint('REFERENCES usuarios_local(id)')();
  TextColumn get municipio => text()();
  TextColumn get estado => text()();
  TextColumn get areaTotal => text()(); // em hectares
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

class TalhoesLocal extends Table {
  IntColumn get id => integer().primaryKey()();
  TextColumn get nome => text()();
  IntColumn get fazendasId => integer().customConstraint('REFERENCES fazendas_local(id)')();
  TextColumn get area => text()(); // em hectares
  TextColumn get cultura => text()();
  TextColumn get dataPlantio => text().nullable()();
  TextColumn get status => text()(); // 'ATIVA', 'PLANEJADA', 'FINALIZADA'
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

class EventosManejosLocal extends Table {
  IntColumn get id => integer().primaryKey()();
  IntColumn get talhaoId => integer().customConstraint('REFERENCES talhoes_local(id)')();
  TextColumn get tipoEvento => text()(); // 'ADUBAÇÃO', 'IRRIGAÇÃO', 'PULVERIZAÇÃO', etc
  TextColumn get descricao => text().nullable()();
  TextColumn get dataEvento => text()();
  TextColumn get dataRegistro => text()();
  TextColumn get responsavel => text()();
  TextColumn get notas => text().nullable()();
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
  IntColumn get id => integer().primaryKey().autoIncrement()();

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
  TextColumn get statusSync =>
      text().withDefault(const Constant('PENDING'))();

  /// Coordenadas GPS capturadas no campo (satélite, sem internet)
  TextColumn get latitude => text().nullable()();
  TextColumn get longitude => text().nullable()();

  /// Caminho local do arquivo de foto no dispositivo
  TextColumn get fotoPathLocal => text().nullable()();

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
  IntColumn get id => integer().primaryKey().autoIncrement()();
  TextColumn get entityType => text()(); // 'usuario', 'fazenda', 'talhao', 'evento'
  TextColumn get entityIdLocal => text()(); // UUID ou ID local temporário
  IntColumn get entityIdRemote => integer().nullable()(); // ID real do servidor
  TextColumn get operation => text()(); // 'CREATE', 'UPDATE', 'DELETE'
  TextColumn get payload => text()(); // JSON serializado
  TextColumn get status => text().withDefault(const Constant('PENDING'))(); // PENDING | IN_PROGRESS | SUCCESS | CONFLICT | ERROR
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
  IntColumn get id => integer().primaryKey().autoIncrement()();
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
  TextColumn get localUuid => text().primaryKey()();
  IntColumn get remoteId => integer()();
  TextColumn get entityType => text()(); // usuario | fazenda | talhao | evento
  TextColumn get syncedAt => text()();
  
  @override
  String get tableName => 'id_mapping';
}

class SyncMetadata extends Table {
  TextColumn get key => text().primaryKey()();
  TextColumn get value => text()();
  TextColumn get updatedAt => text()();
  
  @override
  String get tableName => 'sync_metadata';
}
