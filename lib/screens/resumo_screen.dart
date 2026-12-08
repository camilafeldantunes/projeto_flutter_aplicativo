import 'package:flutter/material.dart';
import '../widgets/cartao_resumo.dart';

class ResumoScreen extends StatelessWidget {
  const ResumoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: calcular com as transações reais do mês.
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        CartaoResumo(
          titulo: 'Saldo do mês',
          valor: 'R\$ 1.250,00',
          tamanhoValor: 28,
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: CartaoResumo(
                titulo: 'Receitas',
                valor: 'R\$ 2.000,00',
                icone: Icons.arrow_upward,
                cor: Colors.green,
              ),
            ),
            Expanded(
              child: CartaoResumo(
                titulo: 'Despesas',
                valor: 'R\$ 750,00',
                icone: Icons.arrow_downward,
                cor: Colors.red,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Card(
          child: SizedBox(
            height: 180,
            child: Center(
              child: Text('Gráfico por categoria (recurso adicional)'),
            ),
          ),
        ),
      ],
    );
  }
}