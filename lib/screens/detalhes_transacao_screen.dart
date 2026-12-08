import 'package:flutter/material.dart';
import 'formulario_transacao_screen.dart';
import 'package:projeto_flutter/models/transacao.dart';
import 'package:projeto_flutter/utils/formatadores.dart';

class DetalhesTransacaoScreen extends StatelessWidget {
  final Transacao transacao;
  final void Function(String descricao, double valor) onEditar;
  final VoidCallback onExcluir;

  const DetalhesTransacaoScreen({
    super.key,
    required this.transacao,
    required this.onEditar,
    required this.onExcluir,
  });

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

    if (confirmou == true && context.mounted) {
      onExcluir(); // a HomeScreen remove e mostra a mensagem
      Navigator.pop(context);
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

    // Volta para a lista, onde o item já aparece atualizado.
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
            subtitle: Text('R\$ ${formatarValor(transacao.valor)}'),
          ),
        ],
      ),
    );
  }
}