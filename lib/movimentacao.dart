enum TipoMovimentacao { receita, despesa }

enum Categoria {
  alimentacao('Alimentação'),
  moradia('Moradia'),
  transporte('Transporte'),
  saude('Saúde'),
  educacao('Educação'),
  lazer('Lazer'),
  trabalho('Trabalho'),
  investimentos('Investimentos'),
  outros('Outros');

  final String nome;
  const Categoria(this.nome);
}

class Movimentacao {
  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final Categoria categoria;

  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
  });
}