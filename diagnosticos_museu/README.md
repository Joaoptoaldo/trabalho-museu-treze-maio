# Diagnóstico, Melhorias e Validação — Museu Treze de Maio

Documentação técnica dos scripts SQL de diagnóstico, implementação de melhorias, validação estrutural, testes comportamentais e evidências visuais desenvolvidos para o banco de dados do **Museu Treze de Maio**.

Todas as verificações e alterações foram conduzidas no schema de teste **`museutrezemaio2_teste`**, em ambiente **MySQL 8.0** via **MySQL Workbench**, preservando a base original de produção.

---

## 1. Estrutura do diretório

```text
diagnosticos_museu/
├── README.md
├── evidencias/
│   ├── 01-restricoes-check/
│   │   ├── 01-estrutura-check.png
│   │   ├── 02-bloqueio-paginas.png
│   │   ├── 03-bloqueio-ano-livro.png
│   │   ├── 04-bloqueio-ano-revista.png
│   │   ├── 05-bloqueio-mes.png
│   │   ├── 06-limites-validos-paginas.png
│   │   ├── 07-limites-validos-livros.png
│   │   └── 08-limites-validos-revistas.png
│   ├── 02-chaves-compostas/
│   │   ├── 01-estrutura-pk-composta.png
│   │   ├── 02-bloqueio-duplicidade-assunto.png
│   │   ├── 03-bloqueio-duplicidade-colaborador.png
│   │   ├── 04-nova-associacao-assunto.png
│   │   └── 05-nova-associacao-colaborador.png
│   └── 03-view-catalogo/
│       ├── 01-view-criada.png
│       ├── 02-contagem-registros.png
│       ├── 03-validacao-subtipos.png
│       ├── 04-preservacao-sem-editora.png
│       ├── 05-distribuicao-catalogo.png
│       └── 06-consulta-consolidada-catalogo.png
├── melhorias/
│   ├── 01-restricoes/
│   │   └── melhoria_restricoes.sql
│   ├── 02-relacionamentos-nn/
│   │   ├── melhoria_chave_composta_item_acervo_assunto.sql
│   │   └── melhoria_chave_composta_item_acervo_colaborador.sql
│   └── 03-view/
│       └── vw_catalogo_acervo.sql
├── testes/
│   ├── teste_bloqueio_duplicidade_item_acervo_colaborador.sql
│   ├── teste_bloqueio_duplicidade_nn.sql
│   ├── teste_fragilidade.sql
│   ├── teste_limites_validos.sql
│   ├── teste_nova_relacao.sql
│   └── teste_view_catalogo.sql
└── validacao/
    ├── 01_integridade_subtipos.sql
    ├── 02_ativo_status.sql
    ├── 03_validacao_isbn.sql
    ├── 04_validacao_issn.sql
    ├── 05_limites_numericos.sql
    ├── 06_dominios_textuais.sql
    ├── 07_teste_dominios_textuais.sql
    ├── 08_diagnostico_relacionamentos_nn.sql
    ├── 09_teste_duplicidade_pre_melhoria.sql
    └── 10_validacao_pk_composta_nn.sql
```

## 2. Pré-requisitos e ambiente

- **SGBD:** MySQL 8.0;
- **Cliente utilizado:** MySQL Workbench;
- **Schema de teste:** `museutrezemaio2_teste`;
- **Estrutura base:** criada por [`../database/criar_banco_teste.sql`](../database/criar_banco_teste.sql);
- **Massa de dados:** os diagnósticos e validações quantitativas foram conduzidos sobre uma base carregada com **1.000 itens do acervo** (500 livros, 300 revistas e 200 jornais).

> **Observação sobre os arquivos de dados:** os arquivos originais de carga e o dicionário de dados não estão versionados neste repositório. A reprodução das consultas que dependem de registros existentes exige a carga prévia dos dados de teste no schema `museutrezemaio2_teste`.

---

## 3. Inventário completo e classificação dos arquivos

### 3.1. Criação de banco

| Arquivo | Finalidade | Observação de uso |
|---|---|---|
| [`../database/criar_banco_teste.sql`](../database/criar_banco_teste.sql) | Cria o schema `museutrezemaio2_teste` e suas 12 tabelas (`acesso`, `assunto`, `colaborador`, `editora`, `item_acervo`, `exemplar`, `item_acervo_assunto`, `item_acervo_colaborador`, `jornal`, `livro`, `revista`, `usuario`) com charset `utf8mb4`. | Executar uma vez na preparação do ambiente de teste. Não popula registros e não inclui as melhorias. |

### 3.2. Diagnóstico (`validacao/`)

