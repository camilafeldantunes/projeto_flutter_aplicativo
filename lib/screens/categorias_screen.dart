
import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../services/categoria_service.dart';

class CategoriasScreen extends StatefulWidget {
  final VoidCallback? onAlterado;

  const CategoriasScreen({super.key, this.onAlterado,});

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  Future<void> _abrirFormulario({Categoria? categoria}) async {
    final nomeController = TextEditingController(
      text: categoria?.nome ?? '',
    );

    TipoTransacao tipo = categoria?.tipo ?? TipoTransacao.despesa;
    int cor = categoria?.cor ?? 0xFF2196F3;

    const cores = [
      0xFF4CAF50,
      0xFF2196F3,
      0xFFFF9800,
      0xFF9C27B0,
      0xFFF44336,
      0xFF009688,
      0xFF795548,
      0xFF607D8B,
    ];

    final resultado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialogo) {
            return AlertDialog(
              title: Text(
                categoria == null
                    ? 'Nova categoria'
                    : 'Editar categoria',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nomeController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Nome da categoria',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<TipoTransacao>(
                      initialValue: tipo,
                      decoration: const InputDecoration(
                        labelText: 'Tipo',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: TipoTransacao.receita,
                          child: Text('Receita'),
                        ),
                        DropdownMenuItem(
                          value: TipoTransacao.despesa,
                          child: Text('Despesa'),
                        ),
                      ],
                      onChanged: (valor) {
                        if (valor != null) {
                          atualizarDialogo(() => tipo = valor);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Cor da categoria'),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final corOpcao in cores)
                          GestureDetector(
                            onTap: () {
                              atualizarDialogo(() => cor = corOpcao);
                            },
                            child: CircleAvatar(
                              radius: 19,
                              backgroundColor: Color(corOpcao),
                              child: cor == corOpcao
                                  ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () async {
                    final nome = nomeController.text.trim();

                    if (nome.length < 2) {
                      _mensagem(
                        'Informe um nome com pelo menos 2 caracteres.',
                      );
                      return;
                    }

                    try {
                      if (categoria == null) {
                        await _service.adicionar(
                          Categoria(
                            id: DateTime.now()
                                .microsecondsSinceEpoch
                                .toString(),
                            nome: nome,
                            tipo: tipo,
                            cor: cor,
                          ),
                        );
                      } else {
                        await _service.atualizar(
                          categoria.copyWith(
                            nome: nome,
                            tipo: tipo,
                            cor: cor,
                          ),
                        );
                      }

                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, true);
                      }
                    } catch (e) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: Text(
                              e.toString().replaceFirst('Exception: ', ''),
                            ),
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    nomeController.dispose();

    if (resultado == true) {
      await _carregar();
      widget.onAlterado?.call();

      if (mounted) {
        _mensagem('Categoria salva com sucesso!');
      }
    }
  }

  Future<void> _excluir(Categoria categoria) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir categoria'),
        content: Text(
          'Deseja realmente excluir "${categoria.nome}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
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

      if (mounted) {
        _mensagem('Categoria excluída com sucesso!');
      }
    } catch (e) {
      if (mounted) {
        _mensagem(
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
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
