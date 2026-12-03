# Museu Treze de Maio — Banco de Dados

Projeto extensionista da disciplina de **Implementação de Banco de Dados** (UFN), desenvolvido sobre uma cópia de teste (`museutrezemaio2_teste`) do banco de dados do **Museu Treze de Maio**, em **MySQL 8.0** via **MySQL Workbench**.

## Objetivo

Analisar a estrutura relacional do acervo, identificar fragilidades e implementar melhorias em ambiente isolado de testes, sem alterar a base original de produção.

## Melhorias implementadas

| Nº | Melhoria | Objetivo | Implementação |
|---|---|---|---|
| 01 | Restrições `CHECK` | Validar limites numéricos de páginas, anos e meses de publicação. | [`melhoria_restricoes.sql`](diagnosticos_museu/melhorias/01-restricoes/melhoria_restricoes.sql) |
| 02 | Chaves primárias compostas | Impedir duplicidades em `item_acervo_assunto` e `item_acervo_colaborador`. | [`melhoria_chave_composta_item_acervo_assunto.sql`](diagnosticos_museu/melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_assunto.sql) e [`melhoria_chave_composta_item_acervo_colaborador.sql`](diagnosticos_museu/melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_colaborador.sql) |
| 03 | View `vw_catalogo_acervo` | Consolidar dados gerais, editora e subtipos (`livro`, `revista`, `jornal`). | [`vw_catalogo_acervo.sql`](diagnosticos_museu/melhorias/03-view/vw_catalogo_acervo.sql) |

Os diagnósticos, testes SQL, evidências visuais e pendências estão detalhados em [`diagnosticos_museu/README.md`](diagnosticos_museu/README.md).

## Estrutura do repositório

```text
.
├── README.md
├── database/
│   └── criar_banco_teste.sql
└── diagnosticos_museu/
    ├── README.md
    ├── evidencias/
    ├── melhorias/
    ├── testes/
    └── validacao/
```

- [`database/criar_banco_teste.sql`](database/criar_banco_teste.sql): cria a estrutura-base do schema `museutrezemaio2_teste` (sem dados populados).
- [`diagnosticos_museu/`](diagnosticos_museu/README.md): reúne scripts de diagnóstico, melhorias, testes, evidências e instruções detalhadas.

## Como reproduzir

1. Crie o schema de testes em **MySQL 8.0** executando [`database/criar_banco_teste.sql`](database/criar_banco_teste.sql).
2. Carregue os dados de exemplo disponibilizados pela equipe (os scripts de carga não estão versionados neste repositório).
3. Siga a ordem de execução e os cuidados descritos em [`diagnosticos_museu/README.md`](diagnosticos_museu/README.md).

## Escopo e cuidados

- Utilize apenas o schema de teste `museutrezemaio2_teste`; não execute os scripts na base de produção.
- Os scripts das Melhorias 01 e 02 executam `ALTER TABLE` direto e não devem ser reaplicados no mesmo banco.
- A view `vw_catalogo_acervo` não é materializada e tem foco na organização das consultas, sem garantir ganho de desempenho.
