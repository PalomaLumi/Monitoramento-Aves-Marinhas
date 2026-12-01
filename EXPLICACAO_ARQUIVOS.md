# Explicação dos arquivos — Monitoramento de Aves Marinhas V2.0

## 1. Organização do projeto

O aplicativo foi desenvolvido em Flutter, utilizando a linguagem Dart, com integração ao Firebase Authentication e ao Cloud Firestore. A organização do código separa os modelos de dados, as interfaces gráficas, os serviços de armazenamento, o gerenciamento de estado e os widgets reutilizáveis.

| Diretório | Responsabilidade |
|---|---|
| `lib/model/` | Modelagem das entidades e estruturas de dados. |
| `lib/views/` | Telas e interfaces de interação com o usuário. |
| `lib/util/` | Gerenciamento de estado, persistência e comunicação com o Firebase. |
| `lib/widgets/` | Componentes gráficos reutilizáveis. |
| `lib/theme/` | Identidade visual do aplicativo. |
| `assets/images/` | Recursos gráficos e fotografias. |
| `android/` | Configurações específicas da plataforma Android. |

## 2. Arquivos principais

### `lib/main.dart`

É o ponto de entrada do aplicativo. A função `main()` prepara o ambiente Flutter, inicializa o Firebase, configura a persistência local do Firestore e apresenta a tela de autenticação.

Principais funções e recursos:

- `WidgetsFlutterBinding.ensureInitialized()`: garante que os serviços do Flutter estejam disponíveis antes da inicialização do Firebase.
- `Firebase.initializeApp()`: estabelece a integração com o projeto Firebase.
- `Settings(persistenceEnabled: true)`: habilita a persistência local dos dados do Firestore.
- `Settings.CACHE_SIZE_UNLIMITED`: configura o cache sem o limite padrão de tamanho.
- `runApp()`: inicia a interface gráfica.
- `abrirAplicativo()`: inicializa o estado da aplicação após a autenticação.
- `ChangeNotifierProvider`: disponibiliza o estado compartilhado para as telas e widgets.

A persistência local permite registrar informações durante períodos sem conexão com a internet, com sincronização posterior pelo Firestore.

### `lib/myapp.dart`

Contém a classe `CensoAvesApp`, responsável pela configuração principal da interface após a autenticação.

Utiliza o widget `MaterialApp` para definir o título, aplicar o tema, organizar a navegação e apresentar a tela de boas-vindas.

### `lib/firebase_options.dart`

Arquivo gerado automaticamente pelo FlutterFire CLI, contendo os parâmetros necessários para conectar o aplicativo ao projeto Firebase.

A classe `DefaultFirebaseOptions` disponibiliza as configurações específicas de cada plataforma.

O arquivo pode ser gerado com o comando:

`flutterfire configure`

Nesta publicação, o arquivo é mantido fora do repositório Git por meio do `.gitignore`.

## 3. Modelagem dos dados

### `lib/model/especie.dart`

Representa uma espécie de ave marinha cadastrada no aplicativo.

Seus principais atributos são:

- `id`: identificador da espécie.
- `nomeCientifico`: nomenclatura científica.
- `nomeComum`: nome popular.
- `pendente`: indica se a identificação ainda necessita de validação.

Os métodos `toMap()` e `fromMap()` permitem converter objetos Dart em estruturas de dados compatíveis com armazenamento local e remoto.

O atributo `pendente` possibilita registrar espécies não identificadas durante o monitoramento sem interromper a coleta.

### `lib/model/registro_ave.dart`

Representa uma observação individual ou um conjunto de indivíduos registrado durante o censo.

Armazena:

- Identificador da espécie.
- Nome de exibição.
- Quantidade de indivíduos.
- Data e hora da observação.
- Método de amostragem.
- Número da rodada instantânea.
- Situação da identificação taxonômica.

Os métodos de amostragem são identificados como `seguidoras`, `continuo` e `instantaneo`.

O atributo `rodadaInstantanea` permite manter as dez contagens instantâneas independentes, evitando a mistura dos registros entre diferentes intervalos amostrais.

### `lib/model/ponto_rota.dart`

Representa uma posição geográfica registrada durante a campanha.

Possui três atributos principais:

