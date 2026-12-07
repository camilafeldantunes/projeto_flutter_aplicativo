
import 'package:flutter/material.dart';

class FormularioTransacaoScreen extends StatefulWidget {
  final void Function(String descricao, String valor) onSalvar;

  const FormularioTransacaoScreen({
    super.key,
    required this.onSalvar,
  });

  @override
  State<FormularioTransacaoScreen> createState() =>
      _FormularioTransacaoScreenState();
}

class _FormularioTransacaoScreenState
    extends State<FormularioTransacaoScreen> {

  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final numero = double.parse(
      _valorController.text.replaceAll(',', '.'),
    );

    final descricao = _descricaoController.text.trim();

    final valor = numero
        .toStringAsFixed(2)
        .replaceAll('.', ',');

    // Envia os dados para a tela principal.
    widget.onSalvar(descricao, valor);

    // Volta para a tela anterior.
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova transação'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().length < 3) {
                  return 'Informe ao menos 3 caracteres';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _valorController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
              decoration: const InputDecoration(
                labelText: 'Valor (R\$)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final numero = double.tryParse(
                  (v ?? '').replaceAll(',', '.'),
                );

                if (numero == null || numero <= 0) {
                  return 'Informe um valor maior que zero';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            FilledButton(
              onPressed: _salvar,
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
