
import 'package:flutter/material.dart';

import '../models/transacao.dart';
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
  String _busca = '';

  List<Transacao> get _filtradas {
    final termo = _busca.trim().toLowerCase();

    if (termo.isEmpty) {
      return widget.transacoes;
    }

    return widget.transacoes.where((t) {
      return t.descricao.toLowerCase().contains(termo) ||
          t.categoriaId.toLowerCase().contains(termo);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtradas;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (texto) {
              setState(() {
                _busca = texto;
              });
            },
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar transação',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: lista.isEmpty
              ? EstadoVazio(
                  mensagem: widget.transacoes.isEmpty
                      ? 'Nenhuma transação cadastrada'
                      : 'Nenhum resultado para "$_busca"',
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