- `latitude`: coordenada geográfica de latitude.
- `longitude`: coordenada geográfica de longitude.
- `dataHora`: momento do registro.

Uma sequência desses objetos permite reconstruir o deslocamento da embarcação durante o monitoramento.

## 4. Gerenciamento de estado e armazenamento

### `lib/util/database_helper.dart`

É a camada responsável pela comunicação com o Cloud Firestore.

Utiliza o UID fornecido pelo Firebase Authentication para organizar os dados de cada observador.

Principais métodos:

- `campanha()`: retorna a referência de uma campanha.
- `censo()`: disponibiliza uma referência de documento de censo.
- `salvar()`: grava ou atualiza informações no Firestore.
- `listarCampanhas()`: retorna um fluxo de atualizações das campanhas.
- `listarEspecies()`: retorna um fluxo de atualizações do catálogo.

O método `salvar()` utiliza `SetOptions(merge: true)`, permitindo atualizar campos específicos sem substituir integralmente o documento existente.

Essa camada separa a lógica de armazenamento das interfaces gráficas.

### `lib/util/especies_repository.dart`

Responsável pela persistência local do catálogo de espécies.

Utiliza a biblioteca `shared_preferences` para armazenar os dados em formato JSON.

Na V2, o catálogo local é associado ao UID do usuário autenticado, evitando que diferentes observadores compartilhem inadvertidamente o mesmo catálogo local.

O aplicativo possui inicialmente quatro espécies:

- *Ardenna gravis*.
- *Thalasseus maximus*.
- *Thalasseus acuflavidus*.
- *Sterna hirundinacea*.

O catálogo pode ser ampliado durante a utilização do aplicativo. O `AppState` também integra as atualizações provenientes do Firestore ao catálogo local.

### `lib/util/app_state.dart`

É o núcleo da lógica operacional do aplicativo.

A classe `AppState` utiliza `ChangeNotifier` para gerenciar informações compartilhadas entre as telas e notificar os widgets sempre que ocorrer uma alteração relevante.

É responsável pelo gerenciamento de:

- Observador autenticado.
- Campanha em andamento.
- Número do censo.
- Catálogo de espécies.
- Registros de aves.
- Métodos de amostragem.
- Rodadas instantâneas.
- Horários de início e término.
- Coordenadas geográficas.
- Rota da embarcação.
- Recuperação de campanhas.
- Gravações pendentes e sincronização.

#### `inicializar()`

Carrega o catálogo local e estabelece o acompanhamento das informações armazenadas no Firebase.

#### `observador()`

Registra os dados complementares do observador no documento associado ao seu UID.

#### `criarCampanha()`

Cria uma campanha com identificador próprio no Firestore, registra o horário de início e inicia o rastreamento geográfico.

#### `iniciarCensoAgora()`

Cria um novo documento de censo, registra o horário inicial e prepara as variáveis necessárias para executar os métodos de amostragem.

#### `comando()`

Armazena as informações ambientais e de navegação fornecidas pelo observador.

Quando existe uma posição GPS disponível, também associa a coordenada mais recente ao documento do censo.

#### `registrar()`

Adiciona uma nova observação sem apagar as anteriores.

Registra automaticamente a data e a hora e utiliza uma operação em lote, denominada `WriteBatch`, para armazenar a observação e atualizar o número total de registros do censo.

#### `totalDaEspecie()`

Calcula o total acumulado de indivíduos de determinada espécie, considerando o método de amostragem e, quando necessário, a rodada instantânea.

#### `criarSpNova()`

Cria uma espécie provisória com `pendente: true`.

A identificação pode ser utilizada imediatamente durante a coleta, permanecendo sinalizada para revisão posterior.

#### `adicionarEspecieComoAdmin()`

Adiciona uma espécie ao catálogo com identificação não pendente.

Nesta versão, a função ainda não possui um sistema efetivo de autorização baseado em perfis administrativos.

#### `enviar()`

Armazena os registros associados ao método ou à rodada instantânea concluída.

Também atualiza a etapa atual do censo, permitindo identificar o progresso da coleta durante uma recuperação posterior.

#### `avancarRodadaInstantanea()`

Atualiza o número da rodada instantânea, mantendo a separação entre as dez contagens.