| Arquivo | Finalidade | Tipo de operação |
|---|---|---|
| [`validacao/01_integridade_subtipos.sql`](validacao/01_integridade_subtipos.sql) | Confere a correspondência entre `item_acervo.tipo` e as tabelas especializadas (`livro`, `revista`, `jornal`), listando divergências e um resumo quantitativo. | Somente leitura |
| [`validacao/02_ativo_status.sql`](validacao/02_ativo_status.sql) | Analisa a distribuição conjunta de `ativo` (exclusão lógica) e `status` (situação do item no acervo) por subtipo, além de listar registros com `ativo = 0` e `status = 'Ativo'`. | Somente leitura |
| [`validacao/03_validacao_isbn.sql`](validacao/03_validacao_isbn.sql) | Verifica formato (10 ou 13 caracteres sem hífens, aceitando `X` no ISBN-10) e dígito verificador dos ISBNs preenchidos em `livro`. | Somente leitura |
| [`validacao/04_validacao_issn.sql`](validacao/04_validacao_issn.sql) | Verifica formato (`NNNNNNNN` ou `NNNN-NNNN`, aceitando `X` final) e dígito verificador dos ISSNs preenchidos em `revista`. | Somente leitura |
| [`validacao/05_limites_numericos.sql`](validacao/05_limites_numericos.sql) | Procura registros existentes fora dos intervalos numéricos documentados (`numero_paginas`, `livro.ano_publicacao`, `revista.ano`, `revista.mes`). | Somente leitura |
| [`validacao/06_dominios_textuais.sql`](validacao/06_dominios_textuais.sql) | Lista valores distintos e representação hexadecimal (`HEX`) de `tipo`, `status` e `idioma` em `item_acervo`. | Somente leitura |
| [`validacao/07_teste_dominios_textuais.sql`](validacao/07_teste_dominios_textuais.sql) | Experimento controlado em `CREATE TEMPORARY TABLE ... LIKE item_acervo` tentando inserir valores inventados para `idioma`, `status` e `tipo`. | Cria e remove tabela temporária |
| [`validacao/08_diagnostico_relacionamentos_nn.sql`](validacao/08_diagnostico_relacionamentos_nn.sql) | Verifica duplicatas exatas, contagem de linhas vs. pares distintos, índices (`information_schema.STATISTICS`) e existência de PK (`TABLE_CONSTRAINTS`) em `item_acervo_colaborador`. | Somente leitura (pré ou pós-melhoria) |
| [`validacao/09_teste_duplicidade_pre_melhoria.sql`](validacao/09_teste_duplicidade_pre_melhoria.sql) | Demonstra a aceitação da duplicação do par `(1, 4)` em `item_acervo_assunto` antes da criação da PK composta, usando transação com `ROLLBACK`. | **Somente pré-melhoria** (transação com `ROLLBACK`) |

### 3.3. Implementação de melhorias (`melhorias/`)

| Arquivo | Melhoria | Finalidade | Reaplicação |
|---|---|---|---|
| [`melhorias/01-restricoes/melhoria_restricoes.sql`](melhorias/01-restricoes/melhoria_restricoes.sql) | Melhoria 01 | Adiciona 4 restrições `CHECK` (`item_acervo`, `livro`, `revista`) e consulta `information_schema` para confirmar `ENFORCED = YES`. | **Não reaplicar** no mesmo banco (usa `ALTER TABLE ... ADD CONSTRAINT` direto). |
| [`melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_assunto.sql`](melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_assunto.sql) | Melhoria 02 | Adiciona `PRIMARY KEY (id_item_acervo, id_assunto)` em `item_acervo_assunto`. | **Não reaplicar** no mesmo banco (usa `ALTER TABLE ... ADD PRIMARY KEY` direto). |
| [`melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_colaborador.sql`](melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_colaborador.sql) | Melhoria 02 | Adiciona `PRIMARY KEY (id_item_acervo, id_colaborador)` em `item_acervo_colaborador`. | **Não reaplicar** no mesmo banco (falha com `ERROR 1068`). |
| [`melhorias/03-view/vw_catalogo_acervo.sql`](melhorias/03-view/vw_catalogo_acervo.sql) | Melhoria 03 | Cria a view `vw_catalogo_acervo` (`CREATE OR REPLACE VIEW`) e executa `SHOW FULL TABLES` + `SELECT ... LIMIT 20` de demonstração. | **Pode ser reexecutado** (`CREATE OR REPLACE VIEW`). |

### 3.4. Validação estrutural

