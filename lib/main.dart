import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'myapp.dart';
import 'util/app_state.dart';
import 'util/especies_repository.dart';
import 'views/login_screen.dart';
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
 FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true, cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED);
 runApp(const MaterialApp(home: LoginScreen()));
}
Future<void> abrirAplicativo(BuildContext context) async {
 final state = AppState(EspeciesRepository());
 await state.inicializar();
 if (!context.mounted) { state.dispose(); return; }
 Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChangeNotifierProvider(create: (_) => state, child: const CensoAvesApp())));
}
