import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_provider.dart';

/// Quantos itens aguardam sincronização (status != SUCCESS na fila).
final pendingSyncCountProvider = FutureProvider<int>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  return db.countPendingItems();
});

/// Timestamp da última sincronização bem-sucedida.
/// Retorna null se nunca sincronizou (epoch = 1970).
final lastSyncTimestampProvider = FutureProvider<DateTime?>((ref) async {
  final db = await ref.watch(deFuloDatabaseProvider.future);
  try {
    final ts = await db.getLastSyncTimestamp();
    if (ts.year <= 1970) return null;
    return ts;
  } catch (_) {
    return null;
  }
});