| Arquivo | Melhoria associada | Finalidade | Tipo de operação |
|---|---|---|---|
| [`validacao/10_validacao_pk_composta_nn.sql`](validacao/10_validacao_pk_composta_nn.sql) | Melhoria 02 | Exibe `SHOW CREATE TABLE`, confirma as PKs compostas em `information_schema.STATISTICS`, verifica ausência de duplicidades e confere que nenhuma coluna das relações N:N possui `NULL`. | Somente leitura |
| [`melhorias/01-restricoes/melhoria_restricoes.sql`](melhorias/01-restricoes/melhoria_restricoes.sql) (bloco final) | Melhoria 01 | Consulta `information_schema.TABLE_CONSTRAINTS` e `CHECK_CONSTRAINTS` confirmando as 4 constraints `CHECK` com `ENFORCED = YES`. | Somente leitura (após os `ALTER TABLE`) |
| [`testes/teste_view_catalogo.sql`](testes/teste_view_catalogo.sql) (consultas 1 a 4) | Melhoria 03 | Confirma existência da view em `information_schema.VIEWS`, igualdade de contagem com `item_acervo`, ausência de duplicidades de `id_item_acervo` e coerência de subtipos. | Somente leitura |

### 3.5. Testes comportamentais (`testes/`)

| Arquivo | Melhoria associada | O que testa | Cuidados de execução |
|---|---|---|---|
| [`testes/teste_fragilidade.sql`](testes/teste_fragilidade.sql) | Melhoria 01 | Tenta inserir 4 valores inválidos (`numero_paginas = -1`, `livro.ano_publicacao = 0`, `revista.ano = 10000`, `revista.mes = 13`) em cópias `TEMPORARY TABLE ... LIKE`. | Antes da Melhoria 01, aceitava os valores; após a Melhoria 01, cada `INSERT` gera `Error Code: 3819`. No Workbench, executar cada `INSERT` individualmente após criar as temporárias e remover ao final. |
| [`testes/teste_limites_validos.sql`](testes/teste_limites_validos.sql) | Melhoria 01 | Insere os valores-limite permitidos em cópias `TEMPORARY TABLE ... LIKE` (páginas `0` e `99999`; ano livro `1` e `9999`; ano revista `1` e `9999`; mês revista `1` e `12`) e confere `COUNT(*)`, `MIN` e `MAX`. | Executar integralmente na mesma conexão; não possui `DROP TEMPORARY TABLE` ao final (as temporárias encerram com a sessão). |
| [`testes/teste_bloqueio_duplicidade_nn.sql`](testes/teste_bloqueio_duplicidade_nn.sql) | Melhoria 02 | Seleciona um par existente de `item_acervo_assunto` e de `item_acervo_colaborador`, tenta reinserir via `INSERT IGNORE`, executa `SHOW WARNINGS` (esperando código `1062`), confere `COUNT(*)` e finaliza com `ROLLBACK`. | Usa `INSERT IGNORE` + `SHOW WARNINGS` dentro de transação revertida; não altera dados permanentes. |
| [`testes/teste_bloqueio_duplicidade_item_acervo_colaborador.sql`](testes/teste_bloqueio_duplicidade_item_acervo_colaborador.sql) | Melhoria 02 | Executa 4 verificações em `item_acervo_colaborador`: (1) existência da PK no `information_schema`, (2) instrução comentada de inserção duplicada manual (`ERROR 1062`), (3) procedure temporária `test_bloqueio_duplicidade_colaborador()` com handler para erro `1062`, (4) inserção de par novo válido seguida de `DELETE` de limpeza. | O Teste 4 está descomentado e depende da existência de ao menos um `item_acervo` sem vínculo em `item_acervo_colaborador`. |
| [`testes/teste_nova_relacao.sql`](testes/teste_nova_relacao.sql) | Melhoria 02 | Busca um par `(id_item_acervo, id_assunto)` inexistente em `item_acervo_assunto`, insere dentro de `START TRANSACTION`, confirma `ocorrencias = 1` e desfaz com `ROLLBACK`. | Específico para `item_acervo_assunto`; não altera dados permanentes. |
| [`testes/teste_view_catalogo.sql`](testes/teste_view_catalogo.sql) | Melhoria 03 | Executa as 6 verificações de integridade e cobertura sobre `vw_catalogo_acervo` (descritas na seção 5.3). | Somente leitura. |

### 3.6. Evidências visuais (`evidencias/`)

| Pasta | Arquivos versionados | Quantidade |
|---|---|---|
| [`evidencias/01-restricoes-check/`](evidencias/01-restricoes-check/) | `01-estrutura-check.png` a `08-limites-validos-revistas.png` | 8 capturas |
| [`evidencias/02-chaves-compostas/`](evidencias/02-chaves-compostas/) | `01-estrutura-pk-composta.png` a `05-nova-associacao-colaborador.png` | 5 capturas |
| [`evidencias/03-view-catalogo/`](evidencias/03-view-catalogo/) | `01-view-criada.png` a `06-consulta-consolidada-catalogo.png` | 6 capturas |

---

## 4. Diagnósticos realizados (`validacao/`)

Antes da proposição das melhorias, os scripts de `validacao/` investigaram os dados e a estrutura original do schema `museutrezemaio2_teste`:

