/// Converte 25.5 em "25,50" (formato brasileiro, sem separador de milhar).
String formatarValor(double valor) {
  return valor.toStringAsFixed(2).replaceAll('.', ',');
}