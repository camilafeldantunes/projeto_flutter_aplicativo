import '../models/transacao.dart';
import 'armazenamento_service.dart';

/// CRUD de transações. As telas usam esta classe e não sabem
/// onde nem como os dados são guardados.
class TransacaoService {
  static const _chave = 'transacoes';
  final ArmazenamentoService _armazenamento;

  TransacaoService([ArmazenamentoService? armazenamento])
      : _armazenamento = armazenamento ?? ArmazenamentoService();

  /// READ: devolve todas, da mais recente para a mais antiga.
  Future<List<Transacao>> listar() async {
    final dados = await _armazenamento.lerLista(_chave);
    final lista = dados.map(Transacao.fromMap).toList();
    lista.sort((a, b) => b.data.compareTo(a.data));
    return lista;
  }

  /// CREATE
  Future<void> adicionar(Transacao transacao) async {
    final todas = await listar();
    await _salvar([...todas, transacao]);
  }

  /// UPDATE: troca a transação que tem o mesmo id.
  Future<void> atualizar(Transacao transacao) async {
    final todas = await listar();
    final atualizadas =
        todas.map((t) => t.id == transacao.id ? transacao : t).toList();
    await _salvar(atualizadas);
  }

  /// DELETE
  Future<void> excluir(String id) async {
    final todas = await listar();
    await _salvar(todas.where((t) => t.id != id).toList());
  }

  Future<void> _salvar(List<Transacao> transacoes) {
    return _armazenamento.salvarLista(
      _chave,
      transacoes.map((t) => t.toMap()).toList(),
    );
  }
}