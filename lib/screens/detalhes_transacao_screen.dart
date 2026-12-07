import 'package:flutter/material.dart';
import 'formulario_transacao_screen.dart';

class DetalhesTransacaoScreen extends StatelessWidget {
  final String descricao;
  final String categoria;
  final String valor;

  const DetalhesTransacaoScreen({
    super.key,
    required this.descricao,
    required this.categoria,
    required this.valor,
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
      // TODO: excluir de verdade pelo serviço.
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transação excluída')),
      );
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
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FormularioTransacaoScreen(
                  onSalvar: (descricao, valor) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Edição ainda não implementada'),
                      ),
                    );
                  },
                ),
              ),
            ),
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
          ListTile(title: const Text('Descrição'), subtitle: Text(descricao)),
          ListTile(title: const Text('Categoria'), subtitle: Text(categoria)),
          ListTile(title: const Text('Valor'), subtitle: Text('R\$ $valor')),
        ],
      ),
    );
  }
}