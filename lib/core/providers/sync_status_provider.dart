import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/database.dart';
import 'database_provider.dart';

/// Quantas alterações ainda não chegaram ao servidor, inclusive as recusadas.
final pendingSyncCountProvider = StreamProvider<int>((ref) async* {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  yield* db.watchNaoEnviados();
});

/// Alterações que o servidor recusou, com o motivo em `errorMessage`.
final itensRecusadosProvider =
    StreamProvider<List<SyncQueueData>>((ref) async* {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  yield* db.watchRecusados();
});

/// Última vez que o app baixou os dados do servidor, ou null se nunca baixou.
final lastSyncTimestampProvider = StreamProvider<DateTime?>((ref) async* {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  yield* db.watchLastSyncTimestamp();
});
