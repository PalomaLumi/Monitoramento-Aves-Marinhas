
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../util/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/prototype_page.dart';
import 'admin_especies_screen.dart';
import 'dados_comando_screen.dart';
import 'mapa_screen.dart';
import 'metodo_screen.dart';
import 'welcome_screen.dart';
import '../widgets/sync_status.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final agora = DateTime.now();

    final data =
        '${agora.day.toString().padLeft(2, '0')}/'
        '${agora.month.toString().padLeft(2, '0')}/'
        '${agora.year}';

    final hora =
        '${agora.hour.toString().padLeft(2, '0')}:'
        '${agora.minute.toString().padLeft(2, '0')}';

    return PrototypePage(
      title: 'Campanha em andamento',
      showBack: false,

      // CORREÇÃO 1: permite rolagem vertical da tela.
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SyncStatus(),
            const SizedBox(height: 6),

            Text(
              'Censo Nº ${state.numeroCenso}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),

            const SizedBox(height: 8),

            Text(
              'Prepare os dados do comando e inicie as três etapas de observação.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: InfoPill(
                    icon: Icons.calendar_today_outlined,
                    label: data,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InfoPill(
                    icon: Icons.access_time,
                    label: hora,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fluxo deste censo',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 14),

                    _flow(Icons.tune, 'Dados do comando'),

                    _flow(
                      Icons.flight_outlined,
                      'Aves seguidoras',
                    ),

                    _flow(
                      Icons.timer_outlined,
                      'Censo contínuo — 10 min',
                    ),

                    _flow(
                      Icons.av_timer,
                      'Censo instantâneo — 10 contagens',
                    ),
                  ],
                ),
              ),
            ),

            // CORREÇÃO 2: substitui o Spacer().
            const SizedBox(height: 16),

            TextButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const WelcomeScreen(),
                ),
                (_) => false,
              ),
              child: const Text('Menu de campanhas'),
            ),

            FilledButton.icon(
              onPressed: () {
                if (state.fimCenso != null) {
                  state.iniciarProximoCenso();
                } else if (state.inicioCenso == null) {
                  state.iniciarCensoAgora();
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => state.etapa == 'comando'
                        ? const DadosComandoScreen()
                        : MetodoScreen(metodo: state.etapa),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                state.inicioCenso != null &&
                        state.fimCenso == null
                    ? 'RETOMAR CENSO'
                    : 'INICIAR CENSO',
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MapaScreen(),
                ),
              ),
              icon: const Icon(Icons.map_outlined),
              label: const Text('VER ROTA DA CAMPANHA'),
            ),

            const SizedBox(height: 8),

            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AdminEspeciesScreen(),
                ),
              ),
              icon: const Icon(
                Icons.admin_panel_settings_outlined,
                color: AppColors.muted,
              ),
              label: const Text(
                'Administração de espécies',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _flow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.blueSoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              icon,
              color: AppColors.blue,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
