import 'dart:io';

import 'package:meu_gerenciador_financeiro/formatacao.dart';
import 'package:meu_gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:meu_gerenciador_financeiro/movimentacao.dart';

String? ler(String mensagem) {
  stdout.write(mensagem);
  return stdin.readLineSync();
}

void exibirMenu() {
  print('\n╔══════════════════════════════════╗');
  print('║  1 - Cadastrar movimentação      ║');
  print('║  2 - Consultar movimentações     ║');
  print('║  3 - Filtrar movimentações       ║');
  print('║  4 - Remover movimentação        ║');
  print('║  5 - Resumo financeiro           ║');
  print('║  0 - Sair                        ║');
  print('╚══════════════════════════════════╝');
}

void listar(List<Movimentacao> lista) {
  if (lista.isEmpty) {
    print('Nenhuma movimentação encontrada.');
    return;
  }
  for (final m in lista) {
    final tipo = m.tipo == TipoMovimentacao.receita ? 'Receita' : 'Despesa';
    print('[${m.id}] $tipo | ${m.descricao} | ${m.categoria} | '
        '${formatarReais(m.valor)}');
  }
}

void cadastrar(GerenciadorFinanceiro g) {
  print('\nTipo: 1 - Receita | 2 - Despesa');
  final opcaoTipo = (ler('Escolha: ') ?? '').trim();
  final TipoMovimentacao tipo;
  if (opcaoTipo == '1') {
    tipo = TipoMovimentacao.receita;
  } else if (opcaoTipo == '2') {
    tipo = TipoMovimentacao.despesa;
  } else {
    throw const FormatException('Tipo inválido. Use 1 ou 2.');
  }
  final descricao = ler('Descrição: ') ?? '';
  final valor = GerenciadorFinanceiro.validarValor(ler('Valor (R\$): '));
  final categoria = ler('Categoria: ') ?? '';
  final mov = g.adicionar(
    descricao: descricao,
    valor: valor,
    tipo: tipo,
    categoria: categoria,
  );
  print('Movimentação [${mov.id}] cadastrada com sucesso!');
}

void filtrar(GerenciadorFinanceiro g) {
  if (g.movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }
  print('\nFiltrar por: 1 - Tipo | 2 - Categoria');
  final opcao = (ler('Escolha: ') ?? '').trim();
  if (opcao == '1') {
    final t = (ler('1 - Receita | 2 - Despesa: ') ?? '').trim();
    if (t == '1') {
      listar(g.filtrarPorTipo(TipoMovimentacao.receita));
    } else if (t == '2') {
      listar(g.filtrarPorTipo(TipoMovimentacao.despesa));
    } else {
      throw const FormatException('Tipo inválido. Use 1 ou 2.');
    }
  } else if (opcao == '2') {
    final categoria = ler('Categoria: ') ?? '';
    if (categoria.trim().isEmpty) {
      throw const FormatException('A categoria não pode ser vazia.');
    }
    listar(g.filtrarPorCategoria(categoria));
  } else {
    throw const FormatException('Opção de filtro inválida.');
  }
}

void remover(GerenciadorFinanceiro g) {
  if (g.movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }
  final id = int.tryParse((ler('Identificador a remover: ') ?? '').trim());
  if (id == null) {
    throw const FormatException('O identificador deve ser um número inteiro.');
  }
  g.remover(id);
  print('Movimentação removida. Totais atualizados.');
}

Future<void> mostrarResumo(GerenciadorFinanceiro g) async {
  print('\nCarregando resumo financeiro...');
  final r = await g.carregarResumo();
  print('\n===== RESUMO FINANCEIRO =====');
  print('Receitas: ${formatarReais(r.totalReceitas)}');
  print('Despesas: ${formatarReais(r.totalDespesas)}');
  print('Saldo:    ${formatarReais(r.saldo)}');
  print('\nGastos por categoria:');
  if (r.gastosPorCategoria.isEmpty) {
    print('  (nenhuma despesa registrada)');
  } else {
    r.gastosPorCategoria.forEach((cat, total) {
      print('  $cat: ${formatarReais(total)}');
    });
  }
}

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();

  print('Meu Gerenciador Financeiro');
  print('Bem-vindo! Controle suas receitas e despesas com facilidade.');

  var executando = true;
  while (executando) {
    exibirMenu();
    final opcao = ler('Opção: ');
    if (opcao == null) break; // fim da entrada (Ctrl+D)

    try {
      switch (opcao.trim()) {
        case '1':
          cadastrar(gerenciador);
        case '2':
          listar(gerenciador.movimentacoes);
        case '3':
          filtrar(gerenciador);
        case '4':
          remover(gerenciador);
        case '5':
          await mostrarResumo(gerenciador);
        case '0':
          executando = false;
        default:
          print('Opção inválida. Escolha uma das opções do menu.');
      }
    } on FormatException catch (e) {
      print('Erro: ${e.message}');
    } catch (e) {
      print('Erro inesperado: $e');
    }
  }
  print('\nAté logo!');
}