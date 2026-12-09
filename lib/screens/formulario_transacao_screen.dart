
import 'package:flutter/material.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../utils/formatadores.dart';

typedef SalvarTransacaoCallback = Future<void> Function(
  String descricao,
  double valor,
  TipoTransacao tipo,
);

class FormularioTransacaoScreen extends StatefulWidget {
  final SalvarTransacaoCallback onSalvar;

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

class _FormularioTransacaoScreenState
    extends State<FormularioTransacaoScreen> {

  final _formKey = GlobalKey<FormState>();

  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();

  TipoTransacao _tipo = TipoTransacao.despesa;

  bool _salvando = false;

  bool get _editando => widget.transacao != null;

  @override
  void initState() {
    super.initState();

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

  Future<void> _salvar() async {

    // Impede dois salvamentos simultâneos.
    if (_salvando) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _salvando = true;
    });

    try {
      final valor = double.parse(
        _valorController.text
            .trim()
            .replaceAll(',', '.'),
      );

      final descricao = _descricaoController.text.trim();

      // Aguarda a gravação antes de fechar a tela.
      await widget.onSalvar(
        descricao,
        valor,
        _tipo,
      );

      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível salvar a transação',
            ),
          ),
        );
      }

    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editando
              ? 'Editar transação'
              : 'Nova transação',
        ),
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

              onSelectionChanged: _salvando
                  ? null
                  : (selecao) {
                      setState(() {
                        _tipo = selecao.first;
                      });
                    },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _descricaoController,
              enabled: !_salvando,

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
              enabled: !_salvando,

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
                  (v ?? '').trim().replaceAll(',', '.'),
                );

                if (numero == null ||
                    !numero.isFinite ||
                    numero <= 0) {
                  return 'Informe um valor maior que zero';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            FilledButton(
              onPressed: _salvando ? null : _salvar,

              child: _salvando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
