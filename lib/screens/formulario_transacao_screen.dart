
import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import '../models/transacao.dart';
import '../services/categoria_service.dart';
import '../utils/formatadores.dart';

typedef SalvarTransacaoCallback = Future<void> Function(
  String descricao,
  double valor,
  TipoTransacao tipo,
  String categoriaId,
  DateTime data,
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

  final CategoriaService _categoriaService = CategoriaService();

  List<Categoria> _categorias = [];

  TipoTransacao _tipo = TipoTransacao.despesa;
  String? _categoriaId;
  DateTime _data = DateTime.now();

  bool _salvando = false;
  bool _carregandoCategorias = true;

  bool get _editando => widget.transacao != null;

  List<Categoria> get _categoriasDoTipo {
    return _categorias
        .where((categoria) => categoria.tipo == _tipo)
        .toList();
  }

  @override
  void initState() {
    super.initState();

    final transacao = widget.transacao;

    if (transacao != null) {
      _descricaoController.text = transacao.descricao;
      _valorController.text = formatarValor(transacao.valor);
      _tipo = transacao.tipo;
      _categoriaId = transacao.categoriaId;
      _data = transacao.data;
    }

    _carregarCategorias();
  }

  Future<void> _carregarCategorias() async {
    try {
      final categorias = await _categoriaService.listar();

      if (!mounted) return;

      setState(() {
        _categorias = categorias;

        final categoriaExiste = categorias.any(
          (categoria) =>
              categoria.id == _categoriaId &&
              categoria.tipo == _tipo,
        );

        if (!categoriaExiste) {
          _categoriaId = _categoriasDoTipo.isNotEmpty
              ? _categoriasDoTipo.first.id
              : null;
        }

        _carregandoCategorias = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _carregandoCategorias = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível carregar as categorias.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData() async {
    final dataSelecionada = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('pt', 'BR'),
    );

    if (dataSelecionada != null && mounted) {
      setState(() {
        _data = DateTime(
          dataSelecionada.year,
          dataSelecionada.month,
          dataSelecionada.day,
          _data.hour,
          _data.minute,
        );
      });
    }
  }

  String _formatarData(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes/${data.year}';
  }

  Future<void> _salvar() async {
    if (_salvando) return;

    if (!_formKey.currentState!.validate()) return;

    if (_categoriaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione uma categoria.'),
        ),
      );
      return;
    }

    setState(() {
      _salvando = true;
    });

    try {
      final valor = double.parse(
        _valorController.text
            .trim()
            .replaceAll('.', '')
            .replaceAll(',', '.'),
      );

      await widget.onSalvar(
        _descricaoController.text.trim(),
        valor,
        _tipo,
        _categoriaId!,
        _data,
      );

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar a transação.'),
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
          _editando ? 'Editar transação' : 'Nova transação',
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

                        _categoriaId =
                            _categoriasDoTipo.isNotEmpty
                                ? _categoriasDoTipo.first.id
                                : null;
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
              validator: (valor) {
                if (valor == null || valor.trim().length < 3) {
                  return 'Informe ao menos 3 caracteres.';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _valorController,
              enabled: !_salvando,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Valor (R\$)',
                border: OutlineInputBorder(),
              ),
              validator: (valor) {
                final numero = double.tryParse(
                  (valor ?? '')
                      .trim()
                      .replaceAll('.', '')
                      .replaceAll(',', '.'),
                );

                if (numero == null ||
                    !numero.isFinite ||
                    numero <= 0) {
                  return 'Informe um valor maior que zero.';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            if (_carregandoCategorias)
              const Center(
                child: CircularProgressIndicator(),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _categoriaId,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(),
                ),
                items: _categoriasDoTipo.map((categoria) {
                  return DropdownMenuItem<String>(
                    value: categoria.id,
                    child: Text(categoria.nome),
                  );
                }).toList(),
                onChanged: _salvando
                    ? null
                    : (valor) {
                        setState(() {
                          _categoriaId = valor;
                        });
                      },
                validator: (valor) {
                  if (valor == null) {
                    return 'Selecione uma categoria.';
                  }

                  return null;
                },
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _salvando ? null : _selecionarData,
              icon: const Icon(Icons.calendar_month),
              label: Text('Data: ${_formatarData(_data)}'),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _salvando || _carregandoCategorias
                  ? null
                  : _salvar,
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
