/// Formata um valor em reais com duas casas decimais.
String formatarReais(double valor) {
  final negativo = valor < 0;
  final partes = valor.abs().toStringAsFixed(2).split('.');
  final inteira = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '.',
  );
  return '${negativo ? '-' : ''}R\$ $inteira,${partes[1]}';
}