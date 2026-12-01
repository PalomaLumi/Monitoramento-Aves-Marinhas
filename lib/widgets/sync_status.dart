import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../util/app_state.dart';
class SyncStatus extends StatelessWidget {
 const SyncStatus({super.key});
 @override Widget build(BuildContext context) { final s=context.watch<AppState>(); return ListTile(contentPadding:EdgeInsets.zero, visualDensity:VisualDensity.compact,dense:true, leading:Icon(s.erroSync!=null?Icons.error_outline:s.pendentes>0?Icons.cloud_upload_outlined:Icons.cloud_outlined),title:Text(s.erroSync!=null?'Erro de gravação: ${s.erroSync}':s.pendentes>0?'${s.pendentes} gravações desta sessão aguardando confirmação':s.confirmado?'Fila confirmada na última verificação':'Sincronização ainda não confirmada'),subtitle:Text(s.cache?'Perfil em cache local':'Perfil recebido do servidor'),trailing:IconButton(icon:const Icon(Icons.refresh),onPressed:()=>s.verificarSync())); }
}