#### `finalizarCenso()`

Registra o horário real de término e altera o status do censo para finalizado.

O horário previsto para o próximo censo é calculado adicionando 30 minutos ao horário de **início** do censo atual, e não ao horário de término.

#### `iniciarProximoCenso()`

Incrementa a numeração do censo e reinicia o fluxo de coleta.

#### `iniciarRastreamento()`

Verifica se o serviço de localização está habilitado, solicita as permissões necessárias e inicia o recebimento das posições geográficas.

Cada nova posição é adicionada à rota local e encaminhada ao Firestore.

#### `retomar()`

Recupera uma campanha previamente armazenada, incluindo os censos, registros de aves, etapas, rodadas instantâneas e pontos da rota disponíveis.

Essa funcionalidade permite continuar uma campanha sem necessariamente iniciar uma nova coleta.

Quando os dados disponíveis no cache são insuficientes para determinadas verificações, a recuperação pode ser interrompida para evitar a retomada com registros incompletos.

#### `gravar()`

Acompanha as operações de gravação iniciadas durante a sessão atual.

Incrementa o número de operações pendentes e atualiza o estado quando uma gravação é confirmada ou apresenta erro.

#### `verificarSync()`

Solicita a confirmação das gravações pendentes e verifica a comunicação com o servidor.

É utilizada pelo indicador de sincronização para auxiliar o observador a identificar a situação do armazenamento.

#### `dispose()`

Encerra as assinaturas de localização e dos fluxos de atualização do Firebase quando o estado deixa de ser utilizado.

## 5. Telas do aplicativo

### `lib/views/login_screen.dart`

Responsável pela autenticação do observador utilizando uma conta Google.

Utiliza as bibliotecas `google_sign_in` e `firebase_auth`.

Quando existe uma sessão anônima anterior, o aplicativo tenta vincular a conta Google utilizando `linkWithCredential()`, preservando o UID e os dados associados.

Para um novo usuário, utiliza `signInWithCredential()`.

Também permite continuar utilizando uma sessão existente durante períodos sem conexão.

**Widgets utilizados:** `StatefulWidget`, `Scaffold`, `SafeArea`, `Column`, `Image.asset`, `FilledButton`, `TextButton` e `LinearProgressIndicator`.

### `lib/views/welcome_screen.dart`

Apresenta a identidade visual do aplicativo e encaminha o observador para o cadastro complementar ou para o histórico de campanhas.

Utiliza uma fotografia de ave marinha como elemento visual de apresentação.

**Widgets utilizados:** `Stack`, `Positioned`, `Image.asset`, `Text`, `StepDots`, `SyncStatus` e botões de navegação.

### `lib/views/cadastro_observador_screen.dart`

Responsável pelo cadastro complementar do observador autenticado.

O nome e o e-mail podem ser obtidos da conta Google. O usuário complementa as informações relacionadas à instituição e à função desempenhada.

Os dados são armazenados no Firestore e associados ao UID do observador.

**Widgets utilizados:** `TextField`, `TextEditingController`, `Column`, `FilledButton` e componentes de formulário.

### `lib/views/confirmacao_screen.dart`

Arquivo remanescente do protótipo inicial, destinado à apresentação de uma tela de confirmação.

Na V2, a autenticação é realizada pelo Firebase Authentication, de modo que essa tela não integra o fluxo principal de autenticação.

### `lib/views/campanha_screen.dart`

Responsável pela criação de uma nova campanha de monitoramento.

Permite informar o nome da campanha, projeto, embarcação e responsáveis pela coleta.

O horário de início é obtido automaticamente pelo dispositivo.

Ao criar a campanha, o aplicativo inicia o gerenciamento da rota geográfica.

### `lib/views/home_screen.dart`

É o painel operacional da campanha.

Apresenta as informações da coleta, o próximo número de censo e o indicador de sincronização.

Permite:

- Iniciar um censo.
- Consultar a rota da embarcação.
- Acessar o catálogo de espécies.
- Navegar pelo menu da aplicação.

**Widgets utilizados:** `Column`, `Row`, `Card`, `Expanded`, `FilledButton`, `OutlinedButton`, `TextButton` e `SyncStatus`.

### `lib/views/dados_comando_screen.dart`

