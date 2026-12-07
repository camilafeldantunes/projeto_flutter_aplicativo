
import 'package:flutter/material.dart';
import 'detalhes_transacao_screen.dart';

class ListaTransacoesScreen extends StatelessWidget {
  final List<(String, String, String)> transacoes;

  const ListaTransacoesScreen({
    super.key,
    required this.transacoes,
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
                    final (
                      descricao,
                      categoria,
                      valor
                    ) = transacoes[i];

                    return ListTile(
                      leading: const Icon(
                        Icons.arrow_downward,
                        color: Colors.red,
                      ),

                      title: Text(descricao),

                      subtitle: Text(categoria),

                      trailing: Text('R\$ $valor'),

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DetalhesTransacaoScreen(
                              descricao: descricao,
                              categoria: categoria,
                              valor: valor,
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