- **Integridade entre `item_acervo` e subtipos (`01_integridade_subtipos.sql`):** nos 1.000 itens analisados (500 livros, 300 revistas e 200 jornais), não houve divergência entre `item_acervo.tipo` e a presença exclusiva na respectiva tabela especializada (`livro`, `revista` ou `jornal`).
- **`ativo` vs. `status` (`02_ativo_status.sql`):** representam conceitos distintos — `ativo` (`BIT(1)`) indica exclusão lógica nas tabelas especializadas, enquanto `status` (`VARCHAR(255)`) descreve a situação do item no acervo.
- **ISBN e ISSN (`03_validacao_isbn.sql`, `04_validacao_issn.sql`):** não foram identificadas inconsistências de formato ou dígito verificador nos ISBNs e ISSNs preenchidos na base analisada (incluindo o caractere `X` no dígito verificador de ISBN-10 e ISSN).
- **Limites numéricos existentes (`05_limites_numericos.sql`):** nenhum registro existente violava os intervalos documentados (`numero_paginas` entre `0` e `99999`; anos entre `1` e `9999`; meses entre `1` e `12`), embora o DDL não impedisse novas inserções inválidas.
- **Domínios textuais (`06_dominios_textuais.sql`, `07_teste_dominios_textuais.sql`):** levantaram os valores cadastrados de `tipo`, `status` e `idioma` e avaliaram em tabela temporária a ausência de restrição estrutural para valores textuais arbitrários. Como `CREATE TEMPORARY TABLE ... LIKE` não copia triggers, o experimento isolado não permite concluir sobre regras mantidas exclusivamente na aplicação ou em triggers.
- **Relacionamentos N:N (`08_diagnostico_relacionamentos_nn.sql`, `09_teste_duplicidade_pre_melhoria.sql`):** o DDL original de `item_acervo_assunto` e `item_acervo_colaborador` possuía índices e chaves estrangeiras para ambas as colunas, mas **sem chave primária composta nem restrição `UNIQUE`**, permitindo associações duplicadas.

---

## 5. Melhorias implementadas, testes e evidências

### 5.1. Melhoria 01 — Restrições `CHECK`

#### Problema identificado
No schema original (`criar_banco_teste.sql`), os campos `item_acervo.numero_paginas`, `livro.ano_publicacao`, `revista.ano` e `revista.mes` eram definidos apenas como `INT NOT NULL`. O diagnóstico estrutural e os testes em tabelas temporárias comprovaram que o banco aceitava valores sem sentido no domínio, como páginas negativas (`-1`), ano zero (`0`), ano acima de quatro dígitos (`10000`) e mês inválido (`13`).

#### Implementação
- **Script:** [`melhorias/01-restricoes/melhoria_restricoes.sql`](melhorias/01-restricoes/melhoria_restricoes.sql)

| Tabela | Nome da restrição | Regra aplicada |
|---|---|---|
| `item_acervo` | `chk_item_acervo_numero_paginas` | `numero_paginas BETWEEN 0 AND 99999` |
| `livro` | `chk_livro_ano_publicacao` | `ano_publicacao BETWEEN 1 AND 9999` |
| `revista` | `chk_revista_ano` | `ano BETWEEN 1 AND 9999` |
| `revista` | `chk_revista_mes` | `mes BETWEEN 1 AND 12` |

Ao final do próprio script de implementação, há uma consulta de confirmação em `information_schema.TABLE_CONSTRAINTS` (associada a `information_schema.CHECK_CONSTRAINTS`) filtrando as quatro restrições por nome e verificando a coluna `ENFORCED`.

#### Testes e evidências
- **Bloqueio de valores inválidos:** [`testes/teste_fragilidade.sql`](testes/teste_fragilidade.sql) testa os quatro cenários inválidos em tabelas temporárias (`tmp_check_item_acervo`, `tmp_check_livro`, `tmp_check_revista`). No MySQL Workbench, cada `INSERT` foi executado individualmente após a criação das tabelas temporárias, pois o erro `3819` (`Check constraint ... is violated`) interrompe a execução em lote.
- **Aceitação dos limites válidos:** [`testes/teste_limites_validos.sql`](testes/teste_limites_validos.sql) insere os valores-limite mínimos e máximos válidos nas tabelas temporárias e verifica `COUNT(*)`, `MIN` e `MAX`.