Tela destinada ao registro das condições ambientais e de navegação no início de cada censo.

Permite informar:

- Rumo da embarcação.
- Velocidade da embarcação.
- Direção e velocidade do vento.
- Pressão atmosférica.
- Estado do mar.
- Observações complementares.

As informações são encaminhadas ao `AppState` e armazenadas no Firestore.

**Widgets utilizados:** `Form`, `ListView`, `TextFormField` e `FilledButton`.

Nesta versão, os campos ambientais são armazenados predominantemente como texto.

### `lib/views/metodo_screen.dart`

Tela reutilizada pelos três métodos de amostragem.

Recebe o parâmetro `metodo`, que determina o comportamento da interface e a organização dos registros.

#### Método Seguidoras

Apresenta o catálogo de espécies e permite registrar as aves que acompanham a embarcação.

#### Método Contínuo

Apresenta um temporizador de 10 minutos.

As observações são acumuladas durante a janela amostral e consolidadas no envio do método.

#### Método Instantâneo

Apresenta dez rodadas independentes de um minuto.

Cada rodada possui seu próprio conjunto de registros e envio. O número da rodada permite distinguir as observações posteriormente.

A tela também disponibiliza busca por nome científico ou popular e cadastro de espécies provisórias.

**Widgets utilizados:** `StatefulWidget`, `ListView`, `TextField`, `ExpansionTile`, `AlertDialog`, `ContadorEspecie` e `CensusProgress`.

O controle temporal utiliza `Timer.periodic()`, que atualiza a interface a cada segundo.

Nesta versão, o temporizador orienta a coleta, mas não impede o envio antecipado dos registros.

### `lib/views/finalizado_screen.dart`

Apresenta a conclusão do censo após o encerramento da décima rodada instantânea.

Exibe uma contagem regressiva até o próximo horário previsto.

Também disponibiliza o botão `INICIAR PRÓXIMO CENSO AGORA`, permitindo adaptar a coleta às condições operacionais da embarcação.

O início do próximo censo depende de uma ação do observador.

### `lib/views/mapa_screen.dart`

Responsável pela representação espacial da campanha.

Utiliza a biblioteca `flutter_map` e mapas do OpenStreetMap.

Os pontos geográficos são convertidos em objetos `LatLng`, utilizados para representar a trajetória e a posição mais recente da embarcação.

**Widgets e componentes utilizados:**

- `FlutterMap`: estrutura principal do mapa.
- `TileLayer`: camada cartográfica.
- `PolylineLayer`: representação da rota.
- `MarkerLayer`: representação da posição mais recente.
- `Stack`: sobreposição de informações e controles.
- `Positioned`: posicionamento dos elementos sobre o mapa.

O registro das coordenadas GPS pode ocorrer sem internet. Entretanto, o carregamento das imagens cartográficas depende da disponibilidade dos mapas, não havendo nesta versão um sistema próprio de download de mapas offline.

### `lib/views/admin_especies_screen.dart`

Apresenta o catálogo de espécies e destaca as identificações pendentes.

Permite cadastrar novas espécies com nome científico e nome comum.

O sistema ainda não implementa um fluxo completo de aprovação das identificações provisórias nem a restrição de acesso por perfil administrativo.

### `lib/views/historico_screen.dart`

Uma das principais funcionalidades adicionadas na V2.

Permite consultar campanhas e censos anteriormente armazenados e solicitar a retomada de uma campanha.

Utiliza `StreamBuilder` para acompanhar as informações provenientes do Firestore.

A interface também indica quando os dados foram recuperados do cache local, alertando para a possibilidade de informações incompletas.

**Widgets utilizados:** `StreamBuilder`, `ListView`, `ListTile`, `IconButton`, `CircularProgressIndicator` e `SnackBar`.

## 6. Widgets reutilizáveis

### `lib/widgets/contador_especie.dart`

Componente responsável pela entrada de quantidades de indivíduos observados.

Possui:

- Botão de decremento.
- Campo de quantidade digitável.
- Botão de incremento.
- Botão ADICIONAR.
- Total acumulado.

A quantidade digitada é independente do total registrado.

Por exemplo, ao observar um grupo de 12 aves, o observador pode digitar 12 e adicionar todos os indivíduos em uma única operação.

