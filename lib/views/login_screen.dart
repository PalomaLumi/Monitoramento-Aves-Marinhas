import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../main.dart';
class LoginScreen extends StatefulWidget {
 const LoginScreen({super.key});
 @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
 bool busy = false; String? erro;
 @override void initState() { super.initState(); if (FirebaseAuth.instance.currentUser?.isAnonymous == false) WidgetsBinding.instance.addPostFrameCallback((_) => entrar(false)); }
 Future<void> entrar(bool google) async {
 if (busy) return; setState(() { busy = true; erro = null; });
 try {
 final auth = FirebaseAuth.instance;
 if (google) {
 final conta = await GoogleSignIn().signIn();
 if (conta == null) return;
 final tokens = await conta.authentication;
 final cred = GoogleAuthProvider.credential(accessToken: tokens.accessToken, idToken: tokens.idToken);
 final anterior = auth.currentUser;
 if (anterior?.isAnonymous == true) {
 final result = await anterior!.linkWithCredential(cred);
 if (result.user?.uid != anterior.uid) throw StateError('UID divergente');
 } else if (anterior == null) { await auth.signInWithCredential(cred); }
 }
 if (auth.currentUser == null) throw StateError('Autentique-se antes de embarcar.');
 if (mounted) await abrirAplicativo(context);
 } on FirebaseAuthException catch(e) { if (mounted) setState(() => erro = 'Falha: ${e.code}. Se a conta já pertence a outro UID, não saia da sessão anônima; solicite migração.'); }
 catch(e) { if (mounted) setState(() => erro = '$e'); }
 finally { if (mounted) setState(() => busy = false); }
 }
 @override Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
 const Text('Monitoramento de Aves Marinhas', textAlign: TextAlign.center, style: TextStyle(fontSize: 26,fontWeight: FontWeight.bold)),
 const SizedBox(height: 16), Image.asset('assets/images/albatroz.png', height: 180, fit: BoxFit.contain),
 const SizedBox(height: 20), if (FirebaseAuth.instance.currentUser?.isAnonymous == true) Text('UID atual: ${FirebaseAuth.instance.currentUser!.uid}\nVincule a conta Google para preservar os dados.'),
 FilledButton(onPressed: busy ? null : () => entrar(true), child: const Text('Entrar / vincular Google')),
 if (FirebaseAuth.instance.currentUser != null) TextButton(onPressed: busy ? null : () => entrar(false), child: const Text('Continuar com sessão existente (offline)')),
 if (busy) const LinearProgressIndicator(), if (erro != null) Text(erro!),
 ]))));
}
