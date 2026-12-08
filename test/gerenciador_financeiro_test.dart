import 'package:meu_gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:meu_gerenciador_financeiro/formatacao.dart';
import 'package:meu_gerenciador_financeiro/movimentacao.dart';
import 'package:test/test.dart';

void main() {
  late GerenciadorFinanceiro g;

  setUp(() {
    g = GerenciadorFinanceiro();
    g.adicionar(
        descricao: 'Salário',
        valor: 1500,
        tipo: TipoMovimentacao.receita,
        categoria: 'Trabalho');
    g.adicionar(
        descricao: 'Mercado',
        valor: 200.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'alimentação');
    g.adicionar(
        descricao: 'Restaurante',
        valor: 99.5,
        tipo: TipoMovimentacao.despesa,
        categoria: 'Alimentação');
  });

  group('cadastro', () {
    test('gera identificadores únicos e sequenciais', () {
      expect(g.movimentacoes.map((m) => m.id), [1, 2, 3]);
    });

    test('rejeita descrição ou categoria vazias', () {
      expect(
              () => g.adicionar(
              descricao: '  ',
              valor: 10,
              tipo: TipoMovimentacao.despesa,
              categoria: 'x'),
          throwsFormatException);
      expect(
              () => g.adicionar(
              descricao: 'x',
              valor: 10,
              tipo: TipoMovimentacao.despesa,
              categoria: ''),
          throwsFormatException);
    });
  });

  group('validarValor', () {
    test('aceita número com ponto ou vírgula', () {
      expect(GerenciadorFinanceiro.validarValor('10,5'), 10.5);
      expect(GerenciadorFinanceiro.validarValor(' 20.25 '), 20.25);
    });

    test('rejeita entradas inválidas', () {
      for (final entrada in ['abc', '', '0', '-5', 'NaN', 'Infinity', null]) {
        expect(() => GerenciadorFinanceiro.validarValor(entrada),
            throwsFormatException,
            reason: 'entrada: $entrada');
      }
    });
  });

  group('resumo', () {
    test('calcula receitas, despesas e saldo', () {
      expect(g.totalReceitas, closeTo(1500, 0.001));
      expect(g.totalDespesas, closeTo(300, 0.001));
      expect(g.saldo, closeTo(1200, 0.001));
    });

    test('agrupa despesas por categoria ignorando maiúsculas', () {
      final gastos = g.gastosPorCategoria;
      expect(gastos.keys, ['Alimentação']);
      expect(gastos['Alimentação'], closeTo(300, 0.001));
    });

    test('saldo pode ser negativo', () {
      g.adicionar(
          descricao: 'Viagem',
          valor: 5000,
          tipo: TipoMovimentacao.despesa,
          categoria: 'Lazer');
      expect(g.saldo, lessThan(0));
    });

    test('carregarResumo devolve os mesmos valores', () async {
      final r = await g.carregarResumo();
      expect(r.saldo, closeTo(1200, 0.001));
    });
  });

  group('filtros', () {
    test('por tipo', () {
      expect(g.filtrarPorTipo(TipoMovimentacao.receita).length, 1);
      expect(g.filtrarPorTipo(TipoMovimentacao.despesa).length, 2);
    });

    test('por categoria ignora maiúsculas', () {
      expect(g.filtrarPorCategoria('ALIMENTAÇÃO').length, 2);
      expect(g.filtrarPorCategoria('inexistente'), isEmpty);
    });

    test('lista as categorias existentes', () {
      expect(g.categorias, ['Alimentação', 'Trabalho']);
    });
  });

  group('remoção', () {
    test('remove por id e atualiza os totais', () {
      g.remover(2);
      expect(g.movimentacoes.length, 2);
      expect(g.totalDespesas, closeTo(99.5, 0.001));
      expect(g.saldo, closeTo(1400.5, 0.001));
    });

    test('id inexistente lança erro e não altera a lista', () {
      expect(() => g.remover(99), throwsFormatException);
      expect(g.movimentacoes.length, 3);
    });
  });

  test('formatarReais usa duas casas e separador de milhar', () {
    expect(formatarReais(1234.5), 'R\$ 1.234,50');
    expect(formatarReais(-10), '-R\$ 10,00');
    expect(formatarReais(0), 'R\$ 0,00');
  });
}