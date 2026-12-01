import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ContadorEspecie extends StatefulWidget {
  const ContadorEspecie({super.key, required this.total, required this.onAdicionar});

  final int total;
  final ValueChanged<int> onAdicionar;

  @override
  State<ContadorEspecie> createState() => _ContadorEspecieState();
}

class _ContadorEspecieState extends State<ContadorEspecie> {
  int quantidade = 1;
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: '1');
  }

  void atualizar(int valor) {
    final seguro = valor < 1 ? 1 : valor;
    setState(() {
      quantidade = seguro;
      controller.text = seguro.toString();
      controller.selection = TextSelection.collapsed(offset: controller.text.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Número de indivíduos', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _counterButton(Icons.remove, () => atualizar(quantidade - 1)),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                onChanged: (value) => quantidade = int.tryParse(value) ?? 1,
              ),
            ),
            const SizedBox(width: 10),
            _counterButton(Icons.add, () => atualizar(quantidade + 1)),
          ],
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () {
            widget.onAdicionar(quantidade);
            atualizar(1);
          },
          child: const Text('ADICIONAR'),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: AppColors.bluePale, borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total observado', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('${widget.total}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.blue)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 48,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
        child: Icon(icon),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
