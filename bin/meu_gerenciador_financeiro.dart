import 'dart:convert';
import 'dart:io';

import 'package:meu_gerenciador_financeiro/formatacao.dart';
import 'package:meu_gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:meu_gerenciador_financeiro/movimentacao.dart';

/// Lançada quando a entrada padrão é encerrada (Ctrl+D).
class EntradaEncerrada implements Exception {}

String? ler(String mensagem) {
  stdout.write(mensagem);
  return stdin.readLineSync(encoding: utf8);
}

/// Pede um campo repetidamente até que [validar] aceite a entrada.
T lerValidado<T>(String mensagem, T Function(String entrada) validar) {
  while (true) {
    final entrada = ler(mensagem);
    if (entrada == null) throw EntradaEncerrada();
    try {
      return validar(entrada);
    } on FormatException catch (e) {
      print('Erro: ${e.message} Tente novamente.');
    }
  }
}

TipoMovimentacao validarTipo(String entrada) {
  switch (entrada.trim()) {
    case '1':
      return TipoMovimentacao.receita;
    case '2':
      return TipoMovimentacao.despesa;
    default:
      throw const FormatException('Tipo inválido. Use 1 ou 2.');
  }
}

Categoria validarCategoria(String entrada) {
  final n = int.tryParse(entrada.trim());
  if (n == null || n < 1 || n > Categoria.values.length) {
    throw FormatException(
        'Categoria inválida. Use um número de 1 a ${Categoria.values.length}.');
  }
  return Categoria.values[n - 1];
}

void exibirCategorias() {
  print('Categorias:');
  for (var i = 0; i < Categoria.values.length; i++) {
    print('  ${i + 1} - ${Categoria.values[i].nome}');
  }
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
    print('[${m.id}] $tipo | ${m.descricao} | ${m.categoria.nome} | '
        '${formatarReais(m.valor)}');
  }
}

void cadastrar(GerenciadorFinanceiro g) {
  print('\nTipo: 1 - Receita | 2 - Despesa');
  final tipo = lerValidado('Escolha: ', validarTipo);
  final descricao = lerValidado(
    'Descrição: ',
        (e) => GerenciadorFinanceiro.validarTexto(e, 'A descrição'),
  );
  final valor = lerValidado('Valor (R\$): ', GerenciadorFinanceiro.validarValor);
  exibirCategorias();
  final categoria = lerValidado('Categoria: ', validarCategoria);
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
  final opcao = lerValidado('Escolha: ', (e) {
    final o = e.trim();
    if (o != '1' && o != '2') {
      throw const FormatException('Opção de filtro inválida. Use 1 ou 2.');
    }
    return o;
  });

  if (opcao == '1') {
    print('1 - Receita | 2 - Despesa');
    final tipo = lerValidado('Escolha: ', validarTipo);
    listar(g.filtrarPorTipo(tipo));
  } else {
    exibirCategorias();
    final categoria = lerValidado('Categoria: ', validarCategoria);
    listar(g.filtrarPorCategoria(categoria));
  }
}

void remover(GerenciadorFinanceiro g) {
  if (g.movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }
  print('\nMovimentações cadastradas:');
  listar(g.movimentacoes);
  final id = lerValidado('Identificador a remover: ', (e) {
    final n = int.tryParse(e.trim());
    if (n == null) {
      throw const FormatException('O identificador deve ser um número inteiro.');
    }
    return n;
  });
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
      print('  ${cat.nome}: ${formatarReais(total)}');
    });
  }
}

Future<void> main() async {
  stdout.encoding = utf8;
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
    } on EntradaEncerrada {
      executando = false;
    } on FormatException catch (e) {
      print('Erro: ${e.message}');
    } catch (e) {
      print('Erro inesperado: $e');
    }
  }
  print('\nAté logo!');
}