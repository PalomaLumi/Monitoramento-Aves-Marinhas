# Layout aplicado ao protótipo Flutter

Esta versão mantém a lógica do projeto original e reorganiza apenas a camada visual.

## Identidade visual

O estilo segue o protótipo apresentado no Figma/vídeo:

- fundo branco;
- azul vivo como cor principal;
- textos principais em preto e auxiliares em cinza;
- campos e cartões com cantos arredondados;
- bastante espaço em branco;
- nomes científicos em itálico;
- botões principais azuis e largos;
- cabeçalho simples;
- indicador inferior das quatro etapas do censo.

## Arquivos novos

### `lib/widgets/prototype_page.dart`
Cria uma estrutura de página comum e componentes pequenos de apresentação:
- `PrototypePage`: Scaffold + AppBar + margens padronizadas;
- `PageIntro`: título e subtítulo das telas;
- `StepDots`: bolinhas das telas iniciais;
- `InfoPill`: cartões pequenos de data/hora.

### `lib/widgets/census_progress.dart`
Barra inferior com as etapas:
1. Seguidoras
2. Contínuo
3. Instantâneo
4. Finalizado

## Arquivo central do visual

### `lib/theme/app_theme.dart`
Contém:
- `AppColors`: paleta do aplicativo;
- `AppTheme`: fonte, botões, campos, cartões, AppBar e demais padrões Material 3.

Para trocar a cor principal do aplicativo inteiro, altere `AppColors.blue`.

## Telas redesenhadas

- `welcome_screen.dart`
- `cadastro_observador_screen.dart`
- `confirmacao_screen.dart`
- `campanha_screen.dart`
- `home_screen.dart`
- `dados_comando_screen.dart`
- `metodo_screen.dart`
- `finalizado_screen.dart`
- `mapa_screen.dart`
- `admin_especies_screen.dart`

## Lógica preservada

Não foi alterada a lógica de:
- banco local de espécies;
- Sp. nova pendente;
- contador com +, -, digitação direta e total acumulado;
- sequência Seguidoras → Contínuo → Instantâneo;
- 10 minutos do Contínuo;
- 10 rodadas de 1 minuto do Instantâneo;
- intervalo de 30 minutos entre censos;
- início manual do próximo censo;
- GPS e rota da campanha;
- administração de espécies.
