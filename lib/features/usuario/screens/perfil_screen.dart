import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common_widgets.dart';
import '../../../core/providers/sync_status_provider.dart';
import '../../../core/services/auth_service.dart';
import '../../fazenda/providers/fazenda_providers.dart';
import '../../talhao/providers/talhao_providers.dart';

/// Tela de Perfil do Usuário
class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.value;
    // Já carregado quando a pessoa tocar em sair.
    ref.watch(pendingSyncCountProvider);
    final fazendasCount =
        ref.watch(todasFazendasProvider).valueOrNull?.length ?? 0;
    final talhoesCount =
        ref.watch(todosTalhoesProvider).valueOrNull?.length ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              // TODO: Abrir tela de editar perfil
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header com informações do usuário
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryGreen,
                    AppTheme.primaryGreen.withOpacity(0.8),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 60,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      user?.nome ?? '',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.perfilDescricao ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Informações pessoais
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informações Pessoais',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DeFuloCard(
                    child: Column(
                      children: [
                        InfoTile(
                          label: 'Email',
                          value: user?.email ?? 'Não informado',
                          icon: Icons.email_outlined,
                          iconColor: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 16),
                        InfoTile(
                          label: 'Perfil',
                          value: user?.perfilDescricao ?? 'Não informado',
                          icon: Icons.badge_outlined,
                          iconColor: AppTheme.primaryGreen,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Estatísticas
                  const Text(
                    'Estatísticas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DeFuloCard(
                          child: Column(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.location_city,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '$fazendasCount',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Fazendas',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DeFuloCard(
                          child: Column(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppTheme.accentAmber.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.agriculture,
                                  color: AppTheme.accentAmber,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '$talhoesCount',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Talhões',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Configurações
                  const Text(
                    'Configurações',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildMenuOption(
                    icon: Icons.language,
                    title: 'Idioma',
                    subtitle: 'Português (Brasil)',
                  ),
                  const SizedBox(height: 8),
                  _buildMenuOption(
                    icon: Icons.dark_mode_outlined,
                    title: 'Tema',
                    subtitle: 'Claro',
                  ),
                  const SizedBox(height: 8),
                  _buildMenuOption(
                    icon: Icons.notifications_outlined,
                    title: 'Notificações',
                    subtitle: 'Ativadas',
                  ),
                  const SizedBox(height: 8),
                  _buildMenuOption(
                    icon: Icons.lock_outlined,
                    title: 'Segurança',
                    subtitle: 'Gerenciar senha',
                  ),
                  const SizedBox(height: 24),

                  // Logout
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.alertRed,
                      ),
                      onPressed: () => _sair(context, ref),
                      child: const Text('Sair da Conta'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sair(BuildContext context, WidgetRef ref) async {
    final pendentes = ref.read(pendingSyncCountProvider).valueOrNull ?? 0;
    if (pendentes > 0) {
      final confirmou = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Sair da conta?'),
          content: Text(
            '${pendentes == 1 ? '1 alteração ainda não foi enviada' : '$pendentes alterações ainda não foram enviadas'} '
            'ao servidor. Os dados ficam neste aparelho e serão enviados quando '
            'você entrar de novo nele.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sair'),
            ),
          ],
        ),
      );
      if (confirmou != true) return;
    }
    await ref.read(authStateProvider.notifier).logout();
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return DeFuloCard(
      onTap: () {
        // TODO: Ação
      },
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryGreen),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textLight,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
