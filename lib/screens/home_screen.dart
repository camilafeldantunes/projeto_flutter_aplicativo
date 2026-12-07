
import 'package:flutter/material.dart';
import 'categorias_screen.dart';
import 'formulario_transacao_screen.dart';
import 'lista_transacoes_screen.dart';
import 'resumo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indice = 0;

  // Lista compartilhada de transações.
  final List<(String, String, String)> _transacoes = [
    ('Almoço', 'Alimentação', '25,50'),
    ('Ônibus', 'Transporte', '4,80'),
    ('Cinema', 'Lazer', '32,00'),
  ];

  static const _titulos = [
    'Resumo',
    'Transações',
    'Categorias'
  ];

  void _abrirFormulario() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioTransacaoScreen(
          onSalvar: (descricao, valor) {
            setState(() {
              _transacoes.insert(
                0,
                (descricao, 'Outros', valor),
              );
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Transação salva com sucesso'),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indice]),
      ),

      body: IndexedStack(
        index: _indice,
        children: [
          const ResumoScreen(),
          ListaTransacoesScreen(
            transacoes: _transacoes,
          ),
          const CategoriasScreen(),
        ],
      ),

      floatingActionButton: _indice == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: _abrirFormulario,
              icon: const Icon(Icons.add),
              label: const Text('Nova transação'),
            ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) {
          setState(() => _indice = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Resumo',
          ),
          NavigationDestination(
            icon: Icon(Icons.list),
            label: 'Transações',
          ),
          NavigationDestination(
            icon: Icon(Icons.category),
            label: 'Categorias',
          ),
        ],
      ),
    );
  }
}
