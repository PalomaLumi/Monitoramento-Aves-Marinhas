import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/prototype_page.dart';
import 'campanha_screen.dart';

class ConfirmacaoScreen extends StatelessWidget {
  const ConfirmacaoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PrototypePage(
      title: 'Confirmação',
      child: ListView(
        children: [
          const StepDots(current: 2),
          const SizedBox(height: 24),
          const PageIntro(
            title: 'Confirme seu cadastro',
            subtitle: 'Confirme os dados para continuar. Nesta versão não há envio de código.',
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.bluePale,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.mark_email_read_outlined, color: AppColors.blue),
                SizedBox(width: 12),
                Expanded(child: Text('A sessão utiliza autenticação do Firebase.')),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CampanhaScreen()),
            ),
            child: const Text('CONFIRMAR'),
          ),
        ],
      ),
    );
  }
}
