-- ============================================================
-- Objetivo: verificar se as chaves compostas das duas tabelas
-- associativas rejeitam a reinserção de pares já existentes.
--
-- SHOW WARNINGS deve ser executado imediatamente após cada
-- INSERT IGNORE para registrar o aviso 1062 (chave duplicada).
-- Todas as tentativas ficam dentro de uma transação desfeita
-- pelo ROLLBACK ao final.
-- ============================================================

USE museutrezemaio2_teste;

START TRANSACTION;

-- ------------------------------------------------------------
-- TESTE 1 — Duplicidade em item_acervo_assunto.
-- ------------------------------------------------------------
SET @item_assunto = NULL;
SET @assunto = NULL;

SELECT id_item_acervo, id_assunto
INTO @item_assunto, @assunto
FROM item_acervo_assunto
LIMIT 1;

SELECT
    @item_assunto AS id_item_acervo,
    @assunto AS id_assunto;

INSERT IGNORE INTO item_acervo_assunto (
    id_item_acervo,
    id_assunto
)
SELECT @item_assunto, @assunto
WHERE @item_assunto IS NOT NULL
  AND @assunto IS NOT NULL;

-- Esperado: aviso com código 1062, se o par existente foi selecionado
-- e a chave composta estiver aplicada.
SHOW WARNINGS;

SELECT
    COUNT(*) AS ocorrencias_assunto
FROM item_acervo_assunto
WHERE id_item_acervo = @item_assunto
  AND id_assunto = @assunto;

-- ------------------------------------------------------------
-- TESTE 2 — Duplicidade em item_acervo_colaborador.
-- ------------------------------------------------------------
SET @item_colaborador = NULL;
SET @colaborador = NULL;

SELECT id_item_acervo, id_colaborador
INTO @item_colaborador, @colaborador
FROM item_acervo_colaborador
LIMIT 1;

SELECT
    @item_colaborador AS id_item_acervo,
    @colaborador AS id_colaborador;

INSERT IGNORE INTO item_acervo_colaborador (
    id_item_acervo,
    id_colaborador
)
SELECT @item_colaborador, @colaborador
WHERE @item_colaborador IS NOT NULL
  AND @colaborador IS NOT NULL;

-- Esperado: aviso com código 1062, se o par existente foi selecionado
-- e a chave composta estiver aplicada.
SHOW WARNINGS;

SELECT
    COUNT(*) AS ocorrencias_colaborador
FROM item_acervo_colaborador
WHERE id_item_acervo = @item_colaborador
  AND id_colaborador = @colaborador;

-- Desfaz qualquer inserção caso a duplicata tenha sido aceita.
ROLLBACK;
