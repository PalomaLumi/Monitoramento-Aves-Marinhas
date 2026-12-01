import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class CensusProgress extends StatelessWidget {
  const CensusProgress({super.key, required this.current});

  final int current;

  static const labels = ['Seguidoras', 'Contínuo', 'Instantâneo', 'Finalizado'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Row(
        children: List.generate(labels.length, (index) {
          final done = index < current;
          final active = index == current;
          final circleColor = done || active ? AppColors.blue : const Color(0xFFDDEBFA);
          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: done
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: active ? Colors.white : AppColors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: 5),
                Text(
                  labels[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: active ? AppColors.text : AppColors.muted,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
