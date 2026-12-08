import 'package:flutter/material.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../utils/formatadores.dart';

/// Linha de uma transação: ícone por tipo, descrição, categoria e valor.
class ItemTransacao extends StatelessWidget {
  final Transacao transacao;
  final VoidCallback onTap;

  const ItemTransacao({
    super.key,
    required this.transacao,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final receita = transacao.tipo == TipoTransacao.receita;

    return ListTile(
      leading: Icon(
        receita ? Icons.arrow_upward : Icons.arrow_downward,
        color: receita ? Colors.green : Colors.red,
      ),
      title: Text(transacao.descricao),
      subtitle: Text(transacao.categoriaId),
      trailing: Text('R\$ ${formatarValor(transacao.valor)}'),
      onTap: onTap,
    );
  }
}