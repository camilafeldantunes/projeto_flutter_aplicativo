
import 'package:flutter/material.dart';
import 'categorias_screen.dart';
import 'formulario_transacao_screen.dart';
import 'lista_transacoes_screen.dart';
import 'resumo_screen.dart';
import 'package:projeto_flutter/models/tipo_transacao.dart';
import 'package:projeto_flutter/models/transacao.dart';
import 'package:projeto_flutter/services/transacao_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indice = 0;

  final _service = TransacaoService();
  List<Transacao> _transacoes = [];
  bool _carregando = true;

  static const _titulos = ['Resumo', 'Transações', 'Categorias'];

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Lê as transações salvas e atualiza a tela.
  Future<void> _carregar() async {
    try {
      final lista = await _service.listar();
      if (!mounted) return;
      setState(() {
        _transacoes = lista;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      _mostrarMensagem('Não foi possível carregar as transações');
    }
  }

  void _abrirFormulario() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioTransacaoScreen(
          onSalvar: (descricao, valor) async {
            try {
              await _service.adicionar(
                Transacao(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  descricao: descricao,
                  valor: valor,
                  data: DateTime.now(),
                  tipo: TipoTransacao.despesa,
                  // TODO: categoriaId guarda o nome até existir o
                  // CategoriaService; depois virá do formulário.
                  categoriaId: 'Outros',
                ),
              );
              await _carregar();
              _mostrarMensagem('Transação salva com sucesso');
            } catch (e) {
              _mostrarMensagem('Erro ao salvar a transação');
            }
          },
        ),
      ),
    );
  }

  /// UPDATE
  Future<void> _editarTransacao(Transacao atualizada) async {
    try {
      await _service.atualizar(atualizada);
      await _carregar();
      _mostrarMensagem('Transação atualizada');
    } catch (e) {
      _mostrarMensagem('Erro ao atualizar a transação');
    }
  }

  /// DELETE
  Future<void> _excluirTransacao(String id) async {
    try {
      await _service.excluir(id);
      await _carregar();
      _mostrarMensagem('Transação excluída');
    } catch (e) {
      _mostrarMensagem('Erro ao excluir a transação');
    }
  }

  void _mostrarMensagem(String texto) {
    // O widget pode ter saído da tela durante o await.
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titulos[_indice])),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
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
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Resumo'),
          NavigationDestination(icon: Icon(Icons.list), label: 'Transações'),
          NavigationDestination(
            icon: Icon(Icons.category),
            label: 'Categorias',
          ),
        ],
      ),
    );
  }
}