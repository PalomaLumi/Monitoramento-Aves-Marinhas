import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../util/database_helper.dart';
import '../util/app_state.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
class HistoricoScreen extends StatelessWidget {
 const HistoricoScreen({super.key});
 @override Widget build(BuildContext context) => Scaffold(
  appBar: AppBar(title: const Text('Histórico de campanhas')),
  body: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
   stream: DatabaseHelper().listarCampanhas(),
   builder: (context,snapshot) {
    if(snapshot.hasError) return Text('Erro: ${snapshot.error}');
    if(!snapshot.hasData) return const Center(child:CircularProgressIndicator());
    return ListView(children: [for(final d in snapshot.data!.docs) ListTile(
     title: Text('${d.data()['Nome da campanha'] ?? d.id}'),
     subtitle: Text(snapshot.data!.metadata.isFromCache ? 'Cache local (pode estar incompleto)' : 'Firestore'),
     trailing: IconButton(icon:const Icon(Icons.play_arrow),tooltip:'Retomar campanha',onPressed:() async { try { await context.read<AppState>().retomar(d.id); if(context.mounted) Navigator.pushAndRemoveUntil(context,MaterialPageRoute(builder:(_)=>const HomeScreen()),(_)=>false); } catch(e) { if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Não foi possível recuperar: $e'))); } }),
     onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CensosHistorico(ref: d.reference))),
    )]);
   },
  ),
 );
}
class CensosHistorico extends StatelessWidget {
 final DocumentReference<Map<String,dynamic>> ref;
 const CensosHistorico({super.key,required this.ref});
 @override Widget build(BuildContext context) => Scaffold(
  appBar: AppBar(title: const Text('Censos')),
  body: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
   stream: ref.collection('censos').snapshots(),
   builder: (context,s) {
    if(s.hasError) return Text('${s.error}');
    if(!s.hasData) return const Center(child:CircularProgressIndicator());
    return ListView(children:[for(final c in s.data!.docs) ListTile(title: Text('Censo ${c.id}'),subtitle: Text('${c.data()['status']}'))]);
   },
  ),
 );
}
