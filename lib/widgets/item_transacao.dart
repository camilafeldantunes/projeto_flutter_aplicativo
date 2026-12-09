
import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../utils/formatadores.dart';

class ItemTransacao extends StatefulWidget {
  final Transacao transacao;
  final VoidCallback onTap;

  const ItemTransacao({
    super.key,
    required this.transacao,
    required this.onTap,
  });

  @override
  State<ItemTransacao> createState() => _ItemTransacaoState();
}

class _ItemTransacaoState extends State<ItemTransacao> {
  final CategoriaService _categoriaService = CategoriaService();

  String _nomeCategoria = 'Carregando...';

  @override
  void initState() {
    super.initState();
    _carregarCategoria();
  }

  @override
  void didUpdateWidget(covariant ItemTransacao oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.transacao.categoriaId !=
        widget.transacao.categoriaId) {
      _carregarCategoria();
    }
  }

  Future<void> _carregarCategoria() async {
    try {
      final List<Categoria> categorias =
          await _categoriaService.listar();

      final resultado = categorias.where(
        (categoria) =>
            categoria.id == widget.transacao.categoriaId,
      );

      if (!mounted) return;

      setState(() {
        _nomeCategoria = resultado.isNotEmpty
            ? resultado.first.nome
            : 'Categoria não encontrada';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _nomeCategoria = 'Categoria não encontrada';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final receita =
        widget.transacao.tipo == TipoTransacao.receita;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 4,
        ),
        leading: Icon(
          receita ? Icons.arrow_upward : Icons.arrow_downward,
          color: receita ? Colors.green : Colors.red,
        ),
        title: Text(
          widget.transacao.descricao,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          _nomeCategoria,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 105),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              'R\$ ${formatarValor(widget.transacao.valor)}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        onTap: widget.onTap,
      ),
    );
  }
}
