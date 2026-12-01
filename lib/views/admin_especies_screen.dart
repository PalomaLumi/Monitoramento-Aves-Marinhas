import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../util/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/prototype_page.dart';

class AdminEspeciesScreen extends StatelessWidget {
  const AdminEspeciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pendentes = state.especies.where((e) => e.pendente).length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Administração de Espécies')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        onPressed: () => _adicionar(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova espécie'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 92),
        children: [
          const PageIntro(
            title: 'Banco de espécies',
            subtitle: 'Espécies cadastradas ficam disponíveis para a coleta. Registros de “Sp. nova” permanecem pendentes para revisão.',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.bluePale, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                const Icon(Icons.pending_actions_outlined, color: AppColors.blue),
                const SizedBox(width: 10),
                Text('$pendentes identificação(ões) pendente(s)', style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...state.especies.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: e.pendente ? const Color(0xFFFFF5DD) : AppColors.blueSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      e.pendente ? Icons.pending_actions : Icons.check_rounded,
                      color: e.pendente ? const Color(0xFFB37A00) : AppColors.blue,
                    ),
                  ),
                  title: Text(e.nomeCientifico, style: const TextStyle(fontStyle: FontStyle.italic, fontWeight: FontWeight.w600)),
                  subtitle: Text(e.nomeComum.isEmpty ? 'Sem nome comum informado' : e.nomeComum),
                  trailing: e.pendente
                      ? const Text('PENDENTE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFB37A00)))
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _adicionar(BuildContext context) async {
    final cientifico = TextEditingController();
    final comum = TextEditingController();
    final salvar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cadastrar espécie'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: cientifico, decoration: const InputDecoration(labelText: 'Nome científico')),
            const SizedBox(height: 12),
            TextField(controller: comum, decoration: const InputDecoration(labelText: 'Nome comum')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Salvar')),
        ],
      ),
    );
    if (salvar == true && context.mounted && cientifico.text.trim().isNotEmpty) {
      await context.read<AppState>().adicionarEspecieComoAdmin(cientifico.text, comum.text);
    }
  }
}
