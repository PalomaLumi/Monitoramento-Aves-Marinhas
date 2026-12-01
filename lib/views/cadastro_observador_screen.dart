import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../util/app_state.dart';
import '../widgets/prototype_page.dart';
import 'campanha_screen.dart';
class CadastroObservadorScreen extends StatefulWidget {
 const CadastroObservadorScreen({super.key});
 @override State<CadastroObservadorScreen> createState() => _CadastroState();
}
class _CadastroState extends State<CadastroObservadorScreen> {
 final nome = TextEditingController(text: FirebaseAuth.instance.currentUser?.displayName ?? '');
 final instituicao = TextEditingController(); final funcao = TextEditingController();
 final form = GlobalKey<FormState>();
 @override void initState() { super.initState(); carregar(); }
 Future<void> carregar() async { try { final d = (await context.read<AppState>().db.user.get()).data(); if (!mounted || d == null) return; if (nome.text.isEmpty) nome.text = '${d['Nome completo'] ?? ''}'; if (instituicao.text.isEmpty) instituicao.text = '${d['Instituição'] ?? ''}'; if (funcao.text.isEmpty) funcao.text = '${d['funcao'] ?? ''}'; } catch (_) {} }
 @override Widget build(BuildContext context) { final u = FirebaseAuth.instance.currentUser!; return PrototypePage(title:'Cadastro do observador',child: Form(key:form,child: ListView(children:[
 Text(u.email ?? 'Sessão anônima existente'), const SizedBox(height:16),
 TextFormField(controller:nome, decoration:const InputDecoration(labelText:'Nome completo'),validator:(v)=>v==null||v.trim().isEmpty?'Informe o nome':null),
 TextFormField(controller:instituicao,decoration:const InputDecoration(labelText:'Instituição')),
 TextFormField(controller:funcao,decoration:const InputDecoration(labelText:'Função')),
 const SizedBox(height:24), FilledButton(onPressed:(){ if(!form.currentState!.validate()) return; context.read<AppState>().observador({'Nome completo':nome.text.trim(),'Instituição':instituicao.text.trim(),'funcao':funcao.text.trim(),if(u.email!=null)'email':u.email,'uid':u.uid,'fotoPerfil':u.photoURL}); Navigator.push(context,MaterialPageRoute(builder:(_)=>const CampanhaScreen())); },child:const Text('SALVAR E CONTINUAR')),
 ]))); }
 @override void dispose(){nome.dispose();instituicao.dispose();funcao.dispose();super.dispose();}
}
