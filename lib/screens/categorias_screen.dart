import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../services/categoria_service.dart';
import '../widgets/dialogo_categoria.dart';

class CategoriasScreen extends StatefulWidget {
  /// Avisa a tela pai que as categorias mudaram (para recarregar as outras abas).
  final VoidCallback? onAlterado;

  const CategoriasScreen({super.key, this.onAlterado});

  @override
  State<CategoriasScreen> createState() => _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  final CategoriaService _service = CategoriaService();

  List<Categoria> _categorias = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final categorias = await _service.listar();

      if (!mounted) return;

      setState(() {
        _categorias = categorias;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _carregando = false);
      _mensagem('Erro ao carregar categorias.');
    }
  }

  void _mensagem(String texto) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  /// Abre o diálogo de criação (categoria nula) ou edição.
  /// A gravação acontece aqui, via service; o diálogo só coleta os dados.
  Future<void> _abrirFormulario({Categoria? categoria}) async {
    final salvou = await showDialog<bool>(
      context: context,
      builder: (_) => DialogoCategoria(
        categoria: categoria,
        onSalvar: (nova) {
          return categoria == null
              ? _service.adicionar(nova)
              : _service.atualizar(nova);
        },
      ),
    );

    if (salvou != true) return;

    await _carregar();
    widget.onAlterado?.call();
    _mensagem('Categoria salva com sucesso!');
  }

  Future<void> _excluir(Categoria categoria) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir categoria'),
        content: Text(
          'Deseja realmente excluir "${categoria.nome}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _service.excluir(categoria.id);
      await _carregar();
      widget.onAlterado?.call();
      _mensagem('Categoria excluída com sucesso!');
    } catch (e) {
      _mensagem(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _abrirFormulario(),
              icon: const Icon(Icons.add),
              label: const Text('Nova categoria'),
            ),
          ),
        ),
        Expanded(
          child: _categorias.isEmpty
              ? const Center(
                  child: Text('Nenhuma categoria cadastrada.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: _categorias.length,
                  itemBuilder: (context, index) {
                    final categoria = _categorias[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Color(categoria.cor),
                          child: Icon(
                            categoria.tipo == TipoTransacao.receita
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(categoria.nome),
                        subtitle: Text(
                          categoria.tipo == TipoTransacao.receita
                              ? 'Receita'
                              : 'Despesa',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (opcao) {
                            if (opcao == 'editar') {
                              _abrirFormulario(categoria: categoria);
                            } else if (opcao == 'excluir') {
                              _excluir(categoria);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'editar',
                              child: Text('Editar'),
                            ),
                            PopupMenuItem(
                              value: 'excluir',
                              child: Text('Excluir'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}