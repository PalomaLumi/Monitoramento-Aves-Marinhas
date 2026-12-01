import 'package:flutter/material.dart';

//import '../theme/app_theme.dart';
import '../widgets/prototype_page.dart';
import 'cadastro_observador_screen.dart';
import 'historico_screen.dart';
import '../widgets/sync_status.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PrototypePage(
      showBack: false,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFB9DDF3), Color(0xFF6EA9CF)],
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: Image.asset('assets/images/albatroz.png', fit: BoxFit.contain)),
                  const Positioned(
                    top: 24,
                    left: 22,
                    child: Text(
                      'CENSO DE AVES MARINHAS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 7,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepDots(current: 0),
                  const SizedBox(height: 24),
                  Text('Seja bem vindo !', style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 18),
                  Text(
                    'Neste aplicativo você poderá realizar o registro dos dados dos censos embarcados para observação de aves marinhas.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  const SyncStatus(),
                  TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoricoScreen())), child: const Text("Histórico de campanhas")),
                  FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CadastroObservadorScreen()),
                    ),
                    child: const Text('Próximo'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