| Cenário testado | Tipo de teste | Resultado observado | Evidência visual |
|---|---|---|---|
| Confirmação estrutural das 4 `CHECK` | Consulta `information_schema` | 4 linhas retornadas, todas com `ENFORCED = YES` | [`01-estrutura-check.png`](evidencias/01-restricoes-check/01-estrutura-check.png) |
| `item_acervo.numero_paginas = -1` | Execução individual de bloco do `teste_fragilidade.sql` | Rejeitado (`Error Code: 3819`) | [`02-bloqueio-paginas.png`](evidencias/01-restricoes-check/02-bloqueio-paginas.png) |
| `livro.ano_publicacao = 0` | Execução individual de bloco do `teste_fragilidade.sql` | Rejeitado (`Error Code: 3819`) | [`03-bloqueio-ano-livro.png`](evidencias/01-restricoes-check/03-bloqueio-ano-livro.png) |
| `revista.ano = 10000` | Execução individual de bloco do `teste_fragilidade.sql` | Rejeitado (`Error Code: 3819`) | [`04-bloqueio-ano-revista.png`](evidencias/01-restricoes-check/04-bloqueio-ano-revista.png) |
| `revista.mes = 13` | Execução individual de bloco do `teste_fragilidade.sql` | Rejeitado (`Error Code: 3819`) | [`05-bloqueio-mes.png`](evidencias/01-restricoes-check/05-bloqueio-mes.png) |
| `numero_paginas` em `0` e `99999` | Bloco 1 de `teste_limites_validos.sql` | 2 registros aceitos (`MIN = 0`, `MAX = 99999`) | [`06-limites-validos-paginas.png`](evidencias/01-restricoes-check/06-limites-validos-paginas.png) |
| `livro.ano_publicacao` em `1` e `9999` | Bloco 2 de `teste_limites_validos.sql` | 2 registros aceitos (`MIN = 1`, `MAX = 9999`) | [`07-limites-validos-livros.png`](evidencias/01-restricoes-check/07-limites-validos-livros.png) |
| `revista.ano` (`1`, `9999`) e `revista.mes` (`1`, `12`) | Bloco 3 de `teste_limites_validos.sql` | 2 registros aceitos (`ano` 1–9999, `mes` 1–12) | [`08-limites-validos-revistas.png`](evidencias/01-restricoes-check/08-limites-validos-revistas.png) |

---

### 5.2. Melhoria 02 — Chaves primárias compostas nos relacionamentos N:N

#### Problema identificado
As tabelas associativas `item_acervo_assunto` e `item_acervo_colaborador` armazenam relacionamentos muitos-para-muitos (N:N). Embora todas as colunas envolvidas já fossem definidas como `INT NOT NULL` no DDL base, nenhuma das duas tabelas possuía `PRIMARY KEY` ou restrição `UNIQUE` cobrindo o par de chaves estrangeiras. Consequentemente, o mesmo assunto ou colaborador podia ser associado repetidamente ao mesmo item do acervo.

#### Implementação (separada por relacionamento)

1. **Relacionamento `item_acervo_assunto`**
   - **Script:** [`melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_assunto.sql`](melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_assunto.sql)
   - **Alteração:** `ALTER TABLE item_acervo_assunto ADD PRIMARY KEY (id_item_acervo, id_assunto);`
   - **Estrutura:** chave primária composta sobre `(id_item_acervo, id_assunto)`, ambas `INT NOT NULL`.

2. **Relacionamento `item_acervo_colaborador`**
   - **Script:** [`melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_colaborador.sql`](melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_colaborador.sql)
   - **Alteração:** `ALTER TABLE item_acervo_colaborador ADD PRIMARY KEY (id_item_acervo, id_colaborador);`
   - **Estrutura:** chave primária composta sobre `(id_item_acervo, id_colaborador)`, ambas `INT NOT NULL`. O próprio cabeçalho do script alerta para **não reaplicar** o `ALTER TABLE` diretamente em bancos já migrados (falha com `ERROR 1068`).

> **Nota sobre `NOT NULL` e índices pré-existentes:** conforme verificado em `criar_banco_teste.sql` e validado em `10_validacao_pk_composta_nn.sql`, as colunas `id_item_acervo`, `id_assunto` e `id_colaborador` já possuem `NOT NULL` na definição base. Os índices de suporte das chaves estrangeiras definidos no DDL original permanecem na estrutura atual (não há script versionado de remoção de índices redundantes).

#### Diagnóstico, validação estrutural e testes comportamentais

