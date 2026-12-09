
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../utils/formatadores.dart';
import '../widgets/cartao_resumo.dart';

class ResumoScreen extends StatefulWidget {
  final List<Transacao> transacoes;

  const ResumoScreen({
    super.key,
    required this.transacoes,
  });

  @override
  State<ResumoScreen> createState() => _ResumoScreenState();
}

class _ResumoScreenState extends State<ResumoScreen> {
  final CategoriaService _categoriaService = CategoriaService();

  List<Categoria> _categorias = [];

  @override
  void initState() {
    super.initState();
    _carregarCategorias();
  }

  Future<void> _carregarCategorias() async {
    final categorias = await _categoriaService.listar();

    if (!mounted) return;

    setState(() {
      _categorias = categorias;
    });
  }

  @override
  Widget build(BuildContext context) {
    final agora = DateTime.now();

    final transacoesDoMes = widget.transacoes.where((t) {
      return t.data.year == agora.year &&
          t.data.month == agora.month;
    }).toList();

    final receitas = transacoesDoMes
        .where((t) => t.tipo == TipoTransacao.receita)
        .fold<double>(0, (total, t) => total + t.valor);

    final despesas = transacoesDoMes
        .where((t) => t.tipo == TipoTransacao.despesa)
        .fold<double>(0, (total, t) => total + t.valor);

    final saldo = receitas - despesas;

    final despesasPorCategoria = <String, double>{};

    for (final transacao in transacoesDoMes) {
      if (transacao.tipo == TipoTransacao.despesa) {
        despesasPorCategoria.update(
          transacao.categoriaId,
          (valor) => valor + transacao.valor,
          ifAbsent: () => transacao.valor,
        );
      }
    }

    final categoriasComDespesas = despesasPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
            const SizedBox(width: 8),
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
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Despesas por categoria',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                if (categoriasComDespesas.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'Nenhuma despesa cadastrada neste mês.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else ...[
                  SizedBox(
                    height: 220,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 35,
                        sections: categoriasComDespesas.map((item) {
                          final categoria = _categorias
                              .where((c) => c.id == item.key);

                          final cor = categoria.isNotEmpty
                              ? Color(categoria.first.cor)
                              : Colors.grey;

                          return PieChartSectionData(
                            value: item.value,
                            color: cor,
                            radius: 75,
                            title:
                                '${(item.value / despesas * 100).toStringAsFixed(1)}%',
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  ...categoriasComDespesas.map((item) {
                    final categoria = _categorias
                        .where((c) => c.id == item.key);

                    final nome = categoria.isNotEmpty
                        ? categoria.first.nome
                        : 'Categoria não encontrada';

                    final cor = categoria.isNotEmpty
                        ? Color(categoria.first.cor)
                        : Colors.grey;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: cor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              nome,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'R\$ ${formatarValor(item.value)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
