
import 'package:flutter/material.dart';

import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../utils/formatadores.dart';
import 'formulario_transacao_screen.dart';

class DetalhesTransacaoScreen extends StatefulWidget {
  final Transacao transacao;

  final Future<void> Function(
    String descricao,
    double valor,
    TipoTransacao tipo,
    String categoriaId,
    DateTime data,
  ) onEditar;

  final Future<void> Function() onExcluir;

  const DetalhesTransacaoScreen({
    super.key,
    required this.transacao,
    required this.onEditar,
    required this.onExcluir,
  });

  @override
  State<DetalhesTransacaoScreen> createState() =>
      _DetalhesTransacaoScreenState();
}

class _DetalhesTransacaoScreenState
    extends State<DetalhesTransacaoScreen> {
  final CategoriaService _categoriaService = CategoriaService();

  String _nomeCategoria = 'Carregando...';

  @override
  void initState() {
    super.initState();
    _carregarCategoria();
  }

  Future<void> _carregarCategoria() async {
    try {
      final categorias = await _categoriaService.listar();

      final categoria = categorias.where(
        (c) => c.id == widget.transacao.categoriaId,
      );

      if (!mounted) return;

      setState(() {
        _nomeCategoria = categoria.isNotEmpty
            ? categoria.first.nome
            : 'Categoria não encontrada';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _nomeCategoria = 'Categoria não encontrada';
      });
    }
  }

  Future<void> _confirmarExclusao(BuildContext context) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir transação?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmou != true || !context.mounted) return;

    try {
      await widget.onExcluir();

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível excluir a transação.'),
          ),
        );
      }
    }
  }

  Future<void> _editar(BuildContext context) async {
    final transacao = widget.transacao;

    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioTransacaoScreen(
          transacao: transacao,
          onSalvar: widget.onEditar,
        ),
      ),
    );

    if (salvou == true && context.mounted) {
      Navigator.pop(context);
    }
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year}';
  }

  @override
  Widget build(BuildContext context) {
    final transacao = widget.transacao;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editar(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmarExclusao(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Descrição'),
            subtitle: Text(transacao.descricao),
          ),
          ListTile(
            title: const Text('Categoria'),
            subtitle: Text(_nomeCategoria),
          ),
          ListTile(
            title: const Text('Valor'),
            subtitle: Text(
              'R\$ ${formatarValor(transacao.valor)}',
            ),
          ),
          ListTile(
            title: const Text('Data'),
            subtitle: Text(_formatarData(transacao.data)),
          ),
          ListTile(
            title: const Text('Tipo'),
            subtitle: Text(
              transacao.tipo == TipoTransacao.receita
                  ? 'Receita'
                  : 'Despesa',
            ),
          ),
        ],
      ),
    );
  }
}
