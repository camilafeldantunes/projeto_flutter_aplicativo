import 'package:flutter/material.dart';

class CategoriasScreen extends StatelessWidget {
  const CategoriasScreen({super.key});

  // TODO: substituir por categorias reais (CRUD).
  static const _exemplos = [
    ('Salário', Colors.green),
    ('Alimentação', Colors.orange),
    ('Transporte', Colors.blue),
    ('Lazer', Colors.purple),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final (nome, cor) in _exemplos)
          ListTile(
            leading: CircleAvatar(backgroundColor: cor, radius: 12),
            title: Text(nome),
            trailing: const Icon(Icons.chevron_right),
          ),
      ],
    );
  }
}