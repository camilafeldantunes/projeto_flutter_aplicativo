
import '../models/categoria.dart';
import '../models/tipo_transacao.dart';
import 'armazenamento_service.dart';
import 'transacao_service.dart';

class CategoriaService {
  static const String _chave = 'categorias';

  final ArmazenamentoService _armazenamento;
  final TransacaoService _transacaoService;

  CategoriaService({
    ArmazenamentoService? armazenamento,
    TransacaoService? transacaoService,
  })  : _armazenamento = armazenamento ?? ArmazenamentoService(),
        _transacaoService = transacaoService ?? TransacaoService();

  // READ
  Future<List<Categoria>> listar() async {
    final dados = await _armazenamento.lerLista(_chave);

    if (dados.isEmpty) {
      final iniciais = _categoriasIniciais();
      await _salvar(iniciais);
      return iniciais;
    }

    final categorias = dados
        .map((mapa) => Categoria.fromMap(mapa))
        .toList();

    categorias.sort(
      (a, b) => a.nome.toLowerCase().compareTo(
            b.nome.toLowerCase(),
          ),
    );

    return categorias;
  }

  // CREATE
  Future<void> adicionar(Categoria categoria) async {
    final categorias = await listar();
    final nome = categoria.nome.trim();

    if (nome.isEmpty) {
      throw Exception('Informe o nome da categoria.');
    }

    final duplicada = categorias.any(
      (c) => c.nome.trim().toLowerCase() == nome.toLowerCase(),
    );

    if (duplicada) {
      throw Exception('Já existe uma categoria com esse nome.');
    }

    await _salvar([
      ...categorias,
      categoria.copyWith(nome: nome),
    ]);
  }

  // UPDATE
  Future<void> atualizar(Categoria atualizada) async {
    final categorias = await listar();
    final nome = atualizada.nome.trim();

    if (nome.isEmpty) {
      throw Exception('Informe o nome da categoria.');
    }

    final indice = categorias.indexWhere(
      (c) => c.id == atualizada.id,
    );

    if (indice == -1) {
      throw Exception('Categoria não encontrada.');
    }

    final duplicada = categorias.any(
      (c) =>
          c.id != atualizada.id &&
          c.nome.trim().toLowerCase() == nome.toLowerCase(),
    );

    if (duplicada) {
      throw Exception('Já existe uma categoria com esse nome.');
    }

    final novasCategorias = categorias.map((categoria) {
      if (categoria.id == atualizada.id) {
        return atualizada.copyWith(nome: nome);
      }

      return categoria;
    }).toList();

    await _salvar(novasCategorias);
  }

  // DELETE
  Future<void> excluir(String id) async {
    final categorias = await listar();

    final categoria = categorias.where((c) => c.id == id);

    if (categoria.isEmpty) {
      throw Exception('Categoria não encontrada.');
    }

    final nomeAntigo = categoria.first.nome.trim().toLowerCase();
    final transacoes = await _transacaoService.listar();

    final estaEmUso = transacoes.any((transacao) {
      final vinculo = transacao.categoriaId.trim().toLowerCase();

      return vinculo == id.toLowerCase() ||
          vinculo == nomeAntigo;
    });

    if (estaEmUso) {
      throw Exception(
        'Não é possível excluir uma categoria que possui transações.',
      );
    }

    await _salvar(
      categorias.where((categoria) => categoria.id != id).toList(),
    );
  }

  Future<void> _salvar(List<Categoria> categorias) {
    return _armazenamento.salvarLista(
      _chave,
      categorias.map((categoria) => categoria.toMap()).toList(),
    );
  }

  List<Categoria> _categoriasIniciais() {
    return const [
      Categoria(
        id: 'categoria-salario',
        nome: 'Salário',
        tipo: TipoTransacao.receita,
        cor: 0xFF4CAF50,
      ),
      Categoria(
        id: 'categoria-outras-receitas',
        nome: 'Outras receitas',
        tipo: TipoTransacao.receita,
        cor: 0xFF2196F3,
      ),
      Categoria(
        id: 'categoria-alimentacao',
        nome: 'Alimentação',
        tipo: TipoTransacao.despesa,
        cor: 0xFFFF9800,
      ),
      Categoria(
        id: 'categoria-transporte',
        nome: 'Transporte',
        tipo: TipoTransacao.despesa,
        cor: 0xFF2196F3,
      ),
      Categoria(
        id: 'categoria-lazer',
        nome: 'Lazer',
        tipo: TipoTransacao.despesa,
        cor: 0xFF9C27B0,
      ),
      Categoria(
        id: 'categoria-outros',
        nome: 'Outros',
        tipo: TipoTransacao.despesa,
        cor: 0xFF9E9E9E,
      ),
    ];
  }
}
