import 'package:flutter/material.dart';
import 'categorias_screen.dart';
import 'formulario_transacao_screen.dart';
import 'lista_transacoes_screen.dart';
import 'resumo_screen.dart';

/// Tela principal: alterna entre Resumo, Transações e Categorias.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indice = 0;

  static const _titulos = ['Resumo', 'Transações', 'Categorias'];

  static const _telas = [
    ResumoScreen(),
    ListaTransacoesScreen(),
    CategoriasScreen(),
  ];

  void _abrirFormulario() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FormularioTransacaoScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titulos[_indice])),
      body: IndexedStack(index: _indice, children: _telas),
      // O botão de nova transação aparece só nas abas de Resumo e Transações.
      floatingActionButton: _indice == 2
          ? null
          : FloatingActionButton.extended(
              onPressed: _abrirFormulario,
              icon: const Icon(Icons.add),
              label: const Text('Nova transação'),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Resumo'),
          NavigationDestination(icon: Icon(Icons.list), label: 'Transações'),
          NavigationDestination(icon: Icon(Icons.category), label: 'Categorias'),
        ],
      ),
    );
  }
}