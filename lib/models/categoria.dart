import 'tipo_transacao.dart';

class Categoria {
  final String id;
  final String nome;
  final TipoTransacao tipo;
  final int cor; // valor ARGB, ex.: 0xFF4CAF50

  const Categoria({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.cor,
  });

  Categoria copyWith({String? nome, TipoTransacao? tipo, int? cor}) {
    return Categoria(
      id: id,
      nome: nome ?? this.nome,
      tipo: tipo ?? this.tipo,
      cor: cor ?? this.cor,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'tipo': tipo.name,
        'cor': cor,
      };

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'] as String,
      nome: map['nome'] as String? ?? 'Sem nome',
      // Valor inválido ou ausente vira despesa, em vez de quebrar o app.
      tipo: TipoTransacao.values.asNameMap()[map['tipo']] ??
          TipoTransacao.despesa,
      cor: map['cor'] as int? ?? 0xFF9E9E9E,
    );
  }
}