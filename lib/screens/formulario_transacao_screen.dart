import 'package:flutter/material.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../utils/formatadores.dart';

class FormularioTransacaoScreen extends StatefulWidget {
  final void Function(String descricao, double valor, TipoTransacao tipo)
      onSalvar;

  // null = nova transação; preenchida = edição.
  final Transacao? transacao;

  const FormularioTransacaoScreen({
    super.key,
    required this.onSalvar,
    this.transacao,
  });

  @override
  State<FormularioTransacaoScreen> createState() =>
      _FormularioTransacaoScreenState();
}

class _FormularioTransacaoScreenState extends State<FormularioTransacaoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();

  // Nova transação começa como despesa, que é o caso mais comum.
  TipoTransacao _tipo = TipoTransacao.despesa;

  bool get _editando => widget.transacao != null;

  @override
  void initState() {
    super.initState();
    // Na edição, os campos já começam preenchidos.
    final t = widget.transacao;
    if (t != null) {
      _descricaoController.text = t.descricao;
      _valorController.text = formatarValor(t.valor);
      _tipo = t.tipo;
    }
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final valor = double.parse(_valorController.text.replaceAll(',', '.'));
    final descricao = _descricaoController.text.trim();

    // Envia os dados para quem abriu o formulário e volta.
    // O true avisa que houve salvamento.
    widget.onSalvar(descricao, valor, _tipo);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar transação' : 'Nova transação'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TipoTransacao>(
              segments: const [
                ButtonSegment(
                  value: TipoTransacao.despesa,
                  label: Text('Despesa'),
                  icon: Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: TipoTransacao.receita,
                  label: Text('Receita'),
                  icon: Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_tipo},
              onSelectionChanged: (selecao) =>
                  setState(() => _tipo = selecao.first),
            ),
            const SizedBox(height: 16),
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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Valor (R\$)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                // Aceita vírgula ou ponto como separador decimal.
                final numero = double.tryParse((v ?? '').replaceAll(',', '.'));
                if (numero == null || numero <= 0) {
                  return 'Informe um valor maior que zero';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}