import 'package:flutter/material.dart';

import '../models/categoria.dart';
import '../models/tipo_transacao.dart';

/// Diálogo para criar ou editar uma categoria.
///
/// É um StatefulWidget próprio (e não um `showDialog` com variáveis locais)
/// para que o [TextEditingController] seja criado e descartado pelo ciclo de
/// vida do widget. Descartar o controller logo após o `showDialog` retornar
/// quebra o app, porque o diálogo ainda está animando a saída da tela.
///
/// O diálogo não conhece o armazenamento: quem salva é a tela, por meio de
/// [onSalvar]. Se [onSalvar] lançar uma exceção, a mensagem é exibida aqui
/// dentro e o diálogo continua aberto. Em caso de sucesso, fecha com `true`.
class DialogoCategoria extends StatefulWidget {
  /// Categoria a editar. Nulo quando for uma categoria nova.
  final Categoria? categoria;
  final Future<void> Function(Categoria categoria) onSalvar;

  const DialogoCategoria({
    super.key,
    this.categoria,
    required this.onSalvar,
  });

  @override
  State<DialogoCategoria> createState() => _DialogoCategoriaState();
}

class _DialogoCategoriaState extends State<DialogoCategoria> {
  static const List<int> _cores = [
    0xFF4CAF50,
    0xFF2196F3,
    0xFFFF9800,
    0xFF9C27B0,
    0xFFF44336,
    0xFF009688,
    0xFF795548,
    0xFF607D8B,
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeController;
  late TipoTransacao _tipo;
  late int _cor;

  bool _salvando = false;
  String? _erro;

  bool get _editando => widget.categoria != null;

  @override
  void initState() {
    super.initState();
    final categoria = widget.categoria;
    _nomeController = TextEditingController(text: categoria?.nome ?? '');
    _tipo = categoria?.tipo ?? TipoTransacao.despesa;
    _cor = categoria?.cor ?? _cores[1];
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    // Impede envio duplicado (toque duplo no botão).
    if (_salvando) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _salvando = true;
      _erro = null;
    });

    try {
      final categoria = Categoria(
        id: widget.categoria?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        nome: _nomeController.text.trim(),
        tipo: _tipo,
        cor: _cor,
      );

      await widget.onSalvar(categoria);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _salvando = false;
        _erro = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_editando ? 'Editar categoria' : 'Nova categoria'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nomeController,
                enabled: !_salvando,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _salvar(),
                decoration: const InputDecoration(
                  labelText: 'Nome da categoria',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().length < 2) {
                    return 'Informe um nome com pelo menos 2 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TipoTransacao>(
                initialValue: _tipo,
                decoration: const InputDecoration(
                  labelText: 'Tipo',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: TipoTransacao.receita,
                    child: Text('Receita'),
                  ),
                  DropdownMenuItem(
                    value: TipoTransacao.despesa,
                    child: Text('Despesa'),
                  ),
                ],
                onChanged: _salvando
                    ? null
                    : (valor) {
                        if (valor != null) setState(() => _tipo = valor);
                      },
              ),
              const SizedBox(height: 16),
              const Text('Cor da categoria'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final corOpcao in _cores)
                    GestureDetector(
                      onTap: _salvando
                          ? null
                          : () => setState(() => _cor = corOpcao),
                      child: CircleAvatar(
                        radius: 19,
                        backgroundColor: Color(corOpcao),
                        child: _cor == corOpcao
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
              if (_erro != null) ...[
                const SizedBox(height: 16),
                Text(
                  _erro!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _salvando ? null : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _salvando ? null : _salvar,
          child: _salvando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }
}