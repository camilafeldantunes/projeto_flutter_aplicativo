import 'package:flutter/material.dart';

class ResumoScreen extends StatelessWidget {
  const ResumoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: calcular com as transações reais do mês.
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saldo do mês'),
                SizedBox(height: 8),
                Text(
                  'R\$ 1.250,00',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Card(
                child: ListTile(
                  title: Text('Receitas'),
                  subtitle: Text('R\$ 2.000,00'),
                  leading: Icon(Icons.arrow_upward, color: Colors.green),
                ),
              ),
            ),
            Expanded(
              child: Card(
                child: ListTile(
                  title: Text('Despesas'),
                  subtitle: Text('R\$ 750,00'),
                  leading: Icon(Icons.arrow_downward, color: Colors.red),
                ),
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