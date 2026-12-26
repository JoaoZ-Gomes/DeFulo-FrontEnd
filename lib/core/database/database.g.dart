// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UsuariosLocalTable extends UsuariosLocal
    with TableInfo<$UsuariosLocalTable, UsuariosLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
      'nome', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _perfilMeta = const VerificationMeta('perfil');
  @override
  late final GeneratedColumn<String> perfil = GeneratedColumn<String>(
      'perfil', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cpfMeta = const VerificationMeta('cpf');
  @override
  late final GeneratedColumn<String> cpf = GeneratedColumn<String>(
      'cpf', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _telefoneMeta =
      const VerificationMeta('telefone');
  @override
  late final GeneratedColumn<String> telefone = GeneratedColumn<String>(
      'telefone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, email, nome, perfil, cpf, telefone, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios_local';
  @override
  VerificationContext validateIntegrity(Insertable<UsuariosLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
          _nomeMeta, nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta));
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('perfil')) {
      context.handle(_perfilMeta,
          perfil.isAcceptableOrUnknown(data['perfil']!, _perfilMeta));
    } else if (isInserting) {
      context.missing(_perfilMeta);
    }
    if (data.containsKey('cpf')) {
      context.handle(
          _cpfMeta, cpf.isAcceptableOrUnknown(data['cpf']!, _cpfMeta));
    }
    if (data.containsKey('telefone')) {
      context.handle(_telefoneMeta,
          telefone.isAcceptableOrUnknown(data['telefone']!, _telefoneMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsuariosLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsuariosLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      nome: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nome'])!,
      perfil: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}perfil'])!,
      cpf: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cpf']),
      telefone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}telefone']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $UsuariosLocalTable createAlias(String alias) {
    return $UsuariosLocalTable(attachedDatabase, alias);
  }
}

