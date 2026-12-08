import 'package:flutter/material.dart';

/// Cartão com um título e um valor, usado no Resumo
/// (saldo, receitas e despesas).
class CartaoResumo extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData? icone;
  final Color? cor;
  final double tamanhoValor;

  const CartaoResumo({
    super.key,
    required this.titulo,
    required this.valor,
    this.icone,
    this.cor,
    this.tamanhoValor = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icone != null) ...[
                  Icon(icone, color: cor, size: 18),
                  const SizedBox(width: 6),
                ],
                Text(titulo),
              ],
            ),
            const SizedBox(height: 8),
            // FittedBox evita overflow quando o valor é grande.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valor,
                style: TextStyle(
                  fontSize: tamanhoValor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}