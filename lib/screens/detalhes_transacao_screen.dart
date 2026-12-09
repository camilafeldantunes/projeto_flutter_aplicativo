
import 'package:flutter/material.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../utils/formatadores.dart';
import 'formulario_transacao_screen.dart';

class DetalhesTransacaoScreen extends StatelessWidget {
  final Transacao transacao;

  final Future<void> Function(
    String descricao,
    double valor,
    TipoTransacao tipo,
  ) onEditar;

  final Future<void> Function() onExcluir;

  const DetalhesTransacaoScreen({
    super.key,
    required this.transacao,
    required this.onEditar,
    required this.onExcluir,
  });

  Future<void> _confirmarExclusao(
    BuildContext context,
  ) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir transação?'),
        content: const Text(
          'Esta ação não pode ser desfeita.',
        ),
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
      await onExcluir();

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível excluir a transação'),
          ),
        );
      }
    }
  }

  Future<void> _editar(BuildContext context) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioTransacaoScreen(
          transacao: transacao,
          onSalvar: onEditar,
        ),
      ),
    );

    if (salvou == true && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            subtitle: Text(transacao.categoriaId),
          ),

          ListTile(
            title: const Text('Valor'),
            subtitle: Text(
              'R\$ ${formatarValor(transacao.valor)}',
            ),
          ),
        ],
      ),
    );
  }
}
