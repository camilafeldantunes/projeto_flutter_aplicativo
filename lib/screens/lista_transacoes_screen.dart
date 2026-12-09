
import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/item_transacao.dart';
import 'detalhes_transacao_screen.dart';

class ListaTransacoesScreen extends StatefulWidget {
  final List<Transacao> transacoes;
  final Future<void> Function(Transacao) onEditar;
  final Future<void> Function(String id) onExcluir;

  const ListaTransacoesScreen({
    super.key,
    required this.transacoes,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  State<ListaTransacoesScreen> createState() =>
      _ListaTransacoesScreenState();
}

class _ListaTransacoesScreenState
    extends State<ListaTransacoesScreen> {
  final CategoriaService _categoriaService = CategoriaService();

  List<Categoria> _categorias = [];
  String _busca = '';
  TipoTransacao? _tipoSelecionado;
  String? _categoriaSelecionada;
  String? _mesSelecionado;
  String _ordenacao = 'data_recente';

  @override
  void initState() {
    super.initState();
    _carregarCategorias();
  }

  Future<void> _carregarCategorias() async {
    final categorias = await _categoriaService.listar();

    if (!mounted) return;

    setState(() {
      _categorias = categorias;
    });
  }

  List<String> get _mesesDisponiveis {
    final meses = widget.transacoes.map((t) {
      return '${t.data.year}-${t.data.month.toString().padLeft(2, '0')}';
    }).toSet().toList();

    meses.sort((a, b) => b.compareTo(a));
    return meses;
  }

  String _nomeMes(String mes) {
    final partes = mes.split('-');
    final ano = int.parse(partes[0]);
    final numeroMes = int.parse(partes[1]);

    const nomes = [
      'Janeiro', 'Fevereiro', 'Março', 'Abril',
      'Maio', 'Junho', 'Julho', 'Agosto',
      'Setembro', 'Outubro', 'Novembro', 'Dezembro',
    ];

    return '${nomes[numeroMes - 1]} / $ano';
  }

  List<Transacao> get _filtradas {
    final termo = _busca.trim().toLowerCase();

    final lista = widget.transacoes.where((t) {
      final categoria = _categorias.where(
        (c) => c.id == t.categoriaId,
      );

      final nomeCategoria = categoria.isEmpty
          ? t.categoriaId
          : categoria.first.nome;

      final correspondeBusca =
          termo.isEmpty ||
          t.descricao.toLowerCase().contains(termo) ||
          nomeCategoria.toLowerCase().contains(termo);

      final correspondeTipo =
          _tipoSelecionado == null || t.tipo == _tipoSelecionado;

      final correspondeCategoria =
          _categoriaSelecionada == null ||
          t.categoriaId == _categoriaSelecionada;

      final mes = '${t.data.year}-${t.data.month.toString().padLeft(2, '0')}';

      final correspondeMes =
          _mesSelecionado == null || mes == _mesSelecionado;

      return correspondeBusca &&
          correspondeTipo &&
          correspondeCategoria &&
          correspondeMes;
    }).toList();

    switch (_ordenacao) {
      case 'data_antiga':
        lista.sort((a, b) => a.data.compareTo(b.data));
        break;
      case 'valor_maior':
        lista.sort((a, b) => b.valor.compareTo(a.valor));
        break;
      case 'valor_menor':
        lista.sort((a, b) => a.valor.compareTo(b.valor));
        break;
      default:
        lista.sort((a, b) => b.data.compareTo(a.data));
    }

    return lista;
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtradas;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (texto) {
              setState(() => _busca = texto);
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar transação ou categoria',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<TipoTransacao?>(
                      initialValue: _tipoSelecionado,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Tipo',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: null,
                          child: Text('Todos'),
                        ),
                        DropdownMenuItem(
                          value: TipoTransacao.receita,
                          child: Text('Receitas'),
                        ),
                        DropdownMenuItem(
                          value: TipoTransacao.despesa,
                          child: Text('Despesas'),
                        ),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          _tipoSelecionado = valor;
                          _categoriaSelecionada = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _categoriaSelecionada,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Todas'),
                        ),
                        ..._categorias
                            .where((c) =>
                                _tipoSelecionado == null ||
                                c.tipo == _tipoSelecionado)
                            .map((c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Text(
                                    c.nome,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )),
                      ],
                      onChanged: (valor) {
                        setState(() {
                          _categoriaSelecionada = valor;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _mesSelecionado,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Mês',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Todos os meses'),
                        ),
                        ..._mesesDisponiveis.map((mes) {
                          return DropdownMenuItem(
                            value: mes,
                            child: Text(
                              _nomeMes(mes),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (valor) {
                        setState(() => _mesSelecionado = valor);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _ordenacao,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Ordenar',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'data_recente',
                          child: Text('Mais recentes'),
                        ),
                        DropdownMenuItem(
                          value: 'data_antiga',
                          child: Text('Mais antigas'),
                        ),
                        DropdownMenuItem(
                          value: 'valor_maior',
                          child: Text('Maior valor'),
                        ),
                        DropdownMenuItem(
                          value: 'valor_menor',
                          child: Text('Menor valor'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor != null) {
                          setState(() => _ordenacao = valor);
                        }
                      },
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _busca = '';
                      _tipoSelecionado = null;
                      _categoriaSelecionada = null;
                      _mesSelecionado = null;
                      _ordenacao = 'data_recente';
                    });
                  },
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Limpar filtros'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: lista.isEmpty
              ? EstadoVazio(
                  mensagem: widget.transacoes.isEmpty
                      ? 'Nenhuma transação cadastrada'
                      : 'Nenhuma transação encontrada',
                  icone: Icons.receipt_long_outlined,
                )
              : ListView.builder(
                  itemCount: lista.length,
                  itemBuilder: (context, i) {
                    final t = lista[i];

                    return ItemTransacao(
                      transacao: t,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetalhesTransacaoScreen(
                              transacao: t,
                              onEditar: (
                                String descricao,
                                double valor,
                                tipo,
                                String categoriaId,
                                DateTime data,
                              ) {
                                return widget.onEditar(
                                  t.copyWith(
                                    descricao: descricao,
                                    valor: valor,
                                    tipo: tipo,
                                    categoriaId: categoriaId,
                                    data: data,
                                  ),
                                );
                              },
                              onExcluir: () {
                                return widget.onExcluir(t.id);
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
