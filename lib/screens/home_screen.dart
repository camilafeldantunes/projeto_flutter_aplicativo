
import 'package:flutter/material.dart';
import 'categorias_screen.dart';
import 'formulario_transacao_screen.dart';
import 'lista_transacoes_screen.dart';
import 'resumo_screen.dart';
import 'package:projeto_flutter/models/tipo_transacao.dart';
import 'package:projeto_flutter/models/transacao.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indice = 0;

  // TODO: categoriaId guarda o nome até existir o CategoriaService.
  final List<Transacao> _transacoes = [
    Transacao(
      id: '1',
      descricao: 'Almoço',
      valor: 25.5,
      data: DateTime(2026, 12, 1),
      tipo: TipoTransacao.despesa,
      categoriaId: 'Alimentação',
    ),
    Transacao(
      id: '2',
      descricao: 'Ônibus',
      valor: 4.8,
      data: DateTime(2026, 12, 2),
      tipo: TipoTransacao.despesa,
      categoriaId: 'Transporte',
    ),
    Transacao(
      id: '3',
      descricao: 'Cinema',
      valor: 32,
      data: DateTime(2026, 12, 3),
      tipo: TipoTransacao.despesa,
      categoriaId: 'Lazer',
    ),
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
                Transacao(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  descricao: descricao,
                  valor: valor,
                  data: DateTime.now(),
                  tipo: TipoTransacao.despesa,
                  categoriaId: 'Outros',
                ),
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

    /// UPDATE: troca a transação que tem o mesmo id.
  void _editarTransacao(Transacao atualizada) {
    setState(() {
      final i = _transacoes.indexWhere((t) => t.id == atualizada.id);
      if (i != -1) _transacoes[i] = atualizada;
    });
    _mostrarMensagem('Transação atualizada');
  }

  /// DELETE: remove pelo id.
  void _excluirTransacao(String id) {
    setState(() => _transacoes.removeWhere((t) => t.id == id));
    _mostrarMensagem('Transação excluída');
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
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
            onEditar: _editarTransacao,
            onExcluir: _excluirTransacao,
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
