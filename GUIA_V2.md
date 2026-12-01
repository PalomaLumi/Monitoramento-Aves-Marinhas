# Monitoramento de Aves Marinhas — V2.0 (candidata a testes)

## 1. Antes de instalar

Não desinstale a V1, não limpe os dados do Honor, não exclua o usuário anônimo no Firebase. Conecte o telefone à internet, confira os dados no Firestore e anote o UID em Authentication > Users. Aguarde a sincronização da V1. Faça cópia do projeto no computador. A atualização deve usar o mesmo applicationId, projeto Firebase e certificado de assinatura da instalação anterior. Se o Android recusar a atualização por assinatura, pare: não desinstale. A conta Google não deve estar associada a outro UID; se estiver, a V2 informa o erro e mantém a sessão anterior. Não há fusão automática de contas.

## 2. Atualizar o projeto existente (recomendado)

Extraia o ZIP em uma pasta separada. No VS Code, abra o projeto V1 que já funciona. Copie `lib/` da V2 sobre `lib/` da V1, preservando `lib/firebase_options.dart` existente (não está incluído no ZIP). Copie `assets/images/albatroz.png` e o `pubspec.yaml` da V2. Se você fez alterações próprias no layout ou dependências, compare antes de sobrescrever. Não substitua a pasta android da instalação funcional. O ZIP contém uma pasta android de referência com o identificador conhecido, mas a configuração local e assinatura da V1 são preferíveis.

No terminal PowerShell na raiz do projeto:

```powershell
flutter pub get
cd android
.\gradlew.bat signingReport
cd ..
```

Anote SHA1 e SHA-256 da variante debug. Se distribuir release assinada com outro certificado, registre também suas impressões. Não compartilhe chaves privadas. Confira `applicationId` em `android/app/build.gradle.kts` (esperado `br.com.avesmarinhas.censo_aves_flutter`, confirme com sua instalação).

## 3. Firebase Console

1. Abra https://console.firebase.google.com/project/avesmarinhas-2df5a/settings/general . Confirme o projeto e o aplicativo Android que corresponde exatamente ao applicationId da V1.
2. Em Seus aplicativos > Android > Impressões digitais SHA, adicione SHA-1 e SHA-256 obtidos acima. Salve.
3. Authentication > Sign-in method: mantenha Anonymous habilitado e habilite Google. Configure e-mail de suporte do projeto se solicitado. Não exclua usuários existentes.
4. Baixe o `google-services.json` atualizado desse aplicativo Android e substitua `android/app/google-services.json`. Confirme que o plugin `com.google.gms.google-services` está configurado no Gradle (FlutterFire configure pode fazê-lo). O JSON precisa conter cliente OAuth web para o login Google; se faltar, confira o provedor e as impressões SHA e baixe novamente.
5. Execute:

```powershell
flutterfire configure --project=avesmarinhas-2df5a --platforms=android --android-package-name=br.com.avesmarinhas.censo_aves_flutter
flutter pub get
flutter analyze
flutter run
```

Ajuste o package-name somente se o da V1 for diferente. Se houver teste padrão referenciando MyApp, atualize-o ou remova apenas esse teste gerado, não os testes reais. A versão usa google_sign_in 6.x (API signIn/authentication), não 7.x.

6. Firestore Database > Rules: mantenha a regra por UID que já usa. `firestore.rules` contém a referência. Não abra o banco ao público. Não é necessário criar coleções manualmente. Não altere regras de outros aplicativos que compartilhem o projeto sem revisão.

## 4. Primeiro login e migração

No Honor, abra a V2 com internet. A tela mostra o UID anônimo atual. Toque Entrar / vincular Google, selecione a conta desejada. O código usa `linkWithCredential` se a sessão for anônima; para uma instalação nova sem sessão usa `signInWithCredential`. Se cancelar ou falhar, não troca automaticamente de usuário. A opção de continuar com sessão existente permite coleta offline inclusive na sessão anônima antiga. Confira no Console se o mesmo UID agora possui o provedor Google e se as campanhas continuam sob `usuarios/UID/campanhas`. Complete o cadastro do observador. A V2 não oferece logout/troca de conta para evitar troca acidental durante coleta.

## 5. Histórico e recuperação

Na abertura, toque Histórico de campanhas. Toque na campanha para listar censos; use o ícone de reprodução para retomar. Recupera o último censo pelo campo numero (ou ID numérico legado), registros, etapa, rodada e rota. Reconhece IDs aleatórios da V1 e rota com latitude/longitude ou GeoPoint. Um censo finalizado permite iniciar o próximo; um censo aberto oferece retomada. Dados de comando já enviados não são apagados. Formulários ainda não enviados e cronômetros não são recuperados; o cronômetro reinicia e o esforço deve ser conferido manualmente. A recuperação offline depende do cache: se não houver contagem verificável de registros, a retomada é bloqueada até haver internet. Não use dois aparelhos para editar a mesma campanha simultaneamente; não há resolução de conflitos científica. Campanhas antigas podem exigir conexão para recuperação inicial. Cache não é backup independente e não garante cobertura integral da rota/histórico.

## 6. Offline e sincronização

O SDK Firestore Android mantém cache persistente e fila de gravações. A coleta continua sem aguardar confirmação do servidor. Cada registro novo e sua contagem de controle são gravados em batch; envio e avanço de etapa também. O indicador mostra gravações pendentes da sessão atual, erros, origem do perfil e confirmação da fila via botão atualizar (waitForPendingWrites + leitura do servidor). O contador não representa todas as gravações herdadas após reinício. Confirmação refere-se à última verificação, não é prova de completude científica. Sem conexão, a verificação pode ficar aguardando. Não limpe dados nem desinstale com gravações pendentes. GPS é em primeiro plano; mapas podem precisar de internet. Não há backup SQLite independente, recuperação de rascunhos, controle de acesso de administrador ou sincronização em segundo plano garantida.

## 7. Testes obrigatórios antes de uso em campo

- Atualização sobre V1: mesmo UID e campanhas visíveis; login cancelado não altera UID.
- Conta Google já vinculada a outro UID: erro, sessão antiga preservada.
- Cadastro: nome/e-mail/instituição/função no documento usuarios/UID.
- Campanha de teste: três métodos, dez rodadas instantâneas, contagens e rota.
- Modo avião: registre aves, envie uma rodada, feche e reabra; recupere pelo histórico quando o cache permitir. Compare cada registro e total com a coleta de controle. Teste também cache ausente.
- Reconecte, atualize indicador e confira documentos no Console. Verifique ausência de duplicação e preservação da sequência.
- Teste recuperação em outro aparelho somente após sincronização, usando mesma conta Google, sem edição concorrente.
- Teste GPS e cronômetro separadamente; interrupção do cronômetro exige anotação de esforço.

## 8. Gerar APK

Após testes e `flutter analyze` sem erros:

```powershell
flutter build apk --debug
explorer .\build\app\outputs\flutter-apk
```

O APK de atualização deve ter a mesma assinatura da V1. Não publique dados de campo, arquivos de chaves privadas, credenciais administrativas ou exportações do Firestore no Git. Revise a foto e seus direitos de uso.

## Estado da entrega

Código candidato a testes, modificado a partir do ZIP anterior com foto e histórico. O ambiente de elaboração não dispõe de Flutter/Dart/Android SDK: não foi possível compilar, executar flutter analyze ou testar autenticação real. A configuração Firebase deve ser realizada pelo responsável no Console. Não foi feita migração real nem alteração no banco. Use uma campanha de teste antes de usar dados científicos reais.
