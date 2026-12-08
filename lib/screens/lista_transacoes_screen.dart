
import 'package:flutter/material.dart';
import 'detalhes_transacao_screen.dart';
import 'package:projeto_flutter/models/tipo_transacao.dart';
import 'package:projeto_flutter/models/transacao.dart';
import 'package:projeto_flutter/utils/formatadores.dart';


class ListaTransacoesScreen extends StatelessWidget {
  final List<Transacao> transacoes;
  final void Function(Transacao) onEditar;
  final void Function(String id) onExcluir;

  const ListaTransacoesScreen({
    super.key,
    required this.transacoes,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar transação',
              border: OutlineInputBorder(),
            ),
          ),
        ),

        Expanded(
          child: transacoes.isEmpty
              ? const Center(
                  child: Text('Nenhuma transação cadastrada'),
                )
              : ListView.builder(
                  itemCount: transacoes.length,
                                    itemBuilder: (context, i) {
                    final t = transacoes[i];
                    final receita = t.tipo == TipoTransacao.receita;

                    return ListTile(
                      leading: Icon(
                        receita ? Icons.arrow_upward : Icons.arrow_downward,
                        color: receita ? Colors.green : Colors.red,
                      ),
                      title: Text(t.descricao),
                      subtitle: Text(t.categoriaId),
                      trailing: Text('R\$ ${formatarValor(t.valor)}'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetalhesTransacaoScreen(
                              transacao: t,
                              onEditar: (descricao, valor) => onEditar(
                                t.copyWith(descricao: descricao, valor: valor),
                              ),
                              onExcluir: () => onExcluir(t.id),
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
