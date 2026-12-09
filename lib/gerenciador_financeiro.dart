import 'movimentacao.dart';

class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final double saldo;
  final Map<Categoria, double> gastosPorCategoria;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.saldo,
    required this.gastosPorCategoria,
  });
}

class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  /// Valida um texto obrigatório (não vazio) e devolve-o sem espaços nas pontas.
  static String validarTexto(String? entrada, String campo) {
    final texto = (entrada ?? '').trim();
    if (texto.isEmpty) {
      throw FormatException('$campo não pode ser vazia.');
    }
    return texto;
  }

  /// Converte texto em valor numérico, positivo e finito.
  static double validarValor(String? entrada) {
    final texto = (entrada ?? '').trim().replaceAll(',', '.');
    final valor = double.tryParse(texto);
    if (valor == null) {
      throw const FormatException('O valor deve ser numérico.');
    }
    if (!valor.isFinite) {
      throw const FormatException('O valor deve ser finito.');
    }
    if (valor <= 0) {
      throw const FormatException('O valor deve ser positivo.');
    }
    return valor;
  }

  Movimentacao adicionar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required Categoria categoria,
  }) {
    if (descricao.trim().isEmpty) {
      throw const FormatException('A descrição não pode ser vazia.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw const FormatException('O valor deve ser positivo e finito.');
    }
    final mov = Movimentacao(
      id: _proximoId++,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );
    _movimentacoes.add(mov);
    return mov;
  }

  void remover(int id) {
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      throw FormatException('Nenhuma movimentação com o identificador $id.');
    }
    _movimentacoes.removeAt(indice);
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  List<Movimentacao> filtrarPorCategoria(Categoria categoria) =>
      _movimentacoes.where((m) => m.categoria == categoria).toList();

  double get totalReceitas => _movimentacoes
      .where((m) => m.tipo == TipoMovimentacao.receita)
      .fold(0.0, (soma, m) => soma + m.valor);

  double get totalDespesas => _movimentacoes
      .where((m) => m.tipo == TipoMovimentacao.despesa)
      .fold(0.0, (soma, m) => soma + m.valor);

  double get saldo => totalReceitas - totalDespesas;

  /// Despesas agrupadas por categoria, na ordem em que o enum define.
  Map<Categoria, double> get gastosPorCategoria {
    final mapa = <Categoria, double>{};
    for (final categoria in Categoria.values) {
      final total = _movimentacoes
          .where((m) =>
      m.tipo == TipoMovimentacao.despesa && m.categoria == categoria)
          .fold(0.0, (soma, m) => soma + m.valor);
      if (total > 0) mapa[categoria] = total;
    }
    return mapa;
  }

  /// Simula o carregamento do resumo com Future.delayed.
  Future<ResumoFinanceiro> carregarResumo() async {
    await Future.delayed(const Duration(seconds: 2));
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      saldo: saldo,
      gastosPorCategoria: gastosPorCategoria,
    );
  }
}