Após o registro, o campo retorna ao valor inicial de 1.

Utiliza `StatefulWidget`, `TextEditingController`, `TextField`, `IconButton` e botões de ação.

### `lib/widgets/census_progress.dart`

Contém o componente `CensusProgress`, responsável por representar visualmente o progresso do censo.

Auxilia o observador a identificar a etapa atual dentro do fluxo de amostragem.

### `lib/widgets/prototype_page.dart`

Centraliza componentes de interface compartilhados entre diferentes telas.

Contém:

- `PrototypePage`: estrutura padronizada de página.
- `PageIntro`: apresentação de títulos e subtítulos.
- `StepDots`: indicadores visuais de etapas.
- `InfoPill`: componente compacto para apresentar informações.

Utiliza `Scaffold`, `AppBar`, `SafeArea`, `Padding` e outros widgets de organização visual.

Essa abordagem reduz a duplicação de código e facilita alterações futuras na identidade visual.

### `lib/widgets/sync_status.dart`

Widget introduzido na V2 para apresentar a situação das gravações e da comunicação com o Firebase.

Utiliza `context.watch<AppState>()` para atualizar automaticamente a interface quando o estado de sincronização é alterado.

Pode apresentar:

- Gravações aguardando confirmação.
- Fila confirmada na última verificação.
- Sincronização ainda não confirmada.
- Erro de gravação.
- Perfil recuperado do cache local.
- Perfil recebido do servidor.

Também disponibiliza um botão de atualização para solicitar uma nova verificação.

O contador de gravações pendentes refere-se às operações acompanhadas durante a sessão atual, não constituindo uma auditoria integral de todas as gravações históricas.

## 7. Identidade visual

### `lib/theme/app_theme.dart`

Centraliza as configurações visuais do aplicativo.

Contém as classes `AppTheme` e `AppColors`, responsáveis pela definição de cores, estilos de texto, botões, campos de entrada e demais componentes.

A centralização facilita a manutenção da interface e permite alterar a identidade visual sem modificar individualmente todas as telas.

### `assets/images/albatroz.png`

Fotografia utilizada nas telas de apresentação e autenticação.

O recurso é incorporado ao aplicativo por meio da configuração de assets no `pubspec.yaml` e exibido utilizando `Image.asset()`.

## 8. Captura automática de data e hora

O aplicativo utiliza o relógio do dispositivo para registrar automaticamente os eventos da coleta.

### `DateTime.now()`

Obtém a data e a hora atuais do aparelho.

É utilizado para registrar observações, início e término dos censos e pontos da rota.

### `Timestamp.now()`

Representa o horário atual em formato compatível com o Firestore.

### `Timestamp.fromDate()`

Converte um objeto `DateTime` para o formato temporal utilizado pelo banco de dados.

### `Timestamp.toDate()`

Realiza a operação inversa, permitindo recuperar os horários armazenados no Firestore.

### `Duration`

Representa intervalos temporais.

É utilizado no controle das janelas amostrais e no cálculo do próximo censo.

### `Timer.periodic()`

Executa atualizações periódicas, permitindo apresentar temporizadores e contagens regressivas.

### Intervalo entre censos

O próximo horário previsto é calculado pela expressão:

`proximoCensoPrevisto = inicioCenso!.add(const Duration(minutes: 30));`

Dessa forma, os censos são planejados em intervalos de 30 minutos a partir do início de cada coleta.

Os horários dependem da configuração do relógio do aparelho. Portanto, recomenda-se verificar a data, a hora e o fuso horário antes do início da campanha.

## 9. Captura automática da localização

A localização geográfica é obtida por meio da biblioteca `geolocator`.

### Verificação do serviço

`Geolocator.isLocationServiceEnabled()`

Verifica se o serviço de localização está habilitado no dispositivo.

### Verificação e solicitação de permissões

`Geolocator.checkPermission()`

`Geolocator.requestPermission()`

Verificam se o aplicativo possui autorização para acessar a localização.

### Rastreamento

`Geolocator.getPositionStream()`

Disponibiliza um fluxo de atualizações das posições geográficas.

O rastreamento utiliza:

