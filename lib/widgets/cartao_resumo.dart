
import 'package:flutter/material.dart';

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
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icone != null) ...[
                  Icon(
                    icone,
                    color: cor,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  valor,
                  style: TextStyle(
                    fontSize: tamanhoValor,
                    fontWeight: FontWeight.bold,
                    color: cor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
