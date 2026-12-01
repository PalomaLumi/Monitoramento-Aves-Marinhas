import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../util/app_state.dart';
import '../theme/app_theme.dart';

class MapaScreen extends StatelessWidget {
  const MapaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pontos = state.rota.map((p) => LatLng(p.latitude, p.longitude)).toList();
    final centro = pontos.isNotEmpty ? pontos.last : const LatLng(-30.0, -48.0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Rota da Campanha'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(
              child: Text(
                '${pontos.length} pontos',
                style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(initialCenter: centro, initialZoom: 7),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'br.org.censoaves.prototype',
              ),
              if (pontos.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(points: pontos, strokeWidth: 5, color: AppColors.blue),
                  ],
                ),
              if (pontos.isNotEmpty)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: pontos.last,
                      width: 54,
                      height: 54,
                      child: Container(
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.directions_boat_rounded, size: 32, color: AppColors.blue),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [BoxShadow(blurRadius: 14, color: Color(0x18000000), offset: Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.my_location, color: AppColors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Posição em tempo real', style: TextStyle(fontWeight: FontWeight.w800)),
                        Text(
                          pontos.isEmpty ? 'GPS ainda não iniciado' : 'A linha azul representa a rota já percorrida.',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 18,
            child: FilledButton.icon(
              onPressed: state.iniciarRastreamento,
              icon: const Icon(Icons.my_location),
              label: Text(pontos.isEmpty ? 'ATIVAR GPS E INICIAR ROTA' : 'GPS ATIVO / ATUALIZAR'),
            ),
          ),
        ],
      ),
    );
  }
}