- [`validacao/08_diagnostico_relacionamentos_nn.sql`](validacao/08_diagnostico_relacionamentos_nn.sql): verifica duplicidades, total de linhas vs. pares distintos, índices em `STATISTICS` e existência da PK em `item_acervo_colaborador` (executável antes ou depois da melhoria).
- [`validacao/09_teste_duplicidade_pre_melhoria.sql`](validacao/09_teste_duplicidade_pre_melhoria.sql): **exclusivo para o estado anterior à Melhoria 02**. Testa a inserção duplicada do par `(1, 4)` em `item_acervo_assunto` antes da PK existir. **Não deve ser executado como teste de rotina após a aplicação da PK composta**, pois a inserção direta sem `IGNORE` ou handler falhará por duplicidade antes do `ROLLBACK`.
- [`validacao/10_validacao_pk_composta_nn.sql`](validacao/10_validacao_pk_composta_nn.sql): validação pós-melhoria que confere `SHOW CREATE TABLE`, `information_schema.STATISTICS` (`INDEX_NAME = 'PRIMARY'`), ausência de duplicidades (`HAVING COUNT(*) > 1`) e ausência de valores `NULL` (`SUM(... IS NULL)`) nas duas tabelas associativas.
- [`testes/teste_bloqueio_duplicidade_nn.sql`](testes/teste_bloqueio_duplicidade_nn.sql): verifica o bloqueio de duplicidade em `item_acervo_assunto` e `item_acervo_colaborador` usando `START TRANSACTION`, `INSERT IGNORE`, `SHOW WARNINGS` (esperando código `1062`) e `ROLLBACK`.
- [`testes/teste_bloqueio_duplicidade_item_acervo_colaborador.sql`](testes/teste_bloqueio_duplicidade_item_acervo_colaborador.sql): testa especificamente `item_acervo_colaborador` por meio de consulta ao `information_schema.TABLE_CONSTRAINTS`, instrução comentada de duplicata manual (`ERROR 1062`), procedure temporária `test_bloqueio_duplicidade_colaborador()` com `DECLARE EXIT HANDLER FOR 1062`, e inserção seguida de `DELETE` de um par novo válido.
- [`testes/teste_nova_relacao.sql`](testes/teste_nova_relacao.sql): comprova que um par novo e válido `(id_item_acervo, id_assunto)` continua sendo aceito em `item_acervo_assunto`, revertendo a alteração ao final com `ROLLBACK`.

#### Evidências visuais disponíveis (`evidencias/02-chaves-compostas/`)

| Evidência | Conteúdo verificado na captura |
|---|---|
| [`01-estrutura-pk-composta.png`](evidencias/02-chaves-compostas/01-estrutura-pk-composta.png) | Consulta em `information_schema.STATISTICS` retornando 4 linhas (`NON_UNIQUE = 0`): PK composta em `item_acervo_assunto` (`id_item_acervo` seq. 1, `id_assunto` seq. 2) e em `item_acervo_colaborador` (`id_item_acervo` seq. 1, `id_colaborador` seq. 2). |
| [`02-bloqueio-duplicidade-assunto.png`](evidencias/02-chaves-compostas/02-bloqueio-duplicidade-assunto.png) | Execução do `teste_bloqueio_duplicidade_nn.sql` exibindo `Warning | 1062 | Duplicate entry '45-1'` via `SHOW WARNINGS` para `item_acervo_assunto`. |
| [`03-bloqueio-duplicidade-colaborador.png`](evidencias/02-chaves-compostas/03-bloqueio-duplicidade-colaborador.png) | Execução do `teste_bloqueio_duplicidade_nn.sql` exibindo `Warning | 1062 | Duplicate entry '30-1'` via `SHOW WARNINGS` para `item_acervo_colaborador`. |
| [`04-nova-associacao-assunto.png`](evidencias/02-chaves-compostas/04-nova-associacao-assunto.png) | Execução de inserção de par novo em `item_acervo_assunto` com `ocorrencias = 1` e `ROLLBACK`. |
| [`05-nova-associacao-colaborador.png`](evidencias/02-chaves-compostas/05-nova-associacao-colaborador.png) | **Atenção (pendência de captura):** embora nomeada para `colaborador` e com comentário indicando colaboradores, a consulta visível nesta imagem foi executada sobre `item_acervo_assunto`. Veja as pendências na seção 6. |

---

### 5.3. Melhoria 03 — View consolidada do catálogo (`vw_catalogo_acervo`)

#### Problema identificado
A consulta unificada do acervo exigia combinar manualmente a tabela central `item_acervo` com `editora` e com as três tabelas especializadas (`livro`, `revista`, `jornal`), gerando repetição de `JOIN`s e risco de divergências entre consultas ou relatórios.

#### Implementação
- **Script:** [`melhorias/03-view/vw_catalogo_acervo.sql`](melhorias/03-view/vw_catalogo_acervo.sql)
- **Objeto criado:** View `vw_catalogo_acervo` (`CREATE OR REPLACE VIEW`).
- **Tabelas envolvidas:** `item_acervo` (tabela base `ia`), associada via **`LEFT JOIN`** a `editora` (`e`), `livro` (`l`), `revista` (`r`) e `jornal` (`j`).
- **Preservação de integridade de linhas:** o uso de `LEFT JOIN` preserva itens cujo `id_editora` seja `NULL` e mantém exatamente **uma linha por registro de `item_acervo`**, evitando multiplicação de linhas por não incorporar tabelas N:N (`item_acervo_assunto`, `item_acervo_colaborador`) nem `exemplar`.
- **Verificações incluídas no próprio script:** `SHOW FULL TABLES WHERE Tables_in_museutrezemaio2_teste = 'vw_catalogo_acervo'` e `SELECT * FROM vw_catalogo_acervo ORDER BY tipo, titulo LIMIT 20`.

