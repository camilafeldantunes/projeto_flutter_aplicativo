import 'tipo_transacao.dart';

class Transacao {
  final String id;
  final String descricao;
  final double valor; // sempre positivo; o sinal vem do tipo
  final DateTime data;
  final TipoTransacao tipo;
  final String categoriaId;

  const Transacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.data,
    required this.tipo,
    required this.categoriaId,
  });

  Transacao copyWith({
    String? descricao,
    double? valor,
    DateTime? data,
    TipoTransacao? tipo,
    String? categoriaId,
  }) {
    return Transacao(
      id: id,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      tipo: tipo ?? this.tipo,
      categoriaId: categoriaId ?? this.categoriaId,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'descricao': descricao,
        'valor': valor,
        'data': data.toIso8601String(),
        'tipo': tipo.name,
        'categoriaId': categoriaId,
      };

  factory Transacao.fromMap(Map<String, dynamic> map) {
    return Transacao(
      id: map['id'] as String,
      descricao: map['descricao'] as String? ?? '',
      valor: (map['valor'] as num?)?.toDouble() ?? 0,
      data: DateTime.tryParse(map['data'] as String? ?? '') ?? DateTime.now(),
      tipo: TipoTransacao.values.asNameMap()[map['tipo']] ??
          TipoTransacao.despesa,
      categoriaId: map['categoriaId'] as String? ?? '',
    );
  }
}