- `LocationAccuracy.high`: solicita localização de alta precisão.
- `distanceFilter: 20`: configura um filtro de deslocamento de aproximadamente 20 metros entre atualizações.

Cada posição contém latitude e longitude, às quais o aplicativo associa um horário de registro.

### Armazenamento

O Firestore utiliza o tipo `GeoPoint` para armazenar as coordenadas geográficas.

Os pontos são registrados na subcoleção `rota` da campanha.

O documento do censo também pode receber a posição mais recente no momento do preenchimento dos dados do comando.

Nesta versão, o GPS funciona durante a execução do aplicativo, sem garantia de rastreamento contínuo quando o sistema encerra ou suspende sua execução em segundo plano.

## 10. Integração com o Firebase

### Firebase Authentication

Responsável pela autenticação e identificação dos observadores.

Cada usuário possui um UID utilizado para associar suas campanhas, censos, espécies e registros.

### Cloud Firestore

Banco de dados não relacional utilizado para armazenar as informações do monitoramento.

A estrutura principal é organizada da seguinte maneira:

- `usuarios/{uid}`
  - Dados do observador.
  - `especies/{especieId}`
  - `campanhas/{campanhaId}`
    - Dados da campanha.
    - `rota/{pontoId}`
    - `censos/{censoId}`
      - Dados do censo.
      - `registros/{registroId}`
      - `envios/{envioId}`

Essa organização estabelece uma hierarquia entre observadores, campanhas, censos e observações.

### Persistência offline

O Firestore mantém dados em cache local e permite realizar gravações mesmo quando a conexão com a internet está indisponível.

Quando a conectividade é restabelecida, as operações pendentes podem ser sincronizadas automaticamente.

O aplicativo não utiliza, nesta versão, um banco SQLite independente como sistema adicional de backup.

## 11. Arquivos de configuração

### `pubspec.yaml`

Define os metadados do projeto, versão, dependências e recursos gráficos.

A versão definida no projeto é `2.0.0+2`.

Principais dependências:

| Biblioteca | Finalidade |
|---|---|
| `firebase_core` | Inicialização do Firebase. |
| `firebase_auth` | Autenticação dos observadores. |
| `google_sign_in` | Integração com contas Google. |
| `cloud_firestore` | Armazenamento remoto e persistência local. |
| `provider` | Gerenciamento de estado. |
| `shared_preferences` | Persistência local do catálogo. |
| `geolocator` | Captura da localização geográfica. |
| `flutter_map` | Representação cartográfica. |
| `latlong2` | Manipulação de coordenadas geográficas. |

### `pubspec.lock`

Registra as versões efetivamente resolvidas das dependências.

Contribui para a reprodução do ambiente de desenvolvimento em outros computadores.

### `firebase.json`

Arquivo de configuração utilizado pelas ferramentas do Firebase CLI.

Pode conter referências aos serviços e arquivos de configuração utilizados pelo projeto.

### `firestore.rules`

Define as regras de acesso ao banco de dados.

Na V2, as regras exigem que o usuário esteja autenticado e que seu UID corresponda ao identificador do documento de usuário acessado.

Isso restringe o acesso aos dados de outros observadores.

As regras atuais ainda não implementam permissões diferenciadas para administradores nem compartilhamento institucional de campanhas.

### `.gitignore`

Define os arquivos e diretórios que não devem ser enviados ao GitHub.

Inclui arquivos temporários, caches, compilações, configurações locais, chaves privadas e outros recursos que não devem integrar o código-fonte publicado.

## 12. Configuração Android

### `android/app/build.gradle.kts`

Define as configurações de compilação do aplicativo Android, incluindo identificador, versões do SDK e integração com os plugins necessários.

### `android/settings.gradle.kts`

Configura os plugins utilizados pelo Gradle e suas respectivas versões.

### `android/gradle.properties`

Contém parâmetros relacionados ao ambiente de compilação Android.

### `android/gradle/wrapper/gradle-wrapper.properties`

Define a distribuição do Gradle utilizada para compilar o projeto.

### `android/gradlew` e `android/gradlew.bat`

Scripts utilizados para executar o Gradle em diferentes sistemas operacionais.

### `android/gradle/wrapper/gradle-wrapper.jar`

Componente necessário ao funcionamento do Gradle Wrapper.