**Campos disponibilizados pela `vw_catalogo_acervo`:**

| Origem | Campos expostos na View |
|---|---|
| `item_acervo` | `id_item_acervo`, `titulo`, `subtitulo`, `tipo`, `descricao`, `idioma`, `numero_paginas`, `status_acervo` (`ia.status`), `localizacao_acervo` |
| `editora` | `editora_nome`, `editora_cidade`, `editora_estado`, `editora_pais` |
| `livro` | `codigo_livro`, `ano_publicacao`, `edicao_livro`, `ilustrado`, `isbn` |
| `revista` | `codigo_revista`, `issn`, `ano_revista`, `mes_revista`, `edicao_revista`, `periodicidade`, `volume` |
| `jornal` | `codigo_jornal`, `data_jornal`, `edicao_jornal`, `jornal_cidade`, `jornal_estado`, `jornal_pais` |

#### Testes (`testes/teste_view_catalogo.sql`) e evidências (`evidencias/03-view-catalogo/`)

O arquivo [`testes/teste_view_catalogo.sql`](testes/teste_view_catalogo.sql) implementa exatamente **seis verificações**:

1. **Existência da View:** consulta `information_schema.VIEWS` para `TABLE_SCHEMA = DATABASE()` e `TABLE_NAME = 'vw_catalogo_acervo'`.
2. **Comparação de contagem:** compara `COUNT(*)` de `item_acervo` (`total_itens`) com `COUNT(*)` de `vw_catalogo_acervo` (`total_view`).
3. **Ausência de duplicidades:** agrupa por `id_item_acervo` com `HAVING COUNT(*) > 1` (esperado: nenhuma linha).
4. **Coerência dos subtipos:** procura itens em que `tipo` (`Livro`, `Revista`, `Jornal`) divirja do código específico preenchido ou possua código de outro subtipo (esperado: nenhuma linha).
5. **Preservação de materiais sem editora:** compara a quantidade de registros com `id_editora IS NULL` em `item_acervo` (`itens_sem_editora`) com `editora_nome IS NULL` na view (`itens_sem_editora_na_view`).
6. **Distribuição por tipo:** agrupa e conta registros da view por `tipo` (`GROUP BY tipo ORDER BY tipo`).

| Evidência | Verificação / conteúdo registrado |
|---|---|
| [`01-view-criada.png`](evidencias/03-view-catalogo/01-view-criada.png) | `SHOW FULL TABLES` exibindo `vw_catalogo_acervo` com `Table_type = VIEW`. |
| [`02-contagem-registros.png`](evidencias/03-view-catalogo/02-contagem-registros.png) | Consulta 2 exibindo `total_itens = 1000` e `total_view = 1000`, e painel `Action Output` confirmando a execução das 6 consultas do script `teste_view_catalogo.sql`. |
| [`03-validacao-subtipos.png`](evidencias/03-view-catalogo/03-validacao-subtipos.png) | Grade `Result 3` exibindo 0 linhas para a verificação de duplicidades (consulta 3); painel `Action Output` mostra também `0 row(s) returned` para a verificação de subtipos (consulta 4). |
| [`04-preservacao-sem-editora.png`](evidencias/03-view-catalogo/04-preservacao-sem-editora.png) | Consulta 5 exibindo `itens_sem_editora = 53` e `itens_sem_editora_na_view = 53`. |
| [`05-distribuicao-catalogo.png`](evidencias/03-view-catalogo/05-distribuicao-catalogo.png) | Consulta 6 exibindo `Jornal = 200`, `Livro = 500`, `Revista = 300`. |
| [`06-consulta-consolidada-catalogo.png`](evidencias/03-view-catalogo/06-consulta-consolidada-catalogo.png) | Amostra prática do `SELECT * FROM vw_catalogo_acervo ORDER BY tipo, titulo LIMIT 20`. |

---

## 6. Síntese de resultados, evidências e pendências

### Diferenciação entre artefatos

1. **Testes documentados em SQL:** todos os scripts em `testes/` e as validações estruturais em `validacao/10_validacao_pk_composta_nn.sql` e `melhorias/01-restricoes/melhoria_restricoes.sql` estão versionados e prontos para execução no MySQL Workbench.
2. **Execuções manuais / por bloco no Workbench:** o responsável pelo projeto informou que os testes das três melhorias foram executados e aprovados no MySQL Workbench. Na Melhoria 01 (`teste_fragilidade.sql`), os quatro `INSERT`s de erro precisam ser disparados isoladamente no Workbench, porque cada erro `3819` interrompe a execução sequencial do lote.
3. **Evidências visuais versionadas:** há **19 capturas PNG** reais em `evidencias/` cobrindo as três melhorias.

