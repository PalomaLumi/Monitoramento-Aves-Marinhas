import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../util/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/census_progress.dart';
import 'dados_comando_screen.dart';
import 'home_screen.dart';

class FinalizadoScreen extends StatefulWidget {
  const FinalizadoScreen({super.key});

  @override
  State<FinalizadoScreen> createState() => _FinalizadoScreenState();
}

class _FinalizadoScreenState extends State<FinalizadoScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final previsto = state.proximoCensoPrevisto;
    final restante = previsto == null ? Duration.zero : previsto.difference(DateTime.now());
    final seguro = restante.isNegative ? Duration.zero : restante;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Censo Finalizado')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Center(
              child: Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(color: AppColors.blueSoft, shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, size: 54, color: AppColors.blue),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Censo ${state.numeroCenso} finalizado com sucesso!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              'O próximo censo é previsto para 30 minutos após o início do censo anterior, mas pode ser iniciado manualmente.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(color: AppColors.bluePale, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  const Text('Próximo censo previsto em', style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 8),
                  Text(_tempo(seguro), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.text)),
                ],
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () {
                state.iniciarProximoCenso();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DadosComandoScreen()));
              },
              child: const Text('INICIAR PRÓXIMO CENSO AGORA'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (_) => false,
              ),
              child: const Text('Voltar ao início'),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CensusProgress(current: 3),
    );
  }

  String _tempo(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
