import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../util/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/census_progress.dart';
import '../widgets/prototype_page.dart';
import 'metodo_screen.dart';

class DadosComandoScreen extends StatefulWidget {
  const DadosComandoScreen({super.key});

  @override
  State<DadosComandoScreen> createState() => _DadosComandoScreenState();
}

class _DadosComandoScreenState extends State<DadosComandoScreen> {
  final dados = <String,dynamic>{};
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final numero = context.watch<AppState>().numeroCenso;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dados do Comando'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(child: Text('Censo Nº $numero', style: const TextStyle(fontWeight: FontWeight.w700))),
          ),
        ],
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const PageIntro(
              title: 'Condições da navegação',
              subtitle: 'Preencha novamente estes dados no início de cada novo censo.',
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: AppColors.bluePale, borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.location_on_outlined, color: AppColors.blue),
                  SizedBox(width: 10),
                  Expanded(child: Text('Latitude e longitude podem ser vinculadas automaticamente pelo GPS.')),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ...[
              'Rumo (°)',
              'Velocidade do navio',
              'Direção do vento (°)',
              'Velocidade do vento',
              'Pressão atmosférica',
              'Estado do mar',
            ].map(
              (label) => Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: TextFormField(onChanged: (v) => dados[label] = v, decoration: InputDecoration(labelText: label)),
              ),
            ),
            TextFormField(
              onChanged: (v) => dados['observacoes'] = v,
              decoration: const InputDecoration(labelText: 'Observações'),
              minLines: 3,
              maxLines: 5,
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () { context.read<AppState>().comando(dados); Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MetodoScreen(metodo: 'seguidoras')),
              ); },
              child: const Text('SALVAR E CONTINUAR'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CensusProgress(current: 0),
    );
  }
}