### Lacunas e pendências identificadas

- **Captura `05-nova-associacao-colaborador.png` (Melhoria 02):** o arquivo de imagem atual exibe uma consulta executada sobre `item_acervo_assunto` em vez de `item_acervo_colaborador`. Fica registrada como **pendência visual** a substituição por uma captura mostrando o teste em `item_acervo_colaborador` (por exemplo, o Teste 4 de `teste_bloqueio_duplicidade_item_acervo_colaborador.sql`).
- **Captura do script `teste_bloqueio_duplicidade_item_acervo_colaborador.sql` (Melhoria 02):** o script está versionado e inclui teste automatizado via procedure (`test_bloqueio_duplicidade_colaborador`) e teste de inserção válida com limpeza, porém ainda não há captura específica desse script em `evidencias/02-chaves-compostas/`.
- **Captura dedicada da consulta 4 da View (`teste_view_catalogo.sql`):** em `03-validacao-subtipos.png`, o painel `Action Output` registra `0 row(s) returned` para a consulta 4, mas a aba visível da grade de resultados é a da consulta 3 (`Result 3`). Caso desejado para apresentação, pode-se adicionar captura específica da grade `vw_catalogo_acervo 4`.
- **Dados de carga não versionados:** a ausência do script de carga e do dicionário de dados impede a reprodução automática da massa de 1.000 itens apenas com os arquivos deste repositório.

---

## 7. Ordem de execução e cuidados operacionais

### Ordem recomendada em um banco de teste limpo

1. **Preparação:** executar [`../database/criar_banco_teste.sql`](../database/criar_banco_teste.sql) e carregar os dados de teste em `museutrezemaio2_teste`.
2. **Diagnóstico pré-melhoria (`validacao/`):** executar `01` a `08` e, exclusivamente antes das PKs compostas, [`validacao/09_teste_duplicidade_pre_melhoria.sql`](validacao/09_teste_duplicidade_pre_melhoria.sql).
3. **Aplicação das melhorias (`melhorias/`):**
   1. [`melhorias/01-restricoes/melhoria_restricoes.sql`](melhorias/01-restricoes/melhoria_restricoes.sql) *(aplicar 1x)*;
   2. [`melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_assunto.sql`](melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_assunto.sql) *(aplicar 1x)*;
   3. [`melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_colaborador.sql`](melhorias/02-relacionamentos-nn/melhoria_chave_composta_item_acervo_colaborador.sql) *(aplicar 1x)*;
   4. [`melhorias/03-view/vw_catalogo_acervo.sql`](melhorias/03-view/vw_catalogo_acervo.sql) *(idempotente via `CREATE OR REPLACE VIEW`)*.
4. **Validação e testes pós-melhoria:**
   - [`validacao/08_diagnostico_relacionamentos_nn.sql`](validacao/08_diagnostico_relacionamentos_nn.sql) e [`validacao/10_validacao_pk_composta_nn.sql`](validacao/10_validacao_pk_composta_nn.sql);
   - [`testes/teste_fragilidade.sql`](testes/teste_fragilidade.sql) (bloco a bloco) e [`testes/teste_limites_validos.sql`](testes/teste_limites_validos.sql);
   - [`testes/teste_bloqueio_duplicidade_nn.sql`](testes/teste_bloqueio_duplicidade_nn.sql), [`testes/teste_bloqueio_duplicidade_item_acervo_colaborador.sql`](testes/teste_bloqueio_duplicidade_item_acervo_colaborador.sql) e [`testes/teste_nova_relacao.sql`](testes/teste_nova_relacao.sql);
   - [`testes/teste_view_catalogo.sql`](testes/teste_view_catalogo.sql).

### Cuidados de interpretação e execução

- **Nunca execute** os scripts em base de produção; utilize sempre o schema `museutrezemaio2_teste`.
- Consultas de diagnóstico sem linhas retornadas demonstram ausência de inconsistências **nos dados analisados**, não garantem por si sós impedimento estrutural futuro.
- `CREATE TEMPORARY TABLE ... LIKE` copia colunas, índices e restrições `CHECK`, mas **não copia triggers** (observação aplicável a `07_teste_dominios_textuais.sql`, `teste_fragilidade.sql` e `teste_limites_validos.sql`).
- Os scripts com tabelas temporárias (`07`, `teste_fragilidade.sql`, `teste_limites_validos.sql`) devem ser executados na mesma conexão/aba do MySQL Workbench.
- A view `vw_catalogo_acervo` facilita e padroniza leituras no catálogo, sem materializar dados nem substituir restrições de integridade nas tabelas base.
