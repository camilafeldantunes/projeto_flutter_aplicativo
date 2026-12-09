
import 'package:flutter/material.dart';

import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../services/transacao_service.dart';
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

  final _service = TransacaoService();
  final _categoriaService = CategoriaService();

  List<Transacao> _transacoes = [];
  bool _carregando = true;

  int _versaoCategorias = 0;

  void _atualizarCategorias() {
    setState(() {
      _versaoCategorias++;
    });
  }

  static const _titulos = [
    'Resumo',
    'Transações',
    'Categorias',
  ];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      await _categoriaService.listar();
      final lista = await _service.listar();

      if (!mounted) return;

      setState(() {
        _transacoes = lista;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _carregando = false);
      _mostrarMensagem('Não foi possível carregar os dados.');
    }
  }

  // CREATE
  Future<void> _salvarTransacao(
    String descricao,
    double valor,
    TipoTransacao tipo,
    String categoriaId,
    DateTime data,
  ) async {
    await _service.adicionar(
      Transacao(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        descricao: descricao,
        valor: valor,
        data: data,
        tipo: tipo,
        categoriaId: categoriaId,
      ),
    );

    await _carregar();
    _mostrarMensagem('Transação salva com sucesso');
  }

  void _abrirFormulario() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioTransacaoScreen(
          onSalvar: _salvarTransacao,
        ),
      ),
    );
  }

  // UPDATE
  Future<void> _editarTransacao(Transacao atualizada) async {
    await _service.atualizar(atualizada);
    await _carregar();
    _mostrarMensagem('Transação atualizada');
  }

  // DELETE
  Future<void> _excluirTransacao(String id) async {
    await _service.excluir(id);
    await _carregar();
    _mostrarMensagem('Transação excluída');
  }

  void _mostrarMensagem(String texto) {
    if (!mounted) return;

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
      body: _carregando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : IndexedStack(
              index: _indice,
              children: [
                ResumoScreen(
                  key: ValueKey('resumo_$_versaoCategorias'),
                  transacoes: _transacoes,
                ),
                ListaTransacoesScreen(
                  key: ValueKey(_versaoCategorias),
                  transacoes: _transacoes,
                  onEditar: _editarTransacao,
                  onExcluir: _excluirTransacao,
                ),
                CategoriasScreen(
                  onAlterado: _atualizarCategorias,
                ),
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
          setState(() {
            _indice = i;
          });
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
