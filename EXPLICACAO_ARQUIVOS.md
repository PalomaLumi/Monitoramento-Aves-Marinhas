# Explicação dos arquivos

## `lib/main.dart`

É o ponto de entrada do aplicativo. `main()` prepara o Flutter, cria o `AppState`, carrega o catálogo de espécies e injeta o estado na árvore de widgets usando `ChangeNotifierProvider`. `CensoAvesApp` cria o `MaterialApp`, aplica o tema e abre a tela de boas-vindas.

## `lib/theme/app_theme.dart`

Centraliza cores e aparência geral. Isso evita repetir configurações de cor, campos e AppBar em cada tela. Depois, ao adaptar fielmente ao Figma, grande parte da identidade visual pode ser alterada aqui.

## `lib/models/especie.dart`

Representa uma espécie. Possui `id`, nome científico, nome comum e `pendente`. O campo `pendente` diferencia uma espécie oficial de uma `Sp. nova` ainda não validada. `toMap()` e `fromMap()` permitem transformar o objeto em dados que podem ser serializados.

## `lib/models/registro_ave.dart`

Representa um ato de contagem. Guarda espécie, quantidade, data/hora, método (`seguidoras`, `continuo` ou `instantaneo`) e, no instantâneo, o número da rodada. Isso preserva as dez contagens separadamente.

## `lib/models/ponto_rota.dart`

Representa um ponto GPS da campanha: latitude, longitude e horário. Uma lista desses objetos forma a rota já percorrida.

## `lib/repositories/especies_repository.dart`

É a camada responsável por carregar e salvar o catálogo. Contém uma lista inicial pequena de espécies e salva o catálogo em JSON com `shared_preferences`. A vantagem é que as telas não precisam saber onde os dados são armazenados. Depois podemos substituir essa classe por uma versão conectada a banco remoto.

## `lib/providers/app_state.dart`

É o núcleo da lógica do protótipo. Mantém número do censo, espécies, registros, rota, rodada do instantâneo e horários. Também contém métodos como `registrar`, `criarSpNova`, `finalizarCenso`, `iniciarProximoCenso` e `iniciarRastreamento`.

`registrar()` adiciona uma observação sem apagar as anteriores. Por isso o total é realmente acumulado.

`totalDaEspecie()` soma apenas os registros da espécie e do método desejado. No instantâneo também pode filtrar pela rodada.

`criarSpNova()` cria uma espécie com `pendente: true`. Ela pode ser usada imediatamente na coleta, mas continua marcada para revisão administrativa.

`finalizarCenso()` registra o horário real de término e calcula `+30 minutos` para o próximo horário previsto.

`iniciarRastreamento()` pede permissão de localização e recebe novas posições. Cada posição é adicionada à rota.

## `lib/widgets/contador_especie.dart`

Widget reutilizável do contador. Possui botão `-`, campo digitável, botão `+`, botão ADICIONAR e total acumulado.

A quantidade atual é diferente do total. Se o observador vê 12 aves, pode digitar 12. Ao clicar ADICIONAR, essas 12 são somadas ao total e o campo volta para 1.

## `lib/screens/welcome_screen.dart`

Tela inicial, apenas apresenta o aplicativo e encaminha para o cadastro.

## `lib/screens/cadastro_observador_screen.dart`

Campos básicos do observador. Nesta versão são visuais; ainda conectaremos esses dados ao estado/banco.

## `lib/screens/confirmacao_screen.dart`

Tela de código de confirmação. A validação remota ainda não está implementada; o objetivo nesta etapa é reproduzir o fluxo.

## `lib/screens/campanha_screen.dart`

Cria a campanha e deixa claro que data/hora serão capturadas automaticamente pelo aparelho.

## `lib/screens/home_screen.dart`

É o painel da campanha. Mostra qual será o próximo número de censo e permite iniciar o censo, abrir a rota ou entrar na administração de espécies.

## `lib/screens/dados_comando_screen.dart`

Tela preenchida no início de cada censo com rumo, velocidade do navio, vento, pressão, estado do mar e observações. Ao salvar, inicia o primeiro método.

## `lib/screens/metodo_screen.dart`

É uma tela reutilizada para os três métodos, recebendo `metodo` como parâmetro. Isso evita criar três arquivos quase iguais.

Para `seguidoras`, mostra a lista de espécies e contadores.

Para `continuo`, inicia uma janela de 10 minutos.

Para `instantaneo`, mostra `Contagem X de 10`; cada envio avança uma rodada. Os registros levam o número da rodada para não misturar as dez contagens.

A busca filtra por nome científico ou nome comum. O botão `SP. NOVA / NÃO ENCONTRADA` cria um registro pendente no catálogo.

## `lib/screens/finalizado_screen.dart`

Ao terminar a décima contagem instantânea, o censo é finalizado. A tela mostra a contagem regressiva até o próximo horário previsto e também oferece `INICIAR PRÓXIMO CENSO AGORA`.

Ao iniciar manualmente, o número do censo aumenta e o fluxo volta para Dados do comando.

## `lib/screens/mapa_screen.dart`

Usa `flutter_map` para exibir OpenStreetMap. Os pontos GPS são transformados em `LatLng`; uma `Polyline` representa o trajeto já percorrido e um ícone de embarcação marca a posição mais recente.

## `lib/screens/admin_especies_screen.dart`

Lista o catálogo e destaca as identificações pendentes. Também permite cadastrar uma espécie oficial. A próxima melhoria é colocar uma ação de validação: escolher uma pendente, associá-la a uma espécie oficial e atualizar os registros antigos sem perder o histórico.
