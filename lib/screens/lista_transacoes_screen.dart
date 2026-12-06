import 'package:flutter/material.dart';
import 'detalhes_transacao_screen.dart';

class ListaTransacoesScreen extends StatelessWidget {
  const ListaTransacoesScreen({super.key});

  // TODO: substituir por dados reais vindos do serviço.
  static const _exemplos = [
    ('Almoço', 'Alimentação', '25,50'),
    ('Ônibus', 'Transporte', '4,80'),
    ('Cinema', 'Lazer', '32,00'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // TODO: filtrar a lista conforme o texto digitado.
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
          child: ListView.builder(
            itemCount: _exemplos.length,
            itemBuilder: (context, i) {
              final (descricao, categoria, valor) = _exemplos[i];
              return ListTile(
                leading: const Icon(Icons.arrow_downward, color: Colors.red),
                title: Text(descricao),
                subtitle: Text(categoria),
                trailing: Text('R\$ $valor'),
                onTap: () {
                  // Passa os dados para a tela de detalhes.
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetalhesTransacaoScreen(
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