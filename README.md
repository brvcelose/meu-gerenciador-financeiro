# Meu Gerenciador Financeiro

**Integrante:** Welderson Bruce Le Araujo de Sousa  
**Trilha:** Desenvolvimento Mobile

## Descrição
Gerenciador financeiro de terminal em Dart. Registra receitas e despesas em
memória, permite consultar, filtrar e remover movimentações e exibe um resumo
com receitas, despesas, saldo e gastos por categoria.

## Funcionalidades
- Cadastro de receitas e despesas (id único, descrição, valor, tipo, categoria)
- Listagem de todas as movimentações
- Filtro por tipo ou categoria
- Remoção por identificador
- Resumo financeiro com carregamento assíncrono simulado (`Future.delayed`)
- Validação de entradas com `try/catch` (valores numéricos, positivos e finitos;
  descrição e categoria não vazias; opções e ids inválidos tratados)

## Como executar
```
dart pub get
dart run
```

## Estrutura
- `bin/meu_gerenciador_financeiro.dart`: menu e interação com o usuário
- `lib/movimentacao.dart`: classe `Movimentacao` e enum `TipoMovimentacao`
- `lib/gerenciador_financeiro.dart`: regras financeiras (List + Map)
- `lib/formatacao.dart`: formatação em reais

## Uso de IA
Usada na criação e formatação do readme a partir do projeto