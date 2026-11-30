USE museutrezemaio2_teste;

-- ============================================================
-- 1. Conferir a estrutura das duas tabelas associativas
-- ============================================================

SHOW CREATE TABLE item_acervo_assunto;

SHOW CREATE TABLE item_acervo_colaborador;


-- ============================================================
-- 2. Verificar as colunas que compõem as chaves primárias
-- ============================================================

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    SEQ_IN_INDEX,
    NON_UNIQUE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
      'item_acervo_assunto',
      'item_acervo_colaborador'
  )
  AND INDEX_NAME = 'PRIMARY'
ORDER BY TABLE_NAME, SEQ_IN_INDEX;


-- ============================================================
-- 3. Verificar duplicidades em item_acervo_assunto
-- Resultado esperado: nenhuma linha.
-- ============================================================

SELECT
    id_item_acervo,
    id_assunto,
    COUNT(*) AS ocorrencias
FROM item_acervo_assunto
GROUP BY
    id_item_acervo,
    id_assunto
HAVING COUNT(*) > 1;


-- ============================================================
-- 4. Verificar duplicidades em item_acervo_colaborador
-- Resultado esperado: nenhuma linha.
-- ============================================================

SELECT
    id_item_acervo,
    id_colaborador,
    COUNT(*) AS ocorrencias
FROM item_acervo_colaborador
GROUP BY
    id_item_acervo,
    id_colaborador
HAVING COUNT(*) > 1;


-- ============================================================
-- 5. Verificar valores nulos nas colunas das relações
-- Resultado esperado: zero em todas as colunas.
-- ============================================================

SELECT
    'item_acervo_assunto' AS tabela,
    COALESCE(SUM(id_item_acervo IS NULL), 0) AS itens_nulos,
    COALESCE(SUM(id_assunto IS NULL), 0) AS relacionados_nulos
FROM item_acervo_assunto

UNION ALL

SELECT
    'item_acervo_colaborador' AS tabela,
    COALESCE(SUM(id_item_acervo IS NULL), 0) AS itens_nulos,
    COALESCE(SUM(id_colaborador IS NULL), 0) AS relacionados_nulos
FROM item_acervo_colaborador;

