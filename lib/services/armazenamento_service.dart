import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Camada mais baixa: lê e grava listas de mapas como JSON no
/// shared_preferences. Os outros serviços usam esta classe e não
/// conhecem os detalhes de como o armazenamento funciona.
class ArmazenamentoService {
  Future<List<Map<String, dynamic>>> lerLista(String chave) async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(chave);
    if (texto == null) return [];

    final lista = jsonDecode(texto) as List<dynamic>;
    return lista.cast<Map<String, dynamic>>();
  }

  Future<void> salvarLista(
    String chave,
    List<Map<String, dynamic>> itens,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(chave, jsonEncode(itens));
  }
}