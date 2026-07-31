import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database.dart';

/// Provider único do banco de dados local (Drift), compartilhado por todas
/// as features. [DeFuloDatabase.getInstance] é um singleton — reusar o mesmo
/// provider evita abrir conexões duplicadas com o SQLite.
final deFuloDatabaseProvider = FutureProvider<DeFuloDatabase>((ref) async {
  return DeFuloDatabase.getInstance();
});
