# Controle Financeiro

Aplicativo Flutter para registrar receitas e despesas pessoais, organizá-las por categoria e acompanhar o saldo do mês, com dados salvos localmente no dispositivo.

---

## Sumário

1. [Problema, público-alvo e objetivo](#1-problema-público-alvo-e-objetivo)
2. [Integrantes](#2-integrantes)
3. [Funcionalidades implementadas](#3-funcionalidades-implementadas)
4. [Tecnologias e pacotes](#4-tecnologias-e-pacotes)
5. [Estrutura do projeto](#5-estrutura-do-projeto)
6. [Como executar](#6-como-executar)
7. [Acesso a dados: persistência local](#7-acesso-a-dados-persistência-local)
8. [Prints das telas](#8-prints-das-telas)
9. [Fluxo de telas](#9-fluxo-de-telas)
10. [Recurso adicional: gráfico de despesas por categoria](#10-recurso-adicional-gráfico-de-despesas-por-categoria)
11. [Requisitos do trabalho × onde estão no código](#11-requisitos-do-trabalho--onde-estão-no-código)
12. [Limitações conhecidas](#12-limitações-conhecidas)
13. [Vídeo de apresentação](#13-vídeo-de-apresentação)

---

## 1. Problema, público-alvo e objetivo

**Problema.** Muitas pessoas não sabem para onde vai o próprio dinheiro ao longo do mês. Planilhas são pouco práticas no celular, e aplicativos prontos costumam exigir cadastro, conexão com banco ou assinatura.

**Público-alvo.** Pessoas que querem controlar suas finanças pessoais de forma simples, sem criar conta e sem depender de internet, como estudantes, trabalhadores com renda fixa e quem está começando a se organizar financeiramente.

**Objetivo.** Permitir que o usuário registre receitas e despesas em poucos toques, classifique cada uma em uma categoria própria e veja o saldo do mês e quais categorias consomem mais dinheiro. Tudo funciona offline e os dados continuam disponíveis depois de fechar e reabrir o app.

---

## 2. Integrantes

| Nome | GitHub |
|------|--------|
| Camila Feldkircher Antunes | [@camilafeldantunes](https://github.com/camilafeldantunes) |
| Raoni Daniel Schneider| [@raonidaniel](https://github.com/raonidaniel) |

---

## 3. Funcionalidades implementadas

**Transações (CRUD completo)**
- Cadastro de receitas e despesas com descrição, valor, data, tipo e categoria.
- Listagem das transações, da mais recente para a mais antiga.
- Tela de detalhes ao tocar em uma transação.
- Edição de uma transação existente (reaproveita o mesmo formulário do cadastro).
- Exclusão com diálogo de confirmação.

**Categorias (CRUD completo)**
- Cadastro de categorias com nome, tipo (receita ou despesa) e cor.
- Edição e exclusão de categorias.
- Uma categoria que já possui transações não pode ser excluída.
- Nomes duplicados são bloqueados (sem diferenciar maiúsculas e minúsculas).
- Na primeira execução o app cria categorias iniciais (Salário, Outras receitas, Alimentação, Transporte, Lazer e Outros).

**Pesquisa, filtros e ordenação**
- Busca por texto na descrição ou no nome da categoria.
- Filtros por tipo, categoria (limitada ao tipo escolhido) e mês.
- Ordenação por data (mais recentes ou mais antigas) e por valor (maior ou menor).
- Botão "Limpar filtros".

**Resumo do mês**
- Saldo, total de receitas e total de despesas do mês atual.
- Gráfico de pizza com a distribuição das despesas por categoria, usando a cor de cada categoria (recurso adicional).

**Experiência de uso**
- Formulário com validação e mensagens claras.
- Indicadores de carregamento e botões desabilitados durante o salvamento, o que impede envios duplicados.
- Mensagens (`SnackBar`) de sucesso e de erro.
- Estados vazios: "Nenhuma transação cadastrada" e "Nenhuma transação encontrada".

---

## 4. Tecnologias e pacotes

| Item | Uso |
|------|-----|
| **Flutter** / **Dart** | Framework e linguagem |
| **Material 3** | Componentes visuais (`NavigationBar`, `SegmentedButton`, `FilledButton`, `Card` etc.) |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Persistência local das transações e categorias |
| [`fl_chart`](https://pub.dev/packages/fl_chart) | Gráfico de pizza do resumo (recurso adicional) |
| `flutter_localizations` | Tradução dos componentes do Flutter (por exemplo, o calendário) para pt-BR |

As versões exatas estão em `pubspec.yaml` e `pubspec.lock`.

---

## 5. Estrutura do projeto

```
.
├── lib/
│   ├── main.dart                          # Ponto de entrada, tema e localização pt-BR
│   ├── models/
│   │   ├── tipo_transacao.dart            # enum: receita | despesa
│   │   ├── categoria.dart                 # Modelo Categoria (copyWith, toMap, fromMap)
│   │   └── transacao.dart                 # Modelo Transacao (copyWith, toMap, fromMap)
│   ├── services/
│   │   ├── armazenamento_service.dart     # Camada mais baixa: lê/grava JSON no shared_preferences
│   │   ├── transacao_service.dart         # CRUD de transações
│   │   └── categoria_service.dart         # CRUD de categorias + regras de negócio
│   ├── screens/
│   │   ├── home_screen.dart               # Scaffold com NavigationBar e botão "Nova transação"
│   │   ├── resumo_screen.dart             # Saldo do mês e gráfico
│   │   ├── lista_transacoes_screen.dart   # Listagem, busca, filtros e ordenação
│   │   ├── formulario_transacao_screen.dart  # Cadastro e edição de transação
│   │   ├── detalhes_transacao_screen.dart # Detalhes, editar e excluir
│   │   └── categorias_screen.dart         # CRUD de categorias
│   ├── widgets/
│   │   ├── cartao_resumo.dart             # Cartão com título e valor
│   │   ├── item_transacao.dart            # Linha da lista de transações
│   │   └── estado_vazio.dart              # Mensagem de lista vazia
│   └── utils/
│       └── formatadores.dart              # Formatação de valores (25.5 → "25,50")
├── docs/
│   ├── fluxo-telas.png                    # Diagrama de fluxo de telas
│   └── imagens/                           # Prints usados neste README
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

**Separação de responsabilidades.** As telas e os widgets só cuidam da interface. A leitura e a gravação de dados ficam nos *services*, que por sua vez usam o `ArmazenamentoService`, o único ponto que conhece o `shared_preferences`. Se o armazenamento mudar um dia (por exemplo, para SQLite ou uma API), só essa camada precisa ser alterada.

---

## 6. Como executar

**Pré-requisitos**
- [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e no PATH.
- Versão utilizada no desenvolvimento: **Flutter 3.47.2 / Dart 3.13.2** (rode `flutter --version` para consultar).
- O código usa o parâmetro `initialValue` em `DropdownButtonFormField`, que exige uma versão recente do Flutter (3.33 ou superior).
- Plataformas testadas: **Flutter Web (Chrome)**.

**Passo a passo**

```bash
# 1. Clonar o repositório por http
git clone https://github.com/camilafeldantunes/projeto_flutter_aplicativo.git
cd nome-do-projeto

# 2. Instalar as dependências
flutter pub get

# 3. Executar
Entrar no main.dart e clicar em executar no VSCode  
```

---

## 7. Acesso a dados: persistência local

**Alternativa escolhida: A — Persistência local com CRUD completo.**

- **Solução:** `shared_preferences`.
- **Como funciona:** cada coleção é guardada como uma lista de mapas serializada em JSON, em uma chave própria:

  | Chave | Conteúdo |
  |-------|----------|
  | `transacoes` | Lista de transações |
  | `categorias` | Lista de categorias |

- **Camadas:**
  1. `ArmazenamentoService`: `lerLista(chave)` e `salvarLista(chave, itens)`. É o único que importa o `shared_preferences`.
  2. `TransacaoService`: `listar`, `adicionar`, `atualizar` e `excluir`.
  3. `CategoriaService`: as mesmas operações, mais as regras de negócio (nome obrigatório, sem duplicatas, bloqueio de exclusão quando há transações vinculadas e carga das categorias iniciais).
- **Conversão de dados:** os modelos têm `toMap()` e `factory fromMap()`. O `fromMap` é tolerante a dados ausentes ou inválidos (usa valores padrão em vez de quebrar o app).
- **Recuperação após reabrir:** ao iniciar, a `HomeScreen` lê os dados do armazenamento e exibe um indicador de carregamento enquanto aguarda.
- **Relacionamento:** a transação guarda só o `categoriaId`. O nome e a cor da categoria são buscados no momento de exibir, então renomear uma categoria atualiza todas as transações ligadas a ela.

---

## 8. Prints das telas

> Salve os prints em `docs/imagens/` com estes nomes (ou ajuste os caminhos abaixo).

| Resumo | Transações |
|:------:|:----------:|
| ![Tela de resumo](docs/imagens/tela-resumo.png) | ![Lista de transações](docs/imagens/tela-transacoes.png) |

| Formulário (validação) | Detalhes |
|:----------------------:|:--------:|
| ![Formulário de transação](docs/imagens/formulario.png) | ![Detalhes da transação](docs/imagens/detalhes.png) |

| Categorias | Filtros / lista vazia |
|:----------:|:---------------------:|
| ![Categorias](docs/imagens/categorias.png) | ![Filtros](docs/imagens/filtros.png) |

---

## 9. Fluxo de telas

![Fluxo de telas](docs/fluxo-telas.png)

**Resumo da navegação**
- `HomeScreen` é a raiz e contém a barra de navegação inferior com três abas: **Resumo**, **Transações** e **Categorias**.
- O botão **Nova transação** (nas abas Resumo e Transações) abre o `FormularioTransacaoScreen`.
- Ao tocar em um item da lista, o app abre o `DetalhesTransacaoScreen`, passando a transação selecionada. Dali é possível editar (reabrindo o formulário preenchido) ou excluir (com confirmação).
- Na aba Categorias, criar, editar e excluir acontecem por diálogos.
- Widgets personalizados: `CartaoResumo` (Resumo), `ItemTransacao` e `EstadoVazio` (Transações).

---

## 10. Recurso adicional: gráfico de despesas por categoria

**Finalidade.** Mostrar visualmente onde o dinheiro do mês está sendo gasto. Uma lista de valores diz pouco sobre proporção. O gráfico deixa claro, por exemplo, que Alimentação consome 45% das despesas.

**Pacote:** [`fl_chart`](https://pub.dev/packages/fl_chart) (`PieChart`), que não foi trabalhado em aula.

**Como funciona** (`lib/screens/resumo_screen.dart`)
1. Filtra as transações do mês atual (`where` por ano e mês).
2. Soma as despesas do mês e agrupa por `categoriaId` usando um `Map<String, double>` (`update` com `ifAbsent`).
3. Ordena as categorias da maior para a menor despesa.
4. Cada categoria vira uma fatia (`PieChartSectionData`) usando a cor escolhida pelo usuário no cadastro da categoria. O título da fatia é o percentual em relação ao total de despesas.
5. Abaixo do gráfico, uma legenda mostra cor, nome e valor de cada categoria.
6. Sem despesas no mês, o app exibe uma mensagem em vez de um gráfico vazio.

O gráfico se atualiza sempre que o usuário cria, edita ou exclui transações ou categorias, sem reiniciar o app.


---

## 11. Requisitos do trabalho × onde estão no código

| Requisito | Onde |
|-----------|------|
| Três ou mais telas com funções distintas e navegação | `screens/` (Resumo, Lista, Formulário, Detalhes, Categorias) e `home_screen.dart` |
| Duas ou mais classes de modelo | `models/transacao.dart`, `models/categoria.dart` (e o enum `TipoTransacao`) |
| Listagem e pesquisa/filtragem | `lista_transacoes_screen.dart` |
| Formulário com `Form`, `TextFormField` e `validator` | `formulario_transacao_screen.dart` |
| Mensagens de carregamento, sucesso, erro e confirmação | `CircularProgressIndicator`, `SnackBar` e `AlertDialog` nas telas |
| Dois ou mais widgets reutilizáveis | `widgets/cartao_resumo.dart`, `item_transacao.dart`, `estado_vazio.dart` |
| CRUD completo com persistência local | `services/` (transações e categorias) |
| `Future`, `async`/`await` e tratamento de erros | Serviços e telas (`try`/`catch`/`finally`, verificação de `mounted`) |
| Impedir envio duplicado | Variável `_salvando` no formulário de transação |
| Listas, mapas, null safety e transformações | `where`, `map`, `fold`, `sort`, `toSet`, `Map.update`, `copyWith`, `toMap`/`fromMap` |
| Recurso adicional | Gráfico de pizza (`resumo_screen.dart`) |

**Validações implementadas**

| Campo | Regra | Mensagem |
|-------|-------|----------|
| Descrição | Mínimo de 3 caracteres | "Informe ao menos 3 caracteres." |
| Valor | Número maior que zero | "Informe um valor maior que zero." |
| Categoria | Obrigatória | "Selecione uma categoria." |
| Nome da categoria | Mínimo de 2 caracteres | "Informe um nome com pelo menos 2 caracteres." |
| Nome da categoria | Sem duplicatas | "Já existe uma categoria com esse nome." |
| Exclusão de categoria | Bloqueada se houver transações | "Não é possível excluir uma categoria que possui transações." |

---

## 12. Limitações conhecidas

- **Dados somente locais.** Não há sincronização, backup nem exportação. Limpar os dados do app ou do navegador apaga tudo.
- **Armazenamento simples.** O `shared_preferences` regrava a lista inteira a cada operação. É adequado para o volume de uma pessoa, mas não para milhares de registros.
- **Valor monetário.** No campo "Valor", use **vírgula** como separador decimal (`25,50`). O ponto é tratado como separador de milhar e é descartado. Os valores são exibidos sem separador de milhar (`1234,50`), e a moeda é fixa em R$.
- **Resumo só do mês atual.** O saldo e o gráfico consideram apenas o mês corrente. Transações de outros meses aparecem na lista, onde é possível filtrar por mês.
- **Sem autenticação.** Qualquer pessoa com acesso ao aparelho vê os dados.
- **Idioma.** A interface está disponível apenas em português do Brasil.
- **Sem testes automatizados.** A verificação foi feita manualmente.
- **Flutter Web:** os dados ficam presos ao navegador e à porta usados (veja a dica na seção 6).

---

## 13. Vídeo de apresentação

▶️ **[PREENCHER: link do vídeo no YouTube, publicado como "não listado"]**

---