class UsuariosLocalData extends DataClass
    implements Insertable<UsuariosLocalData> {
  final int id;
  final String email;
  final String nome;
  final String perfil;
  final String? cpf;
  final String? telefone;
  final String createdAt;
  final String updatedAt;
  const UsuariosLocalData(
      {required this.id,
      required this.email,
      required this.nome,
      required this.perfil,
      this.cpf,
      this.telefone,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['email'] = Variable<String>(email);
    map['nome'] = Variable<String>(nome);
    map['perfil'] = Variable<String>(perfil);
    if (!nullToAbsent || cpf != null) {
      map['cpf'] = Variable<String>(cpf);
    }
    if (!nullToAbsent || telefone != null) {
      map['telefone'] = Variable<String>(telefone);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  UsuariosLocalCompanion toCompanion(bool nullToAbsent) {
    return UsuariosLocalCompanion(
      id: Value(id),
      email: Value(email),
      nome: Value(nome),
      perfil: Value(perfil),
      cpf: cpf == null && nullToAbsent ? const Value.absent() : Value(cpf),
      telefone: telefone == null && nullToAbsent
          ? const Value.absent()
          : Value(telefone),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UsuariosLocalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsuariosLocalData(
      id: serializer.fromJson<int>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      nome: serializer.fromJson<String>(json['nome']),
      perfil: serializer.fromJson<String>(json['perfil']),
      cpf: serializer.fromJson<String?>(json['cpf']),
      telefone: serializer.fromJson<String?>(json['telefone']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'email': serializer.toJson<String>(email),
      'nome': serializer.toJson<String>(nome),
      'perfil': serializer.toJson<String>(perfil),
      'cpf': serializer.toJson<String?>(cpf),
      'telefone': serializer.toJson<String?>(telefone),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  UsuariosLocalData copyWith(
          {int? id,
          String? email,
          String? nome,
          String? perfil,
          Value<String?> cpf = const Value.absent(),
          Value<String?> telefone = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      UsuariosLocalData(
        id: id ?? this.id,
        email: email ?? this.email,
        nome: nome ?? this.nome,
        perfil: perfil ?? this.perfil,
        cpf: cpf.present ? cpf.value : this.cpf,
        telefone: telefone.present ? telefone.value : this.telefone,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UsuariosLocalData copyWithCompanion(UsuariosLocalCompanion data) {
    return UsuariosLocalData(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      nome: data.nome.present ? data.nome.value : this.nome,
      perfil: data.perfil.present ? data.perfil.value : this.perfil,
      cpf: data.cpf.present ? data.cpf.value : this.cpf,
      telefone: data.telefone.present ? data.telefone.value : this.telefone,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosLocalData(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('nome: $nome, ')
          ..write('perfil: $perfil, ')
          ..write('cpf: $cpf, ')
          ..write('telefone: $telefone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, email, nome, perfil, cpf, telefone, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsuariosLocalData &&
          other.id == this.id &&
          other.email == this.email &&
          other.nome == this.nome &&
          other.perfil == this.perfil &&
          other.cpf == this.cpf &&
          other.telefone == this.telefone &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UsuariosLocalCompanion extends UpdateCompanion<UsuariosLocalData> {
  final Value<int> id;
  final Value<String> email;
  final Value<String> nome;
  final Value<String> perfil;
  final Value<String?> cpf;
  final Value<String?> telefone;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const UsuariosLocalCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.nome = const Value.absent(),
    this.perfil = const Value.absent(),
    this.cpf = const Value.absent(),
    this.telefone = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  UsuariosLocalCompanion.insert({
    this.id = const Value.absent(),
    required String email,
    required String nome,
    required String perfil,
    this.cpf = const Value.absent(),
    this.telefone = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  })  : email = Value(email),
        nome = Value(nome),
        perfil = Value(perfil),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<UsuariosLocalData> custom({
    Expression<int>? id,
    Expression<String>? email,
    Expression<String>? nome,
    Expression<String>? perfil,
    Expression<String>? cpf,
    Expression<String>? telefone,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (nome != null) 'nome': nome,
      if (perfil != null) 'perfil': perfil,
      if (cpf != null) 'cpf': cpf,
      if (telefone != null) 'telefone': telefone,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  UsuariosLocalCompanion copyWith(
      {Value<int>? id,
      Value<String>? email,
      Value<String>? nome,
      Value<String>? perfil,
      Value<String?>? cpf,
      Value<String?>? telefone,
      Value<String>? createdAt,
      Value<String>? updatedAt}) {
    return UsuariosLocalCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      nome: nome ?? this.nome,
      perfil: perfil ?? this.perfil,
      cpf: cpf ?? this.cpf,
      telefone: telefone ?? this.telefone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (perfil.present) {
      map['perfil'] = Variable<String>(perfil.value);
    }
    if (cpf.present) {
      map['cpf'] = Variable<String>(cpf.value);
    }
    if (telefone.present) {
      map['telefone'] = Variable<String>(telefone.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosLocalCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('nome: $nome, ')
          ..write('perfil: $perfil, ')
          ..write('cpf: $cpf, ')
          ..write('telefone: $telefone, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FazendasLocalTable extends FazendasLocal
    with TableInfo<$FazendasLocalTable, FazendasLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FazendasLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
      'nome', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localizacaoMeta =
      const VerificationMeta('localizacao');
  @override
  late final GeneratedColumn<String> localizacao = GeneratedColumn<String>(
      'localizacao', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _areaTotalMeta =
      const VerificationMeta('areaTotal');
  @override
  late final GeneratedColumn<double> areaTotal = GeneratedColumn<double>(
      'area_total', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _produtorIdMeta =
      const VerificationMeta('produtorId');
  @override
  late final GeneratedColumn<int> produtorId = GeneratedColumn<int>(
      'produtor_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'REFERENCES usuarios_local(id)');
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nome,
        localizacao,
        latitude,
        longitude,
        areaTotal,
        produtorId,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fazendas_local';
  @override
  VerificationContext validateIntegrity(Insertable<FazendasLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
          _nomeMeta, nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta));
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('localizacao')) {
      context.handle(
          _localizacaoMeta,
          localizacao.isAcceptableOrUnknown(
              data['localizacao']!, _localizacaoMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('area_total')) {
      context.handle(_areaTotalMeta,
          areaTotal.isAcceptableOrUnknown(data['area_total']!, _areaTotalMeta));
    }
    if (data.containsKey('produtor_id')) {
      context.handle(
          _produtorIdMeta,
          produtorId.isAcceptableOrUnknown(
              data['produtor_id']!, _produtorIdMeta));
    } else if (isInserting) {
      context.missing(_produtorIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FazendasLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FazendasLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      nome: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nome'])!,
      localizacao: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}localizacao']),
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude']),
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude']),
      areaTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}area_total']),
      produtorId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}produtor_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $FazendasLocalTable createAlias(String alias) {
    return $FazendasLocalTable(attachedDatabase, alias);
  }
}

class FazendasLocalData extends DataClass
    implements Insertable<FazendasLocalData> {
  final int id;
  final String nome;
  final String? localizacao;
  final double? latitude;
  final double? longitude;
  final double? areaTotal;
  final int produtorId;
  final String createdAt;
  final String updatedAt;
  const FazendasLocalData(
      {required this.id,
      required this.nome,
      this.localizacao,
      this.latitude,
      this.longitude,
      this.areaTotal,
      required this.produtorId,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || localizacao != null) {
      map['localizacao'] = Variable<String>(localizacao);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || areaTotal != null) {
      map['area_total'] = Variable<double>(areaTotal);
    }
    map['produtor_id'] = Variable<int>(produtorId);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  FazendasLocalCompanion toCompanion(bool nullToAbsent) {
    return FazendasLocalCompanion(
      id: Value(id),
      nome: Value(nome),
      localizacao: localizacao == null && nullToAbsent
          ? const Value.absent()
          : Value(localizacao),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      areaTotal: areaTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(areaTotal),
      produtorId: Value(produtorId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory FazendasLocalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FazendasLocalData(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      localizacao: serializer.fromJson<String?>(json['localizacao']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      areaTotal: serializer.fromJson<double?>(json['areaTotal']),
      produtorId: serializer.fromJson<int>(json['produtorId']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'localizacao': serializer.toJson<String?>(localizacao),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'areaTotal': serializer.toJson<double?>(areaTotal),
      'produtorId': serializer.toJson<int>(produtorId),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  FazendasLocalData copyWith(
          {int? id,
          String? nome,
          Value<String?> localizacao = const Value.absent(),
          Value<double?> latitude = const Value.absent(),
          Value<double?> longitude = const Value.absent(),
          Value<double?> areaTotal = const Value.absent(),
          int? produtorId,
          String? createdAt,
          String? updatedAt}) =>
      FazendasLocalData(
        id: id ?? this.id,
        nome: nome ?? this.nome,
        localizacao: localizacao.present ? localizacao.value : this.localizacao,
        latitude: latitude.present ? latitude.value : this.latitude,
        longitude: longitude.present ? longitude.value : this.longitude,
        areaTotal: areaTotal.present ? areaTotal.value : this.areaTotal,
        produtorId: produtorId ?? this.produtorId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  FazendasLocalData copyWithCompanion(FazendasLocalCompanion data) {
    return FazendasLocalData(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      localizacao:
          data.localizacao.present ? data.localizacao.value : this.localizacao,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      areaTotal: data.areaTotal.present ? data.areaTotal.value : this.areaTotal,
      produtorId:
          data.produtorId.present ? data.produtorId.value : this.produtorId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FazendasLocalData(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('localizacao: $localizacao, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('areaTotal: $areaTotal, ')
          ..write('produtorId: $produtorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, localizacao, latitude, longitude,
      areaTotal, produtorId, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FazendasLocalData &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.localizacao == this.localizacao &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.areaTotal == this.areaTotal &&
          other.produtorId == this.produtorId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class FazendasLocalCompanion extends UpdateCompanion<FazendasLocalData> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String?> localizacao;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> areaTotal;
  final Value<int> produtorId;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const FazendasLocalCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.localizacao = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.areaTotal = const Value.absent(),
    this.produtorId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  FazendasLocalCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    this.localizacao = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.areaTotal = const Value.absent(),
    required int produtorId,
    required String createdAt,
    required String updatedAt,
  })  : nome = Value(nome),
        produtorId = Value(produtorId),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<FazendasLocalData> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? localizacao,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? areaTotal,
    Expression<int>? produtorId,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (localizacao != null) 'localizacao': localizacao,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (areaTotal != null) 'area_total': areaTotal,
      if (produtorId != null) 'produtor_id': produtorId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  FazendasLocalCompanion copyWith(
      {Value<int>? id,
      Value<String>? nome,
      Value<String?>? localizacao,
      Value<double?>? latitude,
      Value<double?>? longitude,
      Value<double?>? areaTotal,
      Value<int>? produtorId,
      Value<String>? createdAt,
      Value<String>? updatedAt}) {
    return FazendasLocalCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      localizacao: localizacao ?? this.localizacao,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      areaTotal: areaTotal ?? this.areaTotal,
      produtorId: produtorId ?? this.produtorId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (localizacao.present) {
      map['localizacao'] = Variable<String>(localizacao.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (areaTotal.present) {
      map['area_total'] = Variable<double>(areaTotal.value);
    }
    if (produtorId.present) {
      map['produtor_id'] = Variable<int>(produtorId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FazendasLocalCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('localizacao: $localizacao, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('areaTotal: $areaTotal, ')
          ..write('produtorId: $produtorId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TalhoesLocalTable extends TalhoesLocal
    with TableInfo<$TalhoesLocalTable, TalhoesLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TalhoesLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _fazendaIdMeta =
      const VerificationMeta('fazendaId');
  @override
  late final GeneratedColumn<int> fazendaId = GeneratedColumn<int>(
      'fazenda_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'REFERENCES fazendas_local(id)');
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
      'nome', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _areaMeta = const VerificationMeta('area');
  @override
  late final GeneratedColumn<double> area = GeneratedColumn<double>(
      'area', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _culturaAtualMeta =
      const VerificationMeta('culturaAtual');
  @override
  late final GeneratedColumn<String> culturaAtual = GeneratedColumn<String>(
      'cultura_atual', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _umidadeSoloMeta =
      const VerificationMeta('umidadeSolo');
  @override
  late final GeneratedColumn<double> umidadeSolo = GeneratedColumn<double>(
      'umidade_solo', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _temperaturaMeta =
      const VerificationMeta('temperatura');
  @override
  late final GeneratedColumn<double> temperatura = GeneratedColumn<double>(
      'temperatura', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _dataUltimoEventoMeta =
      const VerificationMeta('dataUltimoEvento');
  @override
  late final GeneratedColumn<String> dataUltimoEvento = GeneratedColumn<String>(
      'data_ultimo_evento', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        fazendaId,
        nome,
        area,
        culturaAtual,
        status,
        umidadeSolo,
        temperatura,
        dataUltimoEvento,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'talhoes_local';
  @override
  VerificationContext validateIntegrity(Insertable<TalhoesLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fazenda_id')) {
      context.handle(_fazendaIdMeta,
          fazendaId.isAcceptableOrUnknown(data['fazenda_id']!, _fazendaIdMeta));
    } else if (isInserting) {
      context.missing(_fazendaIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
          _nomeMeta, nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta));
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('area')) {
      context.handle(
          _areaMeta, area.isAcceptableOrUnknown(data['area']!, _areaMeta));
    }
    if (data.containsKey('cultura_atual')) {
      context.handle(
          _culturaAtualMeta,
          culturaAtual.isAcceptableOrUnknown(
              data['cultura_atual']!, _culturaAtualMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('umidade_solo')) {
      context.handle(
          _umidadeSoloMeta,
          umidadeSolo.isAcceptableOrUnknown(
              data['umidade_solo']!, _umidadeSoloMeta));
    }
    if (data.containsKey('temperatura')) {
      context.handle(
          _temperaturaMeta,
          temperatura.isAcceptableOrUnknown(
              data['temperatura']!, _temperaturaMeta));
    }
    if (data.containsKey('data_ultimo_evento')) {
      context.handle(
          _dataUltimoEventoMeta,
          dataUltimoEvento.isAcceptableOrUnknown(
              data['data_ultimo_evento']!, _dataUltimoEventoMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TalhoesLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TalhoesLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      fazendaId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fazenda_id'])!,
      nome: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nome'])!,
      area: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}area']),
      culturaAtual: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cultura_atual']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status']),
      umidadeSolo: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}umidade_solo']),
      temperatura: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}temperatura']),
      dataUltimoEvento: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}data_ultimo_evento']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $TalhoesLocalTable createAlias(String alias) {
    return $TalhoesLocalTable(attachedDatabase, alias);
  }
}

class TalhoesLocalData extends DataClass
    implements Insertable<TalhoesLocalData> {
  final int id;
  final int fazendaId;
  final String nome;
  final double? area;
  final String? culturaAtual;
  final String? status;
  final double? umidadeSolo;
  final double? temperatura;
  final String? dataUltimoEvento;
  final String createdAt;
  final String updatedAt;
  const TalhoesLocalData(
      {required this.id,
      required this.fazendaId,
      required this.nome,
      this.area,
      this.culturaAtual,
      this.status,
      this.umidadeSolo,
      this.temperatura,
      this.dataUltimoEvento,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fazenda_id'] = Variable<int>(fazendaId);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || area != null) {
      map['area'] = Variable<double>(area);
    }
    if (!nullToAbsent || culturaAtual != null) {
      map['cultura_atual'] = Variable<String>(culturaAtual);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || umidadeSolo != null) {
      map['umidade_solo'] = Variable<double>(umidadeSolo);
    }
    if (!nullToAbsent || temperatura != null) {
      map['temperatura'] = Variable<double>(temperatura);
    }
    if (!nullToAbsent || dataUltimoEvento != null) {
      map['data_ultimo_evento'] = Variable<String>(dataUltimoEvento);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  TalhoesLocalCompanion toCompanion(bool nullToAbsent) {
    return TalhoesLocalCompanion(
      id: Value(id),
      fazendaId: Value(fazendaId),
      nome: Value(nome),
      area: area == null && nullToAbsent ? const Value.absent() : Value(area),
      culturaAtual: culturaAtual == null && nullToAbsent
          ? const Value.absent()
          : Value(culturaAtual),
      status:
          status == null && nullToAbsent ? const Value.absent() : Value(status),
      umidadeSolo: umidadeSolo == null && nullToAbsent
          ? const Value.absent()
          : Value(umidadeSolo),
      temperatura: temperatura == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatura),
      dataUltimoEvento: dataUltimoEvento == null && nullToAbsent
          ? const Value.absent()
          : Value(dataUltimoEvento),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TalhoesLocalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TalhoesLocalData(
      id: serializer.fromJson<int>(json['id']),
      fazendaId: serializer.fromJson<int>(json['fazendaId']),
      nome: serializer.fromJson<String>(json['nome']),
      area: serializer.fromJson<double?>(json['area']),
      culturaAtual: serializer.fromJson<String?>(json['culturaAtual']),
      status: serializer.fromJson<String?>(json['status']),
      umidadeSolo: serializer.fromJson<double?>(json['umidadeSolo']),
      temperatura: serializer.fromJson<double?>(json['temperatura']),
      dataUltimoEvento: serializer.fromJson<String?>(json['dataUltimoEvento']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fazendaId': serializer.toJson<int>(fazendaId),
      'nome': serializer.toJson<String>(nome),
      'area': serializer.toJson<double?>(area),
      'culturaAtual': serializer.toJson<String?>(culturaAtual),
      'status': serializer.toJson<String?>(status),
      'umidadeSolo': serializer.toJson<double?>(umidadeSolo),
      'temperatura': serializer.toJson<double?>(temperatura),
      'dataUltimoEvento': serializer.toJson<String?>(dataUltimoEvento),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  TalhoesLocalData copyWith(
          {int? id,
          int? fazendaId,
          String? nome,
          Value<double?> area = const Value.absent(),
          Value<String?> culturaAtual = const Value.absent(),
          Value<String?> status = const Value.absent(),
          Value<double?> umidadeSolo = const Value.absent(),
          Value<double?> temperatura = const Value.absent(),
          Value<String?> dataUltimoEvento = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      TalhoesLocalData(
        id: id ?? this.id,
        fazendaId: fazendaId ?? this.fazendaId,
        nome: nome ?? this.nome,
        area: area.present ? area.value : this.area,
        culturaAtual:
            culturaAtual.present ? culturaAtual.value : this.culturaAtual,
        status: status.present ? status.value : this.status,
        umidadeSolo: umidadeSolo.present ? umidadeSolo.value : this.umidadeSolo,
        temperatura: temperatura.present ? temperatura.value : this.temperatura,
        dataUltimoEvento: dataUltimoEvento.present
            ? dataUltimoEvento.value
            : this.dataUltimoEvento,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  TalhoesLocalData copyWithCompanion(TalhoesLocalCompanion data) {
    return TalhoesLocalData(
      id: data.id.present ? data.id.value : this.id,
      fazendaId: data.fazendaId.present ? data.fazendaId.value : this.fazendaId,
      nome: data.nome.present ? data.nome.value : this.nome,
      area: data.area.present ? data.area.value : this.area,
      culturaAtual: data.culturaAtual.present
          ? data.culturaAtual.value
          : this.culturaAtual,
      status: data.status.present ? data.status.value : this.status,
      umidadeSolo:
          data.umidadeSolo.present ? data.umidadeSolo.value : this.umidadeSolo,
      temperatura:
          data.temperatura.present ? data.temperatura.value : this.temperatura,
      dataUltimoEvento: data.dataUltimoEvento.present
          ? data.dataUltimoEvento.value
          : this.dataUltimoEvento,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TalhoesLocalData(')
          ..write('id: $id, ')
          ..write('fazendaId: $fazendaId, ')
          ..write('nome: $nome, ')
          ..write('area: $area, ')
          ..write('culturaAtual: $culturaAtual, ')
          ..write('status: $status, ')
          ..write('umidadeSolo: $umidadeSolo, ')
          ..write('temperatura: $temperatura, ')
          ..write('dataUltimoEvento: $dataUltimoEvento, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fazendaId, nome, area, culturaAtual,
      status, umidadeSolo, temperatura, dataUltimoEvento, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TalhoesLocalData &&
          other.id == this.id &&
          other.fazendaId == this.fazendaId &&
          other.nome == this.nome &&
          other.area == this.area &&
          other.culturaAtual == this.culturaAtual &&
          other.status == this.status &&
          other.umidadeSolo == this.umidadeSolo &&
          other.temperatura == this.temperatura &&
          other.dataUltimoEvento == this.dataUltimoEvento &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TalhoesLocalCompanion extends UpdateCompanion<TalhoesLocalData> {
  final Value<int> id;
  final Value<int> fazendaId;
  final Value<String> nome;
  final Value<double?> area;
  final Value<String?> culturaAtual;
  final Value<String?> status;
  final Value<double?> umidadeSolo;
  final Value<double?> temperatura;
  final Value<String?> dataUltimoEvento;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const TalhoesLocalCompanion({
    this.id = const Value.absent(),
    this.fazendaId = const Value.absent(),
    this.nome = const Value.absent(),
    this.area = const Value.absent(),
    this.culturaAtual = const Value.absent(),
    this.status = const Value.absent(),
    this.umidadeSolo = const Value.absent(),
    this.temperatura = const Value.absent(),
    this.dataUltimoEvento = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TalhoesLocalCompanion.insert({
    this.id = const Value.absent(),
    required int fazendaId,
    required String nome,
    this.area = const Value.absent(),
    this.culturaAtual = const Value.absent(),
    this.status = const Value.absent(),
    this.umidadeSolo = const Value.absent(),
    this.temperatura = const Value.absent(),
    this.dataUltimoEvento = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  })  : fazendaId = Value(fazendaId),
        nome = Value(nome),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<TalhoesLocalData> custom({
    Expression<int>? id,
    Expression<int>? fazendaId,
    Expression<String>? nome,
    Expression<double>? area,
    Expression<String>? culturaAtual,
    Expression<String>? status,
    Expression<double>? umidadeSolo,
    Expression<double>? temperatura,
    Expression<String>? dataUltimoEvento,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fazendaId != null) 'fazenda_id': fazendaId,
      if (nome != null) 'nome': nome,
      if (area != null) 'area': area,
      if (culturaAtual != null) 'cultura_atual': culturaAtual,
      if (status != null) 'status': status,
      if (umidadeSolo != null) 'umidade_solo': umidadeSolo,
      if (temperatura != null) 'temperatura': temperatura,
      if (dataUltimoEvento != null) 'data_ultimo_evento': dataUltimoEvento,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TalhoesLocalCompanion copyWith(
      {Value<int>? id,
      Value<int>? fazendaId,
      Value<String>? nome,
      Value<double?>? area,
      Value<String?>? culturaAtual,
      Value<String?>? status,
      Value<double?>? umidadeSolo,
      Value<double?>? temperatura,
      Value<String?>? dataUltimoEvento,
      Value<String>? createdAt,
      Value<String>? updatedAt}) {
    return TalhoesLocalCompanion(
      id: id ?? this.id,
      fazendaId: fazendaId ?? this.fazendaId,
      nome: nome ?? this.nome,
      area: area ?? this.area,
      culturaAtual: culturaAtual ?? this.culturaAtual,
      status: status ?? this.status,
      umidadeSolo: umidadeSolo ?? this.umidadeSolo,
      temperatura: temperatura ?? this.temperatura,
      dataUltimoEvento: dataUltimoEvento ?? this.dataUltimoEvento,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fazendaId.present) {
      map['fazenda_id'] = Variable<int>(fazendaId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (area.present) {
      map['area'] = Variable<double>(area.value);
    }
    if (culturaAtual.present) {
      map['cultura_atual'] = Variable<String>(culturaAtual.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (umidadeSolo.present) {
      map['umidade_solo'] = Variable<double>(umidadeSolo.value);
    }
    if (temperatura.present) {
      map['temperatura'] = Variable<double>(temperatura.value);
    }
    if (dataUltimoEvento.present) {
      map['data_ultimo_evento'] = Variable<String>(dataUltimoEvento.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TalhoesLocalCompanion(')
          ..write('id: $id, ')
          ..write('fazendaId: $fazendaId, ')
          ..write('nome: $nome, ')
          ..write('area: $area, ')
          ..write('culturaAtual: $culturaAtual, ')
          ..write('status: $status, ')
          ..write('umidadeSolo: $umidadeSolo, ')
          ..write('temperatura: $temperatura, ')
          ..write('dataUltimoEvento: $dataUltimoEvento, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SafrasLocalTable extends SafrasLocal
    with TableInfo<$SafrasLocalTable, SafrasLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SafrasLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _talhaoIdMeta =
      const VerificationMeta('talhaoId');
  @override
  late final GeneratedColumn<int> talhaoId = GeneratedColumn<int>(
      'talhao_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'REFERENCES talhoes_local(id)');
  static const VerificationMeta _culturaMeta =
      const VerificationMeta('cultura');
  @override
  late final GeneratedColumn<String> cultura = GeneratedColumn<String>(
      'cultura', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cultivarMeta =
      const VerificationMeta('cultivar');
  @override
  late final GeneratedColumn<String> cultivar = GeneratedColumn<String>(
      'cultivar', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dataPlantioMeta =
      const VerificationMeta('dataPlantio');
  @override
  late final GeneratedColumn<String> dataPlantio = GeneratedColumn<String>(
      'data_plantio', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _encerradaEmMeta =
      const VerificationMeta('encerradaEm');
  @override
  late final GeneratedColumn<String> encerradaEm = GeneratedColumn<String>(
      'encerrada_em', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _areaHaMeta = const VerificationMeta('areaHa');
  @override
  late final GeneratedColumn<double> areaHa = GeneratedColumn<double>(
      'area_ha', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _producaoKgMeta =
      const VerificationMeta('producaoKg');
  @override
  late final GeneratedColumn<double> producaoKg = GeneratedColumn<double>(
      'producao_kg', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        talhaoId,
        cultura,
        cultivar,
        dataPlantio,
        encerradaEm,
        areaHa,
        producaoKg,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'safras_local';
  @override
  VerificationContext validateIntegrity(Insertable<SafrasLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('talhao_id')) {
      context.handle(_talhaoIdMeta,
          talhaoId.isAcceptableOrUnknown(data['talhao_id']!, _talhaoIdMeta));
    } else if (isInserting) {
      context.missing(_talhaoIdMeta);
    }
    if (data.containsKey('cultura')) {
      context.handle(_culturaMeta,
          cultura.isAcceptableOrUnknown(data['cultura']!, _culturaMeta));
    } else if (isInserting) {
      context.missing(_culturaMeta);
    }
    if (data.containsKey('cultivar')) {
      context.handle(_cultivarMeta,
          cultivar.isAcceptableOrUnknown(data['cultivar']!, _cultivarMeta));
    }
    if (data.containsKey('data_plantio')) {
      context.handle(
          _dataPlantioMeta,
          dataPlantio.isAcceptableOrUnknown(
              data['data_plantio']!, _dataPlantioMeta));
    } else if (isInserting) {
      context.missing(_dataPlantioMeta);
    }
    if (data.containsKey('encerrada_em')) {
      context.handle(
          _encerradaEmMeta,
          encerradaEm.isAcceptableOrUnknown(
              data['encerrada_em']!, _encerradaEmMeta));
    }
    if (data.containsKey('area_ha')) {
      context.handle(_areaHaMeta,
          areaHa.isAcceptableOrUnknown(data['area_ha']!, _areaHaMeta));
    } else if (isInserting) {
      context.missing(_areaHaMeta);
    }
    if (data.containsKey('producao_kg')) {
      context.handle(
          _producaoKgMeta,
          producaoKg.isAcceptableOrUnknown(
              data['producao_kg']!, _producaoKgMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SafrasLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SafrasLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      talhaoId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}talhao_id'])!,
      cultura: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cultura'])!,
      cultivar: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cultivar']),
      dataPlantio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data_plantio'])!,
      encerradaEm: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}encerrada_em']),
      areaHa: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}area_ha'])!,
      producaoKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}producao_kg']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SafrasLocalTable createAlias(String alias) {
    return $SafrasLocalTable(attachedDatabase, alias);
  }
}

class SafrasLocalData extends DataClass implements Insertable<SafrasLocalData> {
  final int id;
  final int talhaoId;
  final String cultura;
  final String? cultivar;

  /// Dias no formato AAAA-MM-DD, sem hora nem fuso.
  final String dataPlantio;
  final String? encerradaEm;
  final double areaHa;
  final double? producaoKg;
  final String createdAt;
  final String updatedAt;
  const SafrasLocalData(
      {required this.id,
      required this.talhaoId,
      required this.cultura,
      this.cultivar,
      required this.dataPlantio,
      this.encerradaEm,
      required this.areaHa,
      this.producaoKg,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['talhao_id'] = Variable<int>(talhaoId);
    map['cultura'] = Variable<String>(cultura);
    if (!nullToAbsent || cultivar != null) {
      map['cultivar'] = Variable<String>(cultivar);
    }
    map['data_plantio'] = Variable<String>(dataPlantio);
    if (!nullToAbsent || encerradaEm != null) {
      map['encerrada_em'] = Variable<String>(encerradaEm);
    }
    map['area_ha'] = Variable<double>(areaHa);
    if (!nullToAbsent || producaoKg != null) {
      map['producao_kg'] = Variable<double>(producaoKg);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  SafrasLocalCompanion toCompanion(bool nullToAbsent) {
    return SafrasLocalCompanion(
      id: Value(id),
      talhaoId: Value(talhaoId),
      cultura: Value(cultura),
      cultivar: cultivar == null && nullToAbsent
          ? const Value.absent()
          : Value(cultivar),
      dataPlantio: Value(dataPlantio),
      encerradaEm: encerradaEm == null && nullToAbsent
          ? const Value.absent()
          : Value(encerradaEm),
      areaHa: Value(areaHa),
      producaoKg: producaoKg == null && nullToAbsent
          ? const Value.absent()
          : Value(producaoKg),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SafrasLocalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SafrasLocalData(
      id: serializer.fromJson<int>(json['id']),
      talhaoId: serializer.fromJson<int>(json['talhaoId']),
      cultura: serializer.fromJson<String>(json['cultura']),
      cultivar: serializer.fromJson<String?>(json['cultivar']),
      dataPlantio: serializer.fromJson<String>(json['dataPlantio']),
      encerradaEm: serializer.fromJson<String?>(json['encerradaEm']),
      areaHa: serializer.fromJson<double>(json['areaHa']),
      producaoKg: serializer.fromJson<double?>(json['producaoKg']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'talhaoId': serializer.toJson<int>(talhaoId),
      'cultura': serializer.toJson<String>(cultura),
      'cultivar': serializer.toJson<String?>(cultivar),
      'dataPlantio': serializer.toJson<String>(dataPlantio),
      'encerradaEm': serializer.toJson<String?>(encerradaEm),
      'areaHa': serializer.toJson<double>(areaHa),
      'producaoKg': serializer.toJson<double?>(producaoKg),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  SafrasLocalData copyWith(
          {int? id,
          int? talhaoId,
          String? cultura,
          Value<String?> cultivar = const Value.absent(),
          String? dataPlantio,
          Value<String?> encerradaEm = const Value.absent(),
          double? areaHa,
          Value<double?> producaoKg = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      SafrasLocalData(
        id: id ?? this.id,
        talhaoId: talhaoId ?? this.talhaoId,
        cultura: cultura ?? this.cultura,
        cultivar: cultivar.present ? cultivar.value : this.cultivar,
        dataPlantio: dataPlantio ?? this.dataPlantio,
        encerradaEm: encerradaEm.present ? encerradaEm.value : this.encerradaEm,
        areaHa: areaHa ?? this.areaHa,
        producaoKg: producaoKg.present ? producaoKg.value : this.producaoKg,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SafrasLocalData copyWithCompanion(SafrasLocalCompanion data) {
    return SafrasLocalData(
      id: data.id.present ? data.id.value : this.id,
      talhaoId: data.talhaoId.present ? data.talhaoId.value : this.talhaoId,
      cultura: data.cultura.present ? data.cultura.value : this.cultura,
      cultivar: data.cultivar.present ? data.cultivar.value : this.cultivar,
      dataPlantio:
          data.dataPlantio.present ? data.dataPlantio.value : this.dataPlantio,
      encerradaEm:
          data.encerradaEm.present ? data.encerradaEm.value : this.encerradaEm,
      areaHa: data.areaHa.present ? data.areaHa.value : this.areaHa,
      producaoKg:
          data.producaoKg.present ? data.producaoKg.value : this.producaoKg,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SafrasLocalData(')
          ..write('id: $id, ')
          ..write('talhaoId: $talhaoId, ')
          ..write('cultura: $cultura, ')
          ..write('cultivar: $cultivar, ')
          ..write('dataPlantio: $dataPlantio, ')
          ..write('encerradaEm: $encerradaEm, ')
          ..write('areaHa: $areaHa, ')
          ..write('producaoKg: $producaoKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, talhaoId, cultura, cultivar, dataPlantio,
      encerradaEm, areaHa, producaoKg, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SafrasLocalData &&
          other.id == this.id &&
          other.talhaoId == this.talhaoId &&
          other.cultura == this.cultura &&
          other.cultivar == this.cultivar &&
          other.dataPlantio == this.dataPlantio &&
          other.encerradaEm == this.encerradaEm &&
          other.areaHa == this.areaHa &&
          other.producaoKg == this.producaoKg &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SafrasLocalCompanion extends UpdateCompanion<SafrasLocalData> {
  final Value<int> id;
  final Value<int> talhaoId;
  final Value<String> cultura;
  final Value<String?> cultivar;
  final Value<String> dataPlantio;
  final Value<String?> encerradaEm;
  final Value<double> areaHa;
  final Value<double?> producaoKg;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const SafrasLocalCompanion({
    this.id = const Value.absent(),
    this.talhaoId = const Value.absent(),
    this.cultura = const Value.absent(),
    this.cultivar = const Value.absent(),
    this.dataPlantio = const Value.absent(),
    this.encerradaEm = const Value.absent(),
    this.areaHa = const Value.absent(),
    this.producaoKg = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SafrasLocalCompanion.insert({
    this.id = const Value.absent(),
    required int talhaoId,
    required String cultura,
    this.cultivar = const Value.absent(),
    required String dataPlantio,
    this.encerradaEm = const Value.absent(),
    required double areaHa,
    this.producaoKg = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  })  : talhaoId = Value(talhaoId),
        cultura = Value(cultura),
        dataPlantio = Value(dataPlantio),
        areaHa = Value(areaHa),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<SafrasLocalData> custom({
    Expression<int>? id,
    Expression<int>? talhaoId,
    Expression<String>? cultura,
    Expression<String>? cultivar,
    Expression<String>? dataPlantio,
    Expression<String>? encerradaEm,
    Expression<double>? areaHa,
    Expression<double>? producaoKg,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (talhaoId != null) 'talhao_id': talhaoId,
      if (cultura != null) 'cultura': cultura,
      if (cultivar != null) 'cultivar': cultivar,
      if (dataPlantio != null) 'data_plantio': dataPlantio,
      if (encerradaEm != null) 'encerrada_em': encerradaEm,
      if (areaHa != null) 'area_ha': areaHa,
      if (producaoKg != null) 'producao_kg': producaoKg,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SafrasLocalCompanion copyWith(
      {Value<int>? id,
      Value<int>? talhaoId,
      Value<String>? cultura,
      Value<String?>? cultivar,
      Value<String>? dataPlantio,
      Value<String?>? encerradaEm,
      Value<double>? areaHa,
      Value<double?>? producaoKg,
      Value<String>? createdAt,
      Value<String>? updatedAt}) {
    return SafrasLocalCompanion(
      id: id ?? this.id,
      talhaoId: talhaoId ?? this.talhaoId,
      cultura: cultura ?? this.cultura,
      cultivar: cultivar ?? this.cultivar,
      dataPlantio: dataPlantio ?? this.dataPlantio,
      encerradaEm: encerradaEm ?? this.encerradaEm,
      areaHa: areaHa ?? this.areaHa,
      producaoKg: producaoKg ?? this.producaoKg,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (talhaoId.present) {
      map['talhao_id'] = Variable<int>(talhaoId.value);
    }
    if (cultura.present) {
      map['cultura'] = Variable<String>(cultura.value);
    }
    if (cultivar.present) {
      map['cultivar'] = Variable<String>(cultivar.value);
    }
    if (dataPlantio.present) {
      map['data_plantio'] = Variable<String>(dataPlantio.value);
    }
    if (encerradaEm.present) {
      map['encerrada_em'] = Variable<String>(encerradaEm.value);
    }
    if (areaHa.present) {
      map['area_ha'] = Variable<double>(areaHa.value);
    }
    if (producaoKg.present) {
      map['producao_kg'] = Variable<double>(producaoKg.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SafrasLocalCompanion(')
          ..write('id: $id, ')
          ..write('talhaoId: $talhaoId, ')
          ..write('cultura: $cultura, ')
          ..write('cultivar: $cultivar, ')
          ..write('dataPlantio: $dataPlantio, ')
          ..write('encerradaEm: $encerradaEm, ')
          ..write('areaHa: $areaHa, ')
          ..write('producaoKg: $producaoKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $EventosManejosLocalTable extends EventosManejosLocal
    with TableInfo<$EventosManejosLocalTable, EventosManejosLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosManejosLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _talhaoIdMeta =
      const VerificationMeta('talhaoId');
  @override
  late final GeneratedColumn<int> talhaoId = GeneratedColumn<int>(
      'talhao_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'REFERENCES talhoes_local(id)');
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
      'tipo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dataEventoMeta =
      const VerificationMeta('dataEvento');
  @override
  late final GeneratedColumn<String> dataEvento = GeneratedColumn<String>(
      'data_evento', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descricaoMeta =
      const VerificationMeta('descricao');
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
      'descricao', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dadosMeta = const VerificationMeta('dados');
  @override
  late final GeneratedColumn<String> dados = GeneratedColumn<String>(
      'dados', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDENTE'));
  static const VerificationMeta _responsavelMeta =
      const VerificationMeta('responsavel');
  @override
  late final GeneratedColumn<String> responsavel = GeneratedColumn<String>(
      'responsavel', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _custoMeta = const VerificationMeta('custo');
  @override
  late final GeneratedColumn<double> custo = GeneratedColumn<double>(
      'custo', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _safraIdMeta =
      const VerificationMeta('safraId');
  @override
  late final GeneratedColumn<int> safraId = GeneratedColumn<int>(
      'safra_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _fotoUrlMeta =
      const VerificationMeta('fotoUrl');
  @override
  late final GeneratedColumn<String> fotoUrl = GeneratedColumn<String>(
      'foto_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        talhaoId,
        tipo,
        dataEvento,
        descricao,
        dados,
        status,
        responsavel,
        custo,
        safraId,
        fotoUrl,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_manejos_local';
  @override
  VerificationContext validateIntegrity(
      Insertable<EventosManejosLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('talhao_id')) {
      context.handle(_talhaoIdMeta,
          talhaoId.isAcceptableOrUnknown(data['talhao_id']!, _talhaoIdMeta));
    } else if (isInserting) {
      context.missing(_talhaoIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
          _tipoMeta, tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta));
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('data_evento')) {
      context.handle(
          _dataEventoMeta,
          dataEvento.isAcceptableOrUnknown(
              data['data_evento']!, _dataEventoMeta));
    } else if (isInserting) {
      context.missing(_dataEventoMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(_descricaoMeta,
          descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta));
    }
    if (data.containsKey('dados')) {
      context.handle(
          _dadosMeta, dados.isAcceptableOrUnknown(data['dados']!, _dadosMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('responsavel')) {
      context.handle(
          _responsavelMeta,
          responsavel.isAcceptableOrUnknown(
              data['responsavel']!, _responsavelMeta));
    }
    if (data.containsKey('custo')) {
      context.handle(
          _custoMeta, custo.isAcceptableOrUnknown(data['custo']!, _custoMeta));
    }
    if (data.containsKey('safra_id')) {
      context.handle(_safraIdMeta,
          safraId.isAcceptableOrUnknown(data['safra_id']!, _safraIdMeta));
    }
    if (data.containsKey('foto_url')) {
      context.handle(_fotoUrlMeta,
          fotoUrl.isAcceptableOrUnknown(data['foto_url']!, _fotoUrlMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventosManejosLocalData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventosManejosLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      talhaoId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}talhao_id'])!,
      tipo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      dataEvento: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}data_evento'])!,
      descricao: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}descricao']),
      dados: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dados']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      responsavel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}responsavel']),
      custo: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}custo']),
      safraId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}safra_id']),
      fotoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}foto_url']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $EventosManejosLocalTable createAlias(String alias) {
    return $EventosManejosLocalTable(attachedDatabase, alias);
  }
}

class EventosManejosLocalData extends DataClass
    implements Insertable<EventosManejosLocalData> {
  final int id;
  final int talhaoId;
  final String tipo;
  final String dataEvento;
  final String? descricao;
  final String? dados;
  final String status;
  final String? responsavel;

  /// Gasto total, em reais.
  final double? custo;

  /// Null se foi registrado sem safra aberta.
  final int? safraId;
  final String? fotoUrl;
  final String createdAt;
  final String updatedAt;
  const EventosManejosLocalData(
      {required this.id,
      required this.talhaoId,
      required this.tipo,
      required this.dataEvento,
      this.descricao,
      this.dados,
      required this.status,
      this.responsavel,
      this.custo,
      this.safraId,
      this.fotoUrl,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['talhao_id'] = Variable<int>(talhaoId);
    map['tipo'] = Variable<String>(tipo);
    map['data_evento'] = Variable<String>(dataEvento);
    if (!nullToAbsent || descricao != null) {
      map['descricao'] = Variable<String>(descricao);
    }
    if (!nullToAbsent || dados != null) {
      map['dados'] = Variable<String>(dados);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || responsavel != null) {
      map['responsavel'] = Variable<String>(responsavel);
    }
    if (!nullToAbsent || custo != null) {
      map['custo'] = Variable<double>(custo);
    }
    if (!nullToAbsent || safraId != null) {
      map['safra_id'] = Variable<int>(safraId);
    }
    if (!nullToAbsent || fotoUrl != null) {
      map['foto_url'] = Variable<String>(fotoUrl);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  EventosManejosLocalCompanion toCompanion(bool nullToAbsent) {
    return EventosManejosLocalCompanion(
      id: Value(id),
      talhaoId: Value(talhaoId),
      tipo: Value(tipo),
      dataEvento: Value(dataEvento),
      descricao: descricao == null && nullToAbsent
          ? const Value.absent()
          : Value(descricao),
      dados:
          dados == null && nullToAbsent ? const Value.absent() : Value(dados),
      status: Value(status),
      responsavel: responsavel == null && nullToAbsent
          ? const Value.absent()
          : Value(responsavel),
      custo:
          custo == null && nullToAbsent ? const Value.absent() : Value(custo),
      safraId: safraId == null && nullToAbsent
          ? const Value.absent()
          : Value(safraId),
      fotoUrl: fotoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoUrl),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory EventosManejosLocalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventosManejosLocalData(
      id: serializer.fromJson<int>(json['id']),
      talhaoId: serializer.fromJson<int>(json['talhaoId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      dataEvento: serializer.fromJson<String>(json['dataEvento']),
      descricao: serializer.fromJson<String?>(json['descricao']),
      dados: serializer.fromJson<String?>(json['dados']),
      status: serializer.fromJson<String>(json['status']),
      responsavel: serializer.fromJson<String?>(json['responsavel']),
      custo: serializer.fromJson<double?>(json['custo']),
      safraId: serializer.fromJson<int?>(json['safraId']),
      fotoUrl: serializer.fromJson<String?>(json['fotoUrl']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'talhaoId': serializer.toJson<int>(talhaoId),
      'tipo': serializer.toJson<String>(tipo),
      'dataEvento': serializer.toJson<String>(dataEvento),
      'descricao': serializer.toJson<String?>(descricao),
      'dados': serializer.toJson<String?>(dados),
      'status': serializer.toJson<String>(status),
      'responsavel': serializer.toJson<String?>(responsavel),
      'custo': serializer.toJson<double?>(custo),
      'safraId': serializer.toJson<int?>(safraId),
      'fotoUrl': serializer.toJson<String?>(fotoUrl),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  EventosManejosLocalData copyWith(
          {int? id,
          int? talhaoId,
          String? tipo,
          String? dataEvento,
          Value<String?> descricao = const Value.absent(),
          Value<String?> dados = const Value.absent(),
          String? status,
          Value<String?> responsavel = const Value.absent(),
          Value<double?> custo = const Value.absent(),
          Value<int?> safraId = const Value.absent(),
          Value<String?> fotoUrl = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      EventosManejosLocalData(
        id: id ?? this.id,
        talhaoId: talhaoId ?? this.talhaoId,
        tipo: tipo ?? this.tipo,
        dataEvento: dataEvento ?? this.dataEvento,
        descricao: descricao.present ? descricao.value : this.descricao,
        dados: dados.present ? dados.value : this.dados,
        status: status ?? this.status,
        responsavel: responsavel.present ? responsavel.value : this.responsavel,
        custo: custo.present ? custo.value : this.custo,
        safraId: safraId.present ? safraId.value : this.safraId,
        fotoUrl: fotoUrl.present ? fotoUrl.value : this.fotoUrl,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  EventosManejosLocalData copyWithCompanion(EventosManejosLocalCompanion data) {
    return EventosManejosLocalData(
      id: data.id.present ? data.id.value : this.id,
      talhaoId: data.talhaoId.present ? data.talhaoId.value : this.talhaoId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      dataEvento:
          data.dataEvento.present ? data.dataEvento.value : this.dataEvento,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      dados: data.dados.present ? data.dados.value : this.dados,
      status: data.status.present ? data.status.value : this.status,
      responsavel:
          data.responsavel.present ? data.responsavel.value : this.responsavel,
      custo: data.custo.present ? data.custo.value : this.custo,
      safraId: data.safraId.present ? data.safraId.value : this.safraId,
      fotoUrl: data.fotoUrl.present ? data.fotoUrl.value : this.fotoUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventosManejosLocalData(')
          ..write('id: $id, ')
          ..write('talhaoId: $talhaoId, ')
          ..write('tipo: $tipo, ')
          ..write('dataEvento: $dataEvento, ')
          ..write('descricao: $descricao, ')
          ..write('dados: $dados, ')
          ..write('status: $status, ')
          ..write('responsavel: $responsavel, ')
          ..write('custo: $custo, ')
          ..write('safraId: $safraId, ')
          ..write('fotoUrl: $fotoUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      talhaoId,
      tipo,
      dataEvento,
      descricao,
      dados,
      status,
      responsavel,
      custo,
      safraId,
      fotoUrl,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventosManejosLocalData &&
          other.id == this.id &&
          other.talhaoId == this.talhaoId &&
          other.tipo == this.tipo &&
          other.dataEvento == this.dataEvento &&
          other.descricao == this.descricao &&
          other.dados == this.dados &&
          other.status == this.status &&
          other.responsavel == this.responsavel &&
          other.custo == this.custo &&
          other.safraId == this.safraId &&
          other.fotoUrl == this.fotoUrl &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EventosManejosLocalCompanion
    extends UpdateCompanion<EventosManejosLocalData> {
  final Value<int> id;
  final Value<int> talhaoId;
  final Value<String> tipo;
  final Value<String> dataEvento;
  final Value<String?> descricao;
  final Value<String?> dados;
  final Value<String> status;
  final Value<String?> responsavel;
  final Value<double?> custo;
  final Value<int?> safraId;
  final Value<String?> fotoUrl;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const EventosManejosLocalCompanion({
    this.id = const Value.absent(),
    this.talhaoId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.dataEvento = const Value.absent(),
    this.descricao = const Value.absent(),
    this.dados = const Value.absent(),
    this.status = const Value.absent(),
    this.responsavel = const Value.absent(),
    this.custo = const Value.absent(),
    this.safraId = const Value.absent(),
    this.fotoUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  EventosManejosLocalCompanion.insert({
    this.id = const Value.absent(),
    required int talhaoId,
    required String tipo,
    required String dataEvento,
    this.descricao = const Value.absent(),
    this.dados = const Value.absent(),
    this.status = const Value.absent(),
    this.responsavel = const Value.absent(),
    this.custo = const Value.absent(),
    this.safraId = const Value.absent(),
    this.fotoUrl = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  })  : talhaoId = Value(talhaoId),
        tipo = Value(tipo),
        dataEvento = Value(dataEvento),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<EventosManejosLocalData> custom({
    Expression<int>? id,
    Expression<int>? talhaoId,
    Expression<String>? tipo,
    Expression<String>? dataEvento,
    Expression<String>? descricao,
    Expression<String>? dados,
    Expression<String>? status,
    Expression<String>? responsavel,
    Expression<double>? custo,
    Expression<int>? safraId,
    Expression<String>? fotoUrl,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (talhaoId != null) 'talhao_id': talhaoId,
      if (tipo != null) 'tipo': tipo,
      if (dataEvento != null) 'data_evento': dataEvento,
      if (descricao != null) 'descricao': descricao,
      if (dados != null) 'dados': dados,
      if (status != null) 'status': status,
      if (responsavel != null) 'responsavel': responsavel,
      if (custo != null) 'custo': custo,
      if (safraId != null) 'safra_id': safraId,
      if (fotoUrl != null) 'foto_url': fotoUrl,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  EventosManejosLocalCompanion copyWith(
      {Value<int>? id,
      Value<int>? talhaoId,
      Value<String>? tipo,
      Value<String>? dataEvento,
      Value<String?>? descricao,
      Value<String?>? dados,
      Value<String>? status,
      Value<String?>? responsavel,
      Value<double?>? custo,
      Value<int?>? safraId,
      Value<String?>? fotoUrl,
      Value<String>? createdAt,
      Value<String>? updatedAt}) {
    return EventosManejosLocalCompanion(
      id: id ?? this.id,
      talhaoId: talhaoId ?? this.talhaoId,
      tipo: tipo ?? this.tipo,
      dataEvento: dataEvento ?? this.dataEvento,
      descricao: descricao ?? this.descricao,
      dados: dados ?? this.dados,
      status: status ?? this.status,
      responsavel: responsavel ?? this.responsavel,
      custo: custo ?? this.custo,
      safraId: safraId ?? this.safraId,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (talhaoId.present) {
      map['talhao_id'] = Variable<int>(talhaoId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (dataEvento.present) {
      map['data_evento'] = Variable<String>(dataEvento.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (dados.present) {
      map['dados'] = Variable<String>(dados.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (responsavel.present) {
      map['responsavel'] = Variable<String>(responsavel.value);
    }
    if (custo.present) {
      map['custo'] = Variable<double>(custo.value);
    }
    if (safraId.present) {
      map['safra_id'] = Variable<int>(safraId.value);
    }
    if (fotoUrl.present) {
      map['foto_url'] = Variable<String>(fotoUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosManejosLocalCompanion(')
          ..write('id: $id, ')
          ..write('talhaoId: $talhaoId, ')
          ..write('tipo: $tipo, ')
          ..write('dataEvento: $dataEvento, ')
          ..write('descricao: $descricao, ')
          ..write('dados: $dados, ')
          ..write('status: $status, ')
          ..write('responsavel: $responsavel, ')
          ..write('custo: $custo, ')
          ..write('safraId: $safraId, ')
          ..write('fotoUrl: $fotoUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $InspecoesCampoLocalTable extends InspecoesCampoLocal
    with TableInfo<$InspecoesCampoLocalTable, InspecoesCampoLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InspecoesCampoLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _idRemoteMeta =
      const VerificationMeta('idRemote');
  @override
  late final GeneratedColumn<int> idRemote = GeneratedColumn<int>(
      'id_remote', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _fazendaIdMeta =
      const VerificationMeta('fazendaId');
  @override
  late final GeneratedColumn<int> fazendaId = GeneratedColumn<int>(
      'fazenda_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'REFERENCES fazendas_local(id)');
  static const VerificationMeta _talhaoIdMeta =
      const VerificationMeta('talhaoId');
  @override
  late final GeneratedColumn<int> talhaoId = GeneratedColumn<int>(
      'talhao_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'REFERENCES talhoes_local(id)');
  static const VerificationMeta _estagioFenologicoMeta =
      const VerificationMeta('estagioFenologico');
  @override
  late final GeneratedColumn<String> estagioFenologico =
      GeneratedColumn<String>('estagio_fenologico', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nivelInfestacaoMeta =
      const VerificationMeta('nivelInfestacao');
  @override
  late final GeneratedColumn<String> nivelInfestacao = GeneratedColumn<String>(
      'nivel_infestacao', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pragasMeta = const VerificationMeta('pragas');
  @override
  late final GeneratedColumn<String> pragas = GeneratedColumn<String>(
      'pragas', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _observacoesTecnicasMeta =
      const VerificationMeta('observacoesTecnicas');
  @override
  late final GeneratedColumn<String> observacoesTecnicas =
      GeneratedColumn<String>('observacoes_tecnicas', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recomendacaoManejoMeta =
      const VerificationMeta('recomendacaoManejo');
  @override
  late final GeneratedColumn<String> recomendacaoManejo =
      GeneratedColumn<String>('recomendacao_manejo', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusSyncMeta =
      const VerificationMeta('statusSync');
  @override
  late final GeneratedColumn<String> statusSync = GeneratedColumn<String>(
      'status_sync', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<String> latitude = GeneratedColumn<String>(
      'latitude', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<String> longitude = GeneratedColumn<String>(
      'longitude', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fotoPathLocalMeta =
      const VerificationMeta('fotoPathLocal');
  @override
  late final GeneratedColumn<String> fotoPathLocal = GeneratedColumn<String>(
      'foto_path_local', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fotoUrlMeta =
      const VerificationMeta('fotoUrl');
  @override
  late final GeneratedColumn<String> fotoUrl = GeneratedColumn<String>(
      'foto_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _amostragensMeta =
      const VerificationMeta('amostragens');
  @override
  late final GeneratedColumn<String> amostragens = GeneratedColumn<String>(
      'amostragens', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _safraIdMeta =
      const VerificationMeta('safraId');
  @override
  late final GeneratedColumn<int> safraId = GeneratedColumn<int>(
      'safra_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _responsavelNomeMeta =
      const VerificationMeta('responsavelNome');
  @override
  late final GeneratedColumn<String> responsavelNome = GeneratedColumn<String>(
      'responsavel_nome', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _responsavelCreaMeta =
      const VerificationMeta('responsavelCrea');
  @override
  late final GeneratedColumn<String> responsavelCrea = GeneratedColumn<String>(
      'responsavel_crea', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        idRemote,
        fazendaId,
        talhaoId,
        estagioFenologico,
        nivelInfestacao,
        pragas,
        observacoesTecnicas,
        recomendacaoManejo,
        statusSync,
        latitude,
        longitude,
        fotoPathLocal,
        fotoUrl,
        amostragens,
        safraId,
        responsavelNome,
        responsavelCrea,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inspecoes_campo_local';
  @override
  VerificationContext validateIntegrity(
      Insertable<InspecoesCampoLocalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('id_remote')) {
      context.handle(_idRemoteMeta,
          idRemote.isAcceptableOrUnknown(data['id_remote']!, _idRemoteMeta));
    }
    if (data.containsKey('fazenda_id')) {
      context.handle(_fazendaIdMeta,
          fazendaId.isAcceptableOrUnknown(data['fazenda_id']!, _fazendaIdMeta));
    } else if (isInserting) {
      context.missing(_fazendaIdMeta);
    }
    if (data.containsKey('talhao_id')) {
      context.handle(_talhaoIdMeta,
          talhaoId.isAcceptableOrUnknown(data['talhao_id']!, _talhaoIdMeta));
    } else if (isInserting) {
      context.missing(_talhaoIdMeta);
    }
    if (data.containsKey('estagio_fenologico')) {
      context.handle(
          _estagioFenologicoMeta,
          estagioFenologico.isAcceptableOrUnknown(
              data['estagio_fenologico']!, _estagioFenologicoMeta));
    } else if (isInserting) {
      context.missing(_estagioFenologicoMeta);
    }
    if (data.containsKey('nivel_infestacao')) {
      context.handle(
          _nivelInfestacaoMeta,
          nivelInfestacao.isAcceptableOrUnknown(
              data['nivel_infestacao']!, _nivelInfestacaoMeta));
    } else if (isInserting) {
      context.missing(_nivelInfestacaoMeta);
    }
    if (data.containsKey('pragas')) {
      context.handle(_pragasMeta,
          pragas.isAcceptableOrUnknown(data['pragas']!, _pragasMeta));
    }
    if (data.containsKey('observacoes_tecnicas')) {
      context.handle(
          _observacoesTecnicasMeta,
          observacoesTecnicas.isAcceptableOrUnknown(
              data['observacoes_tecnicas']!, _observacoesTecnicasMeta));
    }
    if (data.containsKey('recomendacao_manejo')) {
      context.handle(
          _recomendacaoManejoMeta,
          recomendacaoManejo.isAcceptableOrUnknown(
              data['recomendacao_manejo']!, _recomendacaoManejoMeta));
    }
    if (data.containsKey('status_sync')) {
      context.handle(
          _statusSyncMeta,
          statusSync.isAcceptableOrUnknown(
              data['status_sync']!, _statusSyncMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('foto_path_local')) {
      context.handle(
          _fotoPathLocalMeta,
          fotoPathLocal.isAcceptableOrUnknown(
              data['foto_path_local']!, _fotoPathLocalMeta));
    }
    if (data.containsKey('foto_url')) {
      context.handle(_fotoUrlMeta,
          fotoUrl.isAcceptableOrUnknown(data['foto_url']!, _fotoUrlMeta));
    }
    if (data.containsKey('amostragens')) {
      context.handle(
          _amostragensMeta,
          amostragens.isAcceptableOrUnknown(
              data['amostragens']!, _amostragensMeta));
    }
    if (data.containsKey('safra_id')) {
      context.handle(_safraIdMeta,
          safraId.isAcceptableOrUnknown(data['safra_id']!, _safraIdMeta));
    }
    if (data.containsKey('responsavel_nome')) {
      context.handle(
          _responsavelNomeMeta,
          responsavelNome.isAcceptableOrUnknown(
              data['responsavel_nome']!, _responsavelNomeMeta));
    }
    if (data.containsKey('responsavel_crea')) {
      context.handle(
          _responsavelCreaMeta,
          responsavelCrea.isAcceptableOrUnknown(
              data['responsavel_crea']!, _responsavelCreaMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InspecoesCampoLocalData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InspecoesCampoLocalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      idRemote: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id_remote']),
      fazendaId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fazenda_id'])!,
      talhaoId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}talhao_id'])!,
      estagioFenologico: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}estagio_fenologico'])!,
      nivelInfestacao: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}nivel_infestacao'])!,
      pragas: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pragas'])!,
      observacoesTecnicas: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}observacoes_tecnicas']),
      recomendacaoManejo: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}recomendacao_manejo']),
      statusSync: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status_sync'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}latitude']),
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}longitude']),
      fotoPathLocal: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}foto_path_local']),
      fotoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}foto_url']),
      amostragens: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}amostragens']),
      safraId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}safra_id']),
      responsavelNome: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}responsavel_nome']),
      responsavelCrea: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}responsavel_crea']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $InspecoesCampoLocalTable createAlias(String alias) {
    return $InspecoesCampoLocalTable(attachedDatabase, alias);
  }
}

class InspecoesCampoLocalData extends DataClass
    implements Insertable<InspecoesCampoLocalData> {
  /// ID local autoincrement — gerado pelo SQLite sem depender de internet
  final int id;

  /// ID remoto do servidor — preenchido APÓS sincronização bem-sucedida
  final int? idRemote;

  /// Referência à fazenda (requerida para hierarquia correta dos dados)
  final int fazendaId;

  /// Referência ao talhão inspecionado
  final int talhaoId;

  /// Estágio fenológico da cultura no momento da inspeção
  /// Valores: 'GERMINACAO' | 'VEGETATIVO' | 'FLORESCIMENTO' |
  ///          'ENCHIMENTO_GRAOS' | 'MATURACAO' | 'COLHEITA'
  final String estagioFenologico;

  /// Nível de infestação/severidade detectado
  /// Valores: 'AUSENTE' | 'BAIXO' | 'MEDIO' | 'ALTO' | 'CRITICO'
  final String nivelInfestacao;

  /// JSON array das pragas/doenças detectadas
  /// Ex: '["Ferrugem Asiática","Lagarta-do-Cartucho"]'
  final String pragas;

  /// Observações técnicas livres do agrônomo
  final String? observacoesTecnicas;

  /// Prescrição técnica de manejo recomendada
  final String? recomendacaoManejo;

  /// Status de sincronização — exibido como ícone de nuvem na lista
  /// 'PENDING': aguardando sync | 'SYNCED': no servidor | 'ERROR': falhou
  final String statusSync;

  /// Coordenadas GPS capturadas no campo (satélite, sem internet)
  final String? latitude;
  final String? longitude;

  /// Caminho local do arquivo de foto no dispositivo
  final String? fotoPathLocal;

  /// Caminho da foto na API; preenchido quando o laudo volta do servidor.
  final String? fotoUrl;

  /// Contagens por praga, em JSON; null se não houve amostragem.
  final String? amostragens;

  /// Null se foi registrado sem safra aberta.
  final int? safraId;

  /// Engenheiro que assina o laudo, como o servidor informou.
  final String? responsavelNome;
  final String? responsavelCrea;

  /// Timestamps ISO 8601 UTC
  final String createdAt;
  final String updatedAt;
  const InspecoesCampoLocalData(
      {required this.id,
      this.idRemote,
      required this.fazendaId,
      required this.talhaoId,
      required this.estagioFenologico,
      required this.nivelInfestacao,
      required this.pragas,
      this.observacoesTecnicas,
      this.recomendacaoManejo,
      required this.statusSync,
      this.latitude,
      this.longitude,
      this.fotoPathLocal,
      this.fotoUrl,
      this.amostragens,
      this.safraId,
      this.responsavelNome,
      this.responsavelCrea,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || idRemote != null) {
      map['id_remote'] = Variable<int>(idRemote);
    }
    map['fazenda_id'] = Variable<int>(fazendaId);
    map['talhao_id'] = Variable<int>(talhaoId);
    map['estagio_fenologico'] = Variable<String>(estagioFenologico);
    map['nivel_infestacao'] = Variable<String>(nivelInfestacao);
    map['pragas'] = Variable<String>(pragas);
    if (!nullToAbsent || observacoesTecnicas != null) {
      map['observacoes_tecnicas'] = Variable<String>(observacoesTecnicas);
    }
    if (!nullToAbsent || recomendacaoManejo != null) {
      map['recomendacao_manejo'] = Variable<String>(recomendacaoManejo);
    }
    map['status_sync'] = Variable<String>(statusSync);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<String>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<String>(longitude);
    }
    if (!nullToAbsent || fotoPathLocal != null) {
      map['foto_path_local'] = Variable<String>(fotoPathLocal);
    }
    if (!nullToAbsent || fotoUrl != null) {
      map['foto_url'] = Variable<String>(fotoUrl);
    }
    if (!nullToAbsent || amostragens != null) {
      map['amostragens'] = Variable<String>(amostragens);
    }
    if (!nullToAbsent || safraId != null) {
      map['safra_id'] = Variable<int>(safraId);
    }
    if (!nullToAbsent || responsavelNome != null) {
      map['responsavel_nome'] = Variable<String>(responsavelNome);
    }
    if (!nullToAbsent || responsavelCrea != null) {
      map['responsavel_crea'] = Variable<String>(responsavelCrea);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  InspecoesCampoLocalCompanion toCompanion(bool nullToAbsent) {
    return InspecoesCampoLocalCompanion(
      id: Value(id),
      idRemote: idRemote == null && nullToAbsent
          ? const Value.absent()
          : Value(idRemote),
      fazendaId: Value(fazendaId),
      talhaoId: Value(talhaoId),
      estagioFenologico: Value(estagioFenologico),
      nivelInfestacao: Value(nivelInfestacao),
      pragas: Value(pragas),
      observacoesTecnicas: observacoesTecnicas == null && nullToAbsent
          ? const Value.absent()
          : Value(observacoesTecnicas),
      recomendacaoManejo: recomendacaoManejo == null && nullToAbsent
          ? const Value.absent()
          : Value(recomendacaoManejo),
      statusSync: Value(statusSync),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      fotoPathLocal: fotoPathLocal == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPathLocal),
      fotoUrl: fotoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoUrl),
      amostragens: amostragens == null && nullToAbsent
          ? const Value.absent()
          : Value(amostragens),
      safraId: safraId == null && nullToAbsent
          ? const Value.absent()
          : Value(safraId),
      responsavelNome: responsavelNome == null && nullToAbsent
          ? const Value.absent()
          : Value(responsavelNome),
      responsavelCrea: responsavelCrea == null && nullToAbsent
          ? const Value.absent()
          : Value(responsavelCrea),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory InspecoesCampoLocalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InspecoesCampoLocalData(
      id: serializer.fromJson<int>(json['id']),
      idRemote: serializer.fromJson<int?>(json['idRemote']),
      fazendaId: serializer.fromJson<int>(json['fazendaId']),
      talhaoId: serializer.fromJson<int>(json['talhaoId']),
      estagioFenologico: serializer.fromJson<String>(json['estagioFenologico']),
      nivelInfestacao: serializer.fromJson<String>(json['nivelInfestacao']),
      pragas: serializer.fromJson<String>(json['pragas']),
      observacoesTecnicas:
          serializer.fromJson<String?>(json['observacoesTecnicas']),
      recomendacaoManejo:
          serializer.fromJson<String?>(json['recomendacaoManejo']),
      statusSync: serializer.fromJson<String>(json['statusSync']),
      latitude: serializer.fromJson<String?>(json['latitude']),
      longitude: serializer.fromJson<String?>(json['longitude']),
      fotoPathLocal: serializer.fromJson<String?>(json['fotoPathLocal']),
      fotoUrl: serializer.fromJson<String?>(json['fotoUrl']),
      amostragens: serializer.fromJson<String?>(json['amostragens']),
      safraId: serializer.fromJson<int?>(json['safraId']),
      responsavelNome: serializer.fromJson<String?>(json['responsavelNome']),
      responsavelCrea: serializer.fromJson<String?>(json['responsavelCrea']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idRemote': serializer.toJson<int?>(idRemote),
      'fazendaId': serializer.toJson<int>(fazendaId),
      'talhaoId': serializer.toJson<int>(talhaoId),
      'estagioFenologico': serializer.toJson<String>(estagioFenologico),
      'nivelInfestacao': serializer.toJson<String>(nivelInfestacao),
      'pragas': serializer.toJson<String>(pragas),
      'observacoesTecnicas': serializer.toJson<String?>(observacoesTecnicas),
      'recomendacaoManejo': serializer.toJson<String?>(recomendacaoManejo),
      'statusSync': serializer.toJson<String>(statusSync),
      'latitude': serializer.toJson<String?>(latitude),
      'longitude': serializer.toJson<String?>(longitude),
      'fotoPathLocal': serializer.toJson<String?>(fotoPathLocal),
      'fotoUrl': serializer.toJson<String?>(fotoUrl),
      'amostragens': serializer.toJson<String?>(amostragens),
      'safraId': serializer.toJson<int?>(safraId),
      'responsavelNome': serializer.toJson<String?>(responsavelNome),
      'responsavelCrea': serializer.toJson<String?>(responsavelCrea),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  InspecoesCampoLocalData copyWith(
          {int? id,
          Value<int?> idRemote = const Value.absent(),
          int? fazendaId,
          int? talhaoId,
          String? estagioFenologico,
          String? nivelInfestacao,
          String? pragas,
          Value<String?> observacoesTecnicas = const Value.absent(),
          Value<String?> recomendacaoManejo = const Value.absent(),
          String? statusSync,
          Value<String?> latitude = const Value.absent(),
          Value<String?> longitude = const Value.absent(),
          Value<String?> fotoPathLocal = const Value.absent(),
          Value<String?> fotoUrl = const Value.absent(),
          Value<String?> amostragens = const Value.absent(),
          Value<int?> safraId = const Value.absent(),
          Value<String?> responsavelNome = const Value.absent(),
          Value<String?> responsavelCrea = const Value.absent(),
          String? createdAt,
          String? updatedAt}) =>
      InspecoesCampoLocalData(
        id: id ?? this.id,
        idRemote: idRemote.present ? idRemote.value : this.idRemote,
        fazendaId: fazendaId ?? this.fazendaId,
        talhaoId: talhaoId ?? this.talhaoId,
        estagioFenologico: estagioFenologico ?? this.estagioFenologico,
        nivelInfestacao: nivelInfestacao ?? this.nivelInfestacao,
        pragas: pragas ?? this.pragas,
        observacoesTecnicas: observacoesTecnicas.present
            ? observacoesTecnicas.value
            : this.observacoesTecnicas,
        recomendacaoManejo: recomendacaoManejo.present
            ? recomendacaoManejo.value
            : this.recomendacaoManejo,
        statusSync: statusSync ?? this.statusSync,
        latitude: latitude.present ? latitude.value : this.latitude,
        longitude: longitude.present ? longitude.value : this.longitude,
        fotoPathLocal:
            fotoPathLocal.present ? fotoPathLocal.value : this.fotoPathLocal,
        fotoUrl: fotoUrl.present ? fotoUrl.value : this.fotoUrl,
        amostragens: amostragens.present ? amostragens.value : this.amostragens,
        safraId: safraId.present ? safraId.value : this.safraId,
        responsavelNome: responsavelNome.present
            ? responsavelNome.value
            : this.responsavelNome,
        responsavelCrea: responsavelCrea.present
            ? responsavelCrea.value
            : this.responsavelCrea,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  InspecoesCampoLocalData copyWithCompanion(InspecoesCampoLocalCompanion data) {
    return InspecoesCampoLocalData(
      id: data.id.present ? data.id.value : this.id,
      idRemote: data.idRemote.present ? data.idRemote.value : this.idRemote,
      fazendaId: data.fazendaId.present ? data.fazendaId.value : this.fazendaId,
      talhaoId: data.talhaoId.present ? data.talhaoId.value : this.talhaoId,
      estagioFenologico: data.estagioFenologico.present
          ? data.estagioFenologico.value
          : this.estagioFenologico,
      nivelInfestacao: data.nivelInfestacao.present
          ? data.nivelInfestacao.value
          : this.nivelInfestacao,
      pragas: data.pragas.present ? data.pragas.value : this.pragas,
      observacoesTecnicas: data.observacoesTecnicas.present
          ? data.observacoesTecnicas.value
          : this.observacoesTecnicas,
      recomendacaoManejo: data.recomendacaoManejo.present
          ? data.recomendacaoManejo.value
          : this.recomendacaoManejo,
      statusSync:
          data.statusSync.present ? data.statusSync.value : this.statusSync,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      fotoPathLocal: data.fotoPathLocal.present
          ? data.fotoPathLocal.value
          : this.fotoPathLocal,
      fotoUrl: data.fotoUrl.present ? data.fotoUrl.value : this.fotoUrl,
      amostragens:
          data.amostragens.present ? data.amostragens.value : this.amostragens,
      safraId: data.safraId.present ? data.safraId.value : this.safraId,
      responsavelNome: data.responsavelNome.present
          ? data.responsavelNome.value
          : this.responsavelNome,
      responsavelCrea: data.responsavelCrea.present
          ? data.responsavelCrea.value
          : this.responsavelCrea,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InspecoesCampoLocalData(')
          ..write('id: $id, ')
          ..write('idRemote: $idRemote, ')
          ..write('fazendaId: $fazendaId, ')
          ..write('talhaoId: $talhaoId, ')
          ..write('estagioFenologico: $estagioFenologico, ')
          ..write('nivelInfestacao: $nivelInfestacao, ')
          ..write('pragas: $pragas, ')
          ..write('observacoesTecnicas: $observacoesTecnicas, ')
          ..write('recomendacaoManejo: $recomendacaoManejo, ')
          ..write('statusSync: $statusSync, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('fotoPathLocal: $fotoPathLocal, ')
          ..write('fotoUrl: $fotoUrl, ')
          ..write('amostragens: $amostragens, ')
          ..write('safraId: $safraId, ')
          ..write('responsavelNome: $responsavelNome, ')
          ..write('responsavelCrea: $responsavelCrea, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      idRemote,
      fazendaId,
      talhaoId,
      estagioFenologico,
      nivelInfestacao,
      pragas,
      observacoesTecnicas,
      recomendacaoManejo,
      statusSync,
      latitude,
      longitude,
      fotoPathLocal,
      fotoUrl,
      amostragens,
      safraId,
      responsavelNome,
      responsavelCrea,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InspecoesCampoLocalData &&
          other.id == this.id &&
          other.idRemote == this.idRemote &&
          other.fazendaId == this.fazendaId &&
          other.talhaoId == this.talhaoId &&
          other.estagioFenologico == this.estagioFenologico &&
          other.nivelInfestacao == this.nivelInfestacao &&
          other.pragas == this.pragas &&
          other.observacoesTecnicas == this.observacoesTecnicas &&
          other.recomendacaoManejo == this.recomendacaoManejo &&
          other.statusSync == this.statusSync &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.fotoPathLocal == this.fotoPathLocal &&
          other.fotoUrl == this.fotoUrl &&
          other.amostragens == this.amostragens &&
          other.safraId == this.safraId &&
          other.responsavelNome == this.responsavelNome &&
          other.responsavelCrea == this.responsavelCrea &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class InspecoesCampoLocalCompanion
    extends UpdateCompanion<InspecoesCampoLocalData> {
  final Value<int> id;
  final Value<int?> idRemote;
  final Value<int> fazendaId;
  final Value<int> talhaoId;
  final Value<String> estagioFenologico;
  final Value<String> nivelInfestacao;
  final Value<String> pragas;
  final Value<String?> observacoesTecnicas;
  final Value<String?> recomendacaoManejo;
  final Value<String> statusSync;
  final Value<String?> latitude;
  final Value<String?> longitude;
  final Value<String?> fotoPathLocal;
  final Value<String?> fotoUrl;
  final Value<String?> amostragens;
  final Value<int?> safraId;
  final Value<String?> responsavelNome;
  final Value<String?> responsavelCrea;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const InspecoesCampoLocalCompanion({
    this.id = const Value.absent(),
    this.idRemote = const Value.absent(),
    this.fazendaId = const Value.absent(),
    this.talhaoId = const Value.absent(),
    this.estagioFenologico = const Value.absent(),
    this.nivelInfestacao = const Value.absent(),
    this.pragas = const Value.absent(),
    this.observacoesTecnicas = const Value.absent(),
    this.recomendacaoManejo = const Value.absent(),
    this.statusSync = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.fotoPathLocal = const Value.absent(),
    this.fotoUrl = const Value.absent(),
    this.amostragens = const Value.absent(),
    this.safraId = const Value.absent(),
    this.responsavelNome = const Value.absent(),
    this.responsavelCrea = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  InspecoesCampoLocalCompanion.insert({
    this.id = const Value.absent(),
    this.idRemote = const Value.absent(),
    required int fazendaId,
    required int talhaoId,
    required String estagioFenologico,
    required String nivelInfestacao,
    this.pragas = const Value.absent(),
    this.observacoesTecnicas = const Value.absent(),
    this.recomendacaoManejo = const Value.absent(),
    this.statusSync = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.fotoPathLocal = const Value.absent(),
    this.fotoUrl = const Value.absent(),
    this.amostragens = const Value.absent(),
    this.safraId = const Value.absent(),
    this.responsavelNome = const Value.absent(),
    this.responsavelCrea = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  })  : fazendaId = Value(fazendaId),
        talhaoId = Value(talhaoId),
        estagioFenologico = Value(estagioFenologico),
        nivelInfestacao = Value(nivelInfestacao),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<InspecoesCampoLocalData> custom({
    Expression<int>? id,
    Expression<int>? idRemote,
    Expression<int>? fazendaId,
    Expression<int>? talhaoId,
    Expression<String>? estagioFenologico,
    Expression<String>? nivelInfestacao,
    Expression<String>? pragas,
    Expression<String>? observacoesTecnicas,
    Expression<String>? recomendacaoManejo,
    Expression<String>? statusSync,
    Expression<String>? latitude,
    Expression<String>? longitude,
    Expression<String>? fotoPathLocal,
    Expression<String>? fotoUrl,
    Expression<String>? amostragens,
    Expression<int>? safraId,
    Expression<String>? responsavelNome,
    Expression<String>? responsavelCrea,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idRemote != null) 'id_remote': idRemote,
      if (fazendaId != null) 'fazenda_id': fazendaId,
      if (talhaoId != null) 'talhao_id': talhaoId,
      if (estagioFenologico != null) 'estagio_fenologico': estagioFenologico,
      if (nivelInfestacao != null) 'nivel_infestacao': nivelInfestacao,
      if (pragas != null) 'pragas': pragas,
      if (observacoesTecnicas != null)
        'observacoes_tecnicas': observacoesTecnicas,
      if (recomendacaoManejo != null) 'recomendacao_manejo': recomendacaoManejo,
      if (statusSync != null) 'status_sync': statusSync,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (fotoPathLocal != null) 'foto_path_local': fotoPathLocal,
      if (fotoUrl != null) 'foto_url': fotoUrl,
      if (amostragens != null) 'amostragens': amostragens,
      if (safraId != null) 'safra_id': safraId,
      if (responsavelNome != null) 'responsavel_nome': responsavelNome,
      if (responsavelCrea != null) 'responsavel_crea': responsavelCrea,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  InspecoesCampoLocalCompanion copyWith(
      {Value<int>? id,
      Value<int?>? idRemote,
      Value<int>? fazendaId,
      Value<int>? talhaoId,
      Value<String>? estagioFenologico,
      Value<String>? nivelInfestacao,
      Value<String>? pragas,
      Value<String?>? observacoesTecnicas,
      Value<String?>? recomendacaoManejo,
      Value<String>? statusSync,
      Value<String?>? latitude,
      Value<String?>? longitude,
      Value<String?>? fotoPathLocal,
      Value<String?>? fotoUrl,
      Value<String?>? amostragens,
      Value<int?>? safraId,
      Value<String?>? responsavelNome,
      Value<String?>? responsavelCrea,
      Value<String>? createdAt,
      Value<String>? updatedAt}) {
    return InspecoesCampoLocalCompanion(
      id: id ?? this.id,
      idRemote: idRemote ?? this.idRemote,
      fazendaId: fazendaId ?? this.fazendaId,
      talhaoId: talhaoId ?? this.talhaoId,
      estagioFenologico: estagioFenologico ?? this.estagioFenologico,
      nivelInfestacao: nivelInfestacao ?? this.nivelInfestacao,
      pragas: pragas ?? this.pragas,
      observacoesTecnicas: observacoesTecnicas ?? this.observacoesTecnicas,
      recomendacaoManejo: recomendacaoManejo ?? this.recomendacaoManejo,
      statusSync: statusSync ?? this.statusSync,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      fotoPathLocal: fotoPathLocal ?? this.fotoPathLocal,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      amostragens: amostragens ?? this.amostragens,
      safraId: safraId ?? this.safraId,
      responsavelNome: responsavelNome ?? this.responsavelNome,
      responsavelCrea: responsavelCrea ?? this.responsavelCrea,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idRemote.present) {
      map['id_remote'] = Variable<int>(idRemote.value);
    }
    if (fazendaId.present) {
      map['fazenda_id'] = Variable<int>(fazendaId.value);
    }
    if (talhaoId.present) {
      map['talhao_id'] = Variable<int>(talhaoId.value);
    }
    if (estagioFenologico.present) {
      map['estagio_fenologico'] = Variable<String>(estagioFenologico.value);
    }
    if (nivelInfestacao.present) {
      map['nivel_infestacao'] = Variable<String>(nivelInfestacao.value);
    }
    if (pragas.present) {
      map['pragas'] = Variable<String>(pragas.value);
    }
    if (observacoesTecnicas.present) {
      map['observacoes_tecnicas'] = Variable<String>(observacoesTecnicas.value);
    }
    if (recomendacaoManejo.present) {
      map['recomendacao_manejo'] = Variable<String>(recomendacaoManejo.value);
    }
    if (statusSync.present) {
      map['status_sync'] = Variable<String>(statusSync.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<String>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<String>(longitude.value);
    }
    if (fotoPathLocal.present) {
      map['foto_path_local'] = Variable<String>(fotoPathLocal.value);
    }
    if (fotoUrl.present) {
      map['foto_url'] = Variable<String>(fotoUrl.value);
    }
    if (amostragens.present) {
      map['amostragens'] = Variable<String>(amostragens.value);
    }
    if (safraId.present) {
      map['safra_id'] = Variable<int>(safraId.value);
    }
    if (responsavelNome.present) {
      map['responsavel_nome'] = Variable<String>(responsavelNome.value);
    }
    if (responsavelCrea.present) {
      map['responsavel_crea'] = Variable<String>(responsavelCrea.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InspecoesCampoLocalCompanion(')
          ..write('id: $id, ')
          ..write('idRemote: $idRemote, ')
          ..write('fazendaId: $fazendaId, ')
          ..write('talhaoId: $talhaoId, ')
          ..write('estagioFenologico: $estagioFenologico, ')
          ..write('nivelInfestacao: $nivelInfestacao, ')
          ..write('pragas: $pragas, ')
          ..write('observacoesTecnicas: $observacoesTecnicas, ')
          ..write('recomendacaoManejo: $recomendacaoManejo, ')
          ..write('statusSync: $statusSync, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('fotoPathLocal: $fotoPathLocal, ')
          ..write('fotoUrl: $fotoUrl, ')
          ..write('amostragens: $amostragens, ')
          ..write('safraId: $safraId, ')
          ..write('responsavelNome: $responsavelNome, ')
          ..write('responsavelCrea: $responsavelCrea, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncQueueTable extends SyncQueue
    with TableInfo<$SyncQueueTable, SyncQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdLocalMeta =
      const VerificationMeta('entityIdLocal');
  @override
  late final GeneratedColumn<String> entityIdLocal = GeneratedColumn<String>(
      'entity_id_local', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdRemoteMeta =
      const VerificationMeta('entityIdRemote');
  @override
  late final GeneratedColumn<int> entityIdRemote = GeneratedColumn<int>(
      'entity_id_remote', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _maxRetriesMeta =
      const VerificationMeta('maxRetries');
  @override
  late final GeneratedColumn<int> maxRetries = GeneratedColumn<int>(
      'max_retries', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'created_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastAttemptAtMeta =
      const VerificationMeta('lastAttemptAt');
  @override
  late final GeneratedColumn<String> lastAttemptAt = GeneratedColumn<String>(
      'last_attempt_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _errorMessageMeta =
      const VerificationMeta('errorMessage');
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
      'error_message', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _checksumMeta =
      const VerificationMeta('checksum');
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
      'checksum', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _originDeviceMeta =
      const VerificationMeta('originDevice');
  @override
  late final GeneratedColumn<String> originDevice = GeneratedColumn<String>(
      'origin_device', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityIdLocal,
        entityIdRemote,
        operation,
        payload,
        status,
        retryCount,
        maxRetries,
        createdAt,
        lastAttemptAt,
        errorMessage,
        checksum,
        version,
        originDevice
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_queue';
  @override
  VerificationContext validateIntegrity(Insertable<SyncQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id_local')) {
      context.handle(
          _entityIdLocalMeta,
          entityIdLocal.isAcceptableOrUnknown(
              data['entity_id_local']!, _entityIdLocalMeta));
    } else if (isInserting) {
      context.missing(_entityIdLocalMeta);
    }
    if (data.containsKey('entity_id_remote')) {
      context.handle(
          _entityIdRemoteMeta,
          entityIdRemote.isAcceptableOrUnknown(
              data['entity_id_remote']!, _entityIdRemoteMeta));
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('max_retries')) {
      context.handle(
          _maxRetriesMeta,
          maxRetries.isAcceptableOrUnknown(
              data['max_retries']!, _maxRetriesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
          _lastAttemptAtMeta,
          lastAttemptAt.isAcceptableOrUnknown(
              data['last_attempt_at']!, _lastAttemptAtMeta));
    }
    if (data.containsKey('error_message')) {
      context.handle(
          _errorMessageMeta,
          errorMessage.isAcceptableOrUnknown(
              data['error_message']!, _errorMessageMeta));
    }
    if (data.containsKey('checksum')) {
      context.handle(_checksumMeta,
          checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta));
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('origin_device')) {
      context.handle(
          _originDeviceMeta,
          originDevice.isAcceptableOrUnknown(
              data['origin_device']!, _originDeviceMeta));
    } else if (isInserting) {
      context.missing(_originDeviceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      entityIdLocal: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}entity_id_local'])!,
      entityIdRemote: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}entity_id_remote']),
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      maxRetries: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}max_retries'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created_at'])!,
      lastAttemptAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_attempt_at']),
      errorMessage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_message']),
      checksum: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}checksum'])!,
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      originDevice: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}origin_device'])!,
    );
  }

  @override
  $SyncQueueTable createAlias(String alias) {
    return $SyncQueueTable(attachedDatabase, alias);
  }
}

class SyncQueueData extends DataClass implements Insertable<SyncQueueData> {
  final int id;
  final String entityType;
  final String entityIdLocal;
  final int? entityIdRemote;
  final String operation;
  final String payload;
  final String status;
  final int retryCount;
  final int maxRetries;
  final String createdAt;
  final String? lastAttemptAt;
  final String? errorMessage;
  final String checksum;
  final int version;
  final String originDevice;
  const SyncQueueData(
      {required this.id,
      required this.entityType,
      required this.entityIdLocal,
      this.entityIdRemote,
      required this.operation,
      required this.payload,
      required this.status,
      required this.retryCount,
      required this.maxRetries,
      required this.createdAt,
      this.lastAttemptAt,
      this.errorMessage,
      required this.checksum,
      required this.version,
      required this.originDevice});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id_local'] = Variable<String>(entityIdLocal);
    if (!nullToAbsent || entityIdRemote != null) {
      map['entity_id_remote'] = Variable<int>(entityIdRemote);
    }
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    map['max_retries'] = Variable<int>(maxRetries);
    map['created_at'] = Variable<String>(createdAt);
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<String>(lastAttemptAt);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['checksum'] = Variable<String>(checksum);
    map['version'] = Variable<int>(version);
    map['origin_device'] = Variable<String>(originDevice);
    return map;
  }

  SyncQueueCompanion toCompanion(bool nullToAbsent) {
    return SyncQueueCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityIdLocal: Value(entityIdLocal),
      entityIdRemote: entityIdRemote == null && nullToAbsent
          ? const Value.absent()
          : Value(entityIdRemote),
      operation: Value(operation),
      payload: Value(payload),
      status: Value(status),
      retryCount: Value(retryCount),
      maxRetries: Value(maxRetries),
      createdAt: Value(createdAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      checksum: Value(checksum),
      version: Value(version),
      originDevice: Value(originDevice),
    );
  }

  factory SyncQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncQueueData(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityIdLocal: serializer.fromJson<String>(json['entityIdLocal']),
      entityIdRemote: serializer.fromJson<int?>(json['entityIdRemote']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      maxRetries: serializer.fromJson<int>(json['maxRetries']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      lastAttemptAt: serializer.fromJson<String?>(json['lastAttemptAt']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      checksum: serializer.fromJson<String>(json['checksum']),
      version: serializer.fromJson<int>(json['version']),
      originDevice: serializer.fromJson<String>(json['originDevice']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityIdLocal': serializer.toJson<String>(entityIdLocal),
      'entityIdRemote': serializer.toJson<int?>(entityIdRemote),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'maxRetries': serializer.toJson<int>(maxRetries),
      'createdAt': serializer.toJson<String>(createdAt),
      'lastAttemptAt': serializer.toJson<String?>(lastAttemptAt),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'checksum': serializer.toJson<String>(checksum),
      'version': serializer.toJson<int>(version),
      'originDevice': serializer.toJson<String>(originDevice),
    };
  }

  SyncQueueData copyWith(
          {int? id,
          String? entityType,
          String? entityIdLocal,
          Value<int?> entityIdRemote = const Value.absent(),
          String? operation,
          String? payload,
          String? status,
          int? retryCount,
          int? maxRetries,
          String? createdAt,
          Value<String?> lastAttemptAt = const Value.absent(),
          Value<String?> errorMessage = const Value.absent(),
          String? checksum,
          int? version,
          String? originDevice}) =>
      SyncQueueData(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityIdLocal: entityIdLocal ?? this.entityIdLocal,
        entityIdRemote:
            entityIdRemote.present ? entityIdRemote.value : this.entityIdRemote,
        operation: operation ?? this.operation,
        payload: payload ?? this.payload,
        status: status ?? this.status,
        retryCount: retryCount ?? this.retryCount,
        maxRetries: maxRetries ?? this.maxRetries,
        createdAt: createdAt ?? this.createdAt,
        lastAttemptAt:
            lastAttemptAt.present ? lastAttemptAt.value : this.lastAttemptAt,
        errorMessage:
            errorMessage.present ? errorMessage.value : this.errorMessage,
        checksum: checksum ?? this.checksum,
        version: version ?? this.version,
        originDevice: originDevice ?? this.originDevice,
      );
  SyncQueueData copyWithCompanion(SyncQueueCompanion data) {
    return SyncQueueData(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityIdLocal: data.entityIdLocal.present
          ? data.entityIdLocal.value
          : this.entityIdLocal,
      entityIdRemote: data.entityIdRemote.present
          ? data.entityIdRemote.value
          : this.entityIdRemote,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      status: data.status.present ? data.status.value : this.status,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      maxRetries:
          data.maxRetries.present ? data.maxRetries.value : this.maxRetries,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      version: data.version.present ? data.version.value : this.version,
      originDevice: data.originDevice.present
          ? data.originDevice.value
          : this.originDevice,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueData(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityIdLocal: $entityIdLocal, ')
          ..write('entityIdRemote: $entityIdRemote, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('checksum: $checksum, ')
          ..write('version: $version, ')
          ..write('originDevice: $originDevice')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      entityType,
      entityIdLocal,
      entityIdRemote,
      operation,
      payload,
      status,
      retryCount,
      maxRetries,
      createdAt,
      lastAttemptAt,
      errorMessage,
      checksum,
      version,
      originDevice);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncQueueData &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityIdLocal == this.entityIdLocal &&
          other.entityIdRemote == this.entityIdRemote &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.maxRetries == this.maxRetries &&
          other.createdAt == this.createdAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.errorMessage == this.errorMessage &&
          other.checksum == this.checksum &&
          other.version == this.version &&
          other.originDevice == this.originDevice);
}

class SyncQueueCompanion extends UpdateCompanion<SyncQueueData> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<String> entityIdLocal;
  final Value<int?> entityIdRemote;
  final Value<String> operation;
  final Value<String> payload;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<int> maxRetries;
  final Value<String> createdAt;
  final Value<String?> lastAttemptAt;
  final Value<String?> errorMessage;
  final Value<String> checksum;
  final Value<int> version;
  final Value<String> originDevice;
  const SyncQueueCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityIdLocal = const Value.absent(),
    this.entityIdRemote = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.maxRetries = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.checksum = const Value.absent(),
    this.version = const Value.absent(),
    this.originDevice = const Value.absent(),
  });
  SyncQueueCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required String entityIdLocal,
    this.entityIdRemote = const Value.absent(),
    required String operation,
    required String payload,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.maxRetries = const Value.absent(),
    required String createdAt,
    this.lastAttemptAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    required String checksum,
    this.version = const Value.absent(),
    required String originDevice,
  })  : entityType = Value(entityType),
        entityIdLocal = Value(entityIdLocal),
        operation = Value(operation),
        payload = Value(payload),
        createdAt = Value(createdAt),
        checksum = Value(checksum),
        originDevice = Value(originDevice);
  static Insertable<SyncQueueData> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<String>? entityIdLocal,
    Expression<int>? entityIdRemote,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<int>? maxRetries,
    Expression<String>? createdAt,
    Expression<String>? lastAttemptAt,
    Expression<String>? errorMessage,
    Expression<String>? checksum,
    Expression<int>? version,
    Expression<String>? originDevice,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entity_type': entityType,
      if (entityIdLocal != null) 'entity_id_local': entityIdLocal,
      if (entityIdRemote != null) 'entity_id_remote': entityIdRemote,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (maxRetries != null) 'max_retries': maxRetries,
      if (createdAt != null) 'created_at': createdAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (errorMessage != null) 'error_message': errorMessage,
      if (checksum != null) 'checksum': checksum,
      if (version != null) 'version': version,
      if (originDevice != null) 'origin_device': originDevice,
    });
  }

  SyncQueueCompanion copyWith(
      {Value<int>? id,
      Value<String>? entityType,
      Value<String>? entityIdLocal,
      Value<int?>? entityIdRemote,
      Value<String>? operation,
      Value<String>? payload,
      Value<String>? status,
      Value<int>? retryCount,
      Value<int>? maxRetries,
      Value<String>? createdAt,
      Value<String?>? lastAttemptAt,
      Value<String?>? errorMessage,
      Value<String>? checksum,
      Value<int>? version,
      Value<String>? originDevice}) {
    return SyncQueueCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityIdLocal: entityIdLocal ?? this.entityIdLocal,
      entityIdRemote: entityIdRemote ?? this.entityIdRemote,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      maxRetries: maxRetries ?? this.maxRetries,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      errorMessage: errorMessage ?? this.errorMessage,
      checksum: checksum ?? this.checksum,
      version: version ?? this.version,
      originDevice: originDevice ?? this.originDevice,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityIdLocal.present) {
      map['entity_id_local'] = Variable<String>(entityIdLocal.value);
    }
    if (entityIdRemote.present) {
      map['entity_id_remote'] = Variable<int>(entityIdRemote.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (maxRetries.present) {
      map['max_retries'] = Variable<int>(maxRetries.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<String>(lastAttemptAt.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (originDevice.present) {
      map['origin_device'] = Variable<String>(originDevice.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncQueueCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityIdLocal: $entityIdLocal, ')
          ..write('entityIdRemote: $entityIdRemote, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('maxRetries: $maxRetries, ')
          ..write('createdAt: $createdAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('checksum: $checksum, ')
          ..write('version: $version, ')
          ..write('originDevice: $originDevice')
          ..write(')'))
        .toString();
  }
}

class $SyncLogTable extends SyncLog with TableInfo<$SyncLogTable, SyncLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
      'started_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _finishedAtMeta =
      const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<String> finishedAt = GeneratedColumn<String>(
      'finished_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _totalItemsMeta =
      const VerificationMeta('totalItems');
  @override
  late final GeneratedColumn<int> totalItems = GeneratedColumn<int>(
      'total_items', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _successMeta =
      const VerificationMeta('success');
  @override
  late final GeneratedColumn<int> success = GeneratedColumn<int>(
      'success', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _conflictsMeta =
      const VerificationMeta('conflicts');
  @override
  late final GeneratedColumn<int> conflicts = GeneratedColumn<int>(
      'conflicts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _errorsMeta = const VerificationMeta('errors');
  @override
  late final GeneratedColumn<int> errors = GeneratedColumn<int>(
      'errors', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        syncId,
        startedAt,
        finishedAt,
        totalItems,
        success,
        conflicts,
        errors,
        status
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_log';
  @override
  VerificationContext validateIntegrity(Insertable<SyncLogData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
          _finishedAtMeta,
          finishedAt.isAcceptableOrUnknown(
              data['finished_at']!, _finishedAtMeta));
    }
    if (data.containsKey('total_items')) {
      context.handle(
          _totalItemsMeta,
          totalItems.isAcceptableOrUnknown(
              data['total_items']!, _totalItemsMeta));
    }
    if (data.containsKey('success')) {
      context.handle(_successMeta,
          success.isAcceptableOrUnknown(data['success']!, _successMeta));
    }
    if (data.containsKey('conflicts')) {
      context.handle(_conflictsMeta,
          conflicts.isAcceptableOrUnknown(data['conflicts']!, _conflictsMeta));
    }
    if (data.containsKey('errors')) {
      context.handle(_errorsMeta,
          errors.isAcceptableOrUnknown(data['errors']!, _errorsMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLogData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}started_at'])!,
      finishedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}finished_at']),
      totalItems: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_items'])!,
      success: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}success'])!,
      conflicts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}conflicts'])!,
      errors: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}errors'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
    );
  }

  @override
  $SyncLogTable createAlias(String alias) {
    return $SyncLogTable(attachedDatabase, alias);
  }
}

class SyncLogData extends DataClass implements Insertable<SyncLogData> {
  final int id;
  final String syncId;
  final String startedAt;
  final String? finishedAt;
  final int totalItems;
  final int success;
  final int conflicts;
  final int errors;
  final String status;
  const SyncLogData(
      {required this.id,
      required this.syncId,
      required this.startedAt,
      this.finishedAt,
      required this.totalItems,
      required this.success,
      required this.conflicts,
      required this.errors,
      required this.status});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sync_id'] = Variable<String>(syncId);
    map['started_at'] = Variable<String>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<String>(finishedAt);
    }
    map['total_items'] = Variable<int>(totalItems);
    map['success'] = Variable<int>(success);
    map['conflicts'] = Variable<int>(conflicts);
    map['errors'] = Variable<int>(errors);
    map['status'] = Variable<String>(status);
    return map;
  }

  SyncLogCompanion toCompanion(bool nullToAbsent) {
    return SyncLogCompanion(
      id: Value(id),
      syncId: Value(syncId),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      totalItems: Value(totalItems),
      success: Value(success),
      conflicts: Value(conflicts),
      errors: Value(errors),
      status: Value(status),
    );
  }

  factory SyncLogData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLogData(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String>(json['syncId']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      finishedAt: serializer.fromJson<String?>(json['finishedAt']),
      totalItems: serializer.fromJson<int>(json['totalItems']),
      success: serializer.fromJson<int>(json['success']),
      conflicts: serializer.fromJson<int>(json['conflicts']),
      errors: serializer.fromJson<int>(json['errors']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String>(syncId),
      'startedAt': serializer.toJson<String>(startedAt),
      'finishedAt': serializer.toJson<String?>(finishedAt),
      'totalItems': serializer.toJson<int>(totalItems),
      'success': serializer.toJson<int>(success),
      'conflicts': serializer.toJson<int>(conflicts),
      'errors': serializer.toJson<int>(errors),
      'status': serializer.toJson<String>(status),
    };
  }

  SyncLogData copyWith(
          {int? id,
          String? syncId,
          String? startedAt,
          Value<String?> finishedAt = const Value.absent(),
          int? totalItems,
          int? success,
          int? conflicts,
          int? errors,
          String? status}) =>
      SyncLogData(
        id: id ?? this.id,
        syncId: syncId ?? this.syncId,
        startedAt: startedAt ?? this.startedAt,
        finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
        totalItems: totalItems ?? this.totalItems,
        success: success ?? this.success,
        conflicts: conflicts ?? this.conflicts,
        errors: errors ?? this.errors,
        status: status ?? this.status,
      );
  SyncLogData copyWithCompanion(SyncLogCompanion data) {
    return SyncLogData(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt:
          data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
      totalItems:
          data.totalItems.present ? data.totalItems.value : this.totalItems,
      success: data.success.present ? data.success.value : this.success,
      conflicts: data.conflicts.present ? data.conflicts.value : this.conflicts,
      errors: data.errors.present ? data.errors.value : this.errors,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogData(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('totalItems: $totalItems, ')
          ..write('success: $success, ')
          ..write('conflicts: $conflicts, ')
          ..write('errors: $errors, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, syncId, startedAt, finishedAt, totalItems,
      success, conflicts, errors, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLogData &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.totalItems == this.totalItems &&
          other.success == this.success &&
          other.conflicts == this.conflicts &&
          other.errors == this.errors &&
          other.status == this.status);
}

class SyncLogCompanion extends UpdateCompanion<SyncLogData> {
  final Value<int> id;
  final Value<String> syncId;
  final Value<String> startedAt;
  final Value<String?> finishedAt;
  final Value<int> totalItems;
  final Value<int> success;
  final Value<int> conflicts;
  final Value<int> errors;
  final Value<String> status;
  const SyncLogCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.totalItems = const Value.absent(),
    this.success = const Value.absent(),
    this.conflicts = const Value.absent(),
    this.errors = const Value.absent(),
    this.status = const Value.absent(),
  });
  SyncLogCompanion.insert({
    this.id = const Value.absent(),
    required String syncId,
    required String startedAt,
    this.finishedAt = const Value.absent(),
    this.totalItems = const Value.absent(),
    this.success = const Value.absent(),
    this.conflicts = const Value.absent(),
    this.errors = const Value.absent(),
    required String status,
  })  : syncId = Value(syncId),
        startedAt = Value(startedAt),
        status = Value(status);
  static Insertable<SyncLogData> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<String>? startedAt,
    Expression<String>? finishedAt,
    Expression<int>? totalItems,
    Expression<int>? success,
    Expression<int>? conflicts,
    Expression<int>? errors,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (totalItems != null) 'total_items': totalItems,
      if (success != null) 'success': success,
      if (conflicts != null) 'conflicts': conflicts,
      if (errors != null) 'errors': errors,
      if (status != null) 'status': status,
    });
  }

  SyncLogCompanion copyWith(
      {Value<int>? id,
      Value<String>? syncId,
      Value<String>? startedAt,
      Value<String?>? finishedAt,
      Value<int>? totalItems,
      Value<int>? success,
      Value<int>? conflicts,
      Value<int>? errors,
      Value<String>? status}) {
    return SyncLogCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      totalItems: totalItems ?? this.totalItems,
      success: success ?? this.success,
      conflicts: conflicts ?? this.conflicts,
      errors: errors ?? this.errors,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<String>(finishedAt.value);
    }
    if (totalItems.present) {
      map['total_items'] = Variable<int>(totalItems.value);
    }
    if (success.present) {
      map['success'] = Variable<int>(success.value);
    }
    if (conflicts.present) {
      map['conflicts'] = Variable<int>(conflicts.value);
    }
    if (errors.present) {
      map['errors'] = Variable<int>(errors.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('totalItems: $totalItems, ')
          ..write('success: $success, ')
          ..write('conflicts: $conflicts, ')
          ..write('errors: $errors, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $IdMappingTable extends IdMapping
    with TableInfo<$IdMappingTable, IdMappingData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IdMappingTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localUuidMeta =
      const VerificationMeta('localUuid');
  @override
  late final GeneratedColumn<String> localUuid = GeneratedColumn<String>(
      'local_uuid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _remoteIdMeta =
      const VerificationMeta('remoteId');
  @override
  late final GeneratedColumn<int> remoteId = GeneratedColumn<int>(
      'remote_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
      'synced_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [localUuid, remoteId, entityType, syncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'id_mapping';
  @override
  VerificationContext validateIntegrity(Insertable<IdMappingData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_uuid')) {
      context.handle(_localUuidMeta,
          localUuid.isAcceptableOrUnknown(data['local_uuid']!, _localUuidMeta));
    } else if (isInserting) {
      context.missing(_localUuidMeta);
    }
    if (data.containsKey('remote_id')) {
      context.handle(_remoteIdMeta,
          remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta));
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localUuid};
  @override
  IdMappingData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IdMappingData(
      localUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_uuid'])!,
      remoteId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}remote_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synced_at'])!,
    );
  }

  @override
  $IdMappingTable createAlias(String alias) {
    return $IdMappingTable(attachedDatabase, alias);
  }
}

class IdMappingData extends DataClass implements Insertable<IdMappingData> {
  final String localUuid;
  final int remoteId;
  final String entityType;
  final String syncedAt;
  const IdMappingData(
      {required this.localUuid,
      required this.remoteId,
      required this.entityType,
      required this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_uuid'] = Variable<String>(localUuid);
    map['remote_id'] = Variable<int>(remoteId);
    map['entity_type'] = Variable<String>(entityType);
    map['synced_at'] = Variable<String>(syncedAt);
    return map;
  }

  IdMappingCompanion toCompanion(bool nullToAbsent) {
    return IdMappingCompanion(
      localUuid: Value(localUuid),
      remoteId: Value(remoteId),
      entityType: Value(entityType),
      syncedAt: Value(syncedAt),
    );
  }

  factory IdMappingData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IdMappingData(
      localUuid: serializer.fromJson<String>(json['localUuid']),
      remoteId: serializer.fromJson<int>(json['remoteId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      syncedAt: serializer.fromJson<String>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localUuid': serializer.toJson<String>(localUuid),
      'remoteId': serializer.toJson<int>(remoteId),
      'entityType': serializer.toJson<String>(entityType),
      'syncedAt': serializer.toJson<String>(syncedAt),
    };
  }

  IdMappingData copyWith(
          {String? localUuid,
          int? remoteId,
          String? entityType,
          String? syncedAt}) =>
      IdMappingData(
        localUuid: localUuid ?? this.localUuid,
        remoteId: remoteId ?? this.remoteId,
        entityType: entityType ?? this.entityType,
        syncedAt: syncedAt ?? this.syncedAt,
      );
  IdMappingData copyWithCompanion(IdMappingCompanion data) {
    return IdMappingData(
      localUuid: data.localUuid.present ? data.localUuid.value : this.localUuid,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IdMappingData(')
          ..write('localUuid: $localUuid, ')
          ..write('remoteId: $remoteId, ')
          ..write('entityType: $entityType, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(localUuid, remoteId, entityType, syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IdMappingData &&
          other.localUuid == this.localUuid &&
          other.remoteId == this.remoteId &&
          other.entityType == this.entityType &&
          other.syncedAt == this.syncedAt);
}

class IdMappingCompanion extends UpdateCompanion<IdMappingData> {
  final Value<String> localUuid;
  final Value<int> remoteId;
  final Value<String> entityType;
  final Value<String> syncedAt;
  final Value<int> rowid;
  const IdMappingCompanion({
    this.localUuid = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IdMappingCompanion.insert({
    required String localUuid,
    required int remoteId,
    required String entityType,
    required String syncedAt,
    this.rowid = const Value.absent(),
  })  : localUuid = Value(localUuid),
        remoteId = Value(remoteId),
        entityType = Value(entityType),
        syncedAt = Value(syncedAt);
  static Insertable<IdMappingData> custom({
    Expression<String>? localUuid,
    Expression<int>? remoteId,
    Expression<String>? entityType,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (localUuid != null) 'local_uuid': localUuid,
      if (remoteId != null) 'remote_id': remoteId,
      if (entityType != null) 'entity_type': entityType,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IdMappingCompanion copyWith(
      {Value<String>? localUuid,
      Value<int>? remoteId,
      Value<String>? entityType,
      Value<String>? syncedAt,
      Value<int>? rowid}) {
    return IdMappingCompanion(
      localUuid: localUuid ?? this.localUuid,
      remoteId: remoteId ?? this.remoteId,
      entityType: entityType ?? this.entityType,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localUuid.present) {
      map['local_uuid'] = Variable<String>(localUuid.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<int>(remoteId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IdMappingCompanion(')
          ..write('localUuid: $localUuid, ')
          ..write('remoteId: $remoteId, ')
          ..write('entityType: $entityType, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMetadataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataData extends DataClass
    implements Insertable<SyncMetadataData> {
  final String key;
  final String value;
  final String updatedAt;
  const SyncMetadataData(
      {required this.key, required this.value, required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncMetadataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  SyncMetadataData copyWith({String? key, String? value, String? updatedAt}) =>
      SyncMetadataData(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SyncMetadataData copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataData(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataData &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataData> {
  final Value<String> key;
  final Value<String> value;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String key,
    required String value,
    required String updatedAt,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value),
        updatedAt = Value(updatedAt);
  static Insertable<SyncMetadataData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataCompanion copyWith(
      {Value<String>? key,
      Value<String>? value,
      Value<String>? updatedAt,
      Value<int>? rowid}) {
    return SyncMetadataCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$DeFuloDatabase extends GeneratedDatabase {
  _$DeFuloDatabase(QueryExecutor e) : super(e);
  $DeFuloDatabaseManager get managers => $DeFuloDatabaseManager(this);
  late final $UsuariosLocalTable usuariosLocal = $UsuariosLocalTable(this);
  late final $FazendasLocalTable fazendasLocal = $FazendasLocalTable(this);
  late final $TalhoesLocalTable talhoesLocal = $TalhoesLocalTable(this);
  late final $SafrasLocalTable safrasLocal = $SafrasLocalTable(this);
  late final $EventosManejosLocalTable eventosManejosLocal =
      $EventosManejosLocalTable(this);
  late final $InspecoesCampoLocalTable inspecoesCampoLocal =
      $InspecoesCampoLocalTable(this);
  late final $SyncQueueTable syncQueue = $SyncQueueTable(this);
  late final $SyncLogTable syncLog = $SyncLogTable(this);
  late final $IdMappingTable idMapping = $IdMappingTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        usuariosLocal,
        fazendasLocal,
        talhoesLocal,
        safrasLocal,
        eventosManejosLocal,
        inspecoesCampoLocal,
        syncQueue,
        syncLog,
        idMapping,
        syncMetadata
      ];
}

typedef $$UsuariosLocalTableCreateCompanionBuilder = UsuariosLocalCompanion
    Function({
  Value<int> id,
  required String email,
  required String nome,
  required String perfil,
  Value<String?> cpf,
  Value<String?> telefone,
  required String createdAt,
  required String updatedAt,
});
typedef $$UsuariosLocalTableUpdateCompanionBuilder = UsuariosLocalCompanion
    Function({
  Value<int> id,
  Value<String> email,
  Value<String> nome,
  Value<String> perfil,
  Value<String?> cpf,
  Value<String?> telefone,
  Value<String> createdAt,
  Value<String> updatedAt,
});

final class $$UsuariosLocalTableReferences extends BaseReferences<
    _$DeFuloDatabase, $UsuariosLocalTable, UsuariosLocalData> {
  $$UsuariosLocalTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FazendasLocalTable, List<FazendasLocalData>>
      _fazendasLocalRefsTable(_$DeFuloDatabase db) =>
          MultiTypedResultKey.fromTable(db.fazendasLocal,
              aliasName: $_aliasNameGenerator(
                  db.usuariosLocal.id, db.fazendasLocal.produtorId));

  $$FazendasLocalTableProcessedTableManager get fazendasLocalRefs {
    final manager = $$FazendasLocalTableTableManager($_db, $_db.fazendasLocal)
        .filter((f) => f.produtorId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_fazendasLocalRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$UsuariosLocalTableFilterComposer
    extends Composer<_$DeFuloDatabase, $UsuariosLocalTable> {
  $$UsuariosLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nome => $composableBuilder(
      column: $table.nome, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get perfil => $composableBuilder(
      column: $table.perfil, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cpf => $composableBuilder(
      column: $table.cpf, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get telefone => $composableBuilder(
      column: $table.telefone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> fazendasLocalRefs(
      Expression<bool> Function($$FazendasLocalTableFilterComposer f) f) {
    final $$FazendasLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.produtorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableFilterComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UsuariosLocalTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $UsuariosLocalTable> {
  $$UsuariosLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nome => $composableBuilder(
      column: $table.nome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get perfil => $composableBuilder(
      column: $table.perfil, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cpf => $composableBuilder(
      column: $table.cpf, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get telefone => $composableBuilder(
      column: $table.telefone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$UsuariosLocalTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $UsuariosLocalTable> {
  $$UsuariosLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get perfil =>
      $composableBuilder(column: $table.perfil, builder: (column) => column);

  GeneratedColumn<String> get cpf =>
      $composableBuilder(column: $table.cpf, builder: (column) => column);

  GeneratedColumn<String> get telefone =>
      $composableBuilder(column: $table.telefone, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> fazendasLocalRefs<T extends Object>(
      Expression<T> Function($$FazendasLocalTableAnnotationComposer a) f) {
    final $$FazendasLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.produtorId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UsuariosLocalTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $UsuariosLocalTable,
    UsuariosLocalData,
    $$UsuariosLocalTableFilterComposer,
    $$UsuariosLocalTableOrderingComposer,
    $$UsuariosLocalTableAnnotationComposer,
    $$UsuariosLocalTableCreateCompanionBuilder,
    $$UsuariosLocalTableUpdateCompanionBuilder,
    (UsuariosLocalData, $$UsuariosLocalTableReferences),
    UsuariosLocalData,
    PrefetchHooks Function({bool fazendasLocalRefs})> {
  $$UsuariosLocalTableTableManager(
      _$DeFuloDatabase db, $UsuariosLocalTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosLocalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> nome = const Value.absent(),
            Value<String> perfil = const Value.absent(),
            Value<String?> cpf = const Value.absent(),
            Value<String?> telefone = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
          }) =>
              UsuariosLocalCompanion(
            id: id,
            email: email,
            nome: nome,
            perfil: perfil,
            cpf: cpf,
            telefone: telefone,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String email,
            required String nome,
            required String perfil,
            Value<String?> cpf = const Value.absent(),
            Value<String?> telefone = const Value.absent(),
            required String createdAt,
            required String updatedAt,
          }) =>
              UsuariosLocalCompanion.insert(
            id: id,
            email: email,
            nome: nome,
            perfil: perfil,
            cpf: cpf,
            telefone: telefone,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$UsuariosLocalTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({fazendasLocalRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (fazendasLocalRefs) db.fazendasLocal
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (fazendasLocalRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$UsuariosLocalTableReferences
                            ._fazendasLocalRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UsuariosLocalTableReferences(db, table, p0)
                                .fazendasLocalRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.produtorId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$UsuariosLocalTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $UsuariosLocalTable,
    UsuariosLocalData,
    $$UsuariosLocalTableFilterComposer,
    $$UsuariosLocalTableOrderingComposer,
    $$UsuariosLocalTableAnnotationComposer,
    $$UsuariosLocalTableCreateCompanionBuilder,
    $$UsuariosLocalTableUpdateCompanionBuilder,
    (UsuariosLocalData, $$UsuariosLocalTableReferences),
    UsuariosLocalData,
    PrefetchHooks Function({bool fazendasLocalRefs})>;
typedef $$FazendasLocalTableCreateCompanionBuilder = FazendasLocalCompanion
    Function({
  Value<int> id,
  required String nome,
  Value<String?> localizacao,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> areaTotal,
  required int produtorId,
  required String createdAt,
  required String updatedAt,
});
typedef $$FazendasLocalTableUpdateCompanionBuilder = FazendasLocalCompanion
    Function({
  Value<int> id,
  Value<String> nome,
  Value<String?> localizacao,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> areaTotal,
  Value<int> produtorId,
  Value<String> createdAt,
  Value<String> updatedAt,
});

final class $$FazendasLocalTableReferences extends BaseReferences<
    _$DeFuloDatabase, $FazendasLocalTable, FazendasLocalData> {
  $$FazendasLocalTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosLocalTable _produtorIdTable(_$DeFuloDatabase db) =>
      db.usuariosLocal.createAlias($_aliasNameGenerator(
          db.fazendasLocal.produtorId, db.usuariosLocal.id));

  $$UsuariosLocalTableProcessedTableManager? get produtorId {
    if ($_item.produtorId == null) return null;
    final manager = $$UsuariosLocalTableTableManager($_db, $_db.usuariosLocal)
        .filter((f) => f.id($_item.produtorId!));
    final item = $_typedResult.readTableOrNull(_produtorIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$TalhoesLocalTable, List<TalhoesLocalData>>
      _talhoesLocalRefsTable(_$DeFuloDatabase db) =>
          MultiTypedResultKey.fromTable(db.talhoesLocal,
              aliasName: $_aliasNameGenerator(
                  db.fazendasLocal.id, db.talhoesLocal.fazendaId));

  $$TalhoesLocalTableProcessedTableManager get talhoesLocalRefs {
    final manager = $$TalhoesLocalTableTableManager($_db, $_db.talhoesLocal)
        .filter((f) => f.fazendaId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_talhoesLocalRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$InspecoesCampoLocalTable,
      List<InspecoesCampoLocalData>> _inspecoesCampoLocalRefsTable(
          _$DeFuloDatabase db) =>
      MultiTypedResultKey.fromTable(db.inspecoesCampoLocal,
          aliasName: $_aliasNameGenerator(
              db.fazendasLocal.id, db.inspecoesCampoLocal.fazendaId));

  $$InspecoesCampoLocalTableProcessedTableManager get inspecoesCampoLocalRefs {
    final manager =
        $$InspecoesCampoLocalTableTableManager($_db, $_db.inspecoesCampoLocal)
            .filter((f) => f.fazendaId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_inspecoesCampoLocalRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$FazendasLocalTableFilterComposer
    extends Composer<_$DeFuloDatabase, $FazendasLocalTable> {
  $$FazendasLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nome => $composableBuilder(
      column: $table.nome, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localizacao => $composableBuilder(
      column: $table.localizacao, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get areaTotal => $composableBuilder(
      column: $table.areaTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$UsuariosLocalTableFilterComposer get produtorId {
    final $$UsuariosLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.produtorId,
        referencedTable: $db.usuariosLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsuariosLocalTableFilterComposer(
              $db: $db,
              $table: $db.usuariosLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> talhoesLocalRefs(
      Expression<bool> Function($$TalhoesLocalTableFilterComposer f) f) {
    final $$TalhoesLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.fazendaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableFilterComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> inspecoesCampoLocalRefs(
      Expression<bool> Function($$InspecoesCampoLocalTableFilterComposer f) f) {
    final $$InspecoesCampoLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.inspecoesCampoLocal,
        getReferencedColumn: (t) => t.fazendaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InspecoesCampoLocalTableFilterComposer(
              $db: $db,
              $table: $db.inspecoesCampoLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$FazendasLocalTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $FazendasLocalTable> {
  $$FazendasLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nome => $composableBuilder(
      column: $table.nome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localizacao => $composableBuilder(
      column: $table.localizacao, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get areaTotal => $composableBuilder(
      column: $table.areaTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$UsuariosLocalTableOrderingComposer get produtorId {
    final $$UsuariosLocalTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.produtorId,
        referencedTable: $db.usuariosLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsuariosLocalTableOrderingComposer(
              $db: $db,
              $table: $db.usuariosLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FazendasLocalTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $FazendasLocalTable> {
  $$FazendasLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get localizacao => $composableBuilder(
      column: $table.localizacao, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get areaTotal =>
      $composableBuilder(column: $table.areaTotal, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$UsuariosLocalTableAnnotationComposer get produtorId {
    final $$UsuariosLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.produtorId,
        referencedTable: $db.usuariosLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UsuariosLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.usuariosLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> talhoesLocalRefs<T extends Object>(
      Expression<T> Function($$TalhoesLocalTableAnnotationComposer a) f) {
    final $$TalhoesLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.fazendaId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> inspecoesCampoLocalRefs<T extends Object>(
      Expression<T> Function($$InspecoesCampoLocalTableAnnotationComposer a)
          f) {
    final $$InspecoesCampoLocalTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.inspecoesCampoLocal,
            getReferencedColumn: (t) => t.fazendaId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InspecoesCampoLocalTableAnnotationComposer(
                  $db: $db,
                  $table: $db.inspecoesCampoLocal,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$FazendasLocalTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $FazendasLocalTable,
    FazendasLocalData,
    $$FazendasLocalTableFilterComposer,
    $$FazendasLocalTableOrderingComposer,
    $$FazendasLocalTableAnnotationComposer,
    $$FazendasLocalTableCreateCompanionBuilder,
    $$FazendasLocalTableUpdateCompanionBuilder,
    (FazendasLocalData, $$FazendasLocalTableReferences),
    FazendasLocalData,
    PrefetchHooks Function(
        {bool produtorId,
        bool talhoesLocalRefs,
        bool inspecoesCampoLocalRefs})> {
  $$FazendasLocalTableTableManager(
      _$DeFuloDatabase db, $FazendasLocalTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FazendasLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FazendasLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FazendasLocalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> nome = const Value.absent(),
            Value<String?> localizacao = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<double?> areaTotal = const Value.absent(),
            Value<int> produtorId = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
          }) =>
              FazendasLocalCompanion(
            id: id,
            nome: nome,
            localizacao: localizacao,
            latitude: latitude,
            longitude: longitude,
            areaTotal: areaTotal,
            produtorId: produtorId,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String nome,
            Value<String?> localizacao = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<double?> areaTotal = const Value.absent(),
            required int produtorId,
            required String createdAt,
            required String updatedAt,
          }) =>
              FazendasLocalCompanion.insert(
            id: id,
            nome: nome,
            localizacao: localizacao,
            latitude: latitude,
            longitude: longitude,
            areaTotal: areaTotal,
            produtorId: produtorId,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$FazendasLocalTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {produtorId = false,
              talhoesLocalRefs = false,
              inspecoesCampoLocalRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (talhoesLocalRefs) db.talhoesLocal,
                if (inspecoesCampoLocalRefs) db.inspecoesCampoLocal
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (produtorId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.produtorId,
                    referencedTable:
                        $$FazendasLocalTableReferences._produtorIdTable(db),
                    referencedColumn:
                        $$FazendasLocalTableReferences._produtorIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (talhoesLocalRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$FazendasLocalTableReferences
                            ._talhoesLocalRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$FazendasLocalTableReferences(db, table, p0)
                                .talhoesLocalRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.fazendaId == item.id),
                        typedResults: items),
                  if (inspecoesCampoLocalRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$FazendasLocalTableReferences
                            ._inspecoesCampoLocalRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$FazendasLocalTableReferences(db, table, p0)
                                .inspecoesCampoLocalRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.fazendaId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$FazendasLocalTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $FazendasLocalTable,
    FazendasLocalData,
    $$FazendasLocalTableFilterComposer,
    $$FazendasLocalTableOrderingComposer,
    $$FazendasLocalTableAnnotationComposer,
    $$FazendasLocalTableCreateCompanionBuilder,
    $$FazendasLocalTableUpdateCompanionBuilder,
    (FazendasLocalData, $$FazendasLocalTableReferences),
    FazendasLocalData,
    PrefetchHooks Function(
        {bool produtorId,
        bool talhoesLocalRefs,
        bool inspecoesCampoLocalRefs})>;
typedef $$TalhoesLocalTableCreateCompanionBuilder = TalhoesLocalCompanion
    Function({
  Value<int> id,
  required int fazendaId,
  required String nome,
  Value<double?> area,
  Value<String?> culturaAtual,
  Value<String?> status,
  Value<double?> umidadeSolo,
  Value<double?> temperatura,
  Value<String?> dataUltimoEvento,
  required String createdAt,
  required String updatedAt,
});
typedef $$TalhoesLocalTableUpdateCompanionBuilder = TalhoesLocalCompanion
    Function({
  Value<int> id,
  Value<int> fazendaId,
  Value<String> nome,
  Value<double?> area,
  Value<String?> culturaAtual,
  Value<String?> status,
  Value<double?> umidadeSolo,
  Value<double?> temperatura,
  Value<String?> dataUltimoEvento,
  Value<String> createdAt,
  Value<String> updatedAt,
});

final class $$TalhoesLocalTableReferences extends BaseReferences<
    _$DeFuloDatabase, $TalhoesLocalTable, TalhoesLocalData> {
  $$TalhoesLocalTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FazendasLocalTable _fazendaIdTable(_$DeFuloDatabase db) =>
      db.fazendasLocal.createAlias(
          $_aliasNameGenerator(db.talhoesLocal.fazendaId, db.fazendasLocal.id));

  $$FazendasLocalTableProcessedTableManager? get fazendaId {
    if ($_item.fazendaId == null) return null;
    final manager = $$FazendasLocalTableTableManager($_db, $_db.fazendasLocal)
        .filter((f) => f.id($_item.fazendaId!));
    final item = $_typedResult.readTableOrNull(_fazendaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$SafrasLocalTable, List<SafrasLocalData>>
      _safrasLocalRefsTable(_$DeFuloDatabase db) =>
          MultiTypedResultKey.fromTable(db.safrasLocal,
              aliasName: $_aliasNameGenerator(
                  db.talhoesLocal.id, db.safrasLocal.talhaoId));

  $$SafrasLocalTableProcessedTableManager get safrasLocalRefs {
    final manager = $$SafrasLocalTableTableManager($_db, $_db.safrasLocal)
        .filter((f) => f.talhaoId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_safrasLocalRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$EventosManejosLocalTable,
      List<EventosManejosLocalData>> _eventosManejosLocalRefsTable(
          _$DeFuloDatabase db) =>
      MultiTypedResultKey.fromTable(db.eventosManejosLocal,
          aliasName: $_aliasNameGenerator(
              db.talhoesLocal.id, db.eventosManejosLocal.talhaoId));

  $$EventosManejosLocalTableProcessedTableManager get eventosManejosLocalRefs {
    final manager =
        $$EventosManejosLocalTableTableManager($_db, $_db.eventosManejosLocal)
            .filter((f) => f.talhaoId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_eventosManejosLocalRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$InspecoesCampoLocalTable,
      List<InspecoesCampoLocalData>> _inspecoesCampoLocalRefsTable(
          _$DeFuloDatabase db) =>
      MultiTypedResultKey.fromTable(db.inspecoesCampoLocal,
          aliasName: $_aliasNameGenerator(
              db.talhoesLocal.id, db.inspecoesCampoLocal.talhaoId));

  $$InspecoesCampoLocalTableProcessedTableManager get inspecoesCampoLocalRefs {
    final manager =
        $$InspecoesCampoLocalTableTableManager($_db, $_db.inspecoesCampoLocal)
            .filter((f) => f.talhaoId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_inspecoesCampoLocalRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$TalhoesLocalTableFilterComposer
    extends Composer<_$DeFuloDatabase, $TalhoesLocalTable> {
  $$TalhoesLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nome => $composableBuilder(
      column: $table.nome, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get area => $composableBuilder(
      column: $table.area, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get culturaAtual => $composableBuilder(
      column: $table.culturaAtual, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get umidadeSolo => $composableBuilder(
      column: $table.umidadeSolo, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get temperatura => $composableBuilder(
      column: $table.temperatura, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dataUltimoEvento => $composableBuilder(
      column: $table.dataUltimoEvento,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$FazendasLocalTableFilterComposer get fazendaId {
    final $$FazendasLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fazendaId,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableFilterComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> safrasLocalRefs(
      Expression<bool> Function($$SafrasLocalTableFilterComposer f) f) {
    final $$SafrasLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.safrasLocal,
        getReferencedColumn: (t) => t.talhaoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SafrasLocalTableFilterComposer(
              $db: $db,
              $table: $db.safrasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> eventosManejosLocalRefs(
      Expression<bool> Function($$EventosManejosLocalTableFilterComposer f) f) {
    final $$EventosManejosLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.eventosManejosLocal,
        getReferencedColumn: (t) => t.talhaoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EventosManejosLocalTableFilterComposer(
              $db: $db,
              $table: $db.eventosManejosLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> inspecoesCampoLocalRefs(
      Expression<bool> Function($$InspecoesCampoLocalTableFilterComposer f) f) {
    final $$InspecoesCampoLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.inspecoesCampoLocal,
        getReferencedColumn: (t) => t.talhaoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$InspecoesCampoLocalTableFilterComposer(
              $db: $db,
              $table: $db.inspecoesCampoLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$TalhoesLocalTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $TalhoesLocalTable> {
  $$TalhoesLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nome => $composableBuilder(
      column: $table.nome, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get area => $composableBuilder(
      column: $table.area, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get culturaAtual => $composableBuilder(
      column: $table.culturaAtual,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get umidadeSolo => $composableBuilder(
      column: $table.umidadeSolo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get temperatura => $composableBuilder(
      column: $table.temperatura, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dataUltimoEvento => $composableBuilder(
      column: $table.dataUltimoEvento,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$FazendasLocalTableOrderingComposer get fazendaId {
    final $$FazendasLocalTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fazendaId,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableOrderingComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TalhoesLocalTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $TalhoesLocalTable> {
  $$TalhoesLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<double> get area =>
      $composableBuilder(column: $table.area, builder: (column) => column);

  GeneratedColumn<String> get culturaAtual => $composableBuilder(
      column: $table.culturaAtual, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get umidadeSolo => $composableBuilder(
      column: $table.umidadeSolo, builder: (column) => column);

  GeneratedColumn<double> get temperatura => $composableBuilder(
      column: $table.temperatura, builder: (column) => column);

  GeneratedColumn<String> get dataUltimoEvento => $composableBuilder(
      column: $table.dataUltimoEvento, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$FazendasLocalTableAnnotationComposer get fazendaId {
    final $$FazendasLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fazendaId,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> safrasLocalRefs<T extends Object>(
      Expression<T> Function($$SafrasLocalTableAnnotationComposer a) f) {
    final $$SafrasLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.safrasLocal,
        getReferencedColumn: (t) => t.talhaoId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SafrasLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.safrasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> eventosManejosLocalRefs<T extends Object>(
      Expression<T> Function($$EventosManejosLocalTableAnnotationComposer a)
          f) {
    final $$EventosManejosLocalTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.eventosManejosLocal,
            getReferencedColumn: (t) => t.talhaoId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$EventosManejosLocalTableAnnotationComposer(
                  $db: $db,
                  $table: $db.eventosManejosLocal,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> inspecoesCampoLocalRefs<T extends Object>(
      Expression<T> Function($$InspecoesCampoLocalTableAnnotationComposer a)
          f) {
    final $$InspecoesCampoLocalTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.inspecoesCampoLocal,
            getReferencedColumn: (t) => t.talhaoId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$InspecoesCampoLocalTableAnnotationComposer(
                  $db: $db,
                  $table: $db.inspecoesCampoLocal,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$TalhoesLocalTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $TalhoesLocalTable,
    TalhoesLocalData,
    $$TalhoesLocalTableFilterComposer,
    $$TalhoesLocalTableOrderingComposer,
    $$TalhoesLocalTableAnnotationComposer,
    $$TalhoesLocalTableCreateCompanionBuilder,
    $$TalhoesLocalTableUpdateCompanionBuilder,
    (TalhoesLocalData, $$TalhoesLocalTableReferences),
    TalhoesLocalData,
    PrefetchHooks Function(
        {bool fazendaId,
        bool safrasLocalRefs,
        bool eventosManejosLocalRefs,
        bool inspecoesCampoLocalRefs})> {
  $$TalhoesLocalTableTableManager(_$DeFuloDatabase db, $TalhoesLocalTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TalhoesLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TalhoesLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TalhoesLocalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> fazendaId = const Value.absent(),
            Value<String> nome = const Value.absent(),
            Value<double?> area = const Value.absent(),
            Value<String?> culturaAtual = const Value.absent(),
            Value<String?> status = const Value.absent(),
            Value<double?> umidadeSolo = const Value.absent(),
            Value<double?> temperatura = const Value.absent(),
            Value<String?> dataUltimoEvento = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
          }) =>
              TalhoesLocalCompanion(
            id: id,
            fazendaId: fazendaId,
            nome: nome,
            area: area,
            culturaAtual: culturaAtual,
            status: status,
            umidadeSolo: umidadeSolo,
            temperatura: temperatura,
            dataUltimoEvento: dataUltimoEvento,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int fazendaId,
            required String nome,
            Value<double?> area = const Value.absent(),
            Value<String?> culturaAtual = const Value.absent(),
            Value<String?> status = const Value.absent(),
            Value<double?> umidadeSolo = const Value.absent(),
            Value<double?> temperatura = const Value.absent(),
            Value<String?> dataUltimoEvento = const Value.absent(),
            required String createdAt,
            required String updatedAt,
          }) =>
              TalhoesLocalCompanion.insert(
            id: id,
            fazendaId: fazendaId,
            nome: nome,
            area: area,
            culturaAtual: culturaAtual,
            status: status,
            umidadeSolo: umidadeSolo,
            temperatura: temperatura,
            dataUltimoEvento: dataUltimoEvento,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$TalhoesLocalTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {fazendaId = false,
              safrasLocalRefs = false,
              eventosManejosLocalRefs = false,
              inspecoesCampoLocalRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (safrasLocalRefs) db.safrasLocal,
                if (eventosManejosLocalRefs) db.eventosManejosLocal,
                if (inspecoesCampoLocalRefs) db.inspecoesCampoLocal
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (fazendaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.fazendaId,
                    referencedTable:
                        $$TalhoesLocalTableReferences._fazendaIdTable(db),
                    referencedColumn:
                        $$TalhoesLocalTableReferences._fazendaIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (safrasLocalRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$TalhoesLocalTableReferences
                            ._safrasLocalRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TalhoesLocalTableReferences(db, table, p0)
                                .safrasLocalRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.talhaoId == item.id),
                        typedResults: items),
                  if (eventosManejosLocalRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$TalhoesLocalTableReferences
                            ._eventosManejosLocalRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TalhoesLocalTableReferences(db, table, p0)
                                .eventosManejosLocalRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.talhaoId == item.id),
                        typedResults: items),
                  if (inspecoesCampoLocalRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$TalhoesLocalTableReferences
                            ._inspecoesCampoLocalRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TalhoesLocalTableReferences(db, table, p0)
                                .inspecoesCampoLocalRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.talhaoId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$TalhoesLocalTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $TalhoesLocalTable,
    TalhoesLocalData,
    $$TalhoesLocalTableFilterComposer,
    $$TalhoesLocalTableOrderingComposer,
    $$TalhoesLocalTableAnnotationComposer,
    $$TalhoesLocalTableCreateCompanionBuilder,
    $$TalhoesLocalTableUpdateCompanionBuilder,
    (TalhoesLocalData, $$TalhoesLocalTableReferences),
    TalhoesLocalData,
    PrefetchHooks Function(
        {bool fazendaId,
        bool safrasLocalRefs,
        bool eventosManejosLocalRefs,
        bool inspecoesCampoLocalRefs})>;
typedef $$SafrasLocalTableCreateCompanionBuilder = SafrasLocalCompanion
    Function({
  Value<int> id,
  required int talhaoId,
  required String cultura,
  Value<String?> cultivar,
  required String dataPlantio,
  Value<String?> encerradaEm,
  required double areaHa,
  Value<double?> producaoKg,
  required String createdAt,
  required String updatedAt,
});
typedef $$SafrasLocalTableUpdateCompanionBuilder = SafrasLocalCompanion
    Function({
  Value<int> id,
  Value<int> talhaoId,
  Value<String> cultura,
  Value<String?> cultivar,
  Value<String> dataPlantio,
  Value<String?> encerradaEm,
  Value<double> areaHa,
  Value<double?> producaoKg,
  Value<String> createdAt,
  Value<String> updatedAt,
});

final class $$SafrasLocalTableReferences extends BaseReferences<
    _$DeFuloDatabase, $SafrasLocalTable, SafrasLocalData> {
  $$SafrasLocalTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TalhoesLocalTable _talhaoIdTable(_$DeFuloDatabase db) =>
      db.talhoesLocal.createAlias(
          $_aliasNameGenerator(db.safrasLocal.talhaoId, db.talhoesLocal.id));

  $$TalhoesLocalTableProcessedTableManager? get talhaoId {
    if ($_item.talhaoId == null) return null;
    final manager = $$TalhoesLocalTableTableManager($_db, $_db.talhoesLocal)
        .filter((f) => f.id($_item.talhaoId!));
    final item = $_typedResult.readTableOrNull(_talhaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SafrasLocalTableFilterComposer
    extends Composer<_$DeFuloDatabase, $SafrasLocalTable> {
  $$SafrasLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cultura => $composableBuilder(
      column: $table.cultura, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cultivar => $composableBuilder(
      column: $table.cultivar, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dataPlantio => $composableBuilder(
      column: $table.dataPlantio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get encerradaEm => $composableBuilder(
      column: $table.encerradaEm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get areaHa => $composableBuilder(
      column: $table.areaHa, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get producaoKg => $composableBuilder(
      column: $table.producaoKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$TalhoesLocalTableFilterComposer get talhaoId {
    final $$TalhoesLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableFilterComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SafrasLocalTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $SafrasLocalTable> {
  $$SafrasLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cultura => $composableBuilder(
      column: $table.cultura, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cultivar => $composableBuilder(
      column: $table.cultivar, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dataPlantio => $composableBuilder(
      column: $table.dataPlantio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get encerradaEm => $composableBuilder(
      column: $table.encerradaEm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get areaHa => $composableBuilder(
      column: $table.areaHa, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get producaoKg => $composableBuilder(
      column: $table.producaoKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$TalhoesLocalTableOrderingComposer get talhaoId {
    final $$TalhoesLocalTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableOrderingComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SafrasLocalTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $SafrasLocalTable> {
  $$SafrasLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cultura =>
      $composableBuilder(column: $table.cultura, builder: (column) => column);

  GeneratedColumn<String> get cultivar =>
      $composableBuilder(column: $table.cultivar, builder: (column) => column);

  GeneratedColumn<String> get dataPlantio => $composableBuilder(
      column: $table.dataPlantio, builder: (column) => column);

  GeneratedColumn<String> get encerradaEm => $composableBuilder(
      column: $table.encerradaEm, builder: (column) => column);

  GeneratedColumn<double> get areaHa =>
      $composableBuilder(column: $table.areaHa, builder: (column) => column);

  GeneratedColumn<double> get producaoKg => $composableBuilder(
      column: $table.producaoKg, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$TalhoesLocalTableAnnotationComposer get talhaoId {
    final $$TalhoesLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SafrasLocalTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $SafrasLocalTable,
    SafrasLocalData,
    $$SafrasLocalTableFilterComposer,
    $$SafrasLocalTableOrderingComposer,
    $$SafrasLocalTableAnnotationComposer,
    $$SafrasLocalTableCreateCompanionBuilder,
    $$SafrasLocalTableUpdateCompanionBuilder,
    (SafrasLocalData, $$SafrasLocalTableReferences),
    SafrasLocalData,
    PrefetchHooks Function({bool talhaoId})> {
  $$SafrasLocalTableTableManager(_$DeFuloDatabase db, $SafrasLocalTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SafrasLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SafrasLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SafrasLocalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> talhaoId = const Value.absent(),
            Value<String> cultura = const Value.absent(),
            Value<String?> cultivar = const Value.absent(),
            Value<String> dataPlantio = const Value.absent(),
            Value<String?> encerradaEm = const Value.absent(),
            Value<double> areaHa = const Value.absent(),
            Value<double?> producaoKg = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
          }) =>
              SafrasLocalCompanion(
            id: id,
            talhaoId: talhaoId,
            cultura: cultura,
            cultivar: cultivar,
            dataPlantio: dataPlantio,
            encerradaEm: encerradaEm,
            areaHa: areaHa,
            producaoKg: producaoKg,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int talhaoId,
            required String cultura,
            Value<String?> cultivar = const Value.absent(),
            required String dataPlantio,
            Value<String?> encerradaEm = const Value.absent(),
            required double areaHa,
            Value<double?> producaoKg = const Value.absent(),
            required String createdAt,
            required String updatedAt,
          }) =>
              SafrasLocalCompanion.insert(
            id: id,
            talhaoId: talhaoId,
            cultura: cultura,
            cultivar: cultivar,
            dataPlantio: dataPlantio,
            encerradaEm: encerradaEm,
            areaHa: areaHa,
            producaoKg: producaoKg,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SafrasLocalTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({talhaoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (talhaoId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.talhaoId,
                    referencedTable:
                        $$SafrasLocalTableReferences._talhaoIdTable(db),
                    referencedColumn:
                        $$SafrasLocalTableReferences._talhaoIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SafrasLocalTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $SafrasLocalTable,
    SafrasLocalData,
    $$SafrasLocalTableFilterComposer,
    $$SafrasLocalTableOrderingComposer,
    $$SafrasLocalTableAnnotationComposer,
    $$SafrasLocalTableCreateCompanionBuilder,
    $$SafrasLocalTableUpdateCompanionBuilder,
    (SafrasLocalData, $$SafrasLocalTableReferences),
    SafrasLocalData,
    PrefetchHooks Function({bool talhaoId})>;
typedef $$EventosManejosLocalTableCreateCompanionBuilder
    = EventosManejosLocalCompanion Function({
  Value<int> id,
  required int talhaoId,
  required String tipo,
  required String dataEvento,
  Value<String?> descricao,
  Value<String?> dados,
  Value<String> status,
  Value<String?> responsavel,
  Value<double?> custo,
  Value<int?> safraId,
  Value<String?> fotoUrl,
  required String createdAt,
  required String updatedAt,
});
typedef $$EventosManejosLocalTableUpdateCompanionBuilder
    = EventosManejosLocalCompanion Function({
  Value<int> id,
  Value<int> talhaoId,
  Value<String> tipo,
  Value<String> dataEvento,
  Value<String?> descricao,
  Value<String?> dados,
  Value<String> status,
  Value<String?> responsavel,
  Value<double?> custo,
  Value<int?> safraId,
  Value<String?> fotoUrl,
  Value<String> createdAt,
  Value<String> updatedAt,
});

final class $$EventosManejosLocalTableReferences extends BaseReferences<
    _$DeFuloDatabase, $EventosManejosLocalTable, EventosManejosLocalData> {
  $$EventosManejosLocalTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $TalhoesLocalTable _talhaoIdTable(_$DeFuloDatabase db) =>
      db.talhoesLocal.createAlias($_aliasNameGenerator(
          db.eventosManejosLocal.talhaoId, db.talhoesLocal.id));

  $$TalhoesLocalTableProcessedTableManager? get talhaoId {
    if ($_item.talhaoId == null) return null;
    final manager = $$TalhoesLocalTableTableManager($_db, $_db.talhoesLocal)
        .filter((f) => f.id($_item.talhaoId!));
    final item = $_typedResult.readTableOrNull(_talhaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$EventosManejosLocalTableFilterComposer
    extends Composer<_$DeFuloDatabase, $EventosManejosLocalTable> {
  $$EventosManejosLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dataEvento => $composableBuilder(
      column: $table.dataEvento, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get descricao => $composableBuilder(
      column: $table.descricao, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dados => $composableBuilder(
      column: $table.dados, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get responsavel => $composableBuilder(
      column: $table.responsavel, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get custo => $composableBuilder(
      column: $table.custo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get safraId => $composableBuilder(
      column: $table.safraId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fotoUrl => $composableBuilder(
      column: $table.fotoUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$TalhoesLocalTableFilterComposer get talhaoId {
    final $$TalhoesLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableFilterComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EventosManejosLocalTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $EventosManejosLocalTable> {
  $$EventosManejosLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo => $composableBuilder(
      column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dataEvento => $composableBuilder(
      column: $table.dataEvento, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get descricao => $composableBuilder(
      column: $table.descricao, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dados => $composableBuilder(
      column: $table.dados, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get responsavel => $composableBuilder(
      column: $table.responsavel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get custo => $composableBuilder(
      column: $table.custo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get safraId => $composableBuilder(
      column: $table.safraId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fotoUrl => $composableBuilder(
      column: $table.fotoUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$TalhoesLocalTableOrderingComposer get talhaoId {
    final $$TalhoesLocalTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableOrderingComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EventosManejosLocalTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $EventosManejosLocalTable> {
  $$EventosManejosLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get dataEvento => $composableBuilder(
      column: $table.dataEvento, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<String> get dados =>
      $composableBuilder(column: $table.dados, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get responsavel => $composableBuilder(
      column: $table.responsavel, builder: (column) => column);

  GeneratedColumn<double> get custo =>
      $composableBuilder(column: $table.custo, builder: (column) => column);

  GeneratedColumn<int> get safraId =>
      $composableBuilder(column: $table.safraId, builder: (column) => column);

  GeneratedColumn<String> get fotoUrl =>
      $composableBuilder(column: $table.fotoUrl, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$TalhoesLocalTableAnnotationComposer get talhaoId {
    final $$TalhoesLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EventosManejosLocalTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $EventosManejosLocalTable,
    EventosManejosLocalData,
    $$EventosManejosLocalTableFilterComposer,
    $$EventosManejosLocalTableOrderingComposer,
    $$EventosManejosLocalTableAnnotationComposer,
    $$EventosManejosLocalTableCreateCompanionBuilder,
    $$EventosManejosLocalTableUpdateCompanionBuilder,
    (EventosManejosLocalData, $$EventosManejosLocalTableReferences),
    EventosManejosLocalData,
    PrefetchHooks Function({bool talhaoId})> {
  $$EventosManejosLocalTableTableManager(
      _$DeFuloDatabase db, $EventosManejosLocalTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosManejosLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosManejosLocalTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventosManejosLocalTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> talhaoId = const Value.absent(),
            Value<String> tipo = const Value.absent(),
            Value<String> dataEvento = const Value.absent(),
            Value<String?> descricao = const Value.absent(),
            Value<String?> dados = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> responsavel = const Value.absent(),
            Value<double?> custo = const Value.absent(),
            Value<int?> safraId = const Value.absent(),
            Value<String?> fotoUrl = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
          }) =>
              EventosManejosLocalCompanion(
            id: id,
            talhaoId: talhaoId,
            tipo: tipo,
            dataEvento: dataEvento,
            descricao: descricao,
            dados: dados,
            status: status,
            responsavel: responsavel,
            custo: custo,
            safraId: safraId,
            fotoUrl: fotoUrl,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int talhaoId,
            required String tipo,
            required String dataEvento,
            Value<String?> descricao = const Value.absent(),
            Value<String?> dados = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> responsavel = const Value.absent(),
            Value<double?> custo = const Value.absent(),
            Value<int?> safraId = const Value.absent(),
            Value<String?> fotoUrl = const Value.absent(),
            required String createdAt,
            required String updatedAt,
          }) =>
              EventosManejosLocalCompanion.insert(
            id: id,
            talhaoId: talhaoId,
            tipo: tipo,
            dataEvento: dataEvento,
            descricao: descricao,
            dados: dados,
            status: status,
            responsavel: responsavel,
            custo: custo,
            safraId: safraId,
            fotoUrl: fotoUrl,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$EventosManejosLocalTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({talhaoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (talhaoId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.talhaoId,
                    referencedTable:
                        $$EventosManejosLocalTableReferences._talhaoIdTable(db),
                    referencedColumn: $$EventosManejosLocalTableReferences
                        ._talhaoIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$EventosManejosLocalTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $EventosManejosLocalTable,
    EventosManejosLocalData,
    $$EventosManejosLocalTableFilterComposer,
    $$EventosManejosLocalTableOrderingComposer,
    $$EventosManejosLocalTableAnnotationComposer,
    $$EventosManejosLocalTableCreateCompanionBuilder,
    $$EventosManejosLocalTableUpdateCompanionBuilder,
    (EventosManejosLocalData, $$EventosManejosLocalTableReferences),
    EventosManejosLocalData,
    PrefetchHooks Function({bool talhaoId})>;
typedef $$InspecoesCampoLocalTableCreateCompanionBuilder
    = InspecoesCampoLocalCompanion Function({
  Value<int> id,
  Value<int?> idRemote,
  required int fazendaId,
  required int talhaoId,
  required String estagioFenologico,
  required String nivelInfestacao,
  Value<String> pragas,
  Value<String?> observacoesTecnicas,
  Value<String?> recomendacaoManejo,
  Value<String> statusSync,
  Value<String?> latitude,
  Value<String?> longitude,
  Value<String?> fotoPathLocal,
  Value<String?> fotoUrl,
  Value<String?> amostragens,
  Value<int?> safraId,
  Value<String?> responsavelNome,
  Value<String?> responsavelCrea,
  required String createdAt,
  required String updatedAt,
});
typedef $$InspecoesCampoLocalTableUpdateCompanionBuilder
    = InspecoesCampoLocalCompanion Function({
  Value<int> id,
  Value<int?> idRemote,
  Value<int> fazendaId,
  Value<int> talhaoId,
  Value<String> estagioFenologico,
  Value<String> nivelInfestacao,
  Value<String> pragas,
  Value<String?> observacoesTecnicas,
  Value<String?> recomendacaoManejo,
  Value<String> statusSync,
  Value<String?> latitude,
  Value<String?> longitude,
  Value<String?> fotoPathLocal,
  Value<String?> fotoUrl,
  Value<String?> amostragens,
  Value<int?> safraId,
  Value<String?> responsavelNome,
  Value<String?> responsavelCrea,
  Value<String> createdAt,
  Value<String> updatedAt,
});

final class $$InspecoesCampoLocalTableReferences extends BaseReferences<
    _$DeFuloDatabase, $InspecoesCampoLocalTable, InspecoesCampoLocalData> {
  $$InspecoesCampoLocalTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $FazendasLocalTable _fazendaIdTable(_$DeFuloDatabase db) =>
      db.fazendasLocal.createAlias($_aliasNameGenerator(
          db.inspecoesCampoLocal.fazendaId, db.fazendasLocal.id));

  $$FazendasLocalTableProcessedTableManager? get fazendaId {
    if ($_item.fazendaId == null) return null;
    final manager = $$FazendasLocalTableTableManager($_db, $_db.fazendasLocal)
        .filter((f) => f.id($_item.fazendaId!));
    final item = $_typedResult.readTableOrNull(_fazendaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $TalhoesLocalTable _talhaoIdTable(_$DeFuloDatabase db) =>
      db.talhoesLocal.createAlias($_aliasNameGenerator(
          db.inspecoesCampoLocal.talhaoId, db.talhoesLocal.id));

  $$TalhoesLocalTableProcessedTableManager? get talhaoId {
    if ($_item.talhaoId == null) return null;
    final manager = $$TalhoesLocalTableTableManager($_db, $_db.talhoesLocal)
        .filter((f) => f.id($_item.talhaoId!));
    final item = $_typedResult.readTableOrNull(_talhaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$InspecoesCampoLocalTableFilterComposer
    extends Composer<_$DeFuloDatabase, $InspecoesCampoLocalTable> {
  $$InspecoesCampoLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get idRemote => $composableBuilder(
      column: $table.idRemote, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get estagioFenologico => $composableBuilder(
      column: $table.estagioFenologico,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nivelInfestacao => $composableBuilder(
      column: $table.nivelInfestacao,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pragas => $composableBuilder(
      column: $table.pragas, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get observacoesTecnicas => $composableBuilder(
      column: $table.observacoesTecnicas,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recomendacaoManejo => $composableBuilder(
      column: $table.recomendacaoManejo,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statusSync => $composableBuilder(
      column: $table.statusSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fotoPathLocal => $composableBuilder(
      column: $table.fotoPathLocal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fotoUrl => $composableBuilder(
      column: $table.fotoUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get amostragens => $composableBuilder(
      column: $table.amostragens, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get safraId => $composableBuilder(
      column: $table.safraId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get responsavelNome => $composableBuilder(
      column: $table.responsavelNome,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get responsavelCrea => $composableBuilder(
      column: $table.responsavelCrea,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$FazendasLocalTableFilterComposer get fazendaId {
    final $$FazendasLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fazendaId,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableFilterComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TalhoesLocalTableFilterComposer get talhaoId {
    final $$TalhoesLocalTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableFilterComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InspecoesCampoLocalTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $InspecoesCampoLocalTable> {
  $$InspecoesCampoLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get idRemote => $composableBuilder(
      column: $table.idRemote, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estagioFenologico => $composableBuilder(
      column: $table.estagioFenologico,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nivelInfestacao => $composableBuilder(
      column: $table.nivelInfestacao,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pragas => $composableBuilder(
      column: $table.pragas, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get observacoesTecnicas => $composableBuilder(
      column: $table.observacoesTecnicas,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recomendacaoManejo => $composableBuilder(
      column: $table.recomendacaoManejo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statusSync => $composableBuilder(
      column: $table.statusSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fotoPathLocal => $composableBuilder(
      column: $table.fotoPathLocal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fotoUrl => $composableBuilder(
      column: $table.fotoUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get amostragens => $composableBuilder(
      column: $table.amostragens, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get safraId => $composableBuilder(
      column: $table.safraId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get responsavelNome => $composableBuilder(
      column: $table.responsavelNome,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get responsavelCrea => $composableBuilder(
      column: $table.responsavelCrea,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$FazendasLocalTableOrderingComposer get fazendaId {
    final $$FazendasLocalTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fazendaId,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableOrderingComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TalhoesLocalTableOrderingComposer get talhaoId {
    final $$TalhoesLocalTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableOrderingComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InspecoesCampoLocalTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $InspecoesCampoLocalTable> {
  $$InspecoesCampoLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get idRemote =>
      $composableBuilder(column: $table.idRemote, builder: (column) => column);

  GeneratedColumn<String> get estagioFenologico => $composableBuilder(
      column: $table.estagioFenologico, builder: (column) => column);

  GeneratedColumn<String> get nivelInfestacao => $composableBuilder(
      column: $table.nivelInfestacao, builder: (column) => column);

  GeneratedColumn<String> get pragas =>
      $composableBuilder(column: $table.pragas, builder: (column) => column);

  GeneratedColumn<String> get observacoesTecnicas => $composableBuilder(
      column: $table.observacoesTecnicas, builder: (column) => column);

  GeneratedColumn<String> get recomendacaoManejo => $composableBuilder(
      column: $table.recomendacaoManejo, builder: (column) => column);

  GeneratedColumn<String> get statusSync => $composableBuilder(
      column: $table.statusSync, builder: (column) => column);

  GeneratedColumn<String> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<String> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get fotoPathLocal => $composableBuilder(
      column: $table.fotoPathLocal, builder: (column) => column);

  GeneratedColumn<String> get fotoUrl =>
      $composableBuilder(column: $table.fotoUrl, builder: (column) => column);

  GeneratedColumn<String> get amostragens => $composableBuilder(
      column: $table.amostragens, builder: (column) => column);

  GeneratedColumn<int> get safraId =>
      $composableBuilder(column: $table.safraId, builder: (column) => column);

  GeneratedColumn<String> get responsavelNome => $composableBuilder(
      column: $table.responsavelNome, builder: (column) => column);

  GeneratedColumn<String> get responsavelCrea => $composableBuilder(
      column: $table.responsavelCrea, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$FazendasLocalTableAnnotationComposer get fazendaId {
    final $$FazendasLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fazendaId,
        referencedTable: $db.fazendasLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FazendasLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.fazendasLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TalhoesLocalTableAnnotationComposer get talhaoId {
    final $$TalhoesLocalTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.talhaoId,
        referencedTable: $db.talhoesLocal,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TalhoesLocalTableAnnotationComposer(
              $db: $db,
              $table: $db.talhoesLocal,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$InspecoesCampoLocalTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $InspecoesCampoLocalTable,
    InspecoesCampoLocalData,
    $$InspecoesCampoLocalTableFilterComposer,
    $$InspecoesCampoLocalTableOrderingComposer,
    $$InspecoesCampoLocalTableAnnotationComposer,
    $$InspecoesCampoLocalTableCreateCompanionBuilder,
    $$InspecoesCampoLocalTableUpdateCompanionBuilder,
    (InspecoesCampoLocalData, $$InspecoesCampoLocalTableReferences),
    InspecoesCampoLocalData,
    PrefetchHooks Function({bool fazendaId, bool talhaoId})> {
  $$InspecoesCampoLocalTableTableManager(
      _$DeFuloDatabase db, $InspecoesCampoLocalTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InspecoesCampoLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InspecoesCampoLocalTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InspecoesCampoLocalTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> idRemote = const Value.absent(),
            Value<int> fazendaId = const Value.absent(),
            Value<int> talhaoId = const Value.absent(),
            Value<String> estagioFenologico = const Value.absent(),
            Value<String> nivelInfestacao = const Value.absent(),
            Value<String> pragas = const Value.absent(),
            Value<String?> observacoesTecnicas = const Value.absent(),
            Value<String?> recomendacaoManejo = const Value.absent(),
            Value<String> statusSync = const Value.absent(),
            Value<String?> latitude = const Value.absent(),
            Value<String?> longitude = const Value.absent(),
            Value<String?> fotoPathLocal = const Value.absent(),
            Value<String?> fotoUrl = const Value.absent(),
            Value<String?> amostragens = const Value.absent(),
            Value<int?> safraId = const Value.absent(),
            Value<String?> responsavelNome = const Value.absent(),
            Value<String?> responsavelCrea = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
          }) =>
              InspecoesCampoLocalCompanion(
            id: id,
            idRemote: idRemote,
            fazendaId: fazendaId,
            talhaoId: talhaoId,
            estagioFenologico: estagioFenologico,
            nivelInfestacao: nivelInfestacao,
            pragas: pragas,
            observacoesTecnicas: observacoesTecnicas,
            recomendacaoManejo: recomendacaoManejo,
            statusSync: statusSync,
            latitude: latitude,
            longitude: longitude,
            fotoPathLocal: fotoPathLocal,
            fotoUrl: fotoUrl,
            amostragens: amostragens,
            safraId: safraId,
            responsavelNome: responsavelNome,
            responsavelCrea: responsavelCrea,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> idRemote = const Value.absent(),
            required int fazendaId,
            required int talhaoId,
            required String estagioFenologico,
            required String nivelInfestacao,
            Value<String> pragas = const Value.absent(),
            Value<String?> observacoesTecnicas = const Value.absent(),
            Value<String?> recomendacaoManejo = const Value.absent(),
            Value<String> statusSync = const Value.absent(),
            Value<String?> latitude = const Value.absent(),
            Value<String?> longitude = const Value.absent(),
            Value<String?> fotoPathLocal = const Value.absent(),
            Value<String?> fotoUrl = const Value.absent(),
            Value<String?> amostragens = const Value.absent(),
            Value<int?> safraId = const Value.absent(),
            Value<String?> responsavelNome = const Value.absent(),
            Value<String?> responsavelCrea = const Value.absent(),
            required String createdAt,
            required String updatedAt,
          }) =>
              InspecoesCampoLocalCompanion.insert(
            id: id,
            idRemote: idRemote,
            fazendaId: fazendaId,
            talhaoId: talhaoId,
            estagioFenologico: estagioFenologico,
            nivelInfestacao: nivelInfestacao,
            pragas: pragas,
            observacoesTecnicas: observacoesTecnicas,
            recomendacaoManejo: recomendacaoManejo,
            statusSync: statusSync,
            latitude: latitude,
            longitude: longitude,
            fotoPathLocal: fotoPathLocal,
            fotoUrl: fotoUrl,
            amostragens: amostragens,
            safraId: safraId,
            responsavelNome: responsavelNome,
            responsavelCrea: responsavelCrea,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$InspecoesCampoLocalTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({fazendaId = false, talhaoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (fazendaId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.fazendaId,
                    referencedTable: $$InspecoesCampoLocalTableReferences
                        ._fazendaIdTable(db),
                    referencedColumn: $$InspecoesCampoLocalTableReferences
                        ._fazendaIdTable(db)
                        .id,
                  ) as T;
                }
                if (talhaoId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.talhaoId,
                    referencedTable:
                        $$InspecoesCampoLocalTableReferences._talhaoIdTable(db),
                    referencedColumn: $$InspecoesCampoLocalTableReferences
                        ._talhaoIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$InspecoesCampoLocalTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $InspecoesCampoLocalTable,
    InspecoesCampoLocalData,
    $$InspecoesCampoLocalTableFilterComposer,
    $$InspecoesCampoLocalTableOrderingComposer,
    $$InspecoesCampoLocalTableAnnotationComposer,
    $$InspecoesCampoLocalTableCreateCompanionBuilder,
    $$InspecoesCampoLocalTableUpdateCompanionBuilder,
    (InspecoesCampoLocalData, $$InspecoesCampoLocalTableReferences),
    InspecoesCampoLocalData,
    PrefetchHooks Function({bool fazendaId, bool talhaoId})>;
typedef $$SyncQueueTableCreateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  required String entityType,
  required String entityIdLocal,
  Value<int?> entityIdRemote,
  required String operation,
  required String payload,
  Value<String> status,
  Value<int> retryCount,
  Value<int> maxRetries,
  required String createdAt,
  Value<String?> lastAttemptAt,
  Value<String?> errorMessage,
  required String checksum,
  Value<int> version,
  required String originDevice,
});
typedef $$SyncQueueTableUpdateCompanionBuilder = SyncQueueCompanion Function({
  Value<int> id,
  Value<String> entityType,
  Value<String> entityIdLocal,
  Value<int?> entityIdRemote,
  Value<String> operation,
  Value<String> payload,
  Value<String> status,
  Value<int> retryCount,
  Value<int> maxRetries,
  Value<String> createdAt,
  Value<String?> lastAttemptAt,
  Value<String?> errorMessage,
  Value<String> checksum,
  Value<int> version,
  Value<String> originDevice,
});

class $$SyncQueueTableFilterComposer
    extends Composer<_$DeFuloDatabase, $SyncQueueTable> {
  $$SyncQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityIdLocal => $composableBuilder(
      column: $table.entityIdLocal, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get entityIdRemote => $composableBuilder(
      column: $table.entityIdRemote,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checksum => $composableBuilder(
      column: $table.checksum, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originDevice => $composableBuilder(
      column: $table.originDevice, builder: (column) => ColumnFilters(column));
}

class $$SyncQueueTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $SyncQueueTable> {
  $$SyncQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityIdLocal => $composableBuilder(
      column: $table.entityIdLocal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get entityIdRemote => $composableBuilder(
      column: $table.entityIdRemote,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checksum => $composableBuilder(
      column: $table.checksum, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originDevice => $composableBuilder(
      column: $table.originDevice,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncQueueTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $SyncQueueTable> {
  $$SyncQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get entityIdLocal => $composableBuilder(
      column: $table.entityIdLocal, builder: (column) => column);

  GeneratedColumn<int> get entityIdRemote => $composableBuilder(
      column: $table.entityIdRemote, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<int> get maxRetries => $composableBuilder(
      column: $table.maxRetries, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get lastAttemptAt => $composableBuilder(
      column: $table.lastAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
      column: $table.errorMessage, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get originDevice => $composableBuilder(
      column: $table.originDevice, builder: (column) => column);
}

class $$SyncQueueTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $SyncQueueTable,
    SyncQueueData,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueData,
      BaseReferences<_$DeFuloDatabase, $SyncQueueTable, SyncQueueData>
    ),
    SyncQueueData,
    PrefetchHooks Function()> {
  $$SyncQueueTableTableManager(_$DeFuloDatabase db, $SyncQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> entityIdLocal = const Value.absent(),
            Value<int?> entityIdRemote = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<int> maxRetries = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
            Value<String?> lastAttemptAt = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            Value<String> checksum = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> originDevice = const Value.absent(),
          }) =>
              SyncQueueCompanion(
            id: id,
            entityType: entityType,
            entityIdLocal: entityIdLocal,
            entityIdRemote: entityIdRemote,
            operation: operation,
            payload: payload,
            status: status,
            retryCount: retryCount,
            maxRetries: maxRetries,
            createdAt: createdAt,
            lastAttemptAt: lastAttemptAt,
            errorMessage: errorMessage,
            checksum: checksum,
            version: version,
            originDevice: originDevice,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String entityType,
            required String entityIdLocal,
            Value<int?> entityIdRemote = const Value.absent(),
            required String operation,
            required String payload,
            Value<String> status = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<int> maxRetries = const Value.absent(),
            required String createdAt,
            Value<String?> lastAttemptAt = const Value.absent(),
            Value<String?> errorMessage = const Value.absent(),
            required String checksum,
            Value<int> version = const Value.absent(),
            required String originDevice,
          }) =>
              SyncQueueCompanion.insert(
            id: id,
            entityType: entityType,
            entityIdLocal: entityIdLocal,
            entityIdRemote: entityIdRemote,
            operation: operation,
            payload: payload,
            status: status,
            retryCount: retryCount,
            maxRetries: maxRetries,
            createdAt: createdAt,
            lastAttemptAt: lastAttemptAt,
            errorMessage: errorMessage,
            checksum: checksum,
            version: version,
            originDevice: originDevice,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncQueueTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $SyncQueueTable,
    SyncQueueData,
    $$SyncQueueTableFilterComposer,
    $$SyncQueueTableOrderingComposer,
    $$SyncQueueTableAnnotationComposer,
    $$SyncQueueTableCreateCompanionBuilder,
    $$SyncQueueTableUpdateCompanionBuilder,
    (
      SyncQueueData,
      BaseReferences<_$DeFuloDatabase, $SyncQueueTable, SyncQueueData>
    ),
    SyncQueueData,
    PrefetchHooks Function()>;
typedef $$SyncLogTableCreateCompanionBuilder = SyncLogCompanion Function({
  Value<int> id,
  required String syncId,
  required String startedAt,
  Value<String?> finishedAt,
  Value<int> totalItems,
  Value<int> success,
  Value<int> conflicts,
  Value<int> errors,
  required String status,
});
typedef $$SyncLogTableUpdateCompanionBuilder = SyncLogCompanion Function({
  Value<int> id,
  Value<String> syncId,
  Value<String> startedAt,
  Value<String?> finishedAt,
  Value<int> totalItems,
  Value<int> success,
  Value<int> conflicts,
  Value<int> errors,
  Value<String> status,
});

class $$SyncLogTableFilterComposer
    extends Composer<_$DeFuloDatabase, $SyncLogTable> {
  $$SyncLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalItems => $composableBuilder(
      column: $table.totalItems, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get success => $composableBuilder(
      column: $table.success, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get conflicts => $composableBuilder(
      column: $table.conflicts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get errors => $composableBuilder(
      column: $table.errors, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));
}

class $$SyncLogTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $SyncLogTable> {
  $$SyncLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalItems => $composableBuilder(
      column: $table.totalItems, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get success => $composableBuilder(
      column: $table.success, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get conflicts => $composableBuilder(
      column: $table.conflicts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get errors => $composableBuilder(
      column: $table.errors, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));
}

class $$SyncLogTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $SyncLogTable> {
  $$SyncLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => column);

  GeneratedColumn<int> get totalItems => $composableBuilder(
      column: $table.totalItems, builder: (column) => column);

  GeneratedColumn<int> get success =>
      $composableBuilder(column: $table.success, builder: (column) => column);

  GeneratedColumn<int> get conflicts =>
      $composableBuilder(column: $table.conflicts, builder: (column) => column);

  GeneratedColumn<int> get errors =>
      $composableBuilder(column: $table.errors, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$SyncLogTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $SyncLogTable,
    SyncLogData,
    $$SyncLogTableFilterComposer,
    $$SyncLogTableOrderingComposer,
    $$SyncLogTableAnnotationComposer,
    $$SyncLogTableCreateCompanionBuilder,
    $$SyncLogTableUpdateCompanionBuilder,
    (SyncLogData, BaseReferences<_$DeFuloDatabase, $SyncLogTable, SyncLogData>),
    SyncLogData,
    PrefetchHooks Function()> {
  $$SyncLogTableTableManager(_$DeFuloDatabase db, $SyncLogTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> syncId = const Value.absent(),
            Value<String> startedAt = const Value.absent(),
            Value<String?> finishedAt = const Value.absent(),
            Value<int> totalItems = const Value.absent(),
            Value<int> success = const Value.absent(),
            Value<int> conflicts = const Value.absent(),
            Value<int> errors = const Value.absent(),
            Value<String> status = const Value.absent(),
          }) =>
              SyncLogCompanion(
            id: id,
            syncId: syncId,
            startedAt: startedAt,
            finishedAt: finishedAt,
            totalItems: totalItems,
            success: success,
            conflicts: conflicts,
            errors: errors,
            status: status,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String syncId,
            required String startedAt,
            Value<String?> finishedAt = const Value.absent(),
            Value<int> totalItems = const Value.absent(),
            Value<int> success = const Value.absent(),
            Value<int> conflicts = const Value.absent(),
            Value<int> errors = const Value.absent(),
            required String status,
          }) =>
              SyncLogCompanion.insert(
            id: id,
            syncId: syncId,
            startedAt: startedAt,
            finishedAt: finishedAt,
            totalItems: totalItems,
            success: success,
            conflicts: conflicts,
            errors: errors,
            status: status,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncLogTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $SyncLogTable,
    SyncLogData,
    $$SyncLogTableFilterComposer,
    $$SyncLogTableOrderingComposer,
    $$SyncLogTableAnnotationComposer,
    $$SyncLogTableCreateCompanionBuilder,
    $$SyncLogTableUpdateCompanionBuilder,
    (SyncLogData, BaseReferences<_$DeFuloDatabase, $SyncLogTable, SyncLogData>),
    SyncLogData,
    PrefetchHooks Function()>;
typedef $$IdMappingTableCreateCompanionBuilder = IdMappingCompanion Function({
  required String localUuid,
  required int remoteId,
  required String entityType,
  required String syncedAt,
  Value<int> rowid,
});
typedef $$IdMappingTableUpdateCompanionBuilder = IdMappingCompanion Function({
  Value<String> localUuid,
  Value<int> remoteId,
  Value<String> entityType,
  Value<String> syncedAt,
  Value<int> rowid,
});

class $$IdMappingTableFilterComposer
    extends Composer<_$DeFuloDatabase, $IdMappingTable> {
  $$IdMappingTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get localUuid => $composableBuilder(
      column: $table.localUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnFilters(column));
}

class $$IdMappingTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $IdMappingTable> {
  $$IdMappingTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get localUuid => $composableBuilder(
      column: $table.localUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnOrderings(column));
}

class $$IdMappingTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $IdMappingTable> {
  $$IdMappingTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get localUuid =>
      $composableBuilder(column: $table.localUuid, builder: (column) => column);

  GeneratedColumn<int> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$IdMappingTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $IdMappingTable,
    IdMappingData,
    $$IdMappingTableFilterComposer,
    $$IdMappingTableOrderingComposer,
    $$IdMappingTableAnnotationComposer,
    $$IdMappingTableCreateCompanionBuilder,
    $$IdMappingTableUpdateCompanionBuilder,
    (
      IdMappingData,
      BaseReferences<_$DeFuloDatabase, $IdMappingTable, IdMappingData>
    ),
    IdMappingData,
    PrefetchHooks Function()> {
  $$IdMappingTableTableManager(_$DeFuloDatabase db, $IdMappingTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IdMappingTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IdMappingTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IdMappingTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> localUuid = const Value.absent(),
            Value<int> remoteId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              IdMappingCompanion(
            localUuid: localUuid,
            remoteId: remoteId,
            entityType: entityType,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String localUuid,
            required int remoteId,
            required String entityType,
            required String syncedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              IdMappingCompanion.insert(
            localUuid: localUuid,
            remoteId: remoteId,
            entityType: entityType,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$IdMappingTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $IdMappingTable,
    IdMappingData,
    $$IdMappingTableFilterComposer,
    $$IdMappingTableOrderingComposer,
    $$IdMappingTableAnnotationComposer,
    $$IdMappingTableCreateCompanionBuilder,
    $$IdMappingTableUpdateCompanionBuilder,
    (
      IdMappingData,
      BaseReferences<_$DeFuloDatabase, $IdMappingTable, IdMappingData>
    ),
    IdMappingData,
    PrefetchHooks Function()>;
typedef $$SyncMetadataTableCreateCompanionBuilder = SyncMetadataCompanion
    Function({
  required String key,
  required String value,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$SyncMetadataTableUpdateCompanionBuilder = SyncMetadataCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<String> updatedAt,
  Value<int> rowid,
});

class $$SyncMetadataTableFilterComposer
    extends Composer<_$DeFuloDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$DeFuloDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$DeFuloDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncMetadataTableTableManager extends RootTableManager<
    _$DeFuloDatabase,
    $SyncMetadataTable,
    SyncMetadataData,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataData,
      BaseReferences<_$DeFuloDatabase, $SyncMetadataTable, SyncMetadataData>
    ),
    SyncMetadataData,
    PrefetchHooks Function()> {
  $$SyncMetadataTableTableManager(_$DeFuloDatabase db, $SyncMetadataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<String> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion(
            key: key,
            value: value,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            required String updatedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion.insert(
            key: key,
            value: value,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetadataTableProcessedTableManager = ProcessedTableManager<
    _$DeFuloDatabase,
    $SyncMetadataTable,
    SyncMetadataData,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataData,
      BaseReferences<_$DeFuloDatabase, $SyncMetadataTable, SyncMetadataData>
    ),
    SyncMetadataData,
    PrefetchHooks Function()>;

class $DeFuloDatabaseManager {
  final _$DeFuloDatabase _db;
  $DeFuloDatabaseManager(this._db);
  $$UsuariosLocalTableTableManager get usuariosLocal =>
      $$UsuariosLocalTableTableManager(_db, _db.usuariosLocal);
  $$FazendasLocalTableTableManager get fazendasLocal =>
      $$FazendasLocalTableTableManager(_db, _db.fazendasLocal);
  $$TalhoesLocalTableTableManager get talhoesLocal =>
      $$TalhoesLocalTableTableManager(_db, _db.talhoesLocal);
  $$SafrasLocalTableTableManager get safrasLocal =>
      $$SafrasLocalTableTableManager(_db, _db.safrasLocal);
  $$EventosManejosLocalTableTableManager get eventosManejosLocal =>
      $$EventosManejosLocalTableTableManager(_db, _db.eventosManejosLocal);
  $$InspecoesCampoLocalTableTableManager get inspecoesCampoLocal =>
      $$InspecoesCampoLocalTableTableManager(_db, _db.inspecoesCampoLocal);
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db, _db.syncQueue);
  $$SyncLogTableTableManager get syncLog =>
      $$SyncLogTableTableManager(_db, _db.syncLog);
  $$IdMappingTableTableManager get idMapping =>
      $$IdMappingTableTableManager(_db, _db.idMapping);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
}
