import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
class DatabaseHelper {
 final user = FirebaseFirestore.instance.collection('usuarios').doc(FirebaseAuth.instance.currentUser!.uid);
 DocumentReference<Map<String,dynamic>> campanha(String id) => user.collection('campanhas').doc(id);
 DocumentReference<Map<String,dynamic>> censo(String id, int n) => campanha(id).collection('censos').doc('$n');
 Future<void> salvar(DocumentReference<Map<String,dynamic>> ref, Map<String,dynamic> dados) => ref.set(dados, SetOptions(merge:true));
 Stream<QuerySnapshot<Map<String,dynamic>>> listarCampanhas() => user.collection('campanhas').snapshots(includeMetadataChanges:true);
 Stream<QuerySnapshot<Map<String,dynamic>>> listarEspecies() => user.collection('especies').snapshots();
}