### `android/app/src/main/AndroidManifest.xml`

Define informações e permissões do aplicativo Android.

Entre as permissões utilizadas estão:

- `INTERNET`: comunicação com o Firebase e serviços cartográficos.
- `ACCESS_FINE_LOCATION`: acesso à localização precisa.
- `ACCESS_COARSE_LOCATION`: acesso à localização aproximada.

### `android/app/google-services.json`

Arquivo de configuração que associa o aplicativo Android ao projeto Firebase.

É obtido durante a configuração do Firebase e mantido fora do repositório conforme a estratégia de publicação adotada.

### `MainActivity.kt`

Classe nativa responsável pela integração da atividade principal do Android com o Flutter.

### `android/app/src/main/res/`

Contém recursos específicos do Android, como ícones do aplicativo, estilos e configurações da tela de inicialização.

## 13. Arquivos de documentação

### `README.md`

Apresenta o projeto, seus objetivos, funcionalidades, tecnologias utilizadas e orientações gerais de instalação e execução.

### `EXPLICACAO_ARQUIVOS.md`

Documentação técnica da estrutura do aplicativo, descrevendo a finalidade de cada arquivo, as principais classes, métodos e widgets.

### `GUIA_V2.md`

Contém orientações relacionadas à atualização para a V2 e à integração com os serviços Firebase.

### `TUTORIAL.md`

Apresenta instruções de desenvolvimento e execução do aplicativo.

### `LAYOUT_PROTOtipo.md`

Documenta aspectos relacionados à organização visual e à construção das interfaces do protótipo.

## 14. Principais evoluções da V2

| Funcionalidade | Versão inicial | Versão 2 |
|---|---|---|
| Autenticação | Cadastro demonstrativo | Autenticação Google e Firebase |
| Identificação do observador | Informações locais ou demonstrativas | UID persistente |
| Armazenamento | Estruturas locais | Cloud Firestore |
| Operação offline | Limitada | Persistência local do Firestore |
| Sincronização | Sem indicador | Acompanhamento de gravações |
| Histórico de campanhas | Não implementado | Consulta e recuperação |
| Catálogo de espécies | Persistência local | Persistência local e integração remota |
| Rastreamento GPS | Rota local | Rota local e armazenamento remoto |
| Recuperação de censos | Não implementada | Recuperação dos registros e etapas disponíveis |
| Segurança | Sem autenticação efetiva | Firebase Authentication e regras Firestore |

## 15. Limitações e melhorias futuras

Embora a V2 represente uma evolução significativa em relação ao protótipo inicial, algumas funcionalidades ainda necessitam de desenvolvimento e validação antes da utilização como ferramenta definitiva de monitoramento científico.

Entre as melhorias previstas estão:

- Implementação de rastreamento GPS em segundo plano.
- Armazenamento cartográfico offline.
- Exportação dos registros em CSV e XLSX.
- Backup local independente do Firestore.
- Controle de acesso por perfis administrativos.
- Validação taxonômica das espécies pendentes.
- Compartilhamento institucional de campanhas.
- Armazenamento numérico das variáveis ambientais.
- Registro da precisão das coordenadas GPS.
- Associação direta de coordenadas às observações de aves.
- Recuperação mais precisa dos temporizadores após interrupções.
- Validação da integridade dos dados após períodos prolongados sem conexão.
- Testes em diferentes dispositivos Android.
- Adequação dos dados a padrões de biodiversidade, como Darwin Core.

## 16. Considerações finais

A V2 do aplicativo de Monitoramento de Aves Marinhas integra tecnologias de desenvolvimento móvel, autenticação, armazenamento em nuvem, persistência offline e geolocalização.

Sua arquitetura modular permite ampliar as funcionalidades sem comprometer a organização do código.

O aplicativo foi desenvolvido considerando as particularidades das campanhas oceanográficas, especialmente a necessidade de registrar informações em ambientes com conectividade limitada, preservar a separação dos métodos amostrais e reduzir a entrada manual de informações temporais e geográficas.

A integração dessas tecnologias contribui para a padronização da coleta, rastreabilidade dos registros e organização dos dados científicos, devendo ser complementada por testes operacionais e procedimentos de validação antes de sua adoção definitiva em campo.
