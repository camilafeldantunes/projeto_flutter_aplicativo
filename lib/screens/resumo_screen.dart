
import 'package:flutter/material.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../utils/formatadores.dart';
import '../widgets/cartao_resumo.dart';

class ResumoScreen extends StatelessWidget {
  final List<Transacao> transacoes;

  const ResumoScreen({
    super.key,
    required this.transacoes,
  });

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();

    // Considera apenas as transações do mês atual.
    final transacoesDoMes = transacoes.where((t) {
      return t.data.year == agora.year &&
          t.data.month == agora.month;
    }).toList();

    // Calcula todas as receitas.
    final receitas = transacoesDoMes
        .where((t) => t.tipo == TipoTransacao.receita)
        .fold<double>(
          0,
          (total, t) => total + t.valor,
        );

    // Calcula todas as despesas.
    final despesas = transacoesDoMes
        .where((t) => t.tipo == TipoTransacao.despesa)
        .fold<double>(
          0,
          (total, t) => total + t.valor,
        );

    // Calcula o saldo.
    final saldo = receitas - despesas;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CartaoResumo(
          titulo: 'Saldo do mês',
          valor: 'R\$ ${formatarValor(saldo)}',
          tamanhoValor: 28,
          cor: saldo >= 0 ? Colors.green : Colors.red,
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: CartaoResumo(
                titulo: 'Receitas',
                valor: 'R\$ ${formatarValor(receitas)}',
                icone: Icons.arrow_upward,
                cor: Colors.green,
              ),
            ),

            Expanded(
              child: CartaoResumo(
                titulo: 'Despesas',
                valor: 'R\$ ${formatarValor(despesas)}',
                icone: Icons.arrow_downward,
                cor: Colors.red,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Resumo financeiro',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Total de transações neste mês: '
                  '${transacoesDoMes.length}',
                ),

                const SizedBox(height: 8),

                Text(
                  'Os valores são calculados com base '
                  'nas transações cadastradas.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
