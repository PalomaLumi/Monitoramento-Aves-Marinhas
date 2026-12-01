import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../util/app_state.dart';

import '../theme/app_theme.dart';
import '../widgets/prototype_page.dart';
import 'home_screen.dart';

class CampanhaScreen extends StatelessWidget {
  const CampanhaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dados = <String,dynamic>{};
    return PrototypePage(
      title: 'Campanha',
      child: ListView(
        children: [
          const PageIntro(
            title: 'Dados da campanha',
            subtitle: 'Cadastre as informações gerais da embarcação e do projeto antes de iniciar os censos.',
          ),
          const SizedBox(height: 26),
          TextField(onChanged: (v) => dados['Nome da campanha'] = v, decoration: const InputDecoration(labelText: 'Nome da campanha')),
          const SizedBox(height: 14),
          TextField(onChanged: (v) => dados['Projeto'] = v, decoration: const InputDecoration(labelText: 'Projeto')),
          const SizedBox(height: 14),
          TextField(onChanged: (v) => dados['Embarcação'] = v, decoration: const InputDecoration(labelText: 'Embarcação')),
          const SizedBox(height: 14),
          TextField(onChanged: (v) => dados['Responsável / equipe'] = v, decoration: const InputDecoration(labelText: 'Responsável / equipe')),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bluePale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.schedule, color: AppColors.blue),
                SizedBox(width: 12),
                Expanded(
                  child: Text('A data e a hora dos censos serão obtidas automaticamente do aparelho em tempo real.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          FilledButton(
            onPressed: () { context.read<AppState>().criarCampanha(dados); Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
              (_) => false,
            ); },
            child: const Text('INICIAR CAMPANHA'),
          ),
        ],
      ),
    );
  }
